import 'package:flutter/material.dart';

import '../../data/models/materi.dart';
import '../../data/models/sesi.dart';
import '../../data/models/sirkel.dart';
import '../../data/util/waktu_data.dart';
import '../beranda/beranda_strings.dart';
import '../beranda/widgets/hari_ini_card.dart';
import '../sirkel/sirkel_strings.dart';
import '../sirkel_saya/jadwal_util.dart';
import 'main_shell.dart';

/// 9-E11: jenis info singkat, URUT PRIORITAS (yang pertama cocok menang).
enum JenisInfo { berlangsung, pengajuan, sesi, bacaan, lencana }

/// 9-E11: satu info singkat di atas kapsul tab (gaya mini player). Hanya
/// ringkasan data yang sudah ada; tidak menyimpan apa pun.
@immutable
class InfoSingkat {
  const InfoSingkat({
    required this.jenis,
    required this.id,
    required this.judul,
    required this.keterangan,
    required this.ikon,
    this.nilai,
    this.tabLewat = const {},
  });

  final JenisInfo jenis;

  /// Id sirkel, materi, atau lencana yang dibuka saat diketuk.
  final String id;
  final String judul;
  final String keterangan;

  /// Tampil bila [nilai] null.
  final IconData ikon;

  /// Nilai cincin 0–1; null = pakai [ikon].
  final double? nilai;

  /// Tab yang sudah menampilkan isi yang sama (atau tujuannya tab itu
  /// sendiri), jadi info ini tidak tampil di sana.
  final Set<int> tabLewat;

  /// Penanda tetap info ini, juga saat keterangannya berganti menit.
  String get kunci => '${jenis.name}-$id';
}

/// Sesi berikutnya hanya ditampilkan bila paling lama sekian hari lagi.
const _maksHariSesi = 7;

/// 9-E11: memilih SATU info untuk [tab], atau null. Fungsi murni: semua data
/// dari pemanggil, dan waktunya dari [sekarang].
///
/// [pengajuan] dan [lencana] dihitung di info_profil.dart (9-R12); [lencana]
/// sudah urut dari yang paling dekat didapat.
///
/// Info yang kuncinya ada di [disembunyikan] menutup semua prioritas di
/// bawahnya, di tab mana pun: menyembunyikan satu info tidak memunculkan info
/// lain. Dasar: tanpa dark pattern — "sembunyikan" berarti tenang.
InfoSingkat? pilihInfoSingkat({
  required int tab,
  required DateTime sekarang,
  required List<Sesi> jadwal,
  required Sirkel? Function(String id) cariSirkel,
  InfoSingkat? pengajuan,
  Materi? bacaan,
  double rasioBacaan = 0,
  List<InfoSingkat> lencana = const [],
  Set<String> disembunyikan = const {},
}) {
  final kandidat = [
    ?_berlangsung(jadwal, cariSirkel, sekarang),
    ?pengajuan,
    ?_sesiBerikutnya(jadwal, cariSirkel, sekarang),
    if (bacaan != null)
      InfoSingkat(
        jenis: JenisInfo.bacaan,
        id: bacaan.id,
        judul: bacaan.judul,
        keterangan: BerandaStrings.lanjutBaca,
        ikon: Icons.menu_book_outlined,
        nilai: rasioBacaan,
        // Beranda punya kartu Lanjut baca; Ruang materi menampilkan materinya.
        tabLewat: const {MainShell.tabBeranda, MainShell.tabMateri},
      ),
    ...lencana,
  ];
  for (final info in kandidat) {
    if (disembunyikan.contains(info.kunci)) return null;
    if (!info.tabLewat.contains(tab)) return info;
  }
  return null;
}

/// Sesi yang sedang berjalan, menurut durasi sirkelnya sendiri.
InfoSingkat? _berlangsung(
  List<Sesi> jadwal,
  Sirkel? Function(String id) cariSirkel,
  DateTime sekarang,
) {
  for (final sesi in jadwal) {
    final sirkel = cariSirkel(sesi.sirkelId);
    if (sirkel == null || !sirkel.sedangBerlangsung(sekarang)) continue;
    return InfoSingkat(
      jenis: JenisInfo.berlangsung,
      id: sirkel.id,
      judul: sirkel.judul,
      keterangan: SirkelStrings.sedangBerlangsung,
      // Sama dengan ikon LabelStatus berlangsung.
      ikon: Icons.play_circle_outline,
      tabLewat: const {MainShell.tabBeranda},
    );
  }
  return null;
}

/// Sesi terdekat yang belum dimulai, paling lama [_maksHariSesi] hari lagi.
InfoSingkat? _sesiBerikutnya(
  List<Sesi> jadwal,
  Sirkel? Function(String id) cariSirkel,
  DateTime sekarang,
) {
  final mendatang = [
    for (final sesi in jadwal)
      if (sesi.waktu.isAfter(sekarang)) sesi,
  ];
  final sesi = sesiTerdekat(mendatang, sekarang);
  if (sesi == null) return null;
  if (jumlahHariMenuju(sesi.waktu, sekarang) > _maksHariSesi) return null;
  final sirkel = cariSirkel(sesi.sirkelId);
  if (sirkel == null) return null;
  return InfoSingkat(
    jenis: JenisInfo.sesi,
    id: sirkel.id,
    judul: sirkel.judul,
    keterangan: teksMulai(sesi.waktu, sekarang, durasi: sesi.durasi),
    ikon: Icons.event_outlined,
    // Rumus yang sama dengan cincin kartu sesi Beranda.
    nilai: HariIniCard.nilaiHitungMundur(sesi.waktu, sekarang),
    tabLewat: const {MainShell.tabBeranda},
  );
}
