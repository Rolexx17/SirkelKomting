import 'package:flutter/material.dart';

import '../../data/models/app_user.dart';
import '../../data/models/materi.dart';
import '../../data/models/sesi.dart';
import '../../data/models/sirkel.dart';
import '../../data/util/waktu_data.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/maskot_sirkel.dart' show RautMaskot;
import '../notifikasi/notifikasi_strings.dart';
import '../profil/lencana_progres.dart';
import '../profil/widgets/semua_lencana_sheet.dart' show aksiLencana;
import 'maskot_strings.dart';

/// 9-E14: ke mana sebuah pintasan membawa. Yang tidak disebut di
/// `jalankanTujuan` dijalankan halamannya sendiri (menggulir ke isian, mengubah
/// filter).
enum JenisTujuan {
  notifikasi,

  /// Tab Jelajah dengan chip "KRS saya" menyala.
  sirkelKrs,
  simpananSirkel,
  simpananMateri,

  /// Halaman Jelajah: KRS saya + masih ada kursi.
  tampilkanMuat,
  aturUlangFilter,

  /// [TujuanPintasan.id] = id materi.
  bacaMateri,
  detailMateri,

  /// [TujuanPintasan.id] = id sirkel.
  detailSirkel,

  /// [TujuanPintasan.id] = nama mata kuliah.
  cariSirkel,

  /// [TujuanPintasan.id] = id lencana.
  lencana,

  /// [TujuanPintasan.id] = nama isian ([IsianSirkel] atau [IsianPengajuan]).
  isian,

  /// 9-R24: sheet "Pilih avatar".
  pilihAvatar,

  /// 9-R24: hanya menutup panelnya.
  nanti,
}

@immutable
class TujuanPintasan {
  const TujuanPintasan(this.jenis, [this.id]);

  final JenisTujuan jenis;
  final String? id;

  @override
  bool operator ==(Object other) =>
      other is TujuanPintasan && other.jenis == jenis && other.id == id;

  @override
  int get hashCode => Object.hash(jenis, id);

  @override
  String toString() => 'TujuanPintasan(${jenis.name}, $id)';
}

/// 9-E14: satu tombol di panel pintasan.
@immutable
class AksiPintasan {
  const AksiPintasan(this.label, this.ikon, this.tujuan);

  final String label;
  final IconData ikon;
  final TujuanPintasan tujuan;
}

/// 9-E14: yang dikatakan maskot di sebuah halaman: satu kalimat pendek dan paling
/// banyak [maksAksi] jalan pintas. Tidak menyimpan apa pun; dihitung ulang setiap
/// kali maskotnya diketuk.
///
/// Dasar: Hick's law — paling banyak tiga pilihan, dan hanya yang belum terlihat
/// di layar itu.
@immutable
class PintasanMaskot {
  const PintasanMaskot(
    this.kalimat, {
    this.aksi = const [],
    this.ikon = Icons.lightbulb_outline,
    this.raut = RautMaskot.senang,
    this.sapaan,
  });

  final String kalimat;
  final List<AksiPintasan> aksi;

  /// Ikon di ujung kanan kapsulnya, dan raut maskot saat mengatakannya.
  final IconData ikon;
  final RautMaskot raut;

  /// 9-J14: tidak null = cukup penting untuk disampaikan tanpa diketuk, sekali
  /// untuk setiap kunci ini.
  final String? sapaan;

  static const maksAksi = 3;
}

/// Halaman yang menyediakan pintasannya sendiri (LingkupPintasan).
abstract interface class SumberPintasan {
  /// 9-R16: true = halamannya daftar kartu yang bisa lama ditelusuri.
  bool get daftarKartu;

  PintasanMaskot hitung();
  void jalankan(TujuanPintasan tujuan);
}

// ---------------- Akun baru ----------------

/// 9-R24: ditawarkan sekali, setelah tur akun baru ditutup.
///
/// Dasar: Self-Determination Theory (otonomi) — identitasnya dipilih sendiri, dan
/// menolaknya semudah menerimanya.
const pintasanPilihAvatar = PintasanMaskot(
  MaskotStrings.tawaranAvatar,
  ikon: Icons.face_outlined,
  aksi: [
    AksiPintasan(
      MaskotStrings.pilihAvatar,
      Icons.edit_outlined,
      TujuanPintasan(JenisTujuan.pilihAvatar),
    ),
    AksiPintasan(
      MaskotStrings.nantiSaja,
      Icons.schedule,
      TujuanPintasan(JenisTujuan.nanti),
    ),
  ],
);

// ---------------- Tab ----------------

/// Beranda. [adaSirkelKrs] = ada sirkel mendatang untuk mata kuliah KRS-nya.
PintasanMaskot pintasanBeranda({
  required int belumDibaca,
  required bool adaSirkelKrs,
  required int sirkelTersimpan,
  required int materiTersimpan,
}) => PintasanMaskot(
  belumDibaca > 0
      ? NotifikasiStrings.kabarBelumDibaca(belumDibaca)
      : MaskotStrings.beranda,
  ikon: belumDibaca > 0 ? Icons.notifications_none : Icons.lightbulb_outline,
  raut: belumDibaca > 0 ? RautMaskot.kabar : RautMaskot.senang,
  aksi: [
    if (belumDibaca > 0)
      const AksiPintasan(
        MaskotStrings.bukaNotifikasi,
        Icons.notifications_none,
        TujuanPintasan(JenisTujuan.notifikasi),
      ),
    if (adaSirkelKrs)
      const AksiPintasan(
        MaskotStrings.sirkelKrs,
        Icons.school_outlined,
        TujuanPintasan(JenisTujuan.sirkelKrs),
      ),
    if (sirkelTersimpan > 0)
      _simpananSirkel
    else if (materiTersimpan > 0)
      _simpananMateri,
  ],
);

const _simpananSirkel = AksiPintasan(
  MaskotStrings.simpanan,
  Icons.bookmark_border,
  TujuanPintasan(JenisTujuan.simpananSirkel),
);
const _simpananMateri = AksiPintasan(
  MaskotStrings.simpanan,
  Icons.bookmark_border,
  TujuanPintasan(JenisTujuan.simpananMateri),
);

/// Sirkel KRS yang masih muat di jadwal: belum mulai, ada kursi, belum diikuti,
/// dan tidak bentrok dengan sesi lain.
int hitungSirkelMuat(
  List<Sirkel> mendatang, {
  required Set<String> krs,
  required DateTime sekarang,
  required bool Function(String id) diikuti,
  required Sirkel? Function(Sirkel sirkel) bentrok,
}) => mendatang
    .where(
      (s) =>
          krs.contains(s.mataKuliah) &&
          s.waktuMulai.isAfter(sekarang) &&
          !s.penuh &&
          !s.dibatalkan &&
          !diikuti(s.id) &&
          bentrok(s) == null,
    )
    .length;

/// Jelajah. [sudahDitampilkan] = saringan "Tampilkan" memang sedang menyala;
/// [bisaAturUlang] = ada filter dan belum ada tombol yang sama di layar.
PintasanMaskot pintasanJelajah({
  required int muat,
  required bool sudahDitampilkan,
  required bool bisaAturUlang,
  required int sirkelTersimpan,
}) => PintasanMaskot(
  muat > 0 ? MaskotStrings.sirkelMuat(muat) : MaskotStrings.jelajah,
  aksi: [
    if (muat > 0 && !sudahDitampilkan)
      // Bukan "Tampilkan": hasilnya boleh lebih banyak dari angka di kalimatnya,
      // karena bentrok & yang sudah diikuti bukan saringan.
      const AksiPintasan(
        MaskotStrings.sirkelKrs,
        Icons.event_available_outlined,
        TujuanPintasan(JenisTujuan.tampilkanMuat),
      ),
    if (bisaAturUlang)
      const AksiPintasan(
        MaskotStrings.aturUlangFilter,
        Icons.filter_alt_off_outlined,
        TujuanPintasan(JenisTujuan.aturUlangFilter),
      ),
    if (sirkelTersimpan > 0) _simpananSirkel,
  ],
);

/// Ruang materi. [bacaan] = materi yang terakhir dibaca & belum selesai, yang akan
/// dilanjutkan di [bagian] (mulai 0).
PintasanMaskot pintasanRuangMateri({
  Materi? bacaan,
  int bagian = 0,
  required int materiTersimpan,
}) => PintasanMaskot(
  bacaan == null
      ? MaskotStrings.ruangMateri
      : MaskotStrings.sampaiBagian(bagian + 1, bacaan.judul),
  ikon: Icons.menu_book_outlined,
  aksi: [
    if (bacaan != null)
      AksiPintasan(
        MaskotStrings.lanjutBaca,
        Icons.play_arrow_outlined,
        TujuanPintasan(JenisTujuan.bacaMateri, bacaan.id),
      ),
    if (materiTersimpan > 0) _simpananMateri,
  ],
);

/// Profil: lencana yang sudah dimulai dan paling dekat didapat.
PintasanMaskot pintasanProfil(
  List<ProgresLencana> lencana,
  StatusMentor status,
) {
  for (final p in lencana) {
    // nilai ≥ 1: "Tinggal 1 lagi" tidak berarti bila belum dimulai (9-R12).
    if (p.didapat || p.nilai < 1) continue;
    final aksi = aksiLencana(p.id, status);
    if (aksi == null) continue;
    return PintasanMaskot(
      MaskotStrings.menujuLencana(p.target - p.nilai, p.lencana.nama),
      ikon: p.lencana.ikon,
      aksi: [
        AksiPintasan(
          aksi.label,
          aksi.ikon,
          TujuanPintasan(JenisTujuan.lencana, p.id),
        ),
      ],
    );
  }
  return const PintasanMaskot(MaskotStrings.profil);
}

// ---------------- Detail sirkel ----------------

/// Detail sirkel. [diikuti] termasuk sirkel yang ia pandu sendiri ([dipandu]).
/// [bentrok] = sesi lain yang bertabrakan; hanya berarti selama sirkelnya masih
/// bisa diikuti, dan disapa sekali untuk setiap [pembukaan] halamannya (9-J19).
/// [materiId] = materi mata kuliah itu, bila ada.
PintasanMaskot pintasanDetailSirkel(
  Sirkel sirkel, {
  required String pembukaan,
  required DateTime sekarang,
  required bool diikuti,
  bool dipandu = false,
  Sirkel? bentrok,
  String? materiId,
}) {
  final materi = [
    if (materiId != null)
      AksiPintasan(
        MaskotStrings.bacaMaterinya,
        Icons.menu_book_outlined,
        TujuanPintasan(JenisTujuan.detailMateri, materiId),
      ),
  ];
  final belumMulai = sirkel.waktuMulai.isAfter(sekarang) && !sirkel.dibatalkan;
  if (belumMulai && !diikuti && bentrok != null) {
    return PintasanMaskot(
      MaskotStrings.bentrok(
        ringkasJudul(bentrok.judul),
        formatJamMenit(bentrok.waktuMulai),
      ),
      ikon: Icons.event_busy_outlined,
      raut: RautMaskot.cemas,
      sapaan: 'bentrok-$pembukaan',
      aksi: [
        AksiPintasan(
          MaskotStrings.lihatSesiItu,
          Icons.event_outlined,
          TujuanPintasan(JenisTujuan.detailSirkel, bentrok.id),
        ),
        ...materi,
      ],
    );
  }
  return PintasanMaskot(
    belumMulai && dipandu
        ? MaskotStrings.siapkanBahan
        : belumMulai && diikuti
        ? MaskotStrings.siapkanSesi
        : belumMulai && !sirkel.penuh
        ? MaskotStrings.jadwalKosong
        : materi.isNotEmpty
        ? MaskotStrings.materiSiap
        : MaskotStrings.sirkelLain,
    ikon: belumMulai && !diikuti && !sirkel.penuh
        ? Icons.event_available_outlined
        : Icons.lightbulb_outline,
    aksi: materi,
  );
}

/// Materi [mataKuliah] yang paling berguna dibuka: yang belum selesai dibaca,
/// atau yang pertama; null bila mata kuliah itu belum punya materi.
String? materiUntuk(
  String mataKuliah,
  List<Materi> materi, {
  required bool Function(String id) selesai,
}) {
  final cocok = [
    for (final m in materi)
      if (m.mataKuliah == mataKuliah) m.id,
  ];
  for (final id in cocok) {
    if (!selesai(id)) return id;
  }
  return cocok.firstOrNull;
}

/// Judul sirkel di dalam kalimat maskot, agar jam di belakangnya tidak pernah
/// terpotong.
String ringkasJudul(String judul) => judul.length <= _maksJudul
    ? judul
    : '${judul.substring(0, _maksJudul - 1).trimRight()}…';
const _maksJudul = 24;

// ---------------- Detail materi & Pembaca ----------------

/// Detail materi & Pembaca. [bagian] = yang sedang atau akan dibaca (mulai 0);
/// [belumDibaca] = semua yang belum (9-E20); [adaSirkel] = ada sirkel mendatang
/// untuk mata kuliahnya.
PintasanMaskot pintasanBacaan(
  Materi materi, {
  required int bagian,
  required List<int> belumDibaca,
  required bool dibuka,
  required bool selesai,
  required bool adaSirkel,
}) => PintasanMaskot(
  selesai
      ? MaskotStrings.sudahTuntas
      : dibuka
      ? MaskotStrings.sisaBaca(
          bagian + 1,
          materi.jumlahBagian,
          menitSisaBaca(materi, belumDibaca),
        )
      : MaskotStrings.belumDibaca,
  ikon: Icons.menu_book_outlined,
  aksi: [
    if (adaSirkel)
      AksiPintasan(
        MaskotStrings.cariSirkelnya,
        Icons.groups_outlined,
        TujuanPintasan(JenisTujuan.cariSirkel, materi.mataKuliah),
      ),
  ],
);

/// Perkiraan menit untuk membaca bagian yang [belumDibaca] (indeks mulai 0),
/// dengan kecepatan yang sama dengan [Materi.menitBaca]. Ringkasannya berada di
/// bagian terakhir.
int menitSisaBaca(Materi materi, List<int> belumDibaca) {
  var kata = 0;
  for (final teks in [
    for (final i in belumDibaca)
      if (i < materi.bagian.length) ...materi.bagian[i].semuaTeks,
    if (belumDibaca.contains(materi.jumlahBagian - 1)) ...materi.ringkasan,
  ]) {
    kata += teks.split(RegExp(r'\s+')).where((k) => k.isNotEmpty).length;
  }
  return (kata / Materi.kataPerMenit).ceil().clamp(1, materi.menitBaca);
}

// ---------------- Form ----------------

/// Isian wajib Buat Sirkel, urut dari atas.
enum IsianSirkel {
  mataKuliah(MaskotStrings.isianMataKuliah, Icons.menu_book_outlined),
  judul(MaskotStrings.isianJudul, Icons.edit_outlined),
  deskripsi(MaskotStrings.isianDeskripsi, Icons.notes),
  lokasi(MaskotStrings.isianLokasi, Icons.place_outlined),
  tanggal(MaskotStrings.isianTanggal, Icons.event_outlined),
  jam(MaskotStrings.isianJam, Icons.schedule);

  const IsianSirkel(this.nama, this.ikon);

  /// Nama di tengah kalimat.
  final String nama;
  final IconData ikon;
}

/// Buat Sirkel: [kurang] = isian wajib yang belum benar, urut dari atas. Tepat
/// satu tersisa → layak disapa, sekali untuk setiap [pembukaan] form.
PintasanMaskot pintasanBuatSirkel(
  Set<IsianSirkel> kurang, {
  required String pembukaan,
}) => _pintasanForm([
  for (final i in IsianSirkel.values)
    if (kurang.contains(i))
      // Tanggal & jam dipilih berdampingan: satu "jadwal".
      if (i == IsianSirkel.tanggal && kurang.contains(IsianSirkel.jam))
        (MaskotStrings.isianJadwal, i.ikon, i.name)
      else if (i != IsianSirkel.jam || !kurang.contains(IsianSirkel.tanggal))
        (i.nama, i.ikon, i.name),
], sapaan: kurang.length == 1 ? 'form-$pembukaan' : null);

/// Isian & syarat Pengajuan mentor (kedua tahapnya), urut dari atas.
enum IsianPengajuan {
  hari(MaskotStrings.isianHari, Icons.event_available_outlined),
  alasan(MaskotStrings.isianAlasan, Icons.edit_note),
  transkrip(MaskotStrings.isianTranskrip, Icons.upload_file),
  setujuData(MaskotStrings.isianPersetujuan, Icons.check_box_outlined),
  mataKuliah(MaskotStrings.isianMataKuliah, Icons.menu_book_outlined),
  setujuSk(MaskotStrings.isianPersetujuan, Icons.rule);

  const IsianPengajuan(this.nama, this.ikon);

  final String nama;
  final IconData ikon;
}

/// Pengajuan mentor: [kurang] di tahap yang sedang terbuka.
PintasanMaskot pintasanPengajuan(Set<IsianPengajuan> kurang) => _pintasanForm([
  for (final i in IsianPengajuan.values)
    if (kurang.contains(i)) (i.nama, i.ikon, i.name),
]);

PintasanMaskot _pintasanForm(
  List<(String nama, IconData ikon, String id)> kurang, {
  String? sapaan,
}) => PintasanMaskot(
  kurang.isEmpty
      ? MaskotStrings.formLengkap
      : kurang.length > PintasanMaskot.maksAksi
      ? MaskotStrings.masihKosong(kurang.length)
      : MaskotStrings.tinggal([for (final (nama, _, _) in kurang) nama]),
  ikon: kurang.isEmpty ? Icons.done_all : Icons.edit_note,
  sapaan: sapaan,
  aksi: [
    for (final (nama, ikon, id) in kurang.take(PintasanMaskot.maksAksi))
      AksiPintasan(
        MaskotStrings.isi(nama),
        ikon,
        TujuanPintasan(JenisTujuan.isian, id),
      ),
  ],
);

// ---------------- Sesi yang segera mulai ----------------

/// 9-J14: sesi yang mulai paling lama [batasSesiSegera] lagi, untuk halaman yang
/// tidak menampilkannya ([sudahTampil]); null bila tidak ada.
PintasanMaskot? pintasanSesiSegera(
  List<Sesi> jadwal, {
  required DateTime sekarang,
  required Sirkel? Function(String id) cariSirkel,
  required bool Function(String sirkelId) sudahTampil,
}) {
  Sesi? segera;
  for (final s in jadwal) {
    final sisa = s.waktu.difference(sekarang);
    if (sisa <= Duration.zero || sisa > batasSesiSegera) continue;
    if (segera == null || s.waktu.isBefore(segera.waktu)) segera = s;
  }
  final sirkel = segera == null ? null : cariSirkel(segera.sirkelId);
  if (segera == null || sirkel == null || sudahTampil(sirkel.id)) return null;
  // Dibulatkan ke atas, jadi tidak pernah "0 menit lagi".
  final menit = (segera.waktu.difference(sekarang).inSeconds / 60).ceil();
  return PintasanMaskot(
    MaskotStrings.sesiSegera(ringkasJudul(sirkel.judul), menit),
    ikon: Icons.schedule,
    raut: RautMaskot.kabar,
    sapaan: 'sesi-${sirkel.id}',
    aksi: [
      AksiPintasan(
        MaskotStrings.lihatSesiItu,
        Icons.event_outlined,
        TujuanPintasan(JenisTujuan.detailSirkel, sirkel.id),
      ),
    ],
  );
}

const batasSesiSegera = Duration(hours: 1);

// ---------------- Halaman lain ----------------

/// Sapaan halaman yang tidak punya pintasan, dari nama route-nya; null = sapaan
/// umum (jumlah kabar yang belum dibaca).
String? sapaanLayar(String? rute, {required int belumDibaca}) => switch (rute) {
  AppRoutes.notifikasi => MaskotStrings.notifikasi,
  _ when belumDibaca > 0 => null,
  AppRoutes.sirkelSaya => MaskotStrings.sirkelSaya,
  AppRoutes.simpanan => MaskotStrings.layarSimpanan,
  AppRoutes.pengaturan => MaskotStrings.pengaturan,
  AppRoutes.bantuan || AppRoutes.panduan => MaskotStrings.bantuan,
  AppRoutes.denah => MaskotStrings.denah,
  _ => null,
};
