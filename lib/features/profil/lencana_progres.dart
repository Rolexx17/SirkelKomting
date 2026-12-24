import 'package:flutter/material.dart';

import '../../data/dummy/dummy_data.dart';
import '../../data/models/app_user.dart';
import '../../data/models/lencana.dart';
import '../../data/models/notifikasi.dart';
import '../../data/models/pesan_singkat.dart';
import '../../state/notifikasi_provider.dart';
import 'profil_strings.dart';

/// 9-R2: id tetap setiap lencana, dipakai catatan "sudah didapat" per akun
/// (`DummyData.catatLencanaDidapat`). Nama tampilan boleh berubah, id tidak.
class IdLencana {
  IdLencana._();

  static const sirkelPertama = 'sirkel-pertama';
  static const rajinHadir = 'rajin-hadir';
  static const anggotaAktif = 'anggota-aktif';
  static const kolektorMateri = 'kolektor-materi';
  static const penjelajah = 'penjelajah';
  static const mentorSebaya = 'mentor-sebaya';

  static const semua = [
    sirkelPertama,
    rajinHadir,
    anggotaAktif,
    kolektorMateri,
    penjelajah,
    mentorSebaya,
  ];
}

/// Satu lencana beserta syarat dan kemajuan pengguna menuju syarat itu.
class ProgresLencana {
  const ProgresLencana({
    required this.id,
    required this.lencana,
    required this.syarat,
    required this.nilai,
    required this.target,
    this.tercatat = false,
  });

  /// Id tetap lencana (lihat [IdLencana]).
  final String id;
  final Lencana lencana;
  final String syarat;

  /// Capaian pengguna saat ini, misalnya jumlah sirkel yang diikuti.
  final int nilai;

  /// Capaian yang dibutuhkan agar lencana didapat.
  final int target;

  /// 9-R2 (L5): lencana pernah didapat akun ini (tercatat di DummyData).
  final bool tercatat;

  /// true bila syarat terpenuhi SAAT INI (tanpa melihat catatan).
  bool get syaratTerpenuhi => nilai >= target;

  /// 9-R2 (L5): lencana permanen — sekali didapat tetap didapat walau nilai
  /// turun (keluar sirkel, hapus simpanan).
  ///
  /// Dasar: Self-Determination Theory (rasa mampu) & tanpa dark pattern —
  /// pencapaian tidak dicabut diam-diam.
  bool get didapat => tercatat || syaratTerpenuhi;

  /// Nilai yang ditampilkan tidak melebihi target ("4/4", bukan "6/4"); lencana
  /// yang sudah didapat selalu tampil penuh.
  int get nilaiTampil => didapat || nilai > target ? target : nilai;

  /// 0.0–1.0 untuk LinearProgressIndicator.
  double get rasio => target <= 0 ? 1.0 : nilaiTampil / target;
}

/// Target setiap lencana. Dibuat konstanta agar mudah dijelaskan dan diuji.
const targetAnggotaAktif = 4;
const targetRajinHadir = 20;
const targetKolektorMateri = 3;
const targetPenjelajah = 3;

/// Menghitung semua lencana dari capaian pengguna. Fungsi murni (tanpa membaca
/// DummyData) supaya bisa diuji dengan angka apa pun. [tercatat] = id lencana
/// yang pernah didapat (9-R2), tetap didapat walau nilainya kini di bawah target.
///
/// Urutan hasil: lencana yang sudah didapat lebih dulu, lalu yang belum didapat
/// diurutkan dari yang paling dekat tercapai (rasio terbesar).
List<ProgresLencana> hitungProgresLencana({
  required int sirkelDiikuti,
  required int jamBelajar,
  required int materiTersimpan,
  required int sirkelTersimpan,
  required bool mentor,
  Set<String> tercatat = const {},
}) {
  final semua = [
    ProgresLencana(
      id: IdLencana.sirkelPertama,
      lencana: const Lencana(
        nama: ProfilStrings.lencanaSirkelPertama,
        ikon: Icons.star,
      ),
      syarat: ProfilStrings.syaratSirkelPertama,
      nilai: sirkelDiikuti,
      target: 1,
      tercatat: tercatat.contains(IdLencana.sirkelPertama),
    ),
    ProgresLencana(
      id: IdLencana.rajinHadir,
      lencana: const Lencana(
        nama: ProfilStrings.lencanaRajinHadir,
        ikon: Icons.emoji_events,
      ),
      syarat: ProfilStrings.syaratRajinHadir(targetRajinHadir),
      nilai: jamBelajar,
      target: targetRajinHadir,
      tercatat: tercatat.contains(IdLencana.rajinHadir),
    ),
    ProgresLencana(
      id: IdLencana.anggotaAktif,
      lencana: const Lencana(
        nama: ProfilStrings.lencanaAnggotaAktif,
        ikon: Icons.groups,
      ),
      syarat: ProfilStrings.syaratAnggotaAktif(targetAnggotaAktif),
      nilai: sirkelDiikuti,
      target: targetAnggotaAktif,
      tercatat: tercatat.contains(IdLencana.anggotaAktif),
    ),
    ProgresLencana(
      id: IdLencana.kolektorMateri,
      lencana: const Lencana(
        nama: ProfilStrings.lencanaKolektorMateri,
        ikon: Icons.menu_book,
      ),
      syarat: ProfilStrings.syaratKolektorMateri(targetKolektorMateri),
      nilai: materiTersimpan,
      target: targetKolektorMateri,
      tercatat: tercatat.contains(IdLencana.kolektorMateri),
    ),
    ProgresLencana(
      id: IdLencana.penjelajah,
      lencana: const Lencana(
        nama: ProfilStrings.lencanaPenjelajah,
        ikon: Icons.explore,
      ),
      syarat: ProfilStrings.syaratPenjelajah(targetPenjelajah),
      nilai: sirkelTersimpan,
      target: targetPenjelajah,
      tercatat: tercatat.contains(IdLencana.penjelajah),
    ),
    ProgresLencana(
      id: IdLencana.mentorSebaya,
      lencana: const Lencana(
        nama: ProfilStrings.lencanaMentorSebaya,
        ikon: Icons.school,
      ),
      syarat: ProfilStrings.syaratMentorSebaya,
      nilai: mentor ? 1 : 0,
      target: 1,
      tercatat: tercatat.contains(IdLencana.mentorSebaya),
    ),
  ];

  // Indeks asal jadi penentu terakhir agar urutan selalu sama (sort tidak stabil).
  final urut = [for (final (i, p) in semua.indexed) (progres: p, asal: i)]
    ..sort((a, b) {
      if (a.progres.didapat != b.progres.didapat) {
        return a.progres.didapat ? -1 : 1;
      }
      final banding = b.progres.rasio.compareTo(a.progres.rasio);
      return banding != 0 ? banding : a.asal.compareTo(b.asal);
    });
  return [for (final u in urut) u.progres];
}

/// Lencana pengguna aktif saat ini, dihitung dari DummyData. Dipanggil setiap
/// build Profil, jadi progres langsung berubah setelah gabung/simpan/jadi mentor.
List<ProgresLencana> progresLencanaSaatIni() => hitungProgresLencana(
  // Sejak sirkel per tanggal: yang dihitung hanya sirkel yang belum selesai
  // ("mengikuti N sirkel sekaligus").
  sirkelDiikuti: DummyData.jadwalPengguna().length,
  // Progres lencana memakai jam penuh (25,5 jam → 25).
  jamBelajar: DummyData.jumlahJamBelajar.floor(),
  materiTersimpan: DummyData.materiTersimpan.length,
  sirkelTersimpan: DummyData.sirkelTersimpan.length,
  mentor: DummyData.statusMentor == StatusMentor.mentor,
  // 9-R2: lencana yang pernah didapat akun aktif tetap didapat.
  tercatat: {
    for (final id in IdLencana.semua)
      if (DummyData.lencanaSudahDidapat(id)) id,
  },
);

/// 9-R2 (L5, U5): SATU pemeriksa lencana baru. Mencatat setiap lencana yang
/// syaratnya kini terpenuhi (`DummyData.catatLencanaDidapat`) dan
/// mengembalikan yang baru PERTAMA KALI didapat. Bila [notifikasi] diisi,
/// setiap lencana baru menjadi notifikasi jenis lencana → tampil sebagai
/// banner kabar (kabar asinkron, jadi tidak diredam seperti gema aksi) dan
/// diketuk membuka tab Profil.
///
/// [notifikasi] null = pencatatan diam (dasar awal saat masuk/ganti akun),
/// agar lencana yang sudah dimiliki sejak awal tidak dirayakan ulang.
/// Dipanggil `PemantauLencana` setelah aksi yang mengubah nilai lencana.
List<ProgresLencana> periksaLencanaBaru({NotifikasiProvider? notifikasi}) {
  final baru = [
    for (final p in progresLencanaSaatIni())
      if (p.syaratTerpenuhi && DummyData.catatLencanaDidapat(p.id)) p,
  ];
  if (notifikasi != null) {
    for (final p in baru) {
      // 9-R9: dirayakan sekali saat lencananya pertama kali terlihat.
      DummyData.tandaiLencanaBaru(p.id);
      notifikasi.tambah(
        teks: ProfilStrings.kabarLencanaBaru(p.lencana.nama, p.syarat),
        pesan: PesanSingkat.lencana(p.lencana.nama),
        jenis: JenisNotifikasi.lencana,
        // 9-C26: "Materi disimpan" lebih dulu, baru lencananya.
        karenaAksi: true,
      );
    }
  }
  return baru;
}
