import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sirkel_mobile/app.dart';
import 'package:sirkel_mobile/core/constants/app_assets.dart';
import 'package:sirkel_mobile/core/constants/app_motion.dart';
import 'package:sirkel_mobile/core/constants/app_sizes.dart';
import 'package:sirkel_mobile/core/constants/app_strings.dart';
import 'package:sirkel_mobile/core/theme/app_theme.dart';
import 'package:sirkel_mobile/core/theme/bahan_isi.dart';
import 'package:sirkel_mobile/core/theme/perilaku_gulir.dart';
import 'package:sirkel_mobile/core/theme/rute_zoom.dart';
import 'package:sirkel_mobile/core/theme/warna_sirkel.dart';
import 'package:sirkel_mobile/core/utils/binding_sirkel.dart';
import 'package:sirkel_mobile/core/utils/suara.dart';
import 'package:sirkel_mobile/data/dummy/akun_data.dart';
import 'package:sirkel_mobile/data/dummy/dummy_data.dart';
import 'package:sirkel_mobile/data/dummy/kurikulum_data.dart';
import 'package:sirkel_mobile/data/models/akun.dart';
import 'package:sirkel_mobile/data/models/materi.dart';
import 'package:sirkel_mobile/data/models/notifikasi.dart';
import 'package:sirkel_mobile/data/models/pesan_singkat.dart';
import 'package:sirkel_mobile/data/models/sesi.dart';
import 'package:sirkel_mobile/data/models/sirkel.dart';
import 'package:sirkel_mobile/data/util/waktu_data.dart';
import 'package:sirkel_mobile/features/auth/masuk_screen.dart';
import 'package:sirkel_mobile/features/beranda/beranda_screen.dart';
import 'package:sirkel_mobile/features/beranda/beranda_strings.dart';
import 'package:sirkel_mobile/features/beranda/widgets/ajakan_penilaian_card.dart';
import 'package:sirkel_mobile/features/beranda/widgets/ajakan_sesi_card.dart';
import 'package:sirkel_mobile/features/beranda/widgets/hari_ini_card.dart';
import 'package:sirkel_mobile/features/beranda/widgets/lanjut_baca_card.dart';
import 'package:sirkel_mobile/features/buat_sirkel/buat_sirkel_screen.dart';
import 'package:sirkel_mobile/features/buat_sirkel/buat_sirkel_strings.dart';
import 'package:sirkel_mobile/features/buat_sirkel/buka_buat_sirkel.dart';
import 'package:sirkel_mobile/features/jelajah/jelajah_screen.dart';
import 'package:sirkel_mobile/features/jelajah/jelajah_strings.dart';
import 'package:sirkel_mobile/features/maskot/kenalan_sheet.dart';
import 'package:sirkel_mobile/features/maskot/maskot_strings.dart';
import 'package:sirkel_mobile/features/maskot/pintasan_maskot.dart';
import 'package:sirkel_mobile/features/materi/detail_materi_screen.dart';
import 'package:sirkel_mobile/features/materi/materi_strings.dart';
import 'package:sirkel_mobile/features/materi/pembaca_materi_screen.dart';
import 'package:sirkel_mobile/features/materi/ruang_materi_screen.dart';
import 'package:sirkel_mobile/features/materi/simpan_materi.dart';
import 'package:sirkel_mobile/features/notifikasi/notifikasi_screen.dart';
import 'package:sirkel_mobile/features/notifikasi/notifikasi_strings.dart';
import 'package:sirkel_mobile/features/notifikasi/widgets/banner_kabar.dart';
import 'package:sirkel_mobile/features/onboarding/onboarding_screen.dart';
import 'package:sirkel_mobile/features/pengaturan/bantuan_screen.dart';
import 'package:sirkel_mobile/features/pengaturan/panduan_screen.dart';
import 'package:sirkel_mobile/features/pengaturan/pengaturan_screen.dart';
import 'package:sirkel_mobile/features/pengaturan/pengaturan_strings.dart';
import 'package:sirkel_mobile/features/pengaturan/tentang_screen.dart';
import 'package:sirkel_mobile/features/pengaturan/widgets/gerak_aplikasi.dart';
import 'package:sirkel_mobile/features/pengaturan/widgets/lingkaran_tema.dart';
import 'package:sirkel_mobile/features/profil/lencana_progres.dart';
import 'package:sirkel_mobile/features/profil/profil_screen.dart';
import 'package:sirkel_mobile/features/profil/profil_strings.dart';
import 'package:sirkel_mobile/features/profil/simpanan_screen.dart';
import 'package:sirkel_mobile/features/shell/app_drawer.dart';
import 'package:sirkel_mobile/features/shell/info_singkat.dart';
import 'package:sirkel_mobile/features/shell/kapsul_info.dart';
import 'package:sirkel_mobile/features/shell/main_shell.dart';
import 'package:sirkel_mobile/features/shell/shell_strings.dart';
import 'package:sirkel_mobile/features/shell/tetesan_tab.dart';
import 'package:sirkel_mobile/features/sirkel/denah_screen.dart';
import 'package:sirkel_mobile/features/sirkel/detail_sirkel_screen.dart';
import 'package:sirkel_mobile/features/sirkel/simpan_sirkel.dart';
import 'package:sirkel_mobile/features/sirkel/sirkel_strings.dart';
import 'package:sirkel_mobile/features/sirkel_saya/jadwal_util.dart';
import 'package:sirkel_mobile/features/sirkel_saya/sirkel_saya_screen.dart';
import 'package:sirkel_mobile/features/sirkel_saya/sirkel_saya_strings.dart';
import 'package:sirkel_mobile/features/sirkel_saya/widgets/penilaian_sheet.dart';
import 'package:sirkel_mobile/features/sirkel_saya/widgets/sesi_sheet.dart';
import 'package:sirkel_mobile/features/tur/tur_kunci.dart';
import 'package:sirkel_mobile/features/tur/tur_pengenalan.dart';
import 'package:sirkel_mobile/features/tur/tur_strings.dart';
import 'package:sirkel_mobile/routes/app_routes.dart';
import 'package:sirkel_mobile/shared/widgets/avatar_stack.dart';
import 'package:sirkel_mobile/shared/widgets/bar_aksi_bawah.dart';
import 'package:sirkel_mobile/shared/widgets/bar_mengambang.dart';
import 'package:sirkel_mobile/shared/widgets/bingkai_maskot.dart';
import 'package:sirkel_mobile/shared/widgets/cincin_progres.dart';
import 'package:sirkel_mobile/shared/widgets/dialog_proses.dart';
import 'package:sirkel_mobile/shared/widgets/dialog_sirkel.dart';
import 'package:sirkel_mobile/shared/widgets/empty_state.dart';
import 'package:sirkel_mobile/shared/widgets/gerak_diam.dart';
import 'package:sirkel_mobile/shared/widgets/gerak_pesan.dart';
import 'package:sirkel_mobile/shared/widgets/ikon_jam_pasir.dart';
import 'package:sirkel_mobile/shared/widgets/jalur_status.dart';
import 'package:sirkel_mobile/shared/widgets/judul_besar.dart';
import 'package:sirkel_mobile/shared/widgets/kaca_buram.dart';
import 'package:sirkel_mobile/shared/widgets/kaca_cair.dart';
import 'package:sirkel_mobile/shared/widgets/kartu_kaca.dart';
import 'package:sirkel_mobile/shared/widgets/kendali_maskot.dart';
import 'package:sirkel_mobile/shared/widgets/ketuk_mengecil.dart';
import 'package:sirkel_mobile/shared/widgets/ketuk_tutup_keyboard.dart';
import 'package:sirkel_mobile/shared/widgets/label_status.dart';
import 'package:sirkel_mobile/shared/widgets/latar_buram.dart';
import 'package:sirkel_mobile/shared/widgets/lingkup_pintasan.dart';
import 'package:sirkel_mobile/shared/widgets/logo_sirkel.dart';
import 'package:sirkel_mobile/shared/widgets/maskot_sirkel.dart';
import 'package:sirkel_mobile/shared/widgets/mode_badge.dart';
import 'package:sirkel_mobile/shared/widgets/materi_card.dart';
import 'package:sirkel_mobile/shared/widgets/page_indicator.dart';
import 'package:sirkel_mobile/shared/widgets/pil_meleleh.dart';
import 'package:sirkel_mobile/shared/widgets/pulau_aksi.dart';
import 'package:sirkel_mobile/shared/widgets/rumah_maskot.dart';
import 'package:sirkel_mobile/shared/widgets/section_header.dart';
import 'package:sirkel_mobile/shared/widgets/sesi_card.dart';
import 'package:sirkel_mobile/shared/widgets/sheet_form.dart';
import 'package:sirkel_mobile/shared/widgets/sirkel_card.dart';
import 'package:sirkel_mobile/shared/widgets/susunan_maskot.dart';
import 'package:sirkel_mobile/shared/widgets/tarik_segarkan.dart';
import 'package:sirkel_mobile/shared/widgets/teks_galat.dart';
import 'package:sirkel_mobile/shared/widgets/tombol_kaca.dart';
import 'package:sirkel_mobile/shared/widgets/ubin_stat.dart';
import 'package:sirkel_mobile/shared/widgets/user_avatar.dart';
import 'package:sirkel_mobile/state/auth_provider.dart';
import 'package:sirkel_mobile/state/materi_provider.dart';
import 'package:sirkel_mobile/state/notifikasi_provider.dart';
import 'package:sirkel_mobile/state/pengaturan_provider.dart';
import 'package:sirkel_mobile/state/provider_aplikasi.dart';
import 'package:sirkel_mobile/state/sirkel_provider.dart';

import 'bantuan_gerak.dart';

/// 9-E13: pesan singkat untuk kabar uji yang isinya tidak diperiksa.
const _pesanUji = PesanSingkat(inti: 'Kabar uji', tentang: 'Isi kabar uji');

/// 9-E13: kabar mentor dengan pesan yang benar-benar dipakai aplikasi; teks
/// panjangnya tidak lagi tampil di kapsulnya.
void _kabarMentorPanjang(WidgetTester tester) =>
    providerDari<NotifikasiProvider>(tester).tambah(
      teks:
          'Pengajuan mentor **disetujui**. Kamu bisa membuat sirkel untuk '
          'Kalkulus I, Struktur Data, Basis Data, dan Statistika.',
      pesan: PesanSingkat.mentorDisetujui(4),
      jenis: JenisNotifikasi.mentor,
    );

/// Judul tab Jelajah (Bagian 10 brief); tampil hanya bila tab Jelajah aktif.
/// 8-J2: judul menjadi "Jelajah" (sama dengan label tab), jadi dicari di
/// dalam JelajahScreen agar tidak tertukar dengan label NavigationBar.
Finder get _judulJelajah => find.descendant(
  of: find.byType(JelajahScreen),
  matching: find.text(JelajahStrings.judul),
);

/// Membungkus [widget] dengan semua provider aplikasi. Bawaan: Nadia sudah masuk.
Widget pasangDenganProvider(Widget widget, {bool sudahMasuk = true}) =>
    ProviderAplikasi(sudahMasuk: sudahMasuk, child: widget);

/// Provider [T] yang dipakai layar saat ini.
T providerDari<T>(WidgetTester tester) =>
    tester.element(find.byType(Navigator).first).read<T>();

/// 9-C27: membuka sheet dari baris [judul] di Pengaturan.
Future<void> _bukaBarisC27(WidgetTester tester, String judul) =>
    _ketuk(tester, find.widgetWithText(ListTile, judul));

/// Menjadikan akun demo kakak tingkat (TI 2023, Kalkulus I A) pengguna aktif;
/// ia memenuhi syarat mentor, Nadia (semester 1, transkrip kosong) tidak.
void masukSebagaiKakakTingkat() =>
    DummyData.aktifkanAkunUntukTes(AkunData.kakakTingkat.email);

/// Mengajukan mentor lewat AuthProvider (yang juga menambah notifikasi mentor).
void ajukanMentorKalkulus() => (AuthProvider(
  sudahMasuk: true,
)..notifikasi = NotifikasiProvider()).ajukanMentor(['Kalkulus I']);

/// Membuka tab Riwayat di Sirkel Saya (6-C3).
Future<void> bukaTabRiwayat(WidgetTester tester) async {
  await tester.tap(find.textContaining('Riwayat ('));
  await tester.pumpAndSettle();
}

/// Indeks hari ini di strip minggu (Senin = 0). Hari ini Nadia tidak punya sesi
/// (sesi terdekatnya besok), jadi tanggal ini selalu kosong.
int indeksHariIni() => DateTime.now().weekday - 1;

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

/// 6.5: memasang layar dari [bangun] di setiap [_ukuranRender] × tema terang &
/// gelap. Sebelum dipasang data direset lalu [sebelum] dipanggil (misalnya
/// mengganti akun); sesudahnya [siapkan] dijalankan (misalnya membuka sheet).
/// Setiap kombinasi harus tanpa exception (BOTTOM/RIGHT OVERFLOWED).
Future<void> _ujiRender(
  WidgetTester tester,
  Widget Function() bangun, {
  Future<void> Function(WidgetTester tester)? siapkan,
  VoidCallback? sebelum,
  List<Size> daftarUkuran = _ukuranRender,
  String? label,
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
              routes: {
                AppRoutes.notifikasi: (_) => const NotifikasiScreen(),
                AppRoutes.denah: (_) => const DenahScreen(),
              },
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
  Future<void> Function(WidgetTester tester)? siapkan,
}) async {
  const ukuran = _hpLandscape;
  // 6.5b: kosongkan pohon lama dulu (GlobalKey static tur, lihat helper
  // render di atas).
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  DummyData.resetUntukTes();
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
  if (siapkan != null) await siapkan(tester);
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

/// Menggulir sampai [target] terlihat, lalu mengetuknya (6.5).
Future<void> _ketuk(WidgetTester tester, Finder target) async {
  await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// Membuka sheet sesi [sirkelId] dari Scaffold kosong (6.5).
Future<void> _bukaSheetSesi(WidgetTester tester, String sirkelId) async {
  final sirkel = DummyData.cariSirkel(sirkelId)!;
  showSesiSheet(
    tester.element(find.byType(Scaffold).first),
    sirkel: sirkel,
    sesi: sirkel.sesi,
  );
  await tester.pumpAndSettle();
}

/// 7-C1: SirkelProvider uji tanpa sirkel di mata kuliah KRS pengguna aktif,
/// sehingga rekomendasi Beranda kosong.
class _SirkelTanpaRekomendasi extends SirkelProvider {
  @override
  List<Sirkel> mendatang([DateTime? sekarang]) => [
    for (final s in super.mendatang(sekarang))
      if (!DummyData.mataKuliahKrs.contains(s.mataKuliah)) s,
  ];
}

/// 9-C11: SirkelProvider uji yang jadwalnya hanya [sirkel] (sedang berjalan).
class _SirkelBerjalanC11 extends SirkelProvider {
  _SirkelBerjalanC11(this.sirkel);

  final Sirkel sirkel;

  @override
  List<Sesi> jadwal([DateTime? sekarang]) => [sirkel.sesi];

  @override
  Sirkel? cari(String id) => id == sirkel.id ? sirkel : super.cari(id);
}

/// 7-C1/7-C2: mendaftarkan akun uji TI angkatan 2024 (semester dihitung dari
/// data; Des 2026 = semester 5) dan menjadikannya pengguna aktif.
void daftarAkunTi2024() => expect(
  DummyData.daftarAkun(
    nama: 'Uji Informatika',
    nim: '241100123',
    email: 'ti2024.uji@kampus.ac.id',
    kataSandi: 'rahasia1',
  ),
  HasilDaftar.berhasil,
);

/// 7-C1: jumlah sirkel mendatang dan materi [mk] (sumber kebenaran = data).
int jumlahSirkelMk(String mk) =>
    DummyData.sirkelMendatang().where((s) => s.mataKuliah == mk).length;
int jumlahMateriMk(String mk) =>
    DummyData.semuaMateri.where((m) => m.mataKuliah == mk).length;

/// 7-C1: menggeser carousel "Mata kuliahmu" sampai kartu [mk] terlihat, lalu
/// mengetuknya (deretannya membangun item secara lazy).
Future<void> ketukKartuMataKuliah(WidgetTester tester, String mk) async {
  final carousel = find.byKey(BerandaScreen.kunciMataKuliah);
  await Scrollable.ensureVisible(tester.element(carousel), alignment: 0.5);
  await tester.pumpAndSettle();
  final item = find.descendant(of: carousel, matching: find.text(mk));
  bool terlihat() {
    if (item.evaluate().isEmpty) return false;
    final kotak = tester.getRect(carousel);
    final x = tester.getCenter(item).dx;
    return x > kotak.left + 8 && x < kotak.right - 40;
  }

  for (var i = 0; i < 20 && !terlihat(); i++) {
    await tester.drag(carousel, const Offset(-140, 0));
    await tester.pumpAndSettle();
  }
  await tester.tap(item);
  await tester.pumpAndSettle();
}

/// 6.5b: LabelStatus memakai satu Text.rich (ikon + teks), sehingga
/// `find.text` tidak cocok; label dicari lewat teks yang ditampilkannya.
Finder labelStatus(String teks) =>
    find.byWidgetPredicate((w) => w is LabelStatus && w.teksTampil == teks);

/// Warna teks LabelStatus bertuliskan [teks].
Color? warnaLabelStatus(WidgetTester tester, String teks) => tester
    .widget<Text>(
      find.descendant(of: labelStatus(teks), matching: find.byType(Text)),
    )
    .style
    ?.color;

// ---------------- 9-C4 (A1): uji font besar ----------------

/// 9-C4: skala teks sistem besar (130%), banyak dipakai pengguna HP.
const _skalaFontBesarC = 1.3;

/// 9-C4: font besar diuji di dua ukuran tersempit: HP potret dan HP
/// landscape Pixel 8 (keduanya dengan padding sistem 24).
const _ukuranFontBesarC = [Size(360, 800), _hpLandscape];

/// 9-C4: true setelah font aplikasi dimuat di isolate file test ini.
var _fontAplikasiDimuatC = false;

/// 9-C4: memuat font aplikasi (Plus Jakarta Sans) sekali per file, pola sama
/// dengan grup 7.1b di buat_sirkel_test. Font bawaan test (1 em per huruf)
/// jauh lebih lebar daripada di HP, sehingga skala 1,3 dengan font itu tidak
/// bermakna. Font yang dimuat berlaku untuk test sesudahnya, jadi grup font
/// besar diletakkan paling akhir file.
Future<void> _muatFontAplikasiC(WidgetTester tester) async {
  if (_fontAplikasiDimuatC) return;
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
  _fontAplikasiDimuatC = true;
}

/// 9-C4 (A1): uji render dengan font aplikasi dan skala teks 1,3 di
/// [_ukuranFontBesarC] × tema terang & gelap. Memakai [_ujiRender] (pohon
/// dikosongkan dulu, data direset, [sebelum], layar dipasang, [siapkan]
/// membuka sheet/dialog sungguhan), lalu gagal bila ada overflow.
Future<void> _ujiFontBesarC(
  WidgetTester tester,
  String label,
  Widget Function() bangun, {
  Future<void> Function(WidgetTester tester)? siapkan,
  VoidCallback? sebelum,
}) async {
  await _muatFontAplikasiC(tester);
  tester.platformDispatcher.textScaleFactorTestValue = _skalaFontBesarC;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await _ujiRender(
    tester,
    bangun,
    siapkan: siapkan,
    sebelum: sebelum,
    daftarUkuran: _ukuranFontBesarC,
    label: 'font 1,3 · $label',
  );
}

/// 9-C4: menggulir setiap Scrollable vertikal yang tampil (atau hanya yang
/// [terakhir], mis. isi sheet/dialog di atas halaman) sampai ujung bawah, agar
/// item yang dibangun lazy ikut di-layout dan diperiksa overflow-nya.
/// Scrollable yang ikut dibuang saat Scrollable lain digulir dilewati.
Future<void> _gulirSampaiUjungC(
  WidgetTester tester, {
  bool terakhir = false,
}) async {
  final vertikal = tester
      .stateList<ScrollableState>(find.byType(Scrollable))
      .where((s) => axisDirectionToAxis(s.axisDirection) == Axis.vertical)
      .toList();
  if (vertikal.isEmpty) return;
  for (final state in terakhir ? [vertikal.last] : vertikal) {
    for (var i = 0; i < _maksLangkahGulirC; i++) {
      if (!state.mounted) break;
      final posisi = state.position;
      if (posisi.pixels >= posisi.maxScrollExtent) break;
      posisi.jumpTo(
        (posisi.pixels + _langkahGulirC).clamp(0.0, posisi.maxScrollExtent),
      );
      await tester.pump();
    }
  }
  await tester.pumpAndSettle();
}

/// 9-C4: jarak satu langkah gulir dan batas langkah [_gulirSampaiUjungC].
const _langkahGulirC = 300.0;
const _maksLangkahGulirC = 60;

// ---------------- 9-C10: layar uji dengan area aman ----------------

/// 9-C10: ukuran layar logis beserta area aman (status bar, takik, bar bawah).
typedef _LayarC10 = ({Size ukuran, EdgeInsets aman});

const _LayarC10 _hpC10 = (
  ukuran: Size(360, 800),
  aman: EdgeInsets.symmetric(vertical: _paddingSistem),
);
const _LayarC10 _hpPendekC10 = (
  ukuran: Size(800, 300),
  aman: EdgeInsets.symmetric(vertical: _paddingSistem),
);
const _LayarC10 _iphoneC10 = (
  ukuran: Size(393, 852),
  aman: EdgeInsets.only(top: 59, bottom: 34),
);
const _LayarC10 _iphoneLandscapeC10 = (
  ukuran: Size(852, 393),
  aman: EdgeInsets.fromLTRB(59, 0, 59, 21),
);

/// Layar ber-rail: (layar, berlabel, berlogo) pada skala teks 1,0.
const List<(_LayarC10, bool, bool)> _layarRailC10 = [
  (_hpPendekC10, false, false),
  (
    (
      ukuran: _hpLandscape,
      aman: EdgeInsets.symmetric(vertical: _paddingSistem),
    ),
    false,
    true,
  ),
  (_iphoneLandscapeC10, false, true),
  (
    (
      ukuran: Size(600, 960),
      aman: EdgeInsets.symmetric(vertical: _paddingSistem),
    ),
    false,
    true,
  ),
  ((ukuran: Size(1280, 800), aman: EdgeInsets.zero), true, true),
];

/// 9-C10: memasang [halaman] seperti di aplikasi (maskot & kabarnya, gulir
/// memantul) pada [layar], dengan skala teks [skala].
Future<void> _pasangC10(
  WidgetTester tester,
  Widget halaman, {
  required _LayarC10 layar,
  double skala = 1,
  bool animasiMati = false,
  bool sudahMasuk = true,
  ThemeMode mode = ThemeMode.light,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  tester.view.physicalSize = layar.ukuran;
  tester.view.devicePixelRatio = 1.0;
  final aman = FakeViewPadding(
    left: layar.aman.left,
    top: layar.aman.top,
    right: layar.aman.right,
    bottom: layar.aman.bottom,
  );
  tester.view.padding = aman;
  tester.view.viewPadding = aman;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = skala;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final kunci = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    pasangDenganProvider(
      sudahMasuk: sudahMasuk,
      MaterialApp(
        navigatorKey: kunci,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: mode,
        scrollBehavior: const PerilakuGulirSirkel(),
        routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: animasiMati),
          child: BannerKabar(navigatorKey: kunci, child: child!),
        ),
        home: halaman,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// 9-C16: rumah maskot di puncak ke-12 halaman berjudul besar: 44 px di kanan
/// isi halaman, satu-satunya maskot, dan tidak menyentuh teks atau tombol.
Future<void> _periksaRumahC16(
  WidgetTester tester,
  _LayarC10 layar, {
  double skala = 1,
}) async {
  final rumah = find.byWidgetPredicate((w) => w is RumahMaskot && w.tampil);
  final isi = find.byWidgetPredicate(
    (w) =>
        w is RichText ||
        w is IconButton ||
        w is ButtonStyleButton ||
        w is RawChip,
  );
  for (final halaman in const <Widget>[
    MainShell(),
    MainShell(initialIndex: MainShell.tabJelajah),
    MainShell(initialIndex: MainShell.tabMateri),
    MainShell(initialIndex: MainShell.tabProfil),
    NotifikasiScreen(),
    PengaturanScreen(),
    BantuanScreen(),
    TentangScreen(),
    PanduanScreen(),
    SirkelSayaScreen(),
    SimpananScreen(),
    DetailSirkelScreen(sirkelId: 's4'),
  ]) {
    await _pasangC10(tester, halaman, layar: layar, skala: skala);
    final alasan = '$halaman, $layar, skala $skala';
    expect(rumah, findsOneWidget, reason: alasan);
    expect(find.byType(MaskotSirkel), findsOneWidget, reason: alasan);
    final kotak = tester.getRect(rumah);
    expect(kotak.width, closeTo(44, 0.01), reason: alasan);
    expect(
      kotak.right,
      closeTo(layar.ukuran.width - AppSizes.pagePadding, 0.01),
      reason: alasan,
    );
    for (final e in isi.evaluate()) {
      final ro = e.renderObject! as RenderBox;
      final letak = ro.localToGlobal(Offset.zero) & ro.size;
      expect(
        kotak.deflate(0.01).overlaps(letak),
        isFalse,
        reason: '$alasan: ${e.widget} $letak',
      );
    }
    expect(tester.takeException(), isNull, reason: alasan);
  }
}

/// Kotak ikon menu lalu keempat tujuan rail, dari atas ke bawah.
List<Rect> _ikonRailC10(WidgetTester tester) {
  final rail = find.byType(NavigationRail);
  final tujuan = tester.widget<NavigationRail>(rail);
  return [
    tester.getRect(
      find.descendant(of: rail, matching: find.byIcon(Icons.menu)),
    ),
    for (final (i, d) in tujuan.destinations.indexed)
      tester.getRect(
        find.byWidget(i == tujuan.selectedIndex ? d.selectedIcon : d.icon),
      ),
  ];
}

/// 9-C10: rail tidak digulir, seluruh isinya berada di dalam kapsulnya, dan
/// setiap tujuan mendapat ruang ≥ 44.
void _periksaRailC10(WidgetTester tester, _LayarC10 layar, String alasan) {
  expect(tester.takeException(), isNull, reason: alasan);
  final rail = find.byType(NavigationRail);
  final kapsul = find.ancestor(of: rail, matching: find.byType(KacaBuram));
  expect(
    find.descendant(of: kapsul, matching: find.byType(Scrollable)),
    findsNothing,
    reason: alasan,
  );
  final batas = tester.getRect(kapsul);
  expect(batas.top, greaterThanOrEqualTo(layar.aman.top), reason: alasan);
  expect(
    batas.bottom,
    lessThanOrEqualTo(layar.ukuran.height - layar.aman.bottom),
    reason: alasan,
  );
  final menu = tester.getRect(
    find.descendant(of: rail, matching: find.byType(IconButton)),
  );
  expect(menu.shortestSide, greaterThanOrEqualTo(44), reason: alasan);
  expect(menu.top, greaterThanOrEqualTo(batas.top), reason: alasan);

  final ikon = _ikonRailC10(tester);
  expect(ikon, hasLength(5), reason: alasan);
  for (var i = 1; i < ikon.length; i++) {
    expect(
      ikon[i].center.dy - ikon[i - 1].center.dy,
      greaterThanOrEqualTo(44 - 0.01),
      reason: '$alasan, tujuan $i',
    );
  }
  expect(
    ikon.last.center.dy + 22,
    lessThanOrEqualTo(batas.bottom + 0.01),
    reason: alasan,
  );
  // Isinya ditengahkan vertikal (selisihnya hanya jarak bawaan NavigationRail
  // dan label tujuan terakhir).
  final ruangAtas = menu.top - batas.top;
  final ruangBawah = batas.bottom - (ikon.last.center.dy + 22);
  expect((ruangAtas - ruangBawah).abs(), lessThan(32), reason: alasan);
}

/// 9-C28: layar ber-rail yang tempat logonya muat.
final List<_LayarC10> _layarRumahRailC28 = [
  for (final (layar, _, berlogo) in _layarRailC10)
    if (berlogo) layar,
];

const _LayarC10 _hpLandscapeC28 = (
  ukuran: _hpLandscape,
  aman: EdgeInsets.symmetric(vertical: _paddingSistem),
);

Finder _diRailC28(Type jenis) => find.descendant(
  of: find.byType(NavigationRail),
  matching: find.byType(jenis),
);

/// 9-C28: rumah yang aktif, juga di tab & halaman yang tidak terlihat.
List<RumahMaskotState> _aktifC28(WidgetTester tester) => [
  for (final s in tester.stateList<RumahMaskotState>(
    find.byType(RumahMaskot, skipOffstage: false),
  ))
    if (s.aktif) s,
];

/// 9-C28: rail memegang satu-satunya rumah di MainShell: 40 px, terlihat penuh,
/// tidak menyentuh menu di atasnya & tujuan di bawahnya, dan tanpa LogoSirkel.
void _periksaRumahRailC28(WidgetTester tester, String alasan) {
  final semua = find.byType(RumahMaskot, skipOffstage: false);
  expect(semua, findsOneWidget, reason: alasan);
  expect(_diRailC28(RumahMaskot), findsOneWidget, reason: alasan);
  expect(_diRailC28(LogoSirkel), findsNothing, reason: alasan);
  expect(find.byType(MaskotSirkel), findsOneWidget, reason: alasan);
  expect(tester.state<RumahMaskotState>(semua).aktif, isTrue, reason: alasan);
  final kotak = tester.getRect(semua);
  expect(kotak.width, closeTo(40, 0.01), reason: alasan);
  expect(
    KendaliMaskot.bersama.kotakRumah,
    rectMoreOrLessEquals(kotak, epsilon: 0.01),
    reason: alasan,
  );
  final ikon = _ikonRailC10(tester);
  final menu = tester.getRect(_diRailC28(IconButton));
  expect(kotak.top - menu.bottom, closeTo(AppSizes.s, 0.01), reason: alasan);
  expect(kotak.center.dx, closeTo(menu.center.dx, 0.01), reason: alasan);
  expect(ikon[1].top, greaterThan(kotak.bottom), reason: alasan);
  // "z"-nya berhenti di bawah ikon menu.
  final ruang = tester
      .widget<MaskotSirkel>(find.byType(MaskotSirkel))
      .ruangTanda;
  expect(kotak.top - ruang, greaterThan(ikon[0].bottom), reason: alasan);
  expect(tester.takeException(), isNull, reason: alasan);
}

/// 9-C28: keempat tab di puncak lalu digulir sampai ujung.
Future<void> _periksaTabRailC28(
  WidgetTester tester, {
  required double skala,
}) async {
  for (final layar in _layarRumahRailC28) {
    for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
      await _pasangC10(
        tester,
        const MainShell(),
        layar: layar,
        skala: skala,
        mode: mode,
      );
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      final awal = tester.getRect(_diRailC28(RumahMaskot));
      for (var tab = 0; tab < 4; tab++) {
        shell.pindahTab(tab);
        await tester.pumpAndSettle();
        final alasan = '$layar, ${mode.name}, skala $skala, tab $tab';
        _periksaRumahRailC28(tester, '$alasan, puncak');
        await _gulirSampaiUjungC(tester);
        _periksaRumahRailC28(tester, '$alasan, ujung');
        // Label tab terpilih lebih tebal, jadi rail berlabel bisa melebar
        // sepersekian piksel.
        expect(
          tester.getRect(_diRailC28(RumahMaskot)),
          rectMoreOrLessEquals(awal, epsilon: 0.5),
          reason: alasan,
        );
      }
    }
  }
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  // Data disimpan statis; dikembalikan ke kondisi awal agar test tidak saling memengaruhi.
  setUp(DummyData.resetUntukTes);

  /// Mengatur ukuran layar logis (lebar × tinggi dalam dp) untuk satu test.
  void aturUkuran(WidgetTester tester, Size ukuran) {
    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = ukuran * 3.0;
    addTearDown(tester.view.reset);
  }

  /// Memasang MainShell. Route Notifikasi didaftarkan agar lonceng bisa dibuka.
  Future<void> pasangShell(WidgetTester tester, Size ukuran) async {
    aturUkuran(tester, ukuran);
    await tester.pumpWidget(
      pasangDenganProvider(
        MaterialApp(
          theme: AppTheme.light(),
          home: const MainShell(),
          routes: {AppRoutes.notifikasi: (_) => const NotifikasiScreen()},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool badgeTampil(WidgetTester tester) =>
      tester.widget<Badge>(find.byType(Badge)).isLabelVisible;

  group('MainShell', () {
    testWidgets('menekan tab Jelajah menampilkan judul Jelajah', (
      tester,
    ) async {
      await pasangShell(tester, const Size(360, 800));

      // Jelajah sudah dibangun di IndexedStack, tetapi belum tampil (offstage).
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(_judulJelajah, findsNothing);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(ShellStrings.jelajah),
        ),
      );
      await tester.pumpAndSettle();

      expect(_judulJelajah, findsOneWidget);
    });

    testWidgets('di ukuran 1000×800 yang tampil adalah NavigationRail', (
      tester,
    ) async {
      await pasangShell(tester, const Size(1000, 800));

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('"Lihat semua" di Beranda memindahkan tab ke Jelajah', (
      tester,
    ) async {
      await pasangShell(tester, const Size(360, 800));

      final lihatSemua = find.text(BerandaStrings.lihatSemua);
      await Scrollable.ensureVisible(
        tester.element(lihatSemua),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(lihatSemua);
      await tester.pumpAndSettle();

      expect(_judulJelajah, findsOneWidget);
    });
  });

  group('Iterasi 2', () {
    testWidgets(
      'setelah "Tandai semua dibaca" lalu kembali, titik Badge di Beranda hilang',
      (tester) async {
        await pasangShell(tester, const Size(360, 800));
        expect(badgeTampil(tester), isTrue);

        await tester.tap(find.byIcon(Icons.notifications_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(NotifikasiStrings.tandaiSemuaDibaca));
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();

        final notifikasi = providerDari<NotifikasiProvider>(tester);
        expect(notifikasi.adaBelumDibaca, isFalse);
        expect(badgeTampil(tester), isFalse);
      },
    );

    testWidgets(
      'mengetuk "Kalkulus I" di carousel membuka Jelajah terfilter mata kuliah itu',
      (tester) async {
        await pasangShell(tester, const Size(360, 800));
        const mataKuliah = 'Kalkulus I';

        final item = find.descendant(
          of: find.byKey(BerandaScreen.kunciMataKuliah),
          matching: find.text(mataKuliah),
        );
        await Scrollable.ensureVisible(tester.element(item), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(item);
        await tester.pumpAndSettle();
        // 7-C1: kartu membuka sheet; "Lihat sirkel (N)" → Jelajah terfilter.
        await tester.tap(
          find.text(BerandaStrings.lihatSirkel(jumlahSirkelMk(mataKuliah))),
        );
        await tester.pumpAndSettle();

        expect(_judulJelajah, findsOneWidget);
        // 7-J2: filter mata kuliah (InputChip), bukan kata kunci.
        final searchBar = tester.widget<SearchBar>(find.byType(SearchBar));
        expect(searchBar.controller?.text, isEmpty);
        expect(find.widgetWithText(InputChip, mataKuliah), findsOneWidget);
      },
    );

    testWidgets(
      'di Sirkel Saya, mengetuk tanggal tanpa sesi menampilkan pesan kosong',
      (tester) async {
        aturUkuran(tester, const Size(360, 800));
        await tester.pumpWidget(
          pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              home: const SirkelSayaScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Data awal: sesi Nadia berada 1, 2, dan 4 hari lagi, jadi hari ini kosong.
        expect(
          DummyData.jadwalPengguna().any(
            (s) => tanggalSama(s.waktu, DateTime.now()),
          ),
          isFalse,
        );
        await tester.tap(find.text(namaHariSingkat(DateTime.now())));
        await tester.pumpAndSettle();

        expect(find.text(SirkelSayaStrings.tidakAdaSesiJudul), findsOneWidget);
        // Iterasi 5: tidak ada lagi "Tampilkan semua"; diganti tombol sesi berikutnya.
        expect(find.text('Tampilkan semua'), findsNothing);
        expect(find.textContaining('Sesi berikutnya:'), findsOneWidget);
        // 7.4b: aksi tunggal EmptyState = OutlinedButton.
        expect(
          find.ancestor(
            of: find.textContaining('Sesi berikutnya:'),
            matching: find.byType(OutlinedButton),
          ),
          findsOneWidget,
        );
      },
    );
  });
  group('Iterasi 3: MainShell & Beranda', () {
    /// Pindah ke tab Jelajah lalu kembali ke Beranda lewat NavigationBar.
    Future<void> pulangKeBeranda(WidgetTester tester) async {
      Finder tab(String label) => find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      );
      await tester.tap(tab(ShellStrings.jelajah));
      await tester.pumpAndSettle();
      await tester.tap(tab(ShellStrings.beranda));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'Iterasi 6: nama baru lewat AuthProvider langsung tampil di Beranda',
      (tester) async {
        await pasangShell(tester, const Size(360, 800));
        expect(find.text('Budi'), findsNothing);

        providerDari<AuthProvider>(tester).ubahNama('Budi Santoso');
        await tester.pumpAndSettle();
        // Tanpa pindah tab (dulu perlu trik "tab tidak const").
        expect(find.text('Budi'), findsOneWidget);

        await pulangKeBeranda(tester);
        expect(find.text('Budi'), findsOneWidget);
      },
    );

    testWidgets(
      'Iterasi 6: badge lonceng hilang saat semua dibaca lewat NotifikasiProvider',
      (tester) async {
        await pasangShell(tester, const Size(360, 800));
        expect(badgeTampil(tester), isTrue);

        providerDari<NotifikasiProvider>(tester).tandaiSemuaDibaca();
        await tester.pumpAndSettle();

        expect(badgeTampil(tester), isFalse);
      },
    );

    testWidgets(
      'Iterasi 6: notifikasi baru lewat provider memunculkan badge lagi',
      (tester) async {
        await pasangShell(tester, const Size(360, 800));
        final notifikasi = providerDari<NotifikasiProvider>(tester)
          ..tandaiSemuaDibaca();
        await tester.pumpAndSettle();
        expect(badgeTampil(tester), isFalse);

        notifikasi.tambah(
          teks: 'Kabar baru',
          pesan: _pesanUji,
          jenis: JenisNotifikasi.diterima,
        );
        await tester.pumpAndSettle();
        expect(badgeTampil(tester), isTrue);
        expect(notifikasi.jumlahBelumDibaca, 1);
      },
    );

    testWidgets('notifikasi mentor bisa diketuk dan membuka tab Profil', (
      tester,
    ) async {
      // Nadia belum memenuhi syarat mentor, jadi dipakai akun kakak tingkat.
      masukSebagaiKakakTingkat();
      ajukanMentorKalkulus();
      await pasangShell(tester, const Size(360, 800));

      await tester.tap(find.byIcon(Icons.notifications_outlined));
      await tester.pumpAndSettle();
      final itemMentor = find.byIcon(Icons.school);
      expect(itemMentor, findsOneWidget);
      await tester.tap(itemMentor);
      await tester.pumpAndSettle();

      final shell = tester.state<MainShellState>(find.byType(MainShell));
      expect(shell.indexAktif, MainShell.tabProfil);
    });

    final pagi = DateTime(2026, 11, 2, 8);

    test('labelSesi: sesi hari ini → "HARI INI"', () {
      expect(
        BerandaScreen.labelSesi(DateTime(2026, 11, 2, 19), pagi),
        BerandaStrings.hariIni,
      );
    });

    test('labelSesi: sesi besok → "BESOK"', () {
      expect(
        BerandaScreen.labelSesi(DateTime(2026, 11, 3, 19), pagi),
        BerandaStrings.besok,
      );
    });

    test('labelSesi: sesi lusa → nama hari + tanggal', () {
      expect(
        BerandaScreen.labelSesi(DateTime(2026, 11, 4, 16), pagi),
        'RABU, 4 NOV',
      );
    });
  });

  group('Iterasi 3: UserAvatar', () {
    Future<void> pasangAvatar(WidgetTester tester, UserAvatar avatar) async {
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(body: avatar),
          ),
        ),
      );
    }

    testWidgets('tanpa foto dengan nama menampilkan inisial "BS"', (
      tester,
    ) async {
      await pasangAvatar(
        tester,
        const UserAvatar(imagePath: '', nama: 'Budi Santoso'),
      );
      expect(find.text('BS'), findsOneWidget);
    });

    testWidgets('tanpa foto dan tanpa nama menampilkan ikon person', (
      tester,
    ) async {
      await pasangAvatar(tester, const UserAvatar(imagePath: ''));
      expect(find.byIcon(Icons.person), findsOneWidget);
    });

    test('inisial maksimal dua huruf kapital', () {
      expect(UserAvatar.inisial('budi santoso putra'), 'BS');
      expect(UserAvatar.inisial('Nadia'), 'N');
      expect(UserAvatar.inisial('   '), '');
    });
  });

  group('Iterasi 3: jadwal_util', () {
    final sekarang = DateTime(2026, 11, 2, 8);

    test('teksMulai: 30 menit lagi', () {
      expect(
        teksMulai(sekarang.add(const Duration(minutes: 30)), sekarang),
        'Mulai dalam 30 menit',
      );
    });

    test('teksMulai: 5 jam lagi', () {
      expect(
        teksMulai(sekarang.add(const Duration(hours: 5)), sekarang),
        'Mulai dalam 5 jam',
      );
    });

    test('teksMulai: besok (lebih dari 24 jam) → "Besok, 19.00"', () {
      expect(teksMulai(DateTime(2026, 11, 3, 19), sekarang), 'Besok, 19.00');
    });

    test('teksMulai: 3 hari lagi', () {
      expect(
        teksMulai(DateTime(2026, 11, 5, 19), sekarang),
        'Mulai 3 hari lagi',
      );
    });

    test('bisaMasukSesi: 15 menit sebelum mulai sampai sesi selesai', () {
      final mulai = DateTime(2026, 11, 2, 19);
      bool bisa(int menitDariMulai) =>
          bisaMasukSesi(mulai, mulai.add(Duration(minutes: menitDariMulai)));

      expect(bisa(-20), isFalse);
      expect(bisa(-10), isTrue);
      expect(bisa(60), isTrue);
      expect(bisa(100), isFalse);
    });

    test('teksMulai: 10 menit setelah mulai → "Sedang berlangsung"', () {
      final mulai = DateTime(2026, 11, 2, 19);
      expect(
        teksMulai(mulai, mulai.add(const Duration(minutes: 10))),
        SirkelStrings.sedangBerlangsung,
      );
    });

    test('bisaMasukSesi: 10 menit setelah mulai → true', () {
      final mulai = DateTime(2026, 11, 2, 19);
      expect(
        bisaMasukSesi(mulai, mulai.add(const Duration(minutes: 10))),
        isTrue,
      );
    });
  });

  group('Iterasi 3: Sirkel Saya & sheet sesi', () {
    testWidgets('chevron kanan mengganti daftar ke sesi minggu berikutnya', (
      tester,
    ) async {
      aturUkuran(tester, const Size(360, 800));
      final sekarang = DateTime.now();
      final mingguDepan = mingguDari(
        DateTime(sekarang.year, sekarang.month, sekarang.day + 7),
      );
      final jadwal = DummyData.jadwalPengguna();
      // Iterasi 5: tanggal terpilih ikut pindah ke hari yang sama di minggu depan
      // (atau tanggal bersesi pertama bila hari itu kosong).
      final awal = tanggalAwalTerpilih(mingguDari(sekarang), jadwal, sekarang);
      final tujuan = tanggalSetelahPindahMinggu(
        mingguDepan,
        jadwal,
        awal.weekday,
      );
      final judulTujuan = formatTanggalPanjang(tujuan);

      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const SirkelSayaScreen()),
        ),
      );
      await tester.pumpAndSettle();
      // Minggu ini: tanggal minggu depan belum boleh tampil sebagai judul.
      expect(find.text(judulTujuan), findsNothing);

      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();

      final rentang = SirkelSayaStrings.rentangMinggu(
        formatTanggalBulan(mingguDepan.first),
        formatTanggalBulan(mingguDepan.last),
      );
      expect(find.text(rentang), findsOneWidget);
      expect(find.text(judulTujuan), findsOneWidget);
    });

    /// Memasang tombol yang membuka sheet sesi; bawaan sirkel s1 (online).
    Future<void> bukaSheet(
      WidgetTester tester,
      Duration jarakKeSesi, {
      String sirkelId = 's1',
    }) async {
      aturUkuran(tester, const Size(360, 800));
      final sirkel = DummyData.cariSirkel(sirkelId)!;
      final sesi = Sesi(
        sirkelId: sirkelId,
        waktu: DateTime.now().add(jarakKeSesi),
      );
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: TextButton(
                    onPressed: () =>
                        showSesiSheet(context, sirkel: sirkel, sesi: sesi),
                    child: const Text('buka'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();
    }

    FilledButton tombolMasuk(WidgetTester tester) =>
        tester.widget<FilledButton>(
          find.ancestor(
            of: find.text(SirkelSayaStrings.masukSesi),
            matching: find.byWidgetPredicate((w) => w is FilledButton),
          ),
        );

    testWidgets(
      'sheet: "Masuk sesi" nonaktif untuk sesi lebih dari 15 menit lagi',
      (tester) async {
        await bukaSheet(tester, const Duration(days: 2));

        expect(tombolMasuk(tester).onPressed, isNull);
        expect(
          find.text(SirkelSayaStrings.bantuanMasuk(batasMasukAwal.inMinutes)),
          findsOneWidget,
        );
      },
    );

    testWidgets('sheet: "Masuk sesi" aktif 10 menit sebelum sesi', (
      tester,
    ) async {
      await bukaSheet(tester, const Duration(minutes: 10));
      expect(tombolMasuk(tester).onPressed, isNotNull);
    });

    testWidgets('sheet: "Salin tautan" berubah menjadi "Tautan disalin"', (
      tester,
    ) async {
      // Clipboard memakai platform channel; di test dijawab tiruan agar tidak error.
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => null,
      );
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );

      await bukaSheet(tester, const Duration(days: 2));
      await tester.tap(find.text(SirkelSayaStrings.salinTautan));
      await tester.pumpAndSettle();

      expect(find.text(SirkelSayaStrings.tautanDisalin), findsOneWidget);
    });

    testWidgets('sheet sirkel offline memakai "Lihat denah" dengan ikon peta', (
      tester,
    ) async {
      // s2 (Struktur Data) bertemu offline di Perpustakaan Lt. 2.
      await bukaSheet(tester, const Duration(minutes: 10), sirkelId: 's2');

      expect(find.text(SirkelSayaStrings.lihatDenah), findsOneWidget);
      expect(find.text(SirkelSayaStrings.masukSesi), findsNothing);
      expect(
        find.descendant(
          of: find.byWidgetPredicate((w) => w is FilledButton),
          matching: find.byIcon(Icons.map_outlined),
        ),
        findsOneWidget,
      );
    });
  });

  group('Iterasi 4: filter & geser di Notifikasi', () {
    test('kategoriDari mengelompokkan jenis notifikasi', () {
      expect(kategoriDari(JenisNotifikasi.sesi), KategoriNotifikasi.sesi);
      expect(kategoriDari(JenisNotifikasi.jadwal), KategoriNotifikasi.sesi);
      expect(kategoriDari(JenisNotifikasi.diterima), KategoriNotifikasi.sirkel);
      expect(kategoriDari(JenisNotifikasi.materi), KategoriNotifikasi.sirkel);
      expect(kategoriDari(JenisNotifikasi.lencana), KategoriNotifikasi.akun);
      expect(kategoriDari(JenisNotifikasi.mentor), KategoriNotifikasi.akun);
    });

    test('saringNotifikasi "Akun" hanya berisi lencana dan mentor', () {
      masukSebagaiKakakTingkat();
      ajukanMentorKalkulus();
      final akun = saringNotifikasi(
        DummyData.notifikasi,
        KategoriNotifikasi.akun,
      );

      expect(akun, isNotEmpty);
      expect(
        akun.every(
          (n) =>
              n.jenis == JenisNotifikasi.lencana ||
              n.jenis == JenisNotifikasi.mentor,
        ),
        isTrue,
      );
    });

    test('jumlah belum dibaca per kategori dijumlah sama dengan "Semua"', () {
      final daftar = DummyData.notifikasi;
      final total = jumlahBelumDibaca(daftar, KategoriNotifikasi.semua);
      final perKategori = [
        KategoriNotifikasi.sesi,
        KategoriNotifikasi.sirkel,
        KategoriNotifikasi.akun,
      ].map((k) => jumlahBelumDibaca(daftar, k)).reduce((a, b) => a + b);

      expect(perKategori, total);
    });

    Future<void> pasangNotifikasi(WidgetTester tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const NotifikasiScreen()),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('chip "Sirkel" menyembunyikan notifikasi lencana', (
      tester,
    ) async {
      await pasangNotifikasi(tester);
      expect(find.textContaining('Rajin Hadir'), findsOneWidget);

      final labelSirkel = NotifikasiStrings.labelKategori(
        KategoriNotifikasi.sirkel,
      );
      // Deretan chip bisa digulir ke samping; pastikan chip terlihat dulu.
      final chipSirkel = find.widgetWithText(ChoiceChip, labelSirkel);
      await Scrollable.ensureVisible(
        tester.element(chipSirkel),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(chipSirkel);
      await tester.pumpAndSettle();

      expect(find.textContaining('Rajin Hadir'), findsNothing);
      // Judul materi m2 dibaca dari data (konten materi diganti di 6-E4).
      final judulM2 = DummyData.cariMateri('m2')!.judul;
      expect(find.textContaining(judulM2), findsOneWidget);
    });

    testWidgets('geser notifikasi ke kanan menandainya sudah dibaca', (
      tester,
    ) async {
      await pasangNotifikasi(tester);
      // Judul materi m2 dibaca dari data (konten materi diganti di 6-E4).
      final judulM2 = DummyData.cariMateri('m2')!.judul;
      bool belumDibaca() =>
          DummyData.notifikasi.firstWhere((n) => n.id == 'n2').belumDibaca;
      expect(belumDibaca(), isTrue);

      await tester.drag(find.textContaining(judulM2), const Offset(500, 0));
      await tester.pumpAndSettle();

      expect(belumDibaca(), isFalse);
      // Item tidak hilang, hanya status bacanya yang berubah.
      expect(find.textContaining(judulM2), findsOneWidget);
    });
  });
  group('Iterasi 5: bahasa Indonesia untuk widget bawaan', () {
    testWidgets('tooltip tombol kembali bawaan berbunyi "Kembali"', (
      tester,
    ) async {
      aturUkuran(tester, const Size(360, 800));
      // Lokalisasi sama dengan SirkelApp (locale id + delegate GlobalMaterial…).
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            locale: SirkelApp.locale,
            supportedLocales: const [SirkelApp.locale],
            localizationsDelegates: SirkelApp.localizationsDelegates,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SirkelSayaScreen(),
                      ),
                    ),
                    child: const Text('buka'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();

      // AppBar Sirkel Saya memakai BackButton bawaan, yang tooltip-nya diterjemahkan.
      expect(find.byTooltip('Kembali'), findsOneWidget);
      expect(find.byTooltip('Back'), findsNothing);
    });
  });
  group('Iterasi 5: kartu sesi seragam & jadwal per hari', () {
    // s3: Basis Data · Normalisasi 1NF–3NF, mentor Kevin Halim, Ruang Diskusi B.
    final rabu = DateTime(2026, 11, 4, 16);

    Future<void> pasangWidget(WidgetTester tester, Widget isi) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(body: SingleChildScrollView(child: isi)),
          ),
        ),
      );
    }

    testWidgets('HariIniCard: label waktu → mata kuliah → judul → mentor', (
      tester,
    ) async {
      final s3 = DummyData.cariSirkel('s3')!;
      await pasangWidget(
        tester,
        HariIniCard(
          sirkel: s3,
          sesi: Sesi(sirkelId: 's3', waktu: rabu),
          label: BerandaStrings.hariIni,
          sekarang: rabu.subtract(const Duration(days: 2)),
          onBukaSesi: () {},
        ),
      );

      double y(String teks) => tester.getTopLeft(find.text(teks)).dy;
      // 8-C2: jam pindah ke pil waktu di baris atas ("HARI INI · 16.00"),
      // mentor ditulis "bareng Kak <nama>".
      final pilWaktu = BerandaStrings.labelWaktu(
        BerandaStrings.hariIni,
        '16.00',
      );
      final mentor = BerandaStrings.barengMentor('Kevin Halim');
      expect(y(pilWaktu), lessThan(y('BASIS DATA')));
      expect(y('BASIS DATA'), lessThan(y('Normalisasi 1NF–3NF')));
      expect(y('Normalisasi 1NF–3NF'), lessThan(y(mentor)));
      expect(find.text(BerandaStrings.offline), findsOneWidget);
      // Nama mentor tanpa "·" atau kata Mentor; Nadia anggota s3, jadi
      // anggota ditulis "Kamu + N teman".
      expect(find.text('Normalisasi 1NF–3NF · Kevin'), findsNothing);
      expect(find.text(BerandaStrings.kamuDanTeman(2)), findsOneWidget);
    });

    testWidgets(
      'SesiCard: mata kuliah, judul, mentor, rentang jam, dan lokasi',
      (tester) async {
        final s3 = DummyData.cariSirkel('s3')!;
        await pasangWidget(
          tester,
          SesiCard(
            sirkel: s3,
            sesi: Sesi(sirkelId: 's3', waktu: rabu),
            sekarang: rabu.subtract(const Duration(days: 2)),
          ),
        );

        expect(find.text('BASIS DATA'), findsOneWidget);
        expect(find.text('Normalisasi 1NF–3NF'), findsOneWidget);
        expect(find.text('Kevin Halim'), findsOneWidget);
        expect(find.text('16.00–17.30'), findsOneWidget);
        // 8-C3: lokasi kini di ModeBadge berlokasi ("Offline · Ruang …").
        expect(
          find.text(
            SirkelStrings.modeLokasi(SirkelStrings.offline, 'Ruang Diskusi B'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'SesiCard tampilkanTanggal + aksi: tanggal, status, "Lihat denah"',
      (tester) async {
        final s3 = DummyData.cariSirkel('s3')!;
        await pasangWidget(
          tester,
          SesiCard(
            sirkel: s3,
            sesi: Sesi(sirkelId: 's3', waktu: rabu),
            sekarang: rabu.subtract(const Duration(days: 2)),
            tampilkanTanggal: true,
            onAksi: () {},
          ),
        );

        expect(find.text('Rabu, 4 Nov · 16.00–17.30'), findsOneWidget);
        expect(find.text(SirkelSayaStrings.mulaiHari(2)), findsOneWidget);
        // 6-C6: sesi offline → "Lihat denah", sama dengan sheet sesi & Detail.
        expect(find.text(SirkelSayaStrings.lihatDenah), findsOneWidget);
        expect(find.byIcon(Icons.map_outlined), findsOneWidget);
      },
    );

    Future<void> pasangSirkelSaya(WidgetTester tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const SirkelSayaScreen()),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('jadwal dibuka dengan satu tanggal terpilih dan sesinya saja', (
      tester,
    ) async {
      final sekarang = DateTime.now();
      final jadwal = DummyData.jadwalPengguna();
      final terpilih = tanggalAwalTerpilih(
        mingguDari(sekarang),
        jadwal,
        sekarang,
      );
      final sesiTanggalItu = jadwal
          .where((s) => tanggalSama(s.waktu, terpilih))
          .toList();

      await pasangSirkelSaya(tester);

      expect(find.text(formatTanggalPanjang(terpilih)), findsOneWidget);
      expect(find.byType(SesiCard), findsNWidgets(sesiTanggalItu.length));
      expect(find.text('Tampilkan semua'), findsNothing);
    });

    testWidgets('jam tidak lagi berada di luar kartu sesi', (tester) async {
      final sekarang = DateTime.now();
      final jadwal = DummyData.jadwalPengguna();
      final terpilih = tanggalAwalTerpilih(
        mingguDari(sekarang),
        jadwal,
        sekarang,
      );
      final sesi = jadwal.where((s) => tanggalSama(s.waktu, terpilih)).toList();

      await pasangSirkelSaya(tester);

      // Minggu tanpa sesi: tidak ada kartu untuk dicek.
      if (sesi.isEmpty) {
        return;
      }
      final mulai = formatJamMenit(sesi.first.waktu);
      // Dulu jam "16.00" berdiri sendiri di kiri kartu; kini hanya rentang di dalam kartu.
      expect(find.text(mulai), findsNothing);
      expect(
        find.descendant(
          of: find.byType(SesiCard),
          matching: find.textContaining('$mulai–'),
        ),
        findsWidgets,
      );
    });

    testWidgets('tombol "Sesi berikutnya" memilih tanggal sesi itu', (
      tester,
    ) async {
      // Hari ini Nadia tidak punya sesi (sesi terdekat besok).
      final hariIni = mingguDari(DateTime.now())[indeksHariIni()];
      final berikutnya = sesiBerikutnyaSetelah(
        DummyData.jadwalPengguna(),
        hariIni,
      )!;

      await pasangSirkelSaya(tester);
      await tester.tap(find.text(namaHariSingkat(DateTime.now())));
      await tester.pumpAndSettle();

      final tombol = find.textContaining('Sesi berikutnya:');
      // Iterasi 6.1b: keadaan kosong ringkas, tombol terlihat tanpa menggulir.
      expect(tester.getRect(tombol).bottom, lessThanOrEqualTo(800));
      await Scrollable.ensureVisible(tester.element(tombol), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(tombol);
      await tester.pumpAndSettle();

      expect(find.text(SirkelSayaStrings.tidakAdaSesiJudul), findsNothing);
      expect(find.text(formatTanggalPanjang(berikutnya.waktu)), findsOneWidget);
      expect(find.byType(SesiCard), findsWidgets);
    });

    test('sesiBerikutnyaSetelah dan tanggalSetelahPindahMinggu', () {
      final jumat = DateTime(2026, 11, 6);
      final daftar = [
        Sesi(sirkelId: 's2', waktu: DateTime(2026, 11, 7, 10)),
        Sesi(sirkelId: 's3', waktu: DateTime(2026, 11, 11, 16)),
      ];
      expect(sesiBerikutnyaSetelah(daftar, jumat)!.sirkelId, 's2');
      expect(sesiBerikutnyaSetelah(daftar, DateTime(2026, 11, 11)), isNull);

      final minggu = mingguDari(DateTime(2026, 11, 9)); // 9–15 Nov
      // Rabu 11 Nov bersesi → tetap Rabu; Jumat kosong → tanggal bersesi pertama (Rabu).
      expect(
        tanggalSetelahPindahMinggu(minggu, daftar, 3),
        DateTime(2026, 11, 11),
      );
      expect(
        tanggalSetelahPindahMinggu(minggu, daftar, 5),
        DateTime(2026, 11, 11),
      );
    });
  });
  group('Iterasi 5 (5-C4, 5-C5): KRS, notifikasi, sesi offline, penilaian', () {
    // Lebar satu kartu "Mata kuliahmu" + jaraknya (itemExtent di Beranda).
    // 9-C5: 140 → 188 (teks 164 + padding 24) pada skala 1,0. 9-C31: jaraknya
    // 12.
    const geserItemCarousel = 200.0;

    testWidgets('carousel berisi mata kuliah KRS + keterangan "KRS …"', (
      tester,
    ) async {
      await pasangShell(tester, const Size(360, 800));
      final carousel = find.byKey(BerandaScreen.kunciMataKuliah);
      await Scrollable.ensureVisible(tester.element(carousel), alignment: 0.5);
      await tester.pumpAndSettle();

      // Deretannya membangun item secara lazy: di 360 px hanya ±3 item yang
      // ada di pohon widget. Carousel digeser selebar satu item per langkah
      // sampai ujung, dan setiap mata kuliah yang pernah terbangun dicatat.
      final terlihat = <String>{};
      void catat() {
        for (final mk in {...DummyData.mataKuliahKrs, 'Struktur Data'}) {
          if (find
              .descendant(of: carousel, matching: find.text(mk))
              .evaluate()
              .isNotEmpty) {
            terlihat.add(mk);
          }
        }
      }

      catat();
      for (var i = 0; i < DummyData.mataKuliahKrs.length; i++) {
        await tester.drag(carousel, const Offset(-geserItemCarousel, 0));
        await tester.pumpAndSettle();
        catat();
      }

      expect(terlihat, DummyData.mataKuliahKrs.toSet());
      // Struktur Data (semester 2) tidak ada di KRS Nadia, jadi tidak pernah tampil.
      expect(terlihat, isNot(contains('Struktur Data')));
      expect(find.textContaining('KRS '), findsOneWidget);
    });

    testWidgets('sheet Atur hanya menampilkan mata kuliah KRS', (tester) async {
      await pasangShell(tester, const Size(360, 800));

      await Scrollable.ensureVisible(
        tester.element(find.text(BerandaStrings.atur)),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(BerandaStrings.atur));
      await tester.pumpAndSettle();

      expect(find.text(BerandaStrings.aturPesan), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(FilterChip),
        ),
        findsNWidgets(DummyData.mataKuliahKrs.length),
      );
      expect(
        find.widgetWithText(FilterChip, 'Pemrograman Mobile'),
        findsNothing,
      );
    });

    testWidgets('chip notifikasi memakai Badge angka belum dibaca', (
      tester,
    ) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const NotifikasiScreen()),
        ),
      );
      await tester.pumpAndSettle();
      final total = jumlahBelumDibaca(
        DummyData.notifikasi,
        KategoriNotifikasi.semua,
      );

      final chipSemua = find.widgetWithText(
        ChoiceChip,
        NotifikasiStrings.labelKategori(KategoriNotifikasi.semua),
      );
      expect(
        find.descendant(of: chipSemua, matching: find.byType(Badge)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: chipSemua, matching: find.text('$total')),
        findsOneWidget,
      );
      // Teks lama "Semua · N" tidak dipakai lagi.
      expect(find.textContaining(' · $total'), findsNothing);

      await tester.tap(find.byTooltip(NotifikasiStrings.tandaiSemuaDibaca));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: chipSemua, matching: find.byType(Badge)),
        findsNothing,
      );
    });

    Future<void> bukaSheetSesi(WidgetTester tester, String sirkelId) async {
      aturUkuran(tester, const Size(360, 800));
      final sirkel = DummyData.cariSirkel(sirkelId)!;
      final sesi = Sesi(
        sirkelId: sirkelId,
        waktu: DateTime.now().add(const Duration(days: 2)),
      );
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: TextButton(
                    onPressed: () =>
                        showSesiSheet(context, sirkel: sirkel, sesi: sesi),
                    child: const Text('buka'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'sheet offline: "Lihat denah" aktif walau sesi masih 2 hari lagi',
      (tester) async {
        // s2 offline di Perpustakaan Lt. 2.
        await bukaSheetSesi(tester, 's2');

        final tombol = tester.widget<FilledButton>(
          find.ancestor(
            of: find.text(SirkelSayaStrings.lihatDenah),
            matching: find.byWidgetPredicate((w) => w is FilledButton),
          ),
        );
        expect(tombol.onPressed, isNotNull);
        expect(
          find.text(SirkelSayaStrings.bantuanMasuk(batasMasukAwal.inMinutes)),
          findsNothing,
        );
        // Mentor tampil dengan hierarki baku (avatar + nama).
        final s2 = DummyData.cariSirkel('s2')!;
        expect(find.text(s2.mentor.nama), findsOneWidget);
      },
    );

    testWidgets(
      'kartu penilaian: beri 4 bintang → ulasan tersimpan, kartu hilang',
      (tester) async {
        final sesi = DummyData.sesiPerluDinilaiSejak(DateTime.now()).first;
        final sirkel = DummyData.cariSirkel(sesi.sirkelId)!;
        final jumlahAwal = DummyData.jumlahUlasan(sirkel.mentor.id);

        aturUkuran(tester, const Size(360, 800));
        await tester.pumpWidget(
          pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              home: const SirkelSayaScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 6-C3: kartu penilaian pindah ke tab Riwayat.
        await bukaTabRiwayat(tester);
        final pertanyaan = find.textContaining(
          'Bagaimana sesi ${sirkel.mataKuliah}',
        );
        expect(pertanyaan, findsOneWidget);
        await _ketuk(tester, find.text(SirkelSayaStrings.beriNilai));

        // 9-C5 (V1): Kirim tanpa bintang → galat di bawah bintang, sheet tetap
        // terbuka dan tidak ada yang tersimpan (dulu tombolnya nonaktif).
        final kirim = find.widgetWithText(
          FilledButton,
          SirkelSayaStrings.kirim,
        );
        await tester.tap(kirim);
        await tester.pumpAndSettle();
        expect(find.text(SirkelSayaStrings.bintangWajib), findsOneWidget);
        expect(find.byType(BottomSheet), findsOneWidget);
        expect(DummyData.jumlahUlasan(sirkel.mentor.id), jumlahAwal);

        await tester.tap(find.byTooltip(SirkelSayaStrings.labelBintang(4)));
        await tester.pumpAndSettle();
        expect(find.text(SirkelSayaStrings.bintangWajib), findsNothing);
        await tester.enterText(find.byType(TextField), 'Penjelasannya runtut.');
        await tester.tap(kirim);
        await tester.pumpAndSettle();

        expect(
          find.text(SirkelSayaStrings.terimaKasihPenilaian),
          findsOneWidget,
        );
        expect(pertanyaan, findsNothing);
        expect(DummyData.jumlahUlasan(sirkel.mentor.id), jumlahAwal + 1);
        final terbaru = DummyData.ulasanMentor(sirkel.mentor.id).first;
        expect(terbaru.bintang, 4);
        expect(terbaru.komentar, 'Penjelasannya runtut.');
      },
    );
  });
  group('Iterasi 5 (5-C7): detail interaksi jadwal, penilaian, notifikasi', () {
    Future<void> pasangJadwal(WidgetTester tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const SirkelSayaScreen()),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// Kotak pil penanda tanggal di layar (9-C8: PilKolom).
    Rect kotakPil(WidgetTester tester) => tester.getRect(
      find.descendant(
        of: find.byKey(SirkelSayaScreen.kunciPilTanggal),
        matching: find.byKey(PilMeleleh.kunciPil),
      ),
    );

    testWidgets(
      'memilih Kamis: pil bergeser ke Kamis dan daftar berisi sesinya',
      (tester) async {
        final kamis = mingguDari(DateTime.now())[3];
        final sesiKamis = DummyData.jadwalPengguna()
            .where((s) => tanggalSama(s.waktu, kamis))
            .toList();

        await pasangJadwal(tester);
        await tester.tap(find.text(namaHariSingkat(kamis)));
        await tester.pumpAndSettle();

        expect(
          kotakPil(tester).center.dx,
          closeTo(tester.getCenter(find.text(namaHariSingkat(kamis))).dx, 1),
        );
        expect(find.text(formatTanggalPanjang(kamis)), findsOneWidget);
        expect(find.byType(SesiCard), findsNWidgets(sesiKamis.length));

        final senin = mingguDari(DateTime.now()).first;
        await tester.tap(find.text(namaHariSingkat(senin)));
        await tester.pumpAndSettle();
        expect(
          kotakPil(tester).center.dx,
          closeTo(tester.getCenter(find.text(namaHariSingkat(senin))).dx, 1),
        );
      },
    );

    testWidgets('panah minggu berikutnya: strip berganti ke minggu depan', (
      tester,
    ) async {
      final depan = mingguDari(DateTime.now().add(const Duration(days: 7)));

      await pasangJadwal(tester);
      await tester.tap(find.byTooltip(SirkelSayaStrings.mingguBerikutnya));
      await tester.pumpAndSettle();

      expect(
        find.text(
          SirkelSayaStrings.rentangMinggu(
            formatTanggalBulan(depan.first),
            formatTanggalBulan(depan.last),
          ),
        ),
        findsOneWidget,
      );
      // Setelah animasi geser selesai hanya satu strip (satu pil) tersisa.
      expect(find.byKey(SirkelSayaScreen.kunciPilTanggal), findsOneWidget);
    });

    testWidgets('bintang terisi berurutan sampai bintang yang diketuk', (
      tester,
    ) async {
      await pasangJadwal(tester);
      await bukaTabRiwayat(tester);
      await _ketuk(tester, find.text(SirkelSayaStrings.beriNilai));

      final sheet = find.byType(BottomSheet);
      Finder bintang(IconData ikon) =>
          find.descendant(of: sheet, matching: find.byIcon(ikon));

      await tester.tap(find.byTooltip(SirkelSayaStrings.labelBintang(3)));
      await tester.pumpAndSettle();
      expect(bintang(Icons.star_rounded), findsNWidgets(3));
      expect(bintang(Icons.star_outline_rounded), findsNWidgets(2));

      await tester.tap(find.byTooltip(SirkelSayaStrings.labelBintang(1)));
      await tester.pumpAndSettle();
      expect(bintang(Icons.star_rounded), findsOneWidget);
      // Denyut bintang sudah kembali ke ukuran normal.
      for (final s in tester.widgetList<AnimatedScale>(
        find.descendant(of: sheet, matching: find.byType(AnimatedScale)),
      )) {
        expect(s.scale, 1);
      }
    });

    testWidgets('tandai semua dibaca: titik & latar belum-dibaca memudar', (
      tester,
    ) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const NotifikasiScreen()),
        ),
      );
      await tester.pumpAndSettle();

      double opasitasTitik() => tester
          .widgetList<AnimatedOpacity>(find.byType(AnimatedOpacity))
          .map((o) => o.opacity)
          .reduce((a, b) => a > b ? a : b);
      expect(opasitasTitik(), 1);

      await tester.tap(find.byTooltip(NotifikasiStrings.tandaiSemuaDibaca));
      await tester.pumpAndSettle();

      expect(opasitasTitik(), 0);
      expect(DummyData.notifikasi.any((n) => n.belumDibaca), isFalse);
      // Badge angka pada chip hilang lewat AnimatedSwitcher.
      expect(find.byType(Badge), findsNothing);
    });
  });
  group('Iterasi 6 (6-C1): MultiProvider & pengaturan', () {
    test(
      'PengaturanProvider: pengingat default 15, dibatasi 5–60, tersimpan',
      () {
        final pengaturan = PengaturanProvider();
        var berubah = 0;
        pengaturan.addListener(() => berubah++);

        expect(pengaturan.pengingatMenit, PengaturanProvider.pengingatBawaan);
        expect(pengaturan.pengingatMenit, 15);
        expect(pengaturan.notifikasiAktif, isTrue);

        pengaturan.aturPengingatMenit(30);
        expect(pengaturan.pengingatMenit, 30);
        expect(berubah, 1);
        // Nilai sama tidak memicu pembaruan.
        pengaturan.aturPengingatMenit(30);
        expect(berubah, 1);

        pengaturan.aturPengingatMenit(90);
        expect(pengaturan.pengingatMenit, PengaturanProvider.pengingatMaksimal);
        pengaturan.aturPengingatMenit(1);
        expect(pengaturan.pengingatMenit, PengaturanProvider.pengingatMinimal);

        pengaturan.aturNotifikasiAktif(false);
        expect(pengaturan.notifikasiAktif, isFalse);
      },
    );

    testWidgets(
      'pengingat & mode tema disimpan di provider yang sama untuk semua layar',
      (tester) async {
        await pasangShell(tester, const Size(360, 800));
        providerDari<PengaturanProvider>(tester).aturPengingatMenit(45);
        await tester.pumpAndSettle();

        // Pindah tab tidak mengubah nilainya (provider di atas MaterialApp).
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(ShellStrings.jelajah),
          ),
        );
        await tester.pumpAndSettle();
        expect(providerDari<PengaturanProvider>(tester).pengingatMenit, 45);
      },
    );

    testWidgets(
      'SirkelApp: themeMode MaterialApp mengikuti PengaturanProvider',
      (tester) async {
        await tester.pumpWidget(const SirkelApp());
        ThemeMode mode() =>
            tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;
        expect(mode(), ThemeMode.light);

        providerDari<PengaturanProvider>(tester).aturModeTema(ThemeMode.dark);
        await tester.pump();
        expect(mode(), ThemeMode.dark);

        // Biarkan timer Splash selesai agar tidak ada timer tertunda.
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'SirkelApp dibuka belum masuk: Splash → Onboarding, pengguna null',
      (tester) async {
        await tester.pumpWidget(const SirkelApp());
        expect(providerDari<AuthProvider>(tester).pengguna, isNull);

        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        expect(find.byType(OnboardingScreen), findsOneWidget);
        expect(providerDari<AuthProvider>(tester).sudahMasuk, isFalse);
      },
    );

    testWidgets(
      'tab Beranda & Profil const: data tetap berubah lewat provider',
      (tester) async {
        await pasangShell(tester, const Size(360, 800));
        final shell = tester.widget<IndexedStack>(
          find.byType(IndexedStack).first,
        );
        // Beranda tidak lagi dibuat ulang setiap build (trik lama dihapus).
        // 9-C28: setiap tab dibungkus wadah pintasannya.
        expect(
          shell.children.first,
          isA<WadahPintasan>().having(
            (w) => w.child,
            'child',
            isA<BerandaScreen>(),
          ),
        );

        providerDari<AuthProvider>(tester).ubahNama('Zahra Dewi');
        await tester.pumpAndSettle();
        expect(find.text('Zahra'), findsOneWidget);
      },
    );
  });
  group('Iterasi 6 (6-C5): sheet penilaian aman keyboard', () {
    testWidgets(
      '915×412 + keyboard: kolom komentar terlihat, tombol Kirim terjangkau',
      (tester) async {
        aturUkuran(tester, _hpLandscape);
        await tester.pumpWidget(
          pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              home: const SirkelSayaScreen(),
            ),
          ),
        );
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

        await bukaTabRiwayat(tester);
        await ketuk(find.text(SirkelSayaStrings.beriNilai));
        _aturKeyboardTiruan(tester);
        await tester.pumpAndSettle();
        final batasKeyboard = _hpLandscape.height - _tinggiKeyboardLandscape;

        await ketuk(find.byTooltip(SirkelSayaStrings.labelBintang(5)));
        final kolom = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(TextField),
        );
        await ketuk(kolom);
        final teks = find.descendant(
          of: kolom,
          matching: find.byType(EditableText),
        );
        expect(tester.widget<EditableText>(teks).focusNode.hasFocus, isTrue);
        final kotak = tester.getRect(teks);
        expect(kotak.top, greaterThanOrEqualTo(0));
        expect(kotak.center.dy, lessThanOrEqualTo(batasKeyboard));

        final kirim = find.widgetWithText(
          FilledButton,
          SirkelSayaStrings.kirim,
        );
        await Scrollable.ensureVisible(tester.element(kirim), alignment: 0.5);
        await tester.pumpAndSettle();
        expect(tester.getRect(kirim).bottom, lessThanOrEqualTo(batasKeyboard));
        await tester.tap(kirim);
        await tester.pumpAndSettle();

        expect(
          find.text(SirkelSayaStrings.terimaKasihPenilaian),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Iterasi 6 (6-C2): Drawer, Pengaturan, Bantuan, Tentang', () {
    /// MainShell dengan semua route aplikasi (kecuali Splash sebagai "/").
    Future<void> pasangShellLengkap(WidgetTester tester, Size ukuran) async {
      aturUkuran(tester, ukuran);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: const MainShell(),
            routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> bukaDrawer(WidgetTester tester) async {
      await tester.tap(find.byTooltip(ShellStrings.menu));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationDrawer), findsOneWidget);
    }

    testWidgets('ikon menu Beranda membuka Drawer berisi kepala akun', (
      tester,
    ) async {
      await pasangShellLengkap(tester, const Size(360, 800));
      await bukaDrawer(tester);

      final drawer = find.byType(NavigationDrawer);
      Finder di(String teks) =>
          find.descendant(of: drawer, matching: find.text(teks));
      expect(di('Nadia Putri'), findsOneWidget);
      expect(
        find.descendant(
          of: drawer,
          matching: labelStatus(ProfilStrings.peranPeserta),
        ),
        findsOneWidget,
      );
      for (final label in [
        ShellStrings.sirkelSaya,
        ShellStrings.simpanan,
        ShellStrings.pengaturan,
        ShellStrings.panduan,
        ShellStrings.bantuan,
        ShellStrings.tentang,
        ShellStrings.keluar,
      ]) {
        expect(di(label), findsOneWidget, reason: label);
      }
    });

    testWidgets('item Drawer menavigasi ke route yang benar', (tester) async {
      await pasangShellLengkap(tester, const Size(360, 800));
      final tujuan = <(String, Type)>[
        (ShellStrings.sirkelSaya, SirkelSayaScreen),
        (ShellStrings.simpanan, SimpananScreen),
        (ShellStrings.pengaturan, PengaturanScreen),
        (ShellStrings.bantuan, BantuanScreen),
        (ShellStrings.tentang, TentangScreen),
      ];
      for (final (label, tipe) in tujuan) {
        await bukaDrawer(tester);
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationDrawer),
            matching: find.text(label),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(tipe), findsOneWidget, reason: label);
        expect(find.byType(NavigationDrawer), findsNothing);
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('layar lebar: ikon menu di rail membuka Drawer', (
      tester,
    ) async {
      await pasangShellLengkap(tester, const Size(1280, 800));
      expect(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.byTooltip(ShellStrings.menu),
        ),
        findsOneWidget,
      );
      await bukaDrawer(tester);
    });

    testWidgets(
      'Keluar dari Drawer: konfirmasi, Batal tetap, Keluar ke Masuk',
      (tester) async {
        await pasangShellLengkap(tester, const Size(360, 800));
        Future<void> ketukKeluar() async {
          await bukaDrawer(tester);
          await tester.tap(
            find.descendant(
              of: find.byType(NavigationDrawer),
              matching: find.text(ShellStrings.keluar),
            ),
          );
          await tester.pumpAndSettle();
        }

        await ketukKeluar();
        expect(find.text(ProfilStrings.keluarJudul), findsOneWidget);
        await tester.tap(find.text(ProfilStrings.batal));
        await tester.pumpAndSettle();
        expect(find.byType(MainShell), findsOneWidget);
        expect(providerDari<AuthProvider>(tester).sudahMasuk, isTrue);

        await ketukKeluar();
        await tester.tap(find.widgetWithText(TextButton, ProfilStrings.keluar));
        await tester.pumpAndSettle();
        expect(find.byType(MasukScreen), findsOneWidget);
        expect(providerDari<AuthProvider>(tester).pengguna, isNull);
      },
    );

    /// Layar Pengaturan dengan MaterialApp yang themeMode-nya dari provider.
    Future<void> pasangPengaturan(WidgetTester tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          Builder(
            builder: (context) => MaterialApp(
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: context.watch<PengaturanProvider>().modeTema,
              home: const PengaturanScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('Radio tema mengubah themeMode secara langsung', (
      tester,
    ) async {
      await pasangPengaturan(tester);
      Brightness kecerahan() =>
          Theme.of(tester.element(find.byType(PengaturanScreen))).brightness;
      // 9-C27: pilihannya di sheet.
      expect(find.byType(RadioListTile<ThemeMode>), findsNothing);
      await _bukaBarisC27(tester, PengaturanStrings.tema);
      expect(find.byType(RadioListTile<ThemeMode>), findsNWidgets(3));
      expect(kecerahan(), Brightness.light);

      await tester.tap(find.text(PengaturanStrings.gelap));
      await tester.pumpAndSettle();
      expect(providerDari<PengaturanProvider>(tester).modeTema, ThemeMode.dark);
      expect(kecerahan(), Brightness.dark);

      await tester.tap(
        find.widgetWithText(
          RadioListTile<ThemeMode>,
          PengaturanStrings.ikutiSistem,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        providerDari<PengaturanProvider>(tester).modeTema,
        ThemeMode.system,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('Slider pengingat tersimpan, nonaktif saat Switch mati', (
      tester,
    ) async {
      await pasangPengaturan(tester);
      // 9-C27: slidernya di sheet.
      await _bukaBarisC27(tester, PengaturanStrings.pengingatSesi);
      Slider slider() => tester.widget<Slider>(find.byType(Slider));
      expect(slider().min, 5);
      expect(slider().max, 60);
      expect(slider().divisions, 11);

      slider().onChanged!(30);
      await tester.pumpAndSettle();
      expect(providerDari<PengaturanProvider>(tester).pengingatMenit, 30);
      expect(find.text(PengaturanStrings.ingatkan(30)), findsOneWidget);
      // Pengingat sesi di Notifikasi memakai nilai ini.
      final pengingat = DummyData.notifikasi.firstWhere(
        (n) => n.id == DummyData.idPengingatSesi,
      );
      expect(pengingat.teks, contains('30 menit'));

      await _ketuk(
        tester,
        find.widgetWithText(SwitchListTile, PengaturanStrings.ingatkanSaya),
      );
      expect(providerDari<PengaturanProvider>(tester).notifikasiAktif, isFalse);
      expect(slider().onChanged, isNull);
      // Pengingat dimatikan → tidak ada pengingat sesi di Notifikasi.
      expect(
        DummyData.notifikasi.any((n) => n.id == DummyData.idPengingatSesi),
        isFalse,
      );
    });

    testWidgets('Bantuan: ExpansionTile membuka jawaban; Tentang: nama tim', (
      tester,
    ) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const BantuanScreen()),
        ),
      );
      const faq = PengaturanStrings.faq;
      expect(faq.length, inInclusiveRange(6, 8));
      expect(find.byType(ExpansionTile), findsWidgets);
      expect(find.text(faq.first.$2), findsNothing);
      await tester.tap(find.text(faq.first.$1));
      await tester.pumpAndSettle();
      expect(find.text(faq.first.$2), findsOneWidget);

      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const TentangScreen()),
        ),
      );
      await tester.pumpAndSettle();
      // ListView lazy: kartu di bawah lipatan dibangun setelah digulir.
      await tester.scrollUntilVisible(
        find.text(PengaturanStrings.sdgJudul),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(PengaturanStrings.sdgJudul), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(PengaturanStrings.timNama),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(PengaturanStrings.timNama), findsOneWidget);
    });
  });

  group('Iterasi 6 (6-C3): Sirkel Saya dengan TabBar', () {
    Future<void> pasangSirkelSaya(WidgetTester tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const SirkelSayaScreen()),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('tiga tab: Jadwal (strip), Diikuti (kartu), Riwayat', (
      tester,
    ) async {
      await pasangSirkelSaya(tester);
      expect(find.byType(TabBar), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is SegmentedButton), findsNothing);
      // Jadwal: strip minggu dengan pil tanggal terpilih.
      expect(find.byKey(SirkelSayaScreen.kunciPilTanggal), findsOneWidget);

      final mendatang = DummyData.sirkelDiikuti
          .where((s) => !s.sudahSelesai(DateTime.now()))
          .length;
      await tester.tap(find.text(SirkelSayaStrings.diikuti(mendatang)));
      await tester.pumpAndSettle();
      expect(find.byKey(SirkelSayaScreen.kunciPilTanggal), findsNothing);
      expect(find.byType(SirkelCard), findsWidgets);
      expect(find.text('Limit & Turunan'), findsOneWidget);

      await bukaTabRiwayat(tester);
      // Riwayat Nadia: s8 yang sudah selesai, berlabel "Selesai".
      expect(find.text('Flowchart & Pseudocode'), findsOneWidget);
      expect(labelStatus(SirkelStrings.selesai), findsOneWidget);
      expect(find.text(SirkelSayaStrings.beriNilai), findsOneWidget);
    });

    testWidgets('Diikuti: sirkel buatan sendiri berlabel "Kamu mentor"', (
      tester,
    ) async {
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      final besok = DateTime.now().add(const Duration(days: 3));
      DummyData.tambahSirkel(
        mataKuliah: 'Kalkulus I',
        judul: 'Integral Parsial',
        deskripsi: 'Latihan integral parsial bersama-sama.',
        mode: ModeBelajar.online,
        lokasi: 'Zoom',
        waktuMulai: DateTime(besok.year, besok.month, besok.day, 7),
        kuota: 6,
        cover: DummyData.cariSirkel('s1')!.cover,
      );
      await pasangSirkelSaya(tester);
      await tester.tap(find.textContaining('Diikuti ('));
      await tester.pumpAndSettle();

      // SliverList membangun kartu secara lazy: gulir dulu sampai terlihat.
      // 9-C7: area gulir isi tab = CustomScrollView di dalam TabBarView.
      await tester.scrollUntilVisible(
        find.text('Integral Parsial'),
        300,
        scrollable: find
            .descendant(
              of: find.descendant(
                of: find.byType(TabBarView),
                matching: find.byType(CustomScrollView),
              ),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      final kartu = find.ancestor(
        of: find.text('Integral Parsial'),
        matching: find.byType(SirkelCard),
      );
      expect(
        find.descendant(
          of: kartu,
          matching: find.text(SirkelSayaStrings.kamuMentor),
        ),
        findsOneWidget,
      );
      // Sirkel yang hanya diikuti sebagai peserta tidak berlabel.
      expect(find.text(SirkelSayaStrings.kamuMentor), findsOneWidget);
    });

    testWidgets('Riwayat: Beri nilai menyimpan ulasan lalu tampil "Nilaimu"', (
      tester,
    ) async {
      final s8 = DummyData.cariSirkel('s8')!;
      final jumlahAwal = DummyData.jumlahUlasan(s8.mentor.id);
      await pasangSirkelSaya(tester);
      await bukaTabRiwayat(tester);

      await _ketuk(tester, find.text(SirkelSayaStrings.beriNilai));
      await tester.tap(find.byTooltip(SirkelSayaStrings.labelBintang(5)));
      await tester.pump();
      await tester.tap(
        find.widgetWithText(FilledButton, SirkelSayaStrings.kirim),
      );
      await tester.pumpAndSettle();

      expect(DummyData.jumlahUlasan(s8.mentor.id), jumlahAwal + 1);
      expect(find.text(SirkelSayaStrings.beriNilai), findsNothing);
      expect(find.text(SirkelSayaStrings.nilaimu), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(5));
    });
  });

  group('Iterasi 6 (6-C4): Beranda, rail khusus mentor, sheet → denah', () {
    Future<void> pasangRail(WidgetTester tester) async {
      aturUkuran(tester, const Size(1280, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: const MainShell(initialIndex: MainShell.tabJelajah),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder tombolBuatRail() => find.descendant(
      of: find.byType(NavigationRail),
      matching: find.byType(FloatingActionButton),
    );

    // 7-J1: tombol Buat sirkel pindah ke FAB Jelajah di semua ukuran, jadi
    // rail tidak punya tombol itu untuk peserta maupun mentor.
    testWidgets('rail: tanpa tombol Buat sirkel untuk peserta maupun mentor', (
      tester,
    ) async {
      await pasangRail(tester);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(tombolBuatRail(), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await pasangRail(tester);
      expect(tombolBuatRail(), findsNothing);
      // FAB-nya ada di Jelajah (di luar rail).
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('sheet sesi offline: "Lihat denah" membuka layar denah', (
      tester,
    ) async {
      aturUkuran(tester, const Size(360, 800));
      final s2 = DummyData.cariSirkel('s2')!;
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: {AppRoutes.denah: (_) => const DenahScreen()},
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: TextButton(
                    onPressed: () =>
                        showSesiSheet(context, sirkel: s2, sesi: s2.sesi),
                    child: const Text('buka'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(SirkelSayaStrings.lihatDenah));
      await tester.pumpAndSettle();

      expect(find.byType(DenahScreen), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text(s2.lokasi),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Beranda: rekomendasi hanya mata kuliah KRS, belum diikuti', (
      tester,
    ) async {
      await pasangShell(tester, const Size(360, 800));
      final krs = DummyData.akademikAktif().krs;
      final kartu = tester.widgetList<SirkelCard>(
        find.descendant(
          of: find.byType(BerandaScreen),
          matching: find.byType(SirkelCard),
        ),
      );
      for (final k in kartu) {
        expect(krs, contains(k.sirkel.mataKuliah));
        expect(DummyData.sudahGabung(k.sirkel.id), isFalse);
      }
      final harapan = DummyData.sirkelMendatang()
          .where(
            (s) =>
                krs.contains(s.mataKuliah) &&
                !DummyData.sudahGabung(s.id) &&
                !s.penuh,
          )
          .isEmpty;
      if (harapan) {
        expect(
          find.text(BerandaStrings.rekomendasiKosongJudul),
          findsOneWidget,
        );
      }
    });
  });

  group('6.5 (6-C6): konsistensi tampilan', () {
    testWidgets('SesiCard offline: "Lihat denah" langsung membuka denah', (
      tester,
    ) async {
      aturUkuran(tester, const Size(360, 800));
      final s3 = DummyData.cariSirkel('s3')!;
      var sheetDibuka = 0;
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: {AppRoutes.denah: (_) => const DenahScreen()},
            home: Scaffold(
              body: SesiCard(
                sirkel: s3,
                sesi: s3.sesi,
                sekarang: s3.waktuMulai.subtract(const Duration(days: 2)),
                onAksi: () => sheetDibuka++,
              ),
            ),
          ),
        ),
      );
      expect(find.text(SirkelSayaStrings.lihatDenah), findsOneWidget);
      await tester.tap(find.text(SirkelSayaStrings.lihatDenah));
      await tester.pumpAndSettle();

      expect(find.byType(DenahScreen), findsOneWidget);
      expect(sheetDibuka, 0);
    });

    testWidgets('HariIniCard Beranda: aksi sama dengan SesiCard', (
      tester,
    ) async {
      aturUkuran(tester, const Size(360, 800));
      final s3 = DummyData.cariSirkel('s3')!; // offline
      final s1 = DummyData.cariSirkel('s1')!; // online
      var sheetDibuka = 0;
      Widget kartu(Sirkel sirkel, DateTime sekarang) => HariIniCard(
        sirkel: sirkel,
        sesi: sirkel.sesi,
        label: BerandaStrings.hariIni,
        sekarang: sekarang,
        onBukaSesi: () => sheetDibuka++,
      );
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: {AppRoutes.denah: (_) => const DenahScreen()},
            home: Scaffold(
              body: ListView(
                children: [
                  kartu(s1, s1.waktuMulai.subtract(const Duration(days: 2))),
                  kartu(s3, s3.waktuMulai.subtract(const Duration(days: 2))),
                ],
              ),
            ),
          ),
        ),
      );
      // Widget aksi yang sama dengan SesiCard (TombolAksiSesi).
      expect(find.byType(TombolAksiSesi), findsNWidgets(2));
      expect(find.text(SirkelSayaStrings.detailSesi), findsOneWidget);
      expect(find.text(SirkelSayaStrings.lihatDenah), findsOneWidget);

      await tester.tap(find.text(SirkelSayaStrings.detailSesi));
      await tester.pump();
      expect(sheetDibuka, 1);

      await tester.tap(find.text(SirkelSayaStrings.lihatDenah));
      await tester.pumpAndSettle();
      expect(find.byType(DenahScreen), findsOneWidget);
      expect(sheetDibuka, 1);
    });

    testWidgets('SesiCard: "Sedang berlangsung" memakai LabelStatus', (
      tester,
    ) async {
      aturUkuran(tester, const Size(360, 800));
      final s1 = DummyData.cariSirkel('s1')!;
      final mulai = DateTime.now().subtract(const Duration(minutes: 10));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: SesiCard(
                sirkel: s1,
                sesi: Sesi(sirkelId: 's1', waktu: mulai),
                sekarang: DateTime.now(),
                onAksi: () {},
              ),
            ),
          ),
        ),
      );
      expect(labelStatus(SirkelStrings.sedangBerlangsung), findsOneWidget);
      expect(find.text(SirkelSayaStrings.masukSesi), findsOneWidget);
    });

    testWidgets('kolom komentar Penilaian punya ikon awalan & penghitung', (
      tester,
    ) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const SirkelSayaScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await bukaTabRiwayat(tester);
      await _ketuk(tester, find.text(SirkelSayaStrings.beriNilai));

      final kolom = tester.widget<TextField>(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(TextField),
        ),
      );
      expect(kolom.decoration!.labelText, SirkelSayaStrings.komentarOpsional);
      // 9-R6: ikon kolom beberapa baris digambar sejajar baris pertama.
      final ikon = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byIcon(Icons.chat_bubble_outline),
      );
      expect(ikon, findsOneWidget);
      final kotakKolom = tester.getRect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(TextFormField),
        ),
      );
      expect(
        tester.getCenter(ikon).dy,
        lessThan(kotakKolom.top + kotakKolom.height / 2),
      );
      expect(kolom.maxLength, 200);
    });

    testWidgets('kepala Drawer memakai LabelStatus (Peserta/Menunggu)', (
      tester,
    ) async {
      await pasangShell(tester, const Size(360, 800));
      await tester.tap(find.byTooltip(ShellStrings.menu));
      await tester.pumpAndSettle();
      final label = tester.widget<LabelStatus>(
        find.descendant(
          of: find.byType(AppDrawer),
          matching: find.byType(LabelStatus),
        ),
      );
      expect(label.jenis, JenisStatus.peserta);
      expect(find.byIcon(Icons.person_outline), findsWidgets);
    });

    test('jadwal memakai format tanggal & jam bersama (waktu_data)', () {
      final rabu = DateTime(2026, 11, 4, 16);
      final minggu = DateTime(2026, 11, 1);
      expect(BerandaScreen.labelSesi(rabu, minggu), 'RABU, 4 NOV');
      expect(formatTanggalBulan(rabu), '4 Nov');
      expect(formatJamMenit(rabu), '16.00');
      const lima = Duration(minutes: 5);
      expect(sesiBerlangsung(rabu, rabu.add(lima)), isTrue);
      expect(sesiBerlangsung(rabu, rabu.subtract(lima)), isFalse);
    });
  });

  group('Iterasi 7 (7-C1): kartu Mata kuliahmu tanpa jalan buntu', () {
    Future<MainShellState> pasangShellMk(WidgetTester tester) async {
      await pasangShell(tester, const Size(360, 800));
      return tester.state<MainShellState>(find.byType(MainShell));
    }

    testWidgets('akun TI 241100123: ringkasan kartu cocok dengan data', (
      tester,
    ) async {
      daftarAkunTi2024();
      await pasangShellMk(tester);
      final carousel = find.byKey(BerandaScreen.kunciMataKuliah);
      for (final mk in DummyData.mataKuliahKrs.take(2)) {
        final n = jumlahSirkelMk(mk);
        final m = jumlahMateriMk(mk);
        // 9-C5: ringkasan dipecah "N sirkel" dan "N materi" (berikon).
        final harapan = n == 0 && m == 0
            ? [BerandaStrings.belumAdaSirkel]
            : [BerandaStrings.jumlahSirkel(n), BerandaStrings.jumlahMateri(m)];
        final kartu = find
            .ancestor(
              of: find.descendant(of: carousel, matching: find.text(mk)),
              matching: find.byType(Column),
            )
            .first;
        for (final teks in harapan) {
          expect(
            find.descendant(of: kartu, matching: find.text(teks)),
            findsOneWidget,
            reason: '$mk: $teks',
          );
        }
      }
    });

    testWidgets(
      'mata kuliah bersirkel: sheet → Lihat sirkel → Jelajah ber-InputChip; '
      'Lihat materi → tab Materi dengan DropdownMenu terisi',
      (tester) async {
        daftarAkunTi2024();
        final mk = DummyData.mataKuliahKrs.firstWhere(
          (m) => jumlahSirkelMk(m) > 0 && jumlahMateriMk(m) > 0,
        );
        final shell = await pasangShellMk(tester);

        await ketukKartuMataKuliah(tester, mk);
        expect(find.text(BerandaStrings.lihatMateri), findsOneWidget);
        await tester.tap(
          find.text(BerandaStrings.lihatSirkel(jumlahSirkelMk(mk))),
        );
        await tester.pumpAndSettle();
        expect(shell.indexAktif, MainShell.tabJelajah);
        expect(find.widgetWithText(InputChip, mk), findsOneWidget);
        final kartu = tester.widgetList<SirkelCard>(
          find.descendant(
            of: find.byType(JelajahScreen),
            matching: find.byType(SirkelCard),
          ),
        );
        expect(kartu, isNotEmpty);
        for (final k in kartu) {
          expect(k.sirkel.mataKuliah, mk);
        }

        // Kembali ke Beranda, lalu "Lihat materi".
        shell.pindahTab(MainShell.tabBeranda);
        await tester.pumpAndSettle();
        await ketukKartuMataKuliah(tester, mk);
        await tester.tap(find.text(BerandaStrings.lihatMateri));
        await tester.pumpAndSettle();
        expect(shell.indexAktif, MainShell.tabMateri);
        final materi = providerDari<MateriProvider>(tester);
        expect(materi.filterMataKuliah, mk);
        expect(materi.hanyaKrs, isFalse);
        // Ruang Materi sudah terbangun di IndexedStack, tetapi kolomnya ikut
        // terisi dari filter provider.
        final dropdown = tester.widget<DropdownMenu<String>>(
          find.descendant(
            of: find.byType(RuangMateriScreen),
            matching: find.byType(DropdownMenu<String>),
          ),
        );
        expect(dropdown.controller?.text, mk);
        final kartuMateri = tester.widgetList<MateriCard>(
          find.descendant(
            of: find.byType(RuangMateriScreen),
            matching: find.byType(MateriCard),
          ),
        );
        expect(kartuMateri, isNotEmpty);
        for (final k in kartuMateri) {
          expect(k.materi.mataKuliah, mk);
        }
      },
    );

    testWidgets(
      'mata kuliah tanpa sirkel & materi: pesan + "Jelajahi sirkel lain" '
      '(aksi peran sesuai syarat)',
      (tester) async {
        daftarAkunTi2024();
        final mk = DummyData.mataKuliahKrs.firstWhere(
          (m) => jumlahSirkelMk(m) == 0 && jumlahMateriMk(m) == 0,
        );
        final shell = await pasangShellMk(tester);
        await ketukKartuMataKuliah(tester, mk);

        expect(find.text(BerandaStrings.mataKuliahKosongPesan), findsOneWidget);
        expect(find.text(BerandaStrings.lihatMateri), findsNothing);
        // Aksi tambahan hanya bila lolos syarat mentor mata kuliah itu.
        final lolos = DummyData.cekSyaratMentor(mk).lolos;
        expect(
          find.widgetWithText(TextButton, JelajahStrings.jadiMentor),
          lolos ? findsOneWidget : findsNothing,
        );

        await tester.tap(
          find.widgetWithText(
            OutlinedButton,
            BerandaStrings.jelajahiSirkelLain,
          ),
        );
        await tester.pumpAndSettle();
        expect(shell.indexAktif, MainShell.tabJelajah);
        expect(find.byType(InputChip), findsNothing);
        expect(
          find.descendant(
            of: find.byType(JelajahScreen),
            matching: find.byType(SirkelCard),
          ),
          findsWidgets,
        );
      },
    );

    testWidgets('rekomendasi kosong (data uji) → "Lihat semua sirkel"', (
      tester,
    ) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          ChangeNotifierProvider<SirkelProvider>(
            create: (_) => _SirkelTanpaRekomendasi(),
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const MainShell(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final aksi = find.widgetWithText(
        OutlinedButton,
        BerandaStrings.lihatSemuaSirkel,
      );
      expect(find.text(BerandaStrings.rekomendasiKosongJudul), findsOneWidget);
      await Scrollable.ensureVisible(tester.element(aksi), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(aksi);
      await tester.pumpAndSettle();
      expect(
        tester.state<MainShellState>(find.byType(MainShell)).indexAktif,
        MainShell.tabJelajah,
      );
      expect(_judulJelajah, findsOneWidget);
    });
  });

  group('Iterasi 7 (7-C2): panduan pengguna baru', () {
    Future<MainShellState> pasangLengkap(
      WidgetTester tester, {
      Size ukuran = const Size(360, 800),
    }) async {
      aturUkuran(tester, ukuran);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: const MainShell(),
            routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.state<MainShellState>(find.byType(MainShell));
    }

    Future<void> bukaPilihanPanduan(WidgetTester tester) async {
      await tester.tap(find.byTooltip(ShellStrings.menu).first);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationDrawer),
          matching: find.text(ShellStrings.panduan),
        ),
      );
      await tester.pumpAndSettle();
    }

    int halamanPanduan(WidgetTester tester) => tester
        .widget<PageIndicator>(
          find.descendant(
            of: find.byType(PanduanScreen),
            matching: find.byType(PageIndicator),
          ),
        )
        .currentIndex;

    testWidgets('Drawer → Panduan aplikasi: dua pilihan; "Panduan bergambar" '
        'membuka /panduan', (tester) async {
      await pasangLengkap(tester);
      await bukaPilihanPanduan(tester);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text(ShellStrings.turInteraktif), findsOneWidget);
      expect(find.text(ShellStrings.panduanBergambar), findsOneWidget);

      await tester.tap(find.text(ShellStrings.panduanBergambar));
      await tester.pumpAndSettle();
      expect(find.byType(PanduanScreen), findsOneWidget);
      expect(find.text(PengaturanStrings.judulPanduan), findsOneWidget);
    });

    testWidgets('Drawer → "Tur interaktif" memulai tur', (tester) async {
      await pasangLengkap(tester);
      await bukaPilihanPanduan(tester);
      await tester.tap(find.text(ShellStrings.turInteraktif));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text(TurStrings.sambutanJudul), findsOneWidget);
    });

    testWidgets('navigasi 5 langkah + indikator; Selesai menutup panduan', (
      tester,
    ) async {
      await pasangLengkap(tester);
      Navigator.of(tester.element(find.byType(MainShell)))
          .pushNamed(AppRoutes.panduan);
      await tester.pumpAndSettle();

      final jumlah = PengaturanStrings.langkahPanduanIsi.length;
      expect(jumlah, 5);
      Finder sebelumnya() =>
          find.widgetWithText(TextButton, PengaturanStrings.sebelumnya);
      expect(tester.widget<TextButton>(sebelumnya()).onPressed, isNull);
      for (var i = 0; i < jumlah; i++) {
        expect(halamanPanduan(tester), i);
        expect(
          find.text(PengaturanStrings.langkahPanduanIsi[i].$1),
          findsOneWidget,
        );
        if (i < jumlah - 1) {
          await tester.tap(
            find.widgetWithText(FilledButton, PengaturanStrings.berikutnya),
          );
          await tester.pumpAndSettle();
        }
      }
      expect(
        find.widgetWithText(FilledButton, PengaturanStrings.selesai),
        findsOneWidget,
      );
      await tester.tap(sebelumnya());
      await tester.pumpAndSettle();
      expect(halamanPanduan(tester), jumlah - 2);

      await tester.tap(
        find.widgetWithText(FilledButton, PengaturanStrings.berikutnya),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, PengaturanStrings.selesai),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PanduanScreen), findsNothing);
    });

    testWidgets('"Coba sekarang" di langkah 2 membuka tab Jelajah', (
      tester,
    ) async {
      final shell = await pasangLengkap(tester);
      await bukaPilihanPanduan(tester);
      await tester.tap(find.text(ShellStrings.panduanBergambar));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, PengaturanStrings.berikutnya),
      );
      await tester.pumpAndSettle();
      expect(halamanPanduan(tester), 1);

      final coba = find.descendant(
        of: find.byType(PanduanScreen),
        matching: find.text(PengaturanStrings.cobaSekarang),
      );
      // PageView juga membangun halaman tetangga; yang dipakai tombol di
      // halaman yang sedang tampil (pusatnya di dalam lebar layar).
      // 8.3b: gulir vertikal seperlunya (keepVisibleAtEnd tidak menggeser
      // PageView karena tombol sudah terlihat secara mendatar), baru ketuk.
      // 8-C4: di potret tombol kini selalu terlihat (lihat grup 8-C4), jadi
      // langkah ini tidak menggulir apa pun; dibiarkan untuk ukuran lain.
      final lebarLayar =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      final tampil = coba.evaluate().firstWhere((e) {
        final tengah = tester.getCenter(
          find.byElementPredicate((el) => el == e),
        );
        return tengah.dx > 0 && tengah.dx < lebarLayar;
      });
      await Scrollable.ensureVisible(
        tampil,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
      await tester.pumpAndSettle();
      await tester.tap(coba.hitTestable().first);
      await tester.pumpAndSettle();
      expect(find.byType(PanduanScreen), findsNothing);
      expect(shell.indexAktif, MainShell.tabJelajah);
      expect(_judulJelajah, findsOneWidget);
    });

    testWidgets('Bantuan → "Panduan pengguna baru" membuka Panduan', (
      tester,
    ) async {
      await pasangLengkap(tester);
      Navigator.of(tester.element(find.byType(MainShell)))
          .pushNamed(AppRoutes.bantuan);
      await tester.pumpAndSettle();
      await tester.tap(find.text(PengaturanStrings.panduanBaru));
      await tester.pumpAndSettle();
      expect(find.byType(PanduanScreen), findsOneWidget);
    });

    testWidgets(
      'kartu sambutan: akun baru setelah tur, hilang setelah ditutup; tidak '
      'untuk Nadia',
      (tester) async {
        await pasangLengkap(tester);
        expect(find.text(BerandaStrings.panduanSambutan), findsNothing);

        // Daftar lewat AuthProvider: selama tur (akunBaru) kartu belum tampil.
        final auth = providerDari<AuthProvider>(tester);
        final daftar = auth.daftar(
          nama: 'Uji Informatika',
          nim: '241100123',
          email: 'ti2024.uji@kampus.ac.id',
          kataSandi: 'rahasia1',
        );
        await tester.pump(auth.jedaProses);
        expect(await daftar, HasilDaftar.berhasil);
        await tester.pumpAndSettle();
        expect(auth.akunBaru, isTrue);
        expect(find.text(BerandaStrings.panduanSambutan), findsNothing);

        auth.selesaiTur();
        await tester.pumpAndSettle();
        expect(find.text(BerandaStrings.panduanSambutan), findsOneWidget);

        await tester.tap(find.byTooltip(BerandaStrings.tutupPanduan));
        await tester.pumpAndSettle();
        expect(find.text(BerandaStrings.panduanSambutan), findsNothing);
        expect(auth.tampilKartuPanduan, isFalse);
      },
    );

    testWidgets(
      'kartu sambutan: "Lihat panduan" membuka /panduan lalu hilang',
      (tester) async {
        daftarAkunTi2024();
        await pasangLengkap(tester);
        expect(find.text(BerandaStrings.panduanSambutan), findsOneWidget);
        await tester.tap(
          find.widgetWithText(TextButton, BerandaStrings.lihatPanduan),
        );
        await tester.pumpAndSettle();
        expect(find.byType(PanduanScreen), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text(BerandaStrings.panduanSambutan), findsNothing);
      },
    );
  });

  group('Iterasi 7 (7-C3): Consumer & Selector Notifikasi', () {
    testWidgets('lonceng = Selector<NotifikasiProvider, int>, chip = '
        'Consumer<NotifikasiProvider>; tandai semua menghilangkan badge', (
      tester,
    ) async {
      await pasangShell(tester, const Size(360, 800));
      expect(
        // 9-C8: jumlah belum dibaca (bukan hanya ada/tidak), agar lonceng
        // berayun setiap kabar bertambah.
        find.byWidgetPredicate((w) => w is Selector<NotifikasiProvider, int>),
        findsOneWidget,
      );
      expect(badgeTampil(tester), isTrue);

      await tester.tap(find.byIcon(Icons.notifications_outlined));
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate((w) => w is Consumer<NotifikasiProvider>),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip(NotifikasiStrings.tandaiSemuaDibaca));
      await tester.pumpAndSettle();
      // Badge.count chip hilang semua setelah ditandai dibaca.
      expect(
        tester
            .widgetList<Badge>(find.byType(Badge))
            .where((b) => b.isLabelVisible),
        isEmpty,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(badgeTampil(tester), isFalse);
    });
  });

  group('Iterasi 7 (7.3b): keadaan kosong Notifikasi beraksi', () {
    testWidgets('kategori kosong → "Lihat semua notifikasi" memilih Semua', (
      tester,
    ) async {
      // Data uji: akun baru dengan satu notifikasi kategori Akun saja.
      daftarAkunTi2024();
      DummyData.tambahNotifikasi(
        teks: 'Lencana baru: **Sirkel Pertama**.',
        pesan: const PesanSingkat.lencana('Sirkel Pertama'),
        jenis: JenisNotifikasi.lencana,
      );
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const NotifikasiScreen()),
        ),
      );
      await tester.pumpAndSettle();

      ChoiceChip chip(KategoriNotifikasi k) => tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, NotifikasiStrings.labelKategori(k)),
      );
      await tester.tap(
        find.widgetWithText(
          ChoiceChip,
          NotifikasiStrings.labelKategori(KategoriNotifikasi.sesi),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(NotifikasiStrings.kategoriKosongJudul), findsOneWidget);
      expect(chip(KategoriNotifikasi.sesi).selected, isTrue);

      await tester.tap(
        find.widgetWithText(
          OutlinedButton,
          NotifikasiStrings.lihatSemuaNotifikasi,
        ),
      );
      await tester.pumpAndSettle();
      expect(chip(KategoriNotifikasi.semua).selected, isTrue);
      expect(find.text(NotifikasiStrings.kategoriKosongJudul), findsNothing);
      expect(find.textContaining('Sirkel Pertama'), findsOneWidget);
    });

    testWidgets('semua kosong → "Jelajahi sirkel" membuka tab Jelajah', (
      tester,
    ) async {
      // Data uji: akun baru tanpa sirkel → tanpa pengingat & kabar apa pun.
      daftarAkunTi2024();
      expect(DummyData.notifikasi, isEmpty);
      await pasangShell(tester, const Size(360, 800));
      final shell = tester.state<MainShellState>(find.byType(MainShell));

      await tester.tap(find.byIcon(Icons.notifications_outlined));
      await tester.pumpAndSettle();
      expect(find.text(NotifikasiStrings.kosongJudul), findsOneWidget);
      // Aksi utama OutlinedButton, tanpa FilledButton di EmptyState.
      expect(
        find.descendant(
          of: find.byType(EmptyState),
          matching: find.byType(FilledButton),
        ),
        findsNothing,
      );

      await tester.tap(
        find.widgetWithText(OutlinedButton, NotifikasiStrings.jelajahiSirkel),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NotifikasiScreen), findsNothing);
      expect(shell.indexAktif, MainShell.tabJelajah);
      expect(_judulJelajah, findsOneWidget);
    });
  });

  group('Iterasi 7 (7-C4): audit akhir — Sirkel Saya tanpa jalan buntu', () {
    /// MainShell (akun aktif) dengan Sirkel Saya dibuka di atasnya, seperti
    /// dari Beranda atau Drawer. 7.4b: state MainShell diambil SEBELUM push,
    /// karena route di bawah route buram offstage dan finder bawaan
    /// melewatinya.
    Future<MainShellState> bukaSirkelSaya(WidgetTester tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: const MainShell(),
            routes: {AppRoutes.sirkelSaya: (_) => const SirkelSayaScreen()},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      Navigator.of(shell.context).pushNamed(AppRoutes.sirkelSaya);
      await tester.pumpAndSettle();
      expect(find.byType(SirkelSayaScreen), findsOneWidget);
      return shell;
    }

    /// Mengetuk "Cari sirkel" lalu memastikan Sirkel Saya tertutup dan tab
    /// Jelajah aktif.
    Future<void> cariSirkelMembukaJelajah(
      WidgetTester tester,
      MainShellState shell,
    ) async {
      final tombol = find.widgetWithText(
        OutlinedButton,
        SirkelSayaStrings.cariSirkel,
      );
      expect(tombol, findsOneWidget);
      await _ketuk(tester, tombol);
      expect(find.byType(SirkelSayaScreen), findsNothing);
      expect(shell.indexAktif, MainShell.tabJelajah);
      expect(_judulJelajah, findsOneWidget);
    }

    testWidgets('akun baru: Jadwal kosong → "Cari sirkel" membuka Jelajah', (
      tester,
    ) async {
      daftarAkunTi2024();
      final shell = await bukaSirkelSaya(tester);
      expect(find.text(SirkelSayaStrings.jadwalKosongJudul), findsOneWidget);
      await cariSirkelMembukaJelajah(tester, shell);
    });

    testWidgets('akun baru: Diikuti kosong → "Cari sirkel" membuka Jelajah', (
      tester,
    ) async {
      daftarAkunTi2024();
      final shell = await bukaSirkelSaya(tester);
      await tester.tap(find.text(SirkelSayaStrings.diikuti(0)));
      await tester.pumpAndSettle();
      expect(find.text(SirkelSayaStrings.sirkelKosongJudul), findsOneWidget);
      await cariSirkelMembukaJelajah(tester, shell);
    });

    testWidgets(
      'akun baru: Riwayat kosong & jadwal kosong → "Cari sirkel" membuka '
      'Jelajah',
      (tester) async {
        daftarAkunTi2024();
        final shell = await bukaSirkelSaya(tester);
        await bukaTabRiwayat(tester);
        expect(find.text(SirkelSayaStrings.riwayatKosongJudul), findsOneWidget);
        expect(find.text(SirkelSayaStrings.lihatJadwal), findsNothing);
        await cariSirkelMembukaJelajah(tester, shell);
      },
    );

    testWidgets('Riwayat kosong tetapi ada jadwal → "Lihat jadwal" ke tab '
        'Jadwal', (tester) async {
      // Data uji: akun baru gabung satu sirkel mendatang (belum ada riwayat).
      daftarAkunTi2024();
      final sirkel = DummyData.sirkelMendatang().firstWhere((s) => !s.penuh);
      expect(DummyData.gabung(sirkel.id), HasilGabung.berhasil);
      await bukaSirkelSaya(tester);
      await bukaTabRiwayat(tester);
      expect(find.text(SirkelSayaStrings.riwayatKosongJudul), findsOneWidget);
      expect(find.text(SirkelSayaStrings.cariSirkel), findsNothing);

      await _ketuk(
        tester,
        find.widgetWithText(OutlinedButton, SirkelSayaStrings.lihatJadwal),
      );
      final tab = DefaultTabController.of(
        tester.element(find.byType(TabBarView)),
      );
      expect(tab.index, 0);
      expect(find.byType(SirkelSayaScreen), findsOneWidget);
    });
  });

  group('Iterasi 7 (7.5b): Sirkel khusus mahasiswa S1', () {
    testWidgets('Bantuan memuat FAQ S2/S3; Tentang memuat "S1"', (
      tester,
    ) async {
      aturUkuran(tester, const Size(360, 800));
      final faqS2 = PengaturanStrings.faq.firstWhere(
        (f) => f.$1.contains('S2'),
      );
      expect(faqS2.$2, contains('S1'));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const BantuanScreen()),
        ),
      );
      await tester.pumpAndSettle();
      // ListView lazy: pertanyaan di bawah lipatan dibangun setelah digulir.
      await tester.scrollUntilVisible(
        find.text(faqS2.$1),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(faqS2.$1));
      await tester.pumpAndSettle();
      expect(find.text(faqS2.$2), findsOneWidget);

      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const TentangScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(PengaturanStrings.untukS1),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(PengaturanStrings.untukS1), findsOneWidget);
      expect(PengaturanStrings.untukS1, contains('S1'));
    });
  });

  group('Iterasi 7 (7.5): sheet aman di HP landscape nyata', () {
    testWidgets('7-C5: 915×412 + padding sistem: sheet Panduan aplikasi utuh, '
        'kedua pilihan terlihat', (tester) async {
      _aturLayarUji(tester, _hpLandscape);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: const MainShell(),
            routes: {AppRoutes.panduan: (_) => const PanduanScreen()},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(ShellStrings.menu).first);
      await tester.pumpAndSettle();
      final menuPanduan = find.descendant(
        of: find.byType(NavigationDrawer),
        matching: find.text(ShellStrings.panduan),
      );
      await Scrollable.ensureVisible(
        tester.element(menuPanduan),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(menuPanduan);
      await tester.pumpAndSettle();
      // Dulu: "BOTTOM OVERFLOWED BY 48 PIXELS" karena tinggi sheet dibatasi
      // ±9/16 layar (tanpa isScrollControlled).
      expect(tester.takeException(), isNull);

      final sheet = find.byType(BottomSheet);
      expect(sheet, findsOneWidget);
      // 9-J8: pegangan digambar di atas kaca sheet.
      expect(find.byType(PeganganSheet), findsOneWidget);
      final atasSheet = tester.getRect(sheet).top;
      // Di atas nav bar (padding sistem bawah).
      final batasBawah = _hpLandscape.height - _paddingSistem;
      for (final teks in [
        ShellStrings.turInteraktif,
        ShellStrings.panduanBergambar,
      ]) {
        final tile = find.widgetWithText(ListTile, teks);
        expect(tile.hitTestable(), findsOneWidget, reason: teks);
        final kotak = tester.getRect(tile);
        expect(kotak.top, greaterThanOrEqualTo(atasSheet), reason: teks);
        expect(kotak.bottom, lessThanOrEqualTo(batasBawah), reason: teks);
      }

      await tester.tap(find.text(ShellStrings.panduanBergambar));
      await tester.pumpAndSettle();
      expect(find.byType(PanduanScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('6.5: render', () {
    testWidgets('Shell (NavigationBar/Rail) di keempat tab + Drawer', (
      tester,
    ) async {
      for (final tab in [
        MainShell.tabBeranda,
        MainShell.tabJelajah,
        MainShell.tabMateri,
        MainShell.tabProfil,
      ]) {
        await _ujiRender(
          tester,
          () => const MainShell(),
          siapkan: (tester) async {
            tester.state<MainShellState>(find.byType(MainShell)).pindahTab(tab);
            await tester.pumpAndSettle();
          },
        );
      }
      // Mentor (sejak 7-J1 tombol Buat sirkel ada di FAB Jelajah, bukan rail).
      await _ujiRender(
        tester,
        () => const MainShell(),
        sebelum: () {
          masukSebagaiKakakTingkat();
          DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
        },
      );
      await _ujiRender(
        tester,
        () => const MainShell(),
        siapkan: (tester) async {
          await tester.tap(find.byTooltip(ShellStrings.menu).first);
          await tester.pumpAndSettle();
          expect(find.byType(NavigationDrawer), findsOneWidget);
        },
      );
    });

    testWidgets('Beranda: sheet Atur mata kuliah', (tester) async {
      await _ujiRender(
        tester,
        () => const MainShell(),
        siapkan: (tester) => _ketuk(tester, find.text(BerandaStrings.atur)),
      );
    });

    testWidgets('Notifikasi', (tester) async {
      await _ujiRender(tester, () => const NotifikasiScreen());
      // 7.3b: keadaan kosong dengan aksi "Jelajahi sirkel" (akun baru).
      await _ujiRender(
        tester,
        () => const NotifikasiScreen(),
        sebelum: daftarAkunTi2024,
        siapkan: (tester) async {
          expect(find.text(NotifikasiStrings.jelajahiSirkel), findsOneWidget);
        },
      );
    });

    testWidgets('7-C1: sheet Mata kuliahmu (ada sirkel & kosong)', (
      tester,
    ) async {
      await _ujiRender(
        tester,
        () => const MainShell(),
        siapkan: (tester) async {
          final mk = DummyData.mataKuliahKrs.firstWhere(
            (m) => jumlahSirkelMk(m) > 0,
          );
          await ketukKartuMataKuliah(tester, mk);
          expect(find.byType(BottomSheet), findsOneWidget);
        },
      );
      await _ujiRender(
        tester,
        () => const MainShell(),
        sebelum: daftarAkunTi2024,
        siapkan: (tester) async {
          final mk = DummyData.mataKuliahKrs.firstWhere(
            (m) => jumlahSirkelMk(m) == 0 && jumlahMateriMk(m) == 0,
          );
          await ketukKartuMataKuliah(tester, mk);
          expect(
            find.text(BerandaStrings.mataKuliahKosongPesan),
            findsOneWidget,
          );
        },
      );
    });

    testWidgets('7-C2: Panduan pengguna (5 langkah) & sheet pilihan', (
      tester,
    ) async {
      await _ujiRender(
        tester,
        () => const PanduanScreen(),
        siapkan: (tester) async {
          for (var i = 1; i < PengaturanStrings.langkahPanduanIsi.length; i++) {
            await tester.tap(
              find.widgetWithText(FilledButton, PengaturanStrings.berikutnya),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: 'langkah ${i + 1}');
          }
        },
      );
      await _ujiRender(
        tester,
        () => const MainShell(),
        siapkan: (tester) async {
          await tester.tap(find.byTooltip(ShellStrings.menu).first);
          await tester.pumpAndSettle();
          // 7.5: di 915×412 + padding sistem menu bisa di bawah lipatan.
          await _ketuk(
            tester,
            find.descendant(
              of: find.byType(NavigationDrawer),
              matching: find.text(ShellStrings.panduan),
            ),
          );
          expect(find.text(ShellStrings.panduanBergambar), findsOneWidget);
          expect(find.byType(BottomSheet), findsOneWidget);
        },
      );
      // Kartu sambutan akun baru di Beranda.
      await _ujiRender(
        tester,
        () => const MainShell(),
        sebelum: daftarAkunTi2024,
        siapkan: (tester) async {
          expect(find.text(BerandaStrings.panduanSambutan), findsOneWidget);
        },
      );
    });

    testWidgets('Sirkel Saya: tab Jadwal, Diikuti, Riwayat', (tester) async {
      await _ujiRender(tester, () => const SirkelSayaScreen());
      await _ujiRender(
        tester,
        () => const SirkelSayaScreen(),
        siapkan: (tester) async {
          await tester.tap(find.textContaining('Diikuti ('));
          await tester.pumpAndSettle();
        },
      );
      await _ujiRender(
        tester,
        () => const SirkelSayaScreen(),
        siapkan: bukaTabRiwayat,
      );
      // 7-C4: akun baru tanpa sirkel → ketiga tab kosong dengan aksi.
      for (final tab in ['Jadwal', 'Diikuti (', 'Riwayat (']) {
        await _ujiRender(
          tester,
          () => const SirkelSayaScreen(),
          sebelum: daftarAkunTi2024,
          siapkan: (tester) async {
            // 8.3b: cari label di dalam Tab sungguhan; teks EmptyState santai
            // ("Jadwalmu masih lowong") juga memuat kata "Jadwal".
            await tester.tap(
              find.descendant(
                of: find.byType(Tab),
                matching: find.textContaining(tab),
              ),
            );
            await tester.pumpAndSettle();
            expect(find.text(SirkelSayaStrings.cariSirkel), findsWidgets);
          },
        );
      }
    });

    testWidgets('sheet sesi online & offline', (tester) async {
      await _ujiRender(
        tester,
        () => const Scaffold(),
        siapkan: (tester) => _bukaSheetSesi(tester, 's1'),
      );
      await _ujiRender(
        tester,
        () => const Scaffold(),
        siapkan: (tester) => _bukaSheetSesi(tester, 's3'),
      );
    });

    testWidgets('sheet Penilaian (+ keyboard)', (tester) async {
      Future<void> buka(WidgetTester tester) async {
        await bukaTabRiwayat(tester);
        await _ketuk(tester, find.text(SirkelSayaStrings.beriNilai));
      }

      await _ujiRender(tester, () => const SirkelSayaScreen(), siapkan: buka);
      await _ujiKeyboard(
        tester,
        () => const SirkelSayaScreen(),
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(TextField),
        ),
        siapkan: buka,
      );
    });

    testWidgets('Pengaturan, Bantuan, Tentang', (tester) async {
      await _ujiRender(tester, () => const PengaturanScreen());
      await _ujiRender(
        tester,
        () => const BantuanScreen(),
        siapkan: (tester) =>
            _ketuk(tester, find.text(PengaturanStrings.faq.first.$1)),
      );
      await _ujiRender(tester, () => const TentangScreen());
    });
  });

  group('Iterasi 8 (8-C1): navigasi, UbinStat, avatar, SectionHeader', () {
    /// Memasang [isi] dengan tema terang (tanpa provider).
    Future<void> pasangIsi(WidgetTester tester, Widget isi) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(body: Center(child: isi)),
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder diNav(Type tipe, IconData ikon) =>
        find.descendant(of: find.byType(tipe), matching: find.byIcon(ikon));

    testWidgets('NavigationBar: tab terpilih ikon terisi, lainnya outlined', (
      tester,
    ) async {
      await pasangShell(tester, const Size(360, 800));
      expect(diNav(NavigationBar, Icons.home), findsOneWidget);
      expect(diNav(NavigationBar, Icons.home_outlined), findsNothing);
      for (final ikon in const [
        Icons.explore_outlined,
        Icons.menu_book_outlined,
        Icons.person_outline,
      ]) {
        expect(diNav(NavigationBar, ikon), findsOneWidget);
      }
      expect(find.byType(IkonNavTerpilih), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(ShellStrings.jelajah),
        ),
      );
      // Animasi skala ikon terpilih berhenti sendiri.
      await tester.pumpAndSettle();
      expect(diNav(NavigationBar, Icons.explore), findsOneWidget);
      expect(diNav(NavigationBar, Icons.explore_outlined), findsNothing);
      expect(diNav(NavigationBar, Icons.home_outlined), findsOneWidget);
      expect(diNav(NavigationBar, Icons.home), findsNothing);

      // Indikator pil primaryContainer dari tema (9-C20).
      final tema = Theme.of(tester.element(find.byType(NavigationBar)));
      expect(
        tema.navigationBarTheme.indicatorColor,
        tema.colorScheme.primaryContainer,
      );
    });

    testWidgets('NavigationRail (1280×800): ikon terpilih terisi', (
      tester,
    ) async {
      await pasangShell(tester, const Size(1280, 800));
      expect(diNav(NavigationRail, Icons.home), findsOneWidget);
      expect(diNav(NavigationRail, Icons.explore_outlined), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('UbinStat: label, nilai, keterangan; bisa diketuk', (
      tester,
    ) async {
      var diketuk = 0;
      await pasangIsi(
        tester,
        SizedBox(
          width: 180,
          child: UbinStat(
            label: 'Materi tuntas',
            nilai: '3',
            keterangan: 'dari materi yang kamu buka',
            onTap: () => diketuk++,
          ),
        ),
      );
      expect(find.text('Materi tuntas'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('dari materi yang kamu buka'), findsOneWidget);
      expect(find.byType(KetukMengecil), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(UbinStat),
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && (w.properties.button ?? false),
          ),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byType(UbinStat));
      await tester.pumpAndSettle();
      expect(diketuk, 1);

      // Nilai berupa widget; tanpa onTap tidak ada efek tekan.
      await pasangIsi(
        tester,
        const SizedBox(
          width: 180,
          child: UbinStat(
            label: 'Lencana',
            nilai: Text.rich(TextSpan(text: '2 / 5')),
            child: LinearProgressIndicator(value: 0.4),
          ),
        ),
      );
      expect(find.text('2 / 5'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.byType(KetukMengecil), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('UserAvatar dengan cincin memuat CincinProgres, ukuran tetap', (
      tester,
    ) async {
      await pasangIsi(
        tester,
        const UserAvatar(
          imagePath: '',
          nama: 'Nadia Putri',
          size: 56,
          cincin: CincinAvatar(nilai: 0.6, semanticsLabel: 'Progres lencana'),
        ),
      );
      expect(find.byType(CincinProgres), findsOneWidget);
      expect(find.text('NP'), findsOneWidget);
      expect(tester.getSize(find.byType(UserAvatar)), const Size(56, 56));
      final cincin = tester.widget<CincinProgres>(find.byType(CincinProgres));
      expect(cincin.nilai, 0.6);
    });

    testWidgets('AvatarStack: tumpang 6 px, "+N" di surfaceContainerHigh', (
      tester,
    ) async {
      await pasangIsi(
        tester,
        const AvatarStack(images: ['', ''], size: 28, extra: 3),
      );
      // 3 lingkaran (2 avatar + "+3"), langkah 28 − 6 = 22.
      expect(tester.getSize(find.byType(AvatarStack)).width, 28 + 22 * 2);
      expect(find.text('+3'), findsOneWidget);
      final skema = AppTheme.light().colorScheme;
      final plus = tester.widget<CircleAvatar>(
        find.ancestor(of: find.text('+3'), matching: find.byType(CircleAvatar)),
      );
      expect(plus.backgroundColor, skema.surfaceContainerHigh);
    });

    testWidgets(
      'SectionHeader: judul titleLarge, subjudul di bawah, aksi ≥ 48',
      (tester) async {
        var diketuk = false;
        await pasangIsi(
          tester,
          SectionHeader(
            title: 'Mata kuliahmu',
            subtitle: 'KRS 2026/2027 Ganjil',
            actionLabel: 'Atur',
            onAction: () => diketuk = true,
          ),
        );
        final judul = tester.widget<Text>(find.text('Mata kuliahmu'));
        expect(
          judul.style?.fontSize,
          AppTheme.light().textTheme.titleLarge?.fontSize,
        );
        expect(judul.style?.fontWeight, FontWeight.w800);
        expect(
          tester.getTopLeft(find.text('KRS 2026/2027 Ganjil')).dy,
          greaterThanOrEqualTo(
            tester.getBottomLeft(find.text('Mata kuliahmu')).dy,
          ),
        );
        expect(
          tester.getSize(find.byType(TextButton)).height,
          greaterThanOrEqualTo(48),
        );
        await tester.tap(find.text('Atur'));
        expect(diketuk, isTrue);
      },
    );
  });
  group('Iterasi 8 (8-C2): Beranda clean-playful', () {
    // s3: Basis Data, offline, Nadia anggota; sesinya dipasang tetap.
    final rabu = DateTime(2026, 11, 4, 16);

    Future<void> pasangKartu(
      WidgetTester tester, {
      required DateTime waktu,
      required DateTime sekarang,
    }) async {
      aturUkuran(tester, const Size(360, 800));
      final s3 = DummyData.cariSirkel('s3')!;
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: HariIniCard(
                  sirkel: s3,
                  sesi: Sesi(sirkelId: 's3', waktu: waktu),
                  label: BerandaScreen.labelSesi(waktu, sekarang),
                  sekarang: sekarang,
                  onBukaSesi: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    CincinProgres cincinKartu(WidgetTester tester) => tester.widget(
      find.descendant(
        of: find.byType(HariIniCard),
        matching: find.byType(CincinProgres),
      ),
    );

    test('nilai cincin hitung mundur: 1 − hari ÷ 7, dijepit 0,1–1', () {
      final pagi = DateTime(2026, 11, 2, 8);
      expect(HariIniCard.nilaiHitungMundur(DateTime(2026, 11, 2, 19), pagi), 1);
      expect(
        HariIniCard.nilaiHitungMundur(DateTime(2026, 11, 4, 16), pagi),
        closeTo(1 - 2 / 7, 1e-9),
      );
      expect(
        HariIniCard.nilaiHitungMundur(DateTime(2026, 11, 20, 16), pagi),
        0.1,
      );
    });

    testWidgets('kartu sorotan: CincinProgres, pil waktu, mata kuliah', (
      tester,
    ) async {
      final sekarang = rabu.subtract(const Duration(days: 2));
      await pasangKartu(tester, waktu: rabu, sekarang: sekarang);
      final s3 = DummyData.cariSirkel('s3')!;

      final cincin = cincinKartu(tester);
      expect(cincin.nilai, HariIniCard.nilaiHitungMundur(rabu, sekarang));
      expect(cincin.semanticsLabel, BerandaStrings.semantikHariLagi(2));
      expect(find.text('2'), findsOneWidget);
      expect(find.text(BerandaStrings.hariLagi), findsOneWidget);
      expect(
        find.text(
          BerandaStrings.labelWaktu(
            BerandaScreen.labelSesi(rabu, sekarang),
            formatJamMenit(rabu),
          ),
        ),
        findsOneWidget,
      );
      expect(find.text(s3.mataKuliah.toUpperCase()), findsOneWidget);
      // Latar kartu = WarnaSirkel.sorotan (primary di tema terang).
      final latar = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(HariIniCard),
              matching: find.byType(Container),
            ),
          )
          .first;
      expect(
        // 9-E15: kaca isi primary 0,92.
        (latar.decoration! as ShapeDecoration).color,
        AppTheme.light().extension<BahanIsi>()!.utama,
      );
    });

    testWidgets('kartu sorotan: hari ini → jam + "hari ini"; berlangsung → '
        'label status', (tester) async {
      await pasangKartu(
        tester,
        waktu: rabu,
        sekarang: rabu.subtract(const Duration(hours: 3)),
      );
      expect(cincinKartu(tester).nilai, 1);
      expect(find.text(BerandaStrings.hariIniKecil), findsOneWidget);

      await pasangKartu(
        tester,
        waktu: rabu,
        sekarang: rabu.add(const Duration(minutes: 10)),
      );
      expect(labelStatus(SirkelStrings.sedangBerlangsung), findsOneWidget);
    });

    /// Ubin bento (UbinStat) berlabel [label] di Beranda.
    Finder ubin(String label) =>
        find.ancestor(of: find.text(label), matching: find.byType(UbinStat));

    Future<void> cekUbinMateri(WidgetTester tester) async {
      final materi = providerDari<MateriProvider>(tester);
      final dibuka = materi.jumlahPernahDibuka;
      // 9-C7: angka tuntas (AngkaBerjalan) dan " / dibuka" kini dua teks
      // berdampingan.
      for (final harapan in [
        dibuka == 0 ? '0' : '${materi.jumlahSelesaiDibaca}',
        if (dibuka > 0) BerandaStrings.materiDariDibuka(dibuka),
      ]) {
        expect(
          find.descendant(
            of: ubin(BerandaStrings.materiTuntas),
            matching: find.text(harapan),
          ),
          findsOneWidget,
          reason: harapan,
        );
      }
      expect(
        find.descendant(
          of: ubin(BerandaStrings.materiTuntas),
          matching: find.text(
            dibuka == 0
                ? BerandaStrings.ajakMateriPertama
                : BerandaStrings.dariMateriDibuka,
          ),
        ),
        findsOneWidget,
      );
    }

    for (final akunTi in [false, true]) {
      testWidgets('ubin Materi tuntas cocok dengan MateriProvider '
          '(${akunTi ? 'TI 241100123' : 'Nadia'}); ketuk → tab Materi', (
        tester,
      ) async {
        if (akunTi) daftarAkunTi2024();
        await pasangShell(tester, const Size(360, 800));
        await cekUbinMateri(tester);

        // Membaca materi lewat provider (perilaku Pembaca): satu selesai,
        // satu baru dibuka → tuntas +1, dibuka +2.
        final materi = providerDari<MateriProvider>(tester);
        final awalSelesai = materi.jumlahSelesaiDibaca;
        final awalDibuka = materi.jumlahPernahDibuka;
        final daftar = materi.semua
            .where(
              (m) => !materi.pernahDibuka(m.id) && !materi.selesaiDibaca(m.id),
            )
            .take(2)
            .toList();
        materi
          ..catatBagian(daftar[0].id, 0)
          ..tandaiSelesai(daftar[0].id)
          ..catatBagian(daftar[1].id, 0);
        await tester.pumpAndSettle();
        expect(materi.jumlahSelesaiDibaca, awalSelesai + 1);
        expect(materi.jumlahPernahDibuka, awalDibuka + 2);
        await cekUbinMateri(tester);

        await _ketuk(tester, ubin(BerandaStrings.materiTuntas));
        expect(
          tester.state<MainShellState>(find.byType(MainShell)).indexAktif,
          MainShell.tabMateri,
        );
      });
    }

    testWidgets('ubin Lencana berikutnya = progres lencana terdekat; ketuk → '
        'tab Profil', (tester) async {
      await pasangShell(tester, const Size(360, 800));
      final berikut = BerandaScreen.lencanaBerikutnya(progresLencanaSaatIni());
      expect(berikut, isNotNull);
      final kotak = ubin(BerandaStrings.lencanaBerikutnya);
      expect(
        find.descendant(of: kotak, matching: find.text(berikut!.lencana.nama)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: kotak,
          matching: find.text(
            BerandaStrings.tinggalLagi(berikut.target - berikut.nilai),
          ),
        ),
        findsOneWidget,
      );
      final bar = tester.widget<LinearProgressIndicator>(
        find.descendant(
          of: kotak,
          matching: find.byType(LinearProgressIndicator),
        ),
      );
      expect(bar.value, berikut.rasio);

      // Cincin avatar header memakai rasio yang sama.
      final avatar = tester.widget<UserAvatar>(
        find.byWidgetPredicate((w) => w is UserAvatar && w.cincin != null),
      );
      expect(avatar.cincin!.nilai, berikut.rasio);

      await _ketuk(tester, kotak);
      expect(
        tester.state<MainShellState>(find.byType(MainShell)).indexAktif,
        MainShell.tabProfil,
      );
    });

    test('lencanaBerikutnya: semua didapat → null', () {
      final semua = hitungProgresLencana(
        sirkelDiikuti: targetAnggotaAktif,
        jamBelajar: targetRajinHadir,
        materiTersimpan: targetKolektorMateri,
        sirkelTersimpan: targetPenjelajah,
        mentor: true,
      );
      expect(BerandaScreen.lencanaBerikutnya(semua), isNull);
    });

    testWidgets('render Beranda (Nadia & TI 241100123): 4 ukuran × 2 tema', (
      tester,
    ) async {
      await _ujiRender(tester, () => const MainShell());
      await _ujiRender(
        tester,
        () => const MainShell(),
        sebelum: daftarAkunTi2024,
      );
    });
  });

  group('Iterasi 8 (8-C3): layar pendukung shell clean-playful', () {
    WarnaSirkel warnaDari(WidgetTester tester, Finder di) =>
        Theme.of(tester.element(di)).extension<WarnaSirkel>()!;

    /// Warna latar Container terdekat di atas [anak].
    Color? latarDi(WidgetTester tester, Finder anak) {
      final kotak = tester.widget<Container>(
        find.ancestor(of: anak, matching: find.byType(Container)).first,
      );
      return (kotak.decoration as BoxDecoration?)?.color;
    }

    testWidgets('Drawer: kepala berisi LogoSirkel, nama, prodi · semester; '
        'item tetap', (tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: const MainShell(),
            routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(ShellStrings.menu));
      await tester.pumpAndSettle();
      final drawer = find.byType(NavigationDrawer);
      expect(
        find.descendant(of: drawer, matching: find.byType(LogoSirkel)),
        findsOneWidget,
      );
      final auth = providerDari<AuthProvider>(tester);
      expect(
        find.descendant(
          of: drawer,
          matching: find.text(
            ShellStrings.prodiSemester(
              auth.pengguna!.prodi,
              AppStrings.labelSemester(auth.akademik.semester),
            ),
          ),
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<NavigationDrawer>(drawer).indicatorShape,
        isA<StadiumBorder>(),
      );
      // Isi drawer tidak berubah: 7 tujuan. 9-J6: memakai TujuanDrawer
      // (NavigationDrawerDestination dengan efek tekan, karena tanpa riak).
      expect(
        find.descendant(of: drawer, matching: find.byType(TujuanDrawer)),
        findsNWidgets(7),
      );
    });

    testWidgets('Notifikasi: ikon jenis dalam lingkaran tonal per kategori, '
        'chip ber-Badge, item ber-KetukMengecil', (tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const NotifikasiScreen()),
        ),
      );
      await tester.pumpAndSettle();
      final daftar = providerDari<NotifikasiProvider>(tester).daftar;
      expect(daftar, isNotEmpty);
      final scheme = Theme.of(tester.element(find.byType(NotifikasiScreen)))
          .colorScheme;
      final warna = warnaDari(tester, find.byType(NotifikasiScreen));
      final n = daftar.first;
      final ikon = find.byIcon(ikonJenis(n.jenis)).first;
      final harapan = switch (kategoriDari(n.jenis)) {
        KategoriNotifikasi.sesi => scheme.primaryContainer,
        KategoriNotifikasi.sirkel => warna.aksenContainer,
        _ => warna.lembutContainer,
      };
      expect(latarDi(tester, ikon), harapan);
      expect(find.byType(KetukMengecil), findsWidgets);
      if (jumlahBelumDibaca(daftar, KategoriNotifikasi.semua) > 0) {
        expect(
          find.descendant(
            of: find.widgetWithText(
              ChoiceChip,
              NotifikasiStrings.labelKategori(KategoriNotifikasi.semua),
            ),
            matching: find.byType(Badge),
          ),
          findsOneWidget,
        );
      }
    });

    test('ikonJenis: lencana & mentor tetap, setiap jenis berikon', () {
      expect(ikonJenis(JenisNotifikasi.mentor), Icons.school);
      expect(ikonJenis(JenisNotifikasi.lencana), Icons.emoji_events);
      expect(
        JenisNotifikasi.values.map(ikonJenis).toSet().length,
        JenisNotifikasi.values.length,
      );
    });

    testWidgets('Notifikasi kosong: EmptyState santai berikon & beraksi', (
      tester,
    ) async {
      daftarAkunTi2024();
      expect(DummyData.notifikasi, isEmpty);
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const NotifikasiScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(NotifikasiStrings.kosongJudul), findsOneWidget);
      expect(
        tester.widget<EmptyState>(find.byType(EmptyState)).ikon,
        Icons.notifications_none,
      );
      expect(
        find.widgetWithText(OutlinedButton, NotifikasiStrings.jelajahiSirkel),
        findsOneWidget,
      );
    });

    testWidgets('SesiCard: blok tanggal dari data (hari ini = aksen), '
        'ModeBadge berlokasi, AvatarStack', (tester) async {
      final s3 = DummyData.cariSirkel('s3')!;
      final waktu = s3.waktuMulai;
      Future<void> pasangKartu(DateTime sekarang) async {
        aturUkuran(tester, const Size(360, 800));
        await tester.pumpWidget(
          pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: SesiCard(
                    key: UniqueKey(),
                    sirkel: s3,
                    sesi: s3.sesi,
                    sekarang: sekarang,
                    onTap: () {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pasangKartu(waktu.subtract(const Duration(days: 2)));
      final blok = find.byKey(SesiCard.kunciBlokTanggal);
      expect(
        find.descendant(of: blok, matching: find.text('${waktu.day}')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: blok,
          matching: find.text(namaBulanSingkat(waktu).toUpperCase()),
        ),
        findsOneWidget,
      );
      final scheme = Theme.of(tester.element(blok)).colorScheme;
      Color? latarBlok() =>
          (tester
                      .widget<Container>(
                        find
                            .descendant(
                              of: blok,
                              matching: find.byType(Container),
                            )
                            .first,
                      )
                      .decoration!
                  as BoxDecoration)
              .color;
      expect(latarBlok(), scheme.primaryContainer);
      final badge = tester.widget<ModeBadge>(find.byType(ModeBadge));
      expect(badge.mode, s3.mode);
      expect(badge.lokasi, s3.lokasi);
      expect(find.byType(AvatarStack), findsOneWidget);
      expect(find.text(s3.mentor.nama), findsOneWidget);
      // Kartu yang bisa diketuk memakai efek tekan.
      expect(
        find.ancestor(of: blok, matching: find.byType(KetukMengecil)),
        findsOneWidget,
      );

      // Sesi hari ini: blok tanggal kuning aksen.
      await pasangKartu(waktu.subtract(const Duration(hours: 2)));
      final warna = warnaDari(tester, blok);
      final hariIni = tanggalSama(
        waktu,
        waktu.subtract(const Duration(hours: 2)),
      );
      expect(latarBlok(), hariIni ? warna.aksen : scheme.primaryContainer);
    });

    testWidgets('Sirkel Saya: TabBar dalam wadah pil, blok tanggal = tanggal '
        'terpilih', (tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const SirkelSayaScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.ancestor(
          of: find.byType(TabBar),
          matching: find.byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                w.decoration is ShapeDecoration &&
                // 9-E15: wadahnya kapsul kaca isi.
                (w.decoration as ShapeDecoration).shape is BentukKaca,
          ),
        ),
        findsOneWidget,
      );

      final sekarang = DateTime.now();
      final jadwal = DummyData.jadwalPengguna();
      final terpilih = tanggalAwalTerpilih(
        mingguDari(sekarang),
        jadwal,
        sekarang,
      );
      final sesi = jadwal.where((s) => tanggalSama(s.waktu, terpilih));
      if (sesi.isEmpty) return;
      for (final blok in find.byKey(SesiCard.kunciBlokTanggal).evaluate()) {
        expect(
          find.descendant(
            of: find.byWidget(blok.widget),
            matching: find.text('${terpilih.day}'),
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets('Sirkel Saya akun baru: EmptyState santai berikon & '
        '"Cari sirkel"', (tester) async {
      daftarAkunTi2024();
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const SirkelSayaScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(SirkelSayaStrings.jadwalKosongJudul), findsOneWidget);
      expect(
        tester.widget<EmptyState>(find.byType(EmptyState)).ikon,
        Icons.event_available_outlined,
      );
      expect(
        find.widgetWithText(OutlinedButton, SirkelSayaStrings.cariSirkel),
        findsOneWidget,
      );
    });

    testWidgets('penilaian: bintang membesar dengan kurva pegas, label nilai, '
        'nilai tetap tersimpan', (tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const SirkelSayaScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await bukaTabRiwayat(tester);
      // Kartu "Beri nilai" pertama = sesi riwayat pertama yang belum dinilai.
      final sirkelProvider = providerDari<SirkelProvider>(tester);
      final sesi = sirkelProvider.riwayat().firstWhere(
        (s) => sirkelProvider.bintangSesi(s) == null,
      );
      await _ketuk(tester, find.text(SirkelSayaStrings.beriNilai).first);
      final sheet = find.byType(BottomSheet);

      await tester.tap(find.byTooltip(SirkelSayaStrings.labelBintang(4)));
      await tester.pump();
      final skala = tester
          .widgetList<AnimatedScale>(
            find.descendant(of: sheet, matching: find.byType(AnimatedScale)),
          )
          .toList();
      expect(skala[3].scale, greaterThan(1));
      expect(skala[3].curve, AppMotion.kurvaPegas);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: sheet,
          // 9-C2 (U3): label di bawah bintang kini berisi makna nilai.
          matching: find.text(SirkelSayaStrings.maknaBintang(4)),
        ),
        findsOneWidget,
      );

      await tester.tap(
        find.widgetWithText(FilledButton, SirkelSayaStrings.kirim),
      );
      await tester.pumpAndSettle();
      expect(providerDari<SirkelProvider>(tester).bintangSesi(sesi), 4);
    });

    testWidgets('Pengaturan: barisnya dalam tiga kartu bergrup; Tentang '
        'memakai LogoSirkel', (tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const PengaturanScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Card), findsNWidgets(3));
      for (final judul in const [
        PengaturanStrings.tema,
        PengaturanStrings.maskot,
        PengaturanStrings.pengingatSesi,
      ]) {
        expect(
          find.ancestor(of: find.text(judul), matching: find.byType(Card)),
          findsOneWidget,
          reason: judul,
        );
      }

      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const TentangScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LogoSirkel), findsOneWidget);
      expect(find.text(AppStrings.appName), findsOneWidget);
    });
  });

  group('Iterasi 8 (8-C4): audit akhir shell', () {
    testWidgets(
      'NavigationRail memakai LogoSirkel (bukan logo PNG) saat maskot '
      'dimatikan (9-C28); tombol menu tetap ada',
      (tester) async {
        _aturLayarUji(tester, const Size(1280, 800));
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          pasangDenganProvider(
            MaterialApp(theme: AppTheme.light(), home: const MainShell()),
          ),
        );
        await tester.pumpAndSettle();
        final rail = find.byType(NavigationRail);
        expect(rail, findsOneWidget);
        expect(
          find.descendant(of: rail, matching: find.byType(LogoSirkel)),
          findsNothing,
        );
        providerDari<PengaturanProvider>(tester).aturMaskot(false);
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: rail, matching: find.byType(LogoSirkel)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: rail, matching: find.byType(Image)),
          findsNothing,
        );
        expect(
          find.descendant(
            of: rail,
            matching: find.byTooltip(ShellStrings.menu),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('Panduan bergambar 360×800 (+ padding sistem): "Coba sekarang" '
        'terlihat tanpa gulir di setiap langkah', (tester) async {
      _aturLayarUji(tester, const Size(360, 800));
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const PanduanScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final jumlah = PengaturanStrings.langkahPanduanIsi.length;
      for (var i = 0; i < jumlah; i++) {
        // Hanya tombol di halaman yang sedang tampil yang bisa diketuk; pusatnya
        // tidak tertutup bar bawah (indikator + Sebelumnya/Berikutnya).
        final coba = find.text(PengaturanStrings.cobaSekarang).hitTestable();
        expect(coba, findsOneWidget, reason: 'langkah ${i + 1}');
        expect(
          tester.getRect(coba).bottom,
          lessThanOrEqualTo(tester.getRect(find.byType(PageView)).bottom),
          reason: 'langkah ${i + 1}',
        );
        expect(tester.takeException(), isNull, reason: 'langkah ${i + 1}');
        if (i < jumlah - 1) {
          await tester.tap(
            find.widgetWithText(FilledButton, PengaturanStrings.berikutnya),
          );
          await tester.pumpAndSettle();
        }
      }
    });

    testWidgets('Panduan: animasi dimatikan → Berikutnya langsung pindah '
        'langkah (tanpa animateToPage berdurasi 0)', (tester) async {
      _aturLayarUji(tester, const Size(360, 800));
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: const PanduanScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, PengaturanStrings.berikutnya),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(
        find.text(PengaturanStrings.langkahPanduanIsi[1].$1),
        findsOneWidget,
      );
      await tester.tap(
        find.widgetWithText(TextButton, PengaturanStrings.sebelumnya),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(
        find.text(PengaturanStrings.langkahPanduanIsi[0].$1),
        findsOneWidget,
      );
    });

    testWidgets('Panduan langkah 2 di 360×800: "Coba sekarang" diketuk tanpa '
        'gulir → tab Jelajah', (tester) async {
      _aturLayarUji(tester, const Size(360, 800));
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: const MainShell(),
            routes: {AppRoutes.panduan: (_) => const PanduanScreen()},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      Navigator.of(tester.element(find.byType(MainShell)))
          .pushNamed(AppRoutes.panduan);
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, PengaturanStrings.berikutnya),
      );
      await tester.pumpAndSettle();
      // Tanpa ensureVisible/gulir.
      await tester.tap(find.text(PengaturanStrings.cobaSekarang).hitTestable());
      await tester.pumpAndSettle();
      expect(find.byType(PanduanScreen), findsNothing);
      expect(shell.indexAktif, MainShell.tabJelajah);
    });
  });

  group('Iterasi 9 (9-C1): banner kabar baru, tombol kembali, Panduan & FAQ', () {
    /// Aplikasi uji dengan BannerKabar seperti SirkelApp: navigatorKey +
    /// MaterialApp.builder, MainShell sebagai beranda, semua route kecuali '/'.
    Future<void> pasangAplikasiKabar(
      WidgetTester tester, {
      Size ukuran = const Size(360, 800),
      ThemeMode mode = ThemeMode.light,
      bool sudahMasuk = true,
      Widget beranda = const MainShell(),
    }) async {
      _aturLayarUji(tester, ukuran);
      addTearDown(tester.view.reset);
      final kunci = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: pasangDenganProvider(
            sudahMasuk: sudahMasuk,
            MaterialApp(
              navigatorKey: kunci,
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: mode,
              builder: BannerKabar.builder(kunci),
              home: beranda,
              routes: {
                for (final e in AppRoutes.routes.entries)
                  if (e.key != AppRoutes.splash) e.key: e.value,
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// Membuang pohon widget (Timer banner & peninjauan ikut dibatalkan).
    Future<void> bongkar(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    Finder banner() => find.byKey(BannerKabar.kunciKartu);

    /// Teks banner (Text.rich di dalam kartu banner).
    Finder teksBanner(String teks) =>
        find.descendant(of: banner(), matching: find.textContaining(teks));

    NotifikasiProvider notifikasiDari(WidgetTester tester) =>
        providerDari<NotifikasiProvider>(tester);

    /// Kabar asinkron uji (bukan gema aksi pengguna).
    Future<void> kabarUji(
      WidgetTester tester, {
      String teks = 'Kabar **uji** baru.',
      JenisNotifikasi jenis = JenisNotifikasi.jadwal,
      String? sirkelId,
    }) async {
      notifikasiDari(
        tester,
      ).tambah(teks: teks, pesan: _pesanUji, jenis: jenis, sirkelId: sirkelId);
      await tester.pumpAndSettle();
    }

    testWidgets('kabar asinkron: mentor disetujui setelah Timer peninjauan → '
        'banner tampil berisi inti kabarnya, hilang setelah 4 detik', (
      tester,
    ) async {
      masukSebagaiKakakTingkat();
      await pasangAplikasiKabar(tester);
      // Pengajuan dikirim = gema aksi pengguna: tanpa banner.
      expect(
        providerDari<AuthProvider>(tester).ajukanMentor(['Kalkulus I']),
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(banner(), findsNothing);

      // Timer peninjauan 30 detik selesai → kabar "disetujui".
      await tester.pump(DummyData.lamaPeninjauanMentor);
      await tester.pumpAndSettle();
      expect(banner(), findsOneWidget);
      // 9-E13: inti & tentang, bukan teks panjangnya.
      final pesan = PesanSingkat.mentorDisetujui(1);
      expect(teksBanner(pesan.inti), findsOneWidget);
      expect(teksBanner(pesan.tentang), findsOneWidget);
      expect(teksBanner('disetujui'), findsNothing);
      expect(teksBanner(ProfilStrings.lencanaMentorSebaya), findsNothing);
      // 9-C21: ikon jenisnya di ujung kanan, di dalam kapsulnya.
      expect(
        find.descendant(
          of: banner(),
          matching: find.byIcon(ikonJenis(JenisNotifikasi.mentor)),
        ),
        findsOneWidget,
      );

      // 9-R2: mentor disetujui juga memberi lencana Mentor Sebaya → kabar
      // lencana tampil SETELAH kabar "disetujui".
      await tester.pump(BannerKabar.lamaTampil);
      await tester.pumpAndSettle();
      expect(teksBanner(ProfilStrings.lencanaMentorSebaya), findsOneWidget);

      await tester.pump(BannerKabar.lamaTampil);
      await tester.pumpAndSettle();
      expect(banner(), findsNothing);
      expect(notifikasiDari(tester).kabarAktif, isNull);
      await bongkar(tester);
    });

    testWidgets('gabung (sudah ada dialog) → kabar gabung TIDAK jadi banner', (
      tester,
    ) async {
      await pasangAplikasiKabar(tester);
      final jumlahAwal = DummyData.notifikasi.length;
      expect(
        providerDari<SirkelProvider>(tester).gabung('s4'),
        HasilGabung.berhasil,
      );
      await tester.pumpAndSettle();
      expect(DummyData.notifikasi.length, greaterThan(jumlahAwal));
      // 9-R2: gabung ke-4 Nadia memberi lencana Anggota Aktif; yang tampil
      // hanya kabar lencana itu (kabar asinkron), bukan kabar gabung.
      expect(notifikasiDari(tester).jumlahKabar, 1);
      expect(notifikasiDari(tester).kabarAktif?.jenis, JenisNotifikasi.lencana);
      expect(teksBanner(ProfilStrings.lencanaAnggotaAktif), findsOneWidget);
      await tester.pump(BannerKabar.lamaTampil);
      await tester.pumpAndSettle();
      expect(banner(), findsNothing);
      expect(notifikasiDari(tester).kabarAktif, isNull);
      // Keluar (pengingat sesi bisa berganti) juga tanpa banner.
      providerDari<SirkelProvider>(tester).keluar('s3');
      await tester.pumpAndSettle();
      expect(banner(), findsNothing);
      await bongkar(tester);
    });

    testWidgets('notifikasi yang sudah ada saat masuk → tidak ada banner', (
      tester,
    ) async {
      // Nadia punya notifikasi belum dibaca sejak awal.
      expect(DummyData.jumlahNotifikasiBelumDibaca, greaterThan(0));
      await pasangAplikasiKabar(
        tester,
        sudahMasuk: false,
        beranda: const Scaffold(body: SizedBox.shrink()),
      );
      // Kabar yang muncul saat belum masuk tidak tampil dan tidak tersimpan.
      notifikasiDari(tester).tambah(
        teks: 'Kabar lama',
        pesan: _pesanUji,
        jenis: JenisNotifikasi.jadwal,
      );
      await tester.pumpAndSettle();
      expect(banner(), findsNothing);

      final masuk = providerDari<AuthProvider>(tester)
          .masuk(AkunData.nadia.email, DummyData.kataSandiContoh);
      await tester.pump(const Duration(seconds: 1));
      expect(await masuk, HasilMasuk.berhasil);
      await tester.pumpAndSettle();
      expect(providerDari<AuthProvider>(tester).sudahMasuk, isTrue);
      expect(banner(), findsNothing);
      expect(notifikasiDari(tester).kabarAktif, isNull);
      await bongkar(tester);
    });

    testWidgets('layar Notifikasi terbuka → tidak ada banner (kabar langsung '
        'di daftar)', (tester) async {
      await pasangAplikasiKabar(tester);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(AppRoutes.notifikasi);
      await tester.pumpAndSettle();
      await kabarUji(tester, teks: 'Kabar saat **Notifikasi** terbuka.');
      expect(banner(), findsNothing);
      expect(
        find.descendant(
          of: find.byType(NotifikasiScreen),
          matching: find.textContaining('terbuka'),
        ),
        findsOneWidget,
      );
      await bongkar(tester);
    });

    testWidgets('ketuk banner → tujuan sesuai jenis & item jadi dibaca', (
      tester,
    ) async {
      await pasangAplikasiKabar(tester);
      bool dibaca(String teks) =>
          !DummyData.notifikasi.firstWhere((n) => n.teks == teks).belumDibaca;

      // Sirkel → Detail sirkel.
      const teksSirkel = 'Materi baru untuk sirkel uji.';
      await kabarUji(
        tester,
        teks: teksSirkel,
        jenis: JenisNotifikasi.materi,
        sirkelId: 's2',
      );
      await tester.tap(banner());
      await tester.pumpAndSettle();
      expect(find.byType(DetailSirkelScreen), findsOneWidget);
      expect(dibaca(teksSirkel), isTrue);
      expect(banner(), findsNothing);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();

      // Lencana → tab Profil.
      const teksLencana = 'Lencana baru uji.';
      await kabarUji(tester, teks: teksLencana, jenis: JenisNotifikasi.lencana);
      await tester.tap(banner());
      await tester.pumpAndSettle();
      expect(
        tester.state<MainShellState>(find.byType(MainShell)).indexAktif,
        MainShell.tabProfil,
      );
      expect(dibaca(teksLencana), isTrue);

      // Lainnya → layar Notifikasi.
      const teksJadwal = 'Jadwal sesi uji berubah.';
      await kabarUji(tester, teks: teksJadwal);
      await tester.tap(banner());
      await tester.pumpAndSettle();
      expect(find.byType(NotifikasiScreen), findsOneWidget);
      expect(dibaca(teksJadwal), isTrue);
      await bongkar(tester);
    });

    // 9-C16: kabarnya di atas layar, jadi ditutup dengan digeser ke atas.
    testWidgets('geser ke atas menutup banner lebih cepat; sedikit ke bawah '
        'hanya melar lalu kembali (9-C21)', (tester) async {
      for (final beranda in const <Widget>[MainShell(), PengaturanScreen()]) {
        await pasangAplikasiKabar(tester, beranda: beranda);
        await kabarUji(tester);
        final diam = tester.getRect(banner());
        await tester.drag(banner(), const Offset(0, 40));
        await tester.pump();
        expect(tester.getSize(banner()).height, greaterThan(diam.height));
        await tester.pumpAndSettle();
        expect(
          tester.getRect(banner()),
          rectMoreOrLessEquals(diam, epsilon: 0.1),
          reason: '$beranda',
        );

        await tester.fling(banner(), const Offset(0, -60), 1000);
        await tester.pumpAndSettle();
        expect(banner(), findsNothing, reason: '$beranda');
        expect(notifikasiDari(tester).kabarAktif, isNull);
      }
      await bongkar(tester);
    });

    testWidgets('antrean dua kabar tampil bergantian', (tester) async {
      await pasangAplikasiKabar(tester);
      notifikasiDari(tester)
        ..tambah(
          teks: 'Teks panjang satu',
          pesan: const PesanSingkat(inti: 'Kabar pertama'),
          jenis: JenisNotifikasi.jadwal,
        )
        ..tambah(
          teks: 'Teks panjang dua',
          pesan: const PesanSingkat(inti: 'Kabar kedua'),
          jenis: JenisNotifikasi.materi,
        );
      await tester.pumpAndSettle();
      expect(notifikasiDari(tester).jumlahKabar, 2);
      expect(teksBanner('Kabar pertama'), findsOneWidget);

      await tester.pump(BannerKabar.lamaTampil);
      await tester.pumpAndSettle();
      expect(teksBanner('Kabar pertama'), findsNothing);
      expect(teksBanner('Kabar kedua'), findsOneWidget);

      await tester.pump(BannerKabar.lamaTampil);
      await tester.pumpAndSettle();
      expect(banner(), findsNothing);
      await bongkar(tester);
    });

    testWidgets('animasi dimatikan → banner tetap tampil 4 detik tanpa geser', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pasangAplikasiKabar(tester);
      notifikasiDari(tester).tambah(
        teks: 'Teks panjang',
        pesan: const PesanSingkat(inti: 'Kabar tanpa animasi'),
        jenis: JenisNotifikasi.jadwal,
      );
      // Satu frame cukup: langsung tampil penuh.
      await tester.pump();
      expect(teksBanner('Kabar tanpa animasi'), findsOneWidget);

      await tester.pump(BannerKabar.lamaTampil);
      await tester.pump();
      expect(banner(), findsNothing);
      await bongkar(tester);
    });

    testWidgets('tombol kembali Android: tab Jelajah → Beranda; drawer '
        'terbuka ditutup dulu', (tester) async {
      await pasangAplikasiKabar(tester);
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      shell.pindahTab(MainShell.tabJelajah);
      await tester.pumpAndSettle();

      // Drawer terbuka → kembali hanya menutup drawer.
      tester.state<ScaffoldState>(find.byType(Scaffold).first).openDrawer();
      await tester.pumpAndSettle();
      expect(find.byType(AppDrawer), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AppDrawer), findsNothing);
      expect(shell.indexAktif, MainShell.tabJelajah);

      // Kembali dari Jelajah → Beranda (MainShell tetap terbuka).
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(shell.indexAktif, MainShell.tabBeranda);
      expect(find.byType(MainShell), findsOneWidget);
      await bongkar(tester);
    });

    test('teks Panduan & FAQ sesuai alur aplikasi (dari konstanta)', () {
      const faq = PengaturanStrings.faq;
      String jawaban(String awalTanya) =>
          faq.firstWhere((f) => f.$1.startsWith(awalTanya)).$2;

      // Panduan "Jadi mentor" memakai rumusan "minimal semester 3" (= tur).
      final mentor = PengaturanStrings.langkahPanduanIsi.firstWhere(
        (l) => l.$1 == ProfilStrings.jadiMentor,
      );
      expect(mentor.$2, startsWith('Minimal semester 3'));
      // FAQ mentor tetap menyebut syarat lengkap.
      expect(
        jawaban('Bagaimana cara menjadi mentor'),
        contains(
          'minimal semester 3, IPK minimal 3,00, dan nilai mata kuliah minimal A-',
        ),
      );
      // Ubah sandi lewat sheet Ubah profil (label tombol yang sebenarnya).
      expect(
        jawaban('Bagaimana mengganti kata sandi'),
        startsWith(
          'Di Profil, ketuk ${ProfilStrings.ubahProfil}, lalu ${ProfilStrings.ubahSandi}.',
        ),
      );
      // Nama layar = judul AppBar ("Detail sirkel"), menu = label aslinya.
      expect(
        jawaban('Bagaimana cara melaporkan'),
        startsWith(
          'Di ${SirkelStrings.judulDetail}, ketuk menu titik tiga lalu '
          '${SirkelStrings.laporkan}',
        ),
      );
      expect(
        jawaban('Bagaimana cara bergabung'),
        contains(SirkelStrings.gabung),
      );
      expect(
        jawaban('Bagaimana memberi nilai'),
        contains(SirkelSayaStrings.beriNilai),
      );
      for (final (tanya, isi) in faq) {
        expect('$tanya $isi', isNot(contains('Detail Sirkel')), reason: tanya);
      }
      for (final (judul, isi) in PengaturanStrings.langkahPanduanIsi) {
        expect(isi, isNot(contains('contoh soal')), reason: judul);
      }
    });

    testWidgets('render banner 4 ukuran × 2 tema (terbuka sungguhan)', (
      tester,
    ) async {
      for (final ukuran in _ukuranRender) {
        for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
          final alasan =
              '${ukuran.width.toInt()}×${ukuran.height.toInt()} ${mode.name}';
          await bongkar(tester);
          DummyData.resetUntukTes();
          await pasangAplikasiKabar(tester, ukuran: ukuran, mode: mode);
          _kabarMentorPanjang(tester);
          await tester.pumpAndSettle();
          expect(banner(), findsOneWidget, reason: alasan);
          final kotak = tester.getRect(banner());
          expect(
            kotak.width,
            lessThanOrEqualTo(LetakPesan.lebarMaks),
            reason: alasan,
          );
          // 9-C16: di tengah, dan tidak pernah selebar layar.
          expect(
            kotak.center.dx,
            closeTo(ukuran.width / 2, 0.01),
            reason: alasan,
          );
          expect(
            kotak.left,
            greaterThanOrEqualTo(LetakPesan.sisaLebar / 2 - 0.01),
            reason: alasan,
          );
          // Di bawah status bar (padding sistem HP) dan target ketuk ≥ 48.
          expect(
            kotak.top,
            greaterThanOrEqualTo(
              tester.view.padding.top / tester.view.devicePixelRatio,
            ),
            reason: alasan,
          );
          expect(kotak.height, greaterThanOrEqualTo(48), reason: alasan);
          expect(tester.takeException(), isNull, reason: alasan);
        }
      }
      await bongkar(tester);
    });
  });

  group('Iterasi 9 (9-C2): Beranda tanpa sesi, ajakan penilaian, label '
      'bintang', () {
    /// Mencatat panggilan HapticFeedback (argumen 'HapticFeedbackType.*').
    List<String> catatGetar(WidgetTester tester) {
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

    test('label bintang bermakna; tooltip tetap "N dari 5 bintang"', () {
      expect(
        [for (var i = 1; i <= 5; i++) SirkelSayaStrings.maknaBintang(i)],
        [
          'Kurang membantu',
          'Lumayan',
          'Cukup membantu',
          'Membantu',
          'Sangat membantu',
        ],
      );
      expect(SirkelSayaStrings.labelBintang(4), '4 dari 5 bintang');
      expect(BerandaStrings.ajakanSesiJudul, isNot(endsWith('.')));
    });

    testWidgets('akun baru tanpa sesi → kartu ajakan menggantikan kartu sesi; '
        '"Cari sirkel" membuka Jelajah ber-filter mata kuliah KRS pertama '
        'yang punya sirkel', (tester) async {
      daftarAkunTi2024();
      expect(DummyData.jadwalPengguna(), isEmpty);
      await pasangShell(tester, const Size(360, 800));
      final shell = tester.state<MainShellState>(find.byType(MainShell));

      expect(find.byType(AjakanSesiCard), findsOneWidget);
      expect(find.byType(HariIniCard), findsNothing);
      expect(find.text(BerandaStrings.ajakanSesiJudul), findsOneWidget);
      // Akun baru juga tidak punya sesi selesai → tanpa ajakan penilaian.
      expect(find.byType(AjakanPenilaianCard), findsNothing);

      final mendatang = DummyData.sirkelMendatang();
      final mk = DummyData.mataKuliahKrs.firstWhere(
        (m) => mendatang.any((s) => s.mataKuliah == m),
      );
      // 9.2b: font test lebar membuat kartu tinggi; tombol digulir ke
      // tengah dulu agar ketukan tidak jatuh di luar layar.
      final cari = find.descendant(
        of: find.byType(AjakanSesiCard),
        matching: find.text(BerandaStrings.cariSirkel),
      );
      await _gulirKeTengahC92(tester, cari);
      await tester.tap(cari);
      await tester.pumpAndSettle();
      expect(shell.indexAktif, MainShell.tabJelajah);
      expect(find.widgetWithText(InputChip, mk), findsOneWidget);
    });

    testWidgets(
      'punya sesi mendatang (Nadia) → kartu sesi, tanpa kartu ajakan',
      (tester) async {
        await pasangShell(tester, const Size(360, 800));
        expect(find.byType(HariIniCard), findsOneWidget);
        expect(find.byType(AjakanSesiCard), findsNothing);
      },
    );

    testWidgets('Nadia: ajakan penilaian sesi selesai; ketuk bintang 4 → sheet '
        'terisi 4 ("Membantu") → Kirim → kartu hilang, nilai tersimpan, getar '
        'ringan lalu berhasil', (tester) async {
      await pasangShell(tester, const Size(360, 800));
      final sirkelProvider = providerDari<SirkelProvider>(tester);
      final sesi = sirkelProvider.perluDinilai().first;
      final mk = DummyData.cariSirkel(sesi.sirkelId)!.mataKuliah;
      final kartu = find.byType(AjakanPenilaianCard);
      expect(kartu, findsOneWidget);
      expect(
        find.descendant(of: kartu, matching: find.textContaining(mk)),
        findsOneWidget,
      );
      final getar = catatGetar(tester);

      final bintang4 = find.descendant(
        of: kartu,
        matching: find.byTooltip(SirkelSayaStrings.labelBintang(4)),
      );
      await _gulirKeTengahC92(tester, bintang4);
      await tester.tap(bintang4);
      await tester.pumpAndSettle();
      final sheet = find.byType(BottomSheet);
      expect(sheet, findsOneWidget);
      expect(
        find.descendant(
          of: sheet,
          matching: find.text(SirkelSayaStrings.maknaBintang(4)),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sheet, matching: find.byIcon(Icons.star_rounded)),
        findsNWidgets(4),
      );
      final kirim = find.descendant(
        of: sheet,
        matching: find.widgetWithText(FilledButton, SirkelSayaStrings.kirim),
      );
      expect(tester.widget<FilledButton>(kirim).onPressed, isNotNull);

      await Scrollable.ensureVisible(tester.element(kirim), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(kirim);
      await tester.pumpAndSettle();
      expect(sirkelProvider.bintangSesi(sesi), 4);
      expect(sirkelProvider.perluDinilai(), isNot(contains(sesi)));
      expect(kartu, findsNothing);
      expect(getar, [
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.mediumImpact',
      ]);
    });

    testWidgets('label di bawah bintang mengikuti nilai yang dipilih', (
      tester,
    ) async {
      await pasangShell(tester, const Size(360, 800));
      final kartu = find.byType(AjakanPenilaianCard);
      final bintang1 = find.descendant(
        of: kartu,
        matching: find.byTooltip(SirkelSayaStrings.labelBintang(1)),
      );
      await _gulirKeTengahC92(tester, bintang1);
      await tester.tap(bintang1);
      await tester.pumpAndSettle();
      final sheet = find.byType(BottomSheet);
      for (final n in [1, 5, 2]) {
        if (n != 1) {
          final bintang = find.descendant(
            of: sheet,
            matching: find.byTooltip(SirkelSayaStrings.labelBintang(n)),
          );
          await Scrollable.ensureVisible(
            tester.element(bintang),
            alignment: 0.5,
          );
          await tester.pumpAndSettle();
          await tester.tap(bintang);
          await tester.pumpAndSettle();
        }
        expect(
          find.descendant(
            of: sheet,
            matching: find.text(SirkelSayaStrings.maknaBintang(n)),
          ),
          findsOneWidget,
          reason: '$n bintang',
        );
      }
    });

    testWidgets('render Beranda akun baru (kartu ajakan) & Nadia (kartu '
        'penilaian), 4 ukuran × 2 tema', (tester) async {
      await _ujiRender(
        tester,
        () => const MainShell(),
        sebelum: daftarAkunTi2024,
        siapkan: (tester) async {
          expect(find.byType(AjakanSesiCard), findsOneWidget);
        },
      );
      await _ujiRender(
        tester,
        () => const MainShell(),
        siapkan: (tester) async {
          expect(find.byType(AjakanPenilaianCard), findsOneWidget);
        },
      );
    });
  });

  group('Iterasi 9 (9-C3): ringkasan minggu ini, lanjutkan bacaan, avatar '
      'inisial, riwayat sirkel dibatalkan', () {
    /// MainShell dengan semua route aplikasi (Pembaca, Notifikasi, Detail).
    Future<void> pasangShellC93(WidgetTester tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: const MainShell(),
            routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// Teks ringkasan minggu ini yang diharapkan dari getter data.
    String ringkasanC93() {
      final r = DummyData.ringkasanMingguIni;
      return r.sesi == 0
          ? BerandaStrings.mingguIniKosong
          : BerandaStrings.ringkasanMinggu(r.sesi, formatJam(r.jam));
    }

    /// Materi pertama yang punya minimal 3 bagian.
    Materi materiPanjangC93() =>
        DummyData.semuaMateri.firstWhere((m) => m.jumlahBagian >= 3);

    /// Raka (mentor s1) membatalkan s1, lalu Nadia aktif lagi.
    void rakaBatalkanS1C93() {
      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      expect(DummyData.batalkanSirkel('s1'), HasilBatal.berhasil);
      DummyData.aktifkanAkunUntukTes(AkunData.nadia.email);
    }

    testWidgets('ringkasan minggu ini di header sesuai getter (Nadia & akun '
        'baru), tanpa kartu baru', (tester) async {
      await pasangShellC93(tester);
      expect(find.text(ringkasanC93()), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      DummyData.resetUntukTes();
      daftarAkunTi2024();
      expect(DummyData.ringkasanMingguIni.sesi, 0);
      await pasangShellC93(tester);
      expect(find.text(BerandaStrings.mingguIniKosong), findsOneWidget);
      expect(BerandaStrings.mingguIniKosong, isNot(endsWith('.')));
    });

    testWidgets('lanjutkan bacaan: muncul setelah materi dibuka, membuka '
        'Pembaca di bagian terakhir, hilang setelah selesai', (tester) async {
      await pasangShellC93(tester);
      expect(find.byType(LanjutBacaCard), findsNothing);

      final m = materiPanjangC93();
      providerDari<MateriProvider>(tester).catatBagian(m.id, 2);
      await tester.pumpAndSettle();
      final kartu = find.byType(LanjutBacaCard);
      expect(kartu, findsOneWidget);
      expect(
        find.descendant(of: kartu, matching: find.text(m.judul)),
        findsOneWidget,
      );
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.descendant(
                of: kartu,
                matching: find.byType(LinearProgressIndicator),
              ),
            )
            .value,
        providerDari<MateriProvider>(tester).rasioBaca(m.id),
      );

      await _gulirKeTengahC92(tester, kartu);
      await tester.tap(find.text(BerandaStrings.lanjutBaca));
      await tester.pumpAndSettle();
      final pembaca = find.byType(PembacaMateriScreen);
      expect(pembaca, findsOneWidget);
      expect(
        tester
            .widget<PageView>(
              find
                  .descendant(of: pembaca, matching: find.byType(PageView))
                  .first,
            )
            .controller
            ?.initialPage,
        2,
      );
      // 9-E8: kartunya membesar menjadi Pembaca.
      expect(ModalRoute.of(tester.element(pembaca)), isA<RuteZoom<dynamic>>());
      Navigator.of(tester.element(pembaca)).pop();
      await tester.pumpAndSettle();

      providerDari<MateriProvider>(tester).tandaiSelesai(m.id);
      await tester.pumpAndSettle();
      expect(find.byType(LanjutBacaCard), findsNothing);
    });

    testWidgets('urutan Beranda: sesi → bento → penilaian → lanjutkan bacaan '
        '→ Mata kuliahmu', (tester) async {
      DummyData.catatBagianMateri(materiPanjangC93().id, 1);
      await pasangShellC93(tester);
      double atas(Finder f) => tester.getTopLeft(f).dy;
      final sesi = find.byType(HariIniCard);
      final bento = find.byType(UbinStat).first;
      final penilaian = find.byType(AjakanPenilaianCard);
      final lanjut = find.byType(LanjutBacaCard);
      final mk = find.text(BerandaStrings.mataKuliahmu);
      for (final f in [sesi, bento, penilaian, lanjut, mk]) {
        expect(f, findsOneWidget);
      }
      expect(atas(sesi), lessThan(atas(bento)));
      expect(atas(bento), lessThan(atas(penilaian)));
      expect(atas(penilaian), lessThan(atas(lanjut)));
      expect(atas(lanjut), lessThan(atas(mk)));
    });

    testWidgets('AvatarStack: avatar tanpa foto menampilkan inisial nama, '
        'warna bergantian', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: Center(
              child: AvatarStack(
                images: ['', '', ''],
                nama: ['Budi Santoso', 'Ayu', 'Citra Lestari'],
              ),
            ),
          ),
        ),
      );
      expect(find.text('BS'), findsOneWidget);
      expect(find.text('A'), findsOneWidget);
      expect(find.text('CL'), findsOneWidget);
      expect(find.byIcon(Icons.person), findsNothing);
      final latar = [
        for (final e in tester.widgetList<CircleAvatar>(
          find.byType(CircleAvatar),
        ))
          e.backgroundColor,
      ];
      expect(latar.toSet().length, 3);
    });

    testWidgets('SirkelCard: peserta pool tanpa foto tampil sebagai inisial', (
      tester,
    ) async {
      final sirkel = DummyData.sirkelMendatang().firstWhere(
        (s) => s.anggota.isNotEmpty && s.anggota.every((a) => a.avatar.isEmpty),
      );
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(body: SirkelCard(sirkel: sirkel)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AvatarStack),
          matching: find.text(UserAvatar.inisial(sirkel.anggota.first.nama)),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: find.byType(AvatarStack),
          matching: find.byIcon(Icons.person),
        ),
        findsNothing,
      );
    });

    testWidgets('Raka membatalkan s1 → Nadia: kabar di Notifikasi (ketuk → '
        'Detail), s1 di Riwayat berlabel Dibatalkan tanpa tombol nilai, hilang '
        'dari Jadwal', (tester) async {
      final s1 = DummyData.cariSirkel('s1')!;
      rakaBatalkanS1C93();
      await pasangShellC93(tester);
      // Kartu sesi Beranda bukan s1.
      expect(
        find.descendant(
          of: find.byType(HariIniCard),
          matching: find.text(s1.judul),
        ),
        findsNothing,
      );

      // Notifikasi pembatalan → Detail Sirkel s1 (berlabel Dibatalkan).
      Navigator.of(tester.element(find.byType(MainShell)))
          .pushNamed(AppRoutes.notifikasi);
      await tester.pumpAndSettle();
      final kabar = find.textContaining('dibatalkan mentor');
      expect(kabar, findsOneWidget);
      await tester.tap(kabar);
      await tester.pumpAndSettle();
      expect(find.byType(DetailSirkelScreen), findsOneWidget);
      expect(labelStatus(SirkelStrings.dibatalkan), findsWidgets);

      // Sirkel saya: Jadwal tanpa s1; Riwayat memuat s1 berlabel Dibatalkan.
      await tester.pumpWidget(const SizedBox.shrink());
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const SirkelSayaScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(s1.judul), findsNothing);
      final selesai = DummyData.riwayatPengguna().length;
      expect(find.text(SirkelSayaStrings.riwayat(selesai + 1)), findsOneWidget);
      await bukaTabRiwayat(tester);
      // s1 (waktunya paling baru) berada paling atas daftar Riwayat.
      final kartuS1 = find.widgetWithText(SirkelCard, s1.judul);
      expect(kartuS1, findsOneWidget);
      expect(
        find.descendant(
          of: kartuS1,
          matching: labelStatus(SirkelStrings.dibatalkan),
        ),
        findsOneWidget,
      );
      // Item s1 (kolom terdekat di atas kartunya) tanpa tombol nilai.
      final itemS1 = find
          .ancestor(of: kartuS1, matching: find.byType(Column))
          .first;
      expect(
        find.descendant(
          of: itemS1,
          matching: find.text(SirkelSayaStrings.beriNilai),
        ),
        findsNothing,
      );
      expect(
        DummyData.sesiPerluDinilaiSejak(DateTime.now()).map((s) => s.sirkelId),
        isNot(contains('s1')),
      );
    });

    testWidgets('render Beranda dengan ringkasan, penilaian, dan lanjutkan '
        'bacaan 4 ukuran × 2 tema', (tester) async {
      await _ujiRender(
        tester,
        () => const MainShell(),
        sebelum: () => DummyData.catatBagianMateri(materiPanjangC93().id, 1),
        siapkan: (tester) async {
          expect(find.byType(AjakanPenilaianCard), findsOneWidget);
          expect(find.byType(LanjutBacaCard), findsOneWidget);
        },
      );
    });
  });

  group('Iterasi 9 (9-C4): teks bersama & audit teks shell', () {
    /// Memasang [layar] dengan provider aplikasi di 360×800.
    Future<void> pasangC94(WidgetTester tester, Widget layar) async {
      _aturLayarUji(tester, const Size(360, 800));
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: layar,
            routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    test('"Cari sirkel" satu konstanta bersama; "Tinggal N lagi" sama dengan '
        'Profil; FAQ nilai menyebut kartu Beranda', () {
      expect(AppStrings.cariSirkel, 'Cari sirkel');
      expect(
        identical(BerandaStrings.cariSirkel, AppStrings.cariSirkel),
        isTrue,
      );
      expect(
        identical(SirkelSayaStrings.cariSirkel, AppStrings.cariSirkel),
        isTrue,
      );
      expect(
        identical(ProfilStrings.aksiCariSirkel, AppStrings.cariSirkel),
        isTrue,
      );
      // T3: satu rumusan, tanpa tanda seru.
      expect(BerandaStrings.tinggalLagi(2), ProfilStrings.sisaMenujuLencana(2));
      expect(BerandaStrings.tinggalLagi(2), 'Tinggal 2 lagi');
      final nilai = PengaturanStrings.faq.firstWhere(
        (f) => f.$1.startsWith('Bagaimana memberi nilai'),
      );
      expect(nilai.$2, contains('Beranda'));
      expect(nilai.$2, contains(SirkelSayaStrings.beriNilai));
      // T7: nama layar di teks = judul AppBar (huruf kapital hanya di awal).
      for (final (tanya, isi) in PengaturanStrings.faq) {
        expect(
          '$tanya $isi',
          isNot(contains(RegExp('Sirkel Saya|Detail Sirkel|Ruang Materi'))),
          reason: tanya,
        );
      }
    });

    testWidgets('akun baru: Beranda (kartu ajakan) & Sirkel saya memakai '
        'AppStrings.cariSirkel', (tester) async {
      daftarAkunTi2024();
      await pasangC94(tester, const MainShell());
      expect(
        find.descendant(
          of: find.byType(AjakanSesiCard),
          matching: find.text(AppStrings.cariSirkel),
        ),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      DummyData.resetUntukTes();
      daftarAkunTi2024();
      await pasangC94(tester, const SirkelSayaScreen());
      expect(find.text(AppStrings.cariSirkel), findsWidgets);
    });
  });

  group('Iterasi 9 (9-C5): galat saat ditekan di sheet Beranda', () {
    testWidgets('Atur mata kuliah tanpa pilihan: Simpan menampilkan galat, '
        'sheet tetap terbuka; dipilih lagi → tersimpan', (tester) async {
      await pasangShell(tester, const Size(360, 800));
      await _ketuk(tester, find.text(BerandaStrings.atur));
      final sheet = find.byType(BottomSheet);
      Finder chip(String mk) => find.descendant(
        of: sheet,
        matching: find.widgetWithText(FilterChip, mk),
      );
      for (final mk in DummyData.mataKuliahKrs) {
        await _ketuk(tester, chip(mk));
      }
      final simpan = find.descendant(
        of: sheet,
        matching: find.widgetWithText(FilledButton, BerandaStrings.simpan),
      );
      await _ketuk(tester, simpan);
      expect(find.text(BerandaStrings.aturWajib), findsOneWidget);
      expect(find.byType(TeksGalat), findsOneWidget);
      expect(sheet, findsOneWidget);

      await _ketuk(tester, chip(DummyData.mataKuliahKrs.first));
      expect(find.byType(TeksGalat), findsNothing);
      await _ketuk(tester, simpan);
      expect(sheet, findsNothing);
      expect(find.text(BerandaStrings.aturTersimpan), findsOneWidget);
    });

    testWidgets('galat bintang diumumkan pembaca layar (liveRegion)', (
      tester,
    ) async {
      await pasangShell(tester, const Size(360, 800));
      // Sheet dibuka dari Sirkel saya tanpa bintang terpilih.
      final sesi = providerDari<SirkelProvider>(tester).perluDinilai().first;
      showPenilaianSheet(tester.element(find.byType(MainShell)), sesi: sesi);
      await tester.pumpAndSettle();
      await _ketuk(
        tester,
        find.widgetWithText(FilledButton, SirkelSayaStrings.kirim),
      );
      final galat = find.text(SirkelSayaStrings.bintangWajib);
      expect(galat, findsOneWidget);
      expect(
        find.ancestor(
          of: galat,
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && (w.properties.liveRegion ?? false),
          ),
        ),
        findsOneWidget,
      );
    });
  });

  group('Iterasi 9 (9-C6): bar navigasi kaca, pindah tab halus, judul '
      'besar', () {
    /// Memasang [layar] seperti di aplikasi (gulir memantul) pada [ukuran]
    /// dengan padding sistem HP.
    Future<void> pasangC96(
      WidgetTester tester,
      Widget layar, {
      Size ukuran = const Size(360, 800),
      bool animasiMati = false,
    }) async {
      _aturLayarUji(tester, ukuran);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            scrollBehavior: const PerilakuGulirSirkel(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(disableAnimations: animasiMati),
              child: child!,
            ),
            home: layar,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// Area gulir vertikal utama di dalam [layar].
    ScrollableState gulirUtamaC96(WidgetTester tester, Finder layar) => tester
        .stateList<ScrollableState>(
          find.descendant(of: layar, matching: find.byType(Scrollable)),
        )
        .firstWhere(
          (s) => axisDirectionToAxis(s.axisDirection) == Axis.vertical,
        );

    /// Menggulir sampai ujung bawah. Daftar lazy memperbarui panjangnya saat
    /// digulir, jadi diulang sampai posisinya tetap.
    Future<void> keUjungBawahC96(
      WidgetTester tester,
      ScrollableState gulir,
    ) async {
      for (var i = 0; i < 20; i++) {
        final posisi = gulir.position;
        if (posisi.pixels >= posisi.maxScrollExtent) break;
        posisi.jumpTo(posisi.maxScrollExtent);
        await tester.pumpAndSettle();
      }
    }

    /// Mencatat panggilan HapticFeedback (argumen 'HapticFeedbackType.*').
    List<String> catatGetarC96(WidgetTester tester) {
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

    Finder tabC96(String label) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );

    /// Seberapa terlihat isi tab (9-R11: 1 − kepekatan selubungnya) dan
    /// skalanya.
    (double, double) isiTabC96(WidgetTester tester) {
      final tumpukan = find.byType(IndexedStack).first;
      final selubung = find.byKey(MainShellState.kunciSelubung);
      final terlihat = selubung.evaluate().isEmpty
          ? 1.0
          : 1 - tester.widget<ColoredBox>(selubung).color.a;
      final skala = tester.widget<ScaleTransition>(
        find
            .ancestor(of: tumpukan, matching: find.byType(ScaleTransition))
            .first,
      );
      return (terlihat, skala.scale.value);
    }

    testWidgets('aplikasi memakai PerilakuGulirSirkel', (tester) async {
      await tester.pumpWidget(const SirkelApp());
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).scrollBehavior,
        isA<PerilakuGulirSirkel>(),
      );
      // Biarkan timer Splash selesai agar tidak ada timer tertunda.
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('360×800: isi keempat tab tergulir di belakang kapsul kaca, '
        'dan isi terakhirnya bisa digulir sampai di atasnya', (tester) async {
      await pasangC96(tester, const MainShell());
      final bar = tester.getRect(find.byType(NavigationBar));
      // 9-C8: kapsulnya mengambang di atas bar sistem.
      expect(bar.bottom, 800 - _paddingSistem);
      final kaca = tester.widget<KacaBuram>(
        find.ancestor(
          of: find.byType(NavigationBar),
          matching: find.byType(KacaBuram),
        ),
      );
      // 9-C13: sudut 28, sepusat dengan pilnya.
      expect(kaca.bentuk, KacaBuram.bentukLembar);

      for (final (tab, jenis) in const [
        (MainShell.tabBeranda, BerandaScreen),
        (MainShell.tabJelajah, JelajahScreen),
        (MainShell.tabMateri, RuangMateriScreen),
        (MainShell.tabProfil, ProfilScreen),
      ]) {
        tester.state<MainShellState>(find.byType(MainShell)).pindahTab(tab);
        await tester.pumpAndSettle();
        final layar = find.byType(jenis);
        final gulir = gulirUtamaC96(tester, layar);
        // Area gulir sampai ke tepi bawah layar, bukan berhenti di atas bar.
        expect(
          tester.getRect(find.byWidget(gulir.widget)).bottom,
          800,
          reason: '$jenis',
        );
        await keUjungBawahC96(tester, gulir);
        expect(gulir.position.pixels, greaterThan(0), reason: '$jenis');
        for (final teks
            in find
                .descendant(of: layar, matching: find.byType(Text))
                .evaluate()) {
          // Lewat elemennya, bukan find.byWidget: Text const bisa dipakai di
          // beberapa tempat sekaligus.
          final kotak = teks.renderObject! as RenderBox;
          expect(
            kotak.localToGlobal(Offset(0, kotak.size.height)).dy,
            lessThanOrEqualTo(bar.top),
            reason: '$jenis: ${teks.widget}',
          );
        }
      }
    });

    testWidgets('Jelajah (mentor): FAB di atas bar kaca, kartu terakhir di '
        'atas FAB', (tester) async {
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await pasangC96(
        tester,
        const MainShell(initialIndex: MainShell.tabJelajah),
      );
      final bar = tester.getRect(find.byType(NavigationBar));
      final fab = find.byType(FloatingActionButton);
      expect(tester.getRect(fab).bottom, lessThan(bar.top));

      await keUjungBawahC96(
        tester,
        gulirUtamaC96(tester, find.byType(JelajahScreen)),
      );
      expect(tester.getRect(fab).bottom, lessThan(bar.top));
      expect(
        tester.getRect(find.byType(SirkelCard).last).bottom,
        lessThanOrEqualTo(tester.getRect(fab).top),
      );
    });

    testWidgets('pindah tab: isi memudar & membesar masuk sekali lalu diam, '
        'getar ringan sekali; mengetuk tab yang sama tidak bergetar', (
      tester,
    ) async {
      await pasangC96(tester, const MainShell());
      final getar = catatGetarC96(tester);
      expect(isiTabC96(tester), (1.0, 1.0));

      await tester.tap(tabC96(ShellStrings.materi));
      await tester.pump();
      await tester.pump(AppMotion.sedang ~/ 5);
      final (pudar, skala) = isiTabC96(tester);
      expect(pudar, inExclusiveRange(0, 1));
      expect(skala, inExclusiveRange(AppMotion.skalaTab, 1));

      await tester.pumpAndSettle();
      expect(isiTabC96(tester), (1.0, 1.0));
      expect(find.byType(RuangMateriScreen), findsOneWidget);
      expect(getar, ['HapticFeedbackType.selectionClick']);

      await tester.tap(tabC96(ShellStrings.materi));
      await tester.pump();
      expect(isiTabC96(tester), (1.0, 1.0));
      await tester.pumpAndSettle();
      expect(getar, hasLength(1));
    });

    testWidgets('pindah tab dengan animasi dimatikan: isi tab langsung utuh, '
        'getar ringan tetap sekali', (tester) async {
      await pasangC96(tester, const MainShell(), animasiMati: true);
      final getar = catatGetarC96(tester);
      await tester.tap(tabC96(ShellStrings.profil));
      await tester.pump();
      expect(find.byType(ProfilScreen), findsOneWidget);
      expect(isiTabC96(tester), (1.0, 1.0));
      await tester.pumpAndSettle();
      expect(getar, ['HapticFeedbackType.selectionClick']);
    });

    testWidgets('SliverJudulBesar: di puncak judul besar tanpa kaca; digulir → '
        'judul di kapsul kaca; kembali ke puncak → semula', (tester) async {
      // Layar pendek agar halaman pasti bisa digulir melewati judul besar.
      await pasangC96(
        tester,
        const BantuanScreen(),
        ukuran: const Size(360, 560),
      );
      final besar = find.byKey(SliverJudulBesar.kunciJudulBesar);
      final kecil = find.byKey(SliverJudulBesar.kunciJudulKecil);
      final kapsul = find.byKey(KapsulJudul.kunciKaca);

      expect(tester.widget<Text>(besar).data, PengaturanStrings.judulBantuan);
      expect(kecil, findsNothing);
      expect(kapsul, findsNothing);
      // Judul tetap header bagi pembaca layar.
      expect(
        find.ancestor(
          of: besar,
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && (w.properties.header ?? false),
          ),
        ),
        findsWidgets,
      );

      final gulir = gulirUtamaC96(tester, find.byType(BantuanScreen));
      await keUjungBawahC96(tester, gulir);
      expect(besar, findsNothing);
      expect(tester.widget<Text>(kecil).data, PengaturanStrings.judulBantuan);
      expect(
        find.ancestor(of: kecil, matching: find.byType(AppBar)),
        findsOneWidget,
      );
      expect(kapsul, findsOneWidget);
      expect(tester.getSize(kapsul).height, KapsulJudul.tinggi);
      // Kapsulnya (maskot + judul) di tengah bar ringkas.
      expect(tester.getCenter(kapsul).dx, moreOrLessEquals(180, epsilon: 1));
      expect(
        tester.getRect(kecil).left,
        greaterThan(tester.getRect(find.byType(RumahMaskot)).right),
      );

      gulir.position.jumpTo(0);
      await tester.pumpAndSettle();
      expect(besar, findsOneWidget);
      expect(kecil, findsNothing);
      expect(kapsul, findsNothing);
    });

    testWidgets('SliverJudulBesar: ditarik melewati atas → judul besar '
        'membesar (maks 5%), dilepas → kembali', (tester) async {
      await pasangC96(tester, const BantuanScreen());
      double skalaJudul() => tester
          .widget<Transform>(
            find
                .ancestor(
                  of: find.byKey(SliverJudulBesar.kunciJudulBesar),
                  matching: find.byType(Transform),
                )
                .first,
          )
          .transform
          .entry(0, 0);
      expect(skalaJudul(), 1);

      final jari = await tester.startGesture(const Offset(180, 300));
      await jari.moveBy(const Offset(0, 40));
      await jari.moveBy(const Offset(0, 200));
      await tester.pump();
      expect(skalaJudul(), greaterThan(1));
      expect(skalaJudul(), lessThanOrEqualTo(1.0501));

      await jari.up();
      await tester.pumpAndSettle();
      expect(skalaJudul(), moreOrLessEquals(1, epsilon: 0.001));
    });

    testWidgets('render Notifikasi, Pengaturan, Bantuan, Tentang berjudul '
        'besar, digulir sampai ujung', (tester) async {
      for (final (judul, layar) in const [
        (NotifikasiStrings.judul, NotifikasiScreen()),
        (PengaturanStrings.judul, PengaturanScreen()),
        (PengaturanStrings.judulBantuan, BantuanScreen()),
        (PengaturanStrings.judulTentang, TentangScreen()),
      ]) {
        await _ujiRender(
          tester,
          () => layar,
          label: judul,
          siapkan: (tester) async {
            expect(
              tester
                  .widget<Text>(find.byKey(SliverJudulBesar.kunciJudulBesar))
                  .data,
              judul,
            );
            await _gulirSampaiUjungC(tester);
          },
        );
      }
    });
  });

  group('Iterasi 9 (9-C7): Gerak & animasi, rail kaca, judul besar Beranda & '
      'Sirkel saya, avatar', () {
    /// Memasang [layar] seperti di aplikasi (gulir memantul, padding sistem).
    Future<void> pasangC97(
      WidgetTester tester,
      Widget layar, {
      Size ukuran = const Size(360, 800),
    }) async {
      _aturLayarUji(tester, ukuran);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            scrollBehavior: const PerilakuGulirSirkel(),
            home: layar,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// Meniru HP yang animasi sistemnya dimatikan.
    void matikanAnimasiSistemC97(WidgetTester tester) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      addTearDown(() => BindingSirkel.timpaAnimasiMati = null);
    }

    /// Menarik halaman ke bawah dari [awal] sampai penyegaran berjalan, lalu
    /// menunggu selesai.
    Future<void> tarikC97(WidgetTester tester, Offset awal) async {
      final jari = await tester.startGesture(awal);
      await jari.moveBy(const Offset(0, 40));
      for (var i = 0; i < 8; i++) {
        await jari.moveBy(const Offset(0, 50));
        await tester.pump();
      }
      await jari.up();
      await tester.pump(AppMotion.segarkan);
      await tester.pumpAndSettle();
    }

    /// Tombol di bar judul [layar] yang sedang berupa kaca.
    int tombolKacaC97(WidgetTester tester, Finder layar) => tester
        .widgetList<TombolKaca>(
          find.descendant(
            of: find.descendant(of: layar, matching: find.byType(AppBar)),
            matching: find.byType(TombolKaca),
          ),
        )
        .where((t) => t.melayang)
        .length;

    testWidgets('modeGerak: animasi sistem mati → Selalu tampil & Kurangi '
        'menimpanya, Ikuti sistem mengikutinya', (tester) async {
      matikanAnimasiSistemC97(tester);
      const isi = Key('isi');
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            builder: (context, child) => GerakAplikasi(child: child!),
            home: const SizedBox(key: isi),
          ),
        ),
      );
      bool mati() =>
          MediaQuery.disableAnimationsOf(tester.element(find.byKey(isi)));
      final pengaturan = providerDari<PengaturanProvider>(tester);

      expect(pengaturan.modeGerak, ModeGerak.selaluTampil);
      expect(mati(), isFalse);
      expect(BindingSirkel.timpaAnimasiMati, isFalse);

      pengaturan.aturModeGerak(ModeGerak.ikutiSistem);
      await tester.pump();
      expect(mati(), isTrue);
      expect(BindingSirkel.timpaAnimasiMati, isNull);

      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      await tester.pump();
      expect(mati(), isFalse);

      pengaturan.aturModeGerak(ModeGerak.kurangi);
      await tester.pump();
      expect(mati(), isTrue);
      expect(BindingSirkel.timpaAnimasiMati, isTrue);
      expect(
        AppMotion.durasi(tester.element(find.byKey(isi)), AppMotion.panjang),
        Duration.zero,
      );
    });

    testWidgets('SirkelApp: bawaan Selalu tampil → gerak berjalan walau '
        'animasi sistem dimatikan', (tester) async {
      matikanAnimasiSistemC97(tester);
      await tester.pumpWidget(const SirkelApp());
      final konteks = tester.element(find.byType(Navigator).first);
      expect(AppMotion.durasi(konteks, AppMotion.panjang), AppMotion.panjang);
      // Biarkan timer Splash selesai agar tidak ada timer tertunda.
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('Pengaturan: tiga pilihan "Gerak dan kaca" bertombol radio; '
        'Kurangi tersimpan di PengaturanProvider', (tester) async {
      await pasangC97(tester, const PengaturanScreen());
      await _bukaBarisC27(tester, PengaturanStrings.gerakDanKaca);
      expect(find.byType(RadioListTile<ModeGerak>), findsNWidgets(3));
      final grup = tester.widget<RadioGroup<ModeGerak>>(
        find.byType(RadioGroup<ModeGerak>),
      );
      expect(grup.groupValue, ModeGerak.selaluTampil);

      await _ketuk(
        tester,
        find.widgetWithText(
          RadioListTile<ModeGerak>,
          PengaturanStrings.gerakKurangi,
        ),
      );
      expect(
        providerDari<PengaturanProvider>(tester).modeGerak,
        ModeGerak.kurangi,
      );
      // Mode tema tidak ikut berubah.
      expect(
        providerDari<PengaturanProvider>(tester).modeTema,
        ThemeMode.light,
      );
    });

    // 9-C8: garis kanan diganti kapsul kaca yang mengambang.
    testWidgets('NavigationRail di dalam kapsul KacaBuram yang tidak menyentuh '
        'tepi layar', (tester) async {
      await pasangC97(tester, const MainShell(), ukuran: const Size(1280, 800));
      final kapsul = find.ancestor(
        of: find.byType(NavigationRail),
        matching: find.byType(KacaBuram),
      );
      final kaca = tester.widget<KacaBuram>(kapsul);
      expect(kaca.varian, VarianKaca.tebal);
      expect(kaca.bentuk, isNotNull);
      final kotak = tester.getRect(kapsul);
      expect(kotak.left, greaterThan(0));
      expect(kotak.top, greaterThan(0));
      expect(kotak.bottom, lessThan(800));
      expect(find.byType(VerticalDivider), findsNothing);
    });

    testWidgets('Beranda: digulir → sapaan & nama berganti kapsul kaca berisi '
        'maskot & "Beranda" (tanpa maskot: avatar kecil); tombol menu ikut '
        'menjadi kaca', (tester) async {
      await pasangC97(tester, const MainShell());
      final layar = find.byType(BerandaScreen);
      final nama = providerDari<AuthProvider>(tester).pengguna!.nama
          .split(' ')
          .first;
      final ringkas = find.byKey(SliverJudulBesar.kunciJudulKecil);
      expect(find.text(nama), findsOneWidget);
      expect(ringkas, findsNothing);
      // Di puncak hanya lonceng yang di atas lingkaran kaca.
      expect(tombolKacaC97(tester, layar), 1);

      tester
          .stateList<ScrollableState>(
            find.descendant(of: layar, matching: find.byType(Scrollable)),
          )
          .firstWhere(
            (s) => axisDirectionToAxis(s.axisDirection) == Axis.vertical,
          )
          .position
          .jumpTo(300);
      await tester.pumpAndSettle();
      expect(find.text(nama), findsNothing);
      expect(tombolKacaC97(tester, layar), 2);
      final kapsul = find.descendant(
        of: layar,
        matching: find.byType(KapsulJudul),
      );
      Finder diKapsul(Finder isi) => find.descendant(of: kapsul, matching: isi);
      expect(tester.widget<Text>(ringkas).data, ShellStrings.beranda);
      expect(diKapsul(find.byType(MaskotSirkel)), findsOneWidget);
      expect(diKapsul(find.byType(UserAvatar)), findsNothing);
      providerDari<PengaturanProvider>(tester).aturMaskot(false);
      await tester.pumpAndSettle();
      expect(diKapsul(find.byType(MaskotSirkel)), findsNothing);
      expect(diKapsul(find.byType(UserAvatar)), findsOneWidget);
      expect(diKapsul(find.text(ShellStrings.beranda)), findsOneWidget);
      expect(
        find.byTooltip(BerandaStrings.tooltipNotifikasi).hitTestable(),
        findsOneWidget,
      );
      expect(find.byTooltip(ShellStrings.menu).hitTestable(), findsOneWidget);
    });

    testWidgets('Beranda & Notifikasi: ditarik ke bawah → NotifikasiProvider '
        'disegarkan', (tester) async {
      for (final layar in const <Widget>[MainShell(), NotifikasiScreen()]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pasangC97(tester, layar);
        var disegarkan = 0;
        providerDari<NotifikasiProvider>(tester)
            .addListener(() => disegarkan++);
        await tarikC97(tester, const Offset(180, 330));
        expect(disegarkan, greaterThan(0), reason: '$layar');
        expect(tester.takeException(), isNull, reason: '$layar');
      }
    });

    testWidgets('Sirkel saya: judul besar tergulir, TabBar menempel di kepala '
        'halaman', (tester) async {
      await pasangC97(
        tester,
        const SirkelSayaScreen(),
        ukuran: const Size(360, 640),
      );
      final besar = find.byKey(SliverJudulBesar.kunciJudulBesar);
      final kecil = find.byKey(SliverJudulBesar.kunciJudulKecil);
      expect(tester.widget<Text>(besar).data, SirkelSayaStrings.judul);
      final atasAwal = tester.getTopLeft(find.byType(TabBar)).dy;

      await tester.tap(find.textContaining('Diikuti ('));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(TabBarView), const Offset(0, -350));
      await tester.pumpAndSettle();
      expect(besar, findsNothing);
      expect(tester.widget<Text>(kecil).data, SirkelSayaStrings.judul);
      final atas = tester.getTopLeft(find.byType(TabBar)).dy;
      expect(atas, lessThan(atasAwal));
      expect(atas, greaterThanOrEqualTo(_paddingSistem + kToolbarHeight));
      expect(
        tester.getRect(find.byType(AppBar)).bottom,
        greaterThanOrEqualTo(tester.getRect(find.byType(TabBar)).bottom),
      );
      // Tab lain tetap bisa dibuka dari bar yang menempel.
      await tester.tap(find.text(SirkelSayaStrings.jadwal));
      await tester.pumpAndSettle();
      expect(find.byKey(SirkelSayaScreen.kunciPilTanggal), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Panduan: judul besar + langkah pertama utuh di 360×800', (
      tester,
    ) async {
      await pasangC97(tester, const PanduanScreen());
      expect(
        tester.widget<Text>(find.byKey(SliverJudulBesar.kunciJudulBesar)).data,
        PengaturanStrings.judulPanduan,
      );
      expect(
        find.text(PengaturanStrings.langkahPanduanIsi.first.$1),
        findsOneWidget,
      );
      expect(
        find.text(PengaturanStrings.cobaSekarang).hitTestable(),
        findsOneWidget,
      );
    });

    testWidgets('UserAvatar & AvatarStack: inisial utuh di dalam lingkaran, '
        'juga di skala teks 1,3', (tester) async {
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final skala in [1.0, 1.3]) {
        tester.platformDispatcher.textScaleFactorTestValue = skala;
        for (final ukuran in [24.0, 48.0]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light(),
              home: Scaffold(
                body: Column(
                  children: [
                    UserAvatar(
                      imagePath: '',
                      nama: 'Budi Santoso',
                      size: ukuran,
                    ),
                    AvatarStack(
                      images: const [''],
                      nama: const ['Kevin Nugraha'],
                      size: ukuran,
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          for (final inisial in ['BS', 'KN']) {
            final teks = find.text(inisial);
            final avatar = tester.getRect(
              find.ancestor(of: teks, matching: find.byType(UserAvatar)).first,
            );
            final kotak = tester.getRect(teks);
            final alasan = '$inisial ukuran $ukuran skala $skala';
            expect(kotak.width, lessThan(avatar.width), reason: alasan);
            expect(kotak.height, lessThan(avatar.height), reason: alasan);
            expect(
              tester.renderObject<RenderParagraph>(teks).didExceedMaxLines,
              isFalse,
              reason: alasan,
            );
          }
        }
      }
    });
  });

  group('Iterasi 9 (9-C8): kapsul navigasi, pil meleleh, kabar baru, Kurangi '
      'transparansi', () {
    /// Memasang [layar] seperti di aplikasi (gulir memantul, padding sistem,
    /// banner kabar). [animasiMati] meniru mode gerak "Kurangi".
    Future<void> pasangC98(
      WidgetTester tester,
      Widget layar, {
      Size ukuran = const Size(360, 800),
      bool animasiMati = false,
    }) async {
      _aturLayarUji(tester, ukuran);
      addTearDown(tester.view.reset);
      final kunci = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: pasangDenganProvider(
            MaterialApp(
              navigatorKey: kunci,
              theme: AppTheme.light(),
              scrollBehavior: const PerilakuGulirSirkel(),
              routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(disableAnimations: animasiMati),
                child: BannerKabar(navigatorKey: kunci, child: child!),
              ),
              home: layar,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// Membuang pohon widget (Timer banner & peninjauan ikut dibatalkan).
    Future<void> bongkarC98(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    Finder kapsulC98(Type navigasi) => find.ancestor(
      of: find.byType(navigasi),
      matching: find.byType(KacaBuram),
    );

    /// Pil penanda di dalam kapsul navigasi.
    Finder pilC98(Type navigasi) => find.descendant(
      of: kapsulC98(navigasi),
      matching: find.byKey(PilMeleleh.kunciPil),
    );

    Finder diKapsulC98(Type navigasi, Finder isi) =>
        find.descendant(of: find.byType(navigasi), matching: isi);

    test('kotakMeleleh: berangkat & tiba tepat, dan melebar ke arah tujuan di '
        'tengah jalan (kedua arah)', () {
      const kiri = Rect.fromLTWH(0, 0, 80, 56);
      const kanan = Rect.fromLTWH(160, 0, 80, 56);
      expect(kotakMeleleh(kiri, kanan, 0), kiri);
      expect(kotakMeleleh(kiri, kanan, 1), kanan);
      final maju = kotakMeleleh(kiri, kanan, 0.3);
      expect(maju.width, greaterThan(kiri.width));
      expect(maju.right, greaterThan(kiri.right));
      final mundur = kotakMeleleh(kanan, kiri, 0.3);
      expect(mundur.width, greaterThan(kanan.width));
      expect(mundur.left, lessThan(kanan.left));
      expect(maju.height, closeTo(56, 0.001));
    });

    testWidgets('360×800: NavigationBar di dalam kapsul kaca yang mengambang; '
        'pil meluncur meleleh ke tab yang diketuk', (tester) async {
      await pasangC98(tester, const MainShell());
      final kapsul = tester.getRect(kapsulC98(NavigationBar));
      expect(kapsul.left, AppSizes.m);
      expect(kapsul.right, 360 - AppSizes.m);
      expect(kapsul.bottom, lessThan(800));
      final kaca = tester.widget<KacaBuram>(kapsulC98(NavigationBar));
      // 9-J10: bahan paling bening; isinya hanya ikon & label.
      expect(kaca.varian, VarianKaca.tipis);
      // 9-C13: sudut 28, sepusat dengan pilnya.
      expect(kaca.bentuk, KacaBuram.bentukLembar);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).indicatorColor,
        Colors.transparent,
      );

      Rect pil() => tester.getRect(pilC98(NavigationBar));
      double tengahTab(String label) =>
          tester.getCenter(diKapsulC98(NavigationBar, find.text(label))).dx;
      final awal = pil();
      expect(awal.center.dx, closeTo(tengahTab(ShellStrings.beranda), 1));

      await tester.tap(
        diKapsulC98(NavigationBar, find.text(ShellStrings.materi)),
      );
      await tester.pump();
      await tester.pump(AppMotion.meleleh ~/ 4);
      // Di tengah jalan pil lebih lebar dari ukuran diamnya.
      expect(pil().width, greaterThan(awal.width + 1));
      await tester.pumpAndSettle();
      expect(pil().center.dx, closeTo(tengahTab(ShellStrings.materi), 1));
      expect(pil().width, closeTo(awal.width, 0.01));
      await bongkarC98(tester);
    });

    testWidgets('kapsul mengecil saat isi digulir ke bawah, penuh lagi saat '
        'digulir ke atas atau pindah tab; tab tetap bisa diketuk', (
      tester,
    ) async {
      await pasangC98(tester, const MainShell());
      Rect kapsul() => tester.getRect(kapsulC98(NavigationBar));
      final penuh = kapsul();
      Future<void> gulir(double dy) async {
        await tester.dragFrom(const Offset(180, 420), Offset(0, dy));
        await tester.pumpAndSettle();
      }

      await gulir(-300);
      final ramping = kapsul();
      expect(ramping.width, lessThan(penuh.width));
      expect(ramping.height, lessThan(penuh.height));
      expect(ramping.bottom, penuh.bottom);
      expect(tester.takeException(), isNull);

      await gulir(60);
      expect(kapsul(), penuh);

      await gulir(-300);
      expect(kapsul(), ramping);
      await tester.tap(
        diKapsulC98(NavigationBar, find.byIcon(Icons.explore_outlined)),
      );
      await tester.pumpAndSettle();
      expect(
        tester.state<MainShellState>(find.byType(MainShell)).indexAktif,
        MainShell.tabJelajah,
      );
      expect(kapsul(), penuh);
      await bongkarC98(tester);
    });

    testWidgets('mode Kurangi: kapsul tidak mengecil dan pil langsung '
        'berpindah', (tester) async {
      await pasangC98(tester, const MainShell(), animasiMati: true);
      final penuh = tester.getRect(kapsulC98(NavigationBar));
      await tester.dragFrom(const Offset(180, 420), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.getRect(kapsulC98(NavigationBar)), penuh);

      final profil = diKapsulC98(NavigationBar, find.text(ShellStrings.profil));
      await tester.tap(profil);
      await tester.pump();
      expect(
        tester.getCenter(pilC98(NavigationBar)).dx,
        closeTo(tester.getCenter(profil).dx, 1),
      );
      await tester.pumpAndSettle();
      await bongkarC98(tester);
    });

    testWidgets('rail 1280×800: pil yang sama di belakang ikon terpilih dan '
        'berpindah saat tujuan lain diketuk', (tester) async {
      await pasangC98(tester, const MainShell(), ukuran: const Size(1280, 800));
      void pilDiIkon(IconData ikon) {
        final pil = tester.getRect(pilC98(NavigationRail));
        final tengah = tester.getCenter(
          diKapsulC98(NavigationRail, find.byIcon(ikon)),
        );
        expect(pil.center.dx, closeTo(tengah.dx, 1));
        expect(pil.center.dy, closeTo(tengah.dy, 1));
      }

      pilDiIkon(Icons.home);
      await tester.tap(
        diKapsulC98(NavigationRail, find.byIcon(Icons.person_outline)),
      );
      await tester.pumpAndSettle();
      pilDiIkon(Icons.person);
      expect(tester.takeException(), isNull);
      await bongkarC98(tester);
    });

    // 9-C16: kabar menetes dari maskot di judul, dan memekar di atas layar.
    testWidgets('kabar baru: menetes dari rumah maskot → memekar di atas → 4 '
        'detik → menyusut → maskot pulang', (tester) async {
      await pasangC98(tester, const PengaturanScreen());
      final banner = find.byKey(BannerKabar.kunciKartu);
      final maskot = find.byKey(BannerKabar.kunciMaskot);
      final rumah = tester.getRect(find.byType(RumahMaskot));
      expect(maskot, findsNothing);
      providerDari<NotifikasiProvider>(tester).tambah(
        teks: 'Kabar **uji** baru.',
        pesan: _pesanUji,
        jenis: JenisNotifikasi.jadwal,
      );
      await tester.pump();
      // Berangkat tepat dari rumahnya, yang kini kosong tetapi tetap di sana.
      final awal = tester.getRect(banner);
      expect(awal.center.dx, closeTo(rumah.center.dx, 0.01));
      expect(awal.center.dy, closeTo(rumah.center.dy, 0.01));
      expect(awal.width, closeTo(44, 0.01));
      expect(tester.getRect(maskot).width, closeTo(44, 0.01));
      expect(find.byType(MaskotSirkel), findsOneWidget);
      expect(tester.getRect(find.byType(RumahMaskot)), rumah);

      await tester.pumpAndSettle();
      final penuh = tester.getRect(banner);
      expect(penuh.center.dx, closeTo(180, 0.01));
      expect(penuh.top, closeTo(_paddingSistem + LetakPesan.jarakAtas, 0.01));
      expect(penuh.width, greaterThan(awal.width));
      expect(penuh.height, greaterThanOrEqualTo(48));
      final kaca = tester.widget<KacaBuram>(
        find.descendant(of: banner, matching: find.byType(KacaBuram)),
      );
      expect(kaca.varian, VarianKaca.tebal);
      // 9-C21: kaca buram biasa, dan maskotnya di dalam kapsulnya.
      expect(kaca.cair, isFalse);
      final wajah = tester.getRect(maskot);
      expect(wajah.left - penuh.left, closeTo(LetakPesan.tepiKiri, 0.01));
      expect(wajah.center.dy, closeTo(penuh.center.dy, 0.01));

      await tester.pump(BannerKabar.lamaTampil);
      await tester.pump();
      // Kapsulnya menyusut ke maskotnya, tidak pernah terpisah darinya.
      for (var i = 0; i < 7; i++) {
        await tester.pump(AppMotion.pulauTutup * 0.1);
        expect(
          tester.getRect(banner).overlaps(tester.getRect(maskot)),
          isTrue,
          reason: '$i',
        );
      }
      expect(tester.getRect(banner).width, lessThan(penuh.width));
      await tester.pumpAndSettle();
      expect(banner, findsNothing);
      expect(maskot, findsNothing);
      expect(find.byType(MaskotSirkel), findsOneWidget);
      expect(tester.getRect(find.byType(RumahMaskot)), rumah);
      await bongkarC98(tester);
    });

    testWidgets(
      'Beranda: latar halaman = sampul sesi terdekat yang diburamkan; '
      'akun baru tanpa sesi → mata kuliah pertama (bukan foto)',
      (tester) async {
        Finder latar() => find.descendant(
          of: find.byType(LatarHalaman),
          matching: find.byType(LatarBuram),
        );
        await pasangC98(tester, const MainShell());
        final sesi = sesiTerdekat(
          providerDari<SirkelProvider>(tester).jadwal(),
          DateTime.now(),
        )!;
        expect(
          tester.widget<LatarBuram>(latar()).path,
          DummyData.cariSirkel(sesi.sirkelId)!.cover,
        );
        expect(
          find.descendant(of: latar(), matching: find.byType(ImageFiltered)),
          findsOneWidget,
        );

        await bongkarC98(tester);
        DummyData.resetUntukTes();
        daftarAkunTi2024();
        await pasangC98(tester, const MainShell());
        final krs = DummyData.mataKuliahKrs;
        expect(
          tester.widget<LatarBuram>(latar()).path,
          krs.isEmpty ? AppAssets.onboarding1 : KurikulumData.sampul(krs.first),
        );
        await bongkarC98(tester);
      },
    );

    testWidgets('lonceng berayun sekali saat kabar bertambah, diam saat '
        'berkurang', (tester) async {
      Future<void> pasangLonceng(int jumlah) => tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: LoncengBerayun(
              jumlah: jumlah,
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ),
      );
      double miring() => tester
          .widget<Transform>(
            find.descendant(
              of: find.byType(LoncengBerayun),
              matching: find.byType(Transform),
            ),
          )
          .transform
          .entry(1, 0);

      await pasangLonceng(0);
      expect(miring(), 0);
      await pasangLonceng(1);
      await tester.pump(AppMotion.sukses ~/ 8);
      expect(miring().abs(), greaterThan(0));
      await tester.pumpAndSettle();
      expect(miring().abs(), lessThan(1e-9));
      await pasangLonceng(0);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('TabBar Sirkel saya & Simpanan: indikator pil kaca yang '
        'meregang, getar ringan saat diketuk', (tester) async {
      final getar = <String>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (
        panggilan,
      ) async {
        if (panggilan.method == 'HapticFeedback.vibrate') {
          getar.add('${panggilan.arguments}');
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      for (final layar in const <Widget>[
        SirkelSayaScreen(),
        SimpananScreen(),
      ]) {
        await pasangC98(tester, layar);
        final bar = tester.widget<TabBar>(find.byType(TabBar));
        expect(bar.indicator, isA<IndikatorKaca>(), reason: '$layar');
        expect(bar.indicatorAnimation, TabIndicatorAnimation.elastic);
        getar.clear();
        await tester.tap(find.byType(Tab).at(1));
        await tester.pumpAndSettle();
        expect(getar, ['HapticFeedbackType.selectionClick'], reason: '$layar');
        expect(tester.takeException(), isNull, reason: '$layar');
      }
      await bongkarC98(tester);
    });

    testWidgets('Pengaturan: "Kurangi transparansi" bawaan mati, dan '
        'menyalakannya membuat semua kaca solid', (tester) async {
      await pasangC98(tester, const PengaturanScreen());
      final pengaturan = providerDari<PengaturanProvider>(tester);
      expect(pengaturan.kurangiTransparansi, isFalse);
      await _bukaBarisC27(tester, PengaturanStrings.gerakDanKaca);
      final baris = find.widgetWithText(
        SwitchListTile,
        PengaturanStrings.kurangiTransparansi,
      );
      expect(tester.widget<SwitchListTile>(baris).value, isFalse);
      await _ketuk(tester, baris);
      expect(pengaturan.kurangiTransparansi, isTrue);
      expect(tester.widget<SwitchListTile>(baris).value, isTrue);
      expect(find.byType(BackdropFilter), findsNothing);

      await pasangC98(tester, const MainShell());
      expect(find.byType(BackdropFilter), findsWidgets);
      providerDari<PengaturanProvider>(tester).aturKurangiTransparansi(true);
      await tester.pumpAndSettle();
      expect(find.byType(BackdropFilter), findsNothing);
      expect(find.byType(ImageFiltered), findsNothing);
      await bongkarC98(tester);
    });

    testWidgets('Drawer berlatar kaca; NavigationDrawer & isinya tetap', (
      tester,
    ) async {
      await pasangC98(tester, const MainShell());
      await tester.tap(find.byTooltip(ShellStrings.menu).first);
      await tester.pumpAndSettle();
      final kaca = kapsulC98(NavigationDrawer);
      expect(kaca, findsOneWidget);
      expect(tester.widget<KacaBuram>(kaca).varian, VarianKaca.lembar);
      expect(
        find.descendant(of: kaca, matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: kaca, matching: find.text(ShellStrings.panduan)),
        findsOneWidget,
      );
      await bongkarC98(tester);
    });

    testWidgets('render MainShell + Drawer dengan Kurangi transparansi, 4 '
        'ukuran × 2 tema', (tester) async {
      await _ujiRender(
        tester,
        () => const MainShell(),
        label: 'Kurangi transparansi',
        siapkan: (tester) async {
          providerDari<PengaturanProvider>(tester)
              .aturKurangiTransparansi(true);
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip(ShellStrings.menu).first);
          await tester.pumpAndSettle();
          expect(find.byType(BackdropFilter), findsNothing);
        },
      );
    });
  });

  group('Iterasi 9 (9-C9): pulau kabar & aksi, seret kapsul, ganti tema, zoom '
      'Sirkel saya', () {
    /// Memasang [layar] seperti di aplikasi (padding sistem, banner kabar).
    Future<void> pasangC99(
      WidgetTester tester,
      Widget layar, {
      bool animasiMati = false,
    }) async {
      _aturLayarUji(tester, const Size(360, 800));
      addTearDown(tester.view.reset);
      final kunci = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: pasangDenganProvider(
            MaterialApp(
              navigatorKey: kunci,
              theme: AppTheme.light(),
              scrollBehavior: const PerilakuGulirSirkel(),
              routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(disableAnimations: animasiMati),
                child: BannerKabar(navigatorKey: kunci, child: child!),
              ),
              home: layar,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// Membuang pohon widget (Timer banner & peninjauan ikut dibatalkan).
    Future<void> bongkarC99(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    final kabar = find.byKey(BannerKabar.kunciKartu);
    final aksi = find.byKey(BannerKabar.kunciAksi);

    // 9-C16: dulu kapsulnya menutup dulu.
    testWidgets('dua kabar beruntun: kapsulnya tidak menutup; mengecil 5% lalu '
        'memekar ke isi barunya', (tester) async {
      await pasangC99(tester, const PengaturanScreen());
      Finder isi(String teks) =>
          find.descendant(of: kabar, matching: find.text(teks));
      const pendek = PesanSingkat(inti: 'Satu');
      const panjang = PesanSingkat(inti: 'Kabar kedua');
      providerDari<NotifikasiProvider>(tester)
        ..tambah(teks: 'Satu.', pesan: pendek, jenis: JenisNotifikasi.jadwal)
        ..tambah(teks: 'Dua.', pesan: panjang, jenis: JenisNotifikasi.jadwal);
      await tester.pumpAndSettle();
      expect(isi(pendek.inti), findsOneWidget);
      final awal = tester.getSize(kabar).width;

      await tester.pump(BannerKabar.lamaTampil);
      await tester.pump();
      final lebar = <double>[];
      var bersamaan = 0;
      for (var i = 0; i < 45; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        lebar.add(tester.getSize(kabar).width);
        expect(tester.getCenter(kabar).dx, closeTo(180, 0.01));
        expect(find.byType(MaskotSirkel), findsOneWidget);
        if (isi(pendek.inti).evaluate().isNotEmpty) bersamaan++;
      }
      await tester.pumpAndSettle();
      final akhir = tester.getSize(kabar).width;
      expect(akhir, greaterThan(awal));
      expect(lebar.reduce(math.min), greaterThanOrEqualTo(awal * 0.94));
      expect(lebar.reduce(math.max), greaterThan(akhir));
      expect(bersamaan, greaterThan(0));
      expect(isi(pendek.inti), findsNothing);
      expect(isi(panjang.inti), findsOneWidget);
      await bongkarC99(tester);
    });

    testWidgets('pulau aksi: tampil ±2 detik, yang baru mengganti yang lama, '
        'tidak menambah notifikasi & badge', (tester) async {
      await pasangC99(tester, const MainShell());
      final jumlah = DummyData.notifikasi.length;
      final belumDibaca = DummyData.jumlahNotifikasiBelumDibaca;
      final pulau = PulauAksi.dari(tester.element(find.byType(MainShell)));

      pulau.tampilkan(SirkelStrings.disimpan);
      await tester.pumpAndSettle();
      Finder isi(String teks) =>
          find.descendant(of: aksi, matching: find.text(teks));
      expect(isi(SirkelStrings.disimpan), findsOneWidget);
      expect(kabar, findsNothing);

      pulau.tampilkan(SirkelStrings.tautanDisalin);
      await tester.pumpAndSettle();
      expect(isi(SirkelStrings.disimpan), findsNothing);
      expect(isi(SirkelStrings.tautanDisalin), findsOneWidget);
      expect(DummyData.notifikasi.length, jumlah);
      expect(DummyData.jumlahNotifikasiBelumDibaca, belumDibaca);

      await tester.pump(AppMotion.pulauAksi);
      await tester.pumpAndSettle();
      expect(aksi, findsNothing);
      expect(providerDari<NotifikasiProvider>(tester).aksiAktif, isNull);
      await bongkarC99(tester);
    });

    testWidgets('kabar notifikasi mendahului; pulau aksi menunggu gilirannya', (
      tester,
    ) async {
      await pasangC99(tester, const MainShell());
      providerDari<NotifikasiProvider>(tester).tambah(
        teks: 'Kabar uji.',
        pesan: _pesanUji,
        jenis: JenisNotifikasi.jadwal,
      );
      PulauAksi.dari(tester.element(find.byType(MainShell)))
          .tampilkan(SirkelStrings.disimpan);
      await tester.pumpAndSettle();
      expect(kabar, findsOneWidget);
      expect(aksi, findsNothing);
      await tester.pump(BannerKabar.lamaTampil);
      await tester.pumpAndSettle();
      expect(kabar, findsNothing);
      expect(aksi, findsOneWidget);
      await tester.pump(AppMotion.pulauAksi);
      await tester.pumpAndSettle();
      expect(aksi, findsNothing);
      await bongkarC99(tester);
    });

    // ---- 9-C26: sebabnya dulu, baru akibatnya ----

    /// Lencana yang didapat karena aksi, seperti dari periksaLencanaBaru.
    void lencanaC26(WidgetTester tester) =>
        providerDari<NotifikasiProvider>(tester).tambah(
          teks: 'Lencana uji.',
          pesan: _pesanUji,
          jenis: JenisNotifikasi.lencana,
          karenaAksi: true,
        );

    testWidgets('9-C26: kabar karena aksi menunggu konfirmasinya 2 detik lalu '
        'menggantikannya di kapsul yang sama, kabar atau konfirmasi yang masuk '
        'dulu; tampil sekali', (tester) async {
      for (final kabarDulu in const [true, false]) {
        await pasangC99(tester, const MainShell());
        final alasan = 'kabar dulu: $kabarDulu';
        final pulau = PulauAksi.dari(tester.element(find.byType(MainShell)));
        if (kabarDulu) lencanaC26(tester);
        pulau.tampilkan(SirkelStrings.disimpan);
        if (!kabarDulu) lencanaC26(tester);
        await tester.pump();
        expect(aksi, findsOneWidget, reason: alasan);
        expect(kabar, findsNothing, reason: alasan);

        var kali = 0;
        var tadi = false;
        var aksiHilang = Duration.zero;
        const langkah = Duration(milliseconds: 20);
        const batas = Duration(seconds: 9);
        for (var t = Duration.zero; t < batas; t += langkah) {
          await tester.pump(langkah);
          final adaKabar = kabar.evaluate().isNotEmpty;
          final adaAksi = aksi.evaluate().isNotEmpty;
          expect(adaKabar && adaAksi, isFalse, reason: '$alasan, $t');
          if (adaAksi) aksiHilang = t + langkah;
          // Kapsulnya tidak pernah menutup di antara keduanya.
          if (kali == 0) expect(adaKabar || adaAksi, isTrue, reason: '$t');
          if (adaKabar && !tadi) kali++;
          tadi = adaKabar;
        }
        expect(kali, 1, reason: alasan);
        expect(
          aksiHilang,
          greaterThanOrEqualTo(
            AppMotion.pulauAksi - const Duration(milliseconds: 100),
          ),
          reason: alasan,
        );
        expect(kabar, findsNothing, reason: alasan);
        expect(providerDari<NotifikasiProvider>(tester).jumlahKabar, 0);
        await bongkarC99(tester);
      }
    });

    testWidgets('9-C26: konfirmasi digeser ke atas → kabarnya langsung '
        'menyusul; tanpa konfirmasi, kabarnya langsung tampil', (tester) async {
      await pasangC99(tester, const MainShell());
      lencanaC26(tester);
      PulauAksi.dari(tester.element(find.byType(MainShell)))
          .tampilkan(SirkelStrings.disimpan);
      await tester.pumpAndSettle();
      expect(aksi, findsOneWidget);
      await tester.fling(aksi, const Offset(0, -60), 1000);
      await tester.pumpAndSettle();
      expect(aksi, findsNothing);
      expect(kabar, findsOneWidget);
      await tester.pump(BannerKabar.lamaTampil);
      await tester.pumpAndSettle();
      expect(kabar, findsNothing);

      lencanaC26(tester);
      await tester.pumpAndSettle();
      expect(kabar, findsOneWidget);
      // Yang sudah tampil tidak disela konfirmasi berikutnya.
      PulauAksi.dari(tester.element(find.byType(MainShell)))
          .tampilkan(SirkelStrings.disimpan);
      await tester.pumpAndSettle();
      expect(kabar, findsOneWidget);
      expect(aksi, findsNothing);
      await bongkarC99(tester);
    });

    testWidgets('9-C26: menyimpan materi ketiga: "disimpan" dulu, lalu lencana '
        'Kolektor Materi', (tester) async {
      expect(DummyData.lencanaSudahDidapat(IdLencana.kolektorMateri), isFalse);
      await pasangC99(tester, const MainShell());
      final materi = providerDari<MateriProvider>(tester);
      final belum = [
        for (final m in DummyData.semuaMateri)
          if (!materi.disimpan(m.id)) m.id,
      ];
      while (materi.idTersimpan.length < targetKolektorMateri - 1) {
        materi.toggleSimpan(belum.removeAt(0));
      }
      await tester.pumpAndSettle();
      expect(kabar, findsNothing);

      toggleSimpanMateri(tester.element(find.byType(MainShell)), belum.first);
      expect(DummyData.lencanaSudahDidapat(IdLencana.kolektorMateri), isTrue);
      // Bertanda hati, jadi waktunya tetap (bukan pumpAndSettle).
      await tester.pump();
      await tester.pump(AppMotion.pulau);
      expect(
        find.descendant(of: aksi, matching: find.text(MateriStrings.disimpan)),
        findsOneWidget,
      );
      expect(kabar, findsNothing);
      await tester.pump(AppMotion.pulauAksi);
      await tester.pump(AppMotion.gantiPesan);
      expect(aksi, findsNothing);
      expect(
        find.descendant(
          of: kabar,
          matching: find.text(
            const PesanSingkat.lencana(ProfilStrings.lencanaKolektorMateri)
                .inti,
          ),
        ),
        findsOneWidget,
      );
      await bongkarC99(tester);
    });

    test('daftar konfirmasi pulau aksi & daftar yang tetap SnackBar', () {
      final kode = [
        for (final f
            in Directory('lib/features')
                .listSync(recursive: true)
                .whereType<File>()
                .where((f) => f.path.endsWith('.dart')))
          f.readAsStringSync(),
      ].join('\n');
      bool diPulau(String k) =>
          RegExp('tampilkan\\(\\s*${RegExp.escape(k)}').hasMatch(kode);
      bool diSnackBar(String k) => RegExp(
        'SnackBar\\(\\s*content:\\s*(const )?Text\\(\\s*${RegExp.escape(k)}',
      ).hasMatch(kode);
      // 9-E10: yang beraksi dibuat snackBarUrungkan.
      bool diUrungkan(String k) => RegExp(
        'snackBarUrungkan\\(\\s*context,\\s*teks:\\s*${RegExp.escape(k)}',
      ).hasMatch(kode);
      for (final k in const [
        'SirkelStrings.disimpan',
        'MateriStrings.disimpan',
        'SirkelStrings.tautanDisalin',
        'SirkelStrings.laporanTerkirim',
        'SirkelSayaStrings.terimaKasihPenilaian',
        'BerandaStrings.aturTersimpan',
        'ProfilStrings.profilDiperbarui',
        'ProfilStrings.avatarDiperbarui',
        'ProfilStrings.sandiDiperbarui',
        'BuatSirkelStrings.perubahanDisimpan',
      ]) {
        expect(diPulau(k), isTrue, reason: k);
        expect(diSnackBar('$k)'), isFalse, reason: k);
      }
      for (final k in const [
        'SirkelStrings.dihapusDariSimpanan',
        'MateriStrings.dihapusDariSimpanan',
      ]) {
        expect(diUrungkan(k), isTrue, reason: k);
        expect(diPulau(k), isFalse, reason: k);
      }
      for (final k in const [
        // Hasil besar & simulasi.
        'BuatSirkelStrings.berhasil',
        'SirkelStrings.sirkelDibatalkanSnack',
        'AuthStrings.akunDibuat',
        'AuthStrings.tautanTerkirim',
        'TurStrings.turDilewati',
        'SirkelSayaStrings.membuka',
      ]) {
        expect(diSnackBar(k), isTrue, reason: k);
        expect(diPulau(k), isFalse, reason: k);
      }
    });

    testWidgets(
      'kapsul: pil mengikuti jari yang menyeret, lalu mendarat di tab '
      'terdekat',
      (tester) async {
        await pasangC99(tester, const MainShell());
        final kapsul = find.byType(NavigationBar);
        final pil = find.descendant(
          of: find.ancestor(of: kapsul, matching: find.byType(KacaBuram)),
          matching: find.byKey(PilMeleleh.kunciPil),
        );
        Offset tab(String label) => tester.getCenter(
          find.descendant(of: kapsul, matching: find.text(label)),
        );
        int indeks() =>
            tester.state<MainShellState>(find.byType(MainShell)).indexAktif;
        final beranda = tab(ShellStrings.beranda);
        final materi = tab(ShellStrings.materi);

        final jari = await tester.startGesture(beranda);
        await jari.moveBy(const Offset(30, 0));
        await tester.pump();
        // Di antara dua tab: pil di bawah jari, tab belum berpindah.
        final antara = Offset((beranda.dx + materi.dx) / 2 + 12, beranda.dy);
        await jari.moveTo(antara);
        await tester.pump();
        expect(tester.getCenter(pil).dx, closeTo(antara.dx, 2));
        expect(indeks(), MainShell.tabBeranda);

        await jari.moveTo(materi + const Offset(-10, 0));
        await tester.pump();
        await jari.up();
        await tester.pumpAndSettle();
        expect(indeks(), MainShell.tabMateri);
        expect(tester.getCenter(pil).dx, closeTo(materi.dx, 1));

        // Ketukan biasa tetap sama.
        await tester.tapAt(beranda);
        await tester.pumpAndSettle();
        expect(indeks(), MainShell.tabBeranda);
        await bongkarC99(tester);
      },
    );

    testWidgets('ganti tema: lingkaran tema baru membesar lalu potretnya '
        'dibuang; mode Kurangi → langsung', (tester) async {
      for (final mati in const [false, true]) {
        aturUkuran(tester, const Size(360, 800));
        await tester.pumpWidget(
          KeyedSubtree(
            key: UniqueKey(),
            child: pasangDenganProvider(
              Builder(
                builder: (context) => MaterialApp(
                  theme: AppTheme.light(),
                  darkTheme: AppTheme.dark(),
                  themeMode: context.watch<PengaturanProvider>().modeTema,
                  themeAnimationStyle: AnimationStyle.noAnimation,
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(disableAnimations: mati),
                    child: LingkaranTema(child: child!),
                  ),
                  home: const PengaturanScreen(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final lapisan = tester.state<LingkaranTemaState>(
          find.byType(LingkaranTema),
        );
        expect(lapisan.berjalan, isFalse);

        // 9-C27: dari sheetnya, tetap dari titik yang disentuh.
        await _bukaBarisC27(tester, PengaturanStrings.tema);
        await tester.tap(find.text(PengaturanStrings.gelap));
        await tester.pump();
        expect(lapisan.berjalan, !mati);
        // Layar di bawah potret sudah bertema baru sejak frame pertama.
        expect(
          Theme.of(tester.element(find.byType(PengaturanScreen))).brightness,
          Brightness.dark,
        );
        await tester.pump(AppMotion.gantiTema);
        await tester.pumpAndSettle();
        expect(lapisan.berjalan, isFalse);
        expect(tester.takeException(), isNull);
      }
      expect(AppMotion.gantiTema.inMilliseconds, lessThanOrEqualTo(500));
    });

    testWidgets('Sirkel saya: kartu Diikuti membesar menjadi Detail (RuteZoom) '
        'menggantikan Hero, lalu kembali', (tester) async {
      await pasangC99(tester, const SirkelSayaScreen());
      await tester.tap(find.textContaining('Diikuti ('));
      await tester.pumpAndSettle();
      final kartu = find.byType(SirkelCard).first;
      expect(
        find.descendant(of: kartu, matching: find.byType(Hero)),
        findsNothing,
      );
      final id = tester.widget<SirkelCard>(kartu).sirkel.id;
      await _ketuk(tester, kartu);
      final detail = find.byType(DetailSirkelScreen);
      expect(detail, findsOneWidget);
      final rute = ModalRoute.of(tester.element(detail));
      expect(rute, isA<RuteZoom<dynamic>>());
      expect(rute!.settings.arguments, id);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      expect(detail, findsNothing);
      expect(find.byType(SirkelSayaScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await bongkarC99(tester);
    });

    testWidgets('CincinTarik: ruas terisi berurutan sesuai tarikan, utuh saat '
        'terpicu', (tester) async {
      expect(CincinTarik.isiRuas(0, 0.2), closeTo(0.6, 1e-9));
      expect(CincinTarik.isiRuas(1, 0.2), 0);
      expect(CincinTarik.isiRuas(2, 1), 1);
      Future<PelukisLogoSirkel> pelukis({
        required double porsi,
        required bool terpicu,
      }) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: SizedBox.square(
              dimension: 200,
              child: CincinTarik(porsi: porsi, terpicu: terpicu),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byType(CincinTarik),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as PelukisLogoSirkel;
      }

      final ditarik = await pelukis(porsi: 0.5, terpicu: false);
      expect(ditarik.progresRuas, [1, closeTo(0.5, 1e-9), 0]);
      final utuh = await pelukis(porsi: 0.9, terpicu: true);
      expect(utuh.progresRuas, [1, 1, 1]);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('penjaga: semua tombol aktif di Beranda, Sirkel saya, '
        'Notifikasi, dan sheet penilaian membal', (tester) async {
      await pasangC99(tester, const MainShell());
      periksaTombolMembal('Beranda');
      final sesi = providerDari<SirkelProvider>(tester).riwayat().first;
      showPenilaianSheet(tester.element(find.byType(MainShell)), sesi: sesi);
      await tester.pumpAndSettle();
      periksaTombolMembal('Penilaian');

      await pasangC99(tester, const SirkelSayaScreen());
      periksaTombolMembal('Sirkel saya: Jadwal');
      await bukaTabRiwayat(tester);
      periksaTombolMembal('Sirkel saya: Riwayat');
      await pasangC99(tester, const NotifikasiScreen());
      periksaTombolMembal('Notifikasi');
      await bongkarC99(tester);
    });
  });

  group('Iterasi 9 (9-C10): rail tanpa gulir, kapsul & avatar, kabar & '
      'konfirmasi di area aman', () {
    Future<void> bongkarC10(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    testWidgets('rail: menu & keempat tujuan terlihat penuh tanpa digulir di '
        'setiap ukuran; label & tempat logo (9-C28: rumah maskot) hanya bila '
        'muat', (tester) async {
      for (final (layar, berlabel, berlogo) in _layarRailC10) {
        await _pasangC10(tester, const MainShell(), layar: layar);
        final alasan = '$layar';
        _periksaRailC10(tester, layar, alasan);
        final rail = find.byType(NavigationRail);
        expect(
          tester.widget<NavigationRail>(rail).labelType,
          berlabel ? NavigationRailLabelType.all : NavigationRailLabelType.none,
          reason: alasan,
        );
        expect(
          find.descendant(of: rail, matching: find.byType(RumahMaskot)),
          berlogo ? findsOneWidget : findsNothing,
          reason: alasan,
        );
      }
      await bongkarC10(tester);
    });

    testWidgets('rail di jendela sangat pendek mengecil utuh, bukan terpotong; '
        'keyboard tidak mengubahnya dan isi tab tetap di atasnya', (
      tester,
    ) async {
      await _pasangC10(tester, const MainShell(), layar: _hpPendekC10);
      final rail = find.byType(NavigationRail);
      final kapsul = find.ancestor(of: rail, matching: find.byType(KacaBuram));
      final sebelum = tester.getRect(kapsul);
      tester.view.viewInsets = const FakeViewPadding(bottom: 90);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.getRect(kapsul), sebelum);
      expect(tester.getRect(find.byType(BerandaScreen)).bottom, 300 - 90);
      expect(tester.takeException(), isNull);

      tester.view.resetViewInsets();
      tester.view.physicalSize = const Size(800, 240);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final kecil = tester.getRect(kapsul);
      for (final ikon in _ikonRailC10(tester)) {
        expect(ikon.top, greaterThan(kecil.top));
        expect(ikon.bottom, lessThan(kecil.bottom));
      }
      await bongkarC10(tester);
    });

    testWidgets('iPhone landscape: rail & isi di luar area aman kiri-kanan, '
        'tanpa jarak dobel di kiri', (tester) async {
      await _pasangC10(tester, const MainShell(), layar: _iphoneLandscapeC10);
      final kapsul = tester.getRect(
        find.ancestor(
          of: find.byType(NavigationRail),
          matching: find.byType(KacaBuram),
        ),
      );
      expect(kapsul.left, 59 + AppSizes.s);
      expect(kapsul.bottom, lessThanOrEqualTo(393 - 21));
      final aman = MediaQuery.paddingOf(
        tester.element(find.byType(BerandaScreen)),
      );
      expect(aman.left, 0);
      expect(aman.right, 59);
      final kartu = tester.getRect(find.byType(HariIniCard));
      expect(kartu.left, greaterThan(kapsul.right));
      expect(kartu.right, lessThanOrEqualTo(852 - 59));
      await bongkarC10(tester);
    });

    testWidgets('avatar bertumpuk: kedua huruf inisial tidak tertimpa avatar '
        'berikutnya', (tester) async {
      const nama = ['Intan Fadila', 'Mega Wulandari', 'Oki Quraisy'];
      for (final ukuran in const [24.0, 28.0]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Center(
              child: AvatarStack(
                images: const ['', '', ''],
                nama: nama,
                size: ukuran,
                extra: 2,
              ),
            ),
          ),
        );
        final kiri = tester.getRect(find.byType(AvatarStack)).left;
        final langkah =
            AvatarStack.lebarUntuk(2, size: ukuran) -
            AvatarStack.lebarUntuk(1, size: ukuran);
        for (final (i, n) in nama.indexed) {
          final huruf = tester.getRect(find.text(UserAvatar.inisial(n)));
          expect(
            huruf.right,
            lessThanOrEqualTo(kiri + langkah * (i + 1)),
            reason: '$n, $ukuran',
          );
          expect(huruf.left, greaterThanOrEqualTo(kiri + langkah * i));
        }
      }
    });

    testWidgets('kabar di iPhone: di bawah takik (potret) dan di dalam area '
        'aman kiri-kanan (landscape); langsung penuh di mode Kurangi', (
      tester,
    ) async {
      for (final (layar, halaman) in const <(_LayarC10, Widget)>[
        (_iphoneC10, PengaturanScreen()),
        (_iphoneLandscapeC10, MainShell()),
      ]) {
        for (final mati in const [false, true]) {
          final alasan = '$layar, gerak mati: $mati';
          await _pasangC10(tester, halaman, layar: layar, animasiMati: mati);
          providerDari<NotifikasiProvider>(tester).tambah(
            teks: 'Kabar uji.',
            pesan: _pesanUji,
            jenis: JenisNotifikasi.jadwal,
          );
          final kartu = find.byKey(BannerKabar.kunciKartu);
          await tester.pump();
          final awal = tester.getRect(kartu);
          await tester.pumpAndSettle();
          final diam = tester.getRect(kartu);
          if (mati) {
            expect(awal, diam, reason: alasan);
          } else {
            expect(awal.width, lessThan(diam.width), reason: alasan);
          }
          expect(diam.top, greaterThan(layar.aman.top), reason: alasan);
          expect(
            diam.left,
            greaterThanOrEqualTo(layar.aman.left + LetakPesan.sisaLebar / 2),
            reason: alasan,
          );
          expect(
            diam.right,
            lessThanOrEqualTo(
              layar.ukuran.width - layar.aman.right - LetakPesan.sisaLebar / 2,
            ),
            reason: alasan,
          );
          expect(tester.takeException(), isNull, reason: alasan);
        }
      }
      await bongkarC10(tester);
    });

    // 9-C16: konfirmasi di atas layar, jadi tidak perlu menghindari kapsul tab &
    // bar aksi; yang dijaga: area aman, dan tidak menutupinya.
    testWidgets('konfirmasi singkat: di dalam area aman dan tidak menutupi '
        'kapsul tab & bar aksi (Beranda, Detail, Buat sirkel, Pembaca)', (
      tester,
    ) async {
      final materi = DummyData.semuaMateri.firstWhere(
        (m) => m.jumlahBagian >= 3,
      );
      for (final layar in const [_hpC10, _iphoneC10, _iphoneLandscapeC10]) {
        for (final (nama, halaman, bar) in <(String, Widget, Type)>[
          ('Beranda', const MainShell(), NavigationBar),
          ('Detail', const DetailSirkelScreen(sirkelId: 's4'), BarAksiBawah),
          ('Buat sirkel', const BuatSirkelScreen(), BarAksiBawah),
          ('Pembaca', PembacaMateriScreen(materi: materi), BarAksiBawah),
        ]) {
          DummyData.resetUntukTes();
          DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
          await _pasangC10(tester, halaman, layar: layar);
          final alasan = '$nama · $layar';
          PulauAksi.dari(tester.element(find.byType(Scaffold).first))
              .tampilkan(SirkelStrings.disimpan);
          await tester.pumpAndSettle();
          final aksi = tester.getRect(find.byKey(BannerKabar.kunciAksi));
          expect(aksi.top, greaterThan(layar.aman.top), reason: alasan);
          expect(
            aksi.left,
            greaterThanOrEqualTo(layar.aman.left),
            reason: alasan,
          );
          expect(
            aksi.right,
            lessThanOrEqualTo(layar.ukuran.width - layar.aman.right + 0.01),
            reason: alasan,
          );
          final dasar = find.byType(bar);
          // Rail tidak punya kapsul bawah.
          if (nama != 'Beranda' || layar.ukuran.width < 600) {
            expect(dasar, findsWidgets, reason: alasan);
          }
          for (final e in dasar.evaluate()) {
            final kotak = tester.getRect(find.byWidget(e.widget));
            expect(aksi.overlaps(kotak), isFalse, reason: alasan);
          }
          expect(tester.takeException(), isNull, reason: alasan);
        }
      }
      await bongkarC10(tester);
    });

    testWidgets('konfirmasi singkat: kaca tanpa lapisan opasitas; tidak '
        'tertutup keyboard; solid bila transparansi dikurangi', (tester) async {
      await _pasangC10(
        tester,
        const Scaffold(body: Text('polos')),
        layar: _hpC10,
      );
      final pulau = PulauAksi.dari(tester.element(find.text('polos')));
      final aksi = find.byKey(BannerKabar.kunciAksi);
      final kaca = find.descendant(of: aksi, matching: find.byType(KacaBuram));
      pulau.tampilkan(SirkelStrings.disimpan);
      await tester.pump();
      // Kacanya baru hadir setelah ancang-ancang maskotnya.
      expect(tester.widget<KacaBuram>(kaca).kekuatan, 0);
      await tester.pump(AppMotion.pulau * 0.17);
      var sebelumnya = 0.0;
      for (var i = 0; i < 4; i++) {
        final kekuatan = tester.widget<KacaBuram>(kaca).kekuatan;
        expect(kekuatan, greaterThan(sebelumnya));
        sebelumnya = kekuatan;
        for (final jenis in const [Opacity, FadeTransition]) {
          expect(
            find.ancestor(of: kaca, matching: find.byType(jenis)),
            findsNothing,
          );
        }
        await tester.pump(AppMotion.pulau ~/ 20);
      }
      await tester.pumpAndSettle();
      expect(tester.widget<KacaBuram>(kaca).kekuatan, 1);
      final kotak = tester.getRect(aksi);
      expect(kotak.center.dx, closeTo(180, 0.01));
      expect(kotak.top, closeTo(_paddingSistem + LetakPesan.jarakAtas, 0.01));
      expect(
        find.descendant(
          of: aksi,
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && (w.properties.liveRegion ?? false),
          ),
        ),
        findsOneWidget,
      );

      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.getRect(aksi), kotak);
      expect(kotak.bottom, lessThan(500));

      providerDari<PengaturanProvider>(tester).aturKurangiTransparansi(true);
      await tester.pumpAndSettle();
      expect(aksi, findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
      await bongkarC10(tester);
    });

    // 9-C14: tempatnya berbeda, jadi keduanya boleh tampil bersamaan.
    testWidgets('konfirmasi singkat & SnackBar tampil bersamaan tanpa '
        'bertumpuk dan tanpa saling menutup', (tester) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      final konteks = tester.element(find.byType(BerandaScreen));
      final aksi = find.byKey(BannerKabar.kunciAksi);
      PulauAksi.dari(konteks).tampilkan(SirkelStrings.disimpan);
      ScaffoldMessenger.of(konteks)
          .showSnackBar(const SnackBar(content: Text('uji')));
      await tester.pumpAndSettle();
      expect(aksi, findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        tester.getRect(aksi).overlaps(tester.getRect(find.text('uji'))),
        isFalse,
      );

      // Konfirmasi berikutnya juga tidak menutup SnackBar.
      PulauAksi.dari(konteks).tampilkan(SirkelStrings.tautanDisalin);
      await tester.pump();
      await tester.pump();
      expect(find.byType(SnackBar), findsOneWidget);
      await bongkarC10(tester);
    });

    // 9-C14: pengecualiannya: keduanya tentang hal yang sama.
    testWidgets('disimpan lalu dihapus: "Sirkel disimpan" ditutup saat '
        'Urungkan muncul, dan sebaliknya', (tester) async {
      DummyData.aturSirkelDisimpan([]);
      await _pasangC10(
        tester,
        const DetailSirkelScreen(sirkelId: 's4'),
        layar: _hpC10,
      );
      final konteks = tester.element(find.byType(Scaffold).first);
      final aksi = find.byKey(BannerKabar.kunciAksi);
      Finder diAksi(String teks) =>
          find.descendant(of: aksi, matching: find.text(teks));
      // Waktu tetap: pumpAndSettle menunggu hatinya selesai, dan pesannya sudah
      // pergi (9-R21).
      Future<void> simpan() async {
        toggleSimpanSirkel(konteks, 's4');
        await tester.pump();
        await tester.pump(AppMotion.pulau);
      }

      await simpan();
      expect(diAksi(SirkelStrings.disimpan), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);

      toggleSimpanSirkel(konteks, 's4');
      await tester.pumpAndSettle();
      expect(diAksi(SirkelStrings.disimpan), findsNothing);
      expect(find.text(SirkelStrings.dihapusDariSimpanan), findsOneWidget);

      await simpan();
      expect(diAksi(SirkelStrings.disimpan), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      await bongkarC10(tester);
    });

    testWidgets('9-R11: selama tab berganti tidak ada kaca di dalam lapisan '
        'opasitas; selubungnya menghilang bertahap', (tester) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      tester
          .state<MainShellState>(find.byType(MainShell))
          .pindahTab(MainShell.tabProfil);
      final selubung = find.byKey(MainShellState.kunciSelubung);
      await tester.pump();
      var sebelumnya = 1.1;
      for (var i = 0; i < 3; i++) {
        final kepekatan = tester.widget<ColoredBox>(selubung).color.a;
        expect(kepekatan, lessThan(sebelumnya));
        sebelumnya = kepekatan;
        for (final e in find.byType(BackdropFilter).evaluate()) {
          e.visitAncestorElements((induk) {
            final w = induk.widget;
            expect(w is Opacity && w.opacity < 1, isFalse, reason: '$w');
            expect(
              w is FadeTransition && w.opacity.value < 1,
              isFalse,
              reason: '$w',
            );
            return true;
          });
        }
        await tester.pump(AppMotion.sedang ~/ 4);
      }
      await tester.pumpAndSettle();
      expect(selubung, findsNothing);
      await bongkarC10(tester);
    });
  });

  group('Iterasi 9 (9-C12): durasi sesi yang sebenarnya', () {
    test('sesi 60 & 120 menit: status, boleh masuk, dan teksnya mengikuti '
        'durasinya', () {
      final mulai = DateTime(2026, 12, 14, 19);
      for (final durasi in const [60, 120]) {
        for (final menit in const [59, 61, 89, 91, 119, 121]) {
          final kini = mulai.add(Duration(minutes: menit));
          final lama = Duration(minutes: durasi);
          final berjalan = menit < durasi;
          final alasan = 'sesi $durasi menit, menit ke-$menit';
          expect(
            sesiBerlangsung(mulai, kini, durasi: lama),
            berjalan,
            reason: alasan,
          );
          expect(
            bisaMasukSesi(mulai, kini, durasi: lama),
            berjalan,
            reason: alasan,
          );
          expect(
            teksMulai(mulai, kini, durasi: lama),
            berjalan
                ? SirkelStrings.sedangBerlangsung
                : SirkelStrings.sudahSelesai,
            reason: alasan,
          );
        }
      }
    });

    testWidgets('sheet sesi online 60 & 120 menit: keterangan & tombol Masuk '
        'sesi mengikuti durasinya', (tester) async {
      final sirkel = DummyData.cariSirkel('s1')!;
      expect(sirkel.mode, ModeBelajar.online);
      for (final durasi in const [60, 120]) {
        // Sheet memakai DateTime.now(): jarak ≥ 5 menit dari setiap batas.
        for (final menit in const [54, 66, 84, 96, 114, 126]) {
          final berjalan = menit < durasi;
          final alasan = 'sesi $durasi menit, menit ke-$menit';
          await _pasangC10(tester, const Scaffold(), layar: _hpC10);
          showSesiSheet(
            tester.element(find.byType(Scaffold).first),
            sirkel: sirkel,
            sesi: Sesi(
              sirkelId: sirkel.id,
              waktu: DateTime.now().subtract(Duration(minutes: menit)),
              durasi: Duration(minutes: durasi),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.text(SirkelStrings.sedangBerlangsung),
            berjalan ? findsOneWidget : findsNothing,
            reason: alasan,
          );
          expect(
            find.text(SirkelStrings.sudahSelesai),
            berjalan ? findsNothing : findsOneWidget,
            reason: alasan,
          );
          expect(
            find.textContaining('Mulai dalam'),
            findsNothing,
            reason: alasan,
          );
          final tombol = tester.widget<FilledButton>(
            find.ancestor(
              of: find.text(SirkelSayaStrings.masukSesi),
              matching: find.byWidgetPredicate((w) => w is FilledButton),
            ),
          );
          expect(
            tombol.onPressed,
            berjalan ? isNotNull : isNull,
            reason: alasan,
          );
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('SesiCard sesi 60 & 120 menit: label status & tombol aksi '
        'mengikuti durasinya', (tester) async {
      final sirkel = DummyData.cariSirkel('s1')!;
      final mulai = DateTime(2026, 12, 14, 19);
      for (final durasi in const [60, 120]) {
        for (final menit in const [59, 61, 89, 91, 119, 121]) {
          final berjalan = menit < durasi;
          final alasan = 'sesi $durasi menit, menit ke-$menit';
          await _pasangC10(
            tester,
            Scaffold(
              body: SesiCard(
                sirkel: sirkel,
                sesi: Sesi(
                  sirkelId: sirkel.id,
                  waktu: mulai,
                  durasi: Duration(minutes: durasi),
                ),
                sekarang: mulai.add(Duration(minutes: menit)),
                onAksi: () {},
              ),
            ),
            layar: _hpC10,
          );
          expect(
            labelStatus(SirkelStrings.sedangBerlangsung),
            berjalan ? findsOneWidget : findsNothing,
            reason: alasan,
          );
          expect(
            find.text(
              berjalan
                  ? SirkelSayaStrings.masukSesi
                  : SirkelSayaStrings.detailSesi,
            ),
            findsOneWidget,
            reason: alasan,
          );
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });

  group('Iterasi 9 (9-C11): info singkat', () {
    final info = find.byKey(KapsulInfo.kunciKaca);
    final kabar = find.byKey(BannerKabar.kunciKartu);

    Future<MainShellState> pasangC11(
      WidgetTester tester, {
      int tab = MainShell.tabJelajah,
      _LayarC10 layar = _hpC10,
      bool animasiMati = false,
    }) async {
      await _pasangC10(
        tester,
        MainShell(initialIndex: tab),
        layar: layar,
        animasiMati: animasiMati,
      );
      return tester.state<MainShellState>(find.byType(MainShell));
    }

    Future<void> bongkarC11(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    Rect kapsulTabC11(WidgetTester tester) => tester.getRect(
      find.ancestor(
        of: find.byType(NavigationBar),
        matching: find.byType(KacaBuram),
      ),
    );

    /// Ruang bawah yang diterima isi tab.
    double ruangC11(WidgetTester tester, Type layar) =>
        MediaQuery.paddingOf(tester.element(find.byType(layar))).bottom;

    Finder diInfoC11(String teks) =>
        find.descendant(of: info, matching: find.text(teks));

    Future<void> gulirC11(WidgetTester tester, double dy) async {
      await tester.dragFrom(const Offset(180, 420), Offset(0, dy));
      await tester.pumpAndSettle();
    }

    Future<void> kabarC11(
      WidgetTester tester, {
      String teks = 'Kabar uji.',
    }) async {
      providerDari<NotifikasiProvider>(tester).tambah(
        teks: teks,
        pesan: PesanSingkat(inti: teks),
        jenis: JenisNotifikasi.jadwal,
      );
      await tester.pumpAndSettle();
    }

    /// Sesi berikutnya Nadia (kurang dari 7 hari lagi).
    Sirkel sesiNadiaC11() =>
        DummyData.cariSirkel(DummyData.jadwalPengguna().first.sirkelId)!;

    Materi materiC11() =>
        DummyData.semuaMateri.firstWhere((m) => m.jumlahBagian >= 3);

    const layarTabC11 = {
      MainShell.tabBeranda: BerandaScreen,
      MainShell.tabJelajah: JelajahScreen,
      MainShell.tabMateri: RuangMateriScreen,
      MainShell.tabProfil: ProfilScreen,
    };

    testWidgets('Beranda tanpa info & tanpa ruang kosong; tab lain: sesi '
        'berikutnya tepat di atas kapsul tab, dan item terakhirnya bisa '
        'digulir sampai di atas info', (tester) async {
      final sirkel = sesiNadiaC11();
      final shell = await pasangC11(tester, tab: MainShell.tabBeranda);
      final tab = kapsulTabC11(tester);
      expect(info, findsNothing);
      expect(800 - ruangC11(tester, BerandaScreen), closeTo(tab.top, 0.01));

      for (final MapEntry(key: indeks, value: layar) in layarTabC11.entries) {
        if (indeks == MainShell.tabBeranda) continue;
        shell.pindahTab(indeks);
        await tester.pumpAndSettle();
        final alasan = '$layar';
        final kotak = tester.getRect(info);
        expect(kapsulTabC11(tester), tab, reason: alasan);
        expect(kotak.left, tab.left, reason: alasan);
        expect(kotak.right, tab.right, reason: alasan);
        expect(kotak.height, KapsulInfo.tinggi, reason: alasan);
        expect(tab.top - kotak.bottom, closeTo(KapsulInfo.jarak, 0.01));
        expect(diInfoC11(sirkel.judul), findsOneWidget, reason: alasan);
        expect(
          diInfoC11(teksMulai(sirkel.waktuMulai, DateTime.now())),
          findsOneWidget,
          reason: alasan,
        );
        expect(800 - ruangC11(tester, layar), closeTo(kotak.top, 0.01));

        final gulir = tester
            .stateList<ScrollableState>(
              find.descendant(
                of: find.byType(layar),
                matching: find.byType(Scrollable),
              ),
            )
            .firstWhere(
              (s) => axisDirectionToAxis(s.axisDirection) == Axis.vertical,
            );
        for (var i = 0; i < 20; i++) {
          final posisi = gulir.position;
          if (posisi.pixels >= posisi.maxScrollExtent) break;
          posisi.jumpTo(posisi.maxScrollExtent);
          await tester.pumpAndSettle();
        }
        for (final teks
            in find
                .descendant(of: find.byType(layar), matching: find.byType(Text))
                .evaluate()) {
          final isi = teks.renderObject! as RenderBox;
          expect(
            isi.localToGlobal(Offset(0, isi.size.height)).dy,
            lessThanOrEqualTo(kotak.top),
            reason: '$alasan: ${teks.widget}',
          );
        }
      }

      // Kembali ke Beranda: ruangnya ikut hilang.
      shell.pindahTab(MainShell.tabBeranda);
      await tester.pumpAndSettle();
      expect(info, findsNothing);
      expect(800 - ruangC11(tester, BerandaScreen), closeTo(tab.top, 0.01));
      await bongkarC11(tester);
    });

    // 9.11b (A1): keempat tab membaca ruang ini, jadi tidak boleh bergerak.
    testWidgets('pindah Beranda → Jelajah → Beranda: ruang bawah isi tab '
        'langsung di nilai akhirnya sejak frame pertama; hanya infonya yang '
        'muncul bertahap', (tester) async {
      final shell = await pasangC11(tester, tab: MainShell.tabBeranda);
      final tanpaInfo = ruangC11(tester, BerandaScreen);
      for (final (tab, layar, ruang) in [
        (MainShell.tabJelajah, JelajahScreen, tanpaInfo + KapsulInfo.ruang),
        (MainShell.tabBeranda, BerandaScreen, tanpaInfo),
      ]) {
        shell.pindahTab(tab);
        await tester.pump();
        final akhir = closeTo(ruang, 0.01);
        expect(ruangC11(tester, layar), akhir, reason: '$layar, frame 0');
        for (var i = 1; i <= 12; i++) {
          await tester.pump(AppMotion.sedang ~/ 10);
          expect(ruangC11(tester, layar), akhir, reason: '$layar, frame $i');
          if (i == 3) {
            expect(
              tester.widget<KacaBuram>(info).kekuatan,
              inExclusiveRange(0, 1),
              reason: '$layar',
            );
          }
        }
        await tester.pumpAndSettle();
        expect(ruangC11(tester, layar), akhir, reason: '$layar, selesai');
      }
      expect(info, findsNothing);
      await bongkarC11(tester);
    });

    testWidgets('digulir: info melebur menjadi lingkaran di kanan kapsul tab '
        'tanpa menumpuknya dan tanpa mengubah ruang isi; tetap bisa diketuk; '
        'digulir ke atas → penuh lagi', (tester) async {
      final sirkel = sesiNadiaC11();
      await pasangC11(tester);
      final tabPenuh = kapsulTabC11(tester);
      final infoPenuh = tester.getRect(info);
      final ruang = ruangC11(tester, JelajahScreen);

      await tester.dragFrom(const Offset(180, 420), const Offset(0, -300));
      for (var i = 0; i < 12; i++) {
        await tester.pump(AppMotion.kapsul ~/ 10);
        expect(
          tester.getRect(info).deflate(0.01).overlaps(kapsulTabC11(tester)),
          isFalse,
          reason: 'langkah $i',
        );
        expect(ruangC11(tester, JelajahScreen), ruang, reason: 'langkah $i');
      }
      await tester.pumpAndSettle();
      final tab = kapsulTabC11(tester);
      final lingkaran = tester.getRect(info);
      expect(lingkaran.size, const Size.square(KapsulInfo.diameter));
      expect(lingkaran.right, tabPenuh.right);
      expect(lingkaran.bottom, tab.bottom);
      expect(tab.left, tabPenuh.left);
      expect(tab.right, closeTo(lingkaran.left - AppSizes.s, 0.01));
      expect(tester.takeException(), isNull);

      final label = ShellStrings.infoSingkat(
        sirkel.judul,
        teksMulai(sirkel.waktuMulai, DateTime.now()),
      );
      expect(find.byTooltip(label), findsOneWidget);
      await tester.tap(info);
      await tester.pumpAndSettle();
      expect(find.byType(DetailSirkelScreen), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();

      await gulirC11(tester, 60);
      expect(kapsulTabC11(tester), tabPenuh);
      expect(tester.getRect(info), infoPenuh);
      await bongkarC11(tester);
    });

    testWidgets('area kosong di sekitar kapsul (penuh & melebur) meneruskan '
        'sentuhan ke isi tab', (tester) async {
      await pasangC11(tester);
      final isi = tester.renderObject(find.byType(JelajahScreen));
      bool sampaiKeIsi(Offset titik) =>
          tester.hitTestOnBinding(titik).path.any((e) => e.target == isi);
      final infoPenuh = tester.getRect(info);
      final celah = Offset(180, infoPenuh.bottom + KapsulInfo.jarak / 2);
      expect(sampaiKeIsi(infoPenuh.center), isFalse);
      expect(sampaiKeIsi(kapsulTabC11(tester).center), isFalse);
      expect(sampaiKeIsi(celah), isTrue);

      await gulirC11(tester, -300);
      expect(sampaiKeIsi(tester.getRect(info).center), isFalse);
      expect(sampaiKeIsi(infoPenuh.center), isTrue);
      expect(sampaiKeIsi(celah), isTrue);
      await bongkarC11(tester);
    });

    testWidgets('digeser ke bawah atau lewat aksi Sembunyikan → hilang tanpa '
        'digantikan prioritas bawah, sampai MainShell dibuka lagi', (
      tester,
    ) async {
      // Bacaan (prioritas 4) menunggu di bawah sesi berikutnya (3).
      DummyData.catatBagianMateri(materiC11().id, 1);
      final shell = await pasangC11(tester);
      expect(diInfoC11(sesiNadiaC11().judul), findsOneWidget);

      // Geser ke atas tidak melakukan apa pun.
      await tester.drag(info, const Offset(0, -60));
      await tester.pumpAndSettle();
      expect(info, findsOneWidget);

      await tester.drag(info, const Offset(0, 60));
      await tester.pumpAndSettle();
      expect(info, findsNothing);
      expect(
        800 - ruangC11(tester, JelajahScreen),
        closeTo(kapsulTabC11(tester).top, 0.01),
      );
      for (final tab in layarTabC11.keys) {
        shell.pindahTab(tab);
        await tester.pumpAndSettle();
        expect(info, findsNothing, reason: 'tab $tab');
      }

      // 9-C27: sakelarnya di Pengaturan sudah tidak ada.
      await bongkarC11(tester);
      await pasangC11(tester);
      expect(diInfoC11(sesiNadiaC11().judul), findsOneWidget);

      // Aksi pembaca layar.
      final aksi = tester
          .widgetList<Semantics>(
            find.ancestor(of: info, matching: find.byType(Semantics)),
          )
          .map((s) => s.properties.customSemanticsActions)
          .nonNulls
          .first;
      expect(aksi.keys.single.label, ShellStrings.sembunyikan);
      aksi.values.single();
      await tester.pumpAndSettle();
      expect(info, findsNothing);
      await bongkarC11(tester);
    });

    testWidgets('bacaan: ketuk → Pembaca; disembunyikan, lalu pengajuan mentor '
        '(prioritas lebih tinggi) tetap tampil; ketuk → tab Profil', (
      tester,
    ) async {
      masukSebagaiKakakTingkat();
      final materi = materiC11();
      DummyData.catatBagianMateri(materi.id, 1);
      final shell = await pasangC11(tester);
      expect(diInfoC11(materi.judul), findsOneWidget);
      expect(diInfoC11(BerandaStrings.lanjutBaca), findsOneWidget);
      await tester.tap(info);
      await tester.pumpAndSettle();
      expect(find.byType(PembacaMateriScreen), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();

      await tester.drag(info, const Offset(0, 60));
      await tester.pumpAndSettle();
      expect(info, findsNothing);

      expect(
        providerDari<AuthProvider>(tester).ajukanMentor(['Kalkulus I']),
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(diInfoC11(ProfilStrings.pengajuanMentor), findsOneWidget);
      await tester.tap(info);
      await tester.pumpAndSettle();
      expect(shell.indexAktif, MainShell.tabProfil);
      expect(info, findsNothing);
      await bongkarC11(tester);
    });

    testWidgets('pengajuan ditinjau: tampil juga di Beranda, pumpAndSettle '
        'selesai, dan cincinnya bergerak ≤ 250 ms; disetujui → info hilang dan '
        'kabarnya tampil', (tester) async {
      masukSebagaiKakakTingkat();
      await pasangC11(tester, tab: MainShell.tabBeranda);
      expect(info, findsNothing);
      providerDari<AuthProvider>(tester).ajukanMentor(['Kalkulus I']);
      await tester.pumpAndSettle();
      expect(diInfoC11(ProfilStrings.pengajuanMentor), findsOneWidget);
      expect(diInfoC11(ProfilStrings.peranMenunggu), findsOneWidget);
      final cincin = tester.widget<CincinProgres>(
        find.descendant(of: info, matching: find.byType(CincinProgres)),
      );
      expect(cincin.lama, lessThanOrEqualTo(const Duration(milliseconds: 250)));
      // Setiap detik dibaca ulang, dan layarnya selalu kembali diam.
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(tester.binding.hasScheduledFrame, isFalse, reason: 'detik $i');
      }

      await tester.pump(DummyData.lamaPeninjauanMentor);
      await tester.pumpAndSettle();
      expect(info, findsNothing);
      expect(kabar, findsOneWidget);
      await bongkarC11(tester);
    });

    testWidgets('sesi yang sedang berlangsung: ikon + "Sedang berlangsung"; '
        'ketuk → sheet sesi', (tester) async {
      final asli = sesiNadiaC11();
      final berjalan = asli.copyWith(
        waktuMulai: DateTime.now().subtract(const Duration(minutes: 100)),
        durasi: const Duration(minutes: 120),
      );
      final sirkel = _SirkelBerjalanC11(berjalan);
      await _pasangC10(
        tester,
        ChangeNotifierProvider<SirkelProvider>.value(
          value: sirkel,
          child: const MainShell(initialIndex: MainShell.tabMateri),
        ),
        layar: _hpC10,
      );
      expect(diInfoC11(berjalan.judul), findsOneWidget);
      expect(diInfoC11(SirkelStrings.sedangBerlangsung), findsOneWidget);
      expect(
        find.descendant(of: info, matching: find.byType(CincinProgres)),
        findsNothing,
      );
      await tester.tap(info);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text(berjalan.lokasi), findsWidgets);
      await bongkarC11(tester);
      sirkel.dispose();
    });

    testWidgets('mode Kurangi: tampil tanpa gerak dan tidak melebur; Kurangi '
        'transparansi: solid; layar ber-rail tanpa info', (tester) async {
      await pasangC11(tester, animasiMati: true);
      final kotak = tester.getRect(info);
      expect(kotak.height, KapsulInfo.tinggi);
      await gulirC11(tester, -300);
      expect(tester.getRect(info), kotak);
      expect(
        find.descendant(of: info, matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );
      providerDari<PengaturanProvider>(tester).aturKurangiTransparansi(true);
      await tester.pumpAndSettle();
      expect(info, findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);

      DummyData.resetUntukTes();
      await pasangC11(tester, layar: _iphoneLandscapeC10);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(info, findsNothing);
      await bongkarC11(tester);
    });

    // 9-C14: kabar tidak lagi memakai tempat info singkat.
    testWidgets('kabar di keempat tab: info singkat, kapsul tab, dan ruang isi '
        'tidak berubah selama kabar tampil', (tester) async {
      for (final MapEntry(key: indeks, value: layar) in layarTabC11.entries) {
        DummyData.resetUntukTes();
        await pasangC11(tester, tab: indeks);
        final alasan = '$layar';
        final tab = kapsulTabC11(tester);
        final ruang = ruangC11(tester, layar);
        final adaInfo = info.evaluate().isNotEmpty;
        expect(adaInfo, indeks != MainShell.tabBeranda, reason: alasan);
        final kotakInfo = adaInfo ? tester.getRect(info) : null;

        await kabarC11(tester);
        expect(kabar, findsOneWidget, reason: alasan);
        expect(kapsulTabC11(tester), tab, reason: alasan);
        expect(ruangC11(tester, layar), ruang, reason: alasan);
        if (kotakInfo != null) {
          expect(tester.getRect(info), kotakInfo, reason: alasan);
          expect(tester.getRect(kabar).overlaps(kotakInfo), isFalse);
        }
        await tester.pump(BannerKabar.lamaTampil);
        await tester.pumpAndSettle();
        expect(kabar, findsNothing, reason: alasan);
      }
      await bongkarC11(tester);
    });

    testWidgets('kabar saat info sedang melebur: kapsul tab tetap ramping, dan '
        'guliran tetap mengaturnya selama kabar tampil', (tester) async {
      await pasangC11(tester);
      final tab = kapsulTabC11(tester);
      await gulirC11(tester, -300);
      final ramping = kapsulTabC11(tester);
      expect(ramping, isNot(tab));
      await kabarC11(tester);
      expect(kabar, findsOneWidget);
      expect(kapsulTabC11(tester), ramping);
      await gulirC11(tester, 60);
      expect(kapsulTabC11(tester), tab);
      expect(kabar, findsOneWidget);
      await bongkarC11(tester);
    });

    testWidgets('kabar tampil di tempat yang sama di Detail sirkel, rail, '
        'mentor di Jelajah (FAB), keyboard terbuka, SnackBar tampil, dan '
        'drawer terbuka', (tester) async {
      Future<void> periksa(String alasan, _LayarC10 layar) async {
        await kabarC11(tester);
        expect(kabar, findsOneWidget, reason: alasan);
        final kotak = tester.getRect(kabar);
        expect(
          kotak.center.dx,
          closeTo(LetakPesan.tengahX(layar.ukuran.width, layar.aman), 0.01),
          reason: alasan,
        );
        expect(
          kotak.top,
          closeTo(layar.aman.top + LetakPesan.jarakAtas, 0.01),
          reason: alasan,
        );
        expect(tester.takeException(), isNull, reason: alasan);
        await bongkarC11(tester);
        DummyData.resetUntukTes();
      }

      await _pasangC10(
        tester,
        const DetailSirkelScreen(sirkelId: 's4'),
        layar: _hpC10,
      );
      await periksa('Detail sirkel', _hpC10);

      await pasangC11(tester, layar: _iphoneLandscapeC10);
      await periksa('rail', _iphoneLandscapeC10);

      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await pasangC11(tester);
      expect(find.byType(FloatingActionButton), findsOneWidget);
      await periksa('mentor di Jelajah', _hpC10);

      await pasangC11(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      await periksa('keyboard', _hpC10);
      tester.view.resetViewInsets();

      await pasangC11(tester);
      ScaffoldMessenger.of(tester.element(find.byType(JelajahScreen)))
          .showSnackBar(const SnackBar(content: Text('uji')));
      await tester.pumpAndSettle();
      await periksa('SnackBar', _hpC10);

      await pasangC11(tester, tab: MainShell.tabBeranda);
      await tester.tap(find.byTooltip(ShellStrings.menu).first);
      await tester.pumpAndSettle();
      await periksa('drawer', _hpC10);
    });

    testWidgets('kabar tetap tampil saat SnackBar muncul atau halaman lain '
        'dibuka, lalu antreannya maju', (tester) async {
      await pasangC11(tester);
      final notifikasi = providerDari<NotifikasiProvider>(tester);
      notifikasi.tambah(
        teks: 'Pertama.',
        pesan: const PesanSingkat(inti: 'Pertama'),
        jenis: JenisNotifikasi.jadwal,
      );
      await kabarC11(tester, teks: 'Kedua.');
      Finder diKabar(String teks) =>
          find.descendant(of: kabar, matching: find.textContaining(teks));
      expect(diKabar('Pertama'), findsOneWidget);
      final kotak = tester.getRect(kabar);

      ScaffoldMessenger.of(tester.element(find.byType(JelajahScreen)))
          .showSnackBar(const SnackBar(content: Text('uji')));
      await tester.pumpAndSettle();
      expect(find.text('uji'), findsOneWidget);
      expect(tester.getRect(kabar), kotak);

      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(AppRoutes.pengaturan);
      await tester.pumpAndSettle();
      expect(find.byType(PengaturanScreen), findsOneWidget);
      expect(diKabar('Pertama'), findsOneWidget);

      await tester.pump(BannerKabar.lamaTampil);
      await tester.pumpAndSettle();
      expect(diKabar('Pertama'), findsNothing);
      expect(diKabar('Kedua'), findsOneWidget);
      await bongkarC11(tester);
    });

    testWidgets(
      'SnackBar tampil di atas info singkat; konfirmasi singkat tidak '
      'menyentuh keduanya',
      (tester) async {
        await pasangC11(tester);
        final kotak = tester.getRect(info);
        final konteks = tester.element(find.byType(JelajahScreen));
        PulauAksi.dari(konteks).tampilkan(SirkelStrings.disimpan);
        ScaffoldMessenger.of(konteks)
            .showSnackBar(const SnackBar(content: Text('uji')));
        await tester.pumpAndSettle();
        final snack = tester.getRect(find.text('uji'));
        final aksi = tester.getRect(find.byKey(BannerKabar.kunciAksi));
        expect(snack.bottom, lessThanOrEqualTo(kotak.top));
        expect(aksi.overlaps(kotak), isFalse);
        expect(aksi.overlaps(snack), isFalse);
        await bongkarC11(tester);
      },
    );

    testWidgets('isi berganti: teks lama naik & memudar, teks baru naik dari '
        'bawah, cincinnya cincin yang sama', (tester) async {
      InfoSingkat isi(String id, double nilai) => InfoSingkat(
        jenis: JenisInfo.lencana,
        id: id,
        judul: 'Judul $id',
        keterangan: 'Ket $id',
        ikon: Icons.star,
        nilai: nilai,
      );
      Future<void> pasangIsi(InfoSingkat i) => tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 328,
                height: KapsulInfo.tinggi,
                child: KapsulInfo(
                  info: i,
                  hadir: 1,
                  ramping: 0,
                  lebarPenuh: 328,
                  onKetuk: () {},
                  onSembunyikan: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await pasangIsi(isi('a', 0.25));
      await tester.pumpAndSettle();
      final tengah = tester.getCenter(find.text('Judul a')).dy;
      await pasangIsi(isi('b', 0.75));
      await tester.pump(AppMotion.sedang ~/ 4);
      expect(tester.getCenter(find.text('Judul a')).dy, lessThan(tengah));
      expect(tester.getCenter(find.text('Judul b')).dy, greaterThan(tengah));
      expect(find.byType(CincinProgres), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Judul a'), findsNothing);
      expect(tester.getCenter(find.text('Judul b')).dy, closeTo(tengah, 0.01));
    });
  });

  group('Iterasi 9 (9-C16): rumah maskot di judul, pesan di atas', () {
    /// Maskot yang sedang di luar rumahnya (di pesannya).
    final keluar = find.byKey(BannerKabar.kunciMaskot);
    final kabar = find.byKey(BannerKabar.kunciKartu);
    final aksi = find.byKey(BannerKabar.kunciAksi);
    final sapaan = find.byKey(BannerKabar.kunciSapaan);

    /// Rumah yang dihuni di layar yang tampil.
    final rumah = find.byWidgetPredicate((w) => w is RumahMaskot && w.tampil);
    final badan = find.byType(MaskotSirkel);

    const layarC16 = <_LayarC10>[
      _hpC10,
      _iphoneC10,
      _iphoneLandscapeC10,
      (
        ukuran: _hpLandscape,
        aman: EdgeInsets.symmetric(vertical: _paddingSistem),
      ),
      (ukuran: Size(1280, 800), aman: EdgeInsets.zero),
    ];

    Future<void> bongkarC16(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    void kabarC16(WidgetTester tester, {String inti = 'Kabar uji'}) =>
        providerDari<NotifikasiProvider>(tester).tambah(
          teks: 'Kabar uji.',
          pesan: PesanSingkat(inti: inti, tentang: 'Isi kabar uji'),
          jenis: JenisNotifikasi.jadwal,
        );

    /// Semua rumah yang aktif, juga di tab & halaman yang tidak terlihat.
    List<RumahMaskotState> aktifC16(WidgetTester tester) => [
      for (final s in tester.stateList<RumahMaskotState>(
        find.byType(RumahMaskot, skipOffstage: false),
      ))
        if (s.aktif) s,
    ];

    NavigatorState navigatorC16(WidgetTester tester) =>
        tester.state<NavigatorState>(find.byType(Navigator).first);

    testWidgets('di puncak: 44 px di kanan baris judul, tidak menyentuh teks & '
        'tombol, di 12 layar × 360 & 393', (tester) async {
      for (final layar in const [_hpC10, _iphoneC10]) {
        await _periksaRumahC16(tester, layar);
      }
      await bongkarC16(tester);
    });

    testWidgets('digulir: mengecil, lalu 28 px di kiri judul ringkas; hanya '
        'satu rumah yang dihuni; kembali ke puncak → semula', (tester) async {
      for (final (halaman, jenis) in const <(Widget, Type)>[
        (BantuanScreen(), BantuanScreen),
        (SirkelSayaScreen(), SirkelSayaScreen),
        (DetailSirkelScreen(sirkelId: 's4'), DetailSirkelScreen),
      ]) {
        await _pasangC10(
          tester,
          halaman,
          layar: (ukuran: const Size(360, 560), aman: _hpC10.aman),
        );
        final posisi = tester
            .stateList<ScrollableState>(
              find.descendant(
                of: find.byType(jenis),
                matching: find.byType(Scrollable),
              ),
            )
            .firstWhere(
              (s) => axisDirectionToAxis(s.axisDirection) == Axis.vertical,
            )
            .position;
        final awal = tester.getRect(rumah);
        if (jenis == BantuanScreen) {
          posisi.jumpTo(16);
          await tester.pump();
          expect(tester.getRect(rumah).width, inExclusiveRange(28, 44));
        }
        posisi.jumpTo(posisi.maxScrollExtent);
        await tester.pumpAndSettle();
        final alasan = '$jenis';
        expect(rumah, findsOneWidget, reason: alasan);
        final kecil = tester.getRect(rumah);
        expect(kecil.width, closeTo(28, 0.01), reason: alasan);
        expect(kecil.height, closeTo(28, 0.01), reason: alasan);
        final bar = tester.getRect(find.byType(AppBar));
        expect(bar.contains(kecil.center), isTrue, reason: alasan);
        // Teks judulnya tepat di kanannya.
        final judul = find.descendant(
          of: find.byType(KapsulJudul),
          matching: find.byType(RichText),
        );
        expect(
          tester.getRect(judul).left - kecil.right,
          closeTo(AppSizes.s, 0.01),
          reason: alasan,
        );
        expect(aktifC16(tester), hasLength(1), reason: alasan);

        posisi.jumpTo(0);
        await tester.pumpAndSettle();
        expect(rumah, findsOneWidget, reason: alasan);
        expect(tester.getRect(rumah).width, closeTo(44, 0.01));
        expect(tester.getRect(rumah).center.dy, closeTo(awal.center.dy, 0.5));
        expect(tester.hasRunningAnimations, isFalse, reason: alasan);
      }
      await bongkarC16(tester);
    });

    testWidgets('Detail materi, Pembaca, Denah: 28 px di kiri judul bar; area '
        'ketuknya 44 px', (tester) async {
      final materi = DummyData.semuaMateri.firstWhere(
        (m) => m.jumlahBagian >= 3,
      );
      for (final halaman in <Widget>[
        DetailMateriScreen(materiId: materi.id),
        PembacaMateriScreen(materi: materi),
        const DenahScreen(),
      ]) {
        final alasan = '$halaman';
        await _pasangC10(tester, halaman, layar: _hpC10);
        expect(rumah, findsOneWidget, reason: alasan);
        final kotak = tester.getRect(rumah);
        expect(kotak.width, closeTo(28, 0.01), reason: alasan);
        for (final geser in const [
          Offset(-19, 0),
          Offset(21, 0),
          Offset(0, -21),
          Offset(0, 21),
        ]) {
          await tester.tapAt(kotak.center + geser);
          await tester.pump();
          expect(sapaan, findsOneWidget, reason: '$alasan, $geser');
          // 9-J14: yang berpintasan menjadi panel, dan tidak menutup sendiri.
          if (find.byKey(BannerKabar.kunciLuar).evaluate().isNotEmpty) {
            await tester.tapAt(const Offset(180, 760));
          }
          await tester.pump(BannerKabar.lamaTampil);
          await tester.pumpAndSettle();
          expect(sapaan, findsNothing, reason: '$alasan, $geser');
        }
      }
      await bongkarC16(tester);
    });

    testWidgets('rumah aktif hanya satu: tab yang tampil & route teratas; '
        'rumah lain tidak hidup', (tester) async {
      final kendali = KendaliMaskot.bersama;

      /// Satu-satunya rumah aktif ada di halaman [jenis], dan pengendalinya
      /// menunjuk rumah yang sama di tempat yang sama.
      void periksa(Type jenis, String alasan) {
        final aktif = aktifC16(tester).single;
        var diHalaman = false;
        aktif.context.visitAncestorElements((induk) {
          diHalaman = induk.widget.runtimeType == jenis;
          return !diHalaman;
        });
        expect(diHalaman, isTrue, reason: alasan);
        expect(kendali.rumahAktif, same(aktif), reason: alasan);
        expect(
          kendali.kotakRumah,
          rectMoreOrLessEquals(tester.getRect(rumah), epsilon: 0.01),
          reason: alasan,
        );
        expect(
          tester
              .widgetList<MaskotSirkel>(
                find.byType(MaskotSirkel, skipOffstage: false),
              )
              .where((m) => m.hidup),
          hasLength(1),
          reason: alasan,
        );
      }

      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      expect(
        find.byType(RumahMaskot, skipOffstage: false),
        findsAtLeastNWidgets(4),
      );
      periksa(BerandaScreen, 'Beranda');

      Future<void> pindah(int tab) async {
        tester.state<MainShellState>(find.byType(MainShell)).pindahTab(tab);
        await tester.pumpAndSettle();
      }

      // JelajahScreen tidak const, jadi rumahnya ikut diperbarui setiap kali
      // MainShell dibangun ulang, juga saat tabnya sudah ditinggalkan.
      await pindah(MainShell.tabJelajah);
      periksa(JelajahScreen, 'Beranda → Jelajah');
      await pindah(MainShell.tabBeranda);
      periksa(BerandaScreen, 'Jelajah → Beranda');

      await pindah(MainShell.tabJelajah);
      final navigator = navigatorC16(tester)
        ..pushNamed(AppRoutes.detailSirkel, arguments: 's4');
      await tester.pumpAndSettle();
      periksa(DetailSirkelScreen, 'Jelajah → Detail');
      navigator.pop();
      await tester.pumpAndSettle();
      periksa(JelajahScreen, 'Detail → Jelajah');

      await tester.tap(find.byTooltip(JelajahStrings.tooltipFilter));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(aktifC16(tester), isEmpty);
      expect(kendali.rumahAktif, isNull);
      expect(kendali.kotakRumah, isNull);
      navigator.pop();
      await tester.pumpAndSettle();
      periksa(JelajahScreen, 'sheet Filter → Jelajah');

      await pindah(MainShell.tabMateri);
      periksa(RuangMateriScreen, 'Jelajah → Materi');
      navigator.pushNamed(AppRoutes.pengaturan);
      await tester.pumpAndSettle();
      periksa(PengaturanScreen, 'Materi → Pengaturan');
      navigator.pop();
      await tester.pumpAndSettle();
      periksa(RuangMateriScreen, 'Pengaturan → Materi');

      await bongkarC16(tester);
      expect(kendali.rumahAktif, isNull);
    });

    testWidgets('Detail yang dibuka dari Jelajah: konfirmasi "disimpan" '
        'berangkat dari rumah di Detail dan pulang ke sana', (tester) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      tester
          .state<MainShellState>(find.byType(MainShell))
          .pindahTab(MainShell.tabJelajah);
      await tester.pumpAndSettle();
      navigatorC16(tester).pushNamed(AppRoutes.detailSirkel, arguments: 's4');
      await tester.pumpAndSettle();
      final asal = tester.getRect(rumah);

      await tester.tap(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byTooltip(SirkelStrings.simpan),
        ),
      );
      await tester.pump();
      final awal = tester.getRect(aksi);
      expect(awal.center.dx, closeTo(asal.center.dx, 0.01));
      expect(awal.center.dy, closeTo(asal.center.dy, 0.01));
      expect(awal.width, closeTo(44, 0.01));
      expect(
        (tester.getRect(keluar).center - asal.center).distance,
        lessThan(0.01),
      );
      // Waktu tetap: pumpAndSettle menunggu hatinya selesai (9-R21).
      await tester.pump(AppMotion.pulau);
      expect(tester.getRect(aksi).center.dx, closeTo(180, 0.01));

      await tester.pump(AppMotion.pulauAksi);
      await tester.pump();
      await tester.pump(AppMotion.pulauTutup * 0.99);
      expect(
        (tester.getRect(keluar).center - asal.center).distance,
        lessThan(4),
      );
      await tester.pumpAndSettle();
      expect(keluar, findsNothing);
      expect(badan, findsOneWidget);
      expect(tester.getRect(rumah), asal);
      await bongkarC16(tester);
    });

    testWidgets('hidup saat diam: hanya rumah di tab yang tampil yang '
        'berkedip; tidur tanpa frame; tidak ada Timer tersisa', (tester) async {
      nyalakanGerakDiam();
      Widget layar(int tab) => MaterialApp(
        theme: AppTheme.light(),
        home: IndexedStack(
          index: tab,
          children: const [
            Center(child: RumahMaskot()),
            Center(child: RumahMaskot()),
          ],
        ),
      );
      List<double> kedip() => [
        for (final m
            in find.byType(MaskotSirkel, skipOffstage: false).evaluate())
          (tester
                      .widget<CustomPaint>(
                        find.descendant(
                          of: find.byElementPredicate(
                            (e) => e == m,
                            skipOffstage: false,
                          ),
                          matching: find.byType(
                            CustomPaint,
                            skipOffstage: false,
                          ),
                          skipOffstage: false,
                        ),
                      )
                      .painter!
                  as PelukisMaskot)
              .kedip,
      ];

      await tester.pumpWidget(layar(0));
      await tester.pumpAndSettle();
      await tester.pump(AppMotion.jedaKedip.first);
      await tester.pump(AppMotion.kedip ~/ 2);
      expect(kedip()[0], greaterThan(0.5));
      expect(kedip()[1], 0);
      await tester.pumpAndSettle();

      await tester.pumpWidget(layar(1));
      await tester.pumpAndSettle();
      expect(aktifC16(tester), hasLength(1));
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pump(AppMotion.batasDiam);
      expect(KendaliMaskot.bersama.tidur, isTrue);
      await tester.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(seconds: 10));
        expect(tester.binding.hasScheduledFrame, isFalse, reason: '$i');
      }
      // Dibuang selagi hidup: test gagal bila ada Timer yang tertinggal.
      await tester.tapAt(const Offset(10, 10));
      await bongkarC16(tester);
    });

    // 9-C21: angka & urutannya dari purwarupa yang disetujui.
    test('TahapPesan: memipih, melompat ke tengah, cincinnya membuka, lalu '
        'memekar dengan satu pantulan 7,5%; menutup kebalikannya', () {
      // 9-J25: ms pada kecepatan dasar.
      final lama = TahapPesan.msDasar(AppMotion.pulau).round();
      expect(lama, 900);
      expect(TahapPesan.msDasar(AppMotion.pulauTutup), closeTo(460, 1e-9));
      TahapPesan pada(int ms) => TahapPesan.buka(ms / lama);
      double puncak(double Function(TahapPesan) nilai) =>
          [for (var ms = 0; ms <= lama; ms++) nilai(pada(ms))].reduce(math.max);

      for (var ms = 0; ms <= 70; ms += 10) {
        expect((pada(ms).pindah, pada(ms).lebar), (0, 0), reason: '$ms');
      }
      expect(puncak((t) => t.pipih), closeTo(1, 0.02));
      expect(1 + TahapPesan.lebarPipih, closeTo(1.12, 1e-9));
      expect(1 - TahapPesan.tinggiPipih, closeTo(0.86, 1e-9));
      // Kacanya hadir selama melompat; memekarnya baru setelah mendarat.
      expect(pada(140).hadir, 0);
      expect(pada(270).hadir, 1);
      expect(pada(320).pindah, closeTo(1, 1e-6));
      expect(pada(340).lebar, closeTo(0, 1e-6));
      expect(pada(290).bingkai, closeTo(0, 1e-6));
      expect(pada(425).bingkai, closeTo(1, 1e-6));
      expect(puncak((t) => t.lebar), closeTo(1.075, 0.005));
      expect(-puncak((t) => -t.tegang), closeTo(-0.12, 0.005));
      expect(puncak((t) => t.tegang), closeTo(0.06, 0.005));
      expect(puncak((t) => t.ikon), closeTo(1.165, 0.005));
      // Inti, tentang, lalu ikonnya.
      expect(pada(500).baris1, greaterThan(pada(500).baris2));
      expect(pada(500).baris2, greaterThan(0));
      expect(pada(560).gores, closeTo(0, 1e-6));
      expect(pada(800).gores, closeTo(1, 1e-6));
      expect(identical(TahapPesan.buka(1), TahapPesan.penuh), isTrue);

      // Menutup: tanpa pantulan; teks & ikonnya habis sebelum kapsulnya
      // menyusut, dan cincinnya kembali sebelum maskotnya berangkat.
      var lalu = TahapPesan.penuh;
      for (var ms = 1; ms <= 460; ms++) {
        final kini = TahapPesan.tutup(ms / 460);
        for (final (nilai, sebelum) in [
          (kini.lebar, lalu.lebar),
          (kini.pindah, lalu.pindah),
          (kini.bingkai, lalu.bingkai),
          (kini.hadir, lalu.hadir),
        ]) {
          expect(nilai, inInclusiveRange(-1e-9, sebelum + 1e-9), reason: '$ms');
        }
        if (kini.lebar < 0.5) {
          expect(math.max(kini.baris1, kini.ikon), 0, reason: '$ms');
        }
        if (kini.pindah < 0.999) {
          expect(kini.bingkai, closeTo(0, 1e-6), reason: '$ms');
        }
        lalu = kini;
      }
      expect(math.max(lalu.pindah, lalu.lebar), closeTo(0, 1e-9));
      expect(lalu.hadir, 0);

      // Disela di mana pun: bentuk pertamanya = bentuk yang disela.
      for (final ms in const [40, 200, 320, 380, 450, 600]) {
        final sela = pada(ms);
        final balik = TahapPesan.tutup(0, dari: sela);
        final lagi = TahapPesan.buka(0, dari: balik);
        for (final t in [balik, lagi]) {
          expect(t.pindah, closeTo(sela.pindah, 1e-9), reason: '$ms');
          expect(t.lebar, closeTo(sela.lebar, 1e-9), reason: '$ms');
          expect(t.bingkai, closeTo(sela.bingkai, 1e-9), reason: '$ms');
          expect(t.putar, closeTo(sela.putar, 1e-9), reason: '$ms');
          expect(t.tegang, closeTo(sela.tegang, 1e-9), reason: '$ms');
        }
      }
    });

    testWidgets('pesan panjang di 5 layar, skala 1,0 & 1,3: di dalam layar '
        'pada SETIAP frame, juga di puncak pantulannya; wajah, teks, dan '
        'ikonnya di dalam kapsul; rautnya sesuai jenisnya', (tester) async {
      /// Bagian teks yang terlihat, setelah dipotong kapsulnya.
      Rect teksTerlihat(WidgetTester tester) {
        final RenderObject teks = tester.renderObject(find.byType(TeksPesan));
        final letak = tester.getRect(find.byType(TeksPesan));
        var anak = teks;
        for (var induk = teks.parent; induk != null; induk = induk.parent) {
          final potong = induk.describeApproximatePaintClip(anak);
          if (potong != null) {
            return letak.intersect(
              MatrixUtils.transformRect(induk.getTransformTo(null), potong),
            );
          }
          anak = induk;
        }
        return letak;
      }

      for (final layar in layarC16) {
        for (final skala in const [1.0, 1.3]) {
          final alasan = '$layar, skala $skala';
          // Halaman kosong: font test jauh lebih lebar dari font aplikasi, jadi
          // overflow apa pun di sini pasti milik pesannya.
          await _pasangC10(
            tester,
            const Scaffold(),
            layar: layar,
            skala: skala,
          );
          Future<void> periksa(Finder pesan, RautMaskot raut) async {
            await tester.pump();
            var terlebar = 0.0;
            for (var i = 0; i < 62; i++) {
              await tester.pump(const Duration(milliseconds: 16));
              final kaca = tester.widget<KacaBuram>(
                find.descendant(of: pesan, matching: find.byType(KacaBuram)),
              );
              if (kaca.kekuatan == 1) {
                final kapsul = tester.getRect(pesan).inflate(0.5);
                for (final (nama, isi) in [
                  ('wajah', tester.getRect(keluar)),
                  ('ikon', tester.getRect(find.byType(IkonPesan))),
                  ('teks', teksTerlihat(tester)),
                ]) {
                  if (isi.width <= 0) continue;
                  expect(
                    kapsul.contains(isi.topLeft) &&
                        kapsul.contains(isi.bottomRight),
                    isTrue,
                    reason: '$alasan, frame $i, $nama $isi di $kapsul',
                  );
                }
              }
              for (final f in [pesan, keluar]) {
                final kotak = tester.getRect(f);
                final saat = '$alasan, frame $i, $kotak';
                expect(
                  kotak.left,
                  greaterThanOrEqualTo(layar.aman.left),
                  reason: saat,
                );
                expect(
                  kotak.right,
                  lessThanOrEqualTo(layar.ukuran.width - layar.aman.right),
                  reason: saat,
                );
                expect(
                  kotak.top,
                  greaterThanOrEqualTo(layar.aman.top),
                  reason: saat,
                );
              }
              terlebar = math.max(terlebar, tester.getSize(pesan).width);
            }
            await tester.pumpAndSettle();
            final diam = tester.getRect(pesan);
            expect(terlebar, greaterThan(diam.width + 1), reason: alasan);
            expect(
              diam.width,
              lessThanOrEqualTo(
                LetakPesan.lebarUntuk(layar.ukuran, layar.aman),
              ),
              reason: alasan,
            );
            expect(
              diam.center.dx,
              closeTo(LetakPesan.tengahX(layar.ukuran.width, layar.aman), 0.01),
              reason: alasan,
            );
            expect(
              diam.top,
              closeTo(layar.aman.top + LetakPesan.jarakAtas, 0.01),
              reason: alasan,
            );
            // 9-C21: [10] maskot 44 [8] teks [12] ikon 28 [16].
            final maskot = tester.getRect(keluar);
            final teks = tester.getRect(find.byType(TeksPesan));
            final ikon = tester.getRect(find.byType(IkonPesan));
            expect(maskot.width, closeTo(44, 0.01), reason: alasan);
            expect(maskot.left - diam.left, closeTo(10, 0.01), reason: alasan);
            expect(teks.left - maskot.right, closeTo(8, 0.01), reason: alasan);
            expect(
              ikon.left - teks.right,
              greaterThanOrEqualTo(12 - 0.01),
              reason: alasan,
            );
            expect(diam.right - ikon.right, closeTo(16, 0.01), reason: alasan);
            for (final isi in [maskot, teks, ikon]) {
              expect(isi.center.dy, closeTo(diam.center.dy, 0.01));
            }
            expect(diam.height, greaterThanOrEqualTo(60), reason: alasan);
            expect(tester.widget<MaskotSirkel>(keluar).raut, raut);
            // Tidak terus melirik ke pesannya.
            expect(tester.widget<MaskotSirkel>(keluar).lirik, Offset.zero);
            expect(tester.hasRunningAnimations, isFalse, reason: alasan);
            expect(tester.takeException(), isNull, reason: alasan);
          }

          _kabarMentorPanjang(tester);
          await periksa(kabar, RautMaskot.bangga);
          await tester.pump(BannerKabar.lamaTampil);
          await tester.pumpAndSettle();
          expect(keluar, findsNothing, reason: alasan);

          PulauAksi.dari(tester.element(find.byType(Scaffold)))
              .tampilkan(SirkelSayaStrings.terimaKasihPenilaian);
          await periksa(aksi, RautMaskot.senang);
        }
      }
      await bongkarC16(tester);
    });

    testWidgets('pindah tab & halaman saat pesan tampil: pesannya tetap, tidak '
        'ada maskot kedua, lalu pulang ke rumah yang baru', (tester) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      kabarC16(tester);
      await tester.pumpAndSettle();
      final kotak = tester.getRect(kabar);
      void tetap(String alasan) {
        expect(tester.getRect(kabar), kotak, reason: alasan);
        expect(badan, findsOneWidget, reason: alasan);
        expect(keluar, findsOneWidget, reason: alasan);
      }

      tetap('Beranda');
      tester
          .state<MainShellState>(find.byType(MainShell))
          .pindahTab(MainShell.tabJelajah);
      await tester.pumpAndSettle();
      tetap('Jelajah');
      navigatorC16(tester).pushNamed(AppRoutes.detailSirkel, arguments: 's4');
      await tester.pumpAndSettle();
      tetap('Detail sirkel');

      final tujuan = tester.getRect(rumah);
      await tester.pump(BannerKabar.lamaTampil);
      await tester.pump();
      await tester.pump(AppMotion.pulauTutup * 0.99);
      final pulang = tester.getRect(keluar);
      expect((pulang.center - tujuan.center).distance, lessThan(4));
      expect(pulang.width, closeTo(tujuan.width, 3));
      // Mendarat: rumahnya memantul sekali, lalu diam.
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump();
      expect(keluar, findsNothing);
      expect(kabar, findsNothing);
      expect(badan, findsOneWidget);
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(aktifC16(tester).single.widget, tester.widget(rumah));
      await bongkarC16(tester);
    });

    testWidgets('dialog, sheet, atau Drawer terbuka: rumahnya tidak aktif; '
        'pesannya dari tengah atas dan menutup ke sana', (tester) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      final konteks = tester.element(find.byType(BerandaScreen));
      final navigator = navigatorC16(tester);
      final rangka = tester.state<ScaffoldState>(find.byType(Scaffold).first);
      for (final (nama, buka, tutup) in <(String, VoidCallback, VoidCallback)>[
        (
          'dialog',
          () => showDialog<void>(
            context: konteks,
            builder: (_) => const AlertDialog(title: Text('uji')),
          ),
          () => navigator.pop(),
        ),
        (
          'sheet',
          () => showModalBottomSheet<void>(
            context: konteks,
            builder: (_) => const SizedBox(height: 200),
          ),
          () => navigator.pop(),
        ),
        ('drawer', rangka.openDrawer, rangka.closeDrawer),
      ]) {
        buka();
        await tester.pumpAndSettle();
        expect(aktifC16(tester), isEmpty, reason: nama);
        kabarC16(tester);
        await tester.pump();
        final awal = tester.getRect(kabar);
        expect(awal.center.dx, closeTo(180, 0.01), reason: nama);
        expect(awal.width, closeTo(0, 0.01), reason: nama);
        expect(
          awal.top,
          greaterThanOrEqualTo(_paddingSistem + LetakPesan.jarakAtas),
          reason: nama,
        );
        await tester.pumpAndSettle();
        expect(tester.getRect(kabar).width, greaterThan(100), reason: nama);

        await tester.pump(BannerKabar.lamaTampil);
        await tester.pump();
        await tester.pump(AppMotion.pulauTutup * 0.95);
        final akhir = tester.getRect(kabar);
        expect(akhir.center.dx, closeTo(180, 2), reason: nama);
        expect(akhir.width, lessThan(10), reason: nama);
        await tester.pumpAndSettle();
        expect(kabar, findsNothing, reason: nama);

        tutup();
        await tester.pumpAndSettle();
        expect(aktifC16(tester), hasLength(1), reason: nama);
        expect(badan, findsOneWidget, reason: nama);
      }
      await bongkarC16(tester);
    });

    testWidgets('selama tur tidak ada maskot di halaman & di pesannya, hanya '
        'di kartu turnya (9-R16), dan tata letaknya tidak berubah; kembali '
        'setelah tur', (tester) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      final kotak = tester.getRect(rumah);
      mulaiTur(tester.element(find.byType(BerandaScreen)));
      await tester.pumpAndSettle();
      Finder diTempat(Finder tempat) =>
          find.descendant(of: tempat, matching: badan);
      expect(badan, findsOneWidget);
      expect(diTempat(rumah), findsNothing);
      expect(tester.getRect(rumah), kotak);

      kabarC16(tester);
      await tester.pumpAndSettle();
      expect(kabar, findsOneWidget);
      expect(badan, findsOneWidget);
      expect(keluar, findsNothing);
      // 9-R19: tanpa wajah & tanpa bingkai warna; ikonnya tetap di kanan.
      expect(find.byType(BingkaiMaskot), findsNothing);
      expect(
        tester.getRect(kabar).right -
            tester
                .getRect(
                  find.descendant(of: kabar, matching: find.byType(IkonPesan)),
                )
                .right,
        closeTo(LetakPesan.tepiKanan, 0.01),
      );
      await tester.pump(BannerKabar.lamaTampil);
      await tester.pumpAndSettle();

      navigatorC16(tester).pop();
      await tester.pumpAndSettle();
      expect(badan, findsOneWidget);
      expect(aktifC16(tester), hasLength(1));
      await bongkarC16(tester);
    });

    testWidgets('diketuk: jumlah kabar belum dibaca (Buka Notifikasi), semua '
        'sudah dibaca, dan sapaan saat belum masuk; satu tombol berlabel per '
        'layar', (tester) async {
      Finder diSapaan(String teks) =>
          find.descendant(of: sapaan, matching: find.text(teks));
      final semantik = tester.ensureSemantics();
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      expect(find.byTooltip(NotifikasiStrings.maskot), findsOneWidget);
      expect(find.bySemanticsLabel(NotifikasiStrings.maskot), findsOneWidget);
      Future<void> ketukMaskot() async {
        await tester.tap(rumah);
        await tester.pumpAndSettle();
      }

      final belum = DummyData.jumlahNotifikasiBelumDibaca;
      expect(belum, greaterThan(0));
      await ketukMaskot();
      expect(
        diSapaan(NotifikasiStrings.kabarBelumDibaca(belum)),
        findsOneWidget,
      );
      await tester.tap(diSapaan(MaskotStrings.bukaNotifikasi));
      await tester.pumpAndSettle();
      expect(find.byType(NotifikasiScreen), findsOneWidget);
      expect(sapaan, findsNothing);

      providerDari<NotifikasiProvider>(tester).tandaiSemuaDibaca();
      navigatorC16(tester).pop();
      await tester.pumpAndSettle();
      await ketukMaskot();
      expect(diSapaan(MaskotStrings.beranda), findsOneWidget);

      // 9-J14: kabar baru menunggu panelnya ditutup, dan panelnya tidak
      // diulang setelahnya.
      kabarC16(tester);
      await tester.pumpAndSettle();
      expect(kabar, findsNothing);
      await tester.tapAt(const Offset(180, 760));
      await tester.pumpAndSettle();
      expect(sapaan, findsNothing);
      expect(kabar, findsOneWidget);
      await tester.pump(BannerKabar.lamaTampil);
      await tester.pumpAndSettle();
      expect(kabar, findsNothing);
      expect(sapaan, findsNothing);

      await _pasangC10(
        tester,
        const MasukScreen(),
        layar: _hpC10,
        sudahMasuk: false,
      );
      await ketukMaskot();
      expect(diSapaan(NotifikasiStrings.sapaanMaskot), findsOneWidget);
      await bongkarC16(tester);
      semantik.dispose();
    });

    testWidgets('sakelar "Tampilkan maskot": mati → judul mendapat lebarnya '
        'kembali dan pesannya tetap tampil tanpa maskot; nyala → kembali', (
      tester,
    ) async {
      await _pasangC10(tester, const PengaturanScreen(), layar: _hpC10);
      final judul = find.byKey(SliverJudulBesar.kunciJudulBesar);
      final sempit = tester.getSize(judul).width;
      final baris = find.widgetWithText(
        SwitchListTile,
        PengaturanStrings.maskot,
      );
      expect(tester.widget<SwitchListTile>(baris).value, isTrue);
      providerDari<PengaturanProvider>(tester).aturMaskot(false);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(baris).value, isFalse);
      expect(badan, findsNothing);
      expect(
        tester.getSize(judul).width,
        closeTo(sempit + 44 + AppSizes.sm, 0.01),
      );

      kabarC16(tester);
      await tester.pump();
      expect(tester.getRect(kabar).center.dx, closeTo(180, 0.01));
      await tester.pumpAndSettle();
      expect(kabar, findsOneWidget);
      expect(badan, findsNothing);
      // 9-R19: tanpa wajah & tanpa bingkai warna; ikonnya tetap di kanan.
      expect(find.byType(BingkaiMaskot), findsNothing);
      expect(
        tester.getRect(kabar).right -
            tester
                .getRect(
                  find.descendant(of: kabar, matching: find.byType(IkonPesan)),
                )
                .right,
        closeTo(LetakPesan.tepiKanan, 0.01),
      );
      await tester.pump(BannerKabar.lamaTampil);
      await tester.pumpAndSettle();
      expect(kabar, findsNothing);

      await _ketuk(tester, baris);
      expect(tester.widget<SwitchListTile>(baris).value, isTrue);
      expect(
        find.byType(RumahMaskot, skipOffstage: false),
        findsAtLeastNWidgets(1),
      );
      await bongkarC16(tester);
    });

    testWidgets('mode Kurangi: pesannya langsung penuh dan langsung hilang', (
      tester,
    ) async {
      await _pasangC10(
        tester,
        const BantuanScreen(),
        layar: (ukuran: const Size(360, 560), aman: _hpC10.aman),
        animasiMati: true,
      );
      kabarC16(tester);
      await tester.pump();
      final penuh = tester.getRect(kabar);
      expect(penuh.top, _paddingSistem + LetakPesan.jarakAtas);
      expect(tester.getRect(keluar).width, closeTo(44, 0.01));
      await tester.pumpAndSettle();
      expect(tester.getRect(kabar), penuh);
      await tester.pump(BannerKabar.lamaTampil);
      await tester.pump();
      expect(kabar, findsNothing);
      expect(badan, findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
      await bongkarC16(tester);
    });

    testWidgets('dari Splash ke Onboarding: tidak pernah ada dua maskot; '
        'logonya mengecil ke rumah di kiri atas', (tester) async {
      _aturLayarUji(tester, const Size(360, 800));
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const SirkelApp());
      final semua = find.byType(MaskotSirkel, skipOffstage: false);
      final lebar = <double>[];
      for (var i = 0; i < 90; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(
          semua.evaluate().length,
          lessThanOrEqualTo(1),
          reason: 'frame $i',
        );
        if (keluar.evaluate().isNotEmpty) {
          lebar.add(tester.getSize(keluar).width);
        }
      }
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(lebar.first, greaterThan(44));
      for (var i = 1; i < lebar.length; i++) {
        expect(lebar[i], lessThanOrEqualTo(lebar[i - 1] + 0.01));
      }
      expect(lebar.last, lessThan(60));
      await tester.pumpAndSettle();
      expect(keluar, findsNothing);
      expect(semua, findsOneWidget);
      expect(tester.getRect(rumah).left, AppSizes.pagePadding);
      expect(tester.getRect(rumah).top, lessThan(80));
      await bongkarC16(tester);
    });
  });

  group('Iterasi 9 (9-C21 & 9-R19): pesan maskot berkaca buram, berbingkai '
      'cincinnya, dan bisa disentuh', () {
    final keluar = find.byKey(BannerKabar.kunciMaskot);
    final kabar = find.byKey(BannerKabar.kunciKartu);
    final aksi = find.byKey(BannerKabar.kunciAksi);
    final tombol = find.byKey(BannerKabar.kunciTombol);
    final luar = find.byKey(BannerKabar.kunciLuar);
    const frame = Duration(milliseconds: 16);

    Future<void> bongkarC21(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    void kabarC21(
      WidgetTester tester, {
      String inti = 'Kabar uji',
      JenisNotifikasi jenis = JenisNotifikasi.jadwal,
      String? sirkelId,
    }) => providerDari<NotifikasiProvider>(tester).tambah(
      teks: 'Teks **lengkap** kabar uji.',
      pesan: PesanSingkat(inti: inti, tentang: 'Isi kabar uji'),
      jenis: jenis,
      sirkelId: sirkelId,
    );

    void konfirmasiC21(WidgetTester tester) =>
        PulauAksi.dari(tester.element(find.byType(Scaffold).first))
            .tampilkan(SirkelStrings.disimpan);

    KacaBuram kacaC21(WidgetTester tester, Finder pesan) =>
        tester.widget<KacaBuram>(
          find.descendant(of: pesan, matching: find.byType(KacaBuram)).first,
        );

    PelukisBingkai bingkaiC21(WidgetTester tester) =>
        tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byType(BingkaiMaskot),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as PelukisBingkai;

    /// Menarik [pesan] sejauh [jauh] ke bawah dengan jari, lalu melepasnya.
    Future<void> tarikC21(
      WidgetTester tester,
      Finder pesan,
      double jauh,
    ) async {
      final jari = await tester.startGesture(tester.getCenter(pesan));
      for (var i = 0; i < 3; i++) {
        await jari.moveBy(Offset(0, jauh / 3));
        await tester.pump(frame);
      }
      await jari.up();
      await tester.pumpAndSettle();
    }

    testWidgets('bahan yang sama dari frame pertama sampai terakhir: tidak '
        'pernah kaca cair, kepekatannya tetap setelah hadir', (tester) async {
      for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
        await _pasangC10(
          tester,
          const PengaturanScreen(),
          layar: _hpC10,
          mode: mode,
        );
        kabarC21(tester);
        await tester.pump();
        final skema = Theme.of(tester.element(find.byType(PengaturanScreen)))
            .colorScheme;
        final saringan = <Object?>{};
        final warna = <Color>{};
        for (var i = 0; i < 120; i++) {
          await tester.pump(frame);
          final kaca = kacaC21(tester, kabar);
          expect(kaca.cair, isFalse, reason: '$i');
          if (kaca.kekuatan < 1) continue;
          saringan.add(
            tester
                .widget<BackdropFilter>(
                  find.descendant(
                    of: kabar,
                    matching: find.byType(BackdropFilter),
                  ),
                )
                .filter,
          );
          final latar = tester.widget<AnimatedContainer>(
            find
                .descendant(
                  of: find.descendant(
                    of: kabar,
                    matching: find.byType(BackdropFilter),
                  ),
                  matching: find.byType(AnimatedContainer),
                )
                .first,
          );
          warna.add((latar.decoration! as BoxDecoration).color!);
        }
        expect(saringan, hasLength(1), reason: '$mode');
        expect(warna, {
          KacaBuram.warnaPesan(skema)
              .withValues(alpha: KacaBuram.alfaPesan(skema.brightness)),
        }, reason: '$mode');
      }
      await bongkarC21(tester);
    });

    test('bingkai: berangkat tepat dari cincin maskot, lalu menempel di tepi '
        'kapsul; tiga ruas yang tidak bertumpuk, bercelah 12 px', () {
      double panjang(Path p) =>
          p.computeMetrics().fold(0, (jumlah, m) => jumlah + m.length);
      const maskot = Offset(44, 68);
      for (final kapsul in const [
        Rect.fromLTWH(148, 36, 64, 64),
        Rect.fromLTWH(12, 36, 336, 64),
        Rect.fromLTWH(12, 36, 336, 230),
      ]) {
        for (final putar in const [0.0, 1.0, -2.2, 6.0]) {
          final awal = SusunanBingkai.dari(
            kapsul: kapsul,
            maskot: maskot,
            maju: 0,
            putar: putar,
          );
          const cincin = 44 * (1 - PelukisMaskot.rasioTebal);
          expect(
            awal.garis.getBounds(),
            rectMoreOrLessEquals(
              Rect.fromCenter(center: maskot, width: cincin, height: cincin),
              epsilon: 0.1,
            ),
          );
          expect(awal.tebal, closeTo(44 * PelukisMaskot.rasioTebal, 1e-6));
          for (final ruas in awal.ruas) {
            expect(panjang(ruas), closeTo(panjang(awal.garis) * 94 / 360, 0.5));
          }

          final akhir = SusunanBingkai.dari(
            kapsul: kapsul,
            maskot: maskot,
            maju: 1,
            putar: putar,
          );
          expect(akhir.tebal, SusunanBingkai.tebalDiam);
          expect(
            akhir.garis.getBounds(),
            rectMoreOrLessEquals(
              kapsul.deflate(SusunanBingkai.jarakTepi),
              epsilon: 0.1,
            ),
          );
          // Celahnya diukur di antara ujung ruas yang membulat.
          final terisi = akhir.ruas.map(panjang).reduce((a, b) => a + b);
          expect(
            (panjang(akhir.garis) - terisi) / 3 - akhir.tebal,
            closeTo(SusunanBingkai.celah, 0.5),
          );
        }
        // Ruas pertama di kanan atas, seperti logonya.
        final diam = SusunanBingkai.dari(
          kapsul: kapsul,
          maskot: maskot,
          maju: 1,
        );
        expect(diam.ruas, hasLength(3));
        expect(
          diam.ruas.first.getBounds().center.dx,
          greaterThan(kapsul.center.dx),
        );
      }
    });

    testWidgets('hanya satu cincin di setiap frame, dan bingkainya mengikuti '
        'tepi kapsul; garis cahaya tepinya mati selama itu; setelah diam '
        'tidak meminta frame', (tester) async {
      await _pasangC10(tester, const PengaturanScreen(), layar: _hpC10);
      kabarC21(tester);
      await tester.pump();
      var berbingkai = 0;
      Future<void> amati(int banyak) async {
        for (var i = 0; i < banyak && keluar.evaluate().isNotEmpty; i++) {
          final susunan = bingkaiC21(tester).susunan;
          final lepas = tester.widget<MaskotSirkel>(keluar).lepas;
          expect(susunan == null, lepas == 0, reason: '$i');
          // Alas maskot yang memudar tidak menutupi bingkainya.
          final letak = tester.widget<CustomMultiChildLayout>(
            find.descendant(
              of: find.byType(SusunanMaskot),
              matching: find.byType(CustomMultiChildLayout),
            ),
          );
          expect((letak.children.last as LayoutId).child, isA<BingkaiMaskot>());
          expect(kacaC21(tester, kabar).garisTepi, lepas == 0, reason: '$i');
          if (susunan != null) berbingkai++;
          if (lepas == 1) {
            expect(
              susunan!.garis.getBounds(),
              rectMoreOrLessEquals(
                tester.getRect(kabar).deflate(SusunanBingkai.jarakTepi),
                epsilon: 0.1,
              ),
              reason: '$i',
            );
          }
          await tester.pump(frame);
        }
      }

      await amati(70);
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(tester.widget<MaskotSirkel>(keluar).lepas, 1);
      await tester.pump(BannerKabar.lamaTampil);
      await amati(40);
      await tester.pumpAndSettle();
      expect(keluar, findsNothing);
      expect(find.byType(BingkaiMaskot), findsNothing);
      expect(berbingkai, greaterThan(30));
      await bongkarC21(tester);
    });

    testWidgets('ditekan: membesar 3%, matanya melirik ke jari, dan waktunya '
        'berhenti; dilepas → tersisa paling sedikit 1,2 detik', (tester) async {
      await _pasangC10(tester, const PengaturanScreen(), layar: _hpC10);
      konfirmasiC21(tester);
      await tester.pump();
      await tester.pump(AppMotion.pulau);
      await tester.pump(const Duration(seconds: 1));
      final diam = tester.getRect(aksi);

      final jari = await tester.startGesture(
        diam.centerRight - const Offset(20, 0),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(aksi).width, closeTo(diam.width * 1.03, 0.1));
      expect(tester.getRect(aksi).top, closeTo(diam.top, 0.01));
      final maskot = tester.widget<MaskotSirkel>(keluar);
      expect(maskot.lirik.dx, greaterThan(0.9));
      expect(maskot.raut, RautMaskot.kaget);
      await tester.pump(AppMotion.pulauAksi * 5);
      expect(aksi, findsOneWidget);

      await jari.up();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(aksi, findsOneWidget);
      expect(tester.widget<MaskotSirkel>(keluar).raut, RautMaskot.senang);
      expect(tester.widget<MaskotSirkel>(keluar).lirik, Offset.zero);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(aksi, findsNothing);
      await bongkarC21(tester);
    });

    testWidgets('diseret: ke samping paling jauh 12 px, ke bawah melar paling '
        'jauh 70 px, tidak pernah keluar layar, lalu kembali; konfirmasi '
        'tidak menjadi kartu', (tester) async {
      await _pasangC10(tester, const PengaturanScreen(), layar: _hpC10);
      konfirmasiC21(tester);
      await tester.pumpAndSettle();
      final diam = tester.getRect(aksi);
      for (final arah in const [
        Offset(400, 0),
        Offset(-400, 0),
        Offset(0, 600),
      ]) {
        final jari = await tester.startGesture(diam.center);
        await jari.moveBy(arah / 2);
        await jari.moveBy(arah / 2);
        await tester.pumpAndSettle();
        final kotak = tester.getRect(aksi);
        expect(kotak.left, greaterThanOrEqualTo(LetakPesan.sisaPantul - 0.01));
        expect(
          kotak.right,
          lessThanOrEqualTo(360 - LetakPesan.sisaPantul + 0.01),
        );
        expect(
          (kotak.center.dx - diam.center.dx).abs(),
          lessThanOrEqualTo(LetakPesan.sampingMaks * 1.04),
          reason: '$arah',
        );
        final melar = kotak.height - diam.height * 1.03;
        if (arah.dy > 0) {
          expect(melar, inInclusiveRange(40, LetakPesan.turunMaks * 1.04));
          expect(kotak.width, lessThan(diam.width * 1.03));
        } else {
          expect(melar, closeTo(0, 0.1));
        }
        expect(tombol, findsNothing);
        await jari.up();
        await tester.pump();
        // Kembali sebelum waktunya habis.
        await tester.pump(const Duration(milliseconds: 1100));
        expect(tester.getRect(aksi).width, closeTo(diam.width, 0.5));
        expect(tester.getRect(aksi).height, closeTo(diam.height, 0.5));
      }
      expect(tester.takeException(), isNull);
      await bongkarC21(tester);
    });

    testWidgets('kabar ditarik ≤ 54 px kembali; lebih jauh → kartu berisi teks '
        'lengkap & satu tombol menurut tujuannya, yang tidak menutup sendiri', (
      tester,
    ) async {
      int tab() =>
          tester.state<MainShellState>(find.byType(MainShell)).indexAktif;
      for (final (jenis, sirkelId, label, tujuan)
          in <(JenisNotifikasi, String?, String, bool Function())>[
            (
              JenisNotifikasi.materi,
              's2',
              NotifikasiStrings.lihatSirkel,
              () => find.byType(DetailSirkelScreen).evaluate().isNotEmpty,
            ),
            (
              JenisNotifikasi.mentor,
              null,
              NotifikasiStrings.bukaProfil,
              () => tab() == MainShell.tabProfil,
            ),
            (
              JenisNotifikasi.lencana,
              null,
              NotifikasiStrings.bukaProfil,
              () => tab() == MainShell.tabProfil,
            ),
            (
              JenisNotifikasi.jadwal,
              null,
              NotifikasiStrings.bukaNotifikasi,
              () => find.byType(NotifikasiScreen).evaluate().isNotEmpty,
            ),
          ]) {
        DummyData.resetUntukTes();
        await _pasangC10(tester, const MainShell(), layar: _hpC10);
        final alasan = '$jenis';
        kabarC21(tester, jenis: jenis, sirkelId: sirkelId);
        await tester.pumpAndSettle();
        final kapsul = tester.getRect(kabar);
        await tarikC21(tester, kabar, LetakPesan.ambangKartu - 6);
        expect(tombol, findsNothing, reason: alasan);
        expect(
          tester.getRect(kabar),
          rectMoreOrLessEquals(kapsul, epsilon: 0.1),
        );

        final wajah = tester.getCenter(keluar).dy;
        await tarikC21(tester, kabar, LetakPesan.ambangKartu + 9);
        expect(tombol, findsOneWidget, reason: alasan);
        expect(
          find.descendant(of: tombol, matching: find.text(label)),
          findsOneWidget,
          reason: alasan,
        );
        expect(tester.getSize(tombol).height, AppSizes.buttonHeight);
        expect(
          find.descendant(
            of: kabar,
            matching: find.text('Teks lengkap kabar uji.', findRichText: true),
          ),
          findsOneWidget,
          reason: alasan,
        );
        final kartu = tester.getRect(kabar);
        expect(kartu.width, closeTo(360 - LetakPesan.sisaLebar, 0.1));
        expect(kartu.top, closeTo(kapsul.top, 0.1));
        // Baris atasnya tetap di tempatnya, dan semuanya di dalam kartu.
        expect(tester.getCenter(keluar).dy, closeTo(wajah, 0.1));
        expect(kartu.contains(tester.getRect(tombol).topLeft), isTrue);
        expect(kartu.contains(tester.getRect(tombol).bottomRight), isTrue);

        await tester.pump(BannerKabar.lamaTampil * 5);
        expect(tombol, findsOneWidget, reason: alasan);
        await tester.tap(tombol);
        await tester.pumpAndSettle();
        expect(kabar, findsNothing, reason: alasan);
        expect(tujuan(), isTrue, reason: alasan);
        expect(tester.takeException(), isNull, reason: alasan);
      }
      await bongkarC21(tester);
    });

    testWidgets('kartu ditutup dengan ketuk di luar (tidak sampai ke halaman) '
        'atau geser ke atas; yang mengantre tampil setelah maskotnya pulang', (
      tester,
    ) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      final materi = tester.getCenter(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(ShellStrings.materi),
        ),
      );
      kabarC21(tester);
      await tester.pumpAndSettle();
      await tarikC21(tester, kabar, 63);
      expect(luar, findsOneWidget);
      await tester.tapAt(materi);
      await tester.pumpAndSettle();
      expect(kabar, findsNothing);
      expect(luar, findsNothing);
      expect(shell.indexAktif, MainShell.tabBeranda);
      await tester.tapAt(materi);
      await tester.pumpAndSettle();
      expect(shell.indexAktif, MainShell.tabMateri);

      kabarC21(tester, inti: 'Kabar satu');
      kabarC21(tester, inti: 'Kabar dua');
      await tester.pumpAndSettle();
      await tarikC21(tester, kabar, 63);
      expect(tombol, findsOneWidget);
      await tester.drag(find.text('Kabar satu'), const Offset(0, -60));
      await tester.pump();
      // Pulang dulu, 1,25× lebih cepat; yang kedua tidak menggantikan isinya.
      await tester.pump(AppMotion.pulauLempar * 0.9);
      expect(find.text('Kabar dua'), findsNothing);
      expect(tester.getSize(kabar).width, lessThan(80));
      await tester.pumpAndSettle();
      expect(find.text('Kabar satu'), findsNothing);
      expect(find.text('Kabar dua'), findsOneWidget);
      expect(tombol, findsNothing);
      await bongkarC21(tester);
    });

    testWidgets('disela saat membuka, menutup, atau menjadi kartu: berangkat '
        'dari bentuk saat itu, tidak pernah melompat', (tester) async {
      Rect? lalu;
      Future<void> amati(int banyak, String alasan) async {
        for (var i = 0; i < banyak; i++) {
          if (kabar.evaluate().isEmpty) {
            lalu = null;
            return;
          }
          final kini = tester.getRect(kabar);
          final lama = lalu;
          if (lama != null) {
            final saat = '$alasan, frame $i: $lama → $kini';
            expect((kini.width - lama.width).abs(), lessThan(60), reason: saat);
            expect(
              (kini.height - lama.height).abs(),
              lessThan(45),
              reason: saat,
            );
            expect(
              (kini.center - lama.center).distance,
              lessThan(80),
              reason: saat,
            );
          }
          lalu = kini;
          await tester.pump(frame);
        }
      }

      await _pasangC10(tester, const PengaturanScreen(), layar: _hpC10);
      final notifikasi = providerDari<NotifikasiProvider>(tester);
      for (final buka in const [2, 9, 16, 22, 30, 45]) {
        for (final tutup in const [2, 9, 16, 22]) {
          final alasan = 'buka $buka frame, tutup $tutup frame';
          lalu = null;
          kabarC21(tester);
          await tester.pump();
          await amati(buka, alasan);
          // Ditahan (dialog gabung) → pulang; dilepas → berbalik arah.
          notifikasi.tahanKabar();
          await tester.pump(frame);
          await amati(tutup, alasan);
          notifikasi.lepasKabar();
          await tester.pump(frame);
          await amati(80, alasan);
          expect(kabar, findsOneWidget, reason: alasan);
          notifikasi.tutupKabar();
          await tester.pumpAndSettle();
          expect(kabar, findsNothing, reason: alasan);
          expect(find.byType(MaskotSirkel), findsOneWidget, reason: alasan);
        }
      }

      for (final mekar in const [3, 10, 25]) {
        lalu = null;
        kabarC21(tester);
        await tester.pumpAndSettle();
        final jari = await tester.startGesture(tester.getCenter(kabar));
        await jari.moveBy(const Offset(0, 63));
        await tester.pump();
        await jari.up();
        await amati(mekar, 'kartu $mekar frame');
        await tester.tapAt(const Offset(180, 700));
        await tester.pump(frame);
        await amati(60, 'kartu $mekar frame, ditutup');
        await tester.pumpAndSettle();
        expect(kabar, findsNothing);
      }
      expect(tester.takeException(), isNull);
      await bongkarC21(tester);
    });

    testWidgets('berganti isi: tidak menutup, bingkainya berputar satu kali, '
        'dan teks lama naik selagi yang baru datang dari bawah', (
      tester,
    ) async {
      await _pasangC10(tester, const PengaturanScreen(), layar: _hpC10);
      kabarC21(tester, inti: 'Kabar satu');
      kabarC21(tester, inti: 'Kabar dua', jenis: JenisNotifikasi.lencana);
      await tester.pumpAndSettle();
      final diam = tester.getCenter(find.text('Kabar satu')).dy;
      expect(tester.widget<MaskotSirkel>(keluar).raut, RautMaskot.kabar);
      await tester.pump(BannerKabar.lamaTampil);
      await tester.pump();
      final gerak = bingkaiC21(tester).gerak;
      var putar = gerak.putar;
      for (var i = 0; i < 40; i++) {
        await tester.pump(frame);
        expect(kabar, findsOneWidget);
        expect(kacaC21(tester, kabar).kekuatan, 1, reason: '$i');
        expect(tester.widget<MaskotSirkel>(keluar).lepas, 1, reason: '$i');
        if (gerak.ganti.isCompleted) break;
        expect(gerak.putar, greaterThanOrEqualTo(putar), reason: '$i');
        putar = gerak.putar;
        if (i == 4) {
          expect(tester.getCenter(find.text('Kabar satu')).dy, lessThan(diam));
          expect(
            tester.getCenter(find.text('Kabar dua')).dy,
            greaterThan(diam),
          );
        }
      }
      expect(putar, inInclusiveRange(math.pi * 1.9, math.pi * 2));
      await tester.pumpAndSettle();
      expect(gerak.putar, 0);
      expect(find.text('Kabar satu'), findsNothing);
      expect(tester.getCenter(find.text('Kabar dua')).dy, closeTo(diam, 0.01));
      expect(tester.widget<MaskotSirkel>(keluar).raut, RautMaskot.senang);
      await bongkarC21(tester);
    });

    testWidgets('mode Kurangi: sentuhannya tetap bekerja, langsung ke keadaan '
        'akhirnya', (tester) async {
      await _pasangC10(
        tester,
        const PengaturanScreen(),
        layar: _hpC10,
        animasiMati: true,
      );
      kabarC21(tester, inti: 'Kabar satu');
      kabarC21(tester, inti: 'Kabar dua');
      await tester.pump();
      final diam = tester.getRect(kabar);
      final jari = await tester.startGesture(diam.center);
      await tester.pump();
      expect(tester.getRect(kabar).width, closeTo(diam.width * 1.03, 0.1));
      await jari.moveBy(const Offset(0, 63));
      await tester.pump();
      expect(tombol, findsOneWidget);
      expect(tester.getRect(kabar).width, closeTo(336, 0.1));
      await jari.up();
      await tester.pump();

      await tester.drag(find.text('Kabar satu'), const Offset(0, -60));
      await tester.pumpAndSettle();
      expect(find.text('Kabar satu'), findsNothing);
      expect(find.text('Kabar dua'), findsOneWidget);
      expect(tester.getRect(kabar), rectMoreOrLessEquals(diam, epsilon: 40));
      expect(tester.hasRunningAnimations, isFalse);
      await bongkarC21(tester);
    });

    testWidgets('pembaca layar: konfirmasi bukan tombol; kabar punya aksi '
        'membuka kartunya; waktunya tidak berjalan selama ia aktif', (
      tester,
    ) async {
      Semantics hidupC21(Finder pesan) => tester.widget<Semantics>(
        find.descendant(
          of: pesan,
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && (w.properties.liveRegion ?? false),
          ),
        ),
      );
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(accessibleNavigation: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _pasangC10(tester, const PengaturanScreen(), layar: _hpC10);
      konfirmasiC21(tester);
      await tester.pumpAndSettle();
      final konfirmasi = hidupC21(aksi).properties;
      expect(konfirmasi.button ?? false, isFalse);
      expect(konfirmasi.onTap, isNull);
      await tester.pump(const Duration(seconds: 30));
      expect(aksi, findsOneWidget);
      konfirmasi.onDismiss!();
      await tester.pumpAndSettle();
      expect(aksi, findsNothing);

      kabarC21(tester);
      await tester.pumpAndSettle();
      final baca = hidupC21(kabar).properties;
      expect(baca.button, isTrue);
      expect(
        baca.label,
        NotifikasiStrings.labelBanner('Teks lengkap kabar uji.'),
      );
      final MapEntry(key: nama, value: buka) =
          baca.customSemanticsActions!.entries.single;
      expect(nama.label, NotifikasiStrings.bacaLengkap);
      buka();
      await tester.pumpAndSettle();
      expect(tombol, findsOneWidget);
      await tester.tapAt(const Offset(180, 700));
      await tester.pumpAndSettle();
      expect(kabar, findsNothing);

      // Dimatikan selagi pesannya tampil: waktunya mulai berjalan.
      kabarC21(tester);
      await tester.pumpAndSettle();
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      await tester.pump();
      await tester.pump(
        BannerKabar.lamaTampil + AppMotion.selisihMaskot(AppMotion.pulau),
      );
      await tester.pumpAndSettle();
      expect(kabar, findsNothing);
      await bongkarC21(tester);
    });
  });

  group('Iterasi 9 (9-C15): jam pasir "Sedang ditinjau"', () {
    final jamPasir = find.byType(IkonJamPasir);

    PelukisJamPasir pelukisC15(WidgetTester tester) =>
        tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: jamPasir,
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as PelukisJamPasir;

    test('satu putaran: habis mengalir, berbalik 180° dengan satu pantulan, '
        'lalu mengalir lagi; awal & akhirnya setengah terisi', () {
      for (final ujung in const [0.0, 1.0]) {
        final (:atas, :sudut) = PelukisJamPasir.keadaan(ujung);
        expect(atas, closeTo(0.5, 1e-9));
        expect(sudut, 0);
      }
      var puncak = 0.0;
      var habis = false;
      var atasLama = 0.5;
      for (var i = 0; i <= 1000; i++) {
        final (:atas, :sudut) = PelukisJamPasir.keadaan(i / 1000);
        expect(atas, inInclusiveRange(-1e-9, 1 + 1e-9), reason: '$i');
        if (sudut != 0) {
          expect(atas, 0, reason: 'berbalik setelah habis ($i)');
          habis = true;
        } else if (atas > atasLama) {
          // Hanya sekali bertambah: setelah berbalik.
          expect(habis, isTrue, reason: '$i');
          habis = false;
        }
        puncak = math.max(puncak, sudut);
        atasLama = atas;
      }
      expect(puncak, inExclusiveRange(math.pi, math.pi * 1.2));
      // Mengalir ±2 detik setiap putaran.
      final alir = AppMotion.jamPasir * (1 - AppMotion.jamPasirBalik);
      expect(alir.inMilliseconds, inInclusiveRange(1800, 2200));
    });

    testWidgets('berjalan selama tampil, juga setelah 20 detik tanpa sentuhan; '
        'diam setengah terisi di test, mode Kurangi, dan label yang diam', (
      tester,
    ) async {
      Future<void> pasangLabel({bool kurangi = false, bool diam = false}) =>
          tester.pumpWidget(
            MaterialApp(
              key: UniqueKey(),
              theme: AppTheme.light(),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(disableAnimations: kurangi),
                child: child!,
              ),
              home: Scaffold(
                body: LabelStatus(JenisStatus.menunggu, diam: diam),
              ),
            ),
          );
      void periksaDiam(String alasan) {
        expect(tester.hasRunningAnimations, isFalse, reason: alasan);
        expect(pelukisC15(tester).putaran, 0, reason: alasan);
      }

      await pasangLabel();
      await tester.pumpAndSettle();
      periksaDiam('test');

      nyalakanGerakDiam();
      await pasangLabel(kurangi: true);
      await tester.pump(const Duration(seconds: 1));
      periksaDiam('Kurangi');
      await pasangLabel(diam: true);
      await tester.pump(const Duration(seconds: 1));
      periksaDiam('label diam');
      expect(find.byType(GerakDiam), findsNothing);

      await pasangLabel();
      await tester.pump();
      final gerak = tester.state<GerakDiamState>(find.byType(GerakDiam));
      expect(gerak.berjalan, isTrue);
      await tester.pump(AppMotion.batasDiam * 2);
      expect(gerak.berjalan, isTrue);
      final sebelum = pelukisC15(tester).putaran;
      await tester.pump(AppMotion.jamPasir * 0.2);
      expect(pelukisC15(tester).putaran, isNot(sebelum));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('dipakai di info singkat (di tengah cincin), label peran '
        'Profil, dan dialog "Pengajuan sedang ditinjau"', (tester) async {
      masukSebagaiKakakTingkat();
      await _pasangC10(
        tester,
        const MainShell(initialIndex: MainShell.tabJelajah),
        layar: _hpC10,
      );
      expect(
        providerDari<AuthProvider>(tester).ajukanMentor(['Kalkulus I']),
        isTrue,
      );
      await tester.pumpAndSettle();
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      final skema = Theme.of(tester.element(find.byType(MainShell)))
          .colorScheme;

      final diInfo = find.descendant(
        of: find.byKey(KapsulInfo.kunciKaca),
        matching: jamPasir,
      );
      expect(diInfo, findsOneWidget);
      expect(tester.widget<IkonJamPasir>(diInfo).warna, skema.onSurface);
      final cincin = tester.getRect(
        find.ancestor(of: diInfo, matching: find.byType(CincinProgres)),
      );
      final ikon = tester.getRect(diInfo);
      expect(ikon.center.dx, closeTo(cincin.center.dx, 0.5));
      expect(ikon.center.dy, closeTo(cincin.center.dy, 0.5));
      expect(ikon.width, lessThan(cincin.width * 0.6));

      bukaBuatSirkel(tester.element(find.byType(JelajahScreen)));
      await tester.pumpAndSettle();
      expect(find.text(BuatSirkelStrings.ditinjauJudul), findsOneWidget);
      expect(
        find.descendant(of: find.byType(AlertDialog), matching: jamPasir),
        findsOneWidget,
      );
      await tester.tap(find.text(BuatSirkelStrings.mengerti));
      await tester.pumpAndSettle();

      shell.pindahTab(MainShell.tabProfil);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(ProfilScreen.kunciLabelPeran),
          matching: jamPasir,
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.hourglass_top), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('disetujui: jam pasir di Profil berganti menjadi centang '
        'terverifikasi dengan pantulan', (tester) async {
      masukSebagaiKakakTingkat();
      await _pasangC10(
        tester,
        const MainShell(initialIndex: MainShell.tabProfil),
        layar: _hpC10,
      );
      providerDari<AuthProvider>(tester).ajukanMentor(['Kalkulus I']);
      await tester.pumpAndSettle();
      final label = find.byKey(ProfilScreen.kunciLabelPeran);
      final jam = find.descendant(of: label, matching: jamPasir);
      final centang = find.descendant(
        of: label,
        matching: find.byIcon(Icons.verified),
      );
      expect(jam, findsOneWidget);
      expect(centang, findsNothing);

      await tester.pump(DummyData.lamaPeninjauanMentor);
      await tester.pump();
      expect(centang, findsOneWidget);
      expect(jam, findsOneWidget, reason: 'masih mengecil');
      double skala() => tester
          .widget<ScaleTransition>(
            find
                .ancestor(of: centang, matching: find.byType(ScaleTransition))
                .first,
          )
          .scale
          .value;
      expect(skala(), lessThan(0.5));
      var puncak = 0.0;
      for (var i = 0; i < 30; i++) {
        await tester.pump(AppMotion.lamaMembal ~/ 25);
        puncak = math.max(puncak, skala());
      }
      expect(puncak, greaterThan(1.05));
      expect(skala(), closeTo(1, 0.001));
      expect(jam, findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });

  group('Iterasi 9 (9-C17): dialog proses di tengah', () {
    testWidgets('"Memeriksa data…": cincin & teks tepat di tengah kartu '
        'selebar isinya, jarak atas = bawah, di 360 & 915, skala 1,0 & 1,3', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final (ukuran, skala, isi) in const [
        (Size(360, 800), 1.0, ProfilStrings.memeriksaData),
        (Size(360, 800), 1.3, ProfilStrings.memeriksaData),
        (Size(915, 412), 1.0, ProfilStrings.memeriksaData),
        (Size(915, 412), 1.3, ProfilStrings.memeriksaData),
        // Isi yang pendek: kartunya berhenti menyempit di lebar minimalnya.
        (Size(360, 800), 1.0, 'Uji'),
      ]) {
        final alasan = '$ukuran, skala $skala, $isi';
        await tester.pumpWidget(const SizedBox.shrink());
        _aturLayarUji(tester, ukuran);
        tester.platformDispatcher.textScaleFactorTestValue = skala;
        await tester.pumpWidget(
          pasangDenganProvider(
            MaterialApp(theme: AppTheme.light(), home: const Scaffold()),
          ),
        );
        await tester.pumpAndSettle();
        tampilkanDialog<void>(
          tester.element(find.byType(Scaffold)),
          barrierDismissible: false,
          builder: (_) => DialogProses(teks: isi),
        );
        // Cincinnya berputar terus: pump secukupnya, bukan pumpAndSettle.
        await tester.pump();
        await tester.pump(AppMotion.dialog);
        await tester.pump(const Duration(milliseconds: 16));

        final kartu = tester.getRect(
          find
              .descendant(
                of: find.byType(DialogProses),
                matching: find.byType(Material),
              )
              .first,
        );
        final cincin = tester.getRect(find.byType(CircularProgressIndicator));
        final teks = tester.getRect(find.text(isi));
        expect(cincin.width, closeTo(40, 0.01), reason: alasan);
        expect(cincin.height, closeTo(40, 0.01), reason: alasan);
        expect(cincin.center.dx, closeTo(kartu.center.dx, 1), reason: alasan);
        expect(teks.center.dx, closeTo(kartu.center.dx, 1), reason: alasan);
        expect(teks.top - cincin.bottom, closeTo(16, 0.5), reason: alasan);
        expect(
          cincin.top - kartu.top,
          closeTo(kartu.bottom - teks.bottom, 1),
          reason: alasan,
        );
        expect(
          kartu.width,
          closeTo(
            math.max(DialogProses.lebarMin, teks.width + AppSizes.xl * 2),
            1,
          ),
          reason: alasan,
        );
        expect(kartu.center.dx, closeTo(ukuran.width / 2, 1), reason: alasan);
        expect(tester.takeException(), isNull, reason: alasan);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });

  group('Iterasi 9 (9-C18): bar mengambang, kapsul judul, jalur status bar, '
      'tetesan tab', () {
    final besar = find.byKey(SliverJudulBesar.kunciJudulBesar);
    final kecil = find.byKey(SliverJudulBesar.kunciJudulKecil);
    final kapsul = find.byKey(KapsulJudul.kunciKaca);
    final tetesan = find.byType(KacaTetesan);

    Future<void> bongkarC18(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    /// Posisi gulir vertikal utama di dalam [layar].
    ScrollPosition gulirC18(WidgetTester tester, Finder layar) => tester
        .stateList<ScrollableState>(
          find.descendant(of: layar, matching: find.byType(Scrollable)),
        )
        .firstWhere(
          (s) => axisDirectionToAxis(s.axisDirection) == Axis.vertical,
        )
        .position;

    /// Satu-satunya jalur di layar yang tampil.
    RenderJalurStatus satuJalurC18(WidgetTester tester) =>
        tester.allRenderObjects.whereType<RenderJalurStatus>().toSet().single;

    /// true bila [judul] ada dan sampai ke pembaca layar.
    bool dibacakanC18(WidgetTester tester, Finder judul) =>
        judul.evaluate().isNotEmpty &&
        !tester
            .widgetList<ExcludeSemantics>(
              find.ancestor(of: judul, matching: find.byType(ExcludeSemantics)),
            )
            .any((e) => e.excluding);

    /// Kuat jalur status bar di layar yang tampil (0 = tidak digambar).
    double jalurC18(WidgetTester tester) => tester.allRenderObjects
        .whereType<RenderJalurStatus>()
        .fold<double>(0, (kuat, jalur) => math.max(kuat, jalur.kuat));

    Finder tabC18(String label) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );

    final pil = find.descendant(
      of: find.ancestor(
        of: find.byType(NavigationBar),
        matching: find.byType(KacaBuram),
      ),
      matching: find.byKey(PilMeleleh.kunciPil),
    );

    int indeksC18(WidgetTester tester) =>
        tester.state<MainShellState>(find.byType(MainShell)).indexAktif;

    List<String> catatGetarC18(WidgetTester tester) {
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

    test('AmbangBar: batas muncul & hilang berbeda, dan sisa yang sama selalu '
        'memberi jawaban yang sama', () {
      final ambang = AmbangBar(muncul: 10, hilang: 20);
      for (final (sisa, tampil) in const [
        (60.0, false),
        (11.0, false),
        (10.0, true),
        (10.0, true),
        (15.0, true),
        (19.9, true),
        (20.0, false),
        (15.0, false),
        (10.5, false),
        (0.0, true),
      ]) {
        expect(ambang.perbarui(sisa), tampil, reason: '$sisa');
        expect(ambang.perbarui(sisa), tampil, reason: '$sisa (diulang)');
        expect(ambang.tampil, tampil);
      }
    });

    testWidgets('kapsul judul tidak berkedip di batasnya, diam setelah gerak '
        'selesai, dan hanya satu judul yang dibacakan', (tester) async {
      await _pasangC10(
        tester,
        const BantuanScreen(),
        layar: (ukuran: const Size(360, 560), aman: _hpC10.aman),
      );
      // Maskot punya geraknya sendiri saat digulir; di sini hanya barnya.
      providerDari<PengaturanProvider>(tester).aturMaskot(false);
      await tester.pumpAndSettle();
      final posisi = gulirC18(tester, find.byType(BantuanScreen));

      void satuJudul(String alasan) => expect(
        [besar, kecil].where((judul) => dibacakanC18(tester, judul)),
        hasLength(1),
        reason: alasan,
      );

      expect(kapsul, findsNothing);
      expect(jalurC18(tester), 0, reason: 'di puncak tanpa jalur');
      satuJudul('puncak');

      // Batas munculnya, dicari per piksel.
      var muncul = 0.0;
      while (kapsul.evaluate().isEmpty && muncul < posisi.maxScrollExtent) {
        muncul++;
        posisi.jumpTo(muncul);
        await tester.pump();
        satuJudul('turun $muncul');
      }
      expect(kapsul, findsOneWidget);
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
      expect(jalurC18(tester), 1);

      // Bergetar di sekitar batas itu: tetap tampil dan tetap diam.
      for (final geser in const [-3.0, 1.0, -5.0, 0.0]) {
        posisi.jumpTo(muncul + geser);
        await tester.pump();
        expect(kapsul, findsOneWidget, reason: '$geser');
        expect(tester.hasRunningAnimations, isFalse, reason: '$geser');
        satuJudul('getar $geser');
      }

      // Kembali: hilangnya lebih jauh ke atas daripada munculnya.
      var hilang = muncul;
      while (kapsul.evaluate().isNotEmpty && hilang > 0) {
        hilang--;
        posisi.jumpTo(hilang);
        await tester.pumpAndSettle();
        satuJudul('naik $hilang');
      }
      expect(muncul - hilang, greaterThan(6));
      posisi.jumpTo(0);
      await tester.pumpAndSettle();
      expect(kapsul, findsNothing);
      expect(jalurC18(tester), 0);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('kapsul judul membal dari tengah (skala melewati 1 sekali); '
        'isinya disusun sekali; mode Kurangi langsung', (tester) async {
      for (final mati in const [false, true]) {
        var disusun = 0;
        Widget layar({required bool tampil}) => MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: mati),
            child: child!,
          ),
          home: Center(
            child: KapsulJudul(
              tampil: tampil,
              child: _HitungSusunC18(
                saat: () => disusun++,
                child: const SizedBox(width: 90, height: 22),
              ),
            ),
          ),
        );
        await tester.pumpWidget(layar(tampil: false));
        await tester.pumpAndSettle();
        expect(kapsul, findsNothing);
        await tester.pumpWidget(layar(tampil: true));
        final lebar = <double>[tester.getRect(kapsul).width];
        for (var i = 0; i < 50; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          lebar.add(tester.getRect(kapsul).width);
        }
        await tester.pumpAndSettle();
        final akhir = tester.getRect(kapsul);
        expect(akhir.width, closeTo(90 + AppSizes.m * 2, 0.01));
        expect(akhir.height, KapsulJudul.tinggi);
        final puncak = lebar.reduce(math.max);
        if (mati) {
          expect(lebar.toSet(), hasLength(1));
        } else {
          expect(lebar.first, lessThan(akhir.width * 0.7));
          expect(puncak, inExclusiveRange(akhir.width, akhir.width * 1.05));
        }
        expect(disusun, 1, reason: 'mode Kurangi: $mati');
        expect(tester.hasRunningAnimations, isFalse);
      }
    });

    testWidgets(
      'kapsul bertempat maskot: 28 di kiri teks, tetap di dalam ruang '
      'sempit di antara tombol',
      (tester) async {
        const maskot = ValueKey('maskot-uji');
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: const Center(
              child: SizedBox(
                width: 140,
                child: KapsulJudul(
                  tampil: true,
                  awalan: SizedBox.expand(key: maskot),
                  child: Text(
                    'Struktur Data dan Algoritma Lanjut',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final tempat = tester.getRect(find.byKey(maskot));
        final kotak = tester.getRect(kapsul);
        expect(tempat.size, const Size.square(KapsulJudul.ukuranAwalan));
        expect(tempat.left - kotak.left, closeTo(6, 0.01));
        expect(kotak.width, lessThanOrEqualTo(140));
      },
    );

    testWidgets(
      '9-C19: kepala ber-bawah sama persis sebelum & sesudah digulir; hanya '
      'judul ringkasnya yang berkaca (9-C29); jalurnya penuh sampai tepi '
      'bawah kepala',
      (tester) async {
        final bawah = find.byKey(SliverJudulBesar.kunciBawah);

        /// Semua widget di bagian yang menempel beserta letak & ukurannya terhadap
        /// bagian itu.
        List<String> susunan() {
          final asal = tester.getTopLeft(bawah);
          // Sepersepuluh piksel, tanpa −0.
          String angka(double a, double b) =>
              '${(a * 10).round()},${(b * 10).round()}';
          String kotaknya(RenderBox kotak) {
            final letak = kotak.localToGlobal(Offset.zero) - asal;
            return '${angka(letak.dx, letak.dy)} '
                '${angka(kotak.size.width, kotak.size.height)}';
          }

          return [
            for (final e
                in find
                    .descendant(
                      of: bawah,
                      matching: find.byWidgetPredicate((_) => true),
                    )
                    .evaluate())
              if (e.renderObject case final RenderBox kotak when kotak.hasSize)
                '${e.widget.runtimeType} ${kotaknya(kotak)}',
          ];
        }

        for (final aman in [_hpC10.aman, EdgeInsets.zero]) {
          for (final layar in const <Widget>[
            JelajahScreen(),
            Scaffold(body: RuangMateriScreen()),
            SirkelSayaScreen(),
            SimpananScreen(),
          ]) {
            DummyData.resetUntukTes();
            for (final id in const ['s1', 's2', 's3', 's4']) {
              DummyData.toggleSimpanSirkel(id);
            }
            await _pasangC10(
              tester,
              layar,
              layar: (ukuran: const Size(360, 560), aman: aman),
            );
            final alasan = '$layar, status bar ${aman.top}';
            final kaca = find.descendant(
              of: find.byType(AppBar),
              matching: find.byType(KacaBuram),
            );
            final awal = susunan();
            expect(awal, isNotEmpty, reason: alasan);
            expect(kaca, findsNothing, reason: alasan);
            expect(satuJalurC18(tester).kuat, 0, reason: alasan);
            expect(dibacakanC18(tester, besar), isTrue, reason: alasan);
            expect(dibacakanC18(tester, kecil), isFalse, reason: alasan);

            await tester.dragFrom(
              const Offset(180, 440),
              const Offset(0, -260),
            );
            await tester.pumpAndSettle();
            expect(susunan(), awal, reason: alasan);
            expect(kaca, findsOneWidget, reason: alasan);
            expect(
              tester.widget<KacaBuram>(kaca).key,
              KapsulJudul.kunciKaca,
              reason: alasan,
            );
            expect(
              tester.getRect(kaca).bottom,
              lessThanOrEqualTo(tester.getRect(bawah).top),
              reason: alasan,
            );
            expect(dibacakanC18(tester, besar), isFalse, reason: alasan);
            expect(dibacakanC18(tester, kecil), isTrue, reason: alasan);
            final jalur = satuJalurC18(tester);
            expect(jalur.kuat, 1, reason: alasan);
            expect(
              jalur.tinggiPenuh,
              closeTo(tester.getRect(find.byType(AppBar)).bottom, 0.01),
              reason: alasan,
            );
            expect(
              jalur.size.height - jalur.tinggiPenuh,
              closeTo(JalurStatus.pudarBar, 0.01),
              reason: alasan,
            );
            expect(tester.takeException(), isNull, reason: alasan);
          }
        }
        await bongkarC18(tester);
      },
    );

    testWidgets('9-C19: isi tab tergulir selagi judul besar terlihat → jalur '
        'sampai di bawah TabBar, dan judulnya di depan jalur itu', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: CustomScrollView(
              slivers: [
                SliverJudulBesar(
                  judul: 'Judul uji',
                  paksaKaca: true,
                  bawah: PreferredSize(
                    preferredSize: Size.fromHeight(48),
                    child: SizedBox(height: 48),
                  ),
                ),
                SliverToBoxAdapter(child: SizedBox(height: 2000)),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(besar, findsOneWidget);
      expect(dibacakanC18(tester, besar), isTrue);
      final jalur = satuJalurC18(tester);
      expect(jalur.kuat, 1);
      expect(
        jalur.tinggiPenuh,
        closeTo(tester.getRect(find.byType(AppBar)).bottom, 0.01),
      );
      // Urutan elemen di dalam Stack = urutan menggambarnya.
      final urutan = [for (final e in tester.allElements) e.widget];
      expect(
        urutan.indexWhere((w) => w is JalurStatus),
        lessThan(
          urutan.indexWhere((w) => w.key == SliverJudulBesar.kunciJudulBesar),
        ),
      );
      await bongkarC18(tester);
    });

    testWidgets(
      'bar aksi sejauh kapsul tab dari tepi layar; jalur di balik bar '
      'juga ada di layar tanpa status bar, kecuali Denah',
      (tester) async {
        await _pasangC10(tester, const MainShell(), layar: _iphoneC10);
        final tab = tester.getRect(
          find.ancestor(
            of: find.byType(NavigationBar),
            matching: find.byType(KacaBuram),
          ),
        );
        await _pasangC10(
          tester,
          const DetailSirkelScreen(sirkelId: 's4'),
          layar: _iphoneC10,
        );
        final aksi = tester.getRect(
          find.descendant(
            of: find.byType(BarAksiBawah),
            matching: find.byType(KacaBuram),
          ),
        );
        expect(aksi.left, tab.left);
        expect(aksi.right, tab.right);
        expect(aksi.bottom, tab.bottom);

        await _pasangC10(
          tester,
          const BantuanScreen(),
          layar: (ukuran: const Size(360, 500), aman: EdgeInsets.zero),
        );
        expect(jalurC18(tester), 0);
        final posisi = gulirC18(tester, find.byType(BantuanScreen));
        posisi.jumpTo(posisi.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(satuJalurC18(tester).kuat, 1);
        expect(satuJalurC18(tester).tinggiPenuh, JalurStatus.penuhBar);

        await _pasangC10(
          tester,
          const DenahScreen(),
          layar: (ukuran: const Size(360, 640), aman: EdgeInsets.zero),
        );
        expect(tester.allRenderObjects.whereType<RenderJalurStatus>(), isEmpty);
        await bongkarC18(tester);
      },
    );

    test('jalur status bar memudar rata di kedua ujungnya', () {
      expect(JalurStatus.kepekatan(0), 1);
      expect(JalurStatus.kepekatan(1), 0);
      for (var i = 1; i <= 24; i++) {
        final langkah =
            JalurStatus.kepekatan((i - 1) / 24) - JalurStatus.kepekatan(i / 24);
        expect(langkah, inInclusiveRange(0, 0.07), reason: '$i');
      }
    });

    testWidgets('jalur penuh sampai tengah tombol lalu memudar tanpa loncatan '
        'sampai 8 px di bawah bar (judul besar, Detail sirkel, Detail materi); '
        'Denah tetap pendek', (tester) async {
      for (final sejauh in const [
        JalurStatus.pudarPendek,
        JalurStatus.pudarBar,
      ]) {
        final irisan = JalurStatus.banyakIrisan(sejauh);
        expect(sejauh / irisan, lessThanOrEqualTo(2), reason: '$sejauh');
        // Dari status bar yang penuh, lapis demi lapis, sampai tidak ada.
        final lapis = [
          1.0,
          for (var i = 0; i < irisan; i++)
            JalurStatus.kepekatan((i + 0.5) / irisan),
          0.0,
        ];
        for (var i = 1; i < lapis.length; i++) {
          expect(
            lapis[i - 1] - lapis[i],
            inInclusiveRange(0, 0.07),
            reason: '$sejauh, lapis $i',
          );
        }
      }

      RenderJalurStatus jalur() => satuJalurC18(tester);
      for (final layar in const <Widget>[
        BantuanScreen(),
        DetailSirkelScreen(sirkelId: 's4'),
        DetailMateriScreen(materiId: 'm1'),
      ]) {
        await _pasangC10(
          tester,
          layar,
          layar: (ukuran: const Size(360, 560), aman: _hpC10.aman),
        );
        expect(jalur().kuat, 0, reason: '$layar di puncak');
        final posisi = gulirC18(tester, find.byType(layar.runtimeType));
        posisi.jumpTo(posisi.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(jalur().kuat, 1, reason: '$layar');
        expect(
          jalur().tinggiPenuh,
          _paddingSistem + kToolbarHeight / 2,
          reason: '$layar',
        );
        expect(
          jalur().size.height,
          _paddingSistem + kToolbarHeight + AppSizes.s,
          reason: '$layar',
        );
      }
      await _pasangC10(tester, const DenahScreen(), layar: _hpC10);
      expect(jalur().size.height, _paddingSistem + JalurStatus.pudarPendek);
      await bongkarC18(tester);
    });

    testWidgets('kaca cair yang tampil bersamaan ≤ 6 di setiap layar setelah '
        'digulir', (tester) async {
      final cair = find.byWidgetPredicate(
        (w) => w is KacaBuram && w.cair && w.kekuatan > 0,
      );
      final materi = DummyData.semuaMateri.firstWhere(
        (m) => m.jumlahBagian >= 3,
      );
      for (final (nama, layar, rute) in <(String, Widget, String?)>[
        ('Beranda', const MainShell(), null),
        ('Jelajah', const MainShell(initialIndex: MainShell.tabJelajah), null),
        ('Materi', const MainShell(initialIndex: MainShell.tabMateri), null),
        ('Profil', const MainShell(initialIndex: MainShell.tabProfil), null),
        ('Detail', const Scaffold(), AppRoutes.detailSirkel),
        ('Pembaca', PembacaMateriScreen(materi: materi), null),
        ('Notifikasi', const NotifikasiScreen(), null),
        ('Sirkel saya', const SirkelSayaScreen(), null),
      ]) {
        DummyData.resetUntukTes();
        DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
        await _pasangC10(
          tester,
          layar,
          layar: (ukuran: const Size(360, 640), aman: _hpC10.aman),
        );
        if (rute != null) {
          tester
              .state<NavigatorState>(find.byType(Navigator).first)
              .pushNamed(rute, arguments: 's1');
          await tester.pumpAndSettle();
        }
        await tester.dragFrom(const Offset(180, 420), const Offset(0, -260));
        await tester.pumpAndSettle();
        expect(
          cair.evaluate().length,
          inInclusiveRange(1, KacaCair.maksBersamaan),
          reason: nama,
        );
        expect(tester.takeException(), isNull, reason: nama);
      }
      await bongkarC18(tester);
    });

    test('KeadaanTetesan: ikon di baliknya 1,15×, tab lain tetap; memanjang → '
        'memipih; warna onPrimaryContainer hanya di atas warnanya', () {
      const diam = KeadaanTetesan(kiri: 1, kanan: 2, bening: 0);
      expect(diam.kepekatan, KeadaanTetesan.pekat);
      expect(diam.skala(1), 1);
      expect(diam.tertutup(1), 1);
      expect(diam.tertutup(0), 0);
      const jarak = EdgeInsets.symmetric(horizontal: 2, vertical: 4);
      expect(
        diam.kotak(const Size(320, 74), 4, jarak),
        const Rect.fromLTRB(82, 4, 158, 70),
      );

      const menetes = KeadaanTetesan(kiri: 1, kanan: 2, bening: 1);
      expect(menetes.kepekatan, closeTo(KeadaanTetesan.tipisSekali, 1e-9));
      expect(menetes.skala(1), closeTo(KeadaanTetesan.skalaIkon, 1e-9));
      expect(menetes.skala(3), 1);
      expect(menetes.tertutup(1), 0);

      const melar = KeadaanTetesan(kiri: 1, kanan: 2.6, bening: 1);
      final kotak = melar.kotak(const Size(320, 74), 4, jarak);
      expect(kotak.height, lessThan(66));
      expect(kotak.height, greaterThanOrEqualTo(66 * 0.86));
      expect(kotak.center.dy, closeTo(37, 1e-9));

      // 9.16d: geseran di tepinya ±7 px, bukan 46 px kaca cair biasa.
      final geser = KacaCair.optik(const Size(90, 66)).geser;
      expect(geser * KacaTetesan.belok, inInclusiveRange(5, 8));
    });

    test('9-C20: onPrimaryContainer ≥ 4,5:1 di atas penanda tab, diam & selama '
        'bergerak, di atas isi warna apa pun; terang & gelap', () {
      double kontras(Color a, Color b) {
        final x = a.computeLuminance() + 0.05;
        final y = b.computeLuminance() + 0.05;
        return x > y ? x / y : y / x;
      }

      const nilai = [0, 128, 255];
      final latar = [
        for (final r in nilai)
          for (final g in nilai)
            for (final b in nilai) Color.fromARGB(255, r, g, b),
      ];
      for (final tema in [AppTheme.light(), AppTheme.dark()]) {
        final s = tema.colorScheme;
        for (final warna in latar) {
          final kapsulnya = Color.alphaBlend(
            // 9-J21: kapsul tab lebih pekat daripada kaca cair lain.
            s.surfaceContainer.withValues(alpha: KacaBuram.alfaNavigasi),
            NadaKaca.untukNavigasi(s.brightness).terapkan(warna),
          );
          for (var i = 0; i <= 10; i++) {
            final keadaan = KeadaanTetesan(kiri: 0, kanan: 1, bening: i / 10);
            final hasil = Color.alphaBlend(
              s.primaryContainer.withValues(alpha: keadaan.kepekatan),
              kapsulnya,
            );
            final teks = Color.lerp(
              s.onSurface,
              s.onPrimaryContainer,
              keadaan.tertutup(0),
            )!;
            expect(
              kontras(teks, hasil),
              greaterThanOrEqualTo(4.5),
              reason: '${s.brightness.name}, $warna, bening ${i / 10}',
            );
          }
        }
      }
    });

    testWidgets('9-C20: kepekatan penanda, ikon, & label berubah mulus (≤ 0,15 '
        'per frame): diketuk, disela, diseret, dan dilepas; garis cahayanya '
        'tetap ada, lalu diam', (tester) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      final garis = find.descendant(
        of: find.byType(TetesanTab),
        matching: find.byType(TepiCahaya),
      );
      const label = [
        ShellStrings.beranda,
        ShellStrings.jelajah,
        ShellStrings.materi,
        ShellStrings.profil,
      ];
      double alfa() =>
          (tester.widget<DecoratedBox>(pil).decoration as ShapeDecoration)
              .color!
              .a;
      List<double> warna() => [
        for (final nama in label)
          ...[tester.widget<Text>(tabC18(nama)).style!.color!]
              .expand((c) => [c.r, c.g, c.b]),
      ];
      var alfaLalu = alfa();
      var warnaLalu = warna();
      var palingTipis = alfaLalu;
      Future<void> frame(String saat, [int banyak = 1]) async {
        for (var i = 0; i < banyak; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(
            (alfa() - alfaLalu).abs(),
            lessThanOrEqualTo(0.15),
            reason: '$saat, frame $i',
          );
          final kini = warna();
          for (final (k, c) in kini.indexed) {
            expect(
              (c - warnaLalu[k]).abs(),
              lessThanOrEqualTo(0.15),
              reason: '$saat, frame $i, kanal $k',
            );
          }
          expect(garis, findsOneWidget, reason: '$saat, frame $i');
          expect(tester.widget<TepiCahaya>(garis).kekuatan, 1);
          alfaLalu = alfa();
          warnaLalu = kini;
          palingTipis = math.min(palingTipis, alfaLalu);
        }
      }

      expect(alfaLalu, closeTo(KeadaanTetesan.pekat, 1e-6));
      await tester.tap(tabC18(ShellStrings.materi));
      await frame('diketuk', 40);
      expect(palingTipis, closeTo(KeadaanTetesan.tipisSekali, 0.01));
      expect(alfa(), closeTo(KeadaanTetesan.pekat, 1e-6));

      // Disela di tengah menipis, lalu di tengah menebal.
      await tester.tap(tabC18(ShellStrings.profil));
      await frame('sebelum disela', 5);
      await tester.tap(tabC18(ShellStrings.beranda));
      await frame('disela saat menipis', 20);
      await tester.tap(tabC18(ShellStrings.jelajah));
      await frame('disela saat menebal', 40);

      final dari = tester.getCenter(tabC18(ShellStrings.jelajah));
      final ke = tester.getCenter(tabC18(ShellStrings.profil));
      final jari = await tester.startGesture(dari);
      for (var i = 1; i <= 30; i++) {
        await jari.moveTo(Offset.lerp(dari, ke, i / 30)!);
        await frame('diseret $i');
      }
      // Jari berhenti: tetap bening, dan tidak meminta frame lagi.
      await frame('ditahan', 10);
      expect(alfa(), closeTo(KeadaanTetesan.tipisSekali, 1e-6));
      await jari.up();
      await frame('dilepas', 40);
      await tester.pumpAndSettle();
      expect(alfa(), closeTo(KeadaanTetesan.pekat, 1e-6));
      expect(indeksC18(tester), MainShell.tabProfil);
      expect(tester.hasRunningAnimations, isFalse);
      await bongkarC18(tester);
    });

    testWidgets('ketuk tab: pil menjadi tetesan di atas ikon, mendarat, lalu '
        'kembali menjadi pil dan diam', (tester) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      double alfaPil() =>
          (tester.widget<DecoratedBox>(pil).decoration as ShapeDecoration)
              .color!
              .a;
      expect(tetesan, findsNothing);
      expect(alfaPil(), closeTo(KeadaanTetesan.pekat, 1e-6));

      await tester.tap(tabC18(ShellStrings.materi));
      await tester.pump();
      // Warnanya paling tipis di antara 35% dan 50% perjalanannya.
      await tester.pump(AppMotion.meleleh * 0.4);
      expect(tetesan, findsOneWidget);
      expect(alfaPil(), closeTo(KeadaanTetesan.tipisSekali, 1e-6));
      expect(
        tester.getRect(tetesan).center.dx,
        closeTo(tester.getRect(pil).center.dx, 0.01),
      );
      // Semantik & tab terpilih tetap milik NavigationBar.
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        MainShell.tabMateri,
      );

      await tester.pumpAndSettle();
      expect(tetesan, findsNothing);
      expect(alfaPil(), closeTo(KeadaanTetesan.pekat, 1e-6));
      expect(
        tester.getCenter(pil).dx,
        closeTo(tester.getCenter(tabC18(ShellStrings.materi)).dx, 1),
      );
      expect(tester.hasRunningAnimations, isFalse);
      await bongkarC18(tester);
    });

    testWidgets(
      'seret: tetesan mengikuti jari, getar sekali per tab; dilepas → '
      'pindah, dibatalkan → kembali',
      (tester) async {
        await _pasangC10(tester, const MainShell(), layar: _hpC10);
        final getar = catatGetarC18(tester);
        final beranda = tester.getCenter(tabC18(ShellStrings.beranda));
        final materi = tester.getCenter(tabC18(ShellStrings.materi));

        Future<TestGesture> seretKeMateri() async {
          final jari = await tester.startGesture(beranda);
          const langkah = 20;
          for (var i = 1; i <= langkah; i++) {
            await jari.moveTo(Offset.lerp(beranda, materi, i / langkah)!);
            await tester.pump(const Duration(milliseconds: 16));
          }
          expect(tetesan, findsOneWidget);
          expect(tester.getCenter(tetesan).dx, closeTo(materi.dx, 2));
          expect(indeksC18(tester), MainShell.tabBeranda);
          return jari;
        }

        // Dibatalkan: tab tidak berpindah.
        await (await seretKeMateri()).cancel();
        await tester.pumpAndSettle();
        expect(indeksC18(tester), MainShell.tabBeranda);
        expect(tetesan, findsNothing);
        expect(tester.getCenter(pil).dx, closeTo(beranda.dx, 1));

        // Dilepas: Jelajah lalu Materi, masing-masing satu getar.
        getar.clear();
        await (await seretKeMateri()).up();
        await tester.pumpAndSettle();
        expect(indeksC18(tester), MainShell.tabMateri);
        expect(getar, hasLength(2));
        expect(tetesan, findsNothing);
        expect(tester.getCenter(pil).dx, closeTo(materi.dx, 1));
        expect(tester.hasRunningAnimations, isFalse);
        await bongkarC18(tester);
      },
    );

    testWidgets('balik arah di tengah jalan: tetesan berangkat dari tempatnya, '
        'tidak melompat', (tester) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      await tester.tap(tabC18(ShellStrings.profil));
      await tester.pump();
      await tester.pump(AppMotion.meleleh ~/ 3);
      final sebelum = tester.getRect(pil);
      await tester.tap(tabC18(ShellStrings.beranda));
      await tester.pump();
      expect(tester.getRect(pil).left, closeTo(sebelum.left, 0.5));
      expect(tester.getRect(pil).right, closeTo(sebelum.right, 0.5));
      await tester.pumpAndSettle();
      expect(indeksC18(tester), MainShell.tabBeranda);
      expect(
        tester.getCenter(pil).dx,
        closeTo(tester.getCenter(tabC18(ShellStrings.beranda)).dx, 1),
      );
      expect(tetesan, findsNothing);
      await bongkarC18(tester);
    });

    testWidgets('mode Kurangi & Kurangi transparansi: solid tanpa lensa; rail: '
        'penanda kaca yang sama tanpa lensa', (tester) async {
      ShapeDecoration hias(Finder pil) =>
          tester.widget<DecoratedBox>(pil).decoration as ShapeDecoration;
      Future<void> tanpaTetesan() async {
        await tester.tap(tabC18(ShellStrings.materi));
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(tetesan, findsNothing);
        }
        await tester.pumpAndSettle();
        expect(indeksC18(tester), MainShell.tabMateri);
        expect(hias(pil).color!.a, 1);
      }

      await _pasangC10(
        tester,
        const MainShell(),
        layar: _hpC10,
        animasiMati: true,
      );
      await tanpaTetesan();

      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      providerDari<PengaturanProvider>(tester).aturKurangiTransparansi(true);
      await tester.pumpAndSettle();
      await tanpaTetesan();

      await _pasangC10(tester, const MainShell(), layar: _iphoneLandscapeC10);
      expect(find.byType(TetesanTab), findsNothing);
      final penandaRail = hias(
        find.descendant(
          of: find.byType(PilTerukur),
          matching: find.byKey(PilMeleleh.kunciPil),
        ),
      );
      expect(penandaRail.color!.a, closeTo(KeadaanTetesan.pekat, 1e-6));
      expect(penandaRail.shape, isA<BentukKaca>());
      await bongkarC18(tester);
    });
  });

  group('Iterasi 9 (9-C22): tombol kembali Android menutup kartu dulu', () {
    final kabar = find.byKey(BannerKabar.kunciKartu);
    final sapaan = find.byKey(BannerKabar.kunciSapaan);
    final luar = find.byKey(BannerKabar.kunciLuar);
    final rumah = find.byWidgetPredicate((w) => w is RumahMaskot && w.tampil);

    Future<void> kembali(WidgetTester tester) async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    /// Kabar baru yang ditarik menjadi kartu.
    Future<void> bukaKartu(WidgetTester tester) async {
      providerDari<NotifikasiProvider>(tester).tambah(
        teks: 'Kabar uji.',
        pesan: const PesanSingkat(inti: 'Kabar uji', tentang: 'Isinya'),
        jenis: JenisNotifikasi.jadwal,
      );
      await tester.pumpAndSettle();
      final jari = await tester.startGesture(tester.getCenter(kabar));
      for (var i = 0; i < 3; i++) {
        await jari.moveBy(const Offset(0, 21));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await jari.up();
      await tester.pumpAndSettle();
      expect(luar, findsOneWidget);
    }

    Future<void> bongkarC22(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    testWidgets('MainShell: kartu kabar & panel ditutup dulu, tabnya tetap; '
        'kembali berikutnya baru ke Beranda', (tester) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      for (final tab in const [MainShell.tabJelajah, MainShell.tabProfil]) {
        shell.pindahTab(tab);
        await tester.pumpAndSettle();
        await bukaKartu(tester);
        await kembali(tester);
        expect(kabar, findsNothing, reason: '$tab');
        expect(luar, findsNothing, reason: '$tab');
        expect(shell.indexAktif, tab);

        await tester.tap(rumah);
        await tester.pumpAndSettle();
        expect(luar, findsOneWidget, reason: '$tab');
        await kembali(tester);
        expect(sapaan, findsNothing, reason: '$tab');
        expect(shell.indexAktif, tab);

        await kembali(tester);
        expect(shell.indexAktif, MainShell.tabBeranda);
      }

      // Di Beranda tombol kembali milik sistem (keluar aplikasi), kecuali
      // selama kartunya terbuka.
      bool ditahan() =>
          ModalRoute.of(tester.element(find.byType(MainShell)))!
              .popDisposition ==
          RoutePopDisposition.doNotPop;
      expect(ditahan(), isFalse);
      await bukaKartu(tester);
      expect(ditahan(), isTrue);
      await kembali(tester);
      expect(luar, findsNothing);
      expect(ditahan(), isFalse);
      expect(shell.indexAktif, MainShell.tabBeranda);
      await bongkarC22(tester);
    });

    testWidgets('Detail (route biasa & RuteZoom): kartunya dulu, baru '
        'halamannya; tarikan zoom ditahan selama kartunya terbuka', (
      tester,
    ) async {
      for (final zoom in const [false, true]) {
        await _pasangC10(
          tester,
          const MainShell(initialIndex: MainShell.tabJelajah),
          layar: _hpC10,
        );
        if (zoom) {
          bukaDetailSirkel(tester.element(find.byType(SirkelCard).first));
        } else {
          tester
              .state<NavigatorState>(find.byType(Navigator).first)
              .pushNamed(AppRoutes.detailSirkel, arguments: 's4');
        }
        await tester.pumpAndSettle();
        final halaman = find.byType(DetailSirkelScreen);
        final rute = ModalRoute.of(tester.element(halaman))!;
        expect(rute is RuteZoom<dynamic>, zoom);
        await bukaKartu(tester);
        expect(rute.popGestureEnabled, isFalse, reason: '$zoom');
        await kembali(tester);
        expect(luar, findsNothing, reason: '$zoom');
        expect(halaman, findsOneWidget, reason: '$zoom');
        await kembali(tester);
        expect(halaman, findsNothing, reason: '$zoom');
        expect(find.byType(MainShell), findsOneWidget, reason: '$zoom');
      }
      await bongkarC22(tester);
    });

    testWidgets('dialog yang terbuka sendiri di atas kartu: tombol kembali '
        'tetap menutup kartunya dulu; kartu ditutup cara lain → normal', (
      tester,
    ) async {
      await _pasangC10(tester, const PengaturanScreen(), layar: _hpC10);
      await bukaKartu(tester);
      showDialog<void>(
        context: tester.element(find.byType(PengaturanScreen)),
        builder: (_) => const AlertDialog(title: Text('uji')),
      );
      await tester.pumpAndSettle();
      await kembali(tester);
      expect(luar, findsNothing);
      expect(find.text('uji'), findsOneWidget);
      await kembali(tester);
      expect(find.text('uji'), findsNothing);

      await bukaKartu(tester);
      await tester.tapAt(const Offset(180, 700));
      await tester.pumpAndSettle();
      expect(KendaliMaskot.bersama.kartuTerbuka, isFalse);
      expect(
        ModalRoute.of(tester.element(find.byType(PengaturanScreen)))!
            .popDisposition,
        isNot(RoutePopDisposition.doNotPop),
      );
      await bongkarC22(tester);
    });
  });

  group('Iterasi 9 (9-C23): Kenalan dengan maskot', () {
    final maskot = find.descendant(
      of: find.byType(KenalanMaskot),
      matching: find.byType(MaskotSirkel),
    );
    Finder diSheet(String teks) => find.descendant(
      of: find.byType(KenalanMaskot),
      matching: find.text(teks),
    );

    Future<void> tutupSheet(WidgetTester tester) async {
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      expect(find.byType(KenalanMaskot), findsNothing);
    }

    Future<void> bongkarC23(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    testWidgets('dibuka dari Bantuan (di bawah Panduan): empat cara, sasaran '
        '≥ 48, lengkap bagi pembaca layar', (tester) async {
      final semantik = tester.ensureSemantics();
      for (final (halaman, diAtasnya) in const [
        (BantuanScreen(), PengaturanStrings.panduanBaru),
      ]) {
        final alasan = '$halaman';
        await _pasangC10(tester, halaman, layar: _hpC10);
        final baris = find.widgetWithText(ListTile, MaskotStrings.kenalan);
        expect(baris, findsOneWidget, reason: alasan);
        expect(
          find.descendant(
            of: baris,
            matching: find.text(MaskotStrings.kenalanSub),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: baris,
            matching: find.byIcon(Icons.chevron_right),
          ),
          findsOneWidget,
        );
        final atas = find.ancestor(
          of: find.text(diAtasnya),
          matching: find.byType(ListTile),
        );
        expect(
          tester.getTopLeft(baris).dy - tester.getBottomLeft(atas).dy,
          inInclusiveRange(0, 24),
          reason: alasan,
        );
        await _ketuk(tester, baris);
        expect(maskot, findsOneWidget, reason: alasan);
        expect(tester.getSize(maskot).width, greaterThan(44));
        for (final cara in CaraMaskot.values) {
          final (judul, kalimat) = cara.teks;
          final tombol = find.ancestor(
            of: diSheet(judul),
            matching: find.byType(ListTile),
          );
          expect(tester.getSize(tombol).height, greaterThanOrEqualTo(48));
          final data = tester.getSemantics(diSheet(judul)).getSemanticsData();
          expect(data.label, contains(judul), reason: alasan);
          expect(data.label, contains(kalimat), reason: alasan);
          expect(tester.widget<ListTile>(tombol).onTap, isNotNull);
        }
        expect(diSheet(MaskotStrings.kenalanPenutup), findsOneWidget);
        expect(tester.takeException(), isNull, reason: alasan);
        await tutupSheet(tester);
      }
      await bongkarC23(tester);
      semantik.dispose();
    });

    testWidgets('setiap baris diperagakan sekali lalu maskotnya kembali diam; '
        'mode Kurangi: rautnya langsung berganti', (tester) async {
      for (final kurangi in const [false, true]) {
        await _pasangC10(
          tester,
          const BantuanScreen(),
          layar: _hpC10,
          animasiMati: kurangi,
        );
        await _ketuk(tester, find.text(MaskotStrings.kenalan));
        MaskotSirkel badan() => tester.widget<MaskotSirkel>(maskot);
        expect(badan().raut, RautMaskot.diam);
        final raut = <RautMaskot>{};
        for (final cara in CaraMaskot.values) {
          final alasan = '$cara, kurangi $kurangi';
          await Scrollable.ensureVisible(tester.element(diSheet(cara.teks.$1)));
          await tester.pumpAndSettle();
          await tester.tap(diSheet(cara.teks.$1));
          await tester.pump();
          raut.add(badan().raut);
          expect(badan().raut, isNot(RautMaskot.diam), reason: alasan);
          expect(badan().lirik, cara.lirik, reason: alasan);
          if (kurangi) {
            final pelukis =
                tester
                        .widget<CustomPaint>(
                          find.descendant(
                            of: maskot,
                            matching: find.byType(CustomPaint),
                          ),
                        )
                        .painter!
                    as PelukisMaskot;
            expect(pelukis.raut, BentukRaut.untuk(cara.raut), reason: alasan);
          }
          await tester.pump(AppMotion.reaksi);
          await tester.pumpAndSettle();
          expect(badan().raut, RautMaskot.diam, reason: alasan);
          expect(badan().lirik, Offset.zero, reason: alasan);
          expect(tester.hasRunningAnimations, isFalse, reason: alasan);
        }
        // Peragaannya bisa dibedakan.
        expect(raut, hasLength(CaraMaskot.values.length));

        // Ditutup di tengah peragaan: tidak ada Timer yang tersisa.
        await tester.tap(diSheet(CaraMaskot.values.last.teks.$1));
        await tester.pump();
        await tutupSheet(tester);
      }
      await bongkarC23(tester);
    });

    testWidgets('maskot dimatikan: barisnya tetap ada, penutupnya memberi '
        'tahu', (tester) async {
      await _pasangC10(tester, const BantuanScreen(), layar: _hpC10);
      providerDari<PengaturanProvider>(tester).aturMaskot(false);
      await tester.pumpAndSettle();
      await _ketuk(tester, find.text(MaskotStrings.kenalan));
      expect(diSheet(MaskotStrings.kenalanMati), findsOneWidget);
      expect(diSheet(MaskotStrings.kenalanPenutup), findsNothing);
      expect(diSheet(MaskotStrings.kenalanKetuk.$1), findsOneWidget);
      await tutupSheet(tester);
      await bongkarC23(tester);
    });
  });

  group('Iterasi 9 (9-C24): menggulir halaman menutup kartu maskot', () {
    final kabar = find.byKey(BannerKabar.kunciKartu);
    final luar = find.byKey(BannerKabar.kunciLuar);
    final rumah = find.byWidgetPredicate((w) => w is RumahMaskot && w.tampil);

    Future<void> bukaKartu(WidgetTester tester) async {
      providerDari<NotifikasiProvider>(tester).tambah(
        teks: 'Kabar uji.',
        pesan: const PesanSingkat(inti: 'Kabar uji', tentang: 'Isinya'),
        jenis: JenisNotifikasi.jadwal,
      );
      await tester.pumpAndSettle();
      final jari = await tester.startGesture(tester.getCenter(kabar));
      for (var i = 0; i < 3; i++) {
        await jari.moveBy(const Offset(0, 21));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await jari.up();
      await tester.pumpAndSettle();
      expect(luar, findsOneWidget);
    }

    Future<void> bongkarC24(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    /// Halaman uji: daftar vertikal (y 200–620), baris yang digulir ke samping
    /// (620–680), dan area yang tidak bisa digulir (680–800). Setiap ketukan &
    /// tekan-lama yang sampai ke isinya memanggil [saatKena].
    Widget halamanC24(
      ScrollController tegak,
      ScrollController datar,
      VoidCallback saatKena,
    ) {
      Widget kotak(int i, {double? lebar}) => KetukMengecil(
        child: InkWell(
          onTap: saatKena,
          onLongPress: saatKena,
          child: SizedBox(width: lebar, height: 80, child: Text('$i')),
        ),
      );
      return Scaffold(
        body: Column(
          children: [
            const SizedBox(
              height: 200,
              child: Align(
                alignment: Alignment.bottomRight,
                child: RumahMaskot(),
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                controller: tegak,
                children: [for (var i = 0; i < 40; i++) kotak(i)],
              ),
            ),
            SizedBox(
              height: 60,
              child: ListView(
                padding: EdgeInsets.zero,
                scrollDirection: Axis.horizontal,
                controller: datar,
                children: [for (var i = 0; i < 40; i++) kotak(i, lebar: 90)],
              ),
            ),
            SizedBox(
              height: 120,
              width: double.infinity,
              child: InkWell(onTap: saatKena, onLongPress: saatKena),
            ),
          ],
        ),
      );
    }

    testWidgets('digeser di luar kartu: di bawah batas ketukan belum apa-apa, '
        'lalu dalam sentuhan yang sama kartunya menutup & halamannya '
        'tergulir (daftar, baris chip, area kosong; jari & trackpad)', (
      tester,
    ) async {
      final tegak = ScrollController();
      final datar = ScrollController();
      addTearDown(tegak.dispose);
      addTearDown(datar.dispose);
      var kena = 0;
      await _pasangC10(
        tester,
        halamanC24(tegak, datar, () => kena++),
        layar: _hpC10,
      );
      for (final jenis in const [
        PointerDeviceKind.touch,
        PointerDeviceKind.trackpad,
      ]) {
        for (final (nama, titik, arah, gulir) in [
          ('daftar', const Offset(180, 500), const Offset(0, -1), tegak),
          ('chip', const Offset(180, 650), const Offset(-1, 0), datar),
          ('kosong', const Offset(180, 740), const Offset(0, -1), null),
        ]) {
          final alasan = '$nama, $jenis';
          await bukaKartu(tester);
          final sebelum = gulir?.offset ?? 0;
          final jari = await tester.startGesture(titik, kind: jenis);
          await jari.moveBy(arah * 10);
          await tester.pump();
          expect(luar, findsOneWidget, reason: alasan);
          expect(gulir?.offset ?? 0, sebelum, reason: alasan);

          await jari.moveBy(arah * 15);
          await tester.pump();
          expect(luar, findsNothing, reason: alasan);
          expect(KendaliMaskot.bersama.kartuTerbuka, isFalse, reason: alasan);
          await jari.moveBy(arah * 60);
          await tester.pump();
          if (gulir != null) {
            expect(gulir.offset - sebelum, greaterThan(40), reason: alasan);
          }
          await jari.up();
          await tester.pumpAndSettle();
          expect(kabar, findsNothing, reason: alasan);
          expect(kena, 0, reason: alasan);
        }
      }
      expect(tester.takeException(), isNull);
      await bongkarC24(tester);
    });

    testWidgets('roda mouse di luar kartu: menutup kartunya & menggulir daftar '
        'sekaligus', (tester) async {
      final tegak = ScrollController();
      final datar = ScrollController();
      addTearDown(tegak.dispose);
      addTearDown(datar.dispose);
      await _pasangC10(tester, halamanC24(tegak, datar, () {}), layar: _hpC10);
      await bukaKartu(tester);
      final roda = TestPointer(1, PointerDeviceKind.mouse)
        ..hover(const Offset(180, 500));
      await tester.sendEventToBinding(roda.scroll(const Offset(0, 120)));
      await tester.pump();
      expect(luar, findsNothing);
      expect(tegak.offset, 120);
      await tester.pumpAndSettle();
      expect(kabar, findsNothing);
      await bongkarC24(tester);
    });

    testWidgets('guliran dari kode & geseran yang dimulai di kartu tidak '
        'menutup kartunya, dan tidak menggulir halamannya', (tester) async {
      final tegak = ScrollController();
      final datar = ScrollController();
      addTearDown(tegak.dispose);
      addTearDown(datar.dispose);
      await _pasangC10(tester, halamanC24(tegak, datar, () {}), layar: _hpC10);
      await bukaKartu(tester);
      tegak.animateTo(300, duration: AppMotion.sedang, curve: AppMotion.kurva);
      await tester.pumpAndSettle();
      expect(tegak.offset, 300);
      expect(luar, findsOneWidget);

      final jari = await tester.startGesture(tester.getCenter(kabar));
      for (final geser in const [Offset(0, 30), Offset(30, 30)]) {
        await jari.moveBy(geser);
        await tester.pump();
      }
      await jari.up();
      await tester.pumpAndSettle();
      expect(tegak.offset, 300);
      expect(luar, findsOneWidget);
      await tester.tapAt(const Offset(180, 740));
      await tester.pumpAndSettle();
      expect(luar, findsNothing);
      await bongkarC24(tester);
    });

    testWidgets('diketuk atau ditekan lama di luar kartu: hanya menutup; kartu '
        'di Jelajah & Beranda dan tab di bar tidak bereaksi', (tester) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      Iterable<KetukMengecilState> tombol() =>
          tester.stateList<KetukMengecilState>(find.byType(KetukMengecil));

      /// Titik di tengah layar yang isinya bisa ditekan.
      Offset titikDi(Type halaman) {
        final isi = find.descendant(
          of: find.byType(halaman),
          matching: find.byType(KetukMengecil),
        );
        final kotak = [
          for (var i = 0; i < isi.evaluate().length; i++)
            tester.getRect(isi.at(i)),
        ];
        for (var y = 420.0; y < 660; y += 10) {
          final titik = Offset(120, y);
          if (kotak.any((k) => k.deflate(4).contains(titik))) return titik;
        }
        fail('$halaman: tidak ada yang bisa ditekan');
      }

      final tab = find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(ShellStrings.materi),
      );
      for (final (nama, index) in const [
        ('Jelajah', MainShell.tabJelajah),
        ('Beranda', MainShell.tabBeranda),
        ('bar tab', MainShell.tabBeranda),
      ]) {
        shell.pindahTab(index);
        await tester.pumpAndSettle();
        final titik = switch (nama) {
          'Jelajah' => titikDi(JelajahScreen),
          'Beranda' => titikDi(BerandaScreen),
          _ => tester.getCenter(tab),
        };
        if (nama != 'bar tab') {
          // Tanpa kartu, yang di titik itu memang mengecil.
          final jari = await tester.startGesture(titik);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 50));
          expect(tombol().any((t) => t.skala < 1), isTrue, reason: nama);
          await jari.cancel();
          await tester.pumpAndSettle();
        }

        for (final lama in const [
          Duration(milliseconds: 50),
          Duration(seconds: 1),
        ]) {
          final alasan = '$nama, $lama';
          await bukaKartu(tester);
          final jari = await tester.startGesture(titik);
          await tester.pump();
          await tester.pump(lama);
          expect(luar, findsOneWidget, reason: alasan);
          expect(tombol().every((t) => t.skala == 1), isTrue, reason: alasan);
          await jari.up();
          await tester.pumpAndSettle();
          expect(luar, findsNothing, reason: alasan);
          expect(kabar, findsNothing, reason: alasan);
          expect(shell.indexAktif, index, reason: alasan);
          expect(navigator.canPop(), isFalse, reason: alasan);
        }
      }
      // Setelah kartunya tertutup, tabnya bisa diketuk seperti biasa.
      await tester.tap(tab);
      await tester.pumpAndSettle();
      expect(shell.indexAktif, MainShell.tabMateri);
      await bongkarC24(tester);
    });

    testWidgets('panel pintasan di Jelajah: digulir → tertutup & daftarnya '
        'tergulir; tidak ada sirkel yang terbuka', (tester) async {
      await _pasangC10(
        tester,
        const MainShell(initialIndex: MainShell.tabJelajah),
        layar: _hpC10,
      );
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      final gulir = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(JelajahScreen),
                  matching: find.byWidgetPredicate(
                    (w) =>
                        w is Scrollable &&
                        w.axisDirection == AxisDirection.down,
                  ),
                )
                .first,
          )
          .position;
      await tester.tap(rumah);
      await tester.pumpAndSettle();
      expect(luar, findsOneWidget);
      final jari = await tester.startGesture(const Offset(180, 600));
      for (var i = 0; i < 6; i++) {
        await jari.moveBy(const Offset(0, -25));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(luar, findsNothing);
      expect(gulir.pixels, greaterThan(80));
      await jari.up();
      await tester.pumpAndSettle();
      expect(find.byKey(BannerKabar.kunciSapaan), findsNothing);
      expect(find.byType(DetailSirkelScreen), findsNothing);
      expect(shell.indexAktif, MainShell.tabJelajah);
      await bongkarC24(tester);
    });
  });

  group('Iterasi 9 (9-C25): kartu sesi Beranda membuka Detail', () {
    final kartu = find.byType(HariIniCard);
    Finder diKartu(Finder f) => find.descendant(of: kartu, matching: f);

    Future<void> bongkarC25(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    /// Kartu sesi [sirkel] dengan penghitung ketukan kartu & tombolnya.
    Future<void> pasangKartuC25(
      WidgetTester tester,
      Sirkel sirkel, {
      required VoidCallback kartuDiketuk,
      required VoidCallback sesiDibuka,
    }) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: {AppRoutes.denah: (_) => const DenahScreen()},
            home: Scaffold(
              body: Center(
                child: HariIniCard(
                  sirkel: sirkel,
                  sesi: sirkel.sesi,
                  label: BerandaStrings.hariIni,
                  sekarang: sirkel.waktuMulai.subtract(const Duration(days: 2)),
                  onBukaSesi: sesiDibuka,
                  onBuka: (_) => kartuDiketuk(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('diketuk di judul, pil waktu, atau ruang kosongnya → Detail '
        'sirkelnya membesar dari kartu; kembali → Beranda', (tester) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      final sirkel = tester.widget<HariIniCard>(kartu).sirkel;
      final kotak = tester.getRect(kartu);
      for (final titik in [
        tester.getCenter(diKartu(find.text(sirkel.judul))),
        // Sudut kiri atas (pil waktu) dan ruang di atas tombolnya.
        kotak.topLeft + const Offset(36, 32),
        kotak.bottomRight - const Offset(8, 60),
      ]) {
        await tester.tapAt(titik);
        await tester.pumpAndSettle();
        final detail = find.byType(DetailSirkelScreen);
        expect(detail, findsOneWidget, reason: '$titik');
        final rute = ModalRoute.of(tester.element(detail));
        expect(rute, isA<RuteZoom<dynamic>>(), reason: '$titik');
        expect(rute?.settings.arguments, sirkel.id, reason: '$titik');
        Navigator.of(tester.element(detail)).pop();
        await tester.pumpAndSettle();
        expect(detail, findsNothing, reason: '$titik');
        expect(kartu, findsOneWidget, reason: '$titik');
        expect(tester.takeException(), isNull, reason: '$titik');
      }
      await bongkarC25(tester);
    });

    testWidgets('tombol di dalamnya tetap ke tujuannya sendiri: Detail sesi '
        '(online) & Lihat denah (offline)', (tester) async {
      var kartuDiketuk = 0;
      var sesiDibuka = 0;
      await pasangKartuC25(
        tester,
        DummyData.cariSirkel('s1')!,
        kartuDiketuk: () => kartuDiketuk++,
        sesiDibuka: () => sesiDibuka++,
      );
      await tester.tap(find.text(SirkelSayaStrings.detailSesi));
      await tester.pumpAndSettle();
      expect((kartuDiketuk, sesiDibuka), (0, 1));
      await tester.tap(find.text('Limit & Turunan'));
      await tester.pumpAndSettle();
      expect((kartuDiketuk, sesiDibuka), (1, 1));

      await tester.pumpWidget(const SizedBox.shrink());
      await pasangKartuC25(
        tester,
        DummyData.cariSirkel('s3')!,
        kartuDiketuk: () => kartuDiketuk++,
        sesiDibuka: () => sesiDibuka++,
      );
      await tester.tap(find.text(SirkelSayaStrings.lihatDenah));
      await tester.pumpAndSettle();
      expect(find.byType(DenahScreen), findsOneWidget);
      expect((kartuDiketuk, sesiDibuka), (1, 1));
    });

    testWidgets('efek tekan: menekan kartunya mengecilkan kartu; menekan '
        'tombolnya hanya mengecilkan tombol', (tester) async {
      await pasangKartuC25(
        tester,
        DummyData.cariSirkel('s1')!,
        kartuDiketuk: () {},
        sesiDibuka: () {},
      );
      final luar = diKartu(find.byType(KetukMengecil)).first;
      double skala() => tester.state<KetukMengecilState>(luar).skala;

      final jari = await tester.startGesture(
        tester.getCenter(find.text('Limit & Turunan')),
      );
      await tester.pump();
      await tester.pump(AppMotion.tekan);
      expect(skala(), lessThan(1));
      await jari.up();
      await tester.pumpAndSettle();
      expect(skala(), closeTo(1, 0.001));

      final jariTombol = await tester.startGesture(
        tester.getCenter(find.text(SirkelSayaStrings.detailSesi)),
      );
      await tester.pump();
      await tester.pump(AppMotion.tekan);
      expect(skala(), 1);
      await jariTombol.up();
      await tester.pumpAndSettle();
    });

    testWidgets('pembaca layar: dua sasaran, kartunya dan tombolnya', (
      tester,
    ) async {
      final semantik = tester.ensureSemantics();
      await pasangKartuC25(
        tester,
        DummyData.cariSirkel('s1')!,
        kartuDiketuk: () {},
        sesiDibuka: () {},
      );
      final simpulKartu = tester.getSemantics(find.text('Limit & Turunan'));
      final simpulTombol = tester.getSemantics(
        find.text(SirkelSayaStrings.detailSesi),
      );
      expect(simpulKartu.id, isNot(simpulTombol.id));
      expect(simpulKartu, isSemantics(isButton: true, hasTapAction: true));
      expect(simpulTombol, isSemantics(isButton: true, hasTapAction: true));
      expect(simpulKartu.label, contains('Limit & Turunan'));
      expect(simpulKartu.label, isNot(contains(SirkelSayaStrings.detailSesi)));
      expect(simpulTombol.label, contains(SirkelSayaStrings.detailSesi));
      semantik.dispose();
    });

    testWidgets('tur langkah 1: ketukan di kartunya memajukan tur, tidak '
        'membuka Detail', (tester) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      final titik = tester.getCenter(kartu);
      mulaiTur(tester.element(find.byType(BerandaScreen)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(TurStrings.mulaiTur));
      await tester.pumpAndSettle();
      await tester.tapAt(titik);
      await tester.pumpAndSettle();
      expect(find.byType(DetailSirkelScreen), findsNothing);
      await bongkarC25(tester);
    });

    testWidgets('kartu penilaian Beranda: diketuk di luar bintangnya → sheet '
        'penilaian yang masih kosong', (tester) async {
      await pasangShell(tester, const Size(360, 800));
      final ajakan = find.byType(AjakanPenilaianCard);
      final teks = find
          .descendant(of: ajakan, matching: find.byType(Text))
          .first;
      await _gulirKeTengahC92(tester, teks);
      await tester.tap(teks);
      await tester.pumpAndSettle();
      final sheet = find.byType(BottomSheet);
      expect(sheet, findsOneWidget);
      expect(
        find.descendant(of: sheet, matching: find.byIcon(Icons.star_rounded)),
        findsNothing,
      );
    });

    testWidgets('kartu penilaian Sirkel saya: diketuk di teksnya → sheet '
        'penilaian, sama dengan tombolnya', (tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const SirkelSayaScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await bukaTabRiwayat(tester);
      final tombol = find.widgetWithText(
        TextButton,
        SirkelSayaStrings.beriNilai,
      );
      final teks = find
          .descendant(
            of: find
                .ancestor(of: tombol, matching: find.byType(KartuKaca))
                .first,
            matching: find.byType(Text),
          )
          .first;
      await _gulirKeTengahC92(tester, teks);
      await tester.tap(teks);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text(SirkelSayaStrings.beriNilaiJudul), findsOneWidget);
    });
  });

  group('Iterasi 9 (9-C27): Pengaturan ringkas', () {
    /// Baris yang membuka sheet beserta nilai yang tertulis di sana.
    String nilaiC27(WidgetTester tester, String judul) {
      final baris = tester.widget<ListTile>(
        find.widgetWithText(ListTile, judul).first,
      );
      return (baris.subtitle! as Text).data!;
    }

    Finder diSheetC27(Finder isi) =>
        find.descendant(of: find.byType(BottomSheet), matching: isi);

    Future<void> tutupC27(WidgetTester tester) async {
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
    }

    testWidgets('halamannya: tiga bagian, tanpa radio & slider, tanpa "Info '
        'singkat" dan "Kenalan"; sakelar sapaan mati bersama maskotnya', (
      tester,
    ) async {
      await _pasangC10(tester, const PengaturanScreen(), layar: _hpC10);
      for (final teks in const [
        PengaturanStrings.tampilan,
        PengaturanStrings.tema,
        PengaturanStrings.gerakDanKaca,
        PengaturanStrings.bagianMaskot,
        PengaturanStrings.maskot,
        PengaturanStrings.sapaanMaskot,
        PengaturanStrings.suara,
        PengaturanStrings.notifikasi,
        PengaturanStrings.pengingatSesi,
      ]) {
        expect(find.text(teks), findsOneWidget, reason: teks);
      }
      expect(find.byType(RadioListTile<ThemeMode>), findsNothing);
      expect(find.byType(RadioListTile<ModeGerak>), findsNothing);
      expect(find.byType(Slider), findsNothing);
      expect(find.byType(SwitchListTile), findsNWidgets(3));
      expect(find.byIcon(Icons.chevron_right), findsNWidgets(3));
      expect(find.text(MaskotStrings.kenalan), findsNothing);
      expect(find.textContaining('Info singkat'), findsNothing);

      SwitchListTile sapaan() => tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, PengaturanStrings.sapaanMaskot),
      );
      expect(sapaan().onChanged, isNotNull);
      await _ketuk(
        tester,
        find.widgetWithText(SwitchListTile, PengaturanStrings.maskot),
      );
      expect(sapaan().onChanged, isNull);
      expect(sapaan().value, isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('9-J22: sakelar Suara bawaan nyala, baris terakhir kartu '
        'Maskot; mematikannya diam, menyalakannya memutar contohnya; tidak '
        'ikut mati bersama maskotnya', (tester) async {
      final suara = nyalakanSuara(tester);
      await _pasangC10(tester, const PengaturanScreen(), layar: _hpC10);
      final pengaturan = providerDari<PengaturanProvider>(tester);
      final baris = find.widgetWithText(
        SwitchListTile,
        PengaturanStrings.suara,
      );
      SwitchListTile sakelar() => tester.widget<SwitchListTile>(baris);
      double atas(String teks) => tester.getTopLeft(find.text(teks)).dy;
      expect(sakelar().value, isTrue);
      expect(
        atas(PengaturanStrings.suara),
        inExclusiveRange(
          atas(PengaturanStrings.sapaanMaskot),
          atas(PengaturanStrings.notifikasi),
        ),
      );

      await _ketuk(tester, baris);
      expect(pengaturan.suara, isFalse);
      Suara.putar(NadaSuara.berhasil);
      expect(suara, isEmpty);

      await _ketuk(tester, baris);
      expect(pengaturan.suara, isTrue);
      expect(ambilSuara(suara), ['buka']);

      await _ketuk(
        tester,
        find.widgetWithText(SwitchListTile, PengaturanStrings.maskot),
      );
      expect(sakelar().value, isTrue);
      expect(sakelar().onChanged, isNotNull);
      expect(suara, isEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('setiap pilihan di sheetnya langsung berlaku tanpa tombol '
        'simpan, dan nilainya tertulis di barisnya', (tester) async {
      await _pasangC10(tester, const PengaturanScreen(), layar: _hpC10);
      final pengaturan = providerDari<PengaturanProvider>(tester);

      await _bukaBarisC27(tester, PengaturanStrings.tema);
      expect(diSheetC27(find.byType(FilledButton)), findsNothing);
      for (final mode in const [
        ThemeMode.dark,
        ThemeMode.system,
        ThemeMode.light,
      ]) {
        await _ketuk(
          tester,
          diSheetC27(find.text(PengaturanStrings.namaTema(mode))),
        );
        expect(pengaturan.modeTema, mode);
        expect(
          nilaiC27(tester, PengaturanStrings.tema),
          PengaturanStrings.namaTema(mode),
        );
      }
      await tutupC27(tester);

      await _bukaBarisC27(tester, PengaturanStrings.gerakDanKaca);
      for (final mode in const [
        ModeGerak.kurangi,
        ModeGerak.ikutiSistem,
        ModeGerak.selaluTampil,
      ]) {
        await _ketuk(
          tester,
          diSheetC27(find.text(PengaturanStrings.namaGerak(mode))),
        );
        expect(pengaturan.modeGerak, mode);
        expect(
          nilaiC27(tester, PengaturanStrings.gerakDanKaca),
          PengaturanStrings.namaGerak(mode),
        );
      }
      await _ketuk(
        tester,
        diSheetC27(
          find.widgetWithText(
            SwitchListTile,
            PengaturanStrings.kurangiTransparansi,
          ),
        ),
      );
      expect(pengaturan.kurangiTransparansi, isTrue);
      expect(
        nilaiC27(tester, PengaturanStrings.gerakDanKaca),
        PengaturanStrings.nilaiGerakDanKaca(
          ModeGerak.selaluTampil,
          kurangiTransparansi: true,
        ),
      );
      await tutupC27(tester);

      await _bukaBarisC27(tester, PengaturanStrings.pengingatSesi);
      tester.widget<Slider>(find.byType(Slider)).onChanged!(30);
      await tester.pumpAndSettle();
      expect(pengaturan.pengingatMenit, 30);
      expect(
        nilaiC27(tester, PengaturanStrings.pengingatSesi),
        PengaturanStrings.menitSebelumnya(30),
      );
      await _ketuk(
        tester,
        find.widgetWithText(SwitchListTile, PengaturanStrings.ingatkanSaya),
      );
      expect(pengaturan.notifikasiAktif, isFalse);
      expect(
        nilaiC27(tester, PengaturanStrings.pengingatSesi),
        PengaturanStrings.mati,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets(
      'halaman & ketiga sheetnya: 360×800 & 915×412, terang & gelap',
      (tester) async {
        for (final layar in const <_LayarC10>[
          _hpC10,
          (
            ukuran: _hpLandscape,
            aman: EdgeInsets.symmetric(vertical: _paddingSistem),
          ),
        ]) {
          for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
            for (final judul in const [
              PengaturanStrings.tema,
              PengaturanStrings.gerakDanKaca,
              PengaturanStrings.pengingatSesi,
            ]) {
              final alasan = '$layar, ${mode.name}, $judul';
              await _pasangC10(
                tester,
                const PengaturanScreen(),
                layar: layar,
                mode: mode,
              );
              await _bukaBarisC27(tester, judul);
              expect(find.byType(BottomSheet), findsOneWidget, reason: alasan);
              await _gulirSampaiUjungC(tester, terakhir: true);
              expect(tester.takeException(), isNull, reason: alasan);
            }
          }
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });

  group('Iterasi 9 (9-C28): maskot tinggal di rail', () {
    final kendali = KendaliMaskot.bersama;
    final rumah = find.byWidgetPredicate((w) => w is RumahMaskot && w.tampil);
    final badan = find.byType(MaskotSirkel);
    final keluar = find.byKey(BannerKabar.kunciMaskot);
    final sapaan = find.byKey(BannerKabar.kunciSapaan);
    final luar = find.byKey(BannerKabar.kunciLuar);
    const satuFrame = Duration(milliseconds: 16);
    const layarTab = <Type>[
      BerandaScreen,
      JelajahScreen,
      RuangMateriScreen,
      ProfilScreen,
    ];

    Future<void> bongkarC28(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    /// Frame demi frame, jadi setiap saat geraknya dilewati satu per satu.
    Future<void> jalan(WidgetTester tester, Duration lama) async {
      for (var t = Duration.zero; t < lama; t += satuFrame) {
        await tester.pump(satuFrame);
      }
    }

    MainShellState shellC28(WidgetTester tester) =>
        tester.state<MainShellState>(find.byType(MainShell));

    void kabarC28(WidgetTester tester) =>
        providerDari<NotifikasiProvider>(tester).tambah(
          teks: 'Kabar uji.',
          pesan: _pesanUji,
          jenis: JenisNotifikasi.jadwal,
        );

    /// Memutar layar menjadi [ukuran]; area amannya tetap di atas & bawah.
    void putar(WidgetTester tester, Size ukuran) =>
        tester.view.physicalSize = ukuran;

    const mendatar = _hpLandscape;
    const potret = Size(412, 915);

    testWidgets('keempat tab, di puncak & di ujung: satu rumah, di rail, tidak '
        'ikut tergulir; 4 layar × terang & gelap', (tester) async {
      await _periksaTabRailC28(tester, skala: 1);
    });

    testWidgets('judul keempat tab mendapat lebarnya kembali: sama dengan saat '
        'maskot dimatikan; susunan rail tidak berubah', (tester) async {
      for (final layar in _layarRumahRailC28) {
        await _pasangC10(tester, const MainShell(), layar: layar);
        final pengaturan = providerDari<PengaturanProvider>(tester);
        final nama = providerDari<AuthProvider>(tester).pengguna!.nama
            .split(' ')
            .first;
        for (var tab = 0; tab < 4; tab++) {
          final alasan = '$layar, tab $tab';
          shellC28(tester).pindahTab(tab);
          await tester.pumpAndSettle();
          final judul = tab == MainShell.tabBeranda
              ? find.text(nama)
              : find.byKey(SliverJudulBesar.kunciJudulBesar);
          final denganMaskot = tester.getRect(judul);
          final ikon = _ikonRailC10(tester);
          final tempat = tester.getRect(_diRailC28(RumahMaskot));

          pengaturan.aturMaskot(false);
          await tester.pumpAndSettle();
          expect(tester.getRect(judul), denganMaskot, reason: alasan);
          expect(_ikonRailC10(tester), ikon, reason: alasan);
          expect(
            find.byType(RumahMaskot, skipOffstage: false),
            findsNothing,
            reason: alasan,
          );
          expect(
            tester.getRect(_diRailC28(LogoSirkel)),
            tempat,
            reason: alasan,
          );

          pengaturan.aturMaskot(true);
          await tester.pumpAndSettle();
          _periksaRumahRailC28(tester, alasan);
        }
      }
      await bongkarC28(tester);
    });

    testWidgets('diketuk → panel milik tab yang tampil, dan ikut berganti saat '
        'pindah tab; Jelajah yang dibuat ulang tetap terhubung', (
      tester,
    ) async {
      await _pasangC10(tester, const MainShell(), layar: _hpLandscapeC28);
      final shell = shellC28(tester);
      Future<void> periksa(String alasan) async {
        await tester.pumpAndSettle();
        final sumber = LingkupPintasan.cari(
          tester.element(
            find
                .descendant(
                  of: find.byType(layarTab[shell.indexAktif]),
                  matching: find.byType(CustomScrollView),
                )
                .first,
          ),
        );
        expect(sumber, isNotNull, reason: alasan);
        expect(
          kendali.rumahAktif!.sumberPintasan,
          same(sumber),
          reason: alasan,
        );
        await tester.tap(rumah);
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: sapaan,
            matching: find.text(sumber!.hitung().kalimat),
          ),
          findsOneWidget,
          reason: alasan,
        );
        if (luar.evaluate().isNotEmpty) {
          await tester.tapAt(const Offset(800, 380));
        }
        await tester.pump(BannerKabar.lamaTampil);
        await tester.pumpAndSettle();
        expect(sapaan, findsNothing, reason: alasan);
      }

      for (var tab = 0; tab < 4; tab++) {
        shell.pindahTab(tab);
        await periksa('tab $tab');
      }
      shell.bukaJelajah(hanyaKrs: true);
      await periksa('Jelajah dibuat ulang');
      await bongkarC28(tester);
    });

    testWidgets(
      'area ketuknya ≥ 48 dan tidak mengambil ketukan menu di atasnya '
      'atau jarak ke tujuan di bawahnya',
      (tester) async {
        await _pasangC10(tester, const MainShell(), layar: _hpLandscapeC28);
        final kotak = tester.getRect(rumah);
        for (final titik in [
          kotak.topCenter - const Offset(0, 7.5),
          kotak.bottomCenter - const Offset(0, 0.5),
          kotak.centerLeft - const Offset(3.5, 0),
          kotak.centerRight + const Offset(3.5, 0),
        ]) {
          await tester.tapAt(titik);
          await tester.pumpAndSettle();
          expect(sapaan, findsOneWidget, reason: '$titik');
          if (luar.evaluate().isNotEmpty) {
            await tester.tapAt(const Offset(800, 380));
          }
          await tester.pump(BannerKabar.lamaTampil);
          await tester.pumpAndSettle();
          expect(sapaan, findsNothing, reason: '$titik');
        }

        await tester.tapAt(kotak.bottomCenter + const Offset(0, 4));
        await tester.pumpAndSettle();
        expect(sapaan, findsNothing);

        final menu = tester.getRect(_diRailC28(IconButton));
        await tester.tapAt(menu.bottomCenter - const Offset(0, 1));
        await tester.pumpAndSettle();
        expect(sapaan, findsNothing);
        expect(find.byType(NavigationDrawer), findsOneWidget);
        await bongkarC28(tester);
      },
    );

    testWidgets(
      'kabar, simpan, dan sapaan otomatis berangkat dari rail & pulang '
      'ke sana, tetap di tengah atas, dengan urutan suara yang sama',
      (tester) async {
        final suara = nyalakanSuara(tester);
        await _pasangC10(tester, const MainShell(), layar: _hpLandscapeC28);
        final asal = tester.getRect(rumah);
        for (final (nama, tampilkan, pesan, lama, membuka)
            in <(String, VoidCallback, Key, Duration, List<String>)>[
              (
                'kabar',
                () => kabarC28(tester),
                BannerKabar.kunciKartu,
                BannerKabar.lamaTampil,
                ['lompat', 'buka', 'kabar'],
              ),
              (
                'simpan',
                () =>
                    PulauAksi.dari(tester.element(rumah))
                        .tampilkan(SirkelStrings.disimpan, hati: true),
                BannerKabar.kunciAksi,
                AppMotion.pulauAksi,
                ['lompat', 'buka'],
              ),
              (
                'sapaan otomatis',
                () => expect(
                  kendali.saatMenyapa!(
                    const PintasanMaskot('Uji sapaan'),
                    kendali.rumahAktif!.sumberPintasan!,
                  ),
                  isTrue,
                ),
                BannerKabar.kunciSapaan,
                AppMotion.sapaan,
                ['lompat', 'buka'],
              ),
            ]) {
          tampilkan();
          await tester.pump();
          final awal = tester.getRect(keluar);
          expect(awal.width, closeTo(40, 0.01), reason: nama);
          expect(
            (awal.center - asal.center).distance,
            lessThan(0.01),
            reason: nama,
          );
          expect(badan, findsOneWidget, reason: nama);
          await jalan(tester, const Duration(seconds: 1));
          expect(ambilSuara(suara), membuka, reason: nama);
          expect(
            tester.getRect(find.byKey(pesan)).center.dx,
            closeTo(mendatar.width / 2, 0.01),
            reason: nama,
          );

          await tester.pump(lama);
          await jalan(tester, const Duration(milliseconds: 560));
          expect(
            (tester.getCenter(keluar) - asal.center).distance,
            lessThan(4),
            reason: nama,
          );
          await tester.pumpAndSettle();
          expect(keluar, findsNothing, reason: nama);
          expect(ambilSuara(suara), ['tutup', 'mendarat'], reason: nama);
          _periksaRumahRailC28(tester, nama);
        }
        await bongkarC28(tester);
      },
    );

    testWidgets(
      'diputar: tepat satu rumah aktif sejak frame pertamanya, juga di '
      'tab yang sudah digulir',
      (tester) async {
        await _pasangC10(tester, const MainShell(), layar: _hpLandscapeC28);
        for (var tab = 0; tab < 4; tab++) {
          shellC28(tester).pindahTab(tab);
          await tester.pumpAndSettle();
          for (final gulir in const [false, true]) {
            if (gulir) await _gulirSampaiUjungC(tester);
            for (final ukuran in const [potret, mendatar]) {
              final alasan = 'tab $tab, digulir $gulir, $ukuran';
              putar(tester, ukuran);
              await tester.pump();
              expect(_aktifC28(tester), hasLength(1), reason: alasan);
              expect(
                kendali.rumahAktif,
                same(_aktifC28(tester).single),
                reason: alasan,
              );
              expect(
                _diRailC28(RumahMaskot),
                ukuran == mendatar ? findsOneWidget : findsNothing,
                reason: alasan,
              );
              await tester.pumpAndSettle();
              expect(_aktifC28(tester), hasLength(1), reason: alasan);
              expect(badan, findsOneWidget, reason: alasan);
              expect(tester.takeException(), isNull, reason: alasan);
            }
            _periksaRumahRailC28(tester, 'tab $tab, digulir $gulir');
          }
        }
        await bongkarC28(tester);
      },
    );

    testWidgets('diputar selagi pesan tampil, atau selagi maskotnya di udara: '
        'pulang ke rumah yang baru', (tester) async {
      final suara = nyalakanSuara(tester);
      for (final (dari, ke) in const [(mendatar, potret), (potret, mendatar)]) {
        for (final diUdara in const [false, true]) {
          final alasan = '$dari → $ke, di udara $diUdara';
          await _pasangC10(
            tester,
            const MainShell(),
            layar: (ukuran: dari, aman: _hpLandscapeC28.aman),
          );
          kabarC28(tester);
          await jalan(tester, const Duration(seconds: 1));
          if (!diUdara) {
            putar(tester, ke);
            await tester.pumpAndSettle();
            expect(keluar, findsOneWidget, reason: alasan);
          }
          await tester.pump(BannerKabar.lamaTampil);
          if (diUdara) {
            // Paruh kedua geraknya: maskotnya melompat pulang.
            await jalan(tester, const Duration(milliseconds: 400));
            putar(tester, ke);
          }
          await tester.pump(satuFrame);
          expect(badan, findsOneWidget, reason: alasan);
          expect(_aktifC28(tester), hasLength(1), reason: alasan);
          await jalan(tester, const Duration(milliseconds: 608));
          expect(keluar, findsNothing, reason: alasan);
          await tester.pumpAndSettle();
          expect(ambilSuara(suara), [
            'lompat',
            'buka',
            'kabar',
            'tutup',
            'mendarat',
          ], reason: alasan);
          expect(badan, findsOneWidget, reason: alasan);
          expect(
            _diRailC28(RumahMaskot),
            ke == mendatar ? findsOneWidget : findsNothing,
            reason: alasan,
          );
          expect(tester.takeException(), isNull, reason: alasan);
        }
      }
      await bongkarC28(tester);
    });

    testWidgets('GerakPesan.alihkanAsal: tujuan yang pindah di udara didekati '
        'tanpa lompatan, dan sampai di akhir geraknya', (tester) async {
      const lama = Rect.fromLTWH(352, 100, 44, 44);
      const baru = Rect.fromLTWH(24, 120, 40, 40);
      final gerak = GerakPesan(tester)..buka(lama, AppMotion.pulau);
      await tester.pump();
      await tester.pump(AppMotion.pulau + satuFrame);
      gerak.tutup(lama, AppMotion.pulauTutup);
      await tester.pump();
      await jalan(tester, const Duration(milliseconds: 400));
      expect(gerak.menutup, isTrue);
      expect(gerak.asal, lama);
      gerak.alihkanAsal(baru);
      expect(gerak.asal, lama);
      var tadi = gerak.asal.left;
      while (gerak.mekar.isAnimating) {
        await tester.pump(satuFrame);
        expect(gerak.asal.left, lessThanOrEqualTo(tadi));
        expect(tadi - gerak.asal.left, lessThan(lama.left / 4));
        tadi = gerak.asal.left;
      }
      expect(gerak.asal, baru);
      gerak.dispose();
    });

    testWidgets('rail terlalu pendek untuk logo (800×300): rumahnya tetap di '
        'judul', (tester) async {
      await _pasangC10(tester, const MainShell(), layar: _hpPendekC10);
      for (var tab = 0; tab < 4; tab++) {
        shellC28(tester).pindahTab(tab);
        await tester.pumpAndSettle();
        expect(_diRailC28(RumahMaskot), findsNothing, reason: '$tab');
        expect(_diRailC28(LogoSirkel), findsNothing, reason: '$tab');
        expect(_aktifC28(tester), hasLength(1), reason: '$tab');
        expect(
          find.descendant(of: find.byType(layarTab[tab]), matching: rumah),
          findsOneWidget,
          reason: '$tab',
        );
        expect(tester.getSize(rumah).width, closeTo(44, 0.01));
      }
      await bongkarC28(tester);
    });

    testWidgets('reaksi: menoleh ke tab yang dituju, dan matanya mengikuti arah '
        'gulir di keempat tab', (tester) async {
      nyalakanReaksi();
      await _pasangC10(tester, const MainShell(), layar: _hpLandscapeC28);
      Future<void> duaFrame() async {
        await tester.pump();
        await tester.pump();
      }

      /// Sampai reaksinya selesai, tetapi sebelum maskotnya tertidur (12 detik
      /// sejak sentuhan terakhir).
      Future<void> tenang() async {
        await tester.pump(AppMotion.reaksi);
        await tester.pumpAndSettle();
      }

      for (final tab in const [1, 2, 3, 0]) {
        shellC28(tester).pindahTab(tab);
        await duaFrame();
        // Lurus ke bawah: ikonnya tepat di bawah maskotnya.
        expect(kendali.tampilan.value.lirik.dy, greaterThan(0.99));
        await tenang();
        await tester.dragFrom(const Offset(600, 300), const Offset(0, -120));
        await duaFrame();
        expect(
          kendali.tampilan.value.lirik,
          const Offset(0, 1),
          reason: 'tab $tab',
        );
        // Di daftar kartu ia sempat bingung dulu setelah diam 3 detik.
        await tester.pump(AppMotion.jedaBingung);
        await tenang();
      }
      await bongkarC28(tester);
    });

    testWidgets(
      'pembaca layar: satu tombol maskot berlabel sama, setelah tombol '
      'menu dan sebelum tujuan pertama',
      (tester) async {
        final semantik = tester.ensureSemantics();
        await _pasangC10(tester, const MainShell(), layar: _hpLandscapeC28);
        expect(find.bySemanticsLabel(NotifikasiStrings.maskot), findsOneWidget);
        final urutan = [
          for (final simpul
              in tester.semantics.simulatedAccessibilityTraversal())
            '${simpul.getSemanticsData().label}\n'
                '${simpul.getSemanticsData().tooltip}',
        ];
        int letak(String teks) => urutan.indexWhere((s) => s.contains(teks));
        final maskot = letak(NotifikasiStrings.maskot);
        expect(letak(ShellStrings.menu), greaterThanOrEqualTo(0));
        expect(maskot, greaterThan(letak(ShellStrings.menu)));
        expect(maskot, lessThan(letak(ShellStrings.jelajah)));
        await bongkarC28(tester);
        semantik.dispose();
      },
    );
  });

  group('Iterasi 9 (9-C30): ketuk tab yang aktif → ke paling atas', () {
    final kapsul = find.byKey(KapsulJudul.kunciKaca);
    const sekali = ['HapticFeedbackType.selectionClick'];
    const layarTab = <Type>[
      BerandaScreen,
      JelajahScreen,
      RuangMateriScreen,
      ProfilScreen,
    ];
    const ikonTab = [
      Icons.home,
      Icons.explore,
      Icons.menu_book,
      Icons.person,
      Icons.home_outlined,
      Icons.explore_outlined,
      Icons.menu_book_outlined,
      Icons.person_outline,
    ];

    MainShellState shellC30(WidgetTester tester) =>
        tester.state<MainShellState>(find.byType(MainShell));

    /// Mengetuk tujuan ke-[tab] di bar bawah atau rail.
    Future<void> ketukC30(WidgetTester tester, int tab) async {
      final aktif = shellC30(tester).indexAktif == tab;
      await tester.tapAt(
        tester.getCenter(
          find
              .descendant(
                of: find.byWidgetPredicate(
                  (w) => w is NavigationBar || w is NavigationRail,
                ),
                matching: find.byIcon(ikonTab[aktif ? tab : tab + 4]),
              )
              .first,
        ),
      );
    }

    ScrollPosition posisiC30(WidgetTester tester, int tab) => tester
        .stateList<ScrollableState>(
          find.descendant(
            of: find.byType(layarTab[tab]),
            matching: find.byType(Scrollable),
          ),
        )
        .firstWhere(
          (s) => axisDirectionToAxis(s.axisDirection) == Axis.vertical,
        )
        .position;

    /// Membuka [tab] dan menggulirnya sampai ujung.
    Future<ScrollPosition> keUjungC30(WidgetTester tester, int tab) async {
      shellC30(tester).pindahTab(tab);
      await tester.pumpAndSettle();
      final posisi = posisiC30(tester, tab);
      posisi.jumpTo(posisi.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(posisi.pixels, greaterThan(0), reason: 'tab $tab');
      return posisi;
    }

    List<String> catatGetarC30(WidgetTester tester) {
      final log = <String>[];
      final pengirim = tester.binding.defaultBinaryMessenger;
      pengirim.setMockMethodCallHandler(SystemChannels.platform, (
        panggilan,
      ) async {
        if (panggilan.method == 'HapticFeedback.vibrate') {
          log.add('${panggilan.arguments}');
        }
        return null;
      });
      addTearDown(
        () => pengirim.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      return log;
    }

    Future<void> bongkarC30(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    testWidgets('keempat tab di bar & rail: dari jauh lewat dua tinggi layar, '
        'sampai dalam 520 ms, bergetar sekali; di puncak diam', (tester) async {
      final getar = catatGetarC30(tester);
      for (final layar in const [_hpC10, _hpLandscapeC28]) {
        await _pasangC10(tester, const MainShell(), layar: layar);
        for (var tab = 0; tab < layarTab.length; tab++) {
          final alasan = '$layar, tab $tab';
          final posisi = await keUjungC30(tester, tab);
          getar.clear();
          await ketukC30(tester, tab);
          await tester.pump();
          expect(
            posisi.pixels,
            lessThanOrEqualTo(posisi.viewportDimension * 2 + 0.01),
            reason: alasan,
          );
          expect(posisi.pixels, greaterThan(0), reason: alasan);
          await tester.pump(AppMotion.keAtas);
          await tester.pump();
          expect(posisi.pixels, closeTo(0, 0.01), reason: alasan);
          await tester.pumpAndSettle();
          expect(kapsul, findsNothing, reason: alasan);
          expect(shellC30(tester).indexAktif, tab, reason: alasan);
          expect(getar, sekali, reason: alasan);

          await ketukC30(tester, tab);
          await tester.pumpAndSettle();
          expect(posisi.pixels, closeTo(0, 0.01), reason: alasan);
          expect(getar, sekali, reason: '$alasan, di puncak');
        }
      }
      await bongkarC30(tester);
    });

    testWidgets('disentuh selagi menggulir → berhenti di sana, dan tidak '
        'membuka kartu di bawah jarinya', (tester) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      final posisi = await keUjungC30(tester, MainShell.tabJelajah);
      await ketukC30(tester, MainShell.tabJelajah);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      final jari = await tester.startGesture(const Offset(180, 420));
      await tester.pump();
      final berhenti = posisi.pixels;
      expect(berhenti, greaterThan(0));
      await tester.pump(AppMotion.keAtas);
      expect(posisi.pixels, closeTo(berhenti, 0.01));
      await jari.up();
      await tester.pumpAndSettle();
      expect(posisi.pixels, closeTo(berhenti, 1));
      expect(find.byType(DetailSirkelScreen), findsNothing);
      await bongkarC30(tester);
    });

    testWidgets('saringan tetap; bar bawah kembali penuh; tab lain dibuka di '
        'posisi terakhirnya; menyeret penanda lalu kembali tidak menggulir', (
      tester,
    ) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      const jelajah = MainShell.tabJelajah;
      final shell = shellC30(tester)..bukaJelajah(hanyaKrs: true);
      await tester.pumpAndSettle();
      bool krs() => tester
          .widget<FilterChip>(
            find.widgetWithText(FilterChip, JelajahStrings.chipKrs),
          )
          .selected;
      double tinggiBar() => tester.getSize(find.byType(NavigationBar)).height;
      expect(krs(), isTrue);
      final penuh = tinggiBar();
      await tester.dragFrom(const Offset(180, 560), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tinggiBar(), lessThan(penuh));
      final posisi = posisiC30(tester, jelajah);
      final lama = posisi.pixels;
      expect(lama, greaterThan(0));

      await ketukC30(tester, MainShell.tabMateri);
      await tester.pumpAndSettle();
      expect(shell.indexAktif, MainShell.tabMateri);
      await ketukC30(tester, jelajah);
      await tester.pumpAndSettle();
      expect(shell.indexAktif, jelajah);
      expect(posisi.pixels, lama);

      final jari = await tester.startGesture(
        tester.getCenter(
          find
              .descendant(
                of: find.byType(NavigationBar),
                matching: find.byIcon(Icons.explore),
              )
              .first,
        ),
      );
      for (final geser in const [30.0, 60.0, -60.0, -30.0]) {
        await jari.moveBy(Offset(geser, 0));
        await tester.pump();
      }
      await jari.up();
      await tester.pumpAndSettle();
      expect(shell.indexAktif, jelajah);
      expect(posisi.pixels, lama);

      await ketukC30(tester, jelajah);
      await tester.pumpAndSettle();
      expect(posisi.pixels, closeTo(0, 0.01));
      expect(krs(), isTrue);
      expect(tinggiBar(), penuh);
      await bongkarC30(tester);
    });

    testWidgets('panel maskot yang terbuka ikut menutup, lewat tindakan yang '
        'sama dengan pembaca layar', (tester) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      final posisi = await keUjungC30(tester, MainShell.tabJelajah);
      await tester.tap(
        find.byWidgetPredicate((w) => w is RumahMaskot && w.tampil),
      );
      await tester.pumpAndSettle();
      final kendali = KendaliMaskot.bersama;
      expect(kendali.kartuTerbuka, isTrue);
      tester
          .widget<NavigationBar>(find.byType(NavigationBar))
          .onDestinationSelected!(MainShell.tabJelajah);
      await tester.pump();
      expect(kendali.kartuTerbuka, isFalse);
      await tester.pumpAndSettle();
      expect(posisi.pixels, closeTo(0, 0.01));
      expect(find.byKey(BannerKabar.kunciSapaan), findsNothing);
      expect(find.byType(MaskotSirkel), findsOneWidget);
      expect(kapsul, findsNothing);
      await bongkarC30(tester);
    });

    testWidgets('animasi mati → langsung di puncak, tetap bergetar sekali', (
      tester,
    ) async {
      final getar = catatGetarC30(tester);
      await _pasangC10(
        tester,
        const MainShell(),
        layar: _hpC10,
        animasiMati: true,
      );
      final posisi = await keUjungC30(tester, MainShell.tabMateri);
      getar.clear();
      await ketukC30(tester, MainShell.tabMateri);
      expect(posisi.pixels, 0);
      await tester.pumpAndSettle();
      expect(posisi.pixels, 0);
      expect(getar, sekali);
      await bongkarC30(tester);
    });
  });

  group('Iterasi 9 (9-C31): kartu Mata kuliahmu sampai tepi layar', () {
    final deretan = find.byKey(BerandaScreen.kunciMataKuliah);
    final kartu = find.descendant(
      of: deretan,
      matching: find.byType(KartuKaca),
    );

    testWidgets('kartu pertama sejajar judulnya; deretannya sampai ke kedua '
        'tepi (di samping rail); kartu terakhir bisa digulir penuh & diketuk', (
      tester,
    ) async {
      for (final layar in const <_LayarC10>[
        _hpC10,
        _hpLandscapeC28,
        (ukuran: Size(1280, 800), aman: EdgeInsets.zero),
      ]) {
        final alasan = '$layar';
        await _pasangC10(tester, const MainShell(), layar: layar);
        await Scrollable.ensureVisible(tester.element(deretan), alignment: 0.5);
        await tester.pumpAndSettle();
        final isi = tester.getRect(
          find.descendant(
            of: find.byType(BerandaScreen),
            matching: find.byType(CustomScrollView),
          ),
        );
        final judul = tester.getRect(find.text(BerandaStrings.mataKuliahmu));
        final tepi = tester.getRect(deretan);
        final rail = find.byType(NavigationRail);
        if (rail.evaluate().isNotEmpty) {
          expect(isi.left, greaterThanOrEqualTo(tester.getRect(rail).right));
        }
        expect(judul.left - isi.left, closeTo(20, 0.01), reason: alasan);
        expect(tepi.left, closeTo(isi.left, 0.01), reason: alasan);
        // Dua kolom: deretannya berhenti di jarak antarkolomnya.
        final kanan = isi.width >= 840
            ? isi.left + (isi.width - 40 - AppSizes.xl) / 2 + 40
            : isi.right;
        expect(tepi.right, closeTo(kanan, 0.01), reason: alasan);
        final pertama = tester.getRect(kartu.first);
        expect(pertama.left, closeTo(judul.left, 0.01), reason: alasan);
        expect(pertama.width, closeTo(188, 0.01), reason: alasan);
        expect(pertama.height, closeTo(tepi.height - 8, 0.01), reason: alasan);

        final posisi = tester
            .state<ScrollableState>(
              find.descendant(of: deretan, matching: find.byType(Scrollable)),
            )
            .position;
        expect(posisi.maxScrollExtent, greaterThan(0), reason: alasan);
        posisi.jumpTo(posisi.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: kartu.last,
            matching: find.text(DummyData.mataKuliahKrs.last),
          ),
          findsOneWidget,
          reason: alasan,
        );
        expect(
          tepi.right - tester.getRect(kartu.last).right,
          closeTo(20, 0.01),
          reason: alasan,
        );
        await tester.tap(kartu.last);
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsOneWidget, reason: alasan);
        expect(tester.takeException(), isNull, reason: alasan);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('hanya dipotong di kiri & kanan: bayangan di atas & bawah '
        'kartunya utuh; yang disorot tur tetap selebar isi halaman', (
      tester,
    ) async {
      await _pasangC10(tester, const MainShell(), layar: _hpC10);
      final potongan = tester
          .widget<ClipRect>(
            find.ancestor(of: deretan, matching: find.byType(ClipRect)).first,
          )
          .clipper!
          .getClip(const Size(360, 160));
      expect((potongan.left, potongan.right), (0, 360));
      final jangkauan = RagamBayangan.kartu.jangkauan;
      expect(potongan.top, lessThanOrEqualTo(-jangkauan));
      expect(potongan.bottom, greaterThanOrEqualTo(160 + jangkauan));
      final sorotan = tester.getRect(
        find.byKey(TurKunci.berandaMataKuliah, skipOffstage: false),
      );
      expect((sorotan.left, sorotan.right), (20, 340));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });

  // 9-C4 (A1): grup font besar PALING AKHIR file, karena font aplikasi yang
  // dimuat berlaku untuk test sesudahnya dalam isolate yang sama.
  group('Iterasi 9 (9-C4): font besar', () {
    /// Materi pertama yang punya minimal 3 bagian (kartu Lanjut baca).
    Materi materiPanjangC94() =>
        DummyData.semuaMateri.firstWhere((m) => m.jumlahBagian >= 3);

    /// Raka (mentor s1) membatalkan s1, lalu Nadia aktif lagi.
    void rakaBatalkanS1C94() {
      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      expect(DummyData.batalkanSirkel('s1'), HasilBatal.berhasil);
      DummyData.aktifkanAkunUntukTes(AkunData.nadia.email);
    }

    testWidgets('Beranda Nadia: sorotan sesi, ringkasan minggu ini, bento, '
        'ajakan penilaian, Lanjut baca, Mata kuliahmu, rekomendasi', (
      tester,
    ) async {
      await _ujiFontBesarC(
        tester,
        'Beranda Nadia',
        () => const MainShell(),
        sebelum: () => DummyData.catatBagianMateri(materiPanjangC94().id, 1),
        siapkan: (tester) async {
          expect(find.byType(AjakanPenilaianCard), findsOneWidget);
          expect(find.byType(LanjutBacaCard), findsOneWidget);
          await _gulirSampaiUjungC(tester);
        },
      );
    });

    // 9-C25: skala 1,3 hanya bermakna dengan font aplikasi.
    testWidgets('Beranda dengan kartu sesinya: 360×800 & 915×412, skala 1,0 & '
        '1,3, terang & gelap', (tester) async {
      await _muatFontAplikasiC(tester);
      final kartu = find.byType(HariIniCard);
      for (final ukuran in const [Size(360, 800), _hpLandscape]) {
        for (final skala in const [1.0, 1.3]) {
          for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
            await _pasangC10(
              tester,
              const MainShell(),
              layar: (
                ukuran: ukuran,
                aman: const EdgeInsets.symmetric(vertical: _paddingSistem),
              ),
              skala: skala,
              mode: mode,
            );
            final alasan = '$ukuran, $skala, $mode';
            expect(kartu, findsOneWidget, reason: alasan);
            await tester.tap(
              find.descendant(of: kartu, matching: find.byType(TombolAksiSesi)),
              warnIfMissed: false,
            );
            await tester.pumpAndSettle();
            expect(find.byType(DetailSirkelScreen), findsNothing);
            expect(tester.takeException(), isNull, reason: alasan);
          }
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    // 9-C5 (V3): teks penting Beranda utuh di huruf besar.
    testWidgets('Beranda: nama mata kuliah, ringkasan, dan label ubin tidak '
        'terpotong', (tester) async {
      await _ujiFontBesarC(
        tester,
        'Beranda tidak terpotong',
        () => const MainShell(),
        siapkan: (tester) async {
          bool terpotong(Finder teks) =>
              tester.renderObject<RenderParagraph>(teks).didExceedMaxLines;
          for (final label in [
            BerandaStrings.materiTuntas,
            BerandaStrings.lencanaBerikutnya,
          ]) {
            expect(terpotong(find.text(label)), isFalse, reason: label);
          }
          // Item yang terbangun di carousel (lazy), semuanya selebar penuh.
          final carousel = find.byKey(BerandaScreen.kunciMataKuliah);
          var diperiksa = 0;
          for (final mk in DummyData.mataKuliahKrs) {
            final nama = find.descendant(of: carousel, matching: find.text(mk));
            if (nama.evaluate().isEmpty) continue;
            diperiksa++;
            expect(terpotong(nama), isFalse, reason: mk);
            final kartu = find
                .ancestor(of: nama, matching: find.byType(Column))
                .first;
            for (final teks in [
              BerandaStrings.jumlahSirkel(jumlahSirkelMk(mk)),
              BerandaStrings.jumlahMateri(jumlahMateriMk(mk)),
            ]) {
              final ringkasan = find.descendant(
                of: kartu,
                matching: find.text(teks),
              );
              if (ringkasan.evaluate().isEmpty) continue;
              expect(terpotong(ringkasan), isFalse, reason: '$mk: $teks');
            }
          }
          expect(diperiksa, greaterThan(0));
        },
      );
    });

    testWidgets('Beranda akun baru: kartu ajakan', (tester) async {
      await _ujiFontBesarC(
        tester,
        'Beranda akun baru',
        () => const MainShell(),
        sebelum: daftarAkunTi2024,
        siapkan: (tester) async {
          expect(find.byType(AjakanSesiCard), findsOneWidget);
          await _gulirSampaiUjungC(tester);
        },
      );
    });

    testWidgets('Sirkel saya: Jadwal, Diikuti, Riwayat (dengan sirkel '
        'dibatalkan)', (tester) async {
      await _ujiFontBesarC(
        tester,
        'Sirkel saya Jadwal',
        () => const SirkelSayaScreen(),
        siapkan: _gulirSampaiUjungC,
      );
      await _ujiFontBesarC(
        tester,
        'Sirkel saya Diikuti',
        () => const SirkelSayaScreen(),
        siapkan: (tester) async {
          await tester.tap(find.textContaining('Diikuti ('));
          await tester.pumpAndSettle();
          await _gulirSampaiUjungC(tester);
        },
      );
      await _ujiFontBesarC(
        tester,
        'Sirkel saya Riwayat',
        () => const SirkelSayaScreen(),
        sebelum: rakaBatalkanS1C94,
        siapkan: (tester) async {
          await bukaTabRiwayat(tester);
          // Diperiksa sebelum digulir (item list dibangun lazy).
          expect(labelStatus(SirkelStrings.dibatalkan), findsWidgets);
          await _gulirSampaiUjungC(tester);
        },
      );
    });

    testWidgets('sheet sesi (online & offline) dan sheet penilaian', (
      tester,
    ) async {
      for (final id in ['s1', 's3']) {
        await _ujiFontBesarC(
          tester,
          'Sheet sesi $id',
          () => const Scaffold(),
          siapkan: (tester) async {
            await _bukaSheetSesi(tester, id);
            await _gulirSampaiUjungC(tester, terakhir: true);
          },
        );
      }
      await _ujiFontBesarC(
        tester,
        'Sheet penilaian',
        () => const SirkelSayaScreen(),
        siapkan: (tester) async {
          await bukaTabRiwayat(tester);
          await _ketuk(tester, find.text(SirkelSayaStrings.beriNilai).first);
          expect(find.byType(BottomSheet), findsOneWidget);
          await _gulirSampaiUjungC(tester, terakhir: true);
        },
      );
    });

    testWidgets('Notifikasi & Drawer', (tester) async {
      await _ujiFontBesarC(
        tester,
        'Notifikasi',
        () => const NotifikasiScreen(),
        siapkan: _gulirSampaiUjungC,
      );
      await _ujiFontBesarC(
        tester,
        'Drawer',
        () => const MainShell(),
        siapkan: (tester) async {
          await tester.tap(find.byTooltip(ShellStrings.menu).first);
          await tester.pumpAndSettle();
          expect(find.byType(NavigationDrawer), findsOneWidget);
          await _gulirSampaiUjungC(tester, terakhir: true);
        },
      );
    });

    testWidgets('Pengaturan, Panduan (5 langkah), Bantuan', (tester) async {
      await _ujiFontBesarC(
        tester,
        'Pengaturan',
        () => const PengaturanScreen(),
        siapkan: _gulirSampaiUjungC,
      );
      // 9-C27: dan ketiga sheetnya.
      for (final judul in const [
        PengaturanStrings.tema,
        PengaturanStrings.gerakDanKaca,
        PengaturanStrings.pengingatSesi,
      ]) {
        await _ujiFontBesarC(
          tester,
          'Pengaturan · $judul',
          () => const PengaturanScreen(),
          siapkan: (tester) async {
            await _bukaBarisC27(tester, judul);
            await _gulirSampaiUjungC(tester, terakhir: true);
          },
        );
      }
      await _ujiFontBesarC(
        tester,
        'Panduan',
        () => const PanduanScreen(),
        siapkan: (tester) async {
          for (var i = 1; i < PengaturanStrings.langkahPanduanIsi.length; i++) {
            await _gulirSampaiUjungC(tester);
            await _ketuk(
              tester,
              find.widgetWithText(FilledButton, PengaturanStrings.berikutnya),
            );
            expect(tester.takeException(), isNull, reason: 'langkah ${i + 1}');
          }
          await _gulirSampaiUjungC(tester);
        },
      );
      await _ujiFontBesarC(
        tester,
        'Bantuan',
        () => const BantuanScreen(),
        siapkan: (tester) async {
          await _ketuk(tester, find.text(PengaturanStrings.faq.first.$1));
          await _gulirSampaiUjungC(tester);
        },
      );
    });

    // 9-C27: diukur dengan font aplikasi, karena tingginya mengikuti teks.
    testWidgets('Pengaturan muat tanpa menggulir di 360×800, skala 1,0, dan '
        'ketiga sheetnya setinggi isinya', (tester) async {
      await _muatFontAplikasiC(tester);
      await _pasangC10(tester, const PengaturanScreen(), layar: _hpC10);
      final posisi = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      expect(posisi.maxScrollExtent, 0);
      expect(
        tester
            .getBottomLeft(
              find.widgetWithText(ListTile, PengaturanStrings.pengingatSesi),
            )
            .dy,
        lessThanOrEqualTo(800 - _hpC10.aman.bottom),
      );
      for (final judul in const [
        PengaturanStrings.tema,
        PengaturanStrings.gerakDanKaca,
        PengaturanStrings.pengingatSesi,
      ]) {
        await _bukaBarisC27(tester, judul);
        expect(
          tester.getSize(find.byType(BottomSheet)).height,
          lessThan(520),
          reason: judul,
        );
        tester.state<NavigatorState>(find.byType(Navigator).first).pop();
        await tester.pumpAndSettle();
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('9-C23: sheet Kenalan dengan maskot; penutupnya bisa dicapai', (
      tester,
    ) async {
      await _ujiFontBesarC(
        tester,
        'Kenalan dengan maskot',
        () => const BantuanScreen(),
        siapkan: (tester) async {
          await _ketuk(tester, find.text(MaskotStrings.kenalan));
          expect(find.byType(KenalanMaskot), findsOneWidget);
          await _gulirSampaiUjungC(tester, terakhir: true);
          expect(
            tester.getRect(find.text(MaskotStrings.kenalanPenutup)).bottom,
            lessThanOrEqualTo(tester.view.physicalSize.height),
          );
        },
      );
    });

    testWidgets('9-C16: rumah maskot tidak menyentuh teks & tombol di 360 & '
        '393 skala 1,3', (tester) async {
      await _muatFontAplikasiC(tester);
      for (final layar in const [_hpC10, _iphoneC10]) {
        await _periksaRumahC16(tester, layar, skala: 1.3);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    // 9-C28: tinggi teks menentukan panjang gulir & susunan judulnya.
    testWidgets(
      '9-C28: rumah maskot di rail pada keempat tab, puncak & ujung, 4 '
      'layar × terang & gelap, skala 1,0 & 1,3',
      (tester) async {
        await _muatFontAplikasiC(tester);
        for (final skala in const [1.0, 1.3]) {
          await _periksaTabRailC28(tester, skala: skala);
        }
      },
    );

    // 9-C28: di sini karena huruf font bawaan test terlalu lebar untuk baris
    // Drawer di iPhone mendatar.
    testWidgets('9-C28: tur → LogoSirkel di rail tanpa lubang; Drawer → tetap '
        'tergambar tetapi tidak aktif; halaman di atasnya punya rumah sendiri; '
        'semuanya kembali setelah ditutup', (tester) async {
      await _muatFontAplikasiC(tester);
      final rumah = find.byWidgetPredicate((w) => w is RumahMaskot && w.tampil);
      final badan = find.byType(MaskotSirkel);
      final navigator = find.byType(Navigator).first;
      for (final layar in _layarRumahRailC28) {
        await _pasangC10(tester, const MainShell(), layar: layar);
        final alasan = '$layar';
        final tempat = tester.getRect(rumah);
        final ikon = _ikonRailC10(tester);

        mulaiTur(tester.element(find.byType(BerandaScreen)));
        await tester.pumpAndSettle();
        expect(tester.getRect(_diRailC28(LogoSirkel)), tempat, reason: alasan);
        expect(_diRailC28(MaskotSirkel), findsNothing, reason: alasan);
        expect(badan, findsOneWidget, reason: alasan);
        expect(_ikonRailC10(tester), ikon, reason: alasan);
        tester.state<NavigatorState>(navigator).pop();
        await tester.pumpAndSettle();
        _periksaRumahRailC28(tester, '$alasan, setelah tur');

        final rangka = tester.state<ScaffoldState>(find.byType(Scaffold).first)
          ..openDrawer();
        await tester.pumpAndSettle();
        expect(_diRailC28(MaskotSirkel), findsOneWidget, reason: alasan);
        expect(_aktifC28(tester), isEmpty, reason: alasan);
        rangka.closeDrawer();
        await tester.pumpAndSettle();
        _periksaRumahRailC28(tester, '$alasan, setelah Drawer');

        tester.state<NavigatorState>(navigator).pushNamed(AppRoutes.pengaturan);
        await tester.pumpAndSettle();
        expect(_aktifC28(tester), hasLength(1), reason: alasan);
        expect(
          find.descendant(of: find.byType(PengaturanScreen), matching: rumah),
          findsOneWidget,
          reason: alasan,
        );
        expect(tester.getRect(rumah).width, closeTo(44, 0.01), reason: alasan);
        tester.state<NavigatorState>(navigator).pop();
        await tester.pumpAndSettle();
        _periksaRumahRailC28(tester, '$alasan, setelah Pengaturan');
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('banner kabar baru (tampil sungguhan)', (tester) async {
      await _muatFontAplikasiC(tester);
      tester.platformDispatcher.textScaleFactorTestValue = _skalaFontBesarC;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.view.reset);
      for (final ukuran in _ukuranFontBesarC) {
        for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
          final alasan =
              'font 1,3 · banner · '
              '${ukuran.width.toInt()}×${ukuran.height.toInt()} ${mode.name}';
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
          DummyData.resetUntukTes();
          _aturLayarUji(tester, ukuran);
          final kunci = GlobalKey<NavigatorState>();
          await tester.pumpWidget(
            KeyedSubtree(
              key: UniqueKey(),
              child: pasangDenganProvider(
                MaterialApp(
                  navigatorKey: kunci,
                  theme: AppTheme.light(),
                  darkTheme: AppTheme.dark(),
                  themeMode: mode,
                  builder: BannerKabar.builder(kunci),
                  home: const MainShell(),
                  routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          _kabarMentorPanjang(tester);
          await tester.pumpAndSettle();
          expect(
            find.byKey(BannerKabar.kunciKartu),
            findsOneWidget,
            reason: alasan,
          );
          expect(tester.takeException(), isNull, reason: alasan);
        }
      }
      // Membuang pohon: Timer banner ikut dibatalkan.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    // 9-C10: tinggi kapsul ikut skala teks. 9-C13: keempat sudut kotak teksnya
    // diukur ke garis tepi pil yang membulat, bukan hanya ke sisi bawahnya.
    testWidgets('kapsul tab 360: keempat sudut teks setiap label ≥ 4 px dari '
        'garis tepi pil, skala 1,0, 1,15 & 1,3; padding isi mengikuti', (
      tester,
    ) async {
      /// Jarak [titik] ke garis tepi kotak membulat [pil] (positif = di dalam).
      double jarakKeTepi(Rect pil, double radius, Offset titik) {
        final d = titik - pil.center;
        final r = radius.clamp(0.0, pil.shortestSide / 2);
        final qx = d.dx.abs() - pil.width / 2 + r;
        final qy = d.dy.abs() - pil.height / 2 + r;
        final luar = Offset(qx < 0 ? 0 : qx, qy < 0 ? 0 : qy).distance;
        final dalam = qx > qy ? qx : qy;
        return r - luar - (dalam < 0 ? dalam : 0);
      }

      await _muatFontAplikasiC(tester);
      for (final skala in const [1.0, 1.15, 1.3]) {
        await _pasangC10(
          tester,
          const MainShell(),
          layar: _hpC10,
          skala: skala,
        );
        final bar = find.byType(NavigationBar);
        final pil = find.descendant(
          of: find.ancestor(of: bar, matching: find.byType(KacaBuram)),
          matching: find.byKey(PilMeleleh.kunciPil),
        );
        for (final label in const [
          ShellStrings.jelajah,
          ShellStrings.materi,
          ShellStrings.profil,
          ShellStrings.beranda,
        ]) {
          final teks = find.descendant(of: bar, matching: find.text(label));
          await tester.tap(teks);
          await tester.pumpAndSettle();
          final alasan = '$label, skala $skala';
          final kotakPil = tester.getRect(pil);
          final kotakTeks = tester.getRect(teks);
          final hias =
              tester.widget<DecoratedBox>(pil).decoration as ShapeDecoration;
          final radius = (hias.shape as RoundedRectangleBorder).borderRadius
              .resolve(TextDirection.ltr);
          for (final sudut in [
            kotakTeks.topLeft,
            kotakTeks.topRight,
            kotakTeks.bottomLeft,
            kotakTeks.bottomRight,
          ]) {
            expect(
              jarakKeTepi(kotakPil, radius.topLeft.x, sudut),
              greaterThanOrEqualTo(4 - 0.01),
              reason: '$alasan, $sudut dalam $kotakPil',
            );
          }
          expect(
            tester.renderObject<RenderParagraph>(teks).didExceedMaxLines,
            isFalse,
            reason: alasan,
          );
        }
        // Ruang bawah isi tab = tinggi kapsul + jaraknya dari tepi layar.
        final ruang = MediaQuery.paddingOf(
          tester.element(find.byType(BerandaScreen)),
        ).bottom;
        expect(800 - ruang, closeTo(tester.getRect(bar).top, 0.01));
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('info singkat & kabar: keterangan utuh, tanpa '
        'overflow, di 360 skala 1,3 dan iPhone 393×852, terang & gelap', (
      tester,
    ) async {
      await _muatFontAplikasiC(tester);
      final info = find.byKey(KapsulInfo.kunciKaca);
      for (final (layar, skala) in const [(_hpC10, 1.3), (_iphoneC10, 1.0)]) {
        for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
          DummyData.resetUntukTes();
          final alasan = '$layar, skala $skala, ${mode.name}';
          await _pasangC10(
            tester,
            const MainShell(initialIndex: MainShell.tabJelajah),
            layar: layar,
            skala: skala,
            mode: mode,
          );
          final sesi = DummyData.jadwalPengguna().first;
          final keterangan = find.descendant(
            of: info,
            matching: find.text(teksMulai(sesi.waktu, DateTime.now())),
          );
          expect(keterangan, findsOneWidget, reason: alasan);
          // Tidak dikecilkan FittedBox dan tidak terpotong.
          expect(
            tester.getRect(keterangan).width,
            closeTo(tester.getSize(keterangan).width, 0.01),
            reason: alasan,
          );
          final kotak = tester.getRect(info);
          expect(
            tester.getRect(keterangan).right,
            lessThan(kotak.right),
            reason: alasan,
          );
          expect(kotak.height, KapsulInfo.tinggi, reason: alasan);
          expect(
            tester.getRect(find.byType(NavigationBar)).bottom,
            lessThanOrEqualTo(layar.ukuran.height - layar.aman.bottom),
            reason: alasan,
          );

          _kabarMentorPanjang(tester);
          await tester.pumpAndSettle();
          final pesan = tester.getRect(find.byKey(BannerKabar.kunciKartu));
          expect(pesan.left, greaterThanOrEqualTo(0), reason: alasan);
          expect(
            pesan.right,
            lessThanOrEqualTo(layar.ukuran.width + 0.01),
            reason: alasan,
          );
          expect(pesan.overlaps(kotak), isFalse, reason: alasan);
          expect(tester.takeException(), isNull, reason: alasan);
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('rail: menu & keempat tujuan terlihat penuh tanpa digulir di '
        'skala teks 1,3', (tester) async {
      await _muatFontAplikasiC(tester);
      for (final (layar, _, _) in _layarRailC10) {
        await _pasangC10(tester, const MainShell(), layar: layar, skala: 1.3);
        _periksaRailC10(tester, layar, '$layar, skala 1,3');
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    // 9-C6: judul besar diukur dari skala teks, jadi tetap utuh di huruf besar.
    testWidgets('judul besar Notifikasi, Pengaturan, Bantuan, Tentang tidak '
        'terpotong, juga setelah digulir', (tester) async {
      for (final (judul, layar) in const [
        (NotifikasiStrings.judul, NotifikasiScreen()),
        (PengaturanStrings.judul, PengaturanScreen()),
        (PengaturanStrings.judulBantuan, BantuanScreen()),
        (PengaturanStrings.judulTentang, TentangScreen()),
      ]) {
        await _ujiFontBesarC(
          tester,
          'judul besar $judul',
          () => layar,
          siapkan: (tester) async {
            final besar = find.byKey(SliverJudulBesar.kunciJudulBesar);
            // Seluruh judul berada di bawah bar ringkas (24 status bar + 56).
            expect(
              tester.getRect(besar).top,
              greaterThanOrEqualTo(_paddingSistem + kToolbarHeight),
              reason: judul,
            );
            await _gulirSampaiUjungC(tester);
          },
        );
      }
    });

    // 9-C18: diukur dengan font aplikasi, karena lebar kapsulnya mengikuti teks.
    testWidgets(
      'kapsul judul 360, skala 1,0 & 1,3: tidak menabrak tombol dengan '
      'judul sirkel terpanjang; judul dua baris Pembaca muat di bar',
      (tester) async {
        await _muatFontAplikasiC(tester);
        final kapsul = find.byKey(KapsulJudul.kunciKaca);
        final sekarang = DateTime.now();
        final terpanjang = DummyData.semuaSirkel
            .where((s) => !s.dibatalkan && !s.sudahSelesai(sekarang))
            .reduce((a, b) => a.judul.length >= b.judul.length ? a : b);
        final materi = DummyData.semuaMateri.reduce(
          (a, b) => a.judul.length >= b.judul.length ? a : b,
        );
        for (final skala in const [1.0, 1.3]) {
          for (final (nama, rute, argumen) in <(String, String, Object?)>[
            ('Detail sirkel', AppRoutes.detailSirkel, terpanjang.id),
            (
              'Pembaca',
              AppRoutes.pembacaMateri,
              PembacaMateriArgumen(materi.id, bagianAwal: 0),
            ),
            ('Notifikasi', AppRoutes.notifikasi, null),
          ]) {
            await _pasangC10(
              tester,
              const Scaffold(),
              layar: (ukuran: const Size(360, 640), aman: _hpC10.aman),
              skala: skala,
            );
            tester
                .state<NavigatorState>(find.byType(Navigator).first)
                .pushNamed(rute, arguments: argumen);
            await tester.pumpAndSettle();
            if (rute != AppRoutes.pembacaMateri) {
              await tester.dragFrom(
                const Offset(180, 420),
                const Offset(0, -320),
              );
              await tester.pumpAndSettle();
            }
            final alasan = '$nama, skala $skala';
            expect(kapsul, findsOneWidget, reason: alasan);
            final kotak = tester.getRect(kapsul);
            for (final tombol in find.byType(TombolKaca).evaluate()) {
              final kaca = tester.getRect(
                find.descendant(
                  of: find.byWidget(tombol.widget),
                  matching: find.byType(SorotSentuh),
                ),
              );
              expect(
                kaca.inflate(AppSizes.xs).overlaps(kotak),
                isFalse,
                reason: '$alasan: $kaca, $kotak',
              );
            }
            expect(
              kotak.height,
              inInclusiveRange(KapsulJudul.tinggi, kToolbarHeight),
              reason: alasan,
            );
            expect(kotak.top, greaterThanOrEqualTo(_paddingSistem));
            expect(tester.takeException(), isNull, reason: alasan);
          }
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    // 9-C29: diukur dengan font aplikasi, karena tinggi & lebar kapsulnya
    // mengikuti teks.
    testWidgets('9-C29: kapsul judul di kepala yang menyatu: Jelajah, Ruang '
        'materi, Sirkel saya, Simpanan; 360 & 412, terang & gelap, skala 1,0 & '
        '1,3; tidak menyentuh kolom di bawahnya', (tester) async {
      await _muatFontAplikasiC(tester);
      final kapsul = find.byKey(KapsulJudul.kunciKaca);
      final bawah = find.byKey(SliverJudulBesar.kunciBawah);
      for (final ukuran in const [Size(360, 800), Size(412, 915)]) {
        for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
          for (final skala in const [1.0, _skalaFontBesarC]) {
            for (final halaman in const <Widget>[
              JelajahScreen(),
              Scaffold(body: RuangMateriScreen()),
              SirkelSayaScreen(),
              SimpananScreen(),
            ]) {
              DummyData.resetUntukTes();
              for (final id in const ['s1', 's2', 's3', 's4']) {
                DummyData.toggleSimpanSirkel(id);
              }
              final alasan = '$halaman, $ukuran, ${mode.name}, skala $skala';
              await _pasangC10(
                tester,
                halaman,
                layar: (ukuran: ukuran, aman: _hpC10.aman),
                mode: mode,
                skala: skala,
              );
              expect(kapsul, findsNothing, reason: alasan);
              final tinggiBawah = tester.getSize(bawah).height;

              await tester.dragFrom(
                const Offset(180, 560),
                const Offset(0, -300),
              );
              await tester.pumpAndSettle();
              expect(kapsul, findsOneWidget, reason: alasan);
              final kotak = tester.getRect(kapsul);
              final kolom = tester.getRect(bawah);
              expect(kotak.height, KapsulJudul.tinggi, reason: alasan);
              expect(kotak.center.dx, closeTo(ukuran.width / 2, 1));
              expect(
                kotak.top,
                greaterThanOrEqualTo(_paddingSistem),
                reason: alasan,
              );
              expect(
                kotak.bottom,
                lessThanOrEqualTo(kolom.top),
                reason: alasan,
              );
              expect(kolom.height, tinggiBawah, reason: alasan);
              expect(
                kolom.top,
                closeTo(_paddingSistem + kToolbarHeight, 0.01),
                reason: alasan,
              );

              tester
                  .stateList<ScrollableState>(find.byType(Scrollable))
                  .firstWhere(
                    (s) =>
                        axisDirectionToAxis(s.axisDirection) == Axis.vertical,
                  )
                  .position
                  .jumpTo(0);
              await tester.pumpAndSettle();
              expect(kapsul, findsNothing, reason: alasan);
              expect(tester.takeException(), isNull, reason: alasan);
            }
          }
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });
}

/// 9-C18: menghitung berapa kali [child] disusun.
class _HitungSusunC18 extends SingleChildRenderObjectWidget {
  const _HitungSusunC18({required this.saat, required super.child});

  final VoidCallback saat;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHitungC18(saat);
}

class _RenderHitungC18 extends RenderProxyBox {
  _RenderHitungC18(this.saat);

  final VoidCallback saat;

  @override
  void performLayout() {
    saat();
    super.performLayout();
  }
}

/// 9.2b: menggulir [target] ke tengah area gulir lalu menunggu tenang
/// (ensureVisible bawaan menaruh target di tepi atas).
Future<void> _gulirKeTengahC92(WidgetTester tester, Finder target) async {
  await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
  await tester.pumpAndSettle();
}
