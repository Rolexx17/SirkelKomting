import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart' show CupertinoContextMenuAction;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sirkel_mobile/core/constants/app_assets.dart';
import 'package:sirkel_mobile/core/constants/app_motion.dart';
import 'package:sirkel_mobile/core/constants/app_sizes.dart';
import 'package:sirkel_mobile/core/constants/app_strings.dart';
import 'package:sirkel_mobile/core/theme/app_theme.dart';
import 'package:sirkel_mobile/core/theme/bahan_isi.dart';
import 'package:sirkel_mobile/core/theme/perilaku_gulir.dart';
import 'package:sirkel_mobile/core/theme/rute_zoom.dart';
import 'package:sirkel_mobile/core/theme/warna_sirkel.dart';
import 'package:sirkel_mobile/core/utils/responsive.dart';
import 'package:sirkel_mobile/data/dummy/akademik_data.dart';
import 'package:sirkel_mobile/data/dummy/akun_data.dart';
import 'package:sirkel_mobile/data/dummy/dummy_data.dart';
import 'package:sirkel_mobile/data/dummy/kurikulum_data.dart';
import 'package:sirkel_mobile/data/dummy/sirkel_data.dart';
import 'package:sirkel_mobile/data/models/akun.dart';
import 'package:sirkel_mobile/data/models/app_user.dart';
import 'package:sirkel_mobile/data/models/bagian_materi.dart';
import 'package:sirkel_mobile/data/models/data_akademik.dart';
import 'package:sirkel_mobile/data/models/mata_kuliah.dart';
import 'package:sirkel_mobile/data/models/materi.dart';
import 'package:sirkel_mobile/data/models/notifikasi.dart';
import 'package:sirkel_mobile/data/models/pesan_singkat.dart';
import 'package:sirkel_mobile/data/models/sesi.dart';
import 'package:sirkel_mobile/data/models/sirkel.dart';
import 'package:sirkel_mobile/data/util/waktu_data.dart';
import 'package:sirkel_mobile/features/beranda/beranda_strings.dart';
import 'package:sirkel_mobile/features/beranda/widgets/hari_ini_card.dart';
import 'package:sirkel_mobile/features/beranda/widgets/lanjut_baca_card.dart';
import 'package:sirkel_mobile/features/buat_sirkel/buat_sirkel_screen.dart';
import 'package:sirkel_mobile/features/buat_sirkel/buat_sirkel_strings.dart';
import 'package:sirkel_mobile/features/buat_sirkel/buka_buat_sirkel.dart';
import 'package:sirkel_mobile/features/buat_sirkel/sampul_picker_sheet.dart';
import 'package:sirkel_mobile/features/jelajah/filter_sheet.dart';
import 'package:sirkel_mobile/features/jelajah/jelajah_screen.dart';
import 'package:sirkel_mobile/features/jelajah/jelajah_strings.dart';
import 'package:sirkel_mobile/features/maskot/fakta_maskot.dart';
import 'package:sirkel_mobile/features/maskot/jadwal_fakta.dart';
import 'package:sirkel_mobile/features/maskot/maskot_strings.dart';
import 'package:sirkel_mobile/features/maskot/pintasan_maskot.dart';
import 'package:sirkel_mobile/features/materi/detail_materi_screen.dart';
import 'package:sirkel_mobile/features/materi/materi_strings.dart';
import 'package:sirkel_mobile/features/materi/pembaca_materi_screen.dart';
import 'package:sirkel_mobile/features/materi/ruang_materi_screen.dart';
import 'package:sirkel_mobile/features/materi/widgets/isi_bagian_materi.dart';
import 'package:sirkel_mobile/features/materi/widgets/materi_tuntas_sheet.dart';
import 'package:sirkel_mobile/features/notifikasi/notifikasi_screen.dart';
import 'package:sirkel_mobile/features/notifikasi/notifikasi_strings.dart';
import 'package:sirkel_mobile/features/notifikasi/widgets/banner_kabar.dart';
import 'package:sirkel_mobile/features/profil/pengajuan_mentor_screen.dart';
import 'package:sirkel_mobile/features/profil/lencana_progres.dart';
import 'package:sirkel_mobile/features/profil/profil_strings.dart';
import 'package:sirkel_mobile/features/profil/simpanan_screen.dart';
import 'package:sirkel_mobile/features/profil/widgets/semua_lencana_sheet.dart';
import 'package:sirkel_mobile/features/shell/info_singkat.dart';
import 'package:sirkel_mobile/features/shell/main_shell.dart';
import 'package:sirkel_mobile/features/sirkel/detail_sirkel_screen.dart';
import 'package:sirkel_mobile/features/sirkel/profil_mentor_sheet.dart';
import 'package:sirkel_mobile/features/sirkel/sirkel_strings.dart';
import 'package:sirkel_mobile/features/sirkel/widgets/lingkaran_kursi.dart';
import 'package:sirkel_mobile/features/sirkel_saya/jadwal_util.dart';
import 'package:sirkel_mobile/features/sirkel_saya/sirkel_saya_strings.dart';
import 'package:sirkel_mobile/features/tur/tur_kunci.dart';
import 'package:sirkel_mobile/routes/app_routes.dart';
import 'package:sirkel_mobile/shared/widgets/alas_kaca.dart';
import 'package:sirkel_mobile/shared/widgets/angka_berjalan.dart';
import 'package:sirkel_mobile/shared/widgets/app_text_field.dart';
import 'package:sirkel_mobile/shared/widgets/bar_aksi_bawah.dart';
import 'package:sirkel_mobile/shared/widgets/bar_mengambang.dart';
import 'package:sirkel_mobile/shared/widgets/cincin_progres.dart';
import 'package:sirkel_mobile/shared/widgets/cover_image.dart';
import 'package:sirkel_mobile/shared/widgets/empty_state.dart';
import 'package:sirkel_mobile/shared/widgets/gerak_diam.dart';
import 'package:sirkel_mobile/shared/widgets/judul_besar.dart';
import 'package:sirkel_mobile/shared/widgets/ketuk_tutup_keyboard.dart';
import 'package:sirkel_mobile/shared/widgets/ketuk_mengecil.dart';
import 'package:sirkel_mobile/shared/widgets/ikon_simpan.dart';
import 'package:sirkel_mobile/shared/widgets/ilustrasi_kursi.dart';
import 'package:sirkel_mobile/shared/widgets/kaca_buram.dart';
import 'package:sirkel_mobile/shared/widgets/jalur_status.dart';
import 'package:sirkel_mobile/shared/widgets/kaca_isi.dart';
import 'package:sirkel_mobile/shared/widgets/kartu_kaca.dart';
import 'package:sirkel_mobile/shared/widgets/kata_utuh.dart';
import 'package:sirkel_mobile/shared/widgets/konfeti.dart';
import 'package:sirkel_mobile/shared/widgets/label_status.dart';
import 'package:sirkel_mobile/shared/widgets/latar_buram.dart';
import 'package:sirkel_mobile/shared/widgets/lingkup_pintasan.dart';
import 'package:sirkel_mobile/shared/widgets/maskot_sirkel.dart';
import 'package:sirkel_mobile/shared/widgets/materi_card.dart';
import 'package:sirkel_mobile/shared/widgets/mode_badge.dart';
import 'package:sirkel_mobile/shared/widgets/momen_sukses.dart';
import 'package:sirkel_mobile/shared/widgets/rumah_maskot.dart';
import 'package:sirkel_mobile/shared/widgets/sirkel_card.dart';
import 'package:sirkel_mobile/shared/widgets/tombol_kaca.dart';
import 'package:sirkel_mobile/shared/widgets/tombol_proses.dart';
import 'package:sirkel_mobile/shared/widgets/ubin_stat.dart';
import 'package:sirkel_mobile/shared/widgets/user_avatar.dart';
import 'package:sirkel_mobile/state/auth_provider.dart';
import 'package:sirkel_mobile/state/materi_provider.dart';
import 'package:sirkel_mobile/state/notifikasi_provider.dart';
import 'package:sirkel_mobile/state/pengaturan_provider.dart';
import 'package:sirkel_mobile/state/provider_aplikasi.dart';
import 'package:sirkel_mobile/state/sirkel_provider.dart';

import 'bantuan_gerak.dart';

/// NIM akun demo kakak tingkat (angkatan 2023, Teknik Informatika): Kalkulus I A,
/// B. Inggris Akademik A-, Basis Data B (nilai lain deterministik dari NIM).
final nimKakakTingkat = AkunData.kakakTingkat.nim;

/// NIM mahasiswa baru angkatan 2026 (Sistem Informasi) yang belum terdaftar.
const nimMahasiswaBaru = '261200123';

/// Acuan waktu tetap untuk test syarat semester: Senin, 7 Desember 2026.
final desember2026 = DateTime(2026, 12, 7, 9);

/// 7: akun uji daftar baru semester lanjut (TI angkatan 2024 dan Manajemen
/// angkatan 2023). Semesternya dihitung dari data akademik, tidak ditulis tetap.
const akunUjiLanjut = [
  (nama: 'Uji Informatika', nim: '241100123', email: 'ti2024.uji@kampus.ac.id'),
  (nama: 'Uji Manajemen', nim: '232100045', email: 'mn2023.uji@kampus.ac.id'),
];

/// Mendaftarkan akun uji [akun] (menjadi pengguna aktif).
void daftarAkunUji(({String nama, String nim, String email}) akun) {
  final hasil = DummyData.daftarAkun(
    nama: akun.nama,
    nim: akun.nim,
    email: akun.email,
    kataSandi: 'rahasia1',
  );
  expect(hasil, HasilDaftar.berhasil, reason: akun.nim);
}

/// 7-E2: MateriProvider uji yang daftar materinya tidak memuat mata kuliah KRS
/// pengguna aktif, agar keadaan kosong "KRS saya" tetap bisa diuji setelah
/// semua mata kuliah bersirkel punya materi.
class _MateriTanpaKrs extends MateriProvider {
  @override
  List<Materi> get semua => [
    for (final m in super.semua)
      if (!DummyData.mataKuliahKrs.contains(m.mataKuliah)) m,
  ];
}

/// 7-E1: mata kuliah kurikulum yang dipandu sirkel [s], dicari lewat prodi
/// mentornya; mata kuliah bernama sama di prodi lain tidak ikut terhitung.
MataKuliah mataKuliahSirkel(Sirkel s) =>
    KurikulumData.cari(s.mataKuliah, prodi: s.mentor.prodi)!;

/// Rekomendasi Beranda pengguna aktif dengan logika yang sama seperti Beranda:
/// sirkel mendatang di mata kuliah KRS, belum diikuti, dan belum penuh.
List<Sirkel> rekomendasiBeranda() {
  final krs = DummyData.mataKuliahKrs;
  return [
    for (final s in DummyData.sirkelMendatang())
      if (krs.contains(s.mataKuliah) &&
          !DummyData.sudahGabung(s.id) &&
          !s.penuh)
        s,
  ];
}

/// 9-E20: seperti membaca materi [id] dari awal sampai membuka bagian
/// ke-[bagian] (mulai 0): bagian sebelumnya sudah dibaca, bagian itu belum.
void bacaSampai(String id, int bagian) {
  for (var i = 0; i < bagian; i++) {
    DummyData.tandaiBagianDibaca(id, i);
  }
  DummyData.catatBagianMateri(id, bagian);
}

/// Membungkus [widget] dengan semua provider aplikasi. Bawaan: Nadia sudah masuk.
Widget pasangDenganProvider(Widget widget, {bool sudahMasuk = true}) =>
    ProviderAplikasi(sudahMasuk: sudahMasuk, child: widget);

/// Menjadikan akun demo kakak tingkat pengguna aktif (memenuhi syarat mentor).
void masukSebagaiKakakTingkat() =>
    DummyData.aktifkanAkunUntukTes(AkunData.kakakTingkat.email);

/// Waktu sesi sirkel baru di test: besok pukul 16.00.
DateTime besokJam16() {
  final s = DateTime.now();
  return DateTime(s.year, s.month, s.day + 1, 16);
}

/// 9-E1: waktu sirkel buatan helper: besok pukul 13.00. Besok 16.00 dipakai
/// s3 yang diikuti Nadia, dan sejak 9-E1 penjaga tambahSirkel juga menolak
/// bentrok dengan sesi yang diikuti (bukan hanya yang dipandu).
DateTime besokJam13() {
  final s = DateTime.now();
  return DateTime(s.year, s.month, s.day + 1, 13);
}

/// Sirkel Kalkulus I baru (besok 13.00) dengan pengguna aktif sebagai mentor
/// terverifikasi. Mengembalikan id barunya.
String buatSirkelKalkulus({
  String judul = 'Latihan Integral',
  SirkelProvider? provider,
}) {
  DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
  return (provider ?? SirkelProvider())
      .tambahSirkel(
        mataKuliah: 'Kalkulus I',
        judul: judul,
        deskripsi: 'Latihan soal integral tak tentu bersama-sama.',
        mode: ModeBelajar.online,
        lokasi: 'Zoom',
        waktuMulai: besokJam13(),
        kuota: 6,
        cover: DummyData.cariSirkel('s1')!.cover,
      )
      .id!;
}

/// SirkelProvider yang tersambung ke NotifikasiProvider (seperti di aplikasi).
SirkelProvider sirkelDenganNotifikasi() =>
    SirkelProvider(notifikasi: NotifikasiProvider());

/// Mengisi Tanggal (DatePicker, langsung OK = besok) dan Jam mulai
/// (TimePicker, langsung OK = 16.00) di form Buat Sirkel.
Future<void> isiTanggalDanJam(WidgetTester tester) async {
  for (final label in [BuatSirkelStrings.tanggal, BuatSirkelStrings.jam]) {
    final kolom = find.text(label);
    await Scrollable.ensureVisible(tester.element(kolom), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(kolom, warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }
}

/// 7.5: HP landscape Pixel 8 (ukuran logis), menggantikan 932×430.
const _hpLandscape = Size(915, 412);

/// 7.5: padding sistem HP (status bar di atas, nav bar di bawah), logis.
const _paddingSistem = 24.0;

/// 7.5b: tinggi keyboard tiruan (logis), mendekati Gboard di Pixel 8:
/// HP potret 300, HP landscape 200.
const _tinggiKeyboardPotret = 300.0;
const _tinggiKeyboardLandscape = 200.0;

/// 7.5b: tinggi keyboard tiruan untuk layar [ukuran] (landscape bila lebar >
/// tinggi).
double _tinggiKeyboardUntuk(Size ukuran) => ukuran.width > ukuran.height
    ? _tinggiKeyboardLandscape
    : _tinggiKeyboardPotret;

/// 6.5/7.5: empat ukuran uji render (HP potret, HP landscape Pixel 8, tablet,
/// desktop). Ukuran HP diberi padding sistem lewat [_aturLayarUji].
const _ukuranRender = [
  Size(360, 800),
  _hpLandscape,
  Size(768, 1024),
  Size(1280, 800),
];

/// 7.5: mengatur layar uji seperti perangkat nyata. Ukuran HP (sisi
/// terpendek < 600) diberi padding sistem atas & bawah [_paddingSistem];
/// tablet dan desktop tanpa padding. Dikembalikan oleh `tester.view.reset`.
void _aturLayarUji(WidgetTester tester, Size ukuran) {
  tester.view.physicalSize = ukuran;
  tester.view.devicePixelRatio = 1.0;
  final sistem = ukuran.shortestSide < 600
      ? const FakeViewPadding(top: _paddingSistem, bottom: _paddingSistem)
      : const FakeViewPadding();
  tester.view.padding = sistem;
  tester.view.viewPadding = sistem;
}

/// 7.5/7.5b: keyboard tiruan setinggi [tinggi] (bawaan mengikuti orientasi,
/// lihat [_tinggiKeyboardUntuk]). Seperti di HP nyata, nav bar tertutup keyboard
/// (padding bawah 0, viewPadding tetap) dan status bar tetap ada (padding atas
/// [_paddingSistem]). Mengembalikan tinggi keyboard yang dipakai (logis).
double _aturKeyboardTiruan(WidgetTester tester, {double? tinggi}) {
  final dpr = tester.view.devicePixelRatio;
  final keyboard =
      tinggi ?? _tinggiKeyboardUntuk(tester.view.physicalSize / dpr);
  tester.view.viewInsets = FakeViewPadding(bottom: keyboard * dpr);
  tester.view.padding = FakeViewPadding(top: _paddingSistem * dpr);
  tester.view.viewPadding = FakeViewPadding(
    top: _paddingSistem * dpr,
    bottom: _paddingSistem * dpr,
  );
  addTearDown(tester.view.resetViewInsets);
  addTearDown(tester.view.resetPadding);
  addTearDown(tester.view.resetViewPadding);
  return keyboard;
}

/// Route yang dibutuhkan layar materi & Buat Sirkel saat uji render (6.5).
final _routesRender = <String, WidgetBuilder>{
  AppRoutes.pembacaMateri: (_) => const PembacaMateriRute(),
  AppRoutes.buatSirkel: (_) => const BuatSirkelScreen(),
  AppRoutes.pengajuanMentor: (_) => const PengajuanMentorScreen(),
};

/// 6.5: memasang layar dari [bangun] di setiap [_ukuranRender] × tema terang &
/// gelap. Sebelum dipasang data direset lalu [sebelum] dipanggil (misalnya
/// menjadikan mentor); sesudahnya [siapkan] dijalankan (misalnya membuka
/// sheet). Setiap kombinasi harus tanpa exception (BOTTOM/RIGHT OVERFLOWED).
/// 7.4b: [label] (opsional) ikut disebut di pesan kegagalan, misalnya id
/// materi dan bagian, agar langsung terlihat layar mana yang bermasalah.
Future<void> _ujiRender(
  WidgetTester tester,
  Widget Function() bangun, {
  Future<void> Function(WidgetTester tester)? siapkan,
  VoidCallback? sebelum,
  String? label,
  List<Size> daftarUkuran = _ukuranRender,
}) async {
  addTearDown(tester.view.reset);
  for (final ukuran in daftarUkuran) {
    for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
      // 6.5b: kosongkan pohon lama dulu. MainShell, Beranda, dan Jelajah
      // memakai GlobalKey static tur (TurKunci); bila pohon baru langsung
      // menggantikan pohon lama dalam satu frame, elemen ber-GlobalKey ikut
      // dipindahkan dan geometri semantics menjadi tidak konsisten.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      DummyData.resetUntukTes();
      sebelum?.call();
      _aturLayarUji(tester, ukuran);
      // Key baru tiap kombinasi → pohon widget & provider dibuat baru.
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: mode,
              home: bangun(),
              routes: _routesRender,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (siapkan != null) await siapkan(tester);
      expect(
        tester.takeException(),
        isNull,
        reason:
            '${label == null ? '' : '$label · '}'
            '${ukuran.width.toInt()}×${ukuran.height.toInt()} ${mode.name}',
      );
    }
  }
}

/// 6.5/7.5: memasang layar di HP landscape 915×412 (+ padding sistem) dengan
/// keyboard tiruan setinggi [_tinggiKeyboardLandscape], memfokuskan [kolom], lalu memastikan kolom tetap terlihat di atas
/// keyboard dan tidak ada overflow.
Future<void> _ujiKeyboard(
  WidgetTester tester,
  Widget Function() bangun,
  Finder kolom, {
  VoidCallback? sebelum,
}) async {
  const ukuran = _hpLandscape;
  // 6.5b: kosongkan pohon lama dulu (GlobalKey static tur, lihat helper
  // render di atas).
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  DummyData.resetUntukTes();
  sebelum?.call();
  _aturLayarUji(tester, ukuran);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    KeyedSubtree(
      key: UniqueKey(),
      child: pasangDenganProvider(
        MaterialApp(
          theme: AppTheme.light(),
          builder: KetukTutupKeyboard.builder,
          home: bangun(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  _aturKeyboardTiruan(tester);
  await tester.pumpAndSettle();

  final target = kolom.first;
  await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
  final teks = find.descendant(of: target, matching: find.byType(EditableText));
  expect(tester.widget<EditableText>(teks).focusNode.hasFocus, isTrue);
  final kotak = tester.getRect(teks);
  expect(kotak.top, greaterThanOrEqualTo(0));
  expect(
    kotak.center.dy,
    lessThanOrEqualTo(ukuran.height - _tinggiKeyboardUntuk(ukuran)),
  );
  expect(tester.takeException(), isNull);
}

/// Menjadikan Nadia mentor Kalkulus I agar form Buat Sirkel bisa dibuka (6.5).
void _jadikanMentor() =>
    DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);

/// 7.3b: Andi (TI 2023, semester lanjut) menjadi mentor Kalkulus I lalu
/// melepasnya, sehingga ia mentor tanpa mata kuliah terverifikasi.
void _mentorTanpaMataKuliah() {
  DummyData.aktifkanAkunUntukTes(AkunData.kakakTingkat.email);
  DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
  expect(
    DummyData.lepasMataKuliahMentor('Kalkulus I'),
    HasilLepasMataKuliah.berhasil,
  );
}

/// Mata kuliah transkrip pengguna aktif yang lolos syarat mentor, dihitung
/// sama seperti layar Pengajuan mentor (DummyData.cekSyaratMentor per mata
/// kuliah).
List<String> lolosSyaratMentor() => [
  for (final mk in DummyData.akademikAktif().transkrip.keys)
    if (DummyData.cekSyaratMentor(mk).lolos) mk,
];

/// 7-E4: materi dan indeks bagian dengan nilai [ukuran] terbesar di seluruh
/// data (misalnya tabel dengan kolom terbanyak atau kode terpanjang), agar
/// uji render tidak menulis id/judul materi secara tetap.
(Materi, int) materiTerbesar(int Function(BagianMateri bagian) ukuran) {
  Materi? terpilih;
  var indeks = 0;
  var maks = -1;
  for (final m in DummyData.semuaMateri) {
    for (final (i, b) in m.bagian.indexed) {
      final u = ukuran(b);
      if (u > maks) {
        maks = u;
        terpilih = m;
        indeks = i;
      }
    }
  }
  return (terpilih!, indeks);
}

/// Panjang baris terpanjang dan jumlah baris potongan kode [b] (0 bila tanpa kode).
int barisKodeTerpanjang(BagianMateri b) =>
    b.kode?.isi.split('\n').map((l) => l.length).reduce(math.max) ?? 0;
int jumlahBarisKode(BagianMateri b) => b.kode?.isi.split('\n').length ?? 0;

// ---------------- 9-E4 (A1): uji font besar ----------------

/// 9-E4: skala teks sistem besar (130%), banyak dipakai pengguna HP.
const _skalaFontBesarE = 1.3;

/// 9-E4: font besar diuji di dua ukuran tersempit: HP potret dan HP
/// landscape Pixel 8 (keduanya dengan padding sistem 24).
const _ukuranFontBesarE = [Size(360, 800), _hpLandscape];

/// 9-E4: true setelah font aplikasi dimuat di isolate file test ini.
var _fontAplikasiDimuatE = false;

/// 9-E4: memuat font aplikasi (Plus Jakarta Sans) sekali per file, pola sama
/// dengan grup 7.1b di buat_sirkel_test. Font bawaan test (1 em per huruf)
/// jauh lebih lebar daripada di HP, sehingga skala 1,3 dengan font itu tidak
/// bermakna. Font yang dimuat berlaku untuk test sesudahnya, jadi grup font
/// besar diletakkan paling akhir file.
Future<void> _muatFontAplikasiE(WidgetTester tester) async {
  if (_fontAplikasiDimuatE) return;
  await tester.runAsync(() async {
    final font = FontLoader(AppTheme.fontFamily);
    for (final berat in const [
      'Regular',
      'Medium',
      'SemiBold',
      'Bold',
      'ExtraBold',
    ]) {
      font.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$berat.ttf'));
    }
    await font.load();
  });
  _fontAplikasiDimuatE = true;
}

/// 9-E4 (A1): uji render dengan font aplikasi dan skala teks 1,3 di
/// [_ukuranFontBesarE] × tema terang & gelap. Memakai [_ujiRender] (pohon
/// dikosongkan dulu, data direset, [sebelum], layar dipasang, [siapkan]
/// membuka sheet/dialog sungguhan), lalu gagal bila ada overflow.
Future<void> _ujiFontBesarE(
  WidgetTester tester,
  String label,
  Widget Function() bangun, {
  Future<void> Function(WidgetTester tester)? siapkan,
  VoidCallback? sebelum,
}) async {
  await _muatFontAplikasiE(tester);
  tester.platformDispatcher.textScaleFactorTestValue = _skalaFontBesarE;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await _ujiRender(
    tester,
    bangun,
    siapkan: siapkan,
    sebelum: sebelum,
    daftarUkuran: _ukuranFontBesarE,
    label: 'font 1,3 · $label',
  );
}

/// 9-E4: menggulir setiap Scrollable vertikal yang tampil (atau hanya yang
/// [terakhir], mis. isi sheet/dialog di atas halaman) sampai ujung bawah, agar
/// item yang dibangun lazy ikut di-layout dan diperiksa overflow-nya.
/// Scrollable yang ikut dibuang saat Scrollable lain digulir dilewati.
Future<void> _gulirSampaiUjungE(
  WidgetTester tester, {
  bool terakhir = false,
}) async {
  final vertikal = tester
      .stateList<ScrollableState>(find.byType(Scrollable))
      .where((s) => axisDirectionToAxis(s.axisDirection) == Axis.vertical)
      .toList();
  if (vertikal.isEmpty) return;
  for (final state in terakhir ? [vertikal.last] : vertikal) {
    for (var i = 0; i < _maksLangkahGulirE; i++) {
      if (!state.mounted) break;
      final posisi = state.position;
      if (posisi.pixels >= posisi.maxScrollExtent) break;
      posisi.jumpTo(
        (posisi.pixels + _langkahGulirE).clamp(0.0, posisi.maxScrollExtent),
      );
      await tester.pump();
    }
  }
  await tester.pumpAndSettle();
}

/// 9-E4: jarak satu langkah gulir dan batas langkah [_gulirSampaiUjungE].
const _langkahGulirE = 300.0;
const _maksLangkahGulirE = 60;

void main() {
  // Data DummyData statis; dikembalikan ke kondisi awal sebelum setiap test.
  setUp(DummyData.resetUntukTes);

  group('Responsive.fromWidth (unit test)', () {
    test('599 → compact', () {
      expect(Responsive.fromWidth(599), WindowSize.compact);
    });

    test('600 → medium', () {
      expect(Responsive.fromWidth(600), WindowSize.medium);
    });

    test('839 → medium', () {
      expect(Responsive.fromWidth(839), WindowSize.medium);
    });

    test('840 → expanded', () {
      expect(Responsive.fromWidth(840), WindowSize.expanded);
    });
  });

  group('Iterasi 6 (6-E1): kurikulum & pemetaan NIM', () {
    test('6 prodi, kode mata kuliah unik, semester 1–8 berisi mata kuliah', () {
      expect(KurikulumData.daftarProdi, hasLength(6));
      final kode = KurikulumData.semua.map((m) => m.kode).toList();
      expect(kode.toSet(), hasLength(kode.length));
      for (final prodi in KurikulumData.daftarProdi) {
        for (var s = 1; s <= 8; s++) {
          final daftar = KurikulumData.mataKuliahSemester(prodi, s);
          // Semester 1–6: ±6–8 mata kuliah; semester 7–8 boleh lebih sedikit.
          expect(
            daftar.length,
            s <= 6 ? inInclusiveRange(5, 8) : inInclusiveRange(1, 4),
            reason: '$prodi semester $s',
          );
          expect(daftar.every((m) => m.semester == s), isTrue);
        }
      }
    });

    test('mata kuliah umum dipakai semua prodi dengan nama yang sama', () {
      for (final prodi in KurikulumData.daftarProdi) {
        final s1 = KurikulumData.mataKuliahSemester(
          prodi,
          1,
        ).map((m) => m.nama);
        expect(
          s1,
          containsAll(['Pendidikan Pancasila', 'B. Inggris Akademik']),
        );
      }
    });

    test('sampul mengikuti rumpun mata kuliah', () {
      expect(
        KurikulumData.sampul('Kalkulus I'),
        MataKuliah.sampulRumpun(RumpunMataKuliah.matematika),
      );
      expect(
        KurikulumData.sampul('Basis Data'),
        MataKuliah.sampulRumpun(RumpunMataKuliah.data),
      );
      expect(
        KurikulumData.sampul('B. Inggris Akademik'),
        MataKuliah.sampulRumpun(RumpunMataKuliah.umum),
      );
    });

    test('kode prodi baku dan kode lain dipetakan ke 6 prodi', () {
      expect(AkademikData.prodiNim('231100001'), KurikulumData.ti);
      expect(AkademikData.prodiNim('231200001'), KurikulumData.si);
      expect(AkademikData.prodiNim('231300001'), KurikulumData.bd);
      expect(AkademikData.prodiNim('231400001'), KurikulumData.te);
      expect(AkademikData.prodiNim('232100001'), KurikulumData.mn);
      expect(AkademikData.prodiNim('232200001'), KurikulumData.ak);
      // Kode lain: daftarProdi[kode % 6].
      expect(
        AkademikData.prodiNim('239900001'),
        KurikulumData.daftarProdi[99 % 6],
      );
      expect(AkademikData.prodiNim('230000001'), KurikulumData.ti);
      expect(DummyData.cariDataAkademik('239900001'), isNotNull);
    });

    test('angkatan masa depan dan NIM tidak aktif ditolak dengan pesannya', () {
      expect(
        DummyData.alasanNimDitolak('271100001', sekarang: desember2026),
        AkademikData.pesanAngkatanBelumMulai,
      );
      expect(
        DummyData.cariDataAkademik('271100001', sekarang: desember2026),
        isNull,
      );
      // Angkatan 2018 pada Desember 2026 = semester 17 (> 14).
      expect(
        DummyData.alasanNimDitolak('181100001', sekarang: desember2026),
        AkademikData.pesanNimTidakAktif,
      );
      // Angkatan 2020 = semester 13, masih aktif.
      expect(
        DummyData.alasanNimDitolak('201100001', sekarang: desember2026),
        isNull,
      );
      expect(DummyData.cariDataAkademik('12345'), isNull);
    });

    test('semester berjalan: Ganjil Sep–Feb, Genap Mar–Agu', () {
      expect(semesterSaatIni(2026, desember2026), 1);
      expect(semesterSaatIni(2026, DateTime(2027, 2, 20)), 1);
      expect(semesterSaatIni(2026, DateTime(2027, 3, 1)), 2);
      expect(semesterSaatIni(2026, DateTime(2027, 8, 31)), 2);
      expect(semesterSaatIni(2025, desember2026), 3);
      expect(semesterSaatIni(2024, DateTime(2027, 3, 1)), 6);
      expect(semesterSaatIni(2027, desember2026), 0);
      expect(labelTahunAkademik(desember2026), '2026/2027 Ganjil');
      expect(labelTahunAkademik(DateTime(2027, 3, 1)), '2026/2027 Genap');
    });

    test(
      'KRS = mata kuliah prodi pada semester berjalan (≥ 8 → semester 8)',
      () {
        final baru = DummyData.cariDataAkademik(
          nimMahasiswaBaru,
          sekarang: desember2026,
        )!;
        expect(baru.prodi, KurikulumData.si);
        expect(baru.semester, 1);
        expect(
          baru.krs,
          KurikulumData.mataKuliahSemester(
            KurikulumData.si,
            1,
          ).map((m) => m.nama).toList(),
        );
        expect(baru.krs, contains('Kalkulus I'));

        // Angkatan 2022 pada Desember 2026 = semester 9 → KRS semester 8.
        final akhir = DummyData.cariDataAkademik(
          '221400099',
          sekarang: desember2026,
        )!;
        expect(akhir.semester, 9);
        expect(
          akhir.krs,
          KurikulumData.mataKuliahSemester(
            KurikulumData.te,
            8,
          ).map((m) => m.nama).toList(),
        );
      },
    );

    test(
      'transkrip deterministik semester sebelumnya + IPK dari nilai & SKS',
      () {
        final a = DummyData.cariDataAkademik(
          nimKakakTingkat,
          sekarang: desember2026,
        )!;
        final b = DummyData.cariDataAkademik(
          nimKakakTingkat,
          sekarang: desember2026,
        )!;
        expect(a.semester, 7);
        expect(a.transkrip, b.transkrip);
        // Semua mata kuliah TI semester 1–6 sudah bernilai.
        final ditempuh = [
          for (var s = 1; s < 7; s++)
            ...KurikulumData.mataKuliahSemester(KurikulumData.ti, s),
        ];
        expect(a.transkrip.keys.toSet(), ditempuh.map((m) => m.nama).toSet());
        // Nilai tetap akun demo.
        expect(a.transkrip['Kalkulus I'], 'A');
        expect(a.transkrip['B. Inggris Akademik'], 'A-');
        expect(a.transkrip['Basis Data'], 'B');

        var bobot = 0.0;
        var sks = 0;
        for (final mk in ditempuh) {
          bobot += AkademikData.bobotNilai[a.transkrip[mk.nama]]! * mk.sks;
          sks += mk.sks;
        }
        expect(a.ipk, closeTo(bobot / sks, 0.006));
        expect(a.ipk, inInclusiveRange(2.0, 4.0));
      },
    );

    test('sebaran nilai wajar: mayoritas A/A-/B+/B, sedikit C', () {
      final nilai = [
        for (var i = 0; i < 40; i++)
          for (final mk in KurikulumData.semua.take(30))
            AkademikData.nilaiDeterministik(
              '2211000${i.toString().padLeft(2, '0')}',
              mk.kode,
            ),
      ];
      final baik = nilai
          .where((n) => ['A', 'A-', 'B+', 'B'].contains(n))
          .length;
      final c = nilai.where((n) => n.startsWith('C')).length;
      expect(baik / nilai.length, greaterThan(0.7));
      expect(c / nilai.length, lessThan(0.2));
    });

    test('mahasiswa baru (Nadia): semester 1, transkrip kosong, IPK 0', () {
      final nadia = DummyData.cariDataAkademik(
        '261200017',
        sekarang: desember2026,
      )!;
      expect(nadia.prodi, 'Sistem Informasi');
      expect(nadia.angkatan, 2026);
      expect(nadia.nama, 'Nadia Putri');
      expect(nadia.transkrip, isEmpty);
      expect(nadia.ipk, 0);
    });

    test('mataKuliahKrs Nadia = KRS Sistem Informasi semester berjalan', () {
      expect(DummyData.mataKuliahKrs, DummyData.akademikAktif().krs);
      expect(DummyData.mataKuliahKrs, contains('Pengantar Sistem Informasi'));
    });
  });

  group('Iterasi 6 (6-E1): akun terdaftar', () {
    test('akun contoh: Nadia, kakak tingkat, dan semua mentor terdaftar', () {
      expect(DummyData.nimTerdaftar('261200017'), isTrue);
      expect(DummyData.nimTerdaftar(nimKakakTingkat), isTrue);
      expect(DummyData.nimTerdaftar(nimMahasiswaBaru), isFalse);
      for (final p in AkunData.semuaPengguna.where((p) => p.isMentor)) {
        expect(DummyData.emailTerdaftar(p.email), isTrue, reason: p.nama);
      }
      // Email kakak tingkat tidak dipakai pengguna contoh lain.
      final email = AkunData.semuaPengguna.map((p) => p.email.toLowerCase());
      expect(email.toSet(), hasLength(AkunData.semuaPengguna.length));
      expect(
        DummyData.cariAkunEmail('ANDI.WIJAYA@kampus.ac.id')?.nim,
        nimKakakTingkat,
      );
    });

    test('masuk: email tidak terdaftar, sandi salah, lalu berhasil', () {
      expect(
        DummyData.masuk('siapa@kampus.ac.id', DummyData.kataSandiContoh),
        HasilMasuk.emailTidakTerdaftar,
      );
      expect(
        DummyData.masuk(AkunData.kakakTingkat.email, 'salah123'),
        HasilMasuk.sandiSalah,
      );
      expect(DummyData.penggunaAktif.id, AkunData.nadia.id);

      expect(
        DummyData.masuk(AkunData.kakakTingkat.email, DummyData.kataSandiContoh),
        HasilMasuk.berhasil,
      );
      expect(DummyData.penggunaAktif.nama, 'Andi Wijaya');
      // Data per akun: kakak tingkat tidak membawa sirkel milik Nadia.
      expect(DummyData.sirkelDiikuti, isEmpty);
    });

    test('daftarAkun menolak NIM/email terdaftar, email bukan .ac.id, NIM tidak valid', () {
      HasilDaftar daftar(String nim, String email) => DummyData.daftarAkun(
        nama: 'Budi Santoso',
        nim: nim,
        email: email,
        kataSandi: 'rahasia1',
      );

      expect(
        daftar(nimKakakTingkat, 'budi@kampus.ac.id'),
        HasilDaftar.nimTerdaftar,
      );
      expect(
        daftar(nimMahasiswaBaru, 'NADIA.PUTRI@kampus.ac.id'),
        HasilDaftar.emailTerdaftar,
      );
      expect(
        daftar(nimMahasiswaBaru, 'budi@gmail.com'),
        HasilDaftar.emailTidakValid,
      );
      expect(daftar('12345', 'budi@kampus.ac.id'), HasilDaftar.nimTidakValid);
      expect(DummyData.penggunaAktif.nama, 'Nadia Putri');

      expect(
        daftar(nimMahasiswaBaru, 'budi@kampus.ac.id'),
        HasilDaftar.berhasil,
      );
      expect(DummyData.nimTerdaftar(nimMahasiswaBaru), isTrue);
      // Daftar kedua kalinya dengan data yang sama ditolak.
      expect(
        daftar(nimMahasiswaBaru, 'budi2@kampus.ac.id'),
        HasilDaftar.nimTerdaftar,
      );
    });

    test('daftarAkun: data dari NIM, peserta, tanpa sirkel, jam belajar 0', () {
      final hasil = DummyData.daftarAkun(
        nama: 'Budi Santoso',
        nim: '231100002',
        email: 'budi@kampus.ac.id',
        kataSandi: 'rahasia1',
      );

      expect(hasil, HasilDaftar.berhasil);
      final budi = DummyData.penggunaAktif;
      expect(budi.prodi, 'Teknik Informatika');
      expect(budi.angkatan, '2023');
      expect(budi.avatar, isEmpty);
      expect(DummyData.statusMentor, StatusMentor.peserta);
      expect(DummyData.sirkelDiikuti, isEmpty);
      expect(DummyData.jumlahJamBelajar, 0);
      // Notifikasi milik akun demo Nadia tidak ikut tampil.
      expect(
        DummyData.notifikasi.any((n) => n.teks.contains('Rajin Hadir')),
        isFalse,
      );
      // Nadia orang lain sekarang; datanya di sirkel tidak berubah.
      final diS1 = DummyData.cariSirkel('s1')!.anggota
          .firstWhere((a) => a.id == 'u1');
      expect(diS1.nama, 'Nadia Putri');
    });

    test('ubahKataSandi: gagal bila sandi lama salah atau sama, berhasil bila benar', () {
      expect(DummyData.cocokKataSandi(DummyData.kataSandiContoh), isTrue);
      expect(
        DummyData.ubahKataSandi(lama: 'salah123', baru: 'Baru1234!'),
        isFalse,
      );
      expect(
        DummyData.ubahKataSandi(
          lama: DummyData.kataSandiContoh,
          baru: DummyData.kataSandiContoh,
        ),
        isFalse,
      );
      expect(
        DummyData.ubahKataSandi(
          lama: DummyData.kataSandiContoh,
          baru: 'Baru1234!',
        ),
        isTrue,
      );
      // Sandi baru berlaku untuk masuk berikutnya.
      expect(
        DummyData.masuk(AkunData.nadia.email, 'Baru1234!'),
        HasilMasuk.berhasil,
      );
      expect(
        DummyData.masuk(AkunData.nadia.email, DummyData.kataSandiContoh),
        HasilMasuk.sandiSalah,
      );
    });

    test('ubahProfil mengganti nama di pengguna aktif dan anggota sirkel', () {
      DummyData.ubahProfil(nama: 'Budi Santoso');

      expect(DummyData.penggunaAktif.nama, 'Budi Santoso');
      expect(DummyData.penggunaAktif.prodi, 'Sistem Informasi');
      final anggotaS1 = DummyData.cariSirkel('s1')!.anggota;
      expect(anggotaS1.any((a) => a.nama == 'Budi Santoso'), isTrue);
      expect(anggotaS1.any((a) => a.nama == 'Nadia Putri'), isFalse);
    });
  });

  group('Iterasi 6 (6-E2): sirkel per tanggal', () {
    Sirkel sirkel(String id) => DummyData.cariSirkel(id)!;

    test('kuota & sisa kursi hanya menghitung peserta (mentor terpisah)', () {
      for (final s in DummyData.semuaSirkel) {
        expect(
          s.anggota.any((a) => a.id == s.mentor.id),
          isFalse,
          reason: s.id,
        );
        expect(s.sisaKursi, s.kuota - s.anggota.length);
        expect(s.penuh, s.anggota.length >= s.kuota);
      }
    });

    test('sudahSelesai & sedangBerlangsung mengikuti waktuMulai + durasi', () {
      final mulai = DateTime(2026, 12, 24, 19);
      final s = sirkel('s1').copyWith(waktuMulai: mulai);
      expect(s.durasi, const Duration(minutes: 90));
      expect(s.waktuSelesai, DateTime(2026, 12, 24, 20, 30));

      expect(s.sedangBerlangsung(DateTime(2026, 12, 24, 18, 59)), isFalse);
      expect(s.sedangBerlangsung(DateTime(2026, 12, 24, 19, 45)), isTrue);
      expect(s.sudahSelesai(DateTime(2026, 12, 24, 19, 45)), isFalse);
      expect(s.sudahSelesai(DateTime(2026, 12, 24, 20, 30)), isTrue);
      expect(s.sedangBerlangsung(DateTime(2026, 12, 24, 20, 30)), isFalse);
    });

    test('tanggal sirkel contoh relatif: 3 hari lalu–42 hari ke depan, 08.00–20.00', () {
      final hariIni = DateTime.now();
      final awal = DateTime(hariIni.year, hariIni.month, hariIni.day - 3);
      final akhir = DateTime(hariIni.year, hariIni.month, hariIni.day + 43);
      for (final s in DummyData.semuaSirkel) {
        expect(s.waktuMulai.isBefore(awal), isFalse, reason: s.id);
        expect(s.waktuMulai.isBefore(akhir), isTrue, reason: s.id);
        expect(s.waktuMulai.hour, inInclusiveRange(8, 20), reason: s.id);
      }
    });

    test('setiap prodi punya sirkel penuh (mendatang) dan sirkel selesai', () {
      final sekarang = DateTime.now();
      for (final prodi in KurikulumData.daftarProdi) {
        final milik = DummyData.semuaSirkel.where(
          (s) => s.mentor.prodi == prodi,
        );
        expect(
          milik.any((s) => s.penuh && !s.sudahSelesai(sekarang)),
          isTrue,
          reason: '$prodi penuh',
        );
        expect(
          milik.any((s) => s.sudahSelesai(sekarang)),
          isTrue,
          reason: '$prodi selesai',
        );
      }
    });

    test(
      '±48 mata kuliah bersirkel; mentor bernilai A/A- dan angkatan lebih tua',
      () {
        final pasangan = {
          for (final s in DummyData.semuaSirkel)
            '${s.mentor.prodi}|${s.mataKuliah}',
        };
        expect(pasangan.length, greaterThanOrEqualTo(40));
        for (final s in DummyData.semuaSirkel) {
          expect(
            ['A', 'A-'],
            contains(DummyData.nilaiMataKuliah(s.mentor.id, s.mataKuliah)),
            reason: '${s.id} ${s.mataKuliah}',
          );
          expect(int.parse(s.mentor.angkatan), lessThan(2026));
        }
      },
    );

    test('sirkel offline memakai ruang kampus, online memakai platform', () {
      for (final s in DummyData.semuaSirkel) {
        final daftar = s.mode == ModeBelajar.offline
            ? DummyData.ruangKampus
            : DummyData.platformOnline;
        expect(daftar, contains(s.lokasi));
      }
    });

    test(
      'Nadia: 3 sirkel mendatang dan 1 sirkel selesai yang belum dinilai',
      () {
        final jadwal = DummyData.jadwalPengguna();
        expect(
          jadwal.map((s) => s.sirkelId),
          unorderedEquals(['s1', 's2', 's3']),
        );
        // Urut waktu: s3 (besok), s1 (lusa), s2 (4 hari lagi).
        expect(jadwal.map((s) => s.sirkelId).toList(), ['s3', 's1', 's2']);

        final riwayat = DummyData.riwayatPengguna();
        expect(riwayat.map((s) => s.sirkelId).toList(), [
          SirkelData.idSelesaiNadia,
        ]);
        expect(
          DummyData.sesiPerluDinilaiSejak(DateTime.now())
              .map((s) => s.sirkelId),
          [SirkelData.idSelesaiNadia],
        );
      },
    );

    test(
      'jadwal memuat sirkel yang dipandu (sebagai mentor) dan yang digabung',
      () {
        final id = buatSirkelKalkulus();
        expect(DummyData.jadwalPengguna().any((s) => s.sirkelId == id), isTrue);
        expect(DummyData.adalahMentorSirkel(id), isTrue);

        expect(
          DummyData.jadwalPengguna().any((s) => s.sirkelId == 's4'),
          isFalse,
        );
        DummyData.gabung('s4');
        expect(
          DummyData.jadwalPengguna().any((s) => s.sirkelId == 's4'),
          isTrue,
        );
      },
    );

    test('bentrok = waktu tumpang tindih dengan sirkel yang diikuti', () {
      // s7 (19.30) bertabrakan dengan s1 (19.00–20.30) di hari yang sama.
      expect(DummyData.cariBentrok(sirkel('s7'))?.id, 's1');
      expect(DummyData.cariBentrok(sirkel('s4')), isNull);
      // Mulai tepat saat s1 selesai: berurutan, tidak bentrok.
      final berurutan = sirkel('s7')
          .copyWith(waktuMulai: sirkel('s1').waktuSelesai);
      expect(DummyData.cariBentrok(berurutan), isNull);
      // Selesai tepat saat s1 mulai: juga tidak bentrok.
      final sebelum = sirkel('s7').copyWith(
        waktuMulai: sirkel('s1').waktuMulai.subtract(Sesi.durasiBawaan),
      );
      expect(DummyData.cariBentrok(sebelum), isNull);
    });

    test('gabung ditolak: penuh, bentrok, sudah lewat, sudah gabung', () {
      final penuh = DummyData.sirkelMendatang().firstWhere((s) => s.penuh);
      expect(DummyData.gabung(penuh.id), HasilGabung.penuh);
      expect(DummyData.gabung('s7'), HasilGabung.bentrok);
      expect(
        DummyData.gabung(SirkelData.idSelesaiNadia),
        HasilGabung.sudahGabung,
      );
      final selesai = DummyData.sirkelSelesai().firstWhere(
        (s) => !DummyData.sudahGabung(s.id),
      );
      expect(DummyData.gabung(selesai.id), HasilGabung.sudahLewat);
      expect(DummyData.gabung('tidak-ada'), HasilGabung.tidakDitemukan);
      expect(DummyData.sudahGabung('s7'), isFalse);
    });

    test('sirkelMendatang urut waktu tanpa yang selesai; sirkelSelesai terbaru dulu', () {
      final sekarang = DateTime.now();
      final mendatang = DummyData.sirkelMendatang(sekarang);
      expect(mendatang.every((s) => !s.sudahSelesai(sekarang)), isTrue);
      for (var i = 1; i < mendatang.length; i++) {
        expect(
          mendatang[i].waktuMulai.isBefore(mendatang[i - 1].waktuMulai),
          isFalse,
        );
      }
      final selesai = DummyData.sirkelSelesai(sekarang);
      expect(selesai, isNotEmpty);
      expect(mendatang.length + selesai.length, DummyData.semuaSirkel.length);
    });
  });

  group('Iterasi 6: provider (unit test)', () {
    test(
      'SirkelProvider.gabung memberi tahu pendengar & menambah notifikasi',
      () {
        final provider = sirkelDenganNotifikasi();
        var berubah = 0;
        provider.addListener(() => berubah++);

        expect(provider.gabung('s4'), HasilGabung.berhasil);
        expect(berubah, 1);
        final baru = DummyData.notifikasi
            .where(
              (n) => n.jenis == JenisNotifikasi.diterima && n.sirkelId == 's4',
            )
            .toList();
        expect(baru, hasLength(1));
        expect(baru.single.belumDibaca, isTrue);
        expect(baru.single.teks, contains('Statistika · Uji Hipotesis'));

        // Ditolak (penuh setelah Nadia mengisi kursi terakhir): tanpa notifyListeners.
        expect(provider.gabung('s4'), HasilGabung.sudahGabung);
        expect(berubah, 1);
      },
    );

    test('SirkelProvider.keluar menghapus s1 dari diikuti dan jadwal', () {
      final provider = SirkelProvider();
      final anggotaAwal = provider.cari('s1')!.anggota.length;

      provider.keluar('s1');

      expect(provider.diikuti.any((s) => s.id == 's1'), isFalse);
      expect(provider.jadwal().any((s) => s.sirkelId == 's1'), isFalse);
      expect(provider.cari('s1')!.anggota.length, anggotaAwal - 1);
    });

    test('keluar diabaikan untuk sirkel yang mentornya pengguna aktif', () {
      final provider = SirkelProvider();
      final id = buatSirkelKalkulus(provider: provider);

      provider.keluar(id);

      expect(provider.sudahGabung(id), isTrue);
      expect(provider.jadwal().any((s) => s.sirkelId == id), isTrue);
    });

    test('tambahSirkel ditolak bila mata kuliah belum terverifikasi', () {
      final provider = SirkelProvider();
      final jumlahAwal = provider.semua.length;
      HasilTerbit coba() => provider.tambahSirkel(
        mataKuliah: 'Statistika',
        judul: 'Latihan Uji-t',
        deskripsi: 'Latihan soal uji-t dari awal sampai kesimpulan.',
        mode: ModeBelajar.offline,
        lokasi: 'Ruang Diskusi A',
        waktuMulai: besokJam16(),
        kuota: 6,
        cover: DummyData.cariSirkel('s4')!.cover,
      );

      // 9-E1: ditolak dengan alasan jelas (bukan lagi string kosong).
      expect(coba().status, StatusTerbit.tidakBerhak);
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      expect(coba().status, StatusTerbit.tidakBerhak);
      expect(coba().id, isNull);
      expect(provider.semua.length, jumlahAwal);
    });

    test('tambahSirkel oleh mentor: tanggal tersimpan & notifikasi terbit', () {
      final id = buatSirkelKalkulus(provider: sirkelDenganNotifikasi());

      expect(id, isNotEmpty);
      expect(DummyData.cariSirkel(id)!.waktuMulai, besokJam13());
      expect(DummyData.statusMentor, StatusMentor.mentor);
      expect(
        DummyData.notifikasi.any(
          (n) => n.sirkelId == id && n.teks.contains('Latihan Integral'),
        ),
        isTrue,
      );
    });

    test('laporkan menyimpan laporan dan menambah notifikasi', () {
      sirkelDenganNotifikasi().laporkan(
        sirkelId: 's2',
        alasan: DummyData.alasanLaporan.first,
      );

      expect(DummyData.laporanTerkirim, hasLength(1));
      expect(DummyData.laporanTerkirim.single.alasan, 'Mentor tidak hadir');
      expect(
        DummyData.notifikasi.any(
          (n) => n.sirkelId == 's2' && n.teks.contains('Laporanmu'),
        ),
        isTrue,
      );
    });

    test(
      'AuthProvider.ajukanMentor: status menunggu dan ada notifikasi mentor',
      () {
        masukSebagaiKakakTingkat();
        final auth = AuthProvider(sudahMasuk: true)
          ..notifikasi = NotifikasiProvider();
        var berubah = 0;
        auth.addListener(() => berubah++);

        auth.ajukanMentor(['Kalkulus I']);

        expect(auth.statusMentor, StatusMentor.menunggu);
        expect(berubah, 1);
        expect(
          DummyData.notifikasi.any(
            (n) => n.jenis == JenisNotifikasi.mentor && n.gambar == null,
          ),
          isTrue,
        );
      },
    );

    test(
      'MateriProvider: simpan, filter, dan progres baca memicu notifyListeners',
      () {
        final materi = MateriProvider();
        var berubah = 0;
        materi.addListener(() => berubah++);

        materi.toggleSimpan('m1');
        expect(materi.disimpan('m1'), isTrue);
        expect(materi.tersimpan.map((m) => m.id), ['m1']);
        expect(berubah, 1);

        expect(materi.bagianTerakhir('m1'), 0);
        materi.catatBagian('m1', 2);
        expect(materi.bagianTerakhir('m1'), 2);
        expect(berubah, 2);
        // Bagian sama tidak memicu pembaruan lagi.
        materi.catatBagian('m1', 2);
        expect(berubah, 2);

        materi.aturFilter('Statistika');
        expect(
          materi.terfilter.every((m) => m.mataKuliah == 'Statistika'),
          isTrue,
        );
        expect(berubah, 3);
        materi.aturFilter(null);
        expect(materi.terfilter, hasLength(materi.semua.length));
      },
    );

    test('toggleSimpanMateri dua kali mengembalikan status awal', () {
      final awal = DummyData.materiDisimpan('m1');
      DummyData.toggleSimpanMateri('m1');
      expect(DummyData.materiDisimpan('m1'), !awal);
      DummyData.toggleSimpanMateri('m1');
      expect(DummyData.materiDisimpan('m1'), awal);
    });

    test(
      'sirkelTersimpan dan materiTersimpan: terakhir disimpan paling atas',
      () {
        DummyData.toggleSimpanSirkel('s2');
        DummyData.toggleSimpanSirkel('s5');
        DummyData.toggleSimpanMateri('m1');
        DummyData.toggleSimpanMateri('m3');

        expect(DummyData.sirkelTersimpan.map((s) => s.id).toList(), [
          's5',
          's2',
        ]);
        expect(DummyData.materiTersimpan.map((m) => m.id).toList(), [
          'm3',
          'm1',
        ]);
      },
    );

    test('rentangHalaman membagi halaman materi rata ke setiap bagian', () {
      final m1 = DummyData.cariMateri('m1')!; // 12 hlm, 4 bagian
      expect(m1.rentangHalaman(0), (awal: 1, akhir: 3));
      expect(m1.rentangHalaman(3), (awal: 10, akhir: 12));

      // Halaman lebih sedikit dari bagian: bagian berbagi halaman yang sama.
      const bagian = BagianMateri(judul: 'Bagian', paragraf: ['Isi bagian.']);
      const satuHalaman = Materi(
        id: 'uji',
        judul: 'Lembar ringkas',
        mataKuliah: 'Kalkulus I',
        prodi: KurikulumData.ti,
        format: 'PDF',
        halaman: 1,
        cover: '',
        bagian: [bagian, bagian, bagian],
        ringkasan: [],
      );
      expect(satuHalaman.rentangHalaman(2), (awal: 1, akhir: 1));
    });
  });

  group('Notifikasi & pengingat (unit test)', () {
    test('pengingat sesi merujuk sirkel dari sesi berikutnya', () {
      final sekarang = DateTime.now();
      final sesi = DummyData.jadwalPengguna(sekarang).first;
      final pengingat = DummyData.notifikasiSejak(sekarang).first;

      expect(pengingat.id, DummyData.idPengingatSesi);
      expect(pengingat.jenis, JenisNotifikasi.sesi);
      expect(pengingat.sirkelId, sesi.sirkelId);
      // Sesi terdekat Nadia: Basis Data besok pukul 16.00.
      expect(pengingat.teks, contains('Basis Data'));
      expect(pengingat.teks, contains('Besok pukul 16.00'));
    });

    test('label pengingat memakai "Hari ini" dan tanggal', () {
      final besok = DummyData.cariSirkel('s3')!.waktuMulai;
      // Pagi hari sesi Basis Data → "Hari ini pukul 16.00".
      final pagi = DateTime(besok.year, besok.month, besok.day, 8);
      expect(
        DummyData.notifikasiSejak(pagi).first.teks,
        contains('Hari ini pukul 16.00'),
      );
      // Setelah Basis Data dimulai → sesi berikutnya Kalkulus I memakai tanggal.
      final sore = DateTime(besok.year, besok.month, besok.day, 16, 1);
      final s1 = DummyData.cariSirkel('s1')!.waktuMulai;
      expect(
        DummyData.notifikasiSejak(sore).first.teks,
        contains('Besok pukul 19.00'),
      );
      expect(labelHariSesi(s1, DateTime.now()), formatTanggal(s1));
    });

    // 6.5 (6-E5): DummyData.adaNotifikasiBaru dihapus (hanya dipakai test);
    // diperiksa lewat NotifikasiProvider yang dipakai lonceng & layar.
    test(
      'NotifikasiProvider.tandaiSemuaDibaca: tidak ada yang belum dibaca',
      () {
        final provider = NotifikasiProvider();
        expect(provider.adaBelumDibaca, isTrue);
        provider.tandaiSemuaDibaca();
        expect(provider.adaBelumDibaca, isFalse);
        expect(DummyData.jumlahNotifikasiBelumDibaca, 0);
      },
    );

    test('notifikasi statis "dimulai 1 jam lagi" sudah tidak ada', () {
      final daftar = DummyData.notifikasi;
      expect(daftar.any((n) => n.teks.contains('dimulai 1 jam lagi')), isFalse);
      expect(daftar.any((n) => n.id == 'n1'), isFalse);
    });

    test('pengingat yang sudah dibaca tampil belum dibaca lagi bila sesinya berganti', () {
      DummyData.tandaiSemuaNotifikasiDibaca();
      expect(DummyData.jumlahNotifikasiBelumDibaca, 0);
      final sirkelLama = DummyData.notifikasi.first.sirkelId!;

      DummyData.keluarSirkel(sirkelLama);

      final pengingat = DummyData.notifikasi.first;
      expect(pengingat.id, DummyData.idPengingatSesi);
      expect(pengingat.sirkelId, isNot(sirkelLama));
      expect(pengingat.belumDibaca, isTrue);
    });

    // 6.5 (6-J5): formatTanggalJam dihapus karena tidak dipakai layar mana pun.
    test('formatJamMenit & formatJamMenitDari: "08.05", "07.00"', () {
      expect(formatJamMenit(DateTime(2026, 12, 24, 8, 5)), '08.05');
      expect(formatJamMenitDari(7, 0), '07.00');
      expect(
        formatTanggalJamSingkat(DateTime(2026, 12, 24, 19)),
        'Kam, 24 Des · 19.00',
      );
    });
  });

  group('BuatSirkelScreen (widget test)', () {
    Future<void> pasangLayar(WidgetTester tester) async {
      // Ukuran ponsel 360×800 (logical pixel).
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      // Form Buat Sirkel hanya untuk mentor terverifikasi (dropdown dari mata kuliahnya).
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const BuatSirkelScreen()),
        ),
      );
    }

    Finder tombolTerbitkan() =>
        find.widgetWithText(FilledButton, BuatSirkelStrings.terbitkan);

    Future<void> tekanTerbitkan(WidgetTester tester) async {
      await Scrollable.ensureVisible(
        tester.element(tombolTerbitkan()),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(tombolTerbitkan());
      await tester.pump();
    }

    testWidgets(
      'judul kosong menampilkan pesan validasi dan sirkel tidak bertambah',
      (tester) async {
        await pasangLayar(tester);
        final jumlahAwal = DummyData.semuaSirkel.length;

        await tekanTerbitkan(tester);

        expect(find.text(BuatSirkelStrings.judulWajib), findsOneWidget);
        expect(find.text(BuatSirkelStrings.tanggalWajib), findsOneWidget);
        expect(find.text(BuatSirkelStrings.jamWajib), findsOneWidget);
        expect(DummyData.semuaSirkel.length, jumlahAwal);
      },
    );

    testWidgets('setelah judul diisi, pesan validasi judul hilang', (
      tester,
    ) async {
      await pasangLayar(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, BuatSirkelStrings.judulSirkel),
        'Belajar Kalkulus',
      );
      await tekanTerbitkan(tester);

      expect(find.text(BuatSirkelStrings.judulWajib), findsNothing);
      // Tanggal masih kosong, jadi validasi tanggal tetap muncul.
      expect(find.text(BuatSirkelStrings.tanggalWajib), findsOneWidget);
    });

    testWidgets('stepper kuota tidak bisa turun di bawah 2', (tester) async {
      await pasangLayar(tester);
      final kurangi = find.byTooltip(BuatSirkelStrings.kurangiKuota);
      await Scrollable.ensureVisible(tester.element(kurangi), alignment: 0.5);

      // Kuota awal 6; ditekan 6 kali tetap berhenti di 2.
      for (var i = 0; i < 6; i++) {
        await tester.tap(kurangi, warnIfMissed: false);
        await tester.pump();
      }

      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('mengetuk kolom Jam membuka time picker', (tester) async {
      await pasangLayar(tester);
      final kolomJam = find.text(BuatSirkelStrings.jam);
      await Scrollable.ensureVisible(tester.element(kolomJam), alignment: 0.5);
      await tester.pumpAndSettle();

      // Ketukan diterima InkWell di luar AbsorbPointer, bukan oleh teksnya.
      await tester.tap(kolomJam, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.byType(TimePickerDialog), findsOneWidget);
    });

    testWidgets(
      'Pembaca materi: "Bagian 1 dari 4", lalu Berikutnya ke bagian 2',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.reset);
        final m1 = DummyData.cariMateri('m1')!;

        await tester.pumpWidget(
          pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              home: PembacaMateriScreen(materi: m1),
            ),
          ),
        );

        expect(find.textContaining('Bagian 1 dari 4'), findsOneWidget);
        // 6-E4: paragraf pertama konten asli tampil (bukan garis abu-abu).
        expect(find.text(m1.bagian.first.paragraf.first), findsOneWidget);

        await tester.tap(find.text(MateriStrings.berikutnya));
        await tester.pumpAndSettle();

        expect(find.textContaining('Bagian 2 dari 4'), findsOneWidget);
      },
    );
  });

  group('bukaBuatSirkel: hanya mentor yang bisa membuat sirkel (widget test)', () {
    /// Memasang satu tombol yang memanggil bukaBuatSirkel, plus route Buat Sirkel.
    Future<void> pasangTombol(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: {
              AppRoutes.buatSirkel: (_) => const BuatSirkelScreen(),
              AppRoutes.pengajuanMentor: (_) => const PengajuanMentorScreen(),
            },
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: TextButton(
                    onPressed: () => bukaBuatSirkel(context),
                    child: const Text('Buka'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'peserta semester 1: Ajukan → langsung "Belum memenuhi syarat"',
      (tester) async {
        await pasangTombol(tester);

        expect(find.text(BuatSirkelStrings.khususMentorJudul), findsOneWidget);
        await tester.tap(find.text(BuatSirkelStrings.ajukanMentor));
        await tester.pumpAndSettle();

        // 9-R23: syaratnya diperiksa saat halaman dibuka (dulu setelah "Kirim
        // data"), jadi formulirnya tidak tampil.
        expect(find.byType(PengajuanMentorScreen), findsOneWidget);
        expect(find.text(ProfilStrings.belumMemenuhiJudul), findsOneWidget);
        expect(find.text(ProfilStrings.pengajuanJudul), findsNothing);
        expect(find.text(ProfilStrings.kirimData), findsNothing);
        expect(DummyData.statusMentor, StatusMentor.peserta);
      },
    );

    testWidgets(
      'peserta kakak tingkat: dialog "Khusus mentor", Ajukan → status menunggu',
      (tester) async {
        masukSebagaiKakakTingkat();
        await pasangTombol(tester);

        expect(find.text(BuatSirkelStrings.khususMentorJudul), findsOneWidget);
        expect(find.byType(BuatSirkelScreen), findsNothing);

        await tester.tap(find.text(BuatSirkelStrings.ajukanMentor));
        await tester.pumpAndSettle();

        Future<void> ketuk(Finder target) async {
          await Scrollable.ensureVisible(
            tester.element(target),
            alignment: 0.5,
          );
          await tester.pumpAndSettle();
          await tester.tap(target);
          await tester.pumpAndSettle();
        }

        // Tahap 1 (6-R3): hari, alasan, unggah transkrip, persetujuan → Kirim data.
        await ketuk(find.widgetWithText(FilterChip, 'Sen'));
        final alasan = find.widgetWithText(
          TextFormField,
          ProfilStrings.labelAlasan,
        );
        await Scrollable.ensureVisible(tester.element(alasan), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.enterText(
          alasan,
          'Saya senang menjelaskan materi kalkulus kepada adik tingkat.',
        );
        await tester.pump();
        await ketuk(find.text(ProfilStrings.unggahTranskrip));
        await ketuk(find.text(ProfilStrings.setujuData));
        await ketuk(find.widgetWithText(FilledButton, ProfilStrings.kirimData));

        // Tahap 2: pilih Kalkulus I (nilai A), setujui S&K, lalu Ajukan.
        await ketuk(find.widgetWithText(CheckboxListTile, 'Kalkulus I'));
        await ketuk(find.text(ProfilStrings.setujuSk));
        await ketuk(
          find.widgetWithText(FilledButton, ProfilStrings.ajukanJumlah(1)),
        );

        expect(DummyData.statusMentor, StatusMentor.menunggu);
        expect(find.text(ProfilStrings.pengajuanDikirim), findsOneWidget);
      },
    );

    testWidgets('sedang ditinjau: dialog status, form tidak terbuka', (
      tester,
    ) async {
      masukSebagaiKakakTingkat();
      DummyData.ajukanMentor(mataKuliah: ['Kalkulus I']);
      await pasangTombol(tester);

      expect(find.text(BuatSirkelStrings.ditinjauJudul), findsOneWidget);
      expect(find.byType(BuatSirkelScreen), findsNothing);
    });

    testWidgets('mentor: langsung membuka form Buat Sirkel', (tester) async {
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await pasangTombol(tester);

      expect(find.byType(BuatSirkelScreen), findsOneWidget);
    });
  });
  group('Syarat & pengajuan mentor (unit test)', () {
    test('cekSyaratMentor: lolos, nilai kurang, dan belum menempuh', () {
      masukSebagaiKakakTingkat();

      final kalkulus = DummyData.cekSyaratMentor(
        'Kalkulus I',
        sekarang: desember2026,
      );
      expect(kalkulus.lolos, isTrue);
      expect(kalkulus.alasan, 'Nilai A');

      final basisData = DummyData.cekSyaratMentor(
        'Basis Data',
        sekarang: desember2026,
      );
      expect(basisData.lolos, isFalse);
      expect(basisData.alasan, 'Nilai B (minimal A-)');

      // Mata kuliah prodi lain tidak ada di transkrip TI.
      final akuntansi = DummyData.cekSyaratMentor(
        'Pengantar Akuntansi I',
        sekarang: desember2026,
      );
      expect(akuntansi.lolos, isFalse);
      expect(akuntansi.alasan, 'Belum menempuh mata kuliah ini');
    });

    test('cekSyaratMentor: mahasiswa semester 1 → "Minimal semester 3"', () {
      DummyData.daftarAkun(
        nama: 'Citra Lestari',
        nim: nimMahasiswaBaru,
        email: 'citra@kampus.ac.id',
        kataSandi: 'rahasia1',
      );

      final hasil = DummyData.cekSyaratMentor(
        'Kalkulus I',
        sekarang: desember2026,
      );
      expect(hasil.lolos, isFalse);
      expect(hasil.alasan, 'Minimal semester 3');
    });

    test('Nadia (semester 1) tidak punya mata kuliah yang bisa diajukan', () {
      expect(
        DummyData.cekSyaratMentor('Kalkulus I', sekarang: desember2026).alasan,
        'Minimal semester 3',
      );
      // 6.5 (6-E5): mataKuliahBisaDiajukan dihapus (tidak dipakai layar);
      // diperiksa lewat cekSyaratMentor, aturan yang dipakai Pengajuan mentor.
      expect(lolosSyaratMentor(), isEmpty);

      AuthProvider(sudahMasuk: true).ajukanMentor(['Kalkulus I']);

      expect(DummyData.statusMentor, StatusMentor.peserta);
      expect(
        DummyData.notifikasi.any((n) => n.jenis == JenisNotifikasi.mentor),
        isFalse,
      );
    });

    test('kakak tingkat: minimal 2 mata kuliah A/A-, termasuk Kalkulus I', () {
      masukSebagaiKakakTingkat();
      final bisa = lolosSyaratMentor();
      expect(bisa.length, greaterThanOrEqualTo(2));
      expect(bisa, containsAll(['Kalkulus I', 'B. Inggris Akademik']));
      expect(bisa, isNot(contains('Basis Data')));
      final transkrip = DummyData.akademikAktif().transkrip;
      expect(bisa.every((mk) => ['A', 'A-'].contains(transkrip[mk])), isTrue);
    });

    test('ajukanMentor per mata kuliah: yang tidak lolos dibuang, disetujui 30 detik', () {
      masukSebagaiKakakTingkat();
      final diajukan = DateTime(2026, 12, 7, 10);
      final auth = AuthProvider(sudahMasuk: true)
        ..notifikasi = NotifikasiProvider();

      auth.ajukanMentor([
        'Kalkulus I',
        'Basis Data',
        'Pengantar Akuntansi I',
      ], sekarang: diajukan);

      expect(DummyData.statusMentorSejak(diajukan), StatusMentor.menunggu);
      expect(DummyData.mataKuliahMentorSejak(diajukan), isEmpty);
      expect(
        DummyData.notifikasiSejak(diajukan).any(
          (n) => n.teks.contains('untuk 1 mata kuliah sedang diverifikasi'),
        ),
        isTrue,
      );

      final hampir = diajukan.add(
        DummyData.lamaPeninjauanMentor - const Duration(seconds: 1),
      );
      expect(DummyData.statusMentorSejak(hampir), StatusMentor.menunggu);
      expect(
        DummyData.notifikasiSejak(hampir)
            .any((n) => n.id == DummyData.idMentorDisetujui),
        isFalse,
      );

      final setelah = diajukan.add(DummyData.lamaPeninjauanMentor);
      expect(DummyData.statusMentorSejak(setelah), StatusMentor.mentor);
      expect(DummyData.mataKuliahMentorSejak(setelah), ['Kalkulus I']);
      // Kabar "disetujui" tampil paling atas dan belum dibaca.
      final kabar = DummyData.notifikasiSejak(setelah).first;
      expect(kabar.id, DummyData.idMentorDisetujui);
      expect(kabar.belumDibaca, isTrue);
      expect(kabar.teks, contains('Kalkulus I'));
    });

    test('mataKuliahMentorAktif kosong untuk peserta, terisi untuk mentor', () {
      expect(DummyData.mataKuliahMentorAktif, isEmpty);
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      expect(DummyData.mataKuliahMentorAktif, ['Kalkulus I']);
    });

    test(
      'mentor contoh: mata kuliah terverifikasi = sirkel yang dipandu, nilai A',
      () {
        final raka = DummyData.mataKuliahTerverifikasi('u2');
        expect(raka, containsAll(['Kalkulus I', 'B. Inggris Akademik']));
        for (final mk in raka) {
          expect(DummyData.nilaiMataKuliah('u2', mk), 'A');
        }
        expect(DummyData.nilaiMataKuliah('u6', 'Basis Data'), 'A');
        expect(DummyData.nilaiMataKuliah('u1', 'Kalkulus I'), isNull);
      },
    );

    test(
      'mentor contoh yang masuk bisa langsung membuat sirkel mata kuliahnya',
      () {
        DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
        expect(DummyData.statusMentor, StatusMentor.mentor);
        expect(DummyData.mataKuliahMentorAktif, contains('Kalkulus I'));
      },
    );

    test('manfaat mentor: sesi dipandu, jam membimbing, sertifikat', () {
      final selesaiRaka = DummyData.sirkelSelesai()
          .where((s) => s.mentor.id == 'u2')
          .length;
      expect(DummyData.sesiDipandu('u2'), 24 + selesaiRaka);
      expect(
        DummyData.jamMembimbing('u2'),
        DummyData.sesiDipandu('u2') * Sesi.durasiBawaan.inMinutes ~/ 60,
      );
      expect(DummyData.sertifikatTersedia('u2'), isTrue);
      // Mentor baru belum memandu sesi apa pun → sertifikat belum tersedia.
      buatSirkelKalkulus();
      final id = DummyData.penggunaAktif.id;
      expect(DummyData.sesiDipandu(id), 0);
      expect(DummyData.sertifikatTersedia(id), isFalse);
    });
  });

  group('Ulasan, penilaian, jam belajar (unit test)', () {
    test('ratingMentor = rata-rata ulasan, jumlahUlasan sesuai data', () {
      expect(DummyData.jumlahUlasan('u3'), 3);
      expect(DummyData.ratingMentor('u3'), closeTo((5 + 4 + 5) / 3, 0.001));
      expect(DummyData.ratingMentor('u2'), 5.0);
      // Mentor tanpa ulasan memakai rating profilnya.
      expect(DummyData.ratingMentor(AkunData.maya.id), AkunData.maya.rating);
    });

    test('beriPenilaian lewat SirkelProvider: ulasan bertambah, s8 tidak perlu dinilai', () {
      final provider = SirkelProvider();
      var berubah = 0;
      provider.addListener(() => berubah++);
      final sesi = provider.perluDinilai().first;
      expect(sesi.sirkelId, SirkelData.idSelesaiNadia);
      final mentor = DummyData.cariSirkel(sesi.sirkelId)!.mentor.id;
      final jumlahAwal = DummyData.jumlahUlasan(mentor);

      provider.beriPenilaian(sesi: sesi, bintang: 4, komentar: 'Jelas sekali.');

      expect(berubah, 1);
      expect(DummyData.jumlahUlasan(mentor), jumlahAwal + 1);
      final terbaru = DummyData.ulasanMentor(mentor).first;
      expect(terbaru.namaPenulis, 'Nadia Putri');
      expect(terbaru.bintang, 4);
      expect(provider.perluDinilai(), isEmpty);
    });

    test('jumlahJamBelajar: Nadia 24 jam (termasuk s8), + 1,5 jam per sesi selesai', () {
      expect(DummyData.jumlahJamBelajar, 24);
      expect(formatJam(DummyData.jumlahJamBelajar), '24');

      // 30 hari lagi: s1, s2, s3 sudah selesai.
      final nanti = DateTime.now().add(const Duration(days: 30));
      expect(DummyData.jumlahJamBelajarSejak(nanti), 24 + 3 * 1.5);

      // Sirkel yang digabung lewat aplikasi ikut dihitung setelah sesinya selesai.
      DummyData.gabung('s4');
      expect(DummyData.jumlahJamBelajarSejak(nanti), 24 + 4 * 1.5);
    });

    test('formatJam memakai koma desimal', () {
      expect(formatJam(25.5), '25,5');
    });
  });
  group('Iterasi 5: MateriCard & Detail Materi (widget test)', () {
    Future<void> pasangHp(WidgetTester tester, Widget layar) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(MaterialApp(theme: AppTheme.light(), home: layar)),
      );
    }

    testWidgets('MateriCard: mata kuliah sebagai overline, tanpa pengunggah', (
      tester,
    ) async {
      await pasangHp(
        tester,
        Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 180,
              child: MateriCard(materi: DummyData.cariMateri('m1')!),
            ),
          ),
        ),
      );

      final m1 = DummyData.cariMateri('m1')!;
      expect(find.text('KALKULUS I'), findsOneWidget);
      expect(find.text(m1.judul), findsOneWidget);
      // Iterasi 6: materi dari aplikasi, jadi tanpa nama pengunggah; diganti
      // info materi (6-E4). 9-E12: hanya waktu baca, format ada di Detail.
      expect(find.text('Raka Pratama'), findsNothing);
      expect(find.text(MateriStrings.infoKartu(m1.menitBaca)), findsOneWidget);
      // Overline berada di atas judul.
      expect(
        tester.getTopLeft(find.text('KALKULUS I')).dy,
        lessThan(tester.getTopLeft(find.text(m1.judul)).dy),
      );
    });

    testWidgets('Detail Materi: judul AppBar dan baris info teks biasa', (
      tester,
    ) async {
      await pasangHp(tester, const DetailMateriScreen(materiId: 'm1'));
      final m1 = DummyData.cariMateri('m1')!;
      // Nadia (SI): Kalkulus I semester 1 di kurikulum prodinya.
      final info = MateriStrings.infoMateri(
        DummyData.semesterMateri(m1),
        'PDF',
        12,
        m1.menitBaca,
      );
      expect(info, startsWith('Semester 1 · PDF · 12 halaman · '));

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text(MateriStrings.judulDetail),
        ),
        findsOneWidget,
      );
      expect(find.text(info), findsOneWidget);
      // Info tidak lagi berupa chip yang tampak seperti tombol.
      expect(find.byType(Chip), findsNothing);
      // Hierarki: mata kuliah → judul → info. Judul juga tertulis kecil di
      // "kertas" pratinjau, jadi diambil yang terakhir (bagian info).
      double y(String teks) => tester.getTopLeft(find.text(teks).last).dy;
      expect(y('KALKULUS I'), lessThan(y(m1.judul)));
      expect(y(m1.judul), lessThan(y(info)));
    });
  });
  group('Iterasi 5 (5-E3): form Buat Sirkel lengkap (widget test)', () {
    Future<void> pasangForm(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: {AppRoutes.detailSirkel: (_) => const DetailSirkelScreen()},
            home: const BuatSirkelScreen(),
          ),
        ),
      );
    }

    // 8.3b: pumpAndSettle setelah ensureVisible (sama dengan helper grup
    // 6-E3). ensureVisible hanya melompatkan posisi gulir; tanpa frame baru
    // ketukan memakai posisi lama dan meleset. Sejak form berkartu (8-E3)
    // dropdown lokasi berada di bawah lipatan 360×800, sehingga selalu perlu
    // digulir dulu.
    Future<void> ketukPilihan(WidgetTester tester, Finder f) async {
      await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Finder kolomDeskripsi() =>
        find.widgetWithText(TextFormField, BuatSirkelStrings.deskripsi);

    Future<void> terbitkan(WidgetTester tester) async {
      final tombol = find.widgetWithText(
        FilledButton,
        BuatSirkelStrings.terbitkan,
      );
      await Scrollable.ensureVisible(tester.element(tombol), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(tombol);
      await tester.pumpAndSettle();
    }

    testWidgets('bantuan mata kuliah tampil; chip Hari diganti kolom Tanggal', (
      tester,
    ) async {
      await pasangForm(tester);

      expect(find.text(BuatSirkelStrings.mataKuliahBantuan), findsOneWidget);
      // Iterasi 6 (6-E3): tidak ada lagi chip hari.
      expect(find.widgetWithText(FilterChip, 'Sab'), findsNothing);
      expect(find.text(BuatSirkelStrings.tanggal), findsOneWidget);
      expect(find.text(BuatSirkelStrings.jam), findsOneWidget);
    });

    testWidgets('deskripsi & lokasi wajib; deskripsi pendek ditolak', (
      tester,
    ) async {
      await pasangForm(tester);
      await terbitkan(tester);

      expect(find.text(BuatSirkelStrings.deskripsiWajib), findsOneWidget);
      expect(find.text(BuatSirkelStrings.lokasiWajib), findsOneWidget);

      await tester.enterText(kolomDeskripsi(), 'Terlalu pendek');
      await terbitkan(tester);

      expect(find.text(BuatSirkelStrings.deskripsiMinimal(20)), findsOneWidget);
      // Penghitung karakter maxLength: 14/200.
      expect(find.text('14/200'), findsOneWidget);
    });

    testWidgets('mode Offline: pilihan lokasi hanya ruang kampus', (
      tester,
    ) async {
      await pasangForm(tester);

      await ketukPilihan(tester, find.text(BuatSirkelStrings.offline));
      await ketukPilihan(tester, find.byType(DropdownMenu<String>).last);

      expect(
        find.widgetWithText(MenuItemButton, 'Ruang Diskusi A'),
        findsWidgets,
      );
      expect(find.widgetWithText(MenuItemButton, 'Zoom'), findsNothing);
    });

    testWidgets(
      'form lengkap menyimpan deskripsi, lokasi, tanggal, dan durasi',
      (tester) async {
        // Sesi s3 (besok 16.00) diikuti Nadia; keluar dulu agar jadwal kosong.
        DummyData.keluarSirkel('s3');
        await pasangForm(tester);
        const deskripsi =
            'Latihan soal limit dan turunan, bawa catatan kuliah.';

        // Mata kuliah (dropdown pertama) — item tampil adalah .last.
        await ketukPilihan(tester, find.byType(DropdownMenu<String>).first);
        await ketukPilihan(
          tester,
          find.widgetWithText(MenuItemButton, 'Kalkulus I').last,
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, BuatSirkelStrings.judulSirkel),
          'Kupas Limit',
        );
        await tester.enterText(kolomDeskripsi(), deskripsi);
        // Lokasi online (dropdown kedua).
        await ketukPilihan(tester, find.byType(DropdownMenu<String>).last);
        await ketukPilihan(
          tester,
          find.widgetWithText(MenuItemButton, 'Zoom').last,
        );
        await isiTanggalDanJam(tester);
        await ketukPilihan(tester, find.text('120'));

        final jumlahAwal = DummyData.semuaSirkel.length;
        await terbitkan(tester);

        expect(DummyData.semuaSirkel.length, jumlahAwal + 1);
        final baru = DummyData.semuaSirkel.first;
        expect(baru.deskripsi, deskripsi);
        expect(baru.lokasi, 'Zoom');
        // Tanggal bawaan DatePicker = besok; jam bawaan TimePicker = 16.00.
        expect(baru.waktuMulai, besokJam16());
        expect(baru.durasi, const Duration(minutes: 120));
        // Detail Sirkel yang terbuka menampilkan deskripsi & lokasi isian form.
        expect(find.byType(DetailSirkelScreen), findsOneWidget);
        expect(find.text(deskripsi), findsOneWidget);
        expect(find.text('Zoom'), findsOneWidget);
      },
    );
  });

  group('Iterasi 6 (6-E3): Buat Sirkel per tanggal', () {
    Future<void> pasangForm(
      WidgetTester tester, {
      Size ukuran = const Size(360, 800),
    }) async {
      tester.view.physicalSize = ukuran * 3.0;
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: {AppRoutes.detailSirkel: (_) => const DetailSirkelScreen()},
            home: const BuatSirkelScreen(),
          ),
        ),
      );
    }

    Future<void> ketukPilihan(WidgetTester tester, Finder f) async {
      await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Future<void> isiFormTanpaJadwal(WidgetTester tester) async {
      await ketukPilihan(tester, find.byType(DropdownMenu<String>).first);
      await ketukPilihan(
        tester,
        find.widgetWithText(MenuItemButton, 'Kalkulus I').last,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, BuatSirkelStrings.judulSirkel),
        'Kupas Limit',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, BuatSirkelStrings.deskripsi),
        'Latihan soal limit dan turunan, bawa catatan kuliah.',
      );
      await ketukPilihan(tester, find.byType(DropdownMenu<String>).last);
      await ketukPilihan(
        tester,
        find.widgetWithText(MenuItemButton, 'Zoom').last,
      );
    }

    Future<void> terbitkan(WidgetTester tester) async {
      await ketukPilihan(
        tester,
        find.widgetWithText(FilledButton, BuatSirkelStrings.terbitkan),
      );
    }

    testWidgets('DatePicker & TimePicker mengisi kolom dan pratinjau', (
      tester,
    ) async {
      await pasangForm(tester);
      final besok = besokJam16();

      final kolomTanggal = find.text(BuatSirkelStrings.tanggal);
      await Scrollable.ensureVisible(
        tester.element(kolomTanggal),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(kolomTanggal, warnIfMissed: false);
      await tester.pumpAndSettle();
      final dialog = tester.widget<DatePickerDialog>(
        find.byType(DatePickerDialog),
      );
      // Rentang besok s.d. 60 hari ke depan.
      expect(dialog.firstDate, DateTime(besok.year, besok.month, besok.day));
      expect(dialog.lastDate.difference(dialog.firstDate).inDays, 59);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text(formatTanggalSingkat(besok)), findsOneWidget);

      final kolomJam = find.text(BuatSirkelStrings.jam);
      await tester.tap(kolomJam, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('16.00'), findsOneWidget);

      // Pratinjau kartu ikut menampilkan tanggal & jam.
      expect(
        find.descendant(
          of: find.byType(SirkelCard),
          matching: find.text(formatTanggalJamSingkat(besok)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('durasi 60/90/120: bawaan 90, bisa diganti 60', (tester) async {
      await pasangForm(tester);
      final segmen = find.byType(SegmentedButton<int>);
      await Scrollable.ensureVisible(tester.element(segmen), alignment: 0.5);
      await tester.pumpAndSettle();
      expect(tester.widget<SegmentedButton<int>>(segmen).selected, {90});

      await tester.tap(find.text('60'));
      await tester.pumpAndSettle();
      expect(tester.widget<SegmentedButton<int>>(segmen).selected, {60});
    });

    testWidgets('jadwal bentrok dengan sesi lain ditolak', (tester) async {
      // Nadia mengikuti s3 besok 16.00–17.30; form memakai besok 16.00.
      expect(DummyData.cariSirkel('s3')!.waktuMulai, besokJam16());
      await pasangForm(tester);
      await isiFormTanpaJadwal(tester);
      await isiTanggalDanJam(tester);
      final jumlahAwal = DummyData.semuaSirkel.length;

      await terbitkan(tester);

      expect(find.textContaining('Bentrok dengan sesimu'), findsOneWidget);
      expect(find.byType(BuatSirkelScreen), findsOneWidget);
      expect(DummyData.semuaSirkel.length, jumlahAwal);
    });

    testWidgets('sirkel baru tampil di Jelajah & jadwal dengan tanggal benar', (
      tester,
    ) async {
      DummyData.keluarSirkel('s3');
      await pasangForm(tester);
      await isiFormTanpaJadwal(tester);
      await isiTanggalDanJam(tester);
      await terbitkan(tester);

      final baru = DummyData.semuaSirkel.first;
      expect(baru.judul, 'Kupas Limit');
      expect(baru.waktuMulai, besokJam16());
      // Jadwal Sirkel Saya (sesi yang diikuti/dipandu) memuat sesi baru.
      expect(
        DummyData.jadwalPengguna().any(
          (sesi) => sesi.sirkelId == baru.id && sesi.waktu == besokJam16(),
        ),
        isTrue,
      );

      // Jelajah: kartu sirkel baru dengan tanggal ringkas.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: const JelajahScreen(kataKunciAwal: 'Kupas Limit'),
          ),
        ),
      );
      expect(find.byType(SirkelCard), findsOneWidget);
      expect(find.text(formatTanggalJamSingkat(besokJam16())), findsOneWidget);
    });

    testWidgets(
      'landscape 915×412 + keyboard: deskripsi tergulir di atas keyboard',
      (tester) async {
        await pasangForm(tester, ukuran: _hpLandscape);
        _aturKeyboardTiruan(tester);
        await tester.pumpAndSettle();

        final kolom = find.widgetWithText(
          TextFormField,
          BuatSirkelStrings.deskripsi,
        );
        await Scrollable.ensureVisible(tester.element(kolom), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(kolom);
        await tester.pumpAndSettle();

        final teks = find.descendant(
          of: kolom,
          matching: find.byType(EditableText),
        );
        expect(tester.widget<EditableText>(teks).focusNode.hasFocus, isTrue);
        final kotak = tester.getRect(teks);
        expect(kotak.top, greaterThanOrEqualTo(0));
        // 7.5: di 915×412 + keyboard area terlihat di bawah AppBar hanya ±82
        // px, lebih pendek dari kolom 3 baris; kriteria disamakan dengan
        // _ujiKeyboard (bagian tengah kolom di atas keyboard).
        expect(
          kotak.center.dy,
          lessThanOrEqualTo(_hpLandscape.height - _tinggiKeyboardLandscape),
        );
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Iterasi 5 (5-E4): pratinjau Buat Sirkel & detail materi', () {
    Future<void> pasangForm(
      WidgetTester tester, {
      Size ukuran = const Size(360, 800),
    }) async {
      tester.view.physicalSize = ukuran * 3.0;
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const BuatSirkelScreen()),
        ),
      );
    }

    Finder diPratinjau(Finder f) =>
        find.descendant(of: find.byType(SirkelCard), matching: f);

    testWidgets('pratinjau mengikuti judul, mata kuliah, dan mode', (
      tester,
    ) async {
      await pasangForm(tester);
      expect(find.byType(SirkelCard), findsOneWidget);
      expect(
        diPratinjau(find.text(BuatSirkelStrings.judulPratinjau)),
        findsOneWidget,
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, BuatSirkelStrings.judulSirkel),
        'Kupas Limit',
      );
      await tester.pumpAndSettle();
      expect(diPratinjau(find.text('Kupas Limit')), findsOneWidget);

      final dropdownMk = find.byType(DropdownMenu<String>).first;
      await Scrollable.ensureVisible(
        tester.element(dropdownMk),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(dropdownMk);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, 'Kalkulus I').last);
      await tester.pumpAndSettle();
      expect(diPratinjau(find.text('KALKULUS I')), findsOneWidget);

      final offline = find.text(BuatSirkelStrings.offline).first;
      await Scrollable.ensureVisible(tester.element(offline), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(offline);
      await tester.pumpAndSettle();
      final badge = tester.widget<ModeBadge>(
        diPratinjau(find.byType(ModeBadge)),
      );
      expect(badge.mode, ModeBelajar.offline);
    });

    testWidgets(
      'kolom lokasi berganti lewat AnimatedSwitcher saat mode diganti',
      (tester) async {
        await pasangForm(tester);
        Finder lokasi() => find.ancestor(
          of: find.byType(DropdownMenu<String>).last,
          matching: find.byType(AnimatedSwitcher),
        );
        expect(lokasi(), findsOneWidget);
        final keyAwal = tester
            .widget<FormField<String>>(
              find.ancestor(
                of: find.byType(DropdownMenu<String>).last,
                matching: find.byType(FormField<String>),
              ),
            )
            .key;
        expect(keyAwal, const ValueKey(ModeBelajar.online));

        final offline = find.text(BuatSirkelStrings.offline).first;
        await Scrollable.ensureVisible(tester.element(offline), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(offline);
        await tester.pumpAndSettle();

        final keyBaru = tester
            .widget<FormField<String>>(
              find.ancestor(
                of: find.byType(DropdownMenu<String>).last,
                matching: find.byType(FormField<String>),
              ),
            )
            .key;
        expect(keyBaru, const ValueKey(ModeBelajar.offline));
      },
    );

    testWidgets('stepper kuota naik/turun dan pratinjau ikut berubah', (
      tester,
    ) async {
      await pasangForm(tester);
      final tambah = find.byTooltip(BuatSirkelStrings.tambahKuota);
      await Scrollable.ensureVisible(tester.element(tambah), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(tambah);
      await tester.pumpAndSettle();
      expect(find.text('7'), findsOneWidget);
      expect(
        diPratinjau(find.text(SirkelStrings.sisaKursi(7))),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip(BuatSirkelStrings.kurangiKuota));
      await tester.tap(find.byTooltip(BuatSirkelStrings.kurangiKuota));
      await tester.pumpAndSettle();
      expect(find.text('5'), findsOneWidget);
      expect(
        diPratinjau(find.text(SirkelStrings.sisaKursi(5))),
        findsOneWidget,
      );
    });

    testWidgets('layar lebar: form di kiri, pratinjau di kanan', (
      tester,
    ) async {
      await pasangForm(tester, ukuran: const Size(1280, 800));
      final kartu = tester.getTopLeft(find.byType(SirkelCard));
      final judul = tester.getTopLeft(
        find.widgetWithText(TextFormField, BuatSirkelStrings.judulSirkel),
      );
      expect(kartu.dx, greaterThan(judul.dx));
    });

    testWidgets('Hero sampul ada di MateriCard dan pratinjau Detail Materi', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      final materi = DummyData.cariMateri('m1')!;
      final tag = MateriCard.tagSampul('ruang', materi.id);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: {AppRoutes.detailMateri: (_) => const DetailMateriScreen()},
            home: Builder(
              builder: (context) => Scaffold(
                body: Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: 180,
                    child: MateriCard(
                      materi: materi,
                      heroTag: tag,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.detailMateri,
                        arguments: DetailMateriArgumen(materi.id, heroTag: tag),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.widget<Hero>(find.byType(Hero)).tag, tag);
      await tester.tap(find.byType(MateriCard));
      await tester.pumpAndSettle();

      final heroDetail = tester.widget<Hero>(
        find.descendant(
          of: find.byType(DetailMateriScreen),
          matching: find.byType(Hero),
        ),
      );
      expect(heroDetail.tag, tag);
      expect(find.byType(IkonSimpan), findsWidgets);
    });

    testWidgets('Pembaca Materi: bilah progres terisi sesuai bagian', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      final materi = DummyData.cariMateri('m1')!;
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: PembacaMateriScreen(materi: materi),
          ),
        ),
      );
      await tester.pumpAndSettle();

      double nilai() => tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value!;
      expect(nilai(), closeTo(1 / materi.jumlahBagian, 1e-9));

      if (materi.jumlahBagian > 1) {
        await tester.tap(find.text(MateriStrings.berikutnya));
        await tester.pumpAndSettle();
        expect(nilai(), closeTo(2 / materi.jumlahBagian, 1e-9));
      }
    });
  });
  group('Iterasi 5 (5.5): sampul netral pratinjau Buat Sirkel', () {
    testWidgets('sebelum memilih: sampul netral, bukan sampul Kalkulus', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const BuatSirkelScreen()),
        ),
      );

      Finder diPratinjau(Finder f) =>
          find.descendant(of: find.byType(SirkelCard), matching: f);
      expect(diPratinjau(find.byType(CoverImage)), findsNothing);
      expect(
        diPratinjau(find.text(BuatSirkelStrings.pilihSampul)),
        findsOneWidget,
      );

      // Setelah mata kuliah dipilih, sampul bawaan mata kuliah itu dipakai.
      final dropdownMk = find.byType(DropdownMenu<String>).first;
      await Scrollable.ensureVisible(
        tester.element(dropdownMk),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(dropdownMk);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, 'Kalkulus I').last);
      await tester.pumpAndSettle();

      expect(diPratinjau(find.byType(CoverImage)), findsOneWidget);
      expect(
        diPratinjau(find.text(BuatSirkelStrings.pilihSampul)),
        findsNothing,
      );
    });
  });

  group('Iterasi 6 (6-E4): materi konten asli', () {
    /// Kata penanda konten palsu (dicari per kata utuh, tidak peka huruf).
    final placeholder = RegExp(
      r'\b(lorem|todo)\b|contoh teks',
      caseSensitive: false,
    );

    Future<void> pasangHp(WidgetTester tester, Widget layar) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: layar,
            // 6-E5: Pembaca dibuka lewat named route.
            routes: {AppRoutes.pembacaMateri: (_) => const PembacaMateriRute()},
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    test('setiap materi: ≥3 bagian berisi teks asli, ringkasan, tanpa placeholder', () {
      expect(DummyData.semuaMateri, isNotEmpty);
      for (final m in DummyData.semuaMateri) {
        expect(m.bagian.length, inInclusiveRange(3, 4), reason: m.id);
        expect(m.ringkasan.length, inInclusiveRange(3, 5), reason: m.id);
        expect(['PDF', 'PPT'], contains(m.format), reason: m.id);
        expect(m.halaman, greaterThanOrEqualTo(m.jumlahBagian), reason: m.id);
        expect(m.menitBaca, greaterThanOrEqualTo(1), reason: m.id);
        // Sampul mengikuti rumpun mata kuliah, sama dengan sampul sirkelnya.
        expect(m.cover, KurikulumData.sampul(m.mataKuliah), reason: m.id);
        for (final b in m.bagian) {
          expect(b.judul.trim(), isNotEmpty, reason: m.id);
          expect(b.paragraf.length, inInclusiveRange(2, 3), reason: b.judul);
          for (final p in b.paragraf) {
            expect(p.trim().length, greaterThan(50), reason: b.judul);
          }
          // Setiap baris tabel punya sel sebanyak kolomnya (sel boleh kosong).
          if (b.tabel case final t?) {
            for (final baris in t.baris) {
              expect(baris, hasLength(t.kolom.length), reason: b.judul);
            }
          }
        }
        for (final teks in m.semuaTeks) {
          expect(teks.trim(), isNotEmpty, reason: m.id);
          expect(placeholder.hasMatch(teks), isFalse, reason: '${m.id}: $teks');
        }
      }
    });

    test('setiap mata kuliah yang punya sirkel punya tepat satu materi', () {
      final semua = DummyData.semuaMateri;
      expect(semua.map((m) => m.id).toSet(), hasLength(semua.length));
      final mkMateri = [for (final m in semua) m.mataKuliah];
      expect(mkMateri.toSet(), hasLength(mkMateri.length));
      // 7-E2: berlaku untuk semua mata kuliah bersirkel, semester 1–8.
      for (final mk in DummyData.daftarMataKuliah) {
        expect(mkMateri, contains(mk), reason: mk);
      }
      // Semester selalu ditemukan dari kurikulum (prodi pengguna atau penyusun).
      for (final m in semua) {
        expect(
          DummyData.semesterMateri(m),
          inInclusiveRange(1, 8),
          reason: m.id,
        );
      }
    });

    test(
      'materi pemrograman punya kode; tidak ada lagi notifikasi pengunggah',
      () {
        for (final id in ['m2', 'm-ti401', 'm-ti204', 'm-ti305', 'm-te403']) {
          expect(DummyData.cariMateri(id)!.adaKode, isTrue, reason: id);
        }
        expect(DummyData.cariMateri('m1')!.adaKode, isFalse);
        final materi = DummyData.notifikasi.where(
          (n) => n.jenis == JenisNotifikasi.materi,
        );
        for (final n in materi) {
          expect(n.teks, isNot(contains('membagikan')));
          for (final p in DummyData.pengguna) {
            expect(n.gambar, isNot(p.avatar.isEmpty ? '-' : p.avatar));
          }
        }
      },
    );

    testWidgets(
      'Pembaca: paragraf asli & kotak kode monospace, ringkasan di akhir',
      (tester) async {
        final pbo = DummyData.cariMateri('m-ti204')!;
        await pasangHp(tester, PembacaMateriScreen(materi: pbo));

        expect(find.text(pbo.bagian.first.paragraf.first), findsOneWidget);
        expect(find.byType(KotakKode), findsWidgets);
        final kode = tester.widget<Text>(find.text(pbo.bagian.first.kode!.isi));
        expect(kode.style?.fontFamily, 'monospace');
        expect(kode.softWrap, isFalse);
        // Ringkasan hanya di bagian terakhir.
        expect(find.byType(RingkasanMateri), findsNothing);

        final akhir = pbo.jumlahBagian - 1;
        // Key berbeda agar Flutter membuat State baru; tanpa key, State lama
        // dipakai ulang dan bagianAwal (dibaca di initState) diabaikan.
        await pasangHp(
          tester,
          PembacaMateriScreen(
            key: const ValueKey('akhir'),
            materi: pbo,
            bagianAwal: akhir,
          ),
        );
        expect(
          find.textContaining('Bagian ${akhir + 1} dari ${pbo.jumlahBagian}'),
          findsOneWidget,
        );
        expect(find.byType(RingkasanMateri), findsOneWidget);
        expect(find.text(pbo.ringkasan.first), findsOneWidget);
      },
    );

    testWidgets(
      'Pembaca materi non-pemrograman tanpa kotak kode, tabel tampil',
      (tester) async {
        final m1 = DummyData.cariMateri('m1')!; // bagian 1 berisi tabel nilai
        await pasangHp(tester, PembacaMateriScreen(materi: m1, bagianAwal: 0));
        expect(find.byType(KotakKode), findsNothing);
        expect(find.byType(TabelMateriView), findsOneWidget);
        expect(find.text(m1.bagian.first.tabel!.kolom.last), findsOneWidget);
      },
    );

    testWidgets('tanpa teks pengunggah di Ruang Materi dan Detail Materi', (
      tester,
    ) async {
      await pasangHp(tester, const Scaffold(body: RuangMateriScreen()));
      for (final p in DummyData.pengguna) {
        expect(find.textContaining(p.nama), findsNothing, reason: p.nama);
      }
      expect(find.byType(MateriCard), findsWidgets);

      await pasangHp(tester, const DetailMateriScreen(materiId: 'm2'));
      for (final p in DummyData.pengguna) {
        expect(find.textContaining(p.nama), findsNothing, reason: p.nama);
      }
      // Daftar isi berasal dari bagian asli.
      final m2 = DummyData.cariMateri('m2')!;
      expect(find.text(MateriStrings.daftarIsi), findsOneWidget);
      for (final b in m2.bagian) {
        expect(find.text(b.judul), findsOneWidget);
      }
    });

    test('MateriProvider: "KRS saya" hanya materi KRS dan saling menggantikan', () {
      final provider = MateriProvider();
      var berubah = 0;
      provider.addListener(() => berubah++);
      final krs = DummyData.mataKuliahKrs;

      provider.aturHanyaKrs(true);
      expect(berubah, 1);
      expect(provider.tanpaFilter, isFalse);
      final hasil = provider.terfilter;
      expect(hasil, isNotEmpty);
      expect(hasil.every((m) => krs.contains(m.mataKuliah)), isTrue);
      expect(
        hasil.length,
        provider.semua.where((m) => krs.contains(m.mataKuliah)).length,
      );
      // Nadia (SI semester 1): Kalkulus I, Pengantar SI, Algoritma, B. Inggris.
      expect(
        hasil.map((m) => m.id),
        containsAll(['m1', 'm-si102', 'm-ti102', 'm-um102']),
      );

      provider.aturFilter('Statistika');
      expect(provider.hanyaKrs, isFalse);
      expect(provider.terfilter.single.mataKuliah, 'Statistika');

      provider.aturHanyaKrs(true);
      expect(provider.filterMataKuliah, isNull);
      provider.aturHanyaKrs(false);
      expect(provider.tanpaFilter, isTrue);
      expect(provider.terfilter, hasLength(provider.semua.length));

      // Chip mata kuliah urut abjad.
      final mk = provider.daftarMataKuliah;
      expect(
        mk,
        [...mk]..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase())),
      );
    });

    testWidgets(
      'chip "KRS saya" memfilter grid; DropdownMenu bisa diketik & mematikan KRS saya',
      (tester) async {
        await pasangHp(tester, const Scaffold(body: RuangMateriScreen()));
        // 7-E3: chip ringkas "+N lainnya" diganti DropdownMenu mata kuliah.
        expect(find.byType(ActionChip), findsNothing);
        expect(find.byType(DropdownMenu<String>), findsOneWidget);
        // 360×800: kartu materi pertama terlihat utuh tanpa menggulir.
        expect(
          tester.getRect(find.byType(MateriCard).first).bottom,
          lessThanOrEqualTo(800),
        );
        Finder chip(String label) => find.widgetWithText(ChoiceChip, label);

        await tester.tap(chip(MateriStrings.krsSaya));
        await tester.pumpAndSettle();
        final krs = DummyData.mataKuliahKrs;
        final kartu = tester.widgetList<MateriCard>(find.byType(MateriCard));
        expect(kartu, isNotEmpty);
        for (final k in kartu) {
          expect(krs, contains(k.materi.mataKuliah));
        }
        expect(
          tester.widget<ChoiceChip>(chip(MateriStrings.krsSaya)).selected,
          isTrue,
        );

        // Ketik sebagian nama → pilih → hanya materi mata kuliah itu.
        final kolom = find
            .descendant(
              of: find.byType(DropdownMenu<String>),
              matching: find.byType(TextField),
            )
            .first;
        await tester.tap(kolom);
        await tester.pumpAndSettle();
        await tester.enterText(kolom, 'statis');
        await tester.pumpAndSettle();
        final entri = find
            .widgetWithText(MenuItemButton, 'Statistika')
            .hitTestable();
        expect(entri, findsWidgets);
        await tester.tap(entri.first);
        await tester.pumpAndSettle();

        final provider = Provider.of<MateriProvider>(
          tester.element(find.byType(RuangMateriScreen)),
          listen: false,
        );
        expect(provider.filterMataKuliah, 'Statistika');
        expect(provider.hanyaKrs, isFalse);
        expect(
          tester.widget<ChoiceChip>(chip(MateriStrings.krsSaya)).selected,
          isFalse,
        );
        final hasil = tester.widgetList<MateriCard>(find.byType(MateriCard));
        expect(hasil, isNotEmpty);
        for (final k in hasil) {
          expect(k.materi.mataKuliah, 'Statistika');
        }

        // "Semua" mengosongkan dropdown.
        await tester.tap(chip(MateriStrings.semua));
        await tester.pumpAndSettle();
        expect(provider.tanpaFilter, isTrue);
        expect(tester.widget<TextField>(kolom).controller?.text, isEmpty);
      },
    );

    // 7-E2: setelah materi semester 5–8 dibuat, akun semester lanjut punya
    // materi di "KRS saya" (semester dihitung dari data akademik).
    for (final akun in akunUjiLanjut) {
      testWidgets('akun ${akun.nim}: "KRS saya" berisi materi KRS akun itu', (
        tester,
      ) async {
        daftarAkunUji(akun);
        final krs = DummyData.mataKuliahKrs;
        expect(
          DummyData.semuaMateri.where((m) => krs.contains(m.mataKuliah)),
          isNotEmpty,
        );
        await pasangHp(tester, const Scaffold(body: RuangMateriScreen()));
        await tester.tap(
          find.widgetWithText(ChoiceChip, MateriStrings.krsSaya),
        );
        await tester.pumpAndSettle();

        final kartu = tester.widgetList<MateriCard>(find.byType(MateriCard));
        expect(kartu, isNotEmpty);
        for (final k in kartu) {
          expect(krs, contains(k.materi.mataKuliah), reason: k.materi.id);
        }
        expect(find.text(MateriStrings.kosongKrsPesan), findsNothing);
      });
    }

    testWidgets('"KRS saya" tanpa materi → EmptyState "Lihat semua materi"', (
      tester,
    ) async {
      // 7-E2: semua mata kuliah bersirkel kini bermateri, jadi keadaan kosong
      // diuji dengan MateriProvider uji yang menyaring materi KRS akun ini.
      daftarAkunUji(akunUjiLanjut.first);
      await pasangHp(
        tester,
        ChangeNotifierProvider<MateriProvider>(
          create: (_) => _MateriTanpaKrs(),
          child: const Scaffold(body: RuangMateriScreen()),
        ),
      );
      final provider = Provider.of<MateriProvider>(
        tester.element(find.byType(RuangMateriScreen)),
        listen: false,
      );
      expect(provider, isA<_MateriTanpaKrs>());

      await tester.tap(find.widgetWithText(ChoiceChip, MateriStrings.krsSaya));
      await tester.pumpAndSettle();
      expect(find.byType(MateriCard), findsNothing);
      expect(find.text(MateriStrings.kosongKrsPesan), findsOneWidget);

      final aksi = find.widgetWithText(
        OutlinedButton,
        MateriStrings.lihatSemuaMateri,
      );
      await Scrollable.ensureVisible(tester.element(aksi), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(aksi);
      await tester.pumpAndSettle();
      expect(find.byType(MateriCard), findsWidgets);
      expect(provider.tanpaFilter, isTrue);
    });

    test(
      '7-E2: materi mata kuliah pemrograman semester lanjut memuat kode',
      () {
        const mataKuliahBerkode = [
          'Kecerdasan Buatan',
          'Sistem Terdistribusi',
          'Pembelajaran Mesin',
          'Komputasi Awan',
          'Sistem Tertanam',
          'Pengolahan Sinyal Digital',
          'Business Intelligence',
        ];
        for (final mk in mataKuliahBerkode) {
          final materi = DummyData.semuaMateri.where((m) => m.mataKuliah == mk);
          expect(materi, hasLength(1), reason: mk);
          expect(materi.single.adaKode, isTrue, reason: mk);
        }
        final bi = DummyData.semuaMateri.singleWhere(
          (m) => m.mataKuliah == 'Business Intelligence',
        );
        expect(
          bi.bagian.where((b) => b.kode != null).map((b) => b.kode!.bahasa),
          contains('SQL'),
        );
      },
    );

    test('7-E2: id materi berpola m-<kode mk> dan prodi sesuai kurikulum', () {
      // Id m1–m4 dipertahankan sejak awal; materi lain memakai kode kurikulum.
      const idLama = {'m1', 'm2', 'm3', 'm4'};
      for (final m in DummyData.semuaMateri) {
        final mk = KurikulumData.semua.where(
          (k) => k.nama == m.mataKuliah && k.prodi == m.prodi,
        );
        expect(mk, hasLength(1), reason: '${m.id}: ${m.prodi}');
        if (idLama.contains(m.id)) continue;
        expect(m.id, 'm-${mk.single.kode.toLowerCase()}', reason: m.mataKuliah);
      }
    });

    testWidgets(
      '8-E2: Selesai di bagian terakhir → materi selesai + sheet Materi '
      'tuntas; "Kembali ke materi" → Detail berlabel, "Baca lagi"',
      (tester) async {
        // 7-E3 "Selesai → SnackBar" diganti sheet perayaan (state sama).
        final m1 = DummyData.cariMateri('m1')!;
        final akhir = m1.jumlahBagian - 1;
        // Pembaca langsung dibuka di bagian terakhir lewat "Lanjut baca";
        // 9-E20: bagian sebelumnya sudah dibaca semua.
        bacaSampai(m1.id, akhir);
        await pasangHp(tester, const DetailMateriScreen(materiId: 'm1'));
        Finder labelSelesai() => find.byWidgetPredicate(
          (w) =>
              w is LabelStatus && w.teksTampil == MateriStrings.selesaiDibaca,
        );
        expect(labelSelesai(), findsNothing);

        await tester.tap(find.text(MateriStrings.lanjutBaca(akhir + 1)));
        await tester.pumpAndSettle();
        await tester.tap(find.text(MateriStrings.selesai));
        await tester.pumpAndSettle();

        final provider = Provider.of<MateriProvider>(
          tester.element(find.byType(DetailMateriScreen, skipOffstage: false)),
          listen: false,
        );
        expect(provider.selesaiDibaca(m1.id), isTrue);
        expect(provider.bagianTerakhir(m1.id), akhir);
        // Sheet di atas Pembaca, tanpa SnackBar.
        expect(find.byType(SnackBar), findsNothing);
        expect(find.byType(MateriTuntasSheet), findsOneWidget);
        expect(find.text(MateriStrings.tuntasJudul), findsOneWidget);
        expect(
          find.text(MateriStrings.tuntasPesan(m1.mataKuliah)),
          findsOneWidget,
        );
        Finder nilaiUbin(String label, String nilai) => find.descendant(
          of: find.ancestor(
            of: find.text(label),
            matching: find.byType(UbinStat),
          ),
          matching: find.text(nilai),
        );
        expect(
          nilaiUbin(MateriStrings.ubinBagian, '${m1.jumlahBagian}'),
          findsOneWidget,
        );
        expect(
          nilaiUbin(MateriStrings.ubinMenitBaca, '${m1.menitBaca}'),
          findsOneWidget,
        );
        expect(
          nilaiUbin(
            MateriStrings.ubinTotalTuntas,
            '${provider.jumlahSelesaiDibaca}',
          ),
          findsOneWidget,
        );
        expect(tester.hasRunningAnimations, isFalse);

        // "Kembali ke materi": sheet & Pembaca tertutup → Detail Materi.
        await tester.tap(find.text(MateriStrings.kembaliKeMateri));
        await tester.pumpAndSettle();
        expect(find.byType(MateriTuntasSheet), findsNothing);
        expect(find.byType(PembacaMateriScreen), findsNothing);

        // Detail: label selesai, semua bagian bercentang, tanpa "Terakhir dibaca".
        expect(labelSelesai(), findsOneWidget);
        expect(find.byIcon(Icons.check), findsNWidgets(m1.bagian.length));
        expect(find.text(MateriStrings.terakhirDibaca), findsNothing);

        // "Baca lagi" membuka Bagian 1; status selesai tetap tersimpan.
        await tester.tap(find.text(MateriStrings.bacaLagi));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Bagian 1 dari ${m1.jumlahBagian}'),
          findsOneWidget,
        );
        expect(provider.selesaiDibaca(m1.id), isTrue);
      },
    );

    testWidgets('MateriCard: label "Selesai dibaca" kecil tanpa overflow', (
      tester,
    ) async {
      final m1 = DummyData.cariMateri('m1')!;
      DummyData.tandaiMateriSelesai(m1.id);
      await pasangHp(
        tester,
        Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            // Selebar kartu grid 2 kolom di HP 360 px.
            child: SizedBox(
              width: 150,
              height: MateriCard.tinggiSampul + MateriCard.tinggiIsi,
              child: MateriCard(materi: m1),
            ),
          ),
        ),
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is LabelStatus && w.teksTampil == MateriStrings.selesaiDibaca,
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    // 9-E20: bagian 2 dihitung dibaca begitu Pembaca ditutup, jadi yang
    // dilanjutkan bagian 3 (dulu: bagian 2 lagi).
    testWidgets('progres baca: "Mulai baca" → "Lanjut baca (Bagian 3)"', (
      tester,
    ) async {
      await pasangHp(tester, const DetailMateriScreen(materiId: 'm1'));
      expect(find.text(MateriStrings.mulaiBaca), findsOneWidget);

      await tester.tap(find.text(MateriStrings.mulaiBaca));
      await tester.pumpAndSettle();
      expect(find.byType(PembacaMateriScreen), findsOneWidget);
      await tester.tap(find.text(MateriStrings.berikutnya));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      final provider = Provider.of<MateriProvider>(
        tester.element(find.byType(DetailMateriScreen)),
        listen: false,
      );
      expect(provider.pernahDibuka('m1'), isTrue);
      expect(provider.bagianTerakhir('m1'), 1);
      expect(provider.bagianDibaca('m1'), {0, 1});
      expect(find.text(MateriStrings.lanjutBaca(3)), findsOneWidget);

      // Mengetuk baris daftar isi membuka Pembaca langsung di bagian itu.
      final m1 = DummyData.cariMateri('m1')!;
      final baris = find.text(m1.bagian[2].judul);
      await Scrollable.ensureVisible(tester.element(baris), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(baris);
      await tester.pumpAndSettle();
      expect(find.textContaining('Bagian 3 dari 4'), findsOneWidget);
    });

    test('catatBagian: pembukaan pertama di bagian 0 tetap tercatat', () {
      final provider = MateriProvider();
      var berubah = 0;
      provider.addListener(() => berubah++);
      expect(provider.pernahDibuka('m3'), isFalse);
      provider.catatBagian('m3', 0);
      expect(provider.pernahDibuka('m3'), isTrue);
      expect(berubah, 1);
      provider.catatBagian('m3', 0);
      expect(berubah, 1);
    });

    test('rekomendasi Beranda Nadia: ≥2 sirkel mendatang di KRS yang belum diikuti', () {
      final krs = DummyData.mataKuliahKrs;
      final rekomendasi = DummyData.sirkelMendatang()
          .where(
            (s) =>
                krs.contains(s.mataKuliah) &&
                !DummyData.sudahGabung(s.id) &&
                !s.penuh,
          )
          .toList();
      expect(rekomendasi.length, greaterThanOrEqualTo(2));

      final baru = [
        for (final id in SirkelData.idRekomendasiNadia)
          DummyData.cariSirkel(id)!,
      ];
      expect(baru.map((s) => s.mode).toSet(), {
        ModeBelajar.online,
        ModeBelajar.offline,
      });
      for (final s in baru) {
        expect(krs, contains(s.mataKuliah), reason: s.id);
        expect(rekomendasi, contains(s), reason: s.id);
        // Tidak bentrok dengan jadwal Nadia.
        expect(DummyData.cariBentrok(s), isNull, reason: s.id);
        // Mentor SI angkatan lebih tua bernilai A/A-.
        expect(s.mentor.prodi, KurikulumData.si);
        expect(int.parse(s.mentor.angkatan), lessThan(2026));
        expect([
          'A',
          'A-',
        ], contains(DummyData.nilaiMataKuliah(s.mentor.id, s.mataKuliah)));
        // Tidak bentrok dengan sesi lain mentornya.
        for (final lain in DummyData.semuaSirkel) {
          if (lain.id == s.id || lain.mentor.id != s.mentor.id) continue;
          final tumpang =
              s.waktuMulai.isBefore(lain.waktuSelesai) &&
              lain.waktuMulai.isBefore(s.waktuSelesai);
          expect(tumpang, isFalse, reason: '${s.id} × ${lain.id}');
        }
      }
      // Jumlah materi tetap: mata kuliahnya sudah punya sirkel lain.
      for (final s in baru) {
        expect(
          DummyData.semuaSirkel.where((x) => x.mataKuliah == s.mataKuliah),
          hasLength(greaterThan(1)),
        );
      }
    });

    test('tambahSirkel menolak jadwal yang bentrok dengan sesi lain mentornya', () {
      final pertama = buatSirkelKalkulus(); // besok 13.00–14.30
      expect(pertama, isNotEmpty);
      final jumlahAwal = DummyData.semuaSirkel.length;

      HasilTerbit buat(DateTime mulai) => DummyData.tambahSirkel(
        mataKuliah: 'Kalkulus I',
        judul: 'Latihan Turunan',
        deskripsi: 'Latihan soal turunan berantai bersama-sama.',
        mode: ModeBelajar.online,
        lokasi: 'Zoom',
        waktuMulai: mulai,
        kuota: 6,
        cover: DummyData.cariSirkel('s1')!.cover,
      );

      final besok13 = besokJam13();
      // 9-E1: cariBentrokMentor dihapus; pemeriksa terpadu mencakup sesi dipandu.
      expect(
        DummyData.cariBentrokJadwal(besok13, Sesi.durasiBawaan)?.id,
        pertama,
      );
      // 13.30 tumpang tindih dengan 13.00–14.30 → ditolak tanpa perubahan data.
      final ditolak = buat(besok13.add(const Duration(minutes: 30)));
      expect(ditolak.status, StatusTerbit.bentrok);
      expect(ditolak.bentrok?.id, pertama);
      expect(DummyData.semuaSirkel.length, jumlahAwal);
      // Mulai tepat saat sesi pertama selesai → berurutan, diterima.
      expect(buat(besok13.add(Sesi.durasiBawaan)).berhasil, isTrue);
      expect(DummyData.semuaSirkel.length, jumlahAwal + 1);
    });
  });

  group('6.5 (6-E5): konsistensi tampilan', () {
    Future<void> pasangHp(WidgetTester tester, Widget layar) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      // Key baru → provider dibuat ulang (status mentor ikut terbaca baru).
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              home: layar,
              routes: _routesRender,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('BarAksiBawah di Detail Materi, Pembaca, Buat Sirkel', (
      tester,
    ) async {
      await pasangHp(tester, const DetailMateriScreen(materiId: 'm1'));
      expect(
        find.descendant(
          of: find.byType(BarAksiBawah),
          matching: find.text(MateriStrings.mulaiBaca),
        ),
        findsOneWidget,
      );
      // Simpan hanya di actions AppBar (bertooltip), tidak di bar bawah.
      expect(find.byType(IkonSimpan), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byTooltip(MateriStrings.tooltipSimpan),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(BarAksiBawah),
          matching: find.byType(IconButton),
        ),
        findsNothing,
      );

      await pasangHp(
        tester,
        PembacaMateriScreen(materi: DummyData.cariMateri('m1')!),
      );
      expect(
        find.descendant(
          of: find.byType(BarAksiBawah),
          matching: find.text(MateriStrings.berikutnya),
        ),
        findsOneWidget,
      );

      _jadikanMentor();
      await pasangHp(tester, const BuatSirkelScreen());
      expect(
        find.descendant(
          of: find.byType(BarAksiBawah),
          matching: find.text(BuatSirkelStrings.terbitkan),
        ),
        findsOneWidget,
      );
      // Kolom deskripsi kini berikon awalan seperti kolom lain.
      // 9-R6: kolom beberapa baris menggambar ikonnya sejajar baris pertama
      // (di atas tengah kolom), bukan lewat prefixIcon yang selalu di tengah.
      final deskripsi = find.widgetWithText(
        AppTextField,
        BuatSirkelStrings.deskripsi,
      );
      final ikon = find.descendant(
        of: deskripsi,
        matching: find.byIcon(Icons.notes),
      );
      expect(ikon, findsOneWidget);
      final kolom = tester.getRect(deskripsi);
      expect(tester.getCenter(ikon).dy, lessThan(kolom.top + kolom.height / 3));
    });

    testWidgets('Pembaca lewat named route /pembaca-materi (+ id tidak ada)', (
      tester,
    ) async {
      expect(AppRoutes.routes.containsKey(AppRoutes.pembacaMateri), isTrue);
      await pasangHp(tester, const DetailMateriScreen(materiId: 'm1'));
      await tester.tap(find.text(MateriStrings.mulaiBaca));
      await tester.pumpAndSettle();
      expect(find.byType(PembacaMateriScreen), findsOneWidget);
      expect(
        ModalRoute.of(tester.element(find.byType(PembacaMateriScreen)))
            ?.settings
            .name,
        AppRoutes.pembacaMateri,
      );

      // Argumen dengan id yang tidak ada → EmptyState, bukan error.
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pushNamed(
        AppRoutes.pembacaMateri,
        arguments: const PembacaMateriArgumen('tidak-ada'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(EmptyState), findsOneWidget);
    });

    // 8-E1: ilustrasi PNG + BingkaiIlustrasi diganti IlustrasiKursi yang
    // digambar dari warna tema, jadi tidak perlu bingkai khusus tema gelap.
    testWidgets(
      'EmptyState: IlustrasiKursi (tanpa gambar PNG) terang & gelap',
      (tester) async {
        for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
          await tester.pumpWidget(
            KeyedSubtree(
              key: UniqueKey(),
              child: MaterialApp(
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: mode,
                home: const Scaffold(
                  body: EmptyState(title: 'Kosong', message: 'Belum ada isi.'),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.byType(IlustrasiKursi),
            findsOneWidget,
            reason: mode.name,
          );
          expect(find.byType(Image), findsNothing, reason: mode.name);
        }
      },
    );
  });

  group('Iterasi 7 (7-E1): sirkel semester 1–8 untuk semua prodi', () {
    test(
      'setiap prodi × semester 1–8: ≥2 sirkel mendatang yang masih ada kursi',
      () {
        // Sirkel penuh tidak dihitung, jadi syarat "minimal satu masih ada
        // kursi" juga terpenuhi.
        final terbuka = DummyData.sirkelMendatang().where((s) => !s.penuh);
        for (final prodi in KurikulumData.daftarProdi) {
          for (var smt = 1; smt <= KurikulumData.semesterAkhir; smt++) {
            // Mata kuliah prodi + mata kuliah umum semester itu (dicocokkan lewat kode).
            final kode = {
              for (final mk in KurikulumData.mataKuliahSemester(prodi, smt))
                mk.kode,
            };
            final cocok = terbuka.where(
              (s) => kode.contains(mataKuliahSirkel(s).kode),
            );
            expect(
              cocok.length,
              greaterThanOrEqualTo(2),
              reason: '$prodi semester $smt',
            );
          }
        }
      },
    );

    test(
      'setiap sirkel: mentor sudah lulus mata kuliahnya dengan nilai A/A-',
      () {
        for (final s in DummyData.semuaSirkel) {
          final mk = mataKuliahSirkel(s);
          final alasan = '${s.id} ${s.mataKuliah} (${s.mentor.nama})';
          expect(
            [s.mentor.prodi, MataKuliah.prodiUmum],
            contains(mk.prodi),
            reason: alasan,
          );
          final akademik = DummyData.cariDataAkademik(s.mentor.nim)!;
          expect(akademik.semester, greaterThan(mk.semester), reason: alasan);
          expect(
            ['A', 'A-'],
            contains(akademik.transkrip[s.mataKuliah]),
            reason: alasan,
          );
          // Semester 7–8 (termasuk Kerja Praktik & Skripsi): angkatan ≤ 2022.
          if (mk.semester >= 7) {
            expect(
              int.parse(s.mentor.angkatan),
              lessThanOrEqualTo(2022),
              reason: alasan,
            );
          }
        }
      },
    );

    test('mentor angkatan 2022 di setiap prodi; NIM & email unik', () {
      for (final prodi in KurikulumData.daftarProdi) {
        expect(
          AkunData.semuaPengguna.any(
            (p) =>
                p.isMentor &&
                p.prodi == prodi &&
                int.parse(p.angkatan) <= 2022 &&
                AkademikData.prodiNim(p.nim) == prodi,
          ),
          isTrue,
          reason: prodi,
        );
      }
      final nim = AkunData.semuaPengguna.map((p) => p.nim).toSet();
      expect(nim, hasLength(AkunData.semuaPengguna.length));
      for (final p in AkunData.semuaPengguna.where((p) => p.isMentor)) {
        expect(
          DummyData.masuk(p.email, DummyData.kataSandiContoh),
          HasilMasuk.berhasil,
        );
      }
    });

    test('tidak ada mentor dengan dua sesi yang tumpang tindih', () {
      final daftar = DummyData.semuaSirkel;
      for (var i = 0; i < daftar.length; i++) {
        for (var j = i + 1; j < daftar.length; j++) {
          final a = daftar[i];
          final b = daftar[j];
          if (a.mentor.id != b.mentor.id) continue;
          final tumpang =
              a.waktuMulai.isBefore(b.waktuSelesai) &&
              b.waktuMulai.isBefore(a.waktuSelesai);
          expect(tumpang, isFalse, reason: '${a.id} × ${b.id}');
        }
      }
    });

    test(
      'sirkel baru semester 5–8 mendatang, tidak penuh, sebagian hampir penuh',
      () {
        final sekarang = DateTime.now();
        final lanjut = DummyData.semuaSirkel
            .where((s) => mataKuliahSirkel(s).semester >= 5)
            .toList();
        expect(lanjut, isNotEmpty);
        for (final s in lanjut) {
          expect(s.sudahSelesai(sekarang), isFalse, reason: s.id);
          expect(s.penuh, isFalse, reason: s.id);
          expect(s.id, 'g-${mataKuliahSirkel(s).kode.toLowerCase()}');
        }
        expect(lanjut.where((s) => s.sisaKursi <= 2), isNotEmpty);
        expect(lanjut.map((s) => s.mode).toSet(), ModeBelajar.values.toSet());
      },
    );

    test(
      'akun uji semester lanjut: Jelajah per mata kuliah KRS & rekomendasi',
      () {
        for (final akun in akunUjiLanjut) {
          DummyData.resetUntukTes();
          daftarAkunUji(akun);
          final akademik = DummyData.akademikAktif();
          expect(
            akademik.semester,
            AkademikData.semesterNim(akun.nim, DateTime.now()),
          );
          expect(akademik.semester, greaterThanOrEqualTo(5), reason: akun.nim);

          final mendatang = DummyData.sirkelMendatang();
          final bersirkel = {for (final s in mendatang) s.mataKuliah};
          final krsBersirkel = akademik.krs.where(bersirkel.contains).toList();
          expect(krsBersirkel, isNotEmpty, reason: akun.nim);
          for (final mk in krsBersirkel) {
            final hasil = saringSirkel(
              mendatang,
              filter: FilterSirkel(mataKuliah: {mk}),
            );
            expect(hasil, isNotEmpty, reason: '${akun.nim} $mk');
          }
          expect(rekomendasiBeranda(), isNotEmpty, reason: akun.nim);
        }
      },
    );

    test('Nadia tetap; Andi punya sirkel di KRS-nya tetapi bukan peserta', () {
      // Rekomendasi Beranda Nadia (maks 3) tetap r1, r2, s6; jadwalnya tetap.
      expect(rekomendasiBeranda().take(3).map((s) => s.id).toList(), [
        ...SirkelData.idRekomendasiNadia,
        's6',
      ]);
      expect(
        DummyData.jadwalPengguna().map((s) => s.sirkelId),
        unorderedEquals(['s1', 's2', 's3']),
      );

      masukSebagaiKakakTingkat();
      for (final s in DummyData.semuaSirkel) {
        expect(
          s.anggota.any((a) => a.id == AkunData.kakakTingkat.id),
          isFalse,
          reason: s.id,
        );
      }
      expect(DummyData.sirkelDiikuti, isEmpty);
      expect(rekomendasiBeranda(), isNotEmpty);
    });
  });

  group('Iterasi 7 (7.3b): Buat Sirkel tanpa mata kuliah terverifikasi', () {
    testWidgets(
      'mentor tanpa mata kuliah: EmptyState + "Kelola mata kuliah", tanpa '
      'Terbitkan; setelah tambahan terverifikasi form tampil',
      (tester) async {
        _mentorTanpaMataKuliah();
        expect(DummyData.statusMentor, StatusMentor.mentor);
        expect(DummyData.mataKuliahMentorAktif, isEmpty);
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              home: const BuatSirkelScreen(),
              routes: {
                AppRoutes.pengajuanMentor: (_) => const PengajuanMentorScreen(),
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text(BuatSirkelStrings.tanpaMataKuliahJudul),
          findsOneWidget,
        );
        expect(find.text(BuatSirkelStrings.terbitkan), findsNothing);
        expect(find.byType(BarAksiBawah), findsNothing);
        expect(find.byType(Form), findsNothing);

        await tester.tap(
          find.widgetWithText(
            OutlinedButton,
            BuatSirkelStrings.kelolaMataKuliah,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.widgetWithText(AppBar, ProfilStrings.kelolaMataKuliah),
          findsOneWidget,
        );

        // Kalkulus I (yang dilepas) diajukan lagi dari mode kelola.
        final mk = find.widgetWithText(CheckboxListTile, 'Kalkulus I');
        await Scrollable.ensureVisible(tester.element(mk), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(mk);
        await tester.pumpAndSettle();
        final ajukan = find.widgetWithText(
          FilledButton,
          ProfilStrings.ajukanJumlah(1),
        );
        await Scrollable.ensureVisible(tester.element(ajukan), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(ajukan);
        await tester.pumpAndSettle();

        // Kembali ke Buat Sirkel: masih menunggu tinjauan → tetap EmptyState.
        expect(find.byType(PengajuanMentorScreen), findsNothing);
        expect(
          find.text(BuatSirkelStrings.tanpaMataKuliahJudul),
          findsOneWidget,
        );

        // 30 detik kemudian terverifikasi → form tampil tanpa membuka ulang.
        await tester.pump(DummyData.lamaPeninjauanMentor);
        await tester.pumpAndSettle();
        expect(find.text(BuatSirkelStrings.tanpaMataKuliahJudul), findsNothing);
        expect(find.byType(Form), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(BarAksiBawah),
            matching: find.text(BuatSirkelStrings.terbitkan),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('peserta yang membuka form langsung tetap melihat form', (
      tester,
    ) async {
      // Status selain mentor tidak diubah oleh 7.3b (pintu masuknya dijaga
      // bukaBuatSirkel); EmptyState khusus mentor tanpa mata kuliah.
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const BuatSirkelScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(DummyData.statusMentor, StatusMentor.peserta);
      expect(find.text(BuatSirkelStrings.tanpaMataKuliahJudul), findsNothing);
      expect(find.byType(Form), findsOneWidget);
    });
  });

  group('Iterasi 7 (7-E4): audit akhir — materi tidak ditemukan', () {
    Finder tombolKembali() =>
        find.widgetWithText(OutlinedButton, MateriStrings.kembaliKeRuangMateri);

    /// MainShell (Nadia) 360×800 dengan route materi terdaftar.
    Future<void> pasangShell(WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: const MainShell(),
            routes: {
              AppRoutes.detailMateri: (_) => const DetailMateriScreen(),
              AppRoutes.pembacaMateri: (_) => const PembacaMateriRute(),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// Mengetuk "Kembali ke Ruang Materi" lalu memastikan tab Materi aktif.
    Future<void> kembaliKeMateri(WidgetTester tester) async {
      expect(find.text(MateriStrings.tidakDitemukan), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(EmptyState),
          matching: find.byType(FilledButton),
        ),
        findsNothing,
      );
      await tester.tap(tombolKembali());
      await tester.pumpAndSettle();
      expect(find.text(MateriStrings.tidakDitemukan), findsNothing);
      expect(
        tester.state<MainShellState>(find.byType(MainShell)).indexAktif,
        MainShell.tabMateri,
      );
    }

    testWidgets('Detail Materi (id tidak ada) → tab Materi', (tester) async {
      await pasangShell(tester);
      Navigator.of(tester.element(find.byType(MainShell)))
          .pushNamed(AppRoutes.detailMateri, arguments: 'tidak-ada');
      await tester.pumpAndSettle();
      await kembaliKeMateri(tester);
    });

    testWidgets('Pembaca (id tidak ada) → tab Materi', (tester) async {
      await pasangShell(tester);
      Navigator.of(tester.element(find.byType(MainShell))).pushNamed(
        AppRoutes.pembacaMateri,
        arguments: const PembacaMateriArgumen('tidak-ada'),
      );
      await tester.pumpAndSettle();
      await kembaliKeMateri(tester);
    });

    testWidgets('tanpa halaman sebelumnya: diganti MainShell di tab Materi', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: const DetailMateriScreen(materiId: 'tidak-ada'),
            routes: {AppRoutes.home: AppRoutes.routes[AppRoutes.home]!},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await kembaliKeMateri(tester);
    });
  });

  group('6.5: render', () {
    testWidgets('Ruang Materi (Semua & KRS saya, + keyboard dropdown)', (
      tester,
    ) async {
      await _ujiRender(tester, () => const Scaffold(body: RuangMateriScreen()));
      // 7-E3: DropdownMenu mata kuliah difokuskan dengan keyboard terbuka.
      await _ujiKeyboard(
        tester,
        () => const Scaffold(body: RuangMateriScreen()),
        find.byType(DropdownMenu<String>),
      );
      await _ujiRender(
        tester,
        () => const Scaffold(body: RuangMateriScreen()),
        siapkan: (tester) async {
          await tester.tap(
            find.widgetWithText(ChoiceChip, MateriStrings.krsSaya),
          );
          await tester.pumpAndSettle();
        },
      );
    });

    testWidgets('Detail Materi & Pembaca (+ id tidak ada)', (tester) async {
      await _ujiRender(tester, () => const DetailMateriScreen(materiId: 'm1'));
      await _ujiRender(
        tester,
        () => const DetailMateriScreen(materiId: 'tidak-ada'),
      );
      // 7-E3: materi selesai dibaca (label, semua centang, "Baca lagi").
      await _ujiRender(
        tester,
        () => const DetailMateriScreen(materiId: 'm1'),
        sebelum: () => DummyData.tandaiMateriSelesai('m1'),
      );
      await _ujiRender(
        tester,
        () => const DetailMateriScreen(materiId: 'm1'),
        siapkan: (tester) async {
          await tester.tap(find.text(MateriStrings.mulaiBaca));
          await tester.pumpAndSettle();
          expect(find.byType(PembacaMateriScreen), findsOneWidget);
        },
      );
      // 7-E4: Pembaca tanpa materi (id tidak ada) dengan aksi kembali.
      await _ujiRender(
        tester,
        () => const PembacaMateriRute(),
        siapkan: (tester) async {
          expect(find.text(MateriStrings.kembaliKeRuangMateri), findsOneWidget);
        },
      );
    });

    testWidgets('7-E4: Pembaca materi bertabel lebar & berkode panjang', (
      tester,
    ) async {
      // Dipilih dari data: tabel dengan kolom terbanyak, kode dengan baris
      // terbanyak, dan kode dengan baris terpanjang. Tabel & kode digeser
      // mendatar sehingga tidak ada RIGHT OVERFLOWED di 360 px.
      final pilihan = [
        materiTerbesar((b) => b.tabel?.kolom.length ?? 0),
        materiTerbesar(jumlahBarisKode),
        materiTerbesar(barisKodeTerpanjang),
      ];
      for (final (materi, bagian) in pilihan) {
        await _ujiRender(
          tester,
          () => PembacaMateriScreen(materi: materi, bagianAwal: bagian),
          label: '${materi.id} bagian ${bagian + 1}',
          siapkan: (tester) async {
            expect(find.byType(PembacaMateriScreen), findsOneWidget);
          },
        );
      }
    });

    testWidgets('7.4b: thumbnail Pembaca tanpa overflow saat carousel digeser '
        '(item tepi menyempit)', (tester) async {
      // Materi 4 bagian dibuka di bagian terakhir (carousel melompat ke ujung),
      // lalu carousel digeser sedikit demi sedikit agar item tepi melewati
      // berbagai lebar, termasuk yang sangat sempit.
      final materi = DummyData.semuaMateri.firstWhere(
        (m) => m.jumlahBagian == 4,
      );
      addTearDown(tester.view.reset);
      for (final ukuran in const [
        Size(360, 800),
        Size(768, 1024),
        Size(1280, 800),
      ]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        DummyData.resetUntukTes();
        tester.view.physicalSize = ukuran;
        tester.view.devicePixelRatio = 1.0;
        await tester.pumpWidget(
          KeyedSubtree(
            key: UniqueKey(),
            child: pasangDenganProvider(
              MaterialApp(
                theme: AppTheme.light(),
                routes: _routesRender,
                home: PembacaMateriScreen(
                  materi: materi,
                  bagianAwal: materi.jumlahBagian - 1,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final nama =
            '${materi.id} ${ukuran.width.toInt()}×'
            '${ukuran.height.toInt()}';
        expect(tester.takeException(), isNull, reason: nama);

        final carousel = find.byType(CarouselView);
        expect(carousel, findsOneWidget, reason: nama);
        for (final arah in const [Offset(12, 0), Offset(-12, 0)]) {
          for (var i = 0; i < 10; i++) {
            await tester.drag(carousel, arah);
            await tester.pump();
            expect(tester.takeException(), isNull, reason: '$nama geser $i');
          }
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: nama);
        }
      }
    });

    testWidgets('7.3b: Buat Sirkel mentor tanpa mata kuliah (EmptyState)', (
      tester,
    ) async {
      await _ujiRender(
        tester,
        () => const BuatSirkelScreen(),
        sebelum: _mentorTanpaMataKuliah,
        siapkan: (tester) async {
          expect(
            find.text(BuatSirkelStrings.tanpaMataKuliahJudul),
            findsOneWidget,
          );
          expect(find.byType(BarAksiBawah), findsNothing);
        },
      );
    });

    testWidgets('Buat Sirkel, pemilih sampul, dialog khusus mentor (+ kb)', (
      tester,
    ) async {
      await _ujiRender(
        tester,
        () => const BuatSirkelScreen(),
        sebelum: _jadikanMentor,
      );
      await _ujiRender(
        tester,
        () => const BuatSirkelScreen(),
        sebelum: _jadikanMentor,
        siapkan: (tester) async {
          await tester.tap(find.byType(SirkelCard));
          await tester.pumpAndSettle();
          expect(find.byType(BottomSheet), findsOneWidget);
        },
      );
      // Peserta (Nadia) → dialog "Khusus mentor".
      await _ujiRender(
        tester,
        () => const Scaffold(),
        siapkan: (tester) async {
          bukaBuatSirkel(tester.element(find.byType(Scaffold).first));
          await tester.pumpAndSettle();
          expect(find.byType(AlertDialog), findsOneWidget);
          // 7-E5: AlertDialog bisa digulir (aman di HP landscape).
          expect(
            tester.widget<AlertDialog>(find.byType(AlertDialog)).scrollable,
            isTrue,
          );
        },
      );
      await _ujiKeyboard(
        tester,
        () => const BuatSirkelScreen(),
        find.widgetWithText(TextFormField, BuatSirkelStrings.judulSirkel),
        sebelum: _jadikanMentor,
      );
    });

    testWidgets(
      '7-E5: DatePicker & TimePicker (dialog bawaan) dari Buat Sirkel',
      (tester) async {
        for (final (label, jenis) in [
          (BuatSirkelStrings.tanggal, DatePickerDialog),
          (BuatSirkelStrings.jam, TimePickerDialog),
        ]) {
          await _ujiRender(
            tester,
            () => const BuatSirkelScreen(),
            sebelum: _jadikanMentor,
            label: label,
            siapkan: (tester) async {
              final kolom = find.text(label);
              await Scrollable.ensureVisible(
                tester.element(kolom),
                alignment: 0.5,
              );
              await tester.pumpAndSettle();
              await tester.tap(kolom, warnIfMissed: false);
              await tester.pumpAndSettle();
              expect(find.byType(jenis), findsOneWidget);
            },
          );
        }
      },
    );
  });

  group('Iterasi 7 (7.5b): semester tingkat akhir', () {
    test(
      'AppStrings.labelSemester: 1–8 "Semester N", 9–14 "Tingkat akhir"',
      () {
        expect(AppStrings.tingkatAkhir, 'Tingkat akhir');
        expect(AppStrings.labelSemester(5), 'Semester 5');
        expect(AppStrings.labelSemester(8), 'Semester 8');
        expect(AppStrings.labelSemester(9), AppStrings.tingkatAkhir);
        expect(AppStrings.labelSemester(13), AppStrings.tingkatAkhir);
      },
    );

    test(
      'DataAkademik.tingkatAkhir dari NIM; aturan KRS & transkrip tetap',
      () {
        final tahun = DateTime.now().year;
        // NIM TI tiap angkatan (urut 10868); semester dihitung dari data.
        final semua = [
          for (var a = tahun - 7; a <= tahun; a++)
            DummyData.cariDataAkademik(
              '${(a % 100).toString().padLeft(2, '0')}1110868',
            ),
        ].whereType<DataAkademik>().toList();
        final akhir = semua.where((d) => d.tingkatAkhir).toList();
        final biasa = semua.where((d) => !d.tingkatAkhir).toList();
        expect(akhir, isNotEmpty);
        expect(biasa, isNotEmpty);
        for (final d in akhir) {
          expect(
            d.semester,
            inInclusiveRange(
              KurikulumData.semesterAkhir + 1,
              AkademikData.semesterMaksimal,
            ),
          );
          // KRS tetap mata kuliah semester 8; transkrip semester 1–8.
          expect(
            d.krs.toSet(),
            KurikulumData.mataKuliahSemester(
              d.prodi,
              KurikulumData.semesterAkhir,
            ).map((mk) => mk.nama).toSet(),
          );
          expect(d.transkrip, isNotEmpty);
        }
        for (final d in biasa) {
          expect(d.semester, lessThanOrEqualTo(KurikulumData.semesterAkhir));
        }
      },
    );
  });

  // 7.1b: grup ini sengaja paling akhir di file, karena test kartu memuat
  // font aplikasi dan font itu tetap terdaftar untuk test sesudahnya.
  group(
    'Iterasi 8 (8-E1): Konfeti, EmptyState IlustrasiKursi, getter baca',
    () {
      /// Memasang [isi] dengan tema terang; [animasiMati] meniru pengaturan
      /// "kurangi gerak".
      Future<void> pasangIsi(
        WidgetTester tester,
        Widget isi, {
        bool animasiMati = false,
      }) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            builder: animasiMati
                ? (context, child) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(disableAnimations: true),
                    child: child!,
                  )
                : null,
            home: Scaffold(body: Center(child: isi)),
          ),
        );
      }

      final pelukisKonfeti = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is PelukisKonfeti,
      );

      testWidgets(
        'Konfeti meledak sekali lalu hilang (pumpAndSettle selesai)',
        (tester) async {
          await pasangIsi(
            tester,
            const Konfeti(child: SizedBox(width: 200, height: 200)),
          );
          await tester.pump(AppMotion.konfeti ~/ 3);
          expect(pelukisKonfeti, findsOneWidget);
          final painter =
              tester.widget<CustomPaint>(pelukisKonfeti).painter!
                  as PelukisKonfeti;
          expect(painter.kemajuan, greaterThan(0));
          expect(painter.jumlah, 24);

          await tester.pumpAndSettle();
          expect(pelukisKonfeti, findsNothing);
          expect(tester.hasRunningAnimations, isFalse);
          // Tidak menangkap sentuhan dan tidak dibacakan.
          expect(
            find.descendant(
              of: find.byType(Konfeti),
              matching: find.byType(IgnorePointer),
            ),
            findsWidgets,
          );
        },
      );

      testWidgets('Konfeti tidak menggambar bila animasi dimatikan', (
        tester,
      ) async {
        await pasangIsi(
          tester,
          const Konfeti(child: SizedBox(width: 200, height: 200)),
          animasiMati: true,
        );
        expect(pelukisKonfeti, findsNothing);
        await tester.pump(AppMotion.konfeti ~/ 3);
        expect(pelukisKonfeti, findsNothing);
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('EmptyState: judul, pesan, aksi & IlustrasiKursi berikon', (
        tester,
      ) async {
        await pasangIsi(
          tester,
          EmptyState(
            title: 'Belum ada sirkel',
            message: 'Coba ubah filter.',
            ikon: Icons.search,
            action: OutlinedButton(onPressed: () {}, child: const Text('Aksi')),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Belum ada sirkel'), findsOneWidget);
        expect(find.text('Coba ubah filter.'), findsOneWidget);
        expect(find.widgetWithText(OutlinedButton, 'Aksi'), findsOneWidget);
        final ilustrasi = tester.widget<IlustrasiKursi>(
          find.byType(IlustrasiKursi),
        );
        expect(ilustrasi.ikon, Icons.search);
        expect(
          find.descendant(
            of: find.byType(IlustrasiKursi),
            matching: find.byIcon(Icons.search),
          ),
          findsOneWidget,
        );
        // Ilustrasi berputar masuk lalu diam di 0°.
        final putar = tester.widget<Transform>(
          find
              .descendant(
                of: find.byType(IlustrasiKursi),
                matching: find.byType(Transform),
              )
              .first,
        );
        expect(putar.transform, Matrix4.identity());
        expect(PelukisKursi.indeksTerisi, hasLength(3));
      });

      testWidgets('EmptyState ringkas: ilustrasi kecil', (tester) async {
        await pasangIsi(
          tester,
          const EmptyState(title: 'Kosong', message: 'Isi', ringkas: true),
        );
        await tester.pumpAndSettle();
        expect(tester.getSize(find.byType(IlustrasiKursi)), const Size(48, 48));
      });

      testWidgets('EmptyState render 4 ukuran × 2 tema', (tester) async {
        await _ujiRender(
          tester,
          () => Scaffold(
            appBar: AppBar(title: const Text('Uji')),
            body: EmptyState(
              title: 'Belum ada sirkel di mata kuliah ini',
              message: 'Coba lihat semua sirkel atau buat sirkel baru.',
              action: OutlinedButton(
                onPressed: () {},
                child: const Text('Lihat semua sirkel'),
              ),
            ),
          ),
          label: 'EmptyState',
        );
      });

      test('getter baca mengikuti catatBagian & tandaiSelesai', () {
        final provider = MateriProvider();
        final materi = provider.semua.firstWhere(
          (m) => !provider.pernahDibuka(m.id) && m.jumlahBagian >= 3,
        );
        final selesaiAwal = provider.jumlahSelesaiDibaca;
        final dibukaAwal = provider.jumlahPernahDibuka;
        // Cocok dengan hitungan langsung dari data.
        expect(
          selesaiAwal,
          provider.semua.where((m) => provider.selesaiDibaca(m.id)).length,
        );
        expect(provider.rasioBaca(materi.id), 0);
        expect(provider.rasioBaca('tidak-ada'), 0);

        provider.catatBagian(materi.id, 0);
        expect(provider.jumlahPernahDibuka, dibukaAwal + 1);
        expect(provider.rasioBaca(materi.id), 0);

        // 9-E20: membuka saja belum menambah progres; yang dibaca menambah.
        provider.catatBagian(materi.id, 2);
        expect(provider.rasioBaca(materi.id), 0);
        provider
          ..tandaiDibaca(materi.id, 0)
          ..tandaiDibaca(materi.id, 1);
        expect(provider.rasioBaca(materi.id), 2 / materi.jumlahBagian);
        expect(provider.jumlahSelesaiDibaca, selesaiAwal);

        provider.tandaiSelesai(materi.id);
        expect(provider.rasioBaca(materi.id), 1);
        expect(provider.jumlahSelesaiDibaca, selesaiAwal + 1);
        expect(provider.jumlahPernahDibuka, dibukaAwal + 1);
        expect(
          provider.jumlahSelesaiDibaca,
          lessThanOrEqualTo(provider.jumlahPernahDibuka),
        );
      });
    },
  );

  group('Iterasi 8 (8-E2): Materi clean-playful & sheet Materi tuntas', () {
    /// MainShell (Nadia) 360×800 dengan route Detail & Pembaca Materi.
    /// [sirkel] (opsional) = SirkelProvider uji yang menggantikan milik
    /// aplikasi.
    Future<void> pasangShell(
      WidgetTester tester, {
      SirkelProvider? sirkel,
    }) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final aplikasi = MaterialApp(
        theme: AppTheme.light(),
        home: const MainShell(),
        // Hanya route yang dipakai alur ini ('/' tidak boleh ada bila home
        // diisi).
        routes: {
          AppRoutes.detailMateri: AppRoutes.routes[AppRoutes.detailMateri]!,
          AppRoutes.pembacaMateri: AppRoutes.routes[AppRoutes.pembacaMateri]!,
        },
      );
      await tester.pumpWidget(
        pasangDenganProvider(
          sirkel == null
              ? aplikasi
              : ChangeNotifierProvider<SirkelProvider>.value(
                  value: sirkel,
                  child: aplikasi,
                ),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// Dari MainShell: buka Detail [materi] (tinggal bagian terakhir),
    /// "Lanjut baca" → Pembaca → "Selesai" → sheet Materi tuntas.
    Future<void> selesaikanMateri(WidgetTester tester, Materi materi) async {
      final akhir = materi.jumlahBagian - 1;
      bacaSampai(materi.id, akhir);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(AppRoutes.detailMateri, arguments: materi.id);
      await tester.pumpAndSettle();
      await tester.tap(find.text(MateriStrings.lanjutBaca(akhir + 1)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(MateriStrings.selesai));
      await tester.pumpAndSettle();
      expect(find.byType(MateriTuntasSheet), findsOneWidget);
    }

    bool adaSirkelMendatang(Materi m) =>
        DummyData.sirkelMendatang().any((s) => s.mataKuliah == m.mataKuliah);

    testWidgets('"Cari sirkel <mata kuliah>" → tab Jelajah ber-InputChip', (
      tester,
    ) async {
      final materi = DummyData.semuaMateri.firstWhere(adaSirkelMendatang);
      await pasangShell(tester);
      await selesaikanMateri(tester, materi);

      final tombol = find.widgetWithText(
        FilledButton,
        MateriStrings.cariSirkelMk(materi.mataKuliah),
      );
      expect(tombol, findsOneWidget);
      await tester.tap(tombol);
      await tester.pumpAndSettle();

      expect(find.byType(MateriTuntasSheet), findsNothing);
      expect(find.byType(PembacaMateriScreen), findsNothing);
      expect(find.byType(DetailMateriScreen), findsNothing);
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      expect(shell.indexAktif, MainShell.tabJelajah);
      expect(find.widgetWithText(InputChip, materi.mataKuliah), findsOneWidget);
      expect(
        Provider.of<MateriProvider>(
          tester.element(find.byType(MainShell)),
          listen: false,
        ).selesaiDibaca(materi.id),
        isTrue,
      );
    });

    testWidgets(
      'materi tanpa sirkel mendatang → "Jelajahi sirkel" tanpa filter',
      (tester) async {
        // Setiap materi punya sirkel di data, jadi keadaan "belum ada sirkel
        // mendatang" dibuat lewat provider uji (sama seperti _MateriTanpaKrs).
        final materi = DummyData.cariMateri('m1')!;
        final sirkel = _SirkelTanpaMendatang();
        await pasangShell(tester, sirkel: sirkel);
        await selesaikanMateri(tester, materi);

        expect(
          find.text(MateriStrings.cariSirkelMk(materi.mataKuliah)),
          findsNothing,
        );
        await tester.tap(
          find.widgetWithText(FilledButton, MateriStrings.jelajahiSirkel),
        );
        await tester.pumpAndSettle();
        final shell = tester.state<MainShellState>(find.byType(MainShell));
        expect(shell.indexAktif, MainShell.tabJelajah);
        expect(find.byType(InputChip), findsNothing);
      },
    );

    testWidgets('sheet digeser tutup = "Kembali ke materi"', (tester) async {
      final materi = DummyData.cariMateri('m1')!;
      await pasangShell(tester);
      await selesaikanMateri(tester, materi);

      // Menutup sheet tanpa memilih (seperti geser ke bawah / ketuk di luar).
      Navigator.of(tester.element(find.byType(MateriTuntasSheet))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(PembacaMateriScreen), findsNothing);
      expect(find.byType(DetailMateriScreen), findsOneWidget);
    });

    LinearProgressIndicator? barKartu(WidgetTester tester) {
      final bar = find.descendant(
        of: find.byType(MateriCard),
        matching: find.byType(LinearProgressIndicator),
      );
      return bar.evaluate().isEmpty
          ? null
          : tester.widget<LinearProgressIndicator>(bar);
    }

    Future<void> pasangKartu(WidgetTester tester, Materi materi) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 160,
                  height: MateriCard.tinggiSampul + MateriCard.tinggiIsi,
                  child: MateriCard(materi: materi),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('bar progres MateriCard = rasioBaca (belum dibuka: tanpa bar; '
        'baru dibuka bagian pertama: 0; selesai: tanpa bar)', (tester) async {
      final m1 = DummyData.cariMateri('m1')!;
      await pasangKartu(tester, m1);
      expect(barKartu(tester), isNull);

      DummyData.catatBagianMateri(m1.id, 0);
      await pasangKartu(tester, m1);
      expect(barKartu(tester)!.value, 0);

      bacaSampai(m1.id, 1);
      await pasangKartu(tester, m1);
      final provider = Provider.of<MateriProvider>(
        tester.element(find.byType(MateriCard)),
        listen: false,
      );
      expect(barKartu(tester)!.value, provider.rasioBaca(m1.id));
      expect(barKartu(tester)!.value, closeTo(1 / m1.jumlahBagian, 1e-9));
      expect(tester.takeException(), isNull);

      DummyData.tandaiMateriSelesai(m1.id);
      await pasangKartu(tester, m1);
      expect(barKartu(tester), isNull);
    });

    testWidgets('Detail Materi: cincin "N/M bagian" = rasioBaca, daftar isi '
        'bercentang bulat', (tester) async {
      final m1 = DummyData.cariMateri('m1')!;
      bacaSampai(m1.id, 1);
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: const DetailMateriScreen(materiId: 'm1'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final cincin = tester.widget<CincinProgres>(find.byType(CincinProgres));
      expect(cincin.nilai, closeTo(1 / m1.jumlahBagian, 1e-9));
      expect(
        find.text(MateriStrings.bagianDibaca(1, m1.jumlahBagian)),
        findsOneWidget,
      );
      expect(
        cincin.semanticsLabel,
        MateriStrings.semantikBagianDibaca(1, m1.jumlahBagian),
      );
      // 9-E12: di dalam cincin hanya angkanya; "bagian" tepat di bawahnya.
      final kata = find.text(MateriStrings.bagianKecil);
      expect(kata, findsOneWidget);
      expect(
        find.descendant(of: find.byType(CincinProgres), matching: kata),
        findsNothing,
      );
      expect(
        tester.getRect(kata).top,
        greaterThanOrEqualTo(tester.getRect(find.byType(CincinProgres)).bottom),
      );
      // Bagian 1 sudah dibaca (centang), bagian 2 terakhir dibuka.
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.text(MateriStrings.terakhirDibaca), findsOneWidget);
    });

    testWidgets('render sheet Materi tuntas: 4 ukuran × 2 tema', (
      tester,
    ) async {
      final m1 = DummyData.cariMateri('m1')!;
      await _ujiRender(
        tester,
        () => const DetailMateriScreen(materiId: 'm1'),
        sebelum: () => bacaSampai(m1.id, m1.jumlahBagian - 1),
        siapkan: (tester) async {
          await tester.tap(
            find.text(MateriStrings.lanjutBaca(m1.jumlahBagian)),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text(MateriStrings.selesai));
          await tester.pumpAndSettle();
          expect(find.byType(MateriTuntasSheet), findsOneWidget);
        },
      );
      // Detail Materi yang sedang dibaca (cincin sebagian) juga dirender.
      await _ujiRender(
        tester,
        () => const DetailMateriScreen(materiId: 'm1'),
        sebelum: () => bacaSampai(m1.id, 1),
      );
    });
  });

  group('Iterasi 8 (8-E3): Buat Sirkel clean-playful', () {
    Future<void> pasangFormE3(WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800) * 3.0;
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: {AppRoutes.detailSirkel: (_) => const DetailSirkelScreen()},
            home: const BuatSirkelScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> ketukE3(WidgetTester tester, Finder f) async {
      await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    testWidgets('form dalam 5 kartu bagian berjudul; urutan kolom tetap', (
      tester,
    ) async {
      await pasangFormE3(tester);
      final judul = [
        BuatSirkelStrings.bagianMataKuliah,
        BuatSirkelStrings.bagianDeskripsi,
        BuatSirkelStrings.bagianModeTempat,
        BuatSirkelStrings.bagianJadwal,
        BuatSirkelStrings.bagianKuota,
      ];
      final atas = <double>[];
      for (final j in judul) {
        final teks = find.text(j);
        expect(teks, findsOneWidget, reason: j);
        expect(
          // 9-E15: kartu bagian = Card kaca isi dari tema.
          find.ancestor(of: teks, matching: find.byType(Card)),
          findsOneWidget,
          reason: j,
        );
        atas.add(tester.getTopLeft(teks).dy);
      }
      // Kartu tersusun dari atas ke bawah sesuai urutan kolom lama.
      for (var i = 1; i < atas.length; i++) {
        expect(atas[i], greaterThan(atas[i - 1]));
      }
      // Kolom penting berada di kartunya masing-masing.
      expect(
        find.ancestor(
          of: find.byType(SegmentedButton<int>),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Card &&
                find
                    .descendant(
                      of: find.byWidget(w),
                      matching: find.text(BuatSirkelStrings.bagianJadwal),
                    )
                    .evaluate()
                    .isNotEmpty,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('SnackBar terbit memakai teks santai (konstanta)', (
      tester,
    ) async {
      DummyData.keluarSirkel('s3');
      await pasangFormE3(tester);
      await ketukE3(tester, find.byType(DropdownMenu<String>).first);
      await ketukE3(
        tester,
        find.widgetWithText(MenuItemButton, 'Kalkulus I').last,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, BuatSirkelStrings.judulSirkel),
        'Kupas Limit',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, BuatSirkelStrings.deskripsi),
        'Latihan soal limit dan turunan, bawa catatan kuliah.',
      );
      await ketukE3(tester, find.byType(DropdownMenu<String>).last);
      await ketukE3(tester, find.widgetWithText(MenuItemButton, 'Zoom').last);
      await isiTanggalDanJam(tester);
      await ketukE3(
        tester,
        find.widgetWithText(FilledButton, BuatSirkelStrings.terbitkan),
      );
      expect(find.byType(DetailSirkelScreen), findsOneWidget);
      expect(find.text(BuatSirkelStrings.berhasil), findsOneWidget);
    });

    testWidgets('sampul picker: terpilih berbingkai primary 3 px + centang '
        'dalam lingkaran yang memantul lalu diam', (tester) async {
      tester.view.physicalSize = const Size(360, 800) * 3.0;
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      final terpilih = AppAssets.covers[1];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () =>
                    showSampulPickerSheet(context, terpilih: terpilih),
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Buka'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final bingkai = find.byKey(kunciBingkaiTerpilih);
      expect(bingkai, findsOneWidget);
      final skema = Theme.of(tester.element(bingkai)).colorScheme;
      final hiasan =
          tester.widget<DecoratedBox>(bingkai).decoration as BoxDecoration;
      final garis = hiasan.border! as Border;
      expect(garis.top.color, skema.primary);
      expect(garis.top.width, 3);
      expect(find.byIcon(Icons.check), findsOneWidget);
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
      final lingkaran = tester.widget<Container>(
        find
            .ancestor(
              of: find.byIcon(Icons.check),
              matching: find.byType(Container),
            )
            .first,
      );
      expect((lingkaran.decoration! as BoxDecoration).color, skema.primary);
      // Hanya satu sampul yang ditandai.
      expect(find.byType(CoverImage), findsNWidgets(AppAssets.covers.length));
    });

    testWidgets('mentor tanpa mata kuliah: EmptyState santai berikon & '
        '"Kelola mata kuliah"', (tester) async {
      _mentorTanpaMataKuliah();
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const BuatSirkelScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(BuatSirkelStrings.tanpaMataKuliahJudul), findsOneWidget);
      expect(
        tester.widget<EmptyState>(find.byType(EmptyState)).ikon,
        Icons.menu_book_outlined,
      );
      expect(
        find.widgetWithText(OutlinedButton, BuatSirkelStrings.kelolaMataKuliah),
        findsOneWidget,
      );
    });

    testWidgets('dialog Khusus mentor (aksenContainer) & Sedang ditinjau '
        '(primaryContainer): ikon dalam lingkaran, tetap scrollable', (
      tester,
    ) async {
      Future<void> bukaDialog() async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              home: Scaffold(
                body: Builder(
                  builder: (context) => Center(
                    child: TextButton(
                      key: UniqueKey(),
                      onPressed: () => bukaBuatSirkel(context),
                      child: const Text('Buka'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Buka'));
        await tester.pumpAndSettle();
      }

      Color? latarIkon() => tester
          .widget<IkonLingkaranDialog>(find.byType(IkonLingkaranDialog))
          .latar;

      await bukaDialog();
      expect(find.text(BuatSirkelStrings.khususMentorJudul), findsOneWidget);
      final warna = Theme.of(tester.element(find.byType(AlertDialog)))
          .extension<WarnaSirkel>()!;
      expect(latarIkon(), warna.aksenContainer);
      expect(
        tester.widget<AlertDialog>(find.byType(AlertDialog)).scrollable,
        isTrue,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      DummyData.resetUntukTes();
      masukSebagaiKakakTingkat();
      DummyData.ajukanMentor(mataKuliah: ['Kalkulus I']);
      await bukaDialog();
      expect(find.text(BuatSirkelStrings.ditinjauJudul), findsOneWidget);
      final skema = Theme.of(tester.element(find.byType(AlertDialog)))
          .colorScheme;
      expect(latarIkon(), skema.primaryContainer);
      expect(
        tester.widget<AlertDialog>(find.byType(AlertDialog)).scrollable,
        isTrue,
      );
    });
  });

  group('Iterasi 8 (8-E4): audit akhir file Ethan', () {
    testWidgets('sampul picker: setiap ubin sampul ber-KetukMengecil dan '
        'ketuk tetap memilih sampul', (tester) async {
      tester.view.physicalSize = const Size(360, 800) * 3.0;
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      String? hasil;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => hasil = await showSampulPickerSheet(
                  context,
                  terpilih: AppAssets.covers.first,
                ),
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();
      final sheet = find.byType(BottomSheet);
      expect(
        find.descendant(of: sheet, matching: find.byType(KetukMengecil)),
        findsNWidgets(AppAssets.covers.length),
      );
      final ubinKedua = find
          .descendant(of: sheet, matching: find.byType(KetukMengecil))
          .at(1);
      await Scrollable.ensureVisible(tester.element(ubinKedua), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(ubinKedua);
      await tester.pumpAndSettle();
      expect(hasil, AppAssets.covers[1]);
    });

    testWidgets('Pembaca: animasi dimatikan → Berikutnya/Sebelumnya langsung '
        'pindah bagian (tanpa animateToPage berdurasi 0)', (tester) async {
      tester.view.physicalSize = const Size(360, 800) * 3.0;
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      final materi = DummyData.semuaMateri.firstWhere(
        (m) => m.jumlahBagian >= 3,
      );
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: PembacaMateriScreen(materi: materi, bagianAwal: 0),
          ),
        ),
      );
      await tester.pumpAndSettle();
      double nilai() => tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value!;
      expect(nilai(), closeTo(1 / materi.jumlahBagian, 1e-9));

      await tester.tap(find.text(MateriStrings.berikutnya));
      await tester.pump();
      expect(tester.takeException(), isNull);
      // Satu frame cukup: bagian berpindah tanpa animasi geser.
      expect(nilai(), closeTo(2 / materi.jumlahBagian, 1e-9));

      await tester.tap(find.text(MateriStrings.berikutnya));
      await tester.pump();
      expect(nilai(), closeTo(3 / materi.jumlahBagian, 1e-9));

      await tester.tap(find.text(MateriStrings.sebelumnya));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(nilai(), closeTo(2 / materi.jumlahBagian, 1e-9));
    });
  });

  group('Iterasi 9 (9-E1): bentrok terpadu, terbit, batas, keluar, lencana', () {
    /// Form Buat Sirkel untuk Nadia (mentor Kalkulus I); [sirkel] opsional
    /// menggantikan SirkelProvider aplikasi.
    Future<void> pasangFormE91(
      WidgetTester tester, {
      SirkelProvider? sirkel,
    }) async {
      tester.view.physicalSize = const Size(360, 800) * 3.0;
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      final aplikasi = MaterialApp(
        theme: AppTheme.light(),
        routes: {AppRoutes.detailSirkel: (_) => const DetailSirkelScreen()},
        home: const BuatSirkelScreen(),
      );
      await tester.pumpWidget(
        pasangDenganProvider(
          sirkel == null
              ? aplikasi
              : ChangeNotifierProvider<SirkelProvider>.value(
                  value: sirkel,
                  child: aplikasi,
                ),
        ),
      );
    }

    Future<void> ketukE91(WidgetTester tester, Finder f) async {
      await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    /// Mengisi seluruh form (jadwal: besok 16.00 dari picker) lalu Terbitkan.
    /// [setelahDitekan] dijalankan tepat setelah Terbitkan ditekan (9-E9).
    Future<void> isiDanTerbitkanE91(
      WidgetTester tester, {
      Future<void> Function()? setelahDitekan,
    }) async {
      await ketukE91(tester, find.byType(DropdownMenu<String>).first);
      await ketukE91(
        tester,
        find.widgetWithText(MenuItemButton, 'Kalkulus I').last,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, BuatSirkelStrings.judulSirkel),
        'Kupas Limit',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, BuatSirkelStrings.deskripsi),
        'Latihan soal limit dan turunan, bawa catatan kuliah.',
      );
      await ketukE91(tester, find.byType(DropdownMenu<String>).last);
      await ketukE91(tester, find.widgetWithText(MenuItemButton, 'Zoom').last);
      await isiTanggalDanJam(tester);
      final terbitkan = find.widgetWithText(
        FilledButton,
        BuatSirkelStrings.terbitkan,
      );
      if (setelahDitekan != null) {
        await Scrollable.ensureVisible(
          tester.element(terbitkan),
          alignment: 0.5,
        );
        await tester.pumpAndSettle();
        await tester.tap(terbitkan);
        await setelahDitekan();
        await tester.pumpAndSettle();
        return;
      }
      await ketukE91(tester, terbitkan);
    }

    /// Sirkel Kalkulus I yang dipandu Nadia pada [mulai] (lewat penjaga data).
    String pandu(DateTime mulai, {String judul = 'Latihan Integral'}) {
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      final hasil = DummyData.tambahSirkel(
        mataKuliah: 'Kalkulus I',
        judul: judul,
        deskripsi: 'Latihan soal integral tak tentu bersama-sama.',
        mode: ModeBelajar.online,
        lokasi: 'Zoom',
        waktuMulai: mulai,
        kuota: 6,
        cover: DummyData.cariSirkel('s1')!.cover,
      );
      expect(hasil.berhasil, isTrue, reason: 'sirkel uji $judul');
      return hasil.id!;
    }

    test('bentrok dengan sesi yang DIPANDU: gabung ditolak bentrok', () {
      final s4 = DummyData.cariSirkel('s4')!;
      expect(DummyData.sudahGabung('s4'), isFalse);
      expect(s4.penuh, isFalse);
      // Nadia memandu sesi tepat pada jadwal s4.
      final dipandu = pandu(s4.waktuMulai);

      expect(DummyData.cariBentrok(s4)?.id, dipandu);
      expect(
        DummyData.cariBentrokJadwal(s4.waktuMulai, s4.durasi)?.id,
        dipandu,
      );
      expect(SirkelProvider().gabung('s4'), HasilGabung.bentrok);
      expect(DummyData.sudahGabung('s4'), isFalse);
      // kecualiId melewati sirkel itu sendiri.
      expect(
        DummyData.cariBentrokJadwal(
          s4.waktuMulai,
          s4.durasi,
          kecualiId: dipandu,
        ),
        isNull,
      );
    });

    test('penjaga tambahSirkel kini juga menolak bentrok dengan sesi yang '
        'DIIKUTI (s3 besok 16.00), tanpa perubahan data & notifikasi', () {
      final provider = sirkelDenganNotifikasi();
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      final jumlahSirkel = DummyData.semuaSirkel.length;
      final jumlahNotifikasi = DummyData.notifikasi.length;
      var berubah = 0;
      provider.addListener(() => berubah++);

      final hasil = provider.tambahSirkel(
        mataKuliah: 'Kalkulus I',
        judul: 'Kupas Limit',
        deskripsi: 'Latihan soal limit dan turunan, bawa catatan kuliah.',
        mode: ModeBelajar.online,
        lokasi: 'Zoom',
        waktuMulai: besokJam16(),
        kuota: 6,
        cover: DummyData.cariSirkel('s1')!.cover,
      );

      expect(hasil.berhasil, isFalse);
      expect(hasil.status, StatusTerbit.bentrok);
      expect(hasil.bentrok?.id, 's3');
      expect(hasil.id, isNull);
      expect(DummyData.semuaSirkel.length, jumlahSirkel);
      expect(DummyData.notifikasi.length, jumlahNotifikasi);
      expect(berubah, 0);
    });

    testWidgets(
      'Buat Sirkel: bentrok dengan sesi yang dipandu → pesan bentrok, '
      'tetap di form, tanpa SnackBar terbit',
      (tester) async {
        DummyData.keluarSirkel('s3');
        final dipandu = pandu(besokJam16());
        final sesi = DummyData.cariSirkel(dipandu)!;
        final jumlahAwal = DummyData.semuaSirkel.length;
        await pasangFormE91(tester);

        await isiDanTerbitkanE91(tester);

        expect(
          find.text(
            BuatSirkelStrings.bentrok(
              '${sesi.mataKuliah} · ${sesi.judul}',
              '${formatTanggalSingkat(sesi.waktuMulai)} · '
                  '${formatRentangJam(sesi.waktuMulai, sesi.waktuSelesai)}',
            ),
          ),
          findsOneWidget,
        );
        expect(find.byType(BuatSirkelScreen), findsOneWidget);
        expect(find.byType(DetailSirkelScreen), findsNothing);
        expect(find.text(BuatSirkelStrings.berhasil), findsNothing);
        expect(DummyData.semuaSirkel.length, jumlahAwal);
      },
    );

    testWidgets('terbit ditolak penjaga data (validator form lolos) → tetap di '
        'form dengan pesan bentrok, bukan sukses palsu', (tester) async {
      // Provider uji membuat validator form tidak melihat bentrok, sehingga
      // penolakan datang dari DummyData.tambahSirkel (s3 besok 16.00).
      await pasangFormE91(tester, sirkel: _SirkelValidatorLonggar());
      final jumlahAwal = DummyData.semuaSirkel.length;
      final s3 = DummyData.cariSirkel('s3')!;

      await isiDanTerbitkanE91(tester);

      expect(find.byType(BuatSirkelScreen), findsOneWidget);
      expect(find.byType(DetailSirkelScreen), findsNothing);
      expect(find.text(BuatSirkelStrings.berhasil), findsNothing);
      expect(
        find.textContaining('${s3.mataKuliah} · ${s3.judul}'),
        findsOneWidget,
      );
      expect(DummyData.semuaSirkel.length, jumlahAwal);
    });

    testWidgets('terbit berhasil tetap pindah ke Detail + SnackBar terbit', (
      tester,
    ) async {
      DummyData.keluarSirkel('s3');
      await pasangFormE91(tester);

      await isiDanTerbitkanE91(tester);

      expect(find.byType(DetailSirkelScreen), findsOneWidget);
      expect(find.byType(BuatSirkelScreen), findsNothing);
      expect(find.text(BuatSirkelStrings.berhasil), findsOneWidget);
      expect(DummyData.semuaSirkel.first.judul, 'Kupas Limit');
    });

    // 9-E2: memakai helper form 9-E1 di grup ini.
    testWidgets('9-E2: terbit berhasil → getar berhasil sekali; ditolak '
        '(bentrok) → tanpa getar berhasil', (tester) async {
      DummyData.keluarSirkel('s3');
      await pasangFormE91(tester);
      final getar = _catatGetar(tester);
      await isiDanTerbitkanE91(tester);
      expect(find.byType(DetailSirkelScreen), findsOneWidget);
      expect(getar.where((g) => g == _getarBerhasil), hasLength(1));

      // Ditolak penjaga data (s3 besok 16.00 masih diikuti): tanpa getar.
      await tester.pumpWidget(const SizedBox.shrink());
      DummyData.resetUntukTes();
      await pasangFormE91(tester, sirkel: _SirkelValidatorLonggar());
      getar.clear();
      await isiDanTerbitkanE91(tester);
      expect(find.byType(BuatSirkelScreen), findsOneWidget);
      expect(getar.where((g) => g == _getarBerhasil), isEmpty);
    });

    // 9-E9: memakai helper form 9-E1 di grup ini.
    testWidgets('9-E9: Terbitkan ditolak (bentrok) → TombolProses tidak pernah '
        'menyusut atau bercentang', (tester) async {
      await pasangFormE91(tester, sirkel: _SirkelValidatorLonggar());
      await isiDanTerbitkanE91(
        tester,
        setelahDitekan: () async {
          for (var i = 0; i < 30; i++) {
            await tester.pump(const Duration(milliseconds: 16));
            expect(find.byType(CentangTergambar), findsNothing);
            expect(find.byType(CircularProgressIndicator), findsNothing);
          }
        },
      );
      expect(find.byType(BuatSirkelScreen), findsOneWidget);
      expect(
        find.ancestor(
          of: find.text(BuatSirkelStrings.terbitkan),
          matching: find.byType(TombolProses),
        ),
        findsOneWidget,
      );
    });

    test('batas 3 sirkel: data contoh memuat mentor dengan > 3 sirkel '
        'mendatang, jadi aturan diganti dan terbit tidak dibatasi', () {
      final sekarang = DateTime.now();
      final jumlah = <String, int>{};
      for (final s in DummyData.sirkelMendatang(sekarang)) {
        jumlah[s.mentor.id] = (jumlah[s.mentor.id] ?? 0) + 1;
      }
      final terbanyak = jumlah.entries.reduce(
        (a, b) => a.value >= b.value ? a : b,
      );
      expect(terbanyak.value, greaterThan(3));
      // Poin S&K tidak lagi menjanjikan batas yang tidak dijaga.
      expect(
        ProfilStrings.syaratKetentuan.any((p) => p.contains('maksimal 3')),
        isFalse,
      );

      // Mentor dengan sirkel mendatang terbanyak tetap bisa menerbitkan.
      final mentor = DummyData.pengguna.firstWhere(
        (p) => p.id == terbanyak.key,
      );
      DummyData.aktifkanAkunUntukTes(mentor.email);
      final mataKuliah = DummyData.mataKuliahTerverifikasi(mentor.id).first;
      final jauh = DateTime(
        sekarang.year,
        sekarang.month,
        sekarang.day + 40,
        10,
      );
      final hasil = DummyData.tambahSirkel(
        mataKuliah: mataKuliah,
        judul: 'Sesi Tambahan',
        deskripsi: 'Sesi tambahan untuk latihan soal bersama.',
        mode: ModeBelajar.online,
        lokasi: 'Zoom',
        waktuMulai: jauh,
        kuota: 6,
        cover: KurikulumData.sampul(mataKuliah),
      );
      expect(hasil.berhasil, isTrue);
    });

    test('keluarSirkel ditolak saat sesi sudah dimulai', () {
      final s1 = DummyData.cariSirkel('s1')!;
      final provider = SirkelProvider();
      var berubah = 0;
      provider.addListener(() => berubah++);

      // Tepat saat mulai dan saat sedang berlangsung: ditolak.
      expect(
        DummyData.keluarSirkel('s1', sekarang: s1.waktuMulai),
        HasilKeluar.sudahDimulai,
      );
      expect(
        provider.keluar(
          's1',
          sekarang: s1.waktuMulai.add(const Duration(minutes: 30)),
        ),
        HasilKeluar.sudahDimulai,
      );
      expect(berubah, 0);
      expect(DummyData.sudahGabung('s1'), isTrue);
      expect(DummyData.cariSirkel('s1')!.anggota.length, s1.anggota.length);

      // Penolakan lain tetap jelas.
      expect(DummyData.keluarSirkel('s4'), HasilKeluar.bukanAnggota);
      final dipandu = pandu(besokJam13());
      expect(DummyData.keluarSirkel(dipandu), HasilKeluar.mentor);

      // Sebelum mulai: berhasil.
      expect(provider.keluar('s1'), HasilKeluar.berhasil);
      expect(berubah, 1);
      expect(DummyData.sudahGabung('s1'), isFalse);
    });

    test('catatLencanaDidapat: true sekali lalu false; per akun', () {
      const id = 'lencana-uji';
      expect(DummyData.lencanaSudahDidapat(id), isFalse);
      expect(DummyData.catatLencanaDidapat(id), isTrue);
      expect(DummyData.catatLencanaDidapat(id), isFalse);
      expect(DummyData.lencanaSudahDidapat(id), isTrue);

      // Ganti akun: catatan Nadia tidak terbawa.
      masukSebagaiKakakTingkat();
      expect(DummyData.lencanaSudahDidapat(id), isFalse);
      expect(DummyData.catatLencanaDidapat(id), isTrue);

      // Kembali ke Nadia: catatannya tetap.
      DummyData.aktifkanAkunUntukTes(AkunData.nadia.email);
      expect(DummyData.lencanaSudahDidapat(id), isTrue);

      // Reset data mengosongkan catatan.
      DummyData.resetUntukTes();
      expect(DummyData.lencanaSudahDidapat(id), isFalse);
    });
  });

  group('Iterasi 9 (9-E2): Urungkan Detail Materi, teks Materi, keanggotaan '
      'akun contoh', () {
    Future<void> pasangDetailMateri(WidgetTester tester, String id) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: DetailMateriScreen(materiId: id),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    test('teks Materi: nama layar sesuai judul, subjudul tanpa titik, '
        '"menit" baku', () {
      expect(MateriStrings.kembaliKeRuangMateri, 'Kembali ke Ruang materi');
      expect(MateriStrings.kembaliKeRuangMateri, endsWith(MateriStrings.judul));
      expect(MateriStrings.subjudul, isNot(endsWith('.')));
      expect(MateriStrings.infoKartu(9), '9 menit');
      expect(MateriStrings.infoKartuSelesai(12), '12 halaman');
    });

    testWidgets('Detail Materi: hapus dari simpanan → SnackBar + Urungkan '
        'memulihkan simpanan di posisi semula; getar ringan', (tester) async {
      DummyData.aturMateriDisimpan(['m1', 'm2', 'm3']);
      final awal = DummyData.idMateriDisimpan;
      await pasangDetailMateri(tester, 'm2');
      final getar = _catatGetar(tester);

      await tester.tap(find.byTooltip(MateriStrings.tooltipBatalSimpan));
      await tester.pumpAndSettle();
      expect(DummyData.materiDisimpan('m2'), isFalse);
      expect(find.text(MateriStrings.dihapusDariSimpanan), findsOneWidget);
      expect(getar, [_getarRingan]);

      await tester.tap(find.text(AppStrings.urungkan));
      await tester.pumpAndSettle();
      expect(DummyData.materiDisimpan('m2'), isTrue);
      expect(DummyData.idMateriDisimpan, awal);
      expect(find.byTooltip(MateriStrings.tooltipBatalSimpan), findsOneWidget);
    });

    testWidgets('9-E10: SnackBar Urungkan materi hilang sendiri setelah 4 '
        'detik; tanpa diurungkan materi tetap terhapus', (tester) async {
      DummyData.aturMateriDisimpan(['m1', 'm2']);
      await pasangDetailMateri(tester, 'm2');
      await tester.tap(find.byTooltip(MateriStrings.tooltipBatalSimpan));
      await tester.pumpAndSettle();
      expect(find.text(MateriStrings.dihapusDariSimpanan), findsOneWidget);
      expect(find.text(AppStrings.urungkan), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      expect(DummyData.idMateriDisimpan, ['m1']);
    });

    testWidgets('Detail Materi: simpan → pulau aksi tanpa Urungkan + getar '
        'ringan', (tester) async {
      DummyData.aturMateriDisimpan([]);
      await pasangDetailMateri(tester, 'm1');
      final getar = _catatGetar(tester);
      await tester.tap(find.byTooltip(MateriStrings.tooltipSimpan));
      // Waktu tetap: pumpAndSettle menunggu hatinya selesai, dan pesannya sudah
      // pergi (9-R21).
      await tester.pump();
      await tester.pump(AppMotion.pulau);
      expect(DummyData.materiDisimpan('m1'), isTrue);
      expect(find.text(MateriStrings.disimpan), findsOneWidget);
      // 9-C9: konfirmasi sukses tanpa tombol = pulau aksi.
      expect(find.byType(SnackBar), findsNothing);
      expect(getar, [_getarRingan]);
    });

    testWidgets('sheet Materi tuntas tampil → getar berhasil sekali', (
      tester,
    ) async {
      await pasangDetailMateri(tester, 'm1');
      final getar = _catatGetar(tester);
      final suara = nyalakanSuara(tester);
      showMateriTuntasSheet(
        tester.element(find.byType(DetailMateriScreen)),
        materi: DummyData.cariMateri('m1')!,
        adaSirkel: true,
      );
      await tester.pumpAndSettle();
      expect(find.byType(MateriTuntasSheet), findsOneWidget);
      expect(getar, [_getarBerhasil]);
      // 9-J22: bersama suaranya.
      expect(ambilSuara(suara), ['berhasil']);
    });

    test('keanggotaan: diikuti awal = sirkel yang anggota-nya memuat akun; '
        'Nadia tetap s1–s3 + s8', () {
      expect(
        DummyData.sirkelDiikuti.map((s) => s.id).toList(),
        SirkelData.diikutiNadia,
      );

      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      final raka = AkunData.raka.id;
      final harapan = [
        for (final s in DummyData.semuaSirkel)
          if (s.anggota.any((a) => a.id == raka)) s.id,
      ];
      expect(harapan, contains('s2'));
      expect(
        DummyData.sirkelDiikuti
            .where((s) => s.mentor.id != raka)
            .map((s) => s.id)
            .toList(),
        harapan,
      );
      // Sesi s2 (mendatang) kini tampil di jadwal Raka.
      expect(DummyData.jadwalPengguna().any((x) => x.sirkelId == 's2'), isTrue);
      // Jam riwayat akun contoh 0 + sesi selesai yang ia ikuti sebagai peserta.
      final menitSelesai = [
        for (final s in DummyData.semuaSirkel)
          if (s.anggota.any((a) => a.id == raka) &&
              s.sudahSelesai(DateTime.now()))
            s.durasi.inMinutes,
      ].fold<int>(0, (a, b) => a + b);
      expect(DummyData.jumlahJamBelajar, menitSelesai / 60);

      // Akun baru & kakak tingkat (bukan anggota mana pun) tetap kosong.
      masukSebagaiKakakTingkat();
      expect(DummyData.sirkelDiikuti, isEmpty);
    });

    test(
      '9.2b invarian: setiap akun terdaftar tidak punya dua sesi yang '
      'tumpang tindih (dipandu atau diikuti, termasuk yang sudah selesai)',
      () {
        for (final akun in AkunData.semuaPengguna) {
          final sesi = [
            for (final s in DummyData.semuaSirkel)
              if (s.mentor.id == akun.id ||
                  s.anggota.any((a) => a.id == akun.id))
                s,
          ]..sort((a, b) => a.waktuMulai.compareTo(b.waktuMulai));
          for (var i = 0; i < sesi.length; i++) {
            for (var j = i + 1; j < sesi.length; j++) {
              final a = sesi[i];
              final b = sesi[j];
              final tumpang =
                  a.waktuMulai.isBefore(b.waktuSelesai) &&
                  b.waktuMulai.isBefore(a.waktuSelesai);
              expect(
                tumpang,
                isFalse,
                reason: '${akun.nama}: ${a.id} & ${b.id}',
              );
            }
          }
        }
        // Demo dialog bentrok Nadia tetap ada: s7 bertabrakan dengan s1.
        expect(DummyData.cariBentrok(DummyData.cariSirkel('s7')!)?.id, 's1');
      },
    );

    test('9.2b: anggota sirkel generator hanya peserta tanpa akun; jumlah '
        'anggota & kuota sesuai aturan generator', () {
      final terdaftar = {for (final p in AkunData.semuaPengguna) p.id};
      final pool = {for (final p in PesertaContoh.semua) p.id};
      final generator = [
        for (final s in DummyData.semuaSirkel)
          if (s.id.startsWith('g-')) s,
      ];
      final aturan = SirkelData.aturanGenerator;
      expect(generator, hasLength(aturan.length));
      for (final (i, s) in generator.indexed) {
        for (final a in s.anggota) {
          expect(terdaftar, isNot(contains(a.id)), reason: '${s.id} ${a.nama}');
          expect(pool, contains(a.id), reason: '${s.id} ${a.nama}');
        }
        expect(s.kuota, aturan[i].kuota, reason: s.id);
        expect(s.anggota, hasLength(aturan[i].peserta), reason: s.id);
      }
      // Sirkel buatan tangan: Nadia tetap di s1–s3 + s8.
      expect([
        for (final s in DummyData.semuaSirkel)
          if (s.anggota.any((a) => a.id == AkunData.nadia.id)) s.id,
      ], SirkelData.diikutiNadia);
    });

    test('9.2b: peserta tanpa akun tidak bisa masuk; NIM valid sesuai prodi, '
        'NIM & email unik dan tidak sama dengan akun mana pun', () {
      const pool = PesertaContoh.semua;
      final nimAkun = {for (final p in AkunData.semuaPengguna) p.nim};
      final emailAkun = {
        for (final p in AkunData.semuaPengguna) p.email.toLowerCase(),
      };
      expect({for (final p in pool) p.id}, hasLength(pool.length));
      expect({for (final p in pool) p.nim}, hasLength(pool.length));
      expect({for (final p in pool) p.email}, hasLength(pool.length));
      for (final p in pool) {
        expect(nimAkun, isNot(contains(p.nim)), reason: p.nama);
        expect(
          emailAkun,
          isNot(contains(p.email.toLowerCase())),
          reason: p.nama,
        );
        // NIM contoh Daftar & akun uji semester lanjut juga tidak dipakai.
        expect(['261200123', '241100123', '232100045'], isNot(contains(p.nim)));
        expect(p.email, endsWith('.ac.id'));
        final akademik = DummyData.cariDataAkademik(p.nim);
        expect(akademik, isNotNull, reason: p.nim);
        expect(akademik!.prodi, p.prodi, reason: p.nim);
        expect(
          DummyData.masuk(p.email, DummyData.kataSandiContoh),
          HasilMasuk.emailTidakTerdaftar,
          reason: p.email,
        );
      }
      expect(DummyData.penggunaAktif.id, AkunData.nadia.id);
    });

    test('9.2b: notifikasi lencana contoh Nadia = lencana yang benar-benar '
        'didapat, berformat kabarLencanaBaru', () {
      final rajin = progresLencanaSaatIni().firstWhere(
        (p) => p.id == IdLencana.rajinHadir,
      );
      expect(rajin.syaratTerpenuhi, isTrue);
      final teks = ProfilStrings.kabarLencanaBaru(
        rajin.lencana.nama,
        rajin.syarat,
      );
      expect(
        DummyData.notifikasi.where(
          (n) => n.jenis == JenisNotifikasi.lencana && n.teks == teks,
        ),
        hasLength(1),
      );
      expect(
        DummyData.notifikasi.any((n) => n.teks.contains('berturut-turut')),
        isFalse,
      );
    });

    test('Raka: gabung ke s2 → sudahGabung (nama tidak dobel); sesi yang '
        'tumpang tindih dengan s2 ditolak bentrok', () {
      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      final raka = AkunData.raka.id;
      int jumlahRakaDiS2() =>
          DummyData.cariSirkel('s2')!.anggota.where((a) => a.id == raka).length;

      expect(jumlahRakaDiS2(), 1);
      expect(DummyData.sudahGabung('s2'), isTrue);
      expect(SirkelProvider().gabung('s2'), HasilGabung.sudahGabung);
      expect(jumlahRakaDiS2(), 1);

      // Pemeriksa bentrok kini melihat s2.
      final s2 = DummyData.cariSirkel('s2')!;
      expect(
        DummyData.cariBentrokJadwal(
          s2.waktuMulai.add(const Duration(minutes: 30)),
          const Duration(minutes: 30),
        )?.id,
        's2',
      );
    });
  });

  group('Iterasi 9 (9-E3): ubah & batalkan sirkel, ringkasan minggu ini, '
      'bacaan terakhir', () {
    /// Email akun pemilik [userId] (akun terdaftar).
    String emailE93(String userId) =>
        AkunData.akunAwal.firstWhere((a) => a.userId == userId).email;

    /// Jadwal kosong pertama (lusa dst., 10.00–18.00) bagi pengguna aktif
    /// untuk memindahkan sirkel [id] berdurasi [durasi].
    DateTime slotKosongE93(String id, Duration durasi) {
      final s = DateTime.now();
      for (var hari = 2; hari < 30; hari++) {
        for (var jam = 10; jam <= 18; jam++) {
          final t = DateTime(s.year, s.month, s.day + hari, jam);
          if (DummyData.cariBentrokJadwal(t, durasi, kecualiId: id) == null) {
            return t;
          }
        }
      }
      fail('tidak ada jadwal kosong untuk $id');
    }

    /// Ringkasan minggu ini dihitung ulang di test (tanpa angka tetap):
    /// sesi peserta yang sudah selesai pada [sekarang] dan dimulai pada
    /// Senin–Minggu minggu itu.
    ({int sesi, double jam}) ringkasanHitungE93(DateTime sekarang) {
      final senin = DateTime(
        sekarang.year,
        sekarang.month,
        sekarang.day - sekarang.weekday + 1,
      );
      final seninDepan = DateTime(senin.year, senin.month, senin.day + 7);
      var sesi = 0;
      var menit = 0;
      for (final s in DummyData.sirkelDiikuti) {
        if (s.mentor.id == DummyData.penggunaAktif.id) continue;
        if (!s.sudahSelesai(sekarang)) continue;
        if (s.waktuMulai.isBefore(senin) ||
            !s.waktuMulai.isBefore(seninDepan)) {
          continue;
        }
        sesi++;
        menit += s.durasi.inMinutes;
      }
      return (sesi: sesi, jam: menit / 60);
    }

    Future<void> ketukE93(WidgetTester tester, Finder f) async {
      await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    /// Detail [id] sebagai halaman pertama; form mode ubah dibuka lewat route
    /// /buat-sirkel dengan argumen id (sama seperti menu mentor).
    Future<void> pasangDetailLaluUbahE93(WidgetTester tester, String id) async {
      tester.view.physicalSize = const Size(360, 800) * 3.0;
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: {AppRoutes.buatSirkel: (_) => const BuatSirkelScreen()},
            home: DetailSirkelScreen(sirkelId: id),
          ),
        ),
      );
      await tester.pumpAndSettle();
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .pushNamed(AppRoutes.buatSirkel, arguments: id);
      await tester.pumpAndSettle();
    }

    test('ubahSirkel: jadwal & kuota berubah, mata kuliah & anggota tetap, '
        'anggota berakun dikabari', () {
      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      final lama = DummyData.cariSirkel('s1')!;
      final mulai = slotKosongE93('s1', lama.durasi);
      final kuota = lama.kuota + 2;

      final hasil = SirkelProvider().ubahSirkel(
        's1',
        waktuMulai: mulai,
        kuota: kuota,
        lokasi: 'Discord',
      );
      expect(hasil.status, StatusUbah.berhasil);
      final baru = DummyData.cariSirkel('s1')!;
      expect(baru.waktuMulai, mulai);
      expect(baru.kuota, kuota);
      expect(baru.lokasi, 'Discord');
      expect(baru.mataKuliah, lama.mataKuliah);
      expect(
        baru.anggota.map((a) => a.id).toList(),
        lama.anggota.map((a) => a.id).toList(),
      );

      // Nadia (anggota s1) mendapat kabar jadwal di data akunnya.
      DummyData.aktifkanAkunUntukTes(AkunData.nadia.email);
      final kabar = DummyData.notifikasi.where(
        (n) => n.sirkelId == 's1' && n.jenis == JenisNotifikasi.jadwal,
      );
      expect(kabar, isNotEmpty);
      expect(kabar.first.teks, contains(baru.judul));
      expect(kabar.first.belumDibaca, isTrue);
    });

    test('ubahSirkel bentrok dengan jadwal mentor ditolak tanpa mengubah data; '
        'kuota di bawah jumlah anggota ditolak', () {
      // Nadia memandu sirkel baru; s3 (besok 16.00) ia ikuti sebagai peserta.
      final id = buatSirkelKalkulus();
      final s3 = DummyData.cariSirkel('s3')!;
      final hasil = DummyData.ubahSirkel(id, waktuMulai: s3.waktuMulai);
      expect(hasil.status, StatusUbah.bentrok);
      expect(hasil.bentrok?.id, 's3');
      expect(DummyData.cariSirkel(id)!.waktuMulai, besokJam13());

      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      final s1 = DummyData.cariSirkel('s1')!;
      final anggota = s1.anggota.length;
      expect(anggota, greaterThan(0));
      expect(
        DummyData.ubahSirkel('s1', kuota: anggota - 1).status,
        StatusUbah.kuotaKurang,
      );
      expect(DummyData.cariSirkel('s1')!.kuota, s1.kuota);
      expect(DummyData.ubahSirkel('s1', kuota: anggota).berhasil, isTrue);
      expect(DummyData.cariSirkel('s1')!.kuota, anggota);
    });

    test('ubah & batalkan: bukan mentor, sudah dimulai, dan jadwal lewat '
        'ditolak', () {
      final s1 = DummyData.cariSirkel('s1')!;
      // Nadia bukan mentor s1.
      expect(
        DummyData.ubahSirkel('s1', kuota: s1.kuota + 1).status,
        StatusUbah.bukanMentor,
      );
      expect(DummyData.batalkanSirkel('s1'), HasilBatal.bukanMentor);

      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      final berjalan = s1.waktuMulai.add(const Duration(minutes: 1));
      expect(
        DummyData.ubahSirkel('s1', kuota: s1.kuota, sekarang: berjalan).status,
        StatusUbah.sudahDimulai,
      );
      expect(
        DummyData.batalkanSirkel('s1', sekarang: berjalan),
        HasilBatal.sudahDimulai,
      );
      expect(
        DummyData.ubahSirkel(
          's1',
          waktuMulai: DateTime.now().subtract(const Duration(hours: 1)),
        ).status,
        StatusUbah.waktuLewat,
      );
      expect(DummyData.cariSirkel('s1')!.dibatalkan, isFalse);
    });

    test('batalkan s1 (Raka): hilang dari Jelajah, jadwal, bentrok, jam '
        'belajar, ringkasan; tetap di cariSirkel, Simpanan, Riwayat Nadia', () {
      final s1 = DummyData.cariSirkel('s1')!;
      final setelahSelesai = s1.waktuSelesai.add(const Duration(minutes: 1));
      // Kondisi awal Nadia: s1 tersimpan, di jadwal, terhitung jam belajar.
      SirkelProvider().toggleSimpan('s1');
      final jamDengan = DummyData.jumlahJamBelajarSejak(setelahSelesai);
      final ringkasDengan = DummyData.ringkasanMingguIniSejak(setelahSelesai);
      expect(DummyData.jadwalPengguna().map((x) => x.sirkelId), contains('s1'));
      expect(DummyData.cariBentrokJadwal(s1.waktuMulai, s1.durasi)?.id, 's1');

      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      final notifikasi = NotifikasiProvider();
      final hasil = SirkelProvider(notifikasi: notifikasi).batalkanSirkel('s1');
      expect(hasil, HasilBatal.berhasil);
      // Notifikasi gema untuk mentor (tanpa banner).
      expect(
        DummyData.notifikasi.any(
          (n) => n.teks.contains('dibatalkan. Anggota sudah dikabari'),
        ),
        isTrue,
      );
      expect(notifikasi.kabarAktif, isNull);
      expect(
        DummyData.sirkelMendatang().map((x) => x.id),
        isNot(contains('s1')),
      );
      // Jumlah dipandu (kartu status mentor) tidak menghitung s1 lagi.
      expect(
        DummyData.jumlahSirkelDipanduMendatang(AkunData.raka.id),
        DummyData.sirkelMendatang()
            .where((x) => x.mentor.id == AkunData.raka.id)
            .length,
      );

      DummyData.aktifkanAkunUntukTes(AkunData.nadia.email);
      final batal = DummyData.cariSirkel('s1');
      expect(batal?.dibatalkan, isTrue);
      expect(DummyData.sirkelDiikuti.map((x) => x.id), isNot(contains('s1')));
      expect(
        DummyData.jadwalPengguna().map((x) => x.sirkelId),
        isNot(contains('s1')),
      );
      expect(
        DummyData.cariBentrokJadwal(s1.waktuMulai, s1.durasi)?.id,
        isNot('s1'),
      );
      expect(
        DummyData.jumlahJamBelajarSejak(setelahSelesai),
        closeTo(jamDengan - s1.durasi.inMinutes / 60, 1e-9),
      );
      expect(
        DummyData.ringkasanMingguIniSejak(setelahSelesai).sesi,
        ringkasDengan.sesi - 1,
      );
      expect(
        DummyData.sirkelSelesai(setelahSelesai).map((x) => x.id),
        isNot(contains('s1')),
      );
      expect(DummyData.sirkelTersimpan.map((x) => x.id), contains('s1'));
      expect(
        DummyData.sirkelDibatalkanDiikuti.map((x) => x.id),
        contains('s1'),
      );
      // Kabar pembatalan di data akun Nadia; ketukannya membuka Detail.
      final kabar = DummyData.notifikasi.firstWhere(
        (n) => n.sirkelId == 's1' && n.teks.contains('dibatalkan mentor'),
      );
      expect(kabar.teks, contains(s1.judul));
      expect(kabar.belumDibaca, isTrue);
    });

    test('rekomendasi Beranda tidak memuat sirkel yang dibatalkan', () {
      final r1 = DummyData.cariSirkel('r1')!;
      expect(rekomendasiBeranda().map((s) => s.id), contains('r1'));
      DummyData.aktifkanAkunUntukTes(emailE93(r1.mentor.id));
      expect(DummyData.batalkanSirkel('r1'), HasilBatal.berhasil);
      DummyData.aktifkanAkunUntukTes(AkunData.nadia.email);
      expect(rekomendasiBeranda().map((s) => s.id), isNot(contains('r1')));
    });

    test('sirkel dibatalkan: gabung, keluar, ubah, batalkan ulang, dan nilai '
        'ditolak', () {
      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      expect(DummyData.batalkanSirkel('s1'), HasilBatal.berhasil);
      expect(DummyData.batalkanSirkel('s1'), HasilBatal.sudahDibatalkan);
      expect(
        DummyData.ubahSirkel('s1', kuota: 9).status,
        StatusUbah.dibatalkan,
      );

      // Nadia anggota s1: keluar & gabung ditolak dibatalkan.
      DummyData.aktifkanAkunUntukTes(AkunData.nadia.email);
      expect(SirkelProvider().keluar('s1'), HasilKeluar.dibatalkan);
      expect(DummyData.gabung('s1'), HasilGabung.dibatalkan);
      final sesi = DummyData.cariSirkel('s1')!.sesi;
      expect(SirkelProvider().beriPenilaian(sesi: sesi, bintang: 5), isFalse);
      expect(DummyData.bintangSesi(sesi), isNull);

      // Bukan anggota juga tidak bisa bergabung.
      masukSebagaiKakakTingkat();
      expect(DummyData.gabung('s1'), HasilGabung.dibatalkan);
      expect(DummyData.sudahGabung('s1'), isFalse);
    });

    test('ringkasanMingguIni dihitung dari data (Senin–Minggu, hanya sesi '
        'peserta)', () {
      final s8 = DummyData.cariSirkel(SirkelData.idSelesaiNadia)!;
      // Nadia juga memandu satu sesi (tidak dihitung).
      buatSirkelKalkulus();
      for (final sekarang in [
        DateTime.now(),
        s8.waktuSelesai.add(const Duration(minutes: 1)),
        besokJam13().add(const Duration(hours: 3)),
        s8.waktuMulai.add(const Duration(days: 8)),
      ]) {
        final hasil = DummyData.ringkasanMingguIniSejak(sekarang);
        final harapan = ringkasanHitungE93(sekarang);
        expect(hasil.sesi, harapan.sesi, reason: '$sekarang');
        expect(hasil.jam, harapan.jam, reason: '$sekarang');
      }
      final saatS8 = DummyData.ringkasanMingguIniSejak(
        s8.waktuSelesai.add(const Duration(minutes: 1)),
      );
      expect(saatS8.sesi, greaterThanOrEqualTo(1));
      expect(
        SirkelProvider().ringkasanMingguIni().sesi,
        DummyData.ringkasanMingguIni.sesi,
      );
    });

    test('materiTerakhirDibaca mengikuti urutan buka dan melewati materi '
        'selesai', () {
      final materi = MateriProvider();
      final m1 = DummyData.semuaMateri[0].id;
      final m2 = DummyData.semuaMateri[1].id;
      expect(materi.materiTerakhirDibaca, isNull);

      materi.catatBagian(m1, 0);
      expect(materi.materiTerakhirDibaca?.id, m1);
      materi.catatBagian(m2, 1);
      expect(materi.materiTerakhirDibaca?.id, m2);
      // Dibuka lagi di bagian yang sama tetap menjadi yang terakhir.
      materi.catatBagian(m1, 0);
      expect(materi.materiTerakhirDibaca?.id, m1);
      // Materi selesai dilewati → kembali ke m2.
      materi.tandaiSelesai(m1);
      expect(materi.materiTerakhirDibaca?.id, m2);
      materi.tandaiSelesai(m2);
      expect(materi.materiTerakhirDibaca, isNull);
    });

    testWidgets('mode ubah: form terisi, mata kuliah terkunci, judul & tombol '
        'mode ubah', (tester) async {
      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      final s1 = DummyData.cariSirkel('s1')!;
      await pasangDetailLaluUbahE93(tester, 's1');

      expect(
        find.widgetWithText(AppBar, BuatSirkelStrings.judulUbah),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(FilledButton, BuatSirkelStrings.simpanPerubahan),
        findsOneWidget,
      );
      expect(find.text(BuatSirkelStrings.terbitkan), findsNothing);
      final dropdown = tester.widget<DropdownMenu<String>>(
        find.byType(DropdownMenu<String>).first,
      );
      expect(dropdown.enabled, isFalse);
      expect(dropdown.initialSelection, s1.mataKuliah);
      expect(find.text(BuatSirkelStrings.mataKuliahTerkunci), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(
              find.widgetWithText(TextFormField, BuatSirkelStrings.judulSirkel),
            )
            .controller
            ?.text,
        s1.judul,
      );
      expect(find.text(formatTanggalSingkat(s1.waktuMulai)), findsWidgets);
    });

    testWidgets('mode ubah: kuota tidak bisa di bawah jumlah anggota; simpan → '
        'kembali ke Detail dengan data baru + pulau aksi', (tester) async {
      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      final getar = _catatGetar(tester);
      final s1 = DummyData.cariSirkel('s1')!;
      final anggota = s1.anggota.length;
      await pasangDetailLaluUbahE93(tester, 's1');

      final kurangi = find.widgetWithIcon(IconButton, Icons.remove);
      // Kurangi sampai tombol nonaktif: berhenti di max(2, anggota).
      for (var i = 0; i < 20; i++) {
        await Scrollable.ensureVisible(tester.element(kurangi), alignment: 0.5);
        await tester.pumpAndSettle();
        if (tester.widget<IconButton>(kurangi).onPressed == null) break;
        await tester.tap(kurangi);
        await tester.pumpAndSettle();
      }
      final minimal = math.max(2, anggota);
      expect(find.text('$minimal'), findsWidgets);
      if (anggota >= 2) {
        expect(
          find.text(BuatSirkelStrings.kuotaMinimalAnggota(anggota)),
          findsOneWidget,
        );
      }

      await ketukE93(
        tester,
        find.widgetWithText(FilledButton, BuatSirkelStrings.simpanPerubahan),
      );
      expect(find.byType(BuatSirkelScreen), findsNothing);
      expect(find.byType(DetailSirkelScreen), findsOneWidget);
      expect(find.text(BuatSirkelStrings.perubahanDisimpan), findsOneWidget);
      expect(DummyData.cariSirkel('s1')!.kuota, minimal);
      // Detail ikut berubah: "Anggota (n/kuota baru)".
      expect(find.text(SirkelStrings.anggota(anggota, minimal)), findsWidgets);
      expect(getar, contains(_getarBerhasil));
    });

    testWidgets('mode ubah: durasi baru bentrok dengan sesi yang diikuti → '
        'tetap di form dengan pesan bentrok, data tidak berubah', (
      tester,
    ) async {
      // Nadia memandu sesi besok 14.30–16.00 (tepat sebelum s3 besok 16.00).
      final besok = besokJam13();
      final mulai = DateTime(besok.year, besok.month, besok.day, 14, 30);
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      final terbit = DummyData.tambahSirkel(
        mataKuliah: 'Kalkulus I',
        judul: 'Latihan Turunan',
        deskripsi: 'Latihan soal turunan berantai bersama-sama.',
        mode: ModeBelajar.online,
        lokasi: 'Zoom',
        waktuMulai: mulai,
        kuota: 6,
        cover: DummyData.cariSirkel('s1')!.cover,
      );
      expect(terbit.berhasil, isTrue);
      final id = terbit.id!;
      final s3 = DummyData.cariSirkel('s3')!;
      expect(s3.waktuMulai, DateTime(besok.year, besok.month, besok.day, 16));
      await pasangDetailLaluUbahE93(tester, id);

      // Durasi 120 menit → 14.30–16.30, tumpang tindih dengan s3.
      await ketukE93(tester, find.text('120'));
      await ketukE93(
        tester,
        find.widgetWithText(FilledButton, BuatSirkelStrings.simpanPerubahan),
      );
      expect(find.byType(BuatSirkelScreen), findsOneWidget);
      expect(
        find.textContaining('${s3.mataKuliah} · ${s3.judul}'),
        findsOneWidget,
      );
      expect(find.text(BuatSirkelStrings.perubahanDisimpan), findsNothing);
      expect(DummyData.cariSirkel(id)!.durasi, Sesi.durasiBawaan);
    });

    testWidgets('render form mode ubah 4 ukuran × 2 tema', (tester) async {
      await _ujiRender(
        tester,
        () => const BuatSirkelScreen(sirkelId: 's1'),
        sebelum: () => DummyData.aktifkanAkunUntukTes(AkunData.raka.email),
        label: 'Ubah sirkel',
      );
    });

    testWidgets('form mode ubah aman keyboard di HP landscape 915×412', (
      tester,
    ) async {
      await _ujiKeyboard(
        tester,
        () => const BuatSirkelScreen(sirkelId: 's1'),
        find.widgetWithText(TextFormField, BuatSirkelStrings.judulSirkel),
        sebelum: () => DummyData.aktifkanAkunUntukTes(AkunData.raka.email),
      );
    });
  });

  group('Iterasi 7 (7.1b): menu dropdown di atas keyboard & kartu selesai', () {
    testWidgets(
      '915×412 + keyboard: entri menu di atas keyboard, ≥2 terlihat, memilih memfilter',
      (tester) async {
        const ukuran = _hpLandscape;
        _aturLayarUji(tester, ukuran);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              builder: KetukTutupKeyboard.builder,
              home: const Scaffold(body: RuangMateriScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        _aturKeyboardTiruan(tester);
        await tester.pumpAndSettle();

        final kolom = find
            .descendant(
              of: find.byType(DropdownMenu<String>),
              matching: find.byType(TextField),
            )
            .first;
        await tester.tap(kolom);
        await tester.pumpAndSettle();
        await tester.enterText(kolom, 'Manajemen');
        await tester.pumpAndSettle();

        final atasKeyboard = ukuran.height - _tinggiKeyboardUntuk(ukuran);
        // Kolom digulir ke sisi atas area terlihat, di atas keyboard.
        expect(tester.getRect(kolom).bottom, lessThanOrEqualTo(atasKeyboard));
        final entri = find.byType(MenuItemButton).hitTestable();
        final jumlah = entri.evaluate().length;
        expect(jumlah, greaterThanOrEqualTo(2));
        for (var i = 0; i < jumlah; i++) {
          expect(
            tester.getRect(entri.at(i)).bottom,
            lessThanOrEqualTo(atasKeyboard),
            reason: 'entri ke-$i',
          );
        }

        final label = tester
            .widget<Text>(
              find.descendant(of: entri.first, matching: find.byType(Text)),
            )
            .data!;
        expect(label.toLowerCase(), contains('manajemen'));
        await tester.tap(entri.first);
        await tester.pumpAndSettle();
        final provider = Provider.of<MateriProvider>(
          tester.element(find.byType(RuangMateriScreen)),
          listen: false,
        );
        expect(provider.filterMataKuliah, label);
        expect(provider.terfilter, isNotEmpty);
        expect(provider.terfilter.every((m) => m.mataKuliah == label), isTrue);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'kartu selesai: label di sampul, info "format · halaman" utuh (360 & 1280)',
      (tester) async {
        // Font aplikasi dimuat agar lebar teks sama dengan di perangkat (font
        // bawaan test jauh lebih lebar, sehingga teks apa pun terpotong).
        await tester.runAsync(() async {
          final font = FontLoader(AppTheme.fontFamily);
          for (final berat in [
            'Regular',
            'Medium',
            'SemiBold',
            'Bold',
            'ExtraBold',
          ]) {
            font.addFont(
              rootBundle.load('assets/fonts/PlusJakartaSans-$berat.ttf'),
            );
          }
          await font.load();
        });

        final selesai = DummyData.semuaMateri[0];
        final belum = DummyData.semuaMateri[1];
        Finder kartu(String id) =>
            find.byWidgetPredicate((w) => w is MateriCard && w.materi.id == id);
        RenderParagraph paragraf(Finder f) =>
            tester.renderObject<RenderParagraph>(f);

        for (final ukuran in [const Size(360, 800), const Size(1280, 800)]) {
          await tester.pumpWidget(const SizedBox.shrink());
          DummyData.resetUntukTes();
          DummyData.tandaiMateriSelesai(selesai.id);
          tester.view.physicalSize = ukuran;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            KeyedSubtree(
              key: UniqueKey(),
              child: pasangDenganProvider(
                MaterialApp(
                  theme: AppTheme.light(),
                  home: const Scaffold(body: RuangMateriScreen()),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final alasan = '${ukuran.width.toInt()}';

          // Materi selesai: info tanpa waktu baca, satu baris tanpa elipsis.
          final info = find.descendant(
            of: kartu(selesai.id),
            matching: find.text(
              MateriStrings.infoKartuSelesai(selesai.halaman),
            ),
          );
          expect(info, findsOneWidget, reason: alasan);
          expect(paragraf(info).didExceedMaxLines, isFalse, reason: alasan);

          // Label di atas sampul, utuh di dalam kartu.
          final label = find.descendant(
            of: kartu(selesai.id),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is LabelStatus &&
                  w.teksTampil == MateriStrings.selesaiDibaca,
            ),
          );
          expect(label, findsOneWidget, reason: alasan);
          final kotakKartu = tester.getRect(kartu(selesai.id));
          final kotakLabel = tester.getRect(label);
          expect(
            kotakLabel.right,
            lessThanOrEqualTo(kotakKartu.right),
            reason: alasan,
          );
          expect(
            kotakLabel.bottom,
            lessThanOrEqualTo(kotakKartu.top + MateriCard.tinggiSampul),
            reason: alasan,
          );
          expect(
            paragraf(
              // Satu Text.rich (ikon WidgetSpan memakai RichText sendiri).
              find.descendant(of: label, matching: find.byType(Text)),
            ).didExceedMaxLines,
            isFalse,
            reason: alasan,
          );

          // Materi belum selesai tetap menampilkan waktu baca. 9-E2 (T11):
          // "menit" (baku) dan kini juga satu baris tanpa elipsis.
          final infoBelum = find.descendant(
            of: kartu(belum.id),
            matching: find.text(MateriStrings.infoKartu(belum.menitBaca)),
          );
          expect(infoBelum, findsOneWidget, reason: alasan);
          expect(
            paragraf(infoBelum).didExceedMaxLines,
            isFalse,
            reason: alasan,
          );
          expect(tester.takeException(), isNull, reason: alasan);
        }
      },
    );
  });

  group('Iterasi 9 (9-E4): teks Buat Sirkel & Materi, thumbnail Pembaca', () {
    test('istilah pengajuan & status akhir; bantuan kolom tanpa titik; nama '
        'layar = judul AppBar', () {
      expect(
        BuatSirkelStrings.mataKuliahBantuan,
        'Hanya mata kuliah yang sudah terverifikasi',
      );
      expect(BuatSirkelStrings.mataKuliahBantuan, isNot(endsWith('.')));
      expect(BuatSirkelStrings.ditinjauJudul, 'Pengajuan sedang ditinjau');
      expect(BuatSirkelStrings.gagalTidakBerhak, contains('terverifikasi'));
      // SnackBar tanpa titik.
      for (final snack in [
        BuatSirkelStrings.berhasil,
        BuatSirkelStrings.perubahanDisimpan,
        BuatSirkelStrings.gagalUbah,
        MateriStrings.disimpan,
        MateriStrings.dihapusDariSimpanan,
      ]) {
        expect(snack, isNot(endsWith('.')), reason: snack);
      }
      // Nama layar di kalimat = judul AppBar (huruf kapital hanya di awal).
      expect(MateriStrings.judul, 'Ruang materi');
      expect(MateriStrings.judulDetail, 'Detail materi');
      expect(BuatSirkelStrings.judulHalaman, 'Buat sirkel');
      expect(MateriStrings.kembaliKeRuangMateri, endsWith(MateriStrings.judul));
    });

    test(
      'tinggi deretan thumbnail Pembaca ikut skala teks (padding tetap)',
      () {
        expect(
          PembacaMateriScreen.tinggiCarousel(const TextScaler.linear(1)),
          PembacaMateriScreen.tinggiCarouselDasar,
        );
        expect(
          PembacaMateriScreen.tinggiCarousel(const TextScaler.linear(1.3)),
          closeTo(
            PembacaMateriScreen.tinggiCarouselDasar +
                PembacaMateriScreen.tinggiIsiThumbnail * 0.3,
            0.001,
          ),
        );
      },
    );

    testWidgets('9.4b: sel grid Ruang materi setinggi MateriCard.tinggiKartu '
        '(satu sumber, ikut skala teks 1,3)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: _routesRender,
            home: const Scaffold(body: RuangMateriScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final tinggi = MateriCard.tinggiKartu(
        tester.element(find.byType(RuangMateriScreen)),
      );
      expect(
        tinggi,
        closeTo(MateriCard.tinggiSampul + MateriCard.tinggiIsi * 1.3, 0.001),
      );
      expect(
        tester.getSize(find.byType(MateriCard).first).height,
        closeTo(tinggi, 0.001),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('Pembaca di skala teks 1,3: deretan thumbnail lebih tinggi', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final materi = DummyData.semuaMateri.firstWhere(
        (m) => m.jumlahBagian >= 3,
      );
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: _routesRender,
            home: PembacaMateriScreen(materi: materi),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final kotak = find
          .ancestor(
            of: find.byType(CarouselView),
            matching: find.byType(SizedBox),
          )
          .first;
      expect(
        tester.getSize(kotak).height,
        closeTo(
          PembacaMateriScreen.tinggiCarousel(const TextScaler.linear(1.3)),
          0.001,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Iterasi 9 (9-E5): galat & gulir Buat sirkel, pilihan tunggal Ruang '
      'materi', () {
    Future<void> pasangE95(WidgetTester tester, Widget layar) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: _routesRender,
            home: layar,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('Terbitkan dari form kosong: semua galat tampil, digulir ke '
        'galat pertama, tanpa SnackBar; galat hilang saat diisi', (
      tester,
    ) async {
      _jadikanMentor();
      await pasangE95(tester, const BuatSirkelScreen());
      // V2: aturan panjang deskripsi terlihat sejak awal.
      expect(find.text(BuatSirkelStrings.deskripsiBantuan(20)), findsOneWidget);

      // Mulai dari dasar form agar guliran ke galat pertama terlihat.
      final gulir = tester.state<ScrollableState>(
        find
            .descendant(
              // 9-E7: form berada di CustomScrollView berjudul besar.
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      gulir.position.jumpTo(gulir.position.maxScrollExtent);
      await tester.pumpAndSettle();
      final posisiAwal = gulir.position.pixels;

      await tester.tap(
        find.widgetWithText(FilledButton, BuatSirkelStrings.terbitkan),
      );
      await tester.pumpAndSettle();
      for (final galat in [
        BuatSirkelStrings.mataKuliahWajib,
        BuatSirkelStrings.judulWajib,
        BuatSirkelStrings.deskripsiWajib,
        BuatSirkelStrings.lokasiWajib,
        BuatSirkelStrings.tanggalWajib,
        BuatSirkelStrings.jamWajib,
      ]) {
        expect(find.text(galat), findsWidgets, reason: galat);
      }
      expect(find.byType(SnackBar), findsNothing);
      expect(gulir.position.pixels, lessThan(posisiAwal));
      final pertama = tester.getRect(
        find.text(BuatSirkelStrings.mataKuliahWajib).first,
      );
      expect(pertama.top, greaterThanOrEqualTo(0));
      expect(pertama.bottom, lessThanOrEqualTo(800));

      // Diisi → galat kolom itu hilang tanpa menekan Terbitkan lagi.
      await tester.enterText(
        find.widgetWithText(TextFormField, BuatSirkelStrings.judulSirkel),
        'Kupas Limit',
      );
      await tester.pumpAndSettle();
      expect(find.text(BuatSirkelStrings.judulWajib), findsNothing);
      expect(find.text(BuatSirkelStrings.deskripsiWajib), findsOneWidget);
    });

    testWidgets('Ruang materi: Semua / KRS saya = ChoiceChip, tepat satu '
        'terpilih; kunci tur tetap di chip KRS saya', (tester) async {
      await pasangE95(tester, const Scaffold(body: RuangMateriScreen()));
      expect(find.byType(FilterChip), findsNothing);
      bool terpilih(String label) => tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
          .selected;
      expect(terpilih(MateriStrings.semua), isTrue);
      expect(terpilih(MateriStrings.krsSaya), isFalse);

      await tester.tap(find.widgetWithText(ChoiceChip, MateriStrings.krsSaya));
      await tester.pumpAndSettle();
      expect(terpilih(MateriStrings.semua), isFalse);
      expect(terpilih(MateriStrings.krsSaya), isTrue);
      expect(TurKunci.materiKrs.currentWidget, isA<ChoiceChip>());
    });
  });

  group('Iterasi 9 (9-E6): Pembaca imersif, kepala Detail materi melar, '
      'pratinjau hidup', () {
    /// Memasang [layar] seperti di aplikasi (gulir memantul) pada [ukuran]
    /// dengan padding sistem HP. [media] mengubah MediaQuery, mis. meniru
    /// pengaturan sistem "kurangi gerak".
    Future<void> pasangE96(
      WidgetTester tester,
      Widget layar, {
      Size ukuran = const Size(360, 640),
      MediaQueryData Function(MediaQueryData data)? media,
    }) async {
      _aturLayarUji(tester, ukuran);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        KeyedSubtree(
          // Key baru: State layar sebelumnya tidak dipakai ulang.
          key: UniqueKey(),
          child: pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              scrollBehavior: const PerilakuGulirSirkel(),
              routes: _routesRender,
              builder: (context, child) {
                final data = MediaQuery.of(context);
                return MediaQuery(
                  data: media == null ? data : media(data),
                  child: child!,
                );
              },
              home: layar,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// Bagian materi dengan isi terpanjang, agar kertas pasti bisa digulir.
    (Materi, int) bagianTerpanjangE96() => materiTerbesar(
      (b) => b.paragraf.join().length + (b.kode?.isi.length ?? 0),
    );

    /// Posisi gulir vertikal utama di dalam [akar].
    ScrollPosition gulirE96(WidgetTester tester, Finder akar) => tester
        .stateList<ScrollableState>(
          find.descendant(of: akar, matching: find.byType(Scrollable)),
        )
        .firstWhere(
          (s) => axisDirectionToAxis(s.axisDirection) == Axis.vertical,
        )
        .position;

    /// Kotak kedua bar Pembaca dan bilah progres saat ini.
    ({Rect atas, Rect bawah, Rect progres}) barE96(WidgetTester tester) => (
      atas: tester.getRect(find.byType(AppBar)),
      bawah: tester.getRect(find.byType(BarAksiBawah)),
      progres: tester.getRect(find.byType(LinearProgressIndicator)),
    );

    testWidgets('Pembaca: digulir ke bawah → kedua bar menyingkir, bilah '
        'progres menempel di bawah status bar; ke atas sedikit → kembali', (
      tester,
    ) async {
      final (materi, bagian) = bagianTerpanjangE96();
      await pasangE96(
        tester,
        PembacaMateriScreen(materi: materi, bagianAwal: bagian),
      );
      final kertas = find.byType(PageView);
      final posisi = gulirE96(tester, kertas);
      expect(posisi.maxScrollExtent, greaterThan(300));
      final awal = barE96(tester);
      expect(awal.atas.top, 0);
      expect(awal.bawah.bottom, 640);
      expect(awal.progres.top, _paddingSistem + kToolbarHeight);

      await tester.drag(kertas, const Offset(0, -200));
      await tester.pumpAndSettle();
      final sembunyi = barE96(tester);
      expect(sembunyi.atas.bottom, lessThanOrEqualTo(_paddingSistem));
      expect(sembunyi.bawah.top, greaterThanOrEqualTo(640));
      expect(sembunyi.progres.top, _paddingSistem);
      expect(sembunyi.progres.height, awal.progres.height);

      await tester.drag(kertas, const Offset(0, 60));
      await tester.pumpAndSettle();
      expect(posisi.pixels, greaterThan(0));
      expect(barE96(tester), awal);

      // Sembunyi lagi, lalu sampai di ujung bawah: bar kembali.
      await tester.drag(kertas, const Offset(0, -100));
      await tester.pumpAndSettle();
      expect(barE96(tester).bawah.top, greaterThanOrEqualTo(640));
      posisi.jumpTo(posisi.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(barE96(tester), awal);
    });

    testWidgets('9.16c: jalur panjang Pembaca berada di balik tombol & kapsul '
        'judul; setelah bar menyingkir tersisa jalur pendek', (tester) async {
      final (materi, bagian) = bagianTerpanjangE96();
      await pasangE96(tester, const Scaffold(body: Text('asal')));
      bukaPembacaMateri(
        tester.element(find.text('asal')),
        materi.id,
        bagianAwal: bagian,
      );
      await tester.pumpAndSettle();
      // Urutan elemen di dalam Stack = urutan menggambarnya.
      List<RenderJalurStatus> jalur() => tester.allRenderObjects
          .whereType<RenderJalurStatus>()
          .toSet()
          .toList();
      expect(jalur(), hasLength(2));
      final jenis = [for (final e in tester.allElements) e.widget.runtimeType];
      final bar = jenis.indexOf(AppBar);
      expect(jenis.indexOf(JalurStatus), lessThan(bar));
      expect(jenis.lastIndexOf(JalurStatus), greaterThan(bar));

      /// Yang di depan tidak menggambar apa pun; yang di belakang sampai ke tepi
      /// bawah bar.
      void periksaBarTampil(double kuat, String alasan) {
        final [belakang, depan] = jalur();
        expect(depan.kuat, 0, reason: alasan);
        expect(belakang.kuat, kuat, reason: alasan);
        expect(
          belakang.tinggiPenuh,
          _paddingSistem + JalurStatus.penuhBar,
          reason: alasan,
        );
        expect(
          belakang.size.height,
          belakang.tinggiPenuh + JalurStatus.pudarBar,
          reason: alasan,
        );
        for (final kaca in [
          find.byType(TombolKaca),
          find.byKey(KapsulJudul.kunciKaca),
        ]) {
          expect(
            tester.getRect(kaca.first).bottom,
            lessThanOrEqualTo(belakang.size.height),
            reason: alasan,
          );
        }
      }

      periksaBarTampil(0, 'di puncak');
      final kertas = find.byType(PageView);
      await tester.drag(kertas, const Offset(0, -200));
      // Begitu tombolnya masuk ke balik jam, jalur pendek di depannya sudah
      // sekuat yang di belakang.
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final [belakang, depan] = jalur();
        final atas = tester.getRect(find.byType(TombolKaca)).top;
        if (atas < _paddingSistem - AppSizes.sm) {
          expect(
            depan.kuat,
            closeTo(belakang.kuat, 1e-9),
            reason: 'tombol di $atas',
          );
        }
      }
      await tester.pumpAndSettle();
      final [belakang, depan] = jalur();
      expect(belakang.size.height, _paddingSistem);
      expect(depan.kuat, 1);
      expect(depan.size.height, _paddingSistem + JalurStatus.pudarPendek);

      // Kembali sedikit: masih tergulir, dan tombolnya tidak tertutup.
      await tester.drag(kertas, const Offset(0, 60));
      await tester.pumpAndSettle();
      periksaBarTampil(1, 'bar kembali');
    });

    testWidgets('Pembaca: di ujung bagian terakhir tombol Selesai kembali '
        'dan bisa diketuk', (tester) async {
      final materi = bagianTerpanjangE96().$1;
      // 9-E20: tombolnya "Selesai" bila hanya bagian ini yang belum dibaca.
      bacaSampai(materi.id, materi.jumlahBagian - 1);
      await pasangE96(
        tester,
        PembacaMateriScreen(
          materi: materi,
          bagianAwal: materi.jumlahBagian - 1,
        ),
      );
      final kertas = find.byType(PageView);
      await tester.drag(kertas, const Offset(0, -100));
      await tester.pumpAndSettle();
      final posisi = gulirE96(tester, kertas);
      posisi.jumpTo(posisi.maxScrollExtent);
      await tester.pumpAndSettle();
      await tester.tap(find.text(MateriStrings.selesai));
      await tester.pumpAndSettle();
      expect(find.byType(MateriTuntasSheet), findsOneWidget);
    });

    testWidgets('9-R11: bar kaca Pembaca menyingkir dengan bergeser, tanpa '
        'lapisan opasitas', (tester) async {
      final (materi, bagian) = bagianTerpanjangE96();
      await pasangE96(
        tester,
        PembacaMateriScreen(materi: materi, bagianAwal: bagian),
      );
      final awal = barE96(tester);
      await tester.drag(find.byType(PageView), const Offset(0, -200));
      var diTengahJalan = 0;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final bawah = barE96(tester).bawah;
        if (bawah.top <= awal.bawah.top || bawah.top >= 640) continue;
        diTengahJalan++;
        for (final jenis in const [AppBar, BarAksiBawah]) {
          final pudar = tester.widgetList<Opacity>(
            find.ancestor(
              of: find.byType(jenis),
              matching: find.byType(Opacity),
            ),
          );
          for (final o in pudar) {
            expect(o.opacity, 1, reason: '$jenis');
          }
        }
      }
      expect(diTengahJalan, greaterThan(0));
      await tester.pumpAndSettle();
      expect(barE96(tester).bawah.top, greaterThanOrEqualTo(640));
    });

    testWidgets('Pembaca: animasi dimatikan atau pembaca layar aktif → bar '
        'tetap tampil saat digulir', (tester) async {
      final (materi, bagian) = bagianTerpanjangE96();
      final daftarMedia = <MediaQueryData Function(MediaQueryData)>[
        (data) => data.copyWith(disableAnimations: true),
        (data) => data.copyWith(accessibleNavigation: true),
      ];
      for (final media in daftarMedia) {
        await pasangE96(
          tester,
          PembacaMateriScreen(materi: materi, bagianAwal: bagian),
          media: media,
        );
        final awal = barE96(tester);
        final kertas = find.byType(PageView);
        await tester.drag(kertas, const Offset(0, -200));
        await tester.pumpAndSettle();
        expect(gulirE96(tester, kertas).pixels, greaterThan(0));
        expect(barE96(tester), awal);
      }
    });

    testWidgets('Detail materi: pratinjau melar saat ditarik, bergerak '
        'setengah kecepatan saat digulir; judulnya lalu berkapsul kaca', (
      tester,
    ) async {
      await pasangE96(
        tester,
        const DetailMateriScreen(materiId: 'm1'),
        ukuran: const Size(360, 520),
      );
      final sampul = find.descendant(
        of: find.byType(Hero),
        matching: find.byType(CoverImage),
      );
      // 9-C18: tanpa bar kaca selebar layar; judulnya selalu terlihat, kapsulnya
      // hanya saat digulir.
      final kapsul = find.byKey(KapsulJudul.kunciKaca);
      final awal = tester.getRect(sampul);
      expect(awal.top, greaterThanOrEqualTo(_paddingSistem + kToolbarHeight));
      expect(kapsul, findsNothing);

      // Ditarik melewati atas: tinggi bertambah, tepi atas tetap.
      final jari = await tester.startGesture(const Offset(180, 200));
      await jari.moveBy(const Offset(0, 40));
      await jari.moveBy(const Offset(0, 150));
      await tester.pump();
      expect(tester.getRect(sampul).height, greaterThan(awal.height + 10));
      expect(
        tester.getRect(sampul).top,
        moreOrLessEquals(awal.top, epsilon: 0.5),
      );
      await jari.up();
      await tester.pumpAndSettle();
      expect(
        tester.getRect(sampul).height,
        moreOrLessEquals(awal.height, epsilon: 0.5),
      );

      final posisi = gulirE96(tester, find.byType(DetailMateriScreen));
      posisi.jumpTo(100);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(sampul).top,
        moreOrLessEquals(awal.top - 50, epsilon: 0.5),
      );
      expect(kapsul, findsOneWidget);

      posisi.jumpTo(posisi.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(kapsul, findsOneWidget);
      // Bar yang menempel tetap berjudul dan memuat penanda simpan.
      final bar = find.byType(AppBar);
      expect(
        find.descendant(
          of: bar,
          matching: find.text(MateriStrings.judulDetail),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: bar, matching: find.byType(IkonSimpan)),
        findsOneWidget,
      );
    });

    testWidgets('pratinjau Buat sirkel: judul lama & baru bersilang pudar, '
        'lalu hanya yang baru; animasi dimatikan → langsung', (tester) async {
      Finder diPratinjau(String teks) => find.descendant(
        of: find.byType(SirkelCard),
        matching: find.text(teks),
      );
      final kolomJudul = find.widgetWithText(
        TextFormField,
        BuatSirkelStrings.judulSirkel,
      );
      for (final mati in const [false, true]) {
        DummyData.resetUntukTes();
        _jadikanMentor();
        await pasangE96(
          tester,
          const BuatSirkelScreen(),
          media: (data) => data.copyWith(disableAnimations: mati),
        );
        expect(diPratinjau(BuatSirkelStrings.judulPratinjau), findsOneWidget);
        await tester.enterText(kolomJudul, 'Kupas Limit');
        await tester.pump();
        await tester.pump(AppMotion.pendek ~/ 3);
        expect(diPratinjau('Kupas Limit'), findsOneWidget);
        expect(
          diPratinjau(BuatSirkelStrings.judulPratinjau),
          mati ? findsNothing : findsOneWidget,
        );
        await tester.pumpAndSettle();
        expect(diPratinjau('Kupas Limit'), findsOneWidget);
        expect(diPratinjau(BuatSirkelStrings.judulPratinjau), findsNothing);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('9.6b: animasi dimatikan → kolom lokasi berganti mode tanpa '
        'exception', (tester) async {
      _jadikanMentor();
      await pasangE96(
        tester,
        const BuatSirkelScreen(),
        media: (data) => data.copyWith(disableAnimations: true),
      );
      Finder kolomLokasi(ModeBelajar mode) => find.byWidgetPredicate(
        (w) => w is FormField<String> && w.key == ValueKey(mode),
      );
      expect(kolomLokasi(ModeBelajar.online), findsOneWidget);

      final offline = find.text(BuatSirkelStrings.offline).first;
      await Scrollable.ensureVisible(tester.element(offline), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(offline);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(kolomLokasi(ModeBelajar.offline), findsOneWidget);
      expect(kolomLokasi(ModeBelajar.online), findsNothing);
    });

    testWidgets('render Pembaca & Detail materi setelah digulir sampai ujung', (
      tester,
    ) async {
      final (materi, bagian) = bagianTerpanjangE96();
      await _ujiRender(
        tester,
        () => PembacaMateriScreen(materi: materi, bagianAwal: bagian),
        label: 'Pembaca ${materi.id}',
        siapkan: _gulirSampaiUjungE,
      );
      await _ujiRender(
        tester,
        () => const DetailMateriScreen(materiId: 'm1'),
        label: 'Detail materi',
        siapkan: _gulirSampaiUjungE,
      );
    });
  });

  group('Iterasi 9 (9-E7): judul besar Ruang materi & Buat sirkel, menu '
      'MateriCard, momen terbit, EmptyState masuk', () {
    /// Memasang [layar] seperti di aplikasi (gulir memantul, padding sistem).
    /// [animasiMati] meniru mode gerak "Kurangi".
    Future<void> pasangE97(
      WidgetTester tester,
      Widget layar, {
      Size ukuran = const Size(360, 800),
      bool animasiMati = false,
    }) async {
      _aturLayarUji(tester, ukuran);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              scrollBehavior: const PerilakuGulirSirkel(),
              routes: {
                ..._routesRender,
                AppRoutes.detailSirkel: (_) => const DetailSirkelScreen(),
                AppRoutes.detailMateri: (_) => const DetailMateriScreen(),
              },
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(disableAnimations: animasiMati),
                child: child!,
              ),
              home: layar,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    ScrollPosition posisiE97(WidgetTester tester) => tester
        .stateList<ScrollableState>(find.byType(Scrollable))
        .firstWhere(
          (s) => axisDirectionToAxis(s.axisDirection) == Axis.vertical,
        )
        .position;

    Future<void> ketukE97(WidgetTester tester, Finder f) async {
      await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    /// Menahan [kartu] sampai menu konteksnya terbuka.
    Future<void> tahanE97(WidgetTester tester, Finder kartu) async {
      await Scrollable.ensureVisible(tester.element(kartu), alignment: 0.5);
      await tester.pumpAndSettle();
      final jari = await tester.startGesture(tester.getCenter(kartu));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      await jari.up();
      await tester.pumpAndSettle();
    }

    final besar = find.byKey(SliverJudulBesar.kunciJudulBesar);
    final kecil = find.byKey(SliverJudulBesar.kunciJudulKecil);
    Finder aksiMenu(String label) =>
        find.widgetWithText(CupertinoContextMenuAction, label);

    testWidgets('Ruang materi: judul besar tergulir; chip & dropdown menempel '
        'di bawah bar ringkas', (tester) async {
      await pasangE97(tester, const Scaffold(body: RuangMateriScreen()));
      expect(tester.widget<Text>(besar).data, MateriStrings.judul);
      expect(find.text(MateriStrings.subjudul), findsOneWidget);

      posisiE97(tester).jumpTo(500);
      await tester.pumpAndSettle();
      expect(besar, findsNothing);
      expect(tester.widget<Text>(kecil).data, MateriStrings.judul);
      final bar = tester.getRect(find.byType(AppBar));
      final chip = find.widgetWithText(ChoiceChip, MateriStrings.krsSaya);
      final dropdown = find.byType(DropdownMenu<String>);
      for (final f in [chip, dropdown]) {
        expect(f.hitTestable(), findsOneWidget);
        expect(
          tester.getRect(f).top,
          greaterThanOrEqualTo(_paddingSistem + kToolbarHeight),
        );
        expect(tester.getRect(f).bottom, lessThanOrEqualTo(bar.bottom));
      }
      // Filter tetap bekerja dari bar yang menempel; hasilnya masuk bertahap.
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(chip).selected, isTrue);
      expect(find.byType(MateriCard), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('9-C19: kolom mata kuliah bertepi garis cahaya seperti kolom '
        'cari, bukan garis abu-abu; garis fokusnya tetap primary', (
      tester,
    ) async {
      await pasangE97(tester, const Scaffold(body: RuangMateriScreen()));
      final kolom = find.byType(DropdownMenu<String>);
      final tema = Theme.of(tester.element(kolom));
      final gaya = tema.inputDecorationTheme;
      final biasa = gaya.enabledBorder!;
      final fokus = gaya.focusedBorder!;
      expect(biasa.borderSide, BorderSide.none);
      expect(biasa.isOutline, isTrue);
      expect(gaya.fillColor, tester.element(kolom).kacaIsi.isian);
      expect(fokus.borderSide.color, tema.colorScheme.primary);
      // Berganti ke garis fokus tanpa kehilangan bentuknya, dan kembali lagi.
      final tengah = ShapeBorder.lerp(biasa, fokus, 0.5)!;
      expect(tengah.runtimeType, biasa.runtimeType);
      expect(ShapeBorder.lerp(fokus, biasa, 1), biasa);

      // Diketuk lalu dilepas: garisnya tergambar di kedua keadaan.
      await tester.tap(kolom);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('Ruang materi 915×412: filter satu baris, tanpa bar ringkas', (
      tester,
    ) async {
      await pasangE97(
        tester,
        const Scaffold(body: RuangMateriScreen()),
        ukuran: _hpLandscape,
      );
      posisiE97(tester).jumpTo(200);
      await tester.pumpAndSettle();
      final chip = tester.getRect(
        find.widgetWithText(ChoiceChip, MateriStrings.semua),
      );
      final dropdown = tester.getRect(find.byType(DropdownMenu<String>));
      expect(dropdown.left, greaterThan(chip.right));
      expect(dropdown.top, lessThan(chip.bottom));
      expect(chip.top, greaterThanOrEqualTo(_paddingSistem));
      // Bar yang menempel tidak lebih dari sepertiga tinggi layar.
      expect(
        tester.getRect(find.byType(AppBar)).height,
        lessThan(_hpLandscape.height / 3),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('MateriCard: tekan-lama → Buka & Simpan materi; Lanjut baca '
        'hanya bila ada progres', (tester) async {
      DummyData.aturMateriDisimpan([]);
      await pasangE97(tester, const Scaffold(body: RuangMateriScreen()));
      final kartu = find.byType(MateriCard).first;
      final id = tester.widget<MateriCard>(kartu).materi.id;
      await tahanE97(tester, kartu);
      expect(aksiMenu(MateriStrings.buka), findsOneWidget);
      expect(aksiMenu(MateriStrings.lanjutBacaMenu), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.tap(aksiMenu(MateriStrings.tooltipSimpan));
      // Menunya menutup dulu, baru pesannya; waktu tetap karena pumpAndSettle
      // menunggu hatinya selesai (9-R21).
      for (var i = 0; i < 2; i++) {
        await tester.pump();
        await tester.pump(AppMotion.pulau);
      }
      expect(DummyData.materiDisimpan(id), isTrue);
      expect(find.text(MateriStrings.disimpan), findsOneWidget);

      // Ada progres & sudah disimpan → Lanjut baca dan Hapus dari simpanan.
      Provider.of<MateriProvider>(
        tester.element(find.byType(RuangMateriScreen)),
        listen: false,
      ).catatBagian(id, 1);
      await tester.pumpAndSettle();
      await tahanE97(tester, kartu);
      expect(aksiMenu(MateriStrings.tooltipBatalSimpan), findsOneWidget);
      await tester.tap(aksiMenu(MateriStrings.lanjutBacaMenu));
      await tester.pumpAndSettle();
      expect(find.byType(PembacaMateriScreen), findsOneWidget);
    });

    // 9.7b: aksi yang membuka halaman menunggu menu selesai menutup.
    testWidgets('MateriCard: tekan-lama → Buka → Detail materi terbuka tanpa '
        'exception', (tester) async {
      await pasangE97(tester, const Scaffold(body: RuangMateriScreen()));
      final kartu = find.byType(MateriCard).first;
      final judul = tester.widget<MateriCard>(kartu).materi.judul;
      await tahanE97(tester, kartu);
      await tester.tap(aksiMenu(MateriStrings.buka));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(CupertinoContextMenuAction), findsNothing);
      expect(find.byType(DetailMateriScreen), findsOneWidget);
      expect(find.text(judul), findsWidgets);
    });

    testWidgets('sheet Materi tuntas: ketiga ubin memakai AngkaBerjalan', (
      tester,
    ) async {
      final m1 = DummyData.cariMateri('m1')!;
      await pasangE97(tester, const DetailMateriScreen(materiId: 'm1'));
      showMateriTuntasSheet(
        tester.element(find.byType(DetailMateriScreen)),
        materi: m1,
        adaSirkel: true,
      );
      await tester.pumpAndSettle();
      final angka = tester
          .widgetList<AngkaBerjalan>(
            find.descendant(
              of: find.byType(UbinStat),
              matching: find.byType(AngkaBerjalan),
            ),
          )
          .map((a) => a.nilai);
      expect(angka, hasLength(3));
      expect(angka, containsAll([m1.jumlahBagian, m1.menitBaca]));
      expect(find.text('${m1.menitBaca}'), findsWidgets);
    });

    testWidgets('Detail materi & Pembaca: bar aksi kaca; daftar isi terakhir '
        'bisa digulir ke atas bar', (tester) async {
      await pasangE97(tester, const DetailMateriScreen(materiId: 'm1'));
      final bar = find.byType(BarAksiBawah);
      Finder kacaDi(Finder f) =>
          find.descendant(of: f, matching: find.byType(KacaBuram));
      expect(kacaDi(bar), findsOneWidget);
      expect(tester.getRect(find.byType(CustomScrollView)).bottom, 800);
      final posisi = posisiE97(tester);
      posisi.jumpTo(posisi.maxScrollExtent);
      await tester.pumpAndSettle();
      final m1 = DummyData.cariMateri('m1')!;
      expect(
        tester.getRect(find.text(m1.bagian.last.judul)).bottom,
        lessThanOrEqualTo(tester.getRect(bar).top),
      );

      await pasangE97(tester, PembacaMateriScreen(materi: m1));
      expect(kacaDi(find.byType(AppBar)), findsOneWidget);
      expect(kacaDi(bar), findsOneWidget);
    });

    testWidgets('Buat sirkel: judul besar → bar ringkas; mode ubah berjudul '
        'Ubah sirkel', (tester) async {
      _jadikanMentor();
      await pasangE97(tester, const BuatSirkelScreen());
      expect(tester.widget<Text>(besar).data, BuatSirkelStrings.judulHalaman);
      posisiE97(tester).jumpTo(300);
      await tester.pumpAndSettle();
      expect(besar, findsNothing);
      expect(tester.widget<Text>(kecil).data, BuatSirkelStrings.judulHalaman);

      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      await pasangE97(tester, const BuatSirkelScreen(sirkelId: 's1'));
      expect(tester.widget<Text>(besar).data, BuatSirkelStrings.judulUbah);
    });

    testWidgets('Buat sirkel: kolom Tanggal & Jam mulai bertanda tekan', (
      tester,
    ) async {
      _jadikanMentor();
      await pasangE97(tester, const BuatSirkelScreen());
      for (final label in [BuatSirkelStrings.tanggal, BuatSirkelStrings.jam]) {
        final kolom = find.widgetWithText(AppTextField, label);
        await Scrollable.ensureVisible(tester.element(kolom), alignment: 0.5);
        await tester.pumpAndSettle();
        expect(
          find.ancestor(of: kolom, matching: find.byType(KetukMengecil)),
          findsOneWidget,
          reason: label,
        );
        final lebar = tester.getRect(kolom).width;
        final jari = await tester.startGesture(tester.getCenter(kolom));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.getRect(kolom).width, lessThan(lebar), reason: label);
        await jari.cancel();
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);
      }
    });

    testWidgets('terbit berhasil: centang tergambar, lalu pindah ke Detail; '
        'mode Kurangi → langsung', (tester) async {
      final suara = nyalakanSuara(tester);
      for (final mati in const [false, true]) {
        DummyData.resetUntukTes();
        DummyData.keluarSirkel('s3');
        _jadikanMentor();
        await pasangE97(tester, const BuatSirkelScreen(), animasiMati: mati);
        await ketukE97(tester, find.byType(DropdownMenu<String>).first);
        await ketukE97(
          tester,
          find.widgetWithText(MenuItemButton, 'Kalkulus I').last,
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, BuatSirkelStrings.judulSirkel),
          'Kupas Limit',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, BuatSirkelStrings.deskripsi),
          'Latihan soal limit dan turunan, bawa catatan kuliah.',
        );
        await ketukE97(tester, find.byType(DropdownMenu<String>).last);
        await ketukE97(
          tester,
          find.widgetWithText(MenuItemButton, 'Zoom').last,
        );
        await isiTanggalDanJam(tester);

        await tester.tap(
          find.widgetWithText(FilledButton, BuatSirkelStrings.terbitkan),
        );
        await tester.pump();
        await tester.pump(AppMotion.sukses ~/ 3);
        expect(
          find.byType(CentangTergambar),
          mati ? findsNothing : findsOneWidget,
        );
        expect(DummyData.semuaSirkel.first.judul, 'Kupas Limit');
        // 9-J22: satu suara, bersama getar dan centangnya.
        expect(ambilSuara(suara), ['berhasil']);
        // Sirkel yang baru terbit tidak dilaporkan bentrok dengan form-nya.
        expect(find.textContaining('Bentrok dengan sesimu'), findsNothing);

        await tester.pumpAndSettle();
        expect(find.byType(CentangTergambar), findsNothing);
        expect(find.byType(BuatSirkelScreen), findsNothing);
        expect(find.byType(DetailSirkelScreen), findsOneWidget);
        expect(find.text(BuatSirkelStrings.berhasil), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(suara, isEmpty);
      }
    });

    testWidgets('9-J22: form yang belum lengkap → "peringatan" sekali setiap '
        'kali dikirim, walau galatnya banyak', (tester) async {
      final suara = nyalakanSuara(tester);
      _jadikanMentor();
      await pasangE97(tester, const BuatSirkelScreen());
      for (var i = 0; i < 2; i++) {
        await ketukE97(
          tester,
          find.widgetWithText(FilledButton, BuatSirkelStrings.terbitkan),
        );
        expect(ambilSuara(suara), ['peringatan'], reason: 'ke-${i + 1}');
      }
      expect(find.byType(BuatSirkelScreen), findsOneWidget);
    });

    testWidgets('EmptyState: ilustrasi membesar & memudar masuk sekali, teks '
        'menyusul; animasi dimatikan → langsung utuh', (tester) async {
      for (final mati in const [false, true]) {
        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            theme: AppTheme.light(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: mati),
              child: child!,
            ),
            home: const Scaffold(
              body: EmptyState(title: 'Kosong', message: 'Belum ada isi.'),
            ),
          ),
        );
        double pudar() => tester
            .widget<Opacity>(
              find
                  .ancestor(
                    of: find.byType(IlustrasiKursi),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity;
        double lebar() => tester.getRect(find.byType(IlustrasiKursi)).width;
        double pudarJudul() => tester
            .widget<FadeTransition>(
              find
                  .ancestor(
                    of: find.text('Kosong'),
                    matching: find.byType(FadeTransition),
                  )
                  .first,
            )
            .opacity
            .value;
        final penuh = tester.getSize(find.byType(IlustrasiKursi)).width;
        expect(pudar(), mati ? 1 : 0);
        expect(pudarJudul(), mati ? 1 : 0);
        expect(
          lebar(),
          moreOrLessEquals(mati ? penuh : penuh * EmptyState.skalaAwal),
        );
        await tester.pumpAndSettle();
        expect(pudar(), 1);
        expect(pudarJudul(), 1);
        expect(lebar(), moreOrLessEquals(penuh));
      }
    });
  });

  group('Iterasi 9 (9-E8): zoom materi, latar buram, pratinjau & terbit', () {
    /// Memasang [layar] seperti di aplikasi (gulir memantul, padding sistem,
    /// route aplikasi). [animasiMati] meniru mode gerak "Kurangi".
    Future<void> pasangE98(
      WidgetTester tester,
      Widget layar, {
      Size ukuran = const Size(360, 800),
      bool animasiMati = false,
    }) async {
      _aturLayarUji(tester, ukuran);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              scrollBehavior: const PerilakuGulirSirkel(),
              routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(disableAnimations: animasiMati),
                child: child!,
              ),
              home: layar,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> ketukE98(WidgetTester tester, Finder f) async {
      await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    /// Menyalakan "Kurangi transparansi" di Pengaturan.
    Future<void> kurangiTransparansiE98(WidgetTester tester) async {
      tester
          .element(find.byType(Navigator).first)
          .read<PengaturanProvider>()
          .aturKurangiTransparansi(true);
      await tester.pumpAndSettle();
    }

    const penuh = Rect.fromLTWH(0, 0, 360, 800);

    testWidgets('Ruang materi → Detail materi: kartu membesar, ditarik ke '
        'bawah → kembali; Kurangi → route biasa', (tester) async {
      final detail = find.byType(DetailMateriScreen);
      await pasangE98(tester, const Scaffold(body: RuangMateriScreen()));
      final kartu = find.byType(MateriCard).first;
      await Scrollable.ensureVisible(tester.element(kartu), alignment: 0.5);
      await tester.pumpAndSettle();
      final asal = tester.getRect(kartu);
      final id = tester.widget<MateriCard>(kartu).materi.id;
      await tester.tap(kartu);
      // Hero menahan halaman offstage satu frame; waktu belum maju.
      await tester.pump();
      await tester.pump();
      final awal = tester.getRect(detail);
      expect(awal.width, closeTo(asal.width, 12));
      expect(awal.top, closeTo(asal.top, 12));
      await tester.pumpAndSettle();
      expect(tester.getRect(detail), penuh);
      final rute = ModalRoute.of(tester.element(detail))!;
      expect(rute, isA<RuteZoom<dynamic>>());
      expect(rute.settings.name, AppRoutes.detailMateri);
      expect(rute.settings.arguments, id);

      final jari = await tester.startGesture(const Offset(180, 450));
      await jari.moveBy(const Offset(0, 40));
      for (var i = 0; i < 12; i++) {
        await jari.moveBy(const Offset(0, 20));
        await tester.pump();
      }
      expect(tester.getRect(detail).width, lessThan(penuh.width));
      await jari.up();
      await tester.pumpAndSettle();
      expect(detail, findsNothing);
      expect(find.byType(RuangMateriScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      await pasangE98(
        tester,
        const Scaffold(body: RuangMateriScreen()),
        animasiMati: true,
      );
      await ketukE98(tester, find.byType(MateriCard).first);
      expect(
        ModalRoute.of(tester.element(detail)),
        isNot(isA<RuteZoom<dynamic>>()),
      );
    });

    testWidgets('Detail materi: LatarHalaman bergambar sampulnya, tombol kaca; '
        'bergeser tipis saat digulir; Kurangi transparansi → tanpa blur', (
      tester,
    ) async {
      // Layar pendek: dengan font aplikasi (dimuat grup 7.1b) isi m1 muat utuh
      // di 360×800, sehingga tidak ada ruang untuk digulir.
      await pasangE98(
        tester,
        const Scaffold(body: Text('asal')),
        ukuran: const Size(360, 520),
      );
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .pushNamed(AppRoutes.detailMateri, arguments: 'm1');
      await tester.pumpAndSettle();
      final bar = find.byType(AppBar);
      // 9-E15: satu latar untuk seluruh halaman, bukan di dalam bar.
      expect(
        find.descendant(of: bar, matching: find.byType(LatarBuram)),
        findsNothing,
      );
      final latar = find.byType(LatarBuram);
      expect(
        tester.widget<LatarBuram>(latar).path,
        DummyData.cariMateri('m1')!.cover,
      );
      final tombol = find.descendant(
        of: bar,
        matching: find.byType(TombolKaca),
      );
      expect(tombol, findsNWidgets(2));
      expect(tester.widget<TombolKaca>(tombol.first).melayang, isTrue);
      expect(find.byType(BackButton), findsOneWidget);

      final atasAwal = tester.getRect(latar).top;
      expect(atasAwal, 0);
      final posisi = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(CustomScrollView),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      expect(posisi.maxScrollExtent, greaterThan(100));
      posisi.jumpTo(100);
      await tester.pumpAndSettle();
      expect(posisi.pixels, 100);
      expect(
        tester.getRect(latar).top,
        closeTo(-LatarHalaman.geserUntuk(100), 0.01),
      );

      await kurangiTransparansiE98(tester);
      expect(find.byType(ImageFiltered), findsNothing);
      expect(find.byType(BackdropFilter), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Pembaca: tombol kembali & kapsul judul mengambang sendiri-'
        'sendiri; jalur status bar hanya setelah digulir', (tester) async {
      // Layar pendek: bacaannya pasti lebih panjang.
      await pasangE98(
        tester,
        const Scaffold(body: Text('asal')),
        ukuran: const Size(360, 520),
      );
      bukaPembacaMateri(tester.element(find.text('asal')), 'm1');
      await tester.pumpAndSettle();
      final bar = find.byType(AppBar);
      final tombol = find.descendant(
        of: bar,
        matching: find.byType(TombolKaca),
      );
      expect(tombol, findsOneWidget);
      expect(tester.widget<TombolKaca>(tombol).melayang, isTrue);
      final kapsul = find.byKey(KapsulJudul.kunciKaca);
      expect(kapsul, findsOneWidget);
      expect(
        find.descendant(of: bar, matching: find.byType(BackdropFilter)),
        findsNWidgets(2),
      );
      expect(
        tester.getRect(kapsul).left,
        greaterThanOrEqualTo(tester.getRect(find.byType(BackButton)).right),
      );
      // toSet: render object yang sama terdaftar sekali per widget pembungkusnya.
      double jalur() => tester.allRenderObjects
          .whereType<RenderJalurStatus>()
          .toSet()
          .fold(0, (kuat, jalur) => math.max(kuat, jalur.kuat));
      expect(jalur(), 0);
      await tester.drag(find.byType(PageView), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(jalur(), 1);
      await tester.drag(find.byType(PageView), const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(jalur(), 0);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(PembacaMateriScreen), findsNothing);
    });

    testWidgets('Buat sirkel: pratinjau di atas sampul terpilih yang '
        'diburamkan; sebelum memilih latarnya polos', (tester) async {
      _jadikanMentor();
      await pasangE98(tester, const BuatSirkelScreen());
      final panel = find.ancestor(
        of: find.byType(SirkelCard),
        matching: find.byType(PanelKacaGambar),
      );
      final gambar = find.descendant(
        of: panel,
        matching: find.byType(ImageFiltered),
      );
      expect(gambar, findsNothing);

      await ketukE98(tester, find.byType(DropdownMenu<String>).first);
      await ketukE98(
        tester,
        find.widgetWithText(MenuItemButton, 'Kalkulus I').last,
      );
      expect(
        tester.widget<PanelKacaGambar>(panel).path,
        KurikulumData.sampul('Kalkulus I'),
      );
      expect(gambar, findsOneWidget);
    });

    testWidgets(
      'terbit: pratinjau membesar menjadi Detail (menggantikan form)',
      (tester) async {
        DummyData.keluarSirkel('s3');
        _jadikanMentor();
        await pasangE98(tester, const Scaffold(body: Text('asal')));
        Navigator.of(tester.element(find.text('asal'))).push(
          MaterialPageRoute<void>(builder: (_) => const BuatSirkelScreen()),
        );
        await tester.pumpAndSettle();
        await ketukE98(tester, find.byType(DropdownMenu<String>).first);
        await ketukE98(
          tester,
          find.widgetWithText(MenuItemButton, 'Kalkulus I').last,
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, BuatSirkelStrings.judulSirkel),
          'Kupas Limit',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, BuatSirkelStrings.deskripsi),
          'Latihan soal limit dan turunan, bawa catatan kuliah.',
        );
        await ketukE98(tester, find.byType(DropdownMenu<String>).last);
        await ketukE98(
          tester,
          find.widgetWithText(MenuItemButton, 'Zoom').last,
        );
        await isiTanggalDanJam(tester);
        await tester.tap(
          find.widgetWithText(FilledButton, BuatSirkelStrings.terbitkan),
        );
        await tester.pumpAndSettle();

        final detail = find.byType(DetailSirkelScreen);
        expect(detail, findsOneWidget);
        final rute = ModalRoute.of(tester.element(detail))!;
        expect(rute, isA<RuteZoom<dynamic>>());
        expect(rute.settings.name, AppRoutes.detailSirkel);
        expect(rute.settings.arguments, DummyData.semuaSirkel.first.id);
        expect(tester.getRect(detail), penuh);

        // Kembali tidak membuka formulir lagi.
        Navigator.of(tester.element(detail)).pop();
        await tester.pumpAndSettle();
        expect(find.byType(BuatSirkelScreen), findsNothing);
        expect(find.text('asal'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('EmptyState: ilustrasi di atas lingkaran kaca isi; versi '
        'ringkas tanpa lingkaran', (tester) async {
      for (final ringkas in const [false, true]) {
        await pasangE98(
          tester,
          Scaffold(
            body: EmptyState(
              title: 'Kosong',
              message: 'Belum ada isi.',
              ringkas: ringkas,
            ),
          ),
        );
        final kaca = find.ancestor(
          of: find.byType(IlustrasiKursi),
          matching: find.byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                w.decoration is ShapeDecoration &&
                (w.decoration as ShapeDecoration).shape is BentukKaca,
          ),
        );
        expect(kaca, ringkas ? findsNothing : findsOneWidget);
        if (!ringkas) {
          final ukuran = tester.getSize(kaca);
          expect(ukuran.width, ukuran.height);
        }
      }
    });

    testWidgets('render Kurangi transparansi: Ruang materi, Detail materi, '
        'Pembaca, Buat sirkel (4 ukuran × 2 tema)', (tester) async {
      final m1 = DummyData.cariMateri('m1')!;
      for (final layar in <Widget>[
        const Scaffold(body: RuangMateriScreen()),
        const DetailMateriScreen(materiId: 'm1'),
        PembacaMateriScreen(materi: m1),
        const BuatSirkelScreen(),
      ]) {
        await _ujiRender(
          tester,
          () => layar,
          sebelum: _jadikanMentor,
          label: 'Kurangi transparansi · $layar',
          siapkan: (tester) async {
            await kurangiTransparansiE98(tester);
            expect(find.byType(BackdropFilter), findsNothing);
            expect(find.byType(ImageFiltered), findsNothing);
          },
        );
      }
    });
  });

  group('Iterasi 9 (9-E9): kuota, layar kosong, Pembaca tenang, tombol '
      'membal', () {
    Future<void> pasangE99(WidgetTester tester, Widget layar) async {
      _aturLayarUji(tester, const Size(360, 800));
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              scrollBehavior: const PerilakuGulirSirkel(),
              routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
              home: layar,
            ),
          ),
        ),
      );
    }

    testWidgets('Buat sirkel: angka kuota bergulir sesuai arah; di batas 50 '
        'berhenti dan bergoyang kecil', (tester) async {
      _jadikanMentor();
      await pasangE99(tester, const BuatSirkelScreen());
      await tester.pumpAndSettle();
      final tambah = find.byTooltip(BuatSirkelStrings.tambahKuota);
      final kurang = find.byTooltip(BuatSirkelStrings.kurangiKuota);
      await Scrollable.ensureVisible(tester.element(tambah), alignment: 0.5);
      await tester.pumpAndSettle();
      Finder angka(int n) => find.byKey(ValueKey(n));
      double geser(int n) => tester
          .widget<SlideTransition>(
            find
                .ancestor(of: angka(n), matching: find.byType(SlideTransition))
                .first,
          )
          .position
          .value
          .dy;
      expect(angka(6), findsOneWidget);

      await tester.tap(tambah);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(geser(7), greaterThan(0), reason: 'naik: masuk dari bawah');
      await tester.pumpAndSettle();
      expect(geser(7), 0);

      await tester.tap(kurang);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(geser(6), lessThan(0), reason: 'turun: masuk dari atas');
      await tester.pumpAndSettle();

      // 9-E13: slider ke ujung kanan, lalu stepper di batasnya.
      await tester.drag(find.byType(Slider), const Offset(400, 0));
      await tester.pumpAndSettle();
      await tester.tap(kurang);
      await tester.pumpAndSettle();
      expect(angka(49), findsOneWidget);
      await tester.tap(tambah);
      await tester.pumpAndSettle();
      expect(angka(50), findsOneWidget);
      final diam = tester.getCenter(angka(50)).dx;
      await tester.tap(tambah, warnIfMissed: false);
      await tester.pump();
      var jauh = 0.0;
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        final jarak = (tester.getCenter(angka(50)).dx - diam).abs();
        if (jarak > jauh) jauh = jarak;
      }
      expect(jauh, greaterThan(1));
      await tester.pumpAndSettle();
      expect(angka(50), findsOneWidget);
      expect(tester.getCenter(angka(50)).dx, closeTo(diam, 0.001));
    });

    test('IlustrasiKursi: kursi masuk satu per satu, masing-masing melewati '
        'ukurannya sekali, lalu tepat 1', () {
      for (var i = 0; i < PelukisKursi.jumlahKursi; i++) {
        expect(PelukisKursi.skalaKursi(i, 0), 0);
        expect(PelukisKursi.skalaKursi(i, 1), closeTo(1, 1e-6));
        var puncak = 0.0;
        for (var t = 0; t <= 200; t++) {
          final skala = PelukisKursi.skalaKursi(i, t / 200);
          if (skala > puncak) puncak = skala;
        }
        expect(puncak, inInclusiveRange(1.1, 1.2), reason: 'kursi $i');
      }
      expect(
        PelukisKursi.skalaKursi(0, 0.08),
        greaterThan(
          PelukisKursi.skalaKursi(PelukisKursi.jumlahKursi - 1, 0.08),
        ),
      );
    });

    testWidgets('layar kosong mengapung saat diam; mode Kurangi diam', (
      tester,
    ) async {
      nyalakanGerakDiam();
      for (final mati in const [false, true]) {
        await pasangE99(
          tester,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: mati),
              child: const Scaffold(
                body: EmptyState(title: 'Kosong', message: 'Belum ada isi.'),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 2));
        final gerak = tester.state<GerakDiamState>(find.byType(GerakDiam));
        expect(gerak.berjalan, !mati);
        expect(tester.hasRunningAnimations, !mati);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('Pembaca tanpa GerakDiam: isi bacaan diam walau gerak diam '
        'menyala', (tester) async {
      nyalakanGerakDiam();
      await pasangE99(
        tester,
        PembacaMateriScreen(materi: DummyData.cariMateri('m1')!),
      );
      await tester.pumpAndSettle();
      expect(find.byType(GerakDiam, skipOffstage: false), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('penjaga: semua tombol aktif di Ruang materi, Detail materi, '
        'Pembaca, dan Buat sirkel membal', (tester) async {
      for (final (label, layar) in <(String, Widget)>[
        ('Ruang materi', const Scaffold(body: RuangMateriScreen())),
        ('Detail materi', const DetailMateriScreen(materiId: 'm1')),
        ('Pembaca', PembacaMateriScreen(materi: DummyData.cariMateri('m1')!)),
        ('Buat sirkel', const BuatSirkelScreen()),
      ]) {
        _jadikanMentor();
        await tester.pumpWidget(const SizedBox.shrink());
        await pasangE99(tester, layar);
        await tester.pumpAndSettle();
        periksaTombolMembal(label);
      }
    });
  });

  group('Iterasi 9 (9-E11): sumber info singkat', () {
    /// Senin, 14 Desember 2026 pukul 19.00 (waktu acuan tetap).
    final acuanE11 = DateTime(2026, 12, 14, 19);

    Sirkel sirkelE11(String id, DateTime waktu, {int menit = 90}) =>
        DummyData.cariSirkel('s1')!.copyWith(
          id: id,
          judul: 'Sirkel $id',
          waktuMulai: waktu,
          durasi: Duration(minutes: menit),
        );

    const pengajuanE11 = InfoSingkat(
      jenis: JenisInfo.pengajuan,
      id: 'mentor',
      judul: ProfilStrings.pengajuanMentor,
      keterangan: ProfilStrings.peranMenunggu,
      ikon: Icons.hourglass_top,
      tabLewat: {MainShell.tabProfil},
    );
    const lencanaE11 = InfoSingkat(
      jenis: JenisInfo.lencana,
      id: IdLencana.anggotaAktif,
      judul: ProfilStrings.lencanaAnggotaAktif,
      keterangan: 'Tinggal 1 lagi',
      ikon: Icons.groups,
      tabLewat: {MainShell.tabBeranda, MainShell.tabProfil},
    );

    /// Memanggil pilihInfoSingkat dengan jadwal dari [sirkel] pada [sekarang].
    InfoSingkat? pilihE11({
      int tab = MainShell.tabJelajah,
      DateTime? sekarang,
      List<Sirkel> sirkel = const [],
      InfoSingkat? pengajuan,
      Materi? bacaan,
      List<InfoSingkat> lencana = const [],
      Set<String> disembunyikan = const {},
    }) {
      final kini = sekarang ?? acuanE11;
      final jadwal = [
        for (final s in sirkel)
          if (!s.sudahSelesai(kini)) s.sesi,
      ]..sort((a, b) => a.waktu.compareTo(b.waktu));
      return pilihInfoSingkat(
        tab: tab,
        sekarang: kini,
        jadwal: jadwal,
        cariSirkel: (id) => sirkel.where((s) => s.id == id).firstOrNull,
        pengajuan: pengajuan,
        bacaan: bacaan,
        rasioBacaan: 0.4,
        lencana: lencana,
        disembunyikan: disembunyikan,
      );
    }

    test('urutan prioritas: berlangsung → pengajuan → sesi berikutnya → bacaan '
        '→ lencana → tidak ada', () {
      final berjalan = sirkelE11('jalan', acuanE11);
      final besok = sirkelE11('besok', acuanE11.add(const Duration(days: 1)));
      final materi = DummyData.semuaMateri.first;
      InfoSingkat? mulaiDari(int prioritas) => pilihE11(
        sirkel: [if (prioritas <= 1) berjalan, if (prioritas <= 3) besok],
        pengajuan: prioritas <= 2 ? pengajuanE11 : null,
        bacaan: prioritas <= 4 ? materi : null,
        lencana: [if (prioritas <= 5) lencanaE11],
      );

      final satu = mulaiDari(1)!;
      expect(satu.jenis, JenisInfo.berlangsung);
      expect(satu.id, 'jalan');
      expect(satu.judul, berjalan.judul);
      expect(satu.keterangan, SirkelStrings.sedangBerlangsung);
      expect(satu.nilai, isNull);

      expect(mulaiDari(2)?.jenis, JenisInfo.pengajuan);

      final tiga = mulaiDari(3)!;
      expect(tiga.jenis, JenisInfo.sesi);
      expect(tiga.id, 'besok');
      expect(tiga.keterangan, teksMulai(besok.waktuMulai, acuanE11));
      expect(
        tiga.nilai,
        HariIniCard.nilaiHitungMundur(besok.waktuMulai, acuanE11),
      );

      final empat = mulaiDari(4)!;
      expect(empat.jenis, JenisInfo.bacaan);
      expect(empat.id, materi.id);
      expect(empat.judul, materi.judul);
      expect(empat.keterangan, BerandaStrings.lanjutBaca);
      expect(empat.nilai, 0.4);

      expect(mulaiDari(5)?.jenis, JenisInfo.lencana);
      expect(mulaiDari(6), isNull);
    });

    test('aturan per tab: tidak mengulang isi layar', () {
      final besok = sirkelE11('besok', acuanE11.add(const Duration(days: 1)));
      final materi = DummyData.semuaMateri.first;
      JenisInfo? di(int tab, {bool sesi = false, bool pengajuan = false}) =>
          pilihE11(
            tab: tab,
            sirkel: [if (sesi) besok],
            pengajuan: pengajuan ? pengajuanE11 : null,
            bacaan: materi,
            lencana: const [lencanaE11],
          )?.jenis;

      // Beranda: hanya pengajuan mentor.
      expect(di(MainShell.tabBeranda, sesi: true), isNull);
      expect(
        di(MainShell.tabBeranda, sesi: true, pengajuan: true),
        JenisInfo.pengajuan,
      );
      expect(
        pilihE11(
          tab: MainShell.tabBeranda,
          sirkel: [sirkelE11('jalan', acuanE11)],
        ),
        isNull,
      );
      // Materi: bacaan dilewati; Profil: pengajuan & lencana dilewati.
      expect(di(MainShell.tabMateri, sesi: true), JenisInfo.sesi);
      expect(di(MainShell.tabMateri), JenisInfo.lencana);
      expect(di(MainShell.tabProfil, pengajuan: true), JenisInfo.bacaan);
      expect(
        pilihE11(tab: MainShell.tabProfil, lencana: const [lencanaE11]),
        isNull,
      );
    });

    test('berlangsung memakai durasi sirkelnya: sesi 60 dan 120 menit', () {
      JenisInfo? setelah(int menit, {required int durasi}) => pilihE11(
        sekarang: acuanE11.add(Duration(minutes: menit)),
        sirkel: [sirkelE11('x', acuanE11, menit: durasi)],
      )?.jenis;
      expect(setelah(-1, durasi: 60), JenisInfo.sesi);
      expect(setelah(0, durasi: 60), JenisInfo.berlangsung);
      expect(setelah(59, durasi: 60), JenisInfo.berlangsung);
      expect(setelah(60, durasi: 60), isNull);
      // Lewat 90 menit (durasi bawaan) masih berlangsung.
      expect(setelah(100, durasi: 120), JenisInfo.berlangsung);
      expect(setelah(120, durasi: 120), isNull);
    });

    test('sesi berikutnya: tepat 7 hari lagi tampil, 8 hari tidak', () {
      InfoSingkat? hari(int n) =>
          pilihE11(sirkel: [sirkelE11('x', acuanE11.add(Duration(days: n)))]);
      expect(hari(7)?.jenis, JenisInfo.sesi);
      expect(hari(7)?.keterangan, SirkelSayaStrings.mulaiHari(7));
      expect(hari(8), isNull);
    });

    test('disembunyikan: tidak digantikan prioritas di bawahnya di tab mana '
        'pun; yang lebih tinggi tetap tampil', () {
      final besok = sirkelE11('besok', acuanE11.add(const Duration(days: 1)));
      final kunci = pilihE11(sirkel: [besok])!.kunci;
      InfoSingkat? pilih(int tab, {InfoSingkat? pengajuan}) => pilihE11(
        tab: tab,
        sirkel: [besok],
        pengajuan: pengajuan,
        bacaan: DummyData.semuaMateri.first,
        lencana: const [lencanaE11],
        disembunyikan: {kunci},
      );
      for (final tab in const [
        MainShell.tabBeranda,
        MainShell.tabJelajah,
        MainShell.tabMateri,
        MainShell.tabProfil,
      ]) {
        expect(pilih(tab), isNull, reason: 'tab $tab');
      }
      expect(
        pilih(MainShell.tabJelajah, pengajuan: pengajuanE11)?.jenis,
        JenisInfo.pengajuan,
      );
      // Sesi yang sama mulai berjalan: kuncinya lain, jadi tampil lagi.
      expect(
        pilihE11(
          sekarang: besok.waktuMulai,
          sirkel: [besok],
          disembunyikan: {kunci},
        )?.jenis,
        JenisInfo.berlangsung,
      );
    });
  });

  group('Iterasi 9 (9-E12): teks di dalam cincin & kartu materi', () {
    /// Jarak terkecil dari keempat sudut [isi] ke lingkaran [lingkaran].
    double sisaE12(Rect isi, Rect lingkaran, {double tebal = 0}) {
      final jari = lingkaran.width / 2 - tebal;
      var sisa = double.infinity;
      for (final sudut in [
        isi.topLeft,
        isi.topRight,
        isi.bottomLeft,
        isi.bottomRight,
      ]) {
        sisa = math.min(sisa, jari - (sudut - lingkaran.center).distance);
      }
      return sisa;
    }

    testWidgets('CincinProgres: isi sebesar apa pun tidak menyentuh cincin; '
        'isi kecil tidak diperbesar', (tester) async {
      for (final (ukuran, tebal) in const [
        (64.0, 5.0),
        (72.0, 6.0),
        (40.0, 3.0),
      ]) {
        for (final teks in const ['0/4', '12/12', '128 menit']) {
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light(),
              home: Center(
                child: CincinProgres(
                  nilai: 0.5,
                  ukuran: ukuran,
                  tebal: tebal,
                  semanticsLabel: 'cincin uji',
                  child: Text(teks, style: const TextStyle(fontSize: 24)),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            sisaE12(
              tester.getRect(find.text(teks)),
              tester.getRect(find.byType(CincinProgres)),
              tebal: tebal,
            ),
            greaterThan(0),
            reason: '$teks, $ukuran',
          );
        }
      }
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Center(
            child: CincinProgres(
              nilai: 0.5,
              ukuran: 96,
              tebal: 8,
              semanticsLabel: 'cincin uji',
              child: Icon(Icons.check, size: 24),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byIcon(Icons.check)).size,
        const Size.square(24),
      );
    });

    testWidgets('LingkaranKursi: "2/6 kursi terisi" berjarak ≥ 6 px dari tepi '
        'lingkarannya di skala 1,0 & 1,3', (tester) async {
      final s1 = DummyData.cariSirkel('s1')!;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final skala in const [1.0, 1.3]) {
        tester.platformDispatcher.textScaleFactorTestValue = skala;
        for (final ukuran in const [120.0, 200.0]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light(),
              home: Center(
                child: LingkaranKursi(
                  kuota: s1.kuota,
                  anggota: s1.anggota,
                  ukuran: ukuran,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final angka = find.text(
            SirkelStrings.kursiTerisiAngka(s1.anggota.length, s1.kuota),
          );
          final lingkaran = tester.getRect(
            find
                .ancestor(
                  of: angka,
                  matching: find.byWidgetPredicate(
                    (w) =>
                        w is Container &&
                        w.decoration is BoxDecoration &&
                        (w.decoration! as BoxDecoration).shape ==
                            BoxShape.circle,
                  ),
                )
                .first,
          );
          for (final teks in [angka, find.text(SirkelStrings.kursiTerisi)]) {
            expect(
              sisaE12(tester.getRect(teks), lingkaran),
              greaterThanOrEqualTo(6 - 0.01),
              reason: 'skala $skala, ukuran $ukuran, $teks',
            );
          }
        }
      }
    });
  });

  group('Iterasi 9 (9-E13): kuota 50, kursi banyak, pesan singkat', () {
    Future<void> pasangE13(WidgetTester tester, Widget layar) async {
      _aturLayarUji(tester, const Size(360, 800));
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: pasangDenganProvider(
            MaterialApp(theme: AppTheme.light(), home: layar),
          ),
        ),
      );
    }

    /// Peserta uji sebanyak [n] (tanpa foto).
    List<AppUser> pesertaE13(int n) => [
      for (var i = 0; i < n; i++)
        AppUser(
          id: 'uji-$i',
          nama: 'Peserta $i',
          prodi: KurikulumData.ti,
          angkatan: '2025',
          avatar: '',
          nim: '2511009$i',
          email: 'peserta$i@kampus.ac.id',
        ),
    ];

    PelukisTitikKursi titikE13(WidgetTester tester) => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((c) => c.painter)
        .whereType<PelukisTitikKursi>()
        .single;

    testWidgets('slider kuota 2–50 & stepper mengubah nilai yang sama; mode '
        'ubah: tidak bisa di bawah jumlah anggota', (tester) async {
      Slider slider() => tester.widget<Slider>(find.byType(Slider));
      Finder angka(int n) => find.byKey(ValueKey(n));
      Future<void> geser(double dx) async {
        await Scrollable.ensureVisible(
          tester.element(find.byType(Slider)),
          alignment: 0.5,
        );
        await tester.pumpAndSettle();
        await tester.drag(find.byType(Slider), Offset(dx, 0));
        await tester.pumpAndSettle();
      }

      _jadikanMentor();
      await pasangE13(tester, const BuatSirkelScreen());
      await tester.pumpAndSettle();
      expect((slider().min, slider().max), (2, 50));
      expect(slider().divisions, 48);
      expect(slider().value, 6);
      expect(
        slider().semanticFormatterCallback!(40),
        BuatSirkelStrings.bacaKuota(40),
      );

      await geser(400);
      expect(angka(50), findsOneWidget);
      expect(slider().value, 50);
      await tester.tap(find.byTooltip(BuatSirkelStrings.kurangiKuota));
      await tester.pumpAndSettle();
      expect(slider().value, 49);
      await geser(-400);
      expect(angka(2), findsOneWidget);
      expect(tester.takeException(), isNull);

      DummyData.resetUntukTes();
      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      final s1 = DummyData.cariSirkel('s1')!;
      final minimal = math.max(2, s1.anggota.length);
      await pasangE13(tester, const BuatSirkelScreen(sirkelId: 's1'));
      await tester.pumpAndSettle();
      expect(slider().value, s1.kuota);
      expect(slider().min, minimal);
      await geser(-400);
      expect(angka(minimal), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('LingkaranKursi besar: titik ≥ 6 px, tidak bersentuhan, dan utuh di '
        'dalam lingkaran untuk kuota 11–50', () {
      const u = 200.0;
      for (var kuota = LingkaranKursi.maksKursi + 1; kuota <= 50; kuota++) {
        for (var wajah = 0; wajah <= LingkaranKursi.maksWajah; wajah++) {
          final alasan = 'kuota $kuota, wajah $wajah';
          final n = kuota - wajah;
          final d = LingkaranKursi.ukuranTitik(n, u);
          expect(d, greaterThanOrEqualTo(6), reason: alasan);
          final a = LingkaranKursi.pusatTitik(0, n, u);
          final b = LingkaranKursi.pusatTitik(1, n, u);
          expect((a - b).distance, greaterThan(d + 1), reason: alasan);
          expect(a.dx, closeTo(u / 2, 1e-9), reason: alasan);
          expect(a.dy - d / 2, greaterThanOrEqualTo(-1e-9), reason: alasan);
        }
      }
    });

    testWidgets('LingkaranKursi besar: 8 wajah terbaru + titik, semuanya '
        'selesai ≤ 700 ms; yang baru gabung masuk ke cincin wajah', (
      tester,
    ) async {
      expect(
        AppMotion.kursiMuncul,
        lessThanOrEqualTo(const Duration(milliseconds: 700)),
      );
      final semua = pesertaE13(50);
      Widget lingkaran(int terisi) => Scaffold(
        body: Center(
          child: LingkaranKursi(kuota: 50, anggota: semua.sublist(0, terisi)),
        ),
      );
      Future<void> pasangLingkaran(int terisi) => tester.pumpWidget(
        MaterialApp(theme: AppTheme.light(), home: lingkaran(terisi)),
      );
      Set<String> wajah() => {
        for (final w in tester.widgetList<UserAvatar>(find.byType(UserAvatar)))
          w.nama!,
      };

      await pasangLingkaran(49);
      await tester.pump();
      await tester.pump(AppMotion.kursiMuncul);
      expect(tester.hasRunningAnimations, isFalse);
      expect(titikE13(tester).jumlah, 42);
      expect(titikE13(tester).terisi, 41);
      expect(titikE13(tester).muncul.every((a) => a.value == 1), isTrue);
      expect(wajah(), {for (var i = 41; i < 49; i++) 'Peserta $i'});
      expect(find.text(SirkelStrings.kursiTerisiAngka(49, 50)), findsOneWidget);

      await pasangLingkaran(50);
      await tester.pumpAndSettle();
      expect(titikE13(tester).terisi, 42);
      expect(wajah(), {for (var i = 42; i < 50; i++) 'Peserta $i'});
      expect(tester.takeException(), isNull);
    });

    testWidgets('sirkel contoh berkuota 40: di Detail tampil wajah + titik '
        'dan teks yang menjelaskan titiknya', (tester) async {
      final sirkel = DummyData.cariSirkel(SirkelData.idKursiBanyak)!;
      expect(sirkel.kuota, 40);
      expect(sirkel.penuh, isFalse);
      expect(sirkel.sudahSelesai(DateTime.now()), isFalse);
      final akun = {for (final p in AkunData.semuaPengguna) p.id};
      expect(sirkel.anggota.any((a) => akun.contains(a.id)), isFalse);

      await pasangE13(tester, DetailSirkelScreen(sirkelId: sirkel.id));
      await tester.pumpAndSettle();
      final ajakan = find.text(SirkelStrings.ajakanKursiBanyak);
      await tester.scrollUntilVisible(
        ajakan,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(ajakan, findsOneWidget);
      expect(find.text(SirkelStrings.ajakanKursi), findsNothing);
      expect(titikE13(tester).jumlah, 40 - LingkaranKursi.maksWajah);
      expect(
        titikE13(tester).terisi,
        sirkel.anggota.length - LingkaranKursi.maksWajah,
      );
      expect(tester.takeException(), isNull);
    });

    test('labelKapanSingkat: hari ini, besok, nama hari, lalu tanggal', () {
      // Senin, 14 Desember 2026.
      final acuan = DateTime(2026, 12, 14, 9);
      expect(
        labelKapanSingkat(DateTime(2026, 12, 14, 19), acuan),
        'hari ini 19.00',
      );
      expect(
        labelKapanSingkat(DateTime(2026, 12, 15, 19), acuan),
        'besok 19.00',
      );
      expect(
        labelKapanSingkat(DateTime(2026, 12, 17, 19), acuan),
        'Kamis 19.00',
      );
      final jauh = DateTime(2026, 12, 24, 19);
      expect(
        labelKapanSingkat(jauh, acuan),
        '${formatTanggalSingkat(jauh)} 19.00',
      );
    });

    test('setiap kabar punya inti ≤ 26 huruf & tentang; kabar dari aksi '
        'pengguna memakai kalimat jenisnya', () {
      for (final (_, pesan) in _semuaPesanE13()) {
        expect(pesan.inti, isNotEmpty);
        expect(
          pesan.inti.length,
          lessThanOrEqualTo(PesanSingkat.maksInti),
          reason: pesan.inti,
        );
        expect(pesan.tentang, isNotEmpty, reason: pesan.inti);
      }
      sirkelDenganNotifikasi().gabung('s4');
      final s4 = DummyData.cariSirkel('s4')!;
      final gabung = DummyData.notifikasi.firstWhere((n) => n.sirkelId == 's4');
      expect(gabung.inti, PesanSingkat.gabung(s4.judul).inti);
      expect(gabung.tentang, s4.judul);
      // Kabar contoh & pengingat sesi juga punya, tanpa penanda tebal.
      for (final n in DummyData.notifikasi) {
        expect(n.inti, isNotEmpty, reason: n.id);
        expect('${n.inti}${n.tentang}', isNot(contains('*')), reason: n.id);
      }
    });
  });

  group('Iterasi 9 (9-E15): kaca isi di setiap layar', () {
    Future<void> pasangE15(
      WidgetTester tester,
      Widget layar, {
      ThemeMode mode = ThemeMode.light,
      Size ukuran = const Size(360, 800),
    }) async {
      _aturLayarUji(tester, ukuran);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: mode,
              routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
              home: layar,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('setiap layar: satu LatarHalaman, dan tidak ada blur di dalam '
        'kartu mana pun (terang & gelap)', (tester) async {
      _jadikanMentor();
      for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
        await pasangE15(tester, const Scaffold(body: Text('asal')), mode: mode);
        final navigator = tester.state<NavigatorState>(find.byType(Navigator));
        for (final (rute, argumen) in <(String, Object?)>[
          (AppRoutes.onboarding, null),
          (AppRoutes.masuk, null),
          (AppRoutes.daftar, null),
          (AppRoutes.ketentuan, null),
          (AppRoutes.home, MainShell.tabBeranda),
          (AppRoutes.home, MainShell.tabJelajah),
          (AppRoutes.home, MainShell.tabMateri),
          (AppRoutes.home, MainShell.tabProfil),
          (AppRoutes.detailSirkel, 's1'),
          (AppRoutes.buatSirkel, null),
          (AppRoutes.sirkelSaya, null),
          (AppRoutes.detailMateri, 'm1'),
          (AppRoutes.pembacaMateri, const PembacaMateriArgumen('m1')),
          (AppRoutes.notifikasi, null),
          (AppRoutes.simpanan, null),
          (AppRoutes.pengajuanMentor, null),
          (AppRoutes.pengaturan, null),
          (AppRoutes.bantuan, null),
          (AppRoutes.panduan, null),
          (AppRoutes.tentang, null),
        ]) {
          final alasan = '${mode.name} $rute $argumen';
          navigator.pushNamed(rute, arguments: argumen);
          await tester.pumpAndSettle();
          expect(find.byType(LatarHalaman), findsOneWidget, reason: alasan);
          for (final filter in const [BackdropFilter, ImageFiltered]) {
            expect(
              find.descendant(
                of: find.byType(Card),
                matching: find.byType(filter),
              ),
              findsNothing,
              reason: '$alasan: $filter',
            );
          }
          expect(tester.takeException(), isNull, reason: alasan);
          navigator.pop();
          await tester.pumpAndSettle();
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('MateriCard: sampul disisipkan 8 px, tinggi kartu tetap', (
      tester,
    ) async {
      await pasangE15(
        tester,
        Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 160,
              height: MateriCard.tinggiSampul + MateriCard.tinggiIsi,
              child: MateriCard(materi: DummyData.cariMateri('m1')!),
            ),
          ),
        ),
      );
      final kartu = tester.getRect(find.byType(MateriCard));
      final sampul = tester.getRect(
        find.descendant(
          of: find.byType(MateriCard),
          matching: find.byType(CoverImage),
        ),
      );
      expect(sampul.left - kartu.left, 8);
      expect(sampul.top - kartu.top, 8);
      expect(kartu.right - sampul.right, 8);
      expect(sampul.bottom - kartu.top, MateriCard.tinggiSampul);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Pembaca: teks bacaan di atas satu lembar kaca berkepekatan '
        '0,78', (tester) async {
      final m1 = DummyData.cariMateri('m1')!;
      await pasangE15(tester, PembacaMateriScreen(materi: m1));
      final lembar = find.ancestor(
        of: find.byType(IsiBagianMateri),
        matching: find.byWidgetPredicate(
          (w) => w is Container && w.decoration is ShapeDecoration,
        ),
      );
      expect(lembar, findsOneWidget);
      final hias =
          tester.widget<Container>(lembar).decoration! as ShapeDecoration;
      expect(hias.color!.a, closeTo(BahanIsi.alfaBacaan, 1e-6));
      expect(hias.shape, isA<BentukKaca>());
    });

    testWidgets('Notifikasi: satu kartu kaca per grup, bukan per baris', (
      tester,
    ) async {
      await pasangE15(
        tester,
        const Scaffold(body: Text('asal')),
        ukuran: const Size(360, 2400),
      );
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .pushNamed(AppRoutes.notifikasi);
      await tester.pumpAndSettle();
      final daftar = DummyData.notifikasi;
      final grup = {for (final n in daftar) n.grup};
      expect(daftar.length, greaterThan(grup.length));
      expect(find.byType(Card), findsNWidgets(grup.length));
      expect(
        find.descendant(
          of: find.byType(Card),
          matching: find.byType(Dismissible),
        ),
        findsNWidgets(daftar.length),
      );
    });

    testWidgets('Detail sirkel: tepi lembar isi memotong sampul, bukan menutup '
        'latarnya', (tester) async {
      await pasangE15(tester, const DetailSirkelScreen(sirkelId: 's1'));
      final potong = tester.renderObject<RenderClipPath>(
        find
            .ancestor(
              of: find.byType(FlexibleSpaceBar),
              matching: find.byType(ClipPath),
            )
            .first,
      );
      final ukuran = potong.size;
      final jalur = potong.clipper!.getClip(ukuran);
      final tengah = ukuran.width / 2;
      expect(jalur.contains(Offset(tengah, 10)), isTrue);
      expect(jalur.contains(Offset(tengah, ukuran.height - 25)), isTrue);
      expect(jalur.contains(Offset(tengah, ukuran.height - 12)), isFalse);
      // Pojoknya membulat: di tepi layar sampulnya masih terlihat.
      expect(jalur.contains(Offset(1, ukuran.height - 12)), isTrue);
    });
  });

  group('Iterasi 9 (9-E16): alas kaca di semua layar', () {
    /// Susunan widget seperti di aplikasi. Shadernya tidak dimuat, jadi yang
    /// tergambar tetap cadangannya.
    void nyalakanSusunanE16() {
      KacaIsi.diizinkan = true;
      addTearDown(() => KacaIsi.diizinkan = false);
    }

    Future<NavigatorState> pasangE16(
      WidgetTester tester, {
      Size ukuran = const Size(360, 800),
      ThemeMode mode = ThemeMode.light,
    }) async {
      await tester.pumpWidget(const SizedBox.shrink());
      _aturLayarUji(tester, ukuran);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: mode,
            routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
            home: const Scaffold(body: Text('asal')),
          ),
        ),
      );
      return tester.state<NavigatorState>(find.byType(Navigator));
    }

    Rect kotakE16(Element elemen) {
      final kotak = elemen.renderObject! as RenderBox;
      return kotak.localToGlobal(Offset.zero) & kotak.size;
    }

    const layarE16 = <(String, Object?)>[
      (AppRoutes.masuk, null),
      (AppRoutes.daftar, null),
      (AppRoutes.ketentuan, null),
      (AppRoutes.home, MainShell.tabBeranda),
      (AppRoutes.home, MainShell.tabJelajah),
      (AppRoutes.home, MainShell.tabMateri),
      (AppRoutes.home, MainShell.tabProfil),
      (AppRoutes.detailSirkel, 's1'),
      (AppRoutes.buatSirkel, null),
      (AppRoutes.sirkelSaya, null),
      (AppRoutes.detailMateri, 'm1'),
      (AppRoutes.pembacaMateri, PembacaMateriArgumen('m1')),
      (AppRoutes.notifikasi, null),
      (AppRoutes.simpanan, null),
      (AppRoutes.pengajuanMentor, null),
      (AppRoutes.pengaturan, null),
      (AppRoutes.bantuan, null),
      (AppRoutes.panduan, null),
      (AppRoutes.tentang, null),
    ];

    /// Widget-widget yang membuat [alas], dari yang terdalam.
    String rantaiE16(RenderObject alas) => switch (alas.debugCreator) {
      final DebugCreator pembuat => pembuat.element.debugGetCreatorChain(24),
      final lain => '$lain',
    };

    testWidgets('setiap layar beralas: tanpa overflow (4 ukuran × 2 tema), '
        'tanpa blur di item kartu, dan tidak ada alas di dalam alas', (
      tester,
    ) async {
      nyalakanSusunanE16();
      _jadikanMentor();
      for (final ukuran in _ukuranRender) {
        for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
          final navigator = await pasangE16(tester, ukuran: ukuran, mode: mode);
          for (final (rute, argumen) in layarE16) {
            final alasan =
                '${ukuran.width.toInt()}×${ukuran.height.toInt()} ${mode.name} '
                '$rute $argumen';
            navigator.pushNamed(rute, arguments: argumen);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: alasan);
            for (final blur in const [BackdropFilter, ImageFiltered]) {
              expect(
                find.descendant(
                  of: find.byType(KartuKaca),
                  matching: find.byType(blur),
                ),
                findsNothing,
                reason: '$alasan: $blur',
              );
            }
            final alas = semuaAlasKaca(tester);
            if (rute == AppRoutes.masuk || rute == AppRoutes.daftar) {
              // 9-R22: seluruh isinya di satu permukaan kaca, yang tombol &
              // tautannya memang tanpa alas sendiri.
              expect(alas, isEmpty, reason: alasan);
              expect(
                find.ancestor(
                  of: find.byType(Form),
                  matching: find.byType(KacaBuram),
                ),
                findsOneWidget,
                reason: alasan,
              );
            } else {
              expect(alas, isNotEmpty, reason: alasan);
            }
            for (final a in alas) {
              // Leluhur mana pun yang beralas = Stack beranak pertama alas lain.
              RenderObject? anak = a;
              for (var o = a.parent; o != null; anak = o, o = o.parent) {
                if (o is! RenderStack || o.firstChild is! RenderAlasKaca) {
                  continue;
                }
                if (identical(o.firstChild, anak)) continue;
                fail(
                  '$alasan: alas di dalam alas\n'
                  'terluar: ${rantaiE16(o.firstChild!)}\n'
                  'terdalam: ${rantaiE16(a)}',
                );
              }
            }
            navigator.pop();
            await tester.pumpAndSettle();
          }
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('DropdownMenu Ruang materi: hanya kolomnya yang beralas, bukan '
        'butir menunya, tertutup maupun terbuka', (tester) async {
      nyalakanSusunanE16();
      final navigator = await pasangE16(tester);
      navigator.pushNamed(AppRoutes.home, arguments: MainShell.tabMateri);
      await tester.pumpAndSettle();
      final dropdown = find.byType(DropdownMenu<String>);
      expect(dropdown, findsOneWidget);

      Finder alasDi(Finder induk) => find.descendant(
        of: induk,
        matching: find.byElementPredicate(
          (e) => e is RenderObjectElement && e.renderObject is RenderAlasKaca,
          skipOffstage: false,
        ),
        skipOffstage: false,
      );
      void periksa(String keadaan) {
        // Butirnya memang ikut tersusun, juga saat menunya tertutup.
        expect(
          find.descendant(
            of: dropdown,
            matching: find.byType(MenuItemButton, skipOffstage: false),
            skipOffstage: false,
          ),
          findsWidgets,
          reason: keadaan,
        );
        expect(alasDi(dropdown), findsNothing, reason: keadaan);
        expect(
          alasDi(
            find.ancestor(of: dropdown, matching: find.byType(AlasBelakang)),
          ),
          findsOneWidget,
          reason: keadaan,
        );
      }

      final butirTampil = find.byType(MenuItemButton).hitTestable();
      expect(butirTampil, findsNothing);
      periksa('tertutup');
      await tester.tap(
        find.descendant(of: dropdown, matching: find.byType(TextField)).first,
      );
      await tester.pumpAndSettle();
      expect(butirTampil, findsWidgets);
      periksa('terbuka');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('susunan beralas tidak mengubah ukuran & letak: kartu, tombol, '
        'dan chip sama dengan cadangannya', (tester) async {
      Future<List<Rect>> kotak(String rute, Object? argumen) async {
        final navigator = await pasangE16(tester);
        navigator.pushNamed(rute, arguments: argumen);
        await tester.pumpAndSettle();
        return [
          for (final e
              in find
                  .byWidgetPredicate(
                    (w) =>
                        w is KartuKaca ||
                        w is ButtonStyleButton ||
                        w is RawChip ||
                        w is SearchBar ||
                        w is Text,
                  )
                  .evaluate())
            kotakE16(e),
        ];
      }

      for (final (rute, argumen) in const <(String, Object?)>[
        (AppRoutes.home, MainShell.tabBeranda),
        (AppRoutes.home, MainShell.tabJelajah),
        (AppRoutes.detailSirkel, 's1'),
        (AppRoutes.sirkelSaya, null),
        (AppRoutes.pengaturan, null),
      ]) {
        KacaIsi.diizinkan = false;
        final biasa = await kotak(rute, argumen);
        nyalakanSusunanE16();
        final beralas = await kotak(rute, argumen);
        expect(biasa, isNotEmpty);
        expect(beralas, biasa, reason: '$rute $argumen');
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('teks & ikon berjarak ≥ 12 px dari tepi kartu', (tester) async {
      _jadikanMentor();
      // Layar sangat tinggi: semua kartu terbangun tanpa digulir.
      final navigator = await pasangE16(tester, ukuran: const Size(360, 2400));
      for (final (rute, argumen) in layarE16) {
        navigator.pushNamed(rute, arguments: argumen);
        await tester.pumpAndSettle();
        for (final kartu in find.byType(KartuKaca).evaluate()) {
          final batas = kotakE16(kartu).deflate(12 - 0.01);
          void periksa(Element e) {
            // Sampul menutupi alasnya sendiri; pil di atasnya tidak dihitung.
            if (e.widget is SampulSisipan) return;
            final objek = e.renderObject;
            if (e is RenderObjectElement &&
                objek is RenderParagraph &&
                objek.text.toPlainText().trim().isNotEmpty) {
              final teks = kotakE16(e);
              expect(
                teks.intersect(batas),
                teks,
                reason:
                    '$rute $argumen: "${objek.text.toPlainText()}" di $teks, '
                    'batas $batas',
              );
            }
            e.visitChildren(periksa);
          }

          kartu.visitChildren(periksa);
        }
        navigator.pop();
        await tester.pumpAndSettle();
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    test('alas TombolProses menyusut bersama tombolnya; kartu hanya lewat '
        'KartuKaca, dan ReaksiGulir tanpa opasitas', () {
      const tombol = Rect.fromLTWH(0, 0, 320, 48);
      expect(kotakKaca(const BentukProses(0), tombol), tombol);
      final lingkaran = kotakKaca(const BentukProses(1), tombol);
      expect(lingkaran.size, const Size.square(48));
      expect(lingkaran.center, tombol.center);
      expect(kotakKaca(const StadiumBorder(), tombol), tombol);

      final langgar = <String>[];
      for (final f
          in Directory('lib')
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart'))) {
        final path = f.path.replaceAll(r'\', '/');
        if (path == 'lib/shared/widgets/kartu_kaca.dart') continue;
        final isi = f
            .readAsLinesSync()
            .where((b) => !b.trim().startsWith('//'))
            .join('\n');
        if (RegExp(r'\bCard(\.filled|\.outlined)?\(').hasMatch(isi)) {
          langgar.add(path);
        }
      }
      expect(langgar, isEmpty, reason: langgar.join('\n'));
      expect(
        File('lib/shared/widgets/reaksi_gulir.dart').readAsStringSync(),
        isNot(contains('pushOpacity')),
      );
    });
  });

  group('Iterasi 9 (9-E17): kebersihan kartu di semua layar', () {
    Future<NavigatorState> pasangE17(WidgetTester tester) async {
      _jadikanMentor();
      // Layar sangat tinggi: semua kartu terbangun tanpa digulir.
      _aturLayarUji(tester, const Size(360, 2400));
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
            home: const Scaffold(body: Text('asal')),
          ),
        ),
      );
      return tester.state<NavigatorState>(find.byType(Navigator));
    }

    const layarE17 = <(String, Object?)>[
      (AppRoutes.masuk, null),
      (AppRoutes.daftar, null),
      (AppRoutes.ketentuan, null),
      (AppRoutes.home, MainShell.tabBeranda),
      (AppRoutes.home, MainShell.tabJelajah),
      (AppRoutes.home, MainShell.tabMateri),
      (AppRoutes.home, MainShell.tabProfil),
      (AppRoutes.detailSirkel, 's1'),
      (AppRoutes.buatSirkel, null),
      (AppRoutes.sirkelSaya, null),
      (AppRoutes.detailMateri, 'm1'),
      (AppRoutes.notifikasi, null),
      (AppRoutes.simpanan, null),
      (AppRoutes.pengajuanMentor, null),
      (AppRoutes.pengaturan, null),
      (AppRoutes.bantuan, null),
      (AppRoutes.panduan, null),
      (AppRoutes.tentang, null),
    ];

    bool kartuE17(Widget w) =>
        w is KartuKaca || w is UbinStat || w is HariIniCard;

    /// Kotak semua kartu yang tidak berada di dalam kartu lain, setelah skala &
    /// geserannya.
    List<Rect> kotakKartuE17(WidgetTester tester) {
      final daftar = <Rect>[];
      for (final e in find.byWidgetPredicate(kartuE17).evaluate()) {
        var terluar = true;
        e.visitAncestorElements((induk) {
          terluar = !kartuE17(induk.widget);
          return terluar;
        });
        final kotak = e.renderObject! as RenderBox;
        if (!terluar || kotak.size.isEmpty) continue;
        daftar.add(
          MatrixUtils.transformRect(
            kotak.getTransformTo(null),
            Offset.zero & kotak.size,
          ),
        );
      }
      return daftar;
    }

    void periksaJarakE17(List<Rect> kartu, String alasan) {
      for (final (i, a) in kartu.indexed) {
        for (final b in kartu.skip(i + 1)) {
          final mendatar = math.max(b.left - a.right, a.left - b.right);
          final tegak = math.max(b.top - a.bottom, a.top - b.bottom);
          expect(
            math.max(mendatar, tegak),
            greaterThanOrEqualTo(12 - 0.01),
            reason: '$alasan: $a dan $b',
          );
        }
      }
    }

    testWidgets('jarak antarkartu ≥ 12 px, dan tidak ada garis lain di tepi '
        'kartu selain garis cahayanya', (tester) async {
      final navigator = await pasangE17(tester);
      final galat = AppTheme.light().colorScheme.error;
      var terbanyak = 0;
      for (final (rute, argumen) in layarE17) {
        final alasan = '$rute $argumen';
        navigator.pushNamed(rute, arguments: argumen);
        await tester.pumpAndSettle();
        final kartu = kotakKartuE17(tester);
        terbanyak = math.max(terbanyak, kartu.length);
        periksaJarakE17(kartu, alasan);

        for (final e in find.byType(Card).evaluate()) {
          final bentuk =
              (e.widget as Card).shape ?? Theme.of(e).cardTheme.shape;
          expect(bentuk, isA<BentukKaca>(), reason: alasan);
          // Kartu "belum memenuhi syarat" bergaris error; itu satu-satunya.
          final sisi = (bentuk! as BentukKaca).side;
          expect(
            sisi == BorderSide.none || sisi.color.withValues(alpha: 1) == galat,
            isTrue,
            reason: '$alasan: $sisi',
          );
        }
        // Di dalam kartu tidak ada garis cahaya kedua yang sejajar tepinya.
        for (final lukisan in tester.widgetList<CustomPaint>(
          find.descendant(
            of: find.byWidgetPredicate(kartuE17),
            matching: find.byType(CustomPaint),
          ),
        )) {
          for (final pelukis in [lukisan.painter, lukisan.foregroundPainter]) {
            if (pelukis is PelukisTepiCahaya) {
              expect(pelukis.garisTepi, isFalse, reason: alasan);
            }
          }
        }
        navigator.pop();
        await tester.pumpAndSettle();
      }
      expect(terbanyak, greaterThan(3));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets(
      'ubin di sheet Materi tuntas & profil mentor berjarak ≥ 12 px',
      (tester) async {
        final navigator = await pasangE17(tester);
        Future<void> periksaSheet(String nama) async {
          await tester.pumpAndSettle();
          final ubin = [
            for (final e in find.byType(UbinStat).evaluate())
              tester.getRect(find.byWidget(e.widget)),
          ];
          expect(ubin, hasLength(3), reason: nama);
          periksaJarakE17(ubin, nama);
          navigator.pop();
          await tester.pumpAndSettle();
          expect(find.byType(UbinStat), findsNothing);
        }

        final konteks = tester.element(find.text('asal'));
        showMateriTuntasSheet(
          konteks,
          materi: DummyData.cariMateri('m1')!,
          adaSirkel: true,
        );
        await periksaSheet('materi tuntas');
        showProfilMentorSheet(konteks, DummyData.cariSirkel('s1')!.mentor);
        await periksaSheet('profil mentor');
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Iterasi 9 (9-E14): isi pintasan maskot', () {
    final sekarang = DateTime(2026, 12, 23, 18);
    Sirkel sirkelE14({
      String id = 'x1',
      String judul = 'Normalisasi',
      Duration lagi = const Duration(days: 1),
      int kuota = 6,
      bool dibatalkan = false,
    }) => DummyData.cariSirkel('s1')!.copyWith(
      id: id,
      judul: judul,
      mataKuliah: 'Basis Data',
      waktuMulai: sekarang.add(lagi),
      anggota: const [],
      kuota: kuota,
      dibatalkan: dibatalkan,
    );
    List<JenisTujuan> tujuan(PintasanMaskot p) => [
      for (final a in p.aksi) a.tujuan.jenis,
    ];
    SumberPintasan sumberE14(WidgetTester tester) =>
        LingkupPintasan.cari(tester.element(find.byType(RumahMaskot).first))!;

    Future<void> pasangE14(WidgetTester tester, Widget halaman) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      _aturLayarUji(tester, const Size(360, 800));
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
            home: halaman,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    test('Beranda: hanya yang berguna; angka 0 tidak pernah ditulis', () {
      final penuh = pintasanBeranda(
        belumDibaca: 3,
        adaSirkelKrs: true,
        sirkelTersimpan: 2,
        materiTersimpan: 1,
      );
      expect(penuh.kalimat, NotifikasiStrings.kabarBelumDibaca(3));
      expect(tujuan(penuh), [
        JenisTujuan.notifikasi,
        JenisTujuan.sirkelKrs,
        JenisTujuan.simpananSirkel,
      ]);
      expect(
        tujuan(
          pintasanBeranda(
            belumDibaca: 0,
            adaSirkelKrs: false,
            sirkelTersimpan: 0,
            materiTersimpan: 1,
          ),
        ),
        [JenisTujuan.simpananMateri],
      );
      final kosong = pintasanBeranda(
        belumDibaca: 0,
        adaSirkelKrs: false,
        sirkelTersimpan: 0,
        materiTersimpan: 0,
      );
      expect(kosong.kalimat, MaskotStrings.beranda);
      expect(kosong.aksi, isEmpty);
      expect(kosong.sapaan, isNull);
    });

    test('Jelajah: yang masih muat = KRS, belum mulai, ada kursi, belum '
        'diikuti, tidak bentrok; aksinya tidak mengulang yang tampil', () {
      final semua = [
        sirkelE14(id: 'muat'),
        sirkelE14(id: 'mulai', lagi: Duration.zero),
        sirkelE14(id: 'penuh', kuota: 0),
        sirkelE14(id: 'batal', dibatalkan: true),
        sirkelE14(id: 'ikut'),
        sirkelE14(id: 'bentrok'),
        sirkelE14(id: 'lain').copyWith(mataKuliah: 'Statistika'),
      ];
      int muat(Set<String> krs) => hitungSirkelMuat(
        semua,
        krs: krs,
        sekarang: sekarang,
        diikuti: (id) => id == 'ikut',
        bentrok: (s) => s.id == 'bentrok' ? semua.first : null,
      );
      expect(muat({'Basis Data'}), 1);
      expect(muat({'Basis Data', 'Statistika'}), 2);
      expect(muat(const {}), 0);

      PintasanMaskot jelajah({
        int muat = 5,
        bool tampil = false,
        bool ulang = false,
        int simpan = 0,
      }) => pintasanJelajah(
        muat: muat,
        sudahDitampilkan: tampil,
        bisaAturUlang: ulang,
        sirkelTersimpan: simpan,
      );
      expect(jelajah().kalimat, MaskotStrings.sirkelMuat(5));
      expect(tujuan(jelajah(ulang: true, simpan: 1)), [
        JenisTujuan.tampilkanMuat,
        JenisTujuan.aturUlangFilter,
        JenisTujuan.simpananSirkel,
      ]);
      expect(tujuan(jelajah(tampil: true)), isEmpty);
      expect(jelajah(muat: 0).kalimat, MaskotStrings.jelajah);
      expect(jelajah(muat: 0).aksi, isEmpty);
    });

    test('Jelajah: tombolnya "Sirkel untuk KRS-ku" seperti di Beranda, tidak '
        'menjanjikan jumlah di kalimatnya; tujuannya tetap', () {
      final jelajah = pintasanJelajah(
        muat: 5,
        sudahDitampilkan: false,
        bisaAturUlang: false,
        sirkelTersimpan: 0,
      );
      final beranda = pintasanBeranda(
        belumDibaca: 0,
        adaSirkelKrs: true,
        sirkelTersimpan: 0,
        materiTersimpan: 0,
      );
      expect(jelajah.kalimat, MaskotStrings.sirkelMuat(5));
      expect(jelajah.aksi.single.label, MaskotStrings.sirkelKrs);
      expect(jelajah.aksi.single.label, beranda.aksi.single.label);
      expect(tujuan(jelajah), [JenisTujuan.tampilkanMuat]);
    });

    testWidgets('Detail sirkel: mentornya diingatkan menyiapkan bahan, '
        'pesertanya menyiapkan pertanyaan', (tester) async {
      PintasanMaskot detail(Sirkel s, {required bool dipandu}) =>
          pintasanDetailSirkel(
            s,
            pembukaan: '1',
            sekarang: sekarang,
            diikuti: true,
            dipandu: dipandu,
          );
      expect(
        detail(sirkelE14(), dipandu: true).kalimat,
        MaskotStrings.siapkanBahan,
      );
      expect(
        detail(sirkelE14(), dipandu: false).kalimat,
        MaskotStrings.siapkanSesi,
      );
      // Sudah mulai atau dibatalkan: tidak ada lagi yang disiapkan.
      for (final s in [
        sirkelE14(lagi: const Duration(minutes: -5)),
        sirkelE14(dibatalkan: true),
      ]) {
        expect(
          detail(s, dipandu: true).kalimat,
          isNot(MaskotStrings.siapkanBahan),
        );
      }

      // Raka memandu s1.
      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      await pasangE14(tester, const DetailSirkelScreen(sirkelId: 's1'));
      expect(sumberE14(tester).hitung().kalimat, MaskotStrings.siapkanBahan);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    test('Detail sirkel: BENTROK hanya selama masih bisa diikuti; hanya itu '
        'yang disapa sendiri; "Baca materinya" hanya bila ada', () {
      final lain = sirkelE14(id: 'x2', lagi: const Duration(hours: 1));
      PintasanMaskot detail(
        Sirkel s, {
        bool diikuti = false,
        Sirkel? bentrok,
        String? materiId = 'm1',
        String pembukaan = '3',
      }) => pintasanDetailSirkel(
        s,
        pembukaan: pembukaan,
        sekarang: sekarang,
        diikuti: diikuti,
        bentrok: bentrok,
        materiId: materiId,
      );
      final bentrok = detail(sirkelE14(), bentrok: lain);
      expect(bentrok.kalimat, MaskotStrings.bentrok('Normalisasi', '19.00'));
      expect(bentrok.raut, RautMaskot.cemas);
      // 9-J19: sekali untuk setiap pembukaan, juga untuk sirkel yang sama.
      expect(bentrok.sapaan, 'bentrok-3');
      expect(
        detail(sirkelE14(), bentrok: lain, pembukaan: '4').sapaan,
        'bentrok-4',
      );
      expect(
        bentrok.aksi.first.tujuan,
        const TujuanPintasan(JenisTujuan.detailSirkel, 'x2'),
      );
      expect(
        bentrok.aksi.last.tujuan,
        const TujuanPintasan(JenisTujuan.detailMateri, 'm1'),
      );

      final aman = detail(sirkelE14());
      expect(aman.kalimat, MaskotStrings.jadwalKosong);
      expect(tujuan(aman), [JenisTujuan.detailMateri]);
      expect(detail(sirkelE14(), materiId: null).aksi, isEmpty);

      for (final (s, diikuti) in [
        (sirkelE14(), true),
        (sirkelE14(dibatalkan: true), false),
        (sirkelE14(lagi: const Duration(minutes: -5)), false),
      ]) {
        final p = detail(s, diikuti: diikuti, bentrok: lain);
        expect(p.sapaan, isNull);
        expect(p.kalimat, isNot(startsWith('Bentrok')));
        expect(p.kalimat, isNot(MaskotStrings.jadwalKosong));
      }
      // Penuh & tidak bentrok: jangan menjanjikan jadwalnya cocok.
      expect(
        detail(sirkelE14(kuota: 0)).kalimat,
        isNot(MaskotStrings.jadwalKosong),
      );
      // Judul panjang dipotong, bukan jamnya.
      final panjang = detail(
        sirkelE14(),
        bentrok: sirkelE14(judul: 'Judul sirkel ' * 6),
      );
      expect(panjang.kalimat, endsWith('…, 18.00'));
    });

    test('materi: sisa menit makin kecil di bagian berikutnya; materi mata '
        'kuliah yang belum selesai didahulukan', () {
      final m = DummyData.semuaMateri.firstWhere((m) => m.jumlahBagian >= 3);
      // 9-E20: dihitung dari bagian yang belum dibaca, bukan dari letaknya.
      List<int> mulai(int i) => [for (var j = i; j < m.jumlahBagian; j++) j];
      final sisa = [
        for (var i = 0; i < m.jumlahBagian; i++) menitSisaBaca(m, mulai(i)),
      ];
      expect(sisa.first, m.menitBaca);
      for (var i = 1; i < sisa.length; i++) {
        expect(sisa[i], lessThanOrEqualTo(sisa[i - 1]));
      }
      expect(sisa.last, greaterThanOrEqualTo(1));
      PintasanMaskot bacaan({
        bool dibuka = true,
        bool selesai = false,
        bool ada = true,
      }) => pintasanBacaan(
        m,
        bagian: 1,
        belumDibaca: mulai(1),
        dibuka: dibuka,
        selesai: selesai,
        adaSirkel: ada,
      );
      expect(
        bacaan().kalimat,
        MaskotStrings.sisaBaca(2, m.jumlahBagian, sisa[1]),
      );
      expect(bacaan(dibuka: false).kalimat, MaskotStrings.belumDibaca);
      expect(bacaan(selesai: true).kalimat, MaskotStrings.sudahTuntas);
      expect(
        bacaan().aksi.single.tujuan,
        TujuanPintasan(JenisTujuan.cariSirkel, m.mataKuliah),
      );
      expect(bacaan(ada: false).aksi, isEmpty);

      final ruang = pintasanRuangMateri(
        bacaan: m,
        bagian: 1,
        materiTersimpan: 0,
      );
      expect(ruang.kalimat, MaskotStrings.sampaiBagian(2, m.judul));
      expect(tujuan(ruang), [JenisTujuan.bacaMateri]);
      expect(pintasanRuangMateri(materiTersimpan: 0).aksi, isEmpty);

      final kembar = [
        for (final (i, x) in DummyData.semuaMateri.take(2).indexed)
          Materi(
            id: 'k$i',
            judul: x.judul,
            mataKuliah: 'Kembar',
            prodi: x.prodi,
            format: x.format,
            halaman: x.halaman,
            cover: x.cover,
            bagian: x.bagian,
            ringkasan: x.ringkasan,
          ),
      ];
      String? untuk(Set<String> selesai) =>
          materiUntuk('Kembar', kembar, selesai: selesai.contains);
      expect(untuk(const {}), 'k0');
      expect(untuk(const {'k0'}), 'k1');
      expect(untuk(const {'k0', 'k1'}), 'k0');
      expect(materiUntuk('Tidak ada', kembar, selesai: (_) => false), isNull);
    });

    test('form: kalimat menurut banyaknya; tanggal & jam = satu jadwal; hanya '
        'tepat satu isian yang disapa sendiri', () {
      PintasanMaskot form(Set<IsianSirkel> kurang) =>
          pintasanBuatSirkel(kurang, pembukaan: '7');
      final dua = form({
        IsianSirkel.lokasi,
        IsianSirkel.tanggal,
        IsianSirkel.jam,
      });
      expect(dua.kalimat, 'Tinggal lokasi dan jadwal');
      expect([for (final a in dua.aksi) a.label], ['Isi lokasi', 'Isi jadwal']);
      expect(dua.sapaan, isNull);
      expect(
        form({IsianSirkel.jam, IsianSirkel.judul, IsianSirkel.lokasi}).kalimat,
        'Tinggal judul, lokasi, dan jam mulai',
      );
      expect(form({IsianSirkel.jam}).kalimat, 'Tinggal jam mulai');
      expect(form({IsianSirkel.jam}).sapaan, 'form-7');
      expect(form({IsianSirkel.tanggal, IsianSirkel.jam}).sapaan, isNull);
      final semua = form(IsianSirkel.values.toSet());
      expect(semua.kalimat, MaskotStrings.masihKosong(5));
      expect(semua.aksi, hasLength(PintasanMaskot.maksAksi));
      expect(form(const {}).kalimat, MaskotStrings.formLengkap);
      expect(form(const {}).aksi, isEmpty);
      expect(
        pintasanPengajuan({IsianPengajuan.hari}).aksi.single.tujuan,
        const TujuanPintasan(JenisTujuan.isian, 'hari'),
      );
    });

    test('Profil: lencana terdekat yang sudah dimulai; semua didapat → '
        'sapaan', () {
      List<ProgresLencana> lencana({int diikuti = 3, int simpan = 0}) =>
          hitungProgresLencana(
            sirkelDiikuti: diikuti,
            jamBelajar: 0,
            materiTersimpan: simpan,
            sirkelTersimpan: 0,
            mentor: false,
          );
      final p = pintasanProfil(lencana(), StatusMentor.peserta);
      expect(
        p.kalimat,
        MaskotStrings.menujuLencana(1, ProfilStrings.lencanaAnggotaAktif),
      );
      expect(
        p.aksi.single.tujuan,
        const TujuanPintasan(JenisTujuan.lencana, IdLencana.anggotaAktif),
      );
      // Belum ada yang dimulai: tidak ada "Tinggal 1 lagi".
      final baru = pintasanProfil(lencana(diikuti: 0), StatusMentor.peserta);
      expect(baru.kalimat, MaskotStrings.profil);
      expect(baru.aksi, isEmpty);
    });

    test('sesi segera: paling lama 60 menit lagi, dan tidak bila sudah '
        'terlihat di layarnya', () {
      PintasanMaskot? segera(Duration lagi, {bool tampil = false}) =>
          pintasanSesiSegera(
            [Sesi(sirkelId: 'x1', waktu: sekarang.add(lagi))],
            sekarang: sekarang,
            cariSirkel: (id) => sirkelE14(id: id),
            sudahTampil: (_) => tampil,
          );
      final p = segera(const Duration(minutes: 19, seconds: 30))!;
      expect(p.kalimat, MaskotStrings.sesiSegera('Normalisasi', 20));
      expect(p.sapaan, 'sesi-x1');
      expect(segera(const Duration(minutes: 60)), isNotNull);
      expect(segera(const Duration(minutes: 61)), isNull);
      expect(segera(Duration.zero), isNull);
      expect(segera(const Duration(minutes: 5), tampil: true), isNull);
    });

    testWidgets('semua layar: paling banyak tiga aksi, kalimat tanpa titik & '
        'tanpa angka 0, dan setiap aksinya sampai ke tujuannya', (
      tester,
    ) async {
      DummyData.aturSirkelDisimpan(['s4']);
      DummyData.aturMateriDisimpan([DummyData.semuaMateri.first.id]);
      bacaSampai(DummyData.semuaMateri.first.id, 1);
      final layar = <Widget Function()>[
        for (final tab in const [
          MainShell.tabBeranda,
          MainShell.tabJelajah,
          MainShell.tabMateri,
          MainShell.tabProfil,
        ])
          () => MainShell(initialIndex: tab),
        () => const DetailSirkelScreen(sirkelId: 's7'),
        () => const DetailSirkelScreen(sirkelId: 's1'),
        () => DetailMateriScreen(materiId: DummyData.semuaMateri.first.id),
        () => PembacaMateriScreen(materi: DummyData.semuaMateri.first),
      ];
      final jenis = <JenisTujuan>{};
      for (final (i, bangun) in layar.indexed) {
        for (var ke = 0; ke < PintasanMaskot.maksAksi; ke++) {
          await pasangE14(tester, bangun());
          final sumber = sumberE14(tester);
          final p = sumber.hitung();
          final alasan = 'layar $i, aksi $ke: ${p.kalimat}';
          expect(
            p.aksi.length,
            lessThanOrEqualTo(PintasanMaskot.maksAksi),
            reason: alasan,
          );
          expect(p.kalimat, isNot(endsWith('.')), reason: alasan);
          expect(p.kalimat, isNot(matches(r'(^|\s)0\s')), reason: alasan);
          if (ke >= p.aksi.length) break;
          final t = p.aksi[ke].tujuan;
          jenis.add(t.jenis);
          sumber.jalankan(t);
          await tester.pumpAndSettle();
          final shell = MainShell.terpasang?.indexAktif;
          final sampai = switch (t.jenis) {
            JenisTujuan.notifikasi =>
              find.byType(NotifikasiScreen).evaluate().isNotEmpty,
            JenisTujuan.simpananSirkel || JenisTujuan.simpananMateri =>
              find.byType(SimpananScreen).evaluate().isNotEmpty,
            JenisTujuan.bacaMateri =>
              find.byType(PembacaMateriScreen).evaluate().isNotEmpty,
            JenisTujuan.detailMateri =>
              find.byType(DetailMateriScreen).evaluate().isNotEmpty,
            JenisTujuan.detailSirkel =>
              find
                  .text(DummyData.cariSirkel(t.id!)!.judul)
                  .evaluate()
                  .isNotEmpty,
            JenisTujuan.lencana =>
              tabAksiLencana(t.id!) == null || shell == tabAksiLencana(t.id!),
            // Tanpa MainShell di bawahnya, halamannya diganti tab Jelajah.
            _ => shell == MainShell.tabJelajah,
          };
          expect(sampai, isTrue, reason: '$alasan, $t');
          expect(tester.takeException(), isNull, reason: alasan);
        }
      }
      expect(
        jenis,
        containsAll([
          JenisTujuan.notifikasi,
          JenisTujuan.sirkelKrs,
          JenisTujuan.simpananSirkel,
          JenisTujuan.simpananMateri,
          JenisTujuan.bacaMateri,
          JenisTujuan.detailSirkel,
          JenisTujuan.detailMateri,
        ]),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('Jelajah: Tampilkan = KRS saya + ada kursi; Atur ulang filter '
        'hanya saat ada filter; dari Beranda chip KRS sudah menyala', (
      tester,
    ) async {
      await pasangE14(tester, const MainShell());
      FilterChip krs() => tester.widget<FilterChip>(
        find.widgetWithText(FilterChip, JelajahStrings.chipKrs),
      );
      sumberE14(tester).jalankan(const TujuanPintasan(JenisTujuan.sirkelKrs));
      await tester.pumpAndSettle();
      expect(krs().selected, isTrue);

      await pasangE14(tester, const JelajahScreen());
      expect(krs().selected, isFalse);
      final sumber = sumberE14(tester);
      List<JenisTujuan> aksi() => tujuan(sumber.hitung());
      expect(aksi(), contains(JenisTujuan.tampilkanMuat));
      expect(aksi(), isNot(contains(JenisTujuan.aturUlangFilter)));

      sumber.jalankan(const TujuanPintasan(JenisTujuan.tampilkanMuat));
      await tester.pumpAndSettle();
      expect(krs().selected, isTrue);
      final daftarKrs = DummyData.mataKuliahKrs;
      final tampil = tester.widgetList<SirkelCard>(find.byType(SirkelCard));
      expect(tampil, isNotEmpty);
      for (final kartu in tampil) {
        expect(daftarKrs, contains(kartu.sirkel.mataKuliah));
        expect(kartu.sirkel.penuh, isFalse);
      }
      expect(aksi(), isNot(contains(JenisTujuan.tampilkanMuat)));
      expect(aksi(), contains(JenisTujuan.aturUlangFilter));

      sumber.jalankan(const TujuanPintasan(JenisTujuan.aturUlangFilter));
      await tester.pumpAndSettle();
      expect(krs().selected, isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('Buat sirkel & Pengajuan mentor: aksinya menggulir ke isian '
        'yang belum', (tester) async {
      _jadikanMentor();
      await pasangE14(tester, const BuatSirkelScreen());
      final sumber = sumberE14(tester);
      expect(sumber.hitung().kalimat, MaskotStrings.masihKosong(5));
      for (final (isian, label) in const [
        (IsianSirkel.tanggal, BuatSirkelStrings.tanggal),
        (IsianSirkel.deskripsi, BuatSirkelStrings.deskripsi),
      ]) {
        sumber.jalankan(TujuanPintasan(JenisTujuan.isian, isian.name));
        await tester.pumpAndSettle();
        final letak = tester.getCenter(find.text(label).first).dy;
        expect(letak, inExclusiveRange(80, 420), reason: label);
      }
      await tester.enterText(
        find.widgetWithText(AppTextField, BuatSirkelStrings.judulSirkel),
        'Latihan',
      );
      await tester.pumpAndSettle();
      expect(sumber.hitung().kalimat, MaskotStrings.masihKosong(4));

      masukSebagaiKakakTingkat();
      await pasangE14(tester, const PengajuanMentorScreen());
      final pengajuan = sumberE14(tester);
      expect(pengajuan.hitung().kalimat, MaskotStrings.masihKosong(4));
      pengajuan.jalankan(
        TujuanPintasan(JenisTujuan.isian, IsianPengajuan.transkrip.name),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.text(ProfilStrings.unggahTranskrip)).dy,
        inExclusiveRange(80, 640),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });

  group('Iterasi 9 (9-E19): kumpulan fakta maskot', () {
    test('24 fakta unik; ringkasnya paling banyak 45 huruf tanpa titik, '
        'lengkapnya kalimat utuh', () {
      const semua = FaktaMaskot.semua;
      expect(semua, hasLength(24));
      expect({for (final f in semua) f.ringkas}, hasLength(24));
      expect({for (final f in semua) f.lengkap}, hasLength(24));
      for (final f in semua) {
        expect(
          f.ringkas.length,
          inInclusiveRange(1, FaktaMaskot.maksRingkas),
          reason: f.ringkas,
        );
        expect(f.ringkas, isNot(endsWith('.')));
        expect(f.lengkap, endsWith('.'), reason: f.ringkas);
        expect(f.lengkap.length, greaterThan(f.ringkas.length));
        for (final teks in [f.ringkas, f.lengkap]) {
          expect(teks, isNot(contains('  ')), reason: teks);
          expect(teks.trim(), teks);
        }
      }
    });

    test('kocokan: semuanya tampil sekali sebelum dikocok lagi, dan yang '
        'terakhir tidak langsung muncul lagi', () {
      final jumlah = FaktaMaskot.semua.length;
      for (var benih = 0; benih < 200; benih++) {
        final kocokan = KocokanFakta(math.Random(benih));
        final urutan = [for (var i = 0; i < jumlah * 4; i++) kocokan.ambil()];
        for (var putaran = 0; putaran < 4; putaran++) {
          expect(
            urutan.skip(putaran * jumlah).take(jumlah).toSet(),
            hasLength(jumlah),
            reason: '$benih, $putaran',
          );
        }
        for (var i = 1; i < urutan.length; i++) {
          expect(urutan[i], isNot(urutan[i - 1]), reason: '$benih, $i');
        }
      }
      // Benih yang sama, urutan yang sama; benih lain, urutan lain.
      List<FaktaMaskot> urut(int benih) {
        final kocokan = KocokanFakta(math.Random(benih));
        return [for (var i = 0; i < jumlah; i++) kocokan.ambil()];
      }

      expect(urut(1), urut(1));
      expect(urut(1), isNot(urut(2)));
    });
  });

  group(
    'Iterasi 9 (9-E20): bagian materi dicentang hanya bila sudah dibuka',
    () {
      /// m1 (4 bagian) di Detail materi, 360×800, dengan route Pembaca.
      Future<MateriProvider> pasangDetailE20(WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              home: const DetailMateriScreen(materiId: 'm1'),
              routes: {
                AppRoutes.pembacaMateri:
                    AppRoutes.routes[AppRoutes.pembacaMateri]!,
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        return tester
            .element(find.byType(DetailMateriScreen))
            .read<MateriProvider>();
      }

      Materi m1() => DummyData.cariMateri('m1')!;

      /// Membuka bagian ke-[i] (mulai 0) dari daftar isi.
      Future<void> bukaBagianE20(WidgetTester tester, int i) async {
        final baris = find.text(m1().bagian[i].judul);
        await Scrollable.ensureVisible(tester.element(baris), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(baris);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Bagian ${i + 1} dari ${m1().jumlahBagian}'),
          findsOneWidget,
        );
      }

      Future<void> ketukE20(WidgetTester tester, String label) async {
        await tester.tap(find.widgetWithText(FilledButton, label));
        await tester.pumpAndSettle();
      }

      test('progres = kumpulan bagian; urutan acak, berulang, dan di luar '
          'rentang', () {
        final p = MateriProvider();
        final jumlah = m1().jumlahBagian;
        expect(jumlah, 4);
        var berubah = 0;
        p.addListener(() => berubah++);

        p.tandaiDibaca('m1', 2);
        expect(p.bagianDibaca('m1'), {2});
        expect(p.rasioBaca('m1'), 1 / 4);
        expect(p.bagianBelumDibaca('m1'), [0, 1, 3]);
        expect(berubah, 1);
        p
          ..tandaiDibaca('m1', 2)
          ..tandaiDibaca('m1', -1)
          ..tandaiDibaca('m1', jumlah)
          ..tandaiDibaca('tidak-ada', 0);
        expect(berubah, 1);
        expect(p.selesaiDibaca('m1'), isFalse);

        p
          ..tandaiDibaca('m1', 0)
          ..tandaiDibaca('m1', 3);
        // Bagian terakhir sudah dibaca, tetapi satu masih terlewat.
        expect(p.selesaiDibaca('m1'), isFalse);
        p.tandaiDibaca('m1', 1);
        expect(p.selesaiDibaca('m1'), isTrue);
        expect(p.rasioBaca('m1'), 1);
        expect(p.bagianBelumDibaca('m1'), isEmpty);
      });

      test('Lanjut baca: bagian terakhir dibuka bila belum dibaca, selain itu '
          'berikutnya, berputar ke awal', () {
        final p = MateriProvider();
        expect(p.bagianLanjut('m1'), 0);
        p.catatBagian('m1', 2);
        expect(p.bagianLanjut('m1'), 2);
        p.tandaiDibaca('m1', 2);
        expect(p.bagianLanjut('m1'), 3);
        p.tandaiDibaca('m1', 3);
        expect(p.bagianLanjut('m1'), 0);
        p.tandaiDibaca('m1', 0);
        expect(p.bagianLanjut('m1'), 1);
        p.tandaiDibaca('m1', 1);
        expect(p.bagianLanjut('m1'), 0);
      });

      test('sisa menit hanya dari bagian yang belum dibaca', () {
        final m = m1();
        final semua = [for (var i = 0; i < m.jumlahBagian; i++) i];
        expect(menitSisaBaca(m, semua), m.menitBaca);
        final tanpaTengah = menitSisaBaca(m, const [0, 3]);
        expect(tanpaTengah, lessThanOrEqualTo(m.menitBaca));
        expect(tanpaTengah, greaterThanOrEqualTo(menitSisaBaca(m, const [3])));
        expect(
          pintasanBacaan(
            m,
            bagian: 3,
            belumDibaca: const [0, 3],
            dibuka: true,
            selesai: false,
            adaSirkel: false,
          ).kalimat,
          MaskotStrings.sisaBaca(4, 4, tanpaTengah),
        );
      });

      testWidgets('buka nomor 3 lalu keluar: hanya nomor 3 tercentang, cincin '
          '1/4, Lanjut baca ke bagian 4', (tester) async {
        final p = await pasangDetailE20(tester);
        await bukaBagianE20(tester, 2);
        // Selama masih terbuka belum dihitung dibaca.
        expect(p.bagianDibaca('m1'), isEmpty);
        await tester.pageBack();
        await tester.pumpAndSettle();

        expect(p.bagianDibaca('m1'), {2});
        expect(find.byIcon(Icons.check), findsOneWidget);
        expect(find.text(MateriStrings.bagianDibaca(1, 4)), findsOneWidget);
        final centang = tester.getCenter(find.byIcon(Icons.check)).dy;
        final baris = tester.getRect(
          find
              .ancestor(
                of: find.text(m1().bagian[2].judul),
                matching: find.byType(InkWell),
              )
              .first,
        );
        expect(centang, inInclusiveRange(baris.top, baris.bottom));
        expect(find.text(MateriStrings.lanjutBaca(4)), findsOneWidget);
      });

      testWidgets('keluar di tengah: yang ditinggalkan dan yang sedang dibuka '
          'dihitung, yang belum dibuka tidak', (tester) async {
        final p = await pasangDetailE20(tester);
        await bukaBagianE20(tester, 1);
        await ketukE20(tester, MateriStrings.berikutnya);
        expect(p.bagianDibaca('m1'), {1});
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(p.bagianDibaca('m1'), {1, 2});
        expect(find.byIcon(Icons.check), findsNWidgets(2));
      });

      testWidgets('melompat lewat thumbnail: bagian yang hanya terlewati saat '
          'halamannya bergeser tidak dicatat', (tester) async {
        final p = await pasangDetailE20(tester);
        await bukaBagianE20(tester, 0);
        tester.widget<CarouselView>(find.byType(CarouselView)).onTap!(2);
        await tester.pumpAndSettle();
        expect(find.textContaining('Bagian 3 dari 4'), findsOneWidget);
        expect(p.bagianDibaca('m1'), {0});
        expect(p.bagianTerakhir('m1'), 2);
      });

      testWidgets('digeser dengan jari: bagian yang ditinggalkan dicatat', (
        tester,
      ) async {
        final p = await pasangDetailE20(tester);
        await bukaBagianE20(tester, 0);
        await tester.fling(find.byType(PageView), const Offset(-300, 0), 1200);
        await tester.pumpAndSettle();
        expect(find.textContaining('Bagian 2 dari 4'), findsOneWidget);
        expect(p.bagianDibaca('m1'), {0});
      });

      testWidgets(
        'bagian terakhir dengan yang terlewat: "Baca yang terlewat" → '
        'bagian 1; yang terakhir belum dibaca → "Selesai" + sheet tuntas',
        (tester) async {
          final p = await pasangDetailE20(tester);
          await bukaBagianE20(tester, 3);
          expect(find.text(MateriStrings.selesai), findsNothing);
          await ketukE20(tester, MateriStrings.bacaTerlewat);
          expect(find.textContaining('Bagian 1 dari 4'), findsOneWidget);
          expect(p.bagianDibaca('m1'), {3});

          await ketukE20(tester, MateriStrings.berikutnya);
          expect(find.text(MateriStrings.berikutnya), findsOneWidget);
          await ketukE20(tester, MateriStrings.berikutnya);
          // Bagian 3 satu-satunya yang belum dibaca, walau bukan yang terakhir.
          expect(p.bagianBelumDibaca('m1'), [2]);
          expect(find.byType(MateriTuntasSheet), findsNothing);
          await ketukE20(tester, MateriStrings.selesai);
          expect(p.selesaiDibaca('m1'), isTrue);
          expect(find.byType(MateriTuntasSheet), findsOneWidget);
        },
      );

      testWidgets(
        'materi tuntas: semua tercentang; dibuka lagi & ditutup tidak '
        'mengurangi apa pun',
        (tester) async {
          DummyData.tandaiMateriSelesai('m1');
          final p = await pasangDetailE20(tester);
          expect(p.bagianDibaca('m1'), {0, 1, 2, 3});
          expect(find.byIcon(Icons.check), findsNWidgets(4));
          expect(find.text(MateriStrings.bagianDibaca(4, 4)), findsOneWidget);

          await tester.tap(find.text(MateriStrings.bacaLagi));
          await tester.pumpAndSettle();
          expect(find.textContaining('Bagian 1 dari 4'), findsOneWidget);
          await ketukE20(tester, MateriStrings.berikutnya);
          await tester.pageBack();
          await tester.pumpAndSettle();
          expect(p.bagianDibaca('m1'), {0, 1, 2, 3});
          expect(p.selesaiDibaca('m1'), isTrue);
          expect(find.byIcon(Icons.check), findsNWidgets(4));
        },
      );

      testWidgets('bar kartu materi & kartu Lanjut baca memakai progres yang '
          'sama', (tester) async {
        DummyData.tandaiBagianDibaca('m1', 1);
        DummyData.tandaiBagianDibaca('m1', 3);
        DummyData.catatBagianMateri('m1', 3);
        await tester.pumpWidget(
          pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              home: Scaffold(
                body: Column(
                  children: [
                    SizedBox(
                      width: 170,
                      height: MateriCard.tinggiSampul + MateriCard.tinggiIsi,
                      child: MateriCard(materi: m1()),
                    ),
                    LanjutBacaCard(
                      materi: m1(),
                      rasio: MateriProvider().rasioBaca('m1'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          [
            for (final b in tester.widgetList<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            ))
              b.value,
          ],
          [0.5, 0.5],
        );
      });
    },
  );

  group('Iterasi 9 (9-E21): jadwal sirkel sampai enam minggu ke depan', () {
    final acuan = DateTime(2026, 12, 24, 9, 15);
    final awal = DateTime(2026, 12, 24);

    /// Sirkel generator yang mendatang menurut [data] di sekitar [hariIni].
    List<Sirkel> generatorE21(List<Sirkel> data, DateTime hariIni) => [
      for (final s in data)
        if (s.id.startsWith('g-') && s.waktuMulai.isAfter(hariIni)) s,
    ];

    int hariKe(Sirkel s, DateTime hariIni) => DateTime.utc(
      s.waktuMulai.year,
      s.waktuMulai.month,
      s.waktuMulai.day,
    ).difference(DateTime.utc(hariIni.year, hariIni.month, hariIni.day)).inDays;

    bool tumpang(Sirkel a, Sirkel b) =>
        a.waktuMulai.isBefore(b.waktuSelesai) &&
        b.waktuMulai.isBefore(a.waktuSelesai);

    test('tersebar 1–42 hari, menit 00/30, 08.00–20.00; setiap minggu berisi '
        'dan awalnya lebih rapat', () {
      final daftar = generatorE21(SirkelData.buat(acuan), awal);
      final hari = [for (final s in daftar) hariKe(s, awal)];
      expect(hari.every((h) => h >= 1 && h <= 42), isTrue);
      for (final s in daftar) {
        final menit = s.waktuMulai.hour * 60 + s.waktuMulai.minute;
        expect(menit, inInclusiveRange(8 * 60, 20 * 60), reason: s.id);
        expect(menit % 30, 0, reason: s.id);
        expect(
          s.waktuMulai.isBefore(DateTime(2027, 2, 5)),
          isTrue,
          reason: s.id,
        );
      }
      final minggu = [
        for (var m = 0; m < 6; m++) hari.where((h) => (h - 1) ~/ 7 == m).length,
      ];
      expect(minggu.every((n) => n > 0), isTrue, reason: '$minggu');
      expect((minggu[0] + minggu[1]) * 3, greaterThanOrEqualTo(hari.length));
      expect(minggu[0], greaterThan(minggu[5]));
      // Sampai ujungnya: ada yang di minggu terakhir Januari / awal Februari.
      expect(hari.any((h) => h > 39), isTrue);
      // Setiap hari di dua minggu pertama ada isinya.
      expect({
        for (final h in hari)
          if (h <= 14) h,
      }, hasLength(14));
    });

    test('setiap prodi punya sirkel mendatang yang masih ada kursinya dalam 7 '
        'hari pertama', () {
      final daftar = generatorE21(SirkelData.buat(acuan), awal);
      for (final prodi in KurikulumData.daftarProdi) {
        expect(
          daftar.any(
            (s) => s.mentor.prodi == prodi && !s.penuh && hariKe(s, awal) <= 7,
          ),
          isTrue,
          reason: prodi,
        );
      }
    });

    test('tidak berpola: selisih hari & jam antarsirkel berurutan beragam', () {
      final daftar = generatorE21(SirkelData.buat(acuan), awal);
      final selisih = <(int, int)>{
        for (var i = 1; i < daftar.length; i++)
          (
            hariKe(daftar[i], awal) - hariKe(daftar[i - 1], awal),
            daftar[i].waktuMulai.hour - daftar[i - 1].waktuMulai.hour,
          ),
      };
      expect(selisih.length, greaterThan(daftar.length ~/ 2));
    });

    test('60 waktu acuan: jadwal relatifnya sama, tidak ada mentor atau akun '
        'yang bertabrakan, dan s7 tetap bentrok dengan s1', () {
      List<(String, int, int, int)>? pertama;
      for (var i = 0; i < 60; i++) {
        final kini = DateTime(2026, 12, 24 + i * 11, i % 24, i);
        final data = SirkelData.buat(kini);
        final relatif = [
          for (final s in data)
            (s.id, hariKe(s, kini), s.waktuMulai.hour, s.waktuMulai.minute),
        ];
        pertama ??= relatif;
        expect(relatif, pertama, reason: '$kini');

        for (final akun in AkunData.semuaPengguna) {
          final sesi = [
            for (final s in data)
              if (s.mentor.id == akun.id ||
                  s.anggota.any((a) => a.id == akun.id))
                s,
          ];
          for (var a = 0; a < sesi.length; a++) {
            for (var b = a + 1; b < sesi.length; b++) {
              expect(
                tumpang(sesi[a], sesi[b]),
                isFalse,
                reason: '$kini ${akun.nama}: ${sesi[a].id} & ${sesi[b].id}',
              );
            }
          }
        }
        Sirkel cari(String id) => data.firstWhere((s) => s.id == id);
        expect(tumpang(cari('s7'), cari('s1')), isTrue, reason: '$kini');
      }
    });

    test(
      'yang tidak berubah: s1–s8, r1, r2, k1, sirkel selesai, dan jumlahnya',
      () {
        final data = SirkelData.buat(acuan);
        (int, int, int) letak(String id) {
          final s = data.firstWhere((s) => s.id == id);
          return (hariKe(s, awal), s.waktuMulai.hour, s.waktuMulai.minute);
        }

        expect(
          {
            for (final s in data)
              if (!s.id.startsWith('g-')) s.id: letak(s.id),
          },
          {
            's1': (2, 19, 0),
            's2': (4, 10, 0),
            's3': (1, 16, 0),
            's4': (5, 20, 0),
            's5': (3, 18, 30),
            's6': (6, 15, 0),
            's7': (2, 19, 30),
            SirkelData.idSelesaiNadia: (-2, 13, 0),
            'r1': (3, 13, 0),
            'r2': (5, 10, 0),
            SirkelData.idKursiBanyak: (10, 10, 0),
          },
        );
        final generator = [
          for (final s in data)
            if (s.id.startsWith('g-')) s,
        ];
        expect(generator, hasLength(SirkelData.aturanGenerator.length));
        final selesai = [
          for (final s in generator)
            if (s.waktuMulai.isBefore(awal)) s,
        ];
        expect(selesai, hasLength(KurikulumData.daftarProdi.length));
        for (final s in selesai) {
          expect(hariKe(s, awal), inInclusiveRange(-3, -1), reason: s.id);
          expect(s.waktuMulai.hour, 10, reason: s.id);
        }
      },
    );

    test('saringan "Minggu ini" berisi di setiap hari selain Minggu', () {
      for (var i = 0; i < 7; i++) {
        final kini = DateTime(2026, 12, 24 + i, 9);
        if (kini.weekday == DateTime.sunday) continue;
        final data = SirkelData.buat(kini);
        final hasil = [
          for (final s in data)
            if (s.waktuMulai.isAfter(kini) &&
                const FilterSirkel(waktu: WaktuCepat.mingguIni)
                    .cocok(s, hariIni: kini))
              s,
        ];
        expect(hasil, isNotEmpty, reason: '$kini');
      }
    });
  });

  // 9-E4 (A1): grup font besar setelah grup 7.1b (keduanya memuat font
  // aplikasi; font berlaku untuk test sesudahnya dalam isolate yang sama).
  group('Iterasi 9 (9-E4): font besar', () {
    testWidgets('Notifikasi: latar geser "Tandai sudah dibaca" muat di 360 px, '
        'skala 1,3; di ruang sempit teksnya terpotong, ikonnya utuh', (
      tester,
    ) async {
      await _muatFontAplikasiE(tester);
      _aturLayarUji(tester, const Size(360, 800));
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = _skalaFontBesarE;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
            home: const Scaffold(),
          ),
        ),
      );
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .pushNamed(AppRoutes.notifikasi);
      await tester.pumpAndSettle();

      final item = find
          .byWidgetPredicate(
            (w) =>
                w is Dismissible && w.direction == DismissDirection.startToEnd,
          )
          .first;
      final jari = await tester.startGesture(tester.getCenter(item));
      await jari.moveBy(const Offset(40, 0));
      await jari.moveBy(const Offset(60, 0));
      await tester.pump();
      expect(tester.takeException(), isNull);
      final teks = find.text(NotifikasiStrings.geserDibaca);
      bool terpotong() =>
          tester.renderObject<RenderParagraph>(teks).didExceedMaxLines;
      expect(teks, findsOneWidget);
      expect(terpotong(), isFalse);
      final latar = tester.widget<Dismissible>(item).background!;
      await jari.up();
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Material(
            child: Center(
              child: SizedBox(width: 160, height: 72, child: latar),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(terpotong(), isTrue);
      expect(tester.getSize(find.byIcon(Icons.done_all)).width, 24);
    });

    // 9-E18: "membimbing" lebih lebar daripada ubinnya di 360 px; "memandu" muat,
    // dan mengecil sedikit di huruf besar.
    test('ubin & kolom angka mentor berlabel "Jam memandu"; kalimat lain tetap '
        '"Jam membimbing"', () {
      expect(SirkelStrings.jamMembimbing, 'Jam memandu');
      expect(ProfilStrings.statJamMembimbing, 'Jam memandu');
      for (final kalimat in const [
        ProfilStrings.catatanSertifikat,
        ProfilStrings.manfaatJam,
      ]) {
        expect(kalimat, startsWith('Jam membimbing'));
      }
    });

    testWidgets(
      'profil mentor 360 px, skala 1,0 & 1,3: label ketiga ubin utuh, '
      'tidak terpotong di tengah kata',
      (tester) async {
        await _muatFontAplikasiE(tester);
        _aturLayarUji(tester, const Size(360, 800));
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        for (final skala in const [1.0, _skalaFontBesarE]) {
          tester.platformDispatcher.textScaleFactorTestValue = skala;
          await tester.pumpWidget(
            KeyedSubtree(
              key: UniqueKey(),
              child: pasangDenganProvider(
                MaterialApp(
                  theme: AppTheme.light(),
                  home: const Scaffold(body: Text('asal')),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          showProfilMentorSheet(
            tester.element(find.text('asal')),
            DummyData.cariSirkel('s1')!.mentor,
          );
          await tester.pumpAndSettle();
          final ubin = find.byType(UbinStat);
          expect(ubin, findsNWidgets(3));
          for (var i = 0; i < 3; i++) {
            final label = tester.widget<UbinStat>(ubin.at(i)).label;
            final alasan = '$label, skala $skala';
            final teks = find.descendant(
              of: ubin.at(i),
              matching: find.text(label),
            );
            final paragraf = tester.renderObject<RenderParagraph>(teks);
            expect(paragraf.didExceedMaxLines, isFalse, reason: alasan);
            // Setiap kata berada di satu baris.
            var awal = 0;
            for (final kata in label.split(' ')) {
              expect(
                paragraf.getBoxesForSelection(
                  TextSelection(
                    baseOffset: awal,
                    extentOffset: awal + kata.length,
                  ),
                ),
                hasLength(1),
                reason: '$alasan: $kata',
              );
              awal += kata.length + 1;
            }
            final kotak = tester.getRect(teks);
            final luar = tester.getRect(ubin.at(i));
            expect(kotak.left, greaterThanOrEqualTo(luar.left), reason: alasan);
            expect(
              kotak.right,
              lessThanOrEqualTo(luar.right - AppSizes.sm + 0.51),
              reason: alasan,
            );
            // Mengecil hanya bila perlu, dan tidak jauh.
            final kecil = tester
                .renderObject<RenderKataUtuh>(
                  find.ancestor(of: teks, matching: find.byType(KataUtuh)),
                )
                .skala;
            expect(kecil, inInclusiveRange(0.8, 1), reason: alasan);
            if (skala == 1) expect(kecil, 1, reason: alasan);
          }
          expect(tester.takeException(), isNull);
        }
      },
    );

    // 9-E13: diukur dengan font aplikasi, di HP tersempit.
    testWidgets('pesan maskot: inti setiap jenis kabar utuh di 360 px, skala '
        '1,0 & 1,3, dengan data terpanjang', (tester) async {
      await _muatFontAplikasiE(tester);
      _aturLayarUji(tester, const Size(360, 800));
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final skala in const [1.0, _skalaFontBesarE]) {
        tester.platformDispatcher.textScaleFactorTestValue = skala;
        final kunci = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          KeyedSubtree(
            key: UniqueKey(),
            child: pasangDenganProvider(
              MaterialApp(
                navigatorKey: kunci,
                theme: AppTheme.light(),
                builder: BannerKabar.builder(kunci),
                home: const Scaffold(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final notifikasi = kunci.currentContext!.read<NotifikasiProvider>();
        for (final (jenis, pesan) in _semuaPesanE13()) {
          final alasan = '${pesan.inti}, skala $skala';
          notifikasi.tambah(teks: 'Teks panjang.', pesan: pesan, jenis: jenis);
          await tester.pumpAndSettle();
          final kartu = tester.getRect(find.byKey(BannerKabar.kunciKartu));
          final inti = find.text(pesan.inti);
          expect(inti, findsOneWidget, reason: alasan);
          expect(
            tester.renderObject<RenderParagraph>(inti).didExceedMaxLines,
            isFalse,
            reason: alasan,
          );
          final kotak = tester.getRect(inti);
          expect(kotak.left, greaterThan(kartu.left), reason: alasan);
          expect(kotak.right, lessThan(kartu.right), reason: alasan);
          // Tidak dikecilkan di skala 1,0; paling banyak 10% di skala 1,3.
          expect(
            kotak.width / tester.getSize(inti).width,
            greaterThanOrEqualTo(skala == 1 ? 0.999 : 0.9),
            reason: alasan,
          );
          expect(find.text(pesan.tentang), findsOneWidget, reason: alasan);
          expect(tester.takeException(), isNull, reason: alasan);
          await tester.pump(BannerKabar.lamaTampil);
          await tester.pumpAndSettle();
          expect(find.byKey(BannerKabar.kunciKartu), findsNothing);
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('9-E19: ke-24 fakta utuh di kapsul (dua baris) & kartunya, di '
        '360 px, skala 1,0 & 1,3', (tester) async {
      await _muatFontAplikasiE(tester);
      _aturLayarUji(tester, const Size(360, 800));
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      JadwalFakta.diizinkan = true;
      addTearDown(() => JadwalFakta.diizinkan = false);
      final sapaan = find.byKey(BannerKabar.kunciSapaan);
      Finder diSapaan(String teks) =>
          find.descendant(of: sapaan, matching: find.text(teks));
      for (final skala in const [1.0, _skalaFontBesarE]) {
        tester.platformDispatcher.textScaleFactorTestValue = skala;
        final kunci = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          KeyedSubtree(
            key: UniqueKey(),
            child: pasangDenganProvider(
              MaterialApp(
                navigatorKey: kunci,
                theme: AppTheme.light(),
                builder: BannerKabar.builder(kunci),
                onGenerateRoute: (_) => MaterialPageRoute<void>(
                  settings: const RouteSettings(name: AppRoutes.home),
                  builder: (_) => const Scaffold(
                    body: SafeArea(
                      child: Align(
                        alignment: Alignment.topRight,
                        child: RumahMaskot(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump(AppMotion.jedaFaktaPertama);
        await tester.pumpAndSettle();
        await tester.tap(sapaan);
        await tester.pumpAndSettle();
        final terlihat = <String>{};
        for (var i = 0; i < FaktaMaskot.semua.length; i++) {
          final fakta = FaktaMaskot.semua.singleWhere(
            (f) => diSapaan(f.ringkas).evaluate().isNotEmpty,
          );
          final alasan = '${fakta.ringkas}, skala $skala';
          expect(terlihat.add(fakta.ringkas), isTrue, reason: alasan);
          final kartu = tester.getRect(sapaan);
          for (final teks in [fakta.ringkas, fakta.lengkap]) {
            final isi = diSapaan(teks);
            expect(isi, findsOneWidget, reason: alasan);
            expect(
              tester.renderObject<RenderParagraph>(isi).didExceedMaxLines,
              isFalse,
              reason: alasan,
            );
            final kotak = tester.getRect(isi);
            expect(kartu.contains(kotak.topLeft), isTrue, reason: alasan);
            expect(kartu.contains(kotak.bottomRight), isTrue, reason: alasan);
          }
          expect(tester.takeException(), isNull, reason: alasan);
          await tester.tap(diSapaan(MaskotStrings.satuLagi));
          await tester.pumpAndSettle();
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    // 9-E12: "PPT · 4 me…" di HP berhuruf besar.
    testWidgets('MateriCard: info (waktu baca / jumlah halaman) selalu utuh '
        'satu baris', (tester) async {
      await _ujiFontBesarE(
        tester,
        'Info MateriCard',
        () => const Scaffold(body: RuangMateriScreen()),
        sebelum: () =>
            DummyData.tandaiMateriSelesai(DummyData.semuaMateri.first.id),
        siapkan: (tester) async {
          final info = RegExp(r'^\d+ (menit|halaman)$');
          final teks = find.descendant(
            of: find.byType(MateriCard),
            matching: find.byWidgetPredicate(
              (w) => w is Text && info.hasMatch(w.data ?? ''),
            ),
          );
          expect(teks, findsWidgets);
          for (final e in teks.evaluate()) {
            final paragraf = tester.renderObject<RenderParagraph>(
              find.byWidget(e.widget),
            );
            expect(paragraf.didExceedMaxLines, isFalse, reason: '${e.widget}');
          }
        },
      );
    });

    testWidgets('Ruang materi: chip Semua/KRS saya, DropdownMenu, MateriCard', (
      tester,
    ) async {
      await _ujiFontBesarE(
        tester,
        'Ruang materi',
        () => const Scaffold(body: RuangMateriScreen()),
        siapkan: _gulirSampaiUjungE,
      );
      await _ujiFontBesarE(
        tester,
        'Ruang materi KRS saya',
        () => const Scaffold(body: RuangMateriScreen()),
        siapkan: (tester) async {
          await tester.tap(
            find.widgetWithText(ChoiceChip, MateriStrings.krsSaya),
          );
          await tester.pumpAndSettle();
          await _gulirSampaiUjungE(tester);
        },
      );
    });

    testWidgets('Detail materi (baru & selesai) dan sheet Materi tuntas', (
      tester,
    ) async {
      await _ujiFontBesarE(
        tester,
        'Detail materi',
        () => const DetailMateriScreen(materiId: 'm1'),
        siapkan: _gulirSampaiUjungE,
      );
      await _ujiFontBesarE(
        tester,
        'Detail materi selesai',
        () => const DetailMateriScreen(materiId: 'm1'),
        sebelum: () => DummyData.tandaiMateriSelesai('m1'),
        siapkan: _gulirSampaiUjungE,
      );
      await _ujiFontBesarE(
        tester,
        'Materi tuntas',
        () => const DetailMateriScreen(materiId: 'm1'),
        siapkan: (tester) async {
          showMateriTuntasSheet(
            tester.element(find.byType(DetailMateriScreen)),
            materi: DummyData.cariMateri('m1')!,
            adaSirkel: true,
          );
          await tester.pumpAndSettle();
          expect(find.byType(MateriTuntasSheet), findsOneWidget);
          await _gulirSampaiUjungE(tester, terakhir: true);
        },
      );
    });

    testWidgets('Pembaca: kertas, thumbnail (tinggi ikut skala), bar aksi', (
      tester,
    ) async {
      final materi = DummyData.semuaMateri.firstWhere(
        (m) => m.jumlahBagian >= 3,
      );
      await _ujiFontBesarE(
        tester,
        'Pembaca ${materi.id}',
        () => PembacaMateriScreen(materi: materi),
        siapkan: _gulirSampaiUjungE,
      );
      await _ujiFontBesarE(
        tester,
        'Pembaca ${materi.id} bagian akhir',
        () => PembacaMateriScreen(
          materi: materi,
          bagianAwal: materi.jumlahBagian - 1,
        ),
        siapkan: (tester) async {
          // 9-E20: dua barisnya "Baca yang" dan "terlewat", utuh.
          final label = tester.renderObject<RenderParagraph>(
            find.text(MateriStrings.bacaTerlewat),
          );
          expect(label.didExceedMaxLines, isFalse);
          await _gulirSampaiUjungE(tester);
        },
      );
    });

    testWidgets('Buat sirkel: mode buat, pemilih sampul, mode ubah, kosong', (
      tester,
    ) async {
      await _ujiFontBesarE(
        tester,
        'Buat sirkel',
        () => const BuatSirkelScreen(),
        sebelum: _jadikanMentor,
        siapkan: _gulirSampaiUjungE,
      );
      await _ujiFontBesarE(
        tester,
        'Pemilih sampul',
        () => const BuatSirkelScreen(),
        sebelum: _jadikanMentor,
        siapkan: (tester) async {
          await Scrollable.ensureVisible(
            tester.element(find.byType(SirkelCard)),
            alignment: 0.5,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byType(SirkelCard));
          await tester.pumpAndSettle();
          expect(find.byType(BottomSheet), findsOneWidget);
          await _gulirSampaiUjungE(tester, terakhir: true);
        },
      );
      await _ujiFontBesarE(
        tester,
        'Ubah sirkel',
        () => const BuatSirkelScreen(sirkelId: 's1'),
        sebelum: () => DummyData.aktifkanAkunUntukTes(AkunData.raka.email),
        siapkan: (tester) async {
          expect(find.text(BuatSirkelStrings.simpanPerubahan), findsOneWidget);
          await _gulirSampaiUjungE(tester);
        },
      );
      await _ujiFontBesarE(
        tester,
        'Buat sirkel tanpa mata kuliah',
        () => const BuatSirkelScreen(),
        sebelum: _mentorTanpaMataKuliah,
        siapkan: (tester) async {
          expect(
            find.text(BuatSirkelStrings.tanpaMataKuliahJudul),
            findsOneWidget,
          );
        },
      );
    });
  });
}

/// 9-E13: pesan setiap jenis kabar dengan judul, mata kuliah, dan lencana
/// terpanjang yang ada di data.
List<(JenisNotifikasi, PesanSingkat)> _semuaPesanE13() {
  String terpanjang(Iterable<String> teks) =>
      teks.reduce((a, b) => b.length > a.length ? b : a);
  final judul = terpanjang(DummyData.semuaSirkel.map((s) => s.judul));
  final mk = terpanjang(DummyData.semuaSirkel.map((s) => s.mataKuliah));
  final materi = terpanjang(DummyData.semuaMateri.map((m) => m.judul));
  final sekarang = DateTime(2026, 12, 14, 9);
  // Lebih dari enam hari lagi: bentuk tanggal, yang paling panjang.
  final jauh = DateTime(2026, 12, 30, 20, 30);
  return [
    (JenisNotifikasi.mentor, PesanSingkat.mentorDisetujui(12)),
    (JenisNotifikasi.mentor, PesanSingkat.pengajuanDikirim(12)),
    (JenisNotifikasi.mentor, PesanSingkat.tambahanDikirim(12)),
    (JenisNotifikasi.mentor, PesanSingkat.tambahanDisetujui(mk)),
    (JenisNotifikasi.mentor, PesanSingkat.berhentiMemandu(mk)),
    (JenisNotifikasi.sesi, PesanSingkat.sesiSebentarLagi(60, judul)),
    (JenisNotifikasi.sesi, PesanSingkat.sesiMendatang(jauh, sekarang, judul)),
    (JenisNotifikasi.jadwal, PesanSingkat.jadwalBerubah(mk, jauh, sekarang)),
    (JenisNotifikasi.diterima, PesanSingkat.gabung(judul)),
    (JenisNotifikasi.diterima, PesanSingkat.diterima(judul)),
    (JenisNotifikasi.diterima, PesanSingkat.terbit(judul)),
    (JenisNotifikasi.jadwal, PesanSingkat.dibatalkan(judul)),
    (JenisNotifikasi.diterima, PesanSingkat.laporanDiterima(judul)),
    (
      JenisNotifikasi.lencana,
      const PesanSingkat.lencana(ProfilStrings.lencanaKolektorMateri),
    ),
    (JenisNotifikasi.materi, PesanSingkat.materiBaru(materi)),
  ];
}

/// 8-E2: SirkelProvider uji tanpa sirkel mendatang, untuk sheet Materi tuntas
/// saat mata kuliah materi belum punya sirkel ("Jelajahi sirkel").
class _SirkelTanpaMendatang extends SirkelProvider {
  @override
  List<Sirkel> mendatang([DateTime? sekarang]) => const [];
}

/// 9-E1: SirkelProvider uji yang validator bentroknya selalu lolos, agar
/// penolakan terbit datang dari penjaga lapisan data (DummyData.tambahSirkel).
class _SirkelValidatorLonggar extends SirkelProvider {
  @override
  Sirkel? cariBentrokJadwal(
    DateTime mulai,
    Duration durasi, {
    String? kecualiId,
  }) => null;
}

/// 9-E2: argumen HapticFeedback.vibrate untuk getar ringan & berhasil.
const _getarRingan = 'HapticFeedbackType.selectionClick';
const _getarBerhasil = 'HapticFeedbackType.mediumImpact';

/// 9-E2: mencatat panggilan HapticFeedback lewat kanal platform tiruan.
List<String> _catatGetar(WidgetTester tester) {
  final log = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (
    panggilan,
  ) async {
    if (panggilan.method == 'HapticFeedback.vibrate') {
      log.add('${panggilan.arguments}');
    }
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return log;
}
