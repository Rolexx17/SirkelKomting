import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart' show CupertinoSliverRefreshControl;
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
import 'package:sirkel_mobile/core/theme/warna_sirkel.dart';
import 'package:sirkel_mobile/core/utils/suara.dart';
import 'package:sirkel_mobile/data/dummy/akademik_data.dart';
import 'package:sirkel_mobile/data/dummy/akun_data.dart';
import 'package:sirkel_mobile/data/dummy/dummy_data.dart';
import 'package:sirkel_mobile/data/models/akun.dart';
import 'package:sirkel_mobile/data/models/app_user.dart';
import 'package:sirkel_mobile/data/models/data_akademik.dart';
import 'package:sirkel_mobile/data/models/notifikasi.dart';
import 'package:sirkel_mobile/data/models/pengajuan_mentor.dart';
import 'package:sirkel_mobile/data/models/pesan_singkat.dart';
import 'package:sirkel_mobile/data/models/sirkel.dart';
import 'package:sirkel_mobile/data/util/waktu_data.dart';
import 'package:sirkel_mobile/features/auth/auth_strings.dart';
import 'package:sirkel_mobile/features/auth/auth_validator.dart';
import 'package:sirkel_mobile/features/auth/daftar_screen.dart';
import 'package:sirkel_mobile/features/auth/ketentuan_screen.dart';
import 'package:sirkel_mobile/features/auth/masuk_screen.dart';
import 'package:sirkel_mobile/features/auth/widgets/auth_brand_panel.dart';
import 'package:sirkel_mobile/features/auth/widgets/indikator_sandi.dart';
import 'package:sirkel_mobile/features/auth/widgets/tautan_akun.dart';
import 'package:sirkel_mobile/features/buat_sirkel/buat_sirkel_screen.dart';
import 'package:sirkel_mobile/features/buat_sirkel/buat_sirkel_strings.dart';
import 'package:sirkel_mobile/features/jelajah/jelajah_screen.dart';
import 'package:sirkel_mobile/features/jelajah/jelajah_strings.dart';
import 'package:sirkel_mobile/features/maskot/maskot_strings.dart';
import 'package:sirkel_mobile/features/maskot/pintasan_maskot.dart';
import 'package:sirkel_mobile/features/materi/materi_strings.dart';
import 'package:sirkel_mobile/features/materi/ruang_materi_screen.dart';
import 'package:sirkel_mobile/features/notifikasi/widgets/banner_kabar.dart';
import 'package:sirkel_mobile/features/onboarding/onboarding_screen.dart';
import 'package:sirkel_mobile/features/onboarding/onboarding_strings.dart';
import 'package:sirkel_mobile/features/pengaturan/panduan_screen.dart';
import 'package:sirkel_mobile/features/pengaturan/pengaturan_strings.dart';
import 'package:sirkel_mobile/features/pengaturan/tentang_screen.dart';
import 'package:sirkel_mobile/features/profil/info_profil.dart';
import 'package:sirkel_mobile/features/profil/keluar_akun.dart';
import 'package:sirkel_mobile/features/profil/lencana_progres.dart';
import 'package:sirkel_mobile/features/profil/pengajuan_mentor_screen.dart';
import 'package:sirkel_mobile/features/profil/profil_screen.dart';
import 'package:sirkel_mobile/features/profil/profil_strings.dart';
import 'package:sirkel_mobile/features/profil/simpanan_screen.dart';
import 'package:sirkel_mobile/features/profil/widgets/lencana_item.dart';
import 'package:sirkel_mobile/features/profil/widgets/pilih_avatar_sheet.dart';
import 'package:sirkel_mobile/features/profil/widgets/semua_lencana_sheet.dart';
import 'package:sirkel_mobile/features/profil/widgets/ubah_sandi_sheet.dart';
import 'package:sirkel_mobile/features/shell/info_singkat.dart';
import 'package:sirkel_mobile/features/shell/kapsul_info.dart';
import 'package:sirkel_mobile/features/shell/main_shell.dart';
import 'package:sirkel_mobile/features/shell/shell_strings.dart';
import 'package:sirkel_mobile/features/sirkel_saya/sirkel_saya_screen.dart';
import 'package:sirkel_mobile/features/sirkel/detail_sirkel_screen.dart';
import 'package:sirkel_mobile/features/sirkel/sirkel_strings.dart';
import 'package:sirkel_mobile/features/splash/splash_screen.dart';
import 'package:sirkel_mobile/features/tur/tur_kunci.dart';
import 'package:sirkel_mobile/features/tur/tur_pengenalan.dart';
import 'package:sirkel_mobile/features/tur/tur_strings.dart';
import 'package:sirkel_mobile/routes/app_routes.dart';
import 'package:sirkel_mobile/shared/widgets/angka_berjalan.dart';
import 'package:sirkel_mobile/shared/widgets/app_text_field.dart';
import 'package:sirkel_mobile/shared/widgets/bar_aksi_bawah.dart';
import 'package:sirkel_mobile/shared/widgets/bar_mengambang.dart';
import 'package:sirkel_mobile/shared/widgets/bingkai_ilustrasi.dart';
import 'package:sirkel_mobile/shared/widgets/centang_wajib.dart';
import 'package:sirkel_mobile/shared/widgets/bingkai_maskot.dart';
import 'package:sirkel_mobile/shared/widgets/cincin_progres.dart';
import 'package:sirkel_mobile/shared/widgets/dialog_proses.dart';
import 'package:sirkel_mobile/shared/widgets/dialog_sirkel.dart';
import 'package:sirkel_mobile/shared/widgets/empty_state.dart';
import 'package:sirkel_mobile/shared/widgets/gerak_diam.dart';
import 'package:sirkel_mobile/shared/widgets/ikon_jam_pasir.dart';
import 'package:sirkel_mobile/shared/widgets/judul_besar.dart';
import 'package:sirkel_mobile/shared/widgets/kaca_buram.dart';
import 'package:sirkel_mobile/shared/widgets/kartu_kaca.dart';
import 'package:sirkel_mobile/shared/widgets/kendali_maskot.dart';
import 'package:sirkel_mobile/shared/widgets/ketuk_mengecil.dart';
import 'package:sirkel_mobile/shared/widgets/ketuk_tutup_keyboard.dart';
import 'package:sirkel_mobile/shared/widgets/kolom_bergoyang.dart';
import 'package:sirkel_mobile/shared/widgets/konfeti.dart';
import 'package:sirkel_mobile/shared/widgets/label_status.dart';
import 'package:sirkel_mobile/shared/widgets/latar_buram.dart';
import 'package:sirkel_mobile/shared/widgets/lingkup_pintasan.dart';
import 'package:sirkel_mobile/shared/widgets/logo_sirkel.dart';
import 'package:sirkel_mobile/shared/widgets/maskot_sirkel.dart';
import 'package:sirkel_mobile/shared/widgets/momen_sukses.dart';
import 'package:sirkel_mobile/shared/widgets/page_indicator.dart';
import 'package:sirkel_mobile/shared/widgets/pil_meleleh.dart';
import 'package:sirkel_mobile/shared/widgets/pulau_aksi.dart';
import 'package:sirkel_mobile/shared/widgets/reaksi_maskot.dart';
import 'package:sirkel_mobile/shared/widgets/rumah_maskot.dart';
import 'package:sirkel_mobile/shared/widgets/sheet_form.dart' show alfaTirai;
import 'package:sirkel_mobile/shared/widgets/spinner_tombol.dart';
import 'package:sirkel_mobile/shared/widgets/teks_galat.dart';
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

/// Penanda halaman tujuan setelah Masuk/Daftar berhasil (pengganti MainShell khusus di test ini).
const _tandaBeranda = 'Halaman Beranda (uji)';

/// Alasan pengajuan mentor yang memenuhi batas 30–300 karakter.
const _alasanContoh =
    'Saya senang menjelaskan materi kalkulus kepada adik tingkat.';

/// Membungkus [widget] dengan semua provider aplikasi. Bawaan: Nadia sudah masuk.
Widget pasangDenganProvider(Widget widget, {bool sudahMasuk = true}) =>
    ProviderAplikasi(sudahMasuk: sudahMasuk, child: widget);

/// AuthProvider yang dipakai layar saat ini.
AuthProvider authDari(WidgetTester tester) =>
    tester.element(find.byType(Navigator).first).read<AuthProvider>();

/// Menjadikan akun demo kakak tingkat (Andi Wijaya, TI 2023, Kalkulus I A,
/// B. Inggris Akademik A-, Basis Data B) pengguna aktif. Ia memenuhi syarat
/// mentor; Nadia (semester 1, transkrip kosong) tidak.
void masukSebagaiKakakTingkat() =>
    DummyData.aktifkanAkunUntukTes(AkunData.kakakTingkat.email);

/// Judul materi m1 (Kalkulus I); dibaca dari data karena konten materi
/// diganti konten asli di 6-E4.
String get judulMateriM1 => DummyData.cariMateri('m1')!.judul;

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
                AppRoutes.onboarding: (_) => const OnboardingScreen(),
                AppRoutes.home: (_) =>
                    const Scaffold(body: Text(_tandaBeranda)),
                AppRoutes.ketentuan: (_) => const KetentuanScreen(),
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

/// 9-R1: jumlah langkah tur (sebelumnya 6).
const jumlahLangkahTur = 8;

/// 7-R2: indikator titik tur pada langkah [ke] (dari [jumlahLangkahTur]),
/// dicari lewat label pembaca layarnya ("Langkah 2 dari 8").
Finder indikatorTur(int ke) => find.byWidgetPredicate(
  (w) =>
      w is PageIndicator &&
      w.semanticsLabel == TurStrings.langkah(ke, jumlahLangkahTur),
);

/// 9-R1: kandidat elemen yang disorot setiap langkah tur (yang pertama
/// terpasang dipakai): ponsel memakai NavigationBar, layar lebar NavigationRail.
final langkahTurUji = <List<GlobalKey>>[
  [TurKunci.berandaSesi, TurKunci.berandaMataKuliah],
  [TurKunci.navJelajah, TurKunci.navJelajahRail],
  [TurKunci.cariJelajah],
  [TurKunci.kartuSirkel],
  [TurKunci.navMateri, TurKunci.navMateriRail],
  [TurKunci.materiKrs],
  [TurKunci.navProfil, TurKunci.navProfilRail],
  [TurKunci.kartuJadiMentor, TurKunci.kartuStatusMentor],
];

/// 9-R15: langkah yang maju dengan mengetuk tabnya; langkah lainnya (lihat)
/// maju lewat tombol Lanjut.
const langkahTabTurUji = {2, 5, 7};

/// Maju dari langkah [ke] (1–8) dengan cara yang diajarkan kartunya.
Future<void> majuLangkahTur(WidgetTester tester, int ke) async {
  final target = langkahTurUji[ke - 1].where((k) => k.currentContext != null);
  if (langkahTabTurUji.contains(ke) && target.isNotEmpty) {
    await tester.tapAt(tester.getCenter(find.byKey(target.first)));
  } else {
    final lanjut = find.widgetWithText(FilledButton, TurStrings.lanjut);
    await tester.ensureVisible(lanjut);
    await tester.pumpAndSettle();
    await tester.tap(lanjut);
  }
  await tester.pumpAndSettle();
}

/// 9-R1: tab tempat setiap langkah tur tampil (Beranda, Beranda, Jelajah,
/// Jelajah, Jelajah, Materi, Materi, Profil).
const tabLangkahTurUji = [
  MainShell.tabBeranda,
  MainShell.tabBeranda,
  MainShell.tabJelajah,
  MainShell.tabJelajah,
  MainShell.tabJelajah,
  MainShell.tabMateri,
  MainShell.tabMateri,
  MainShell.tabProfil,
];

/// Pelukis tirai tur yang sedang tampil.
dynamic _pelukisSorotan(WidgetTester tester) => tester
    .widget<CustomPaint>(
      find.byWidgetPredicate(
        (w) =>
            w is CustomPaint &&
            w.painter.runtimeType.toString() == '_PelukisSorotan',
      ),
    )
    .painter;

/// 9-R1: kotak lubang sorotan tur yang sedang tampil (null = tanpa lubang).
Rect? lubangSorotanTur(WidgetTester tester) =>
    _pelukisSorotan(tester).lubang as Rect?;

/// 9-R20: kotak elemen yang disorot, sebelum dipotong di samping kartunya.
Rect? sorotanAsliTur(WidgetTester tester) =>
    _pelukisSorotan(tester).sorotan as Rect?;

/// 9-R20: kotak kartu tur di langkah [ke].
Rect kartuLangkahTur(WidgetTester tester, int ke) => tester.getRect(
  find.ancestor(of: indikatorTur(ke), matching: find.byType(KacaBuram)),
);

/// 9-R20: letak kartu berukuran [kartu] sebelum 9-R20: di bawah [sorotan], di
/// atasnya, di kanan, lalu di kirinya; null bila tidak muat di mana pun. [panah]:
/// null = langkah lihat, vertical = tab di bar, horizontal = tab di rail.
Offset? _letakKartuLama(
  Rect sorotan,
  Size kartu, {
  required Size layar,
  required Rect aman,
  required Axis? panah,
}) {
  const jarak = AppSizes.m;
  // Panah 40, celah, dan pantulannya.
  final keKartu = panah == null ? jarak : 40 + AppSizes.xs + 10 + jarak / 2;
  final daerah = aman.deflate(jarak);
  double batasi(double nilai, double bawah, double atas) =>
      atas < bawah ? bawah : nilai.clamp(bawah, atas);
  final x = batasi(
    sorotan.center.dx - kartu.width / 2,
    jarak,
    layar.width - kartu.width - jarak,
  );
  final y = batasi(
    sorotan.center.dy - kartu.height / 2,
    daerah.top,
    daerah.bottom - kartu.height,
  );
  if (panah == Axis.horizontal &&
      layar.width - sorotan.right - keKartu - jarak >= kartu.width) {
    return Offset(sorotan.right + keKartu, y);
  }
  if (daerah.bottom - sorotan.bottom - jarak >= kartu.height) {
    return Offset(x, sorotan.bottom + jarak);
  }
  if (sorotan.top - keKartu - daerah.top >= kartu.height) {
    return Offset(x, sorotan.top - keKartu - kartu.height);
  }
  if (layar.width - sorotan.right - jarak * 2 >= kartu.width) {
    return Offset(sorotan.right + jarak, y);
  }
  if (sorotan.left - jarak * 2 >= kartu.width) {
    return Offset(sorotan.left - jarak - kartu.width, y);
  }
  return null;
}

/// 7-R2: nilai denyut sorotan tur (0 = diam), dibaca dari CustomPainter-nya.
double denyutTur(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.byWidgetPredicate(
      (w) =>
          w is CustomPaint &&
          w.painter.runtimeType.toString() == '_PelukisSorotan',
    ),
  );
  return (paint.painter as dynamic).denyut as double;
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

// ---------------- 9-R4 (A1): uji font besar ----------------

/// 9-R4: skala teks sistem besar (130%), banyak dipakai pengguna HP.
const _skalaFontBesarR = 1.3;

/// 9-R4: font besar diuji di dua ukuran tersempit: HP potret dan HP
/// landscape Pixel 8 (keduanya dengan padding sistem 24).
const _ukuranFontBesarR = [Size(360, 800), _hpLandscape];

/// 9-R4: true setelah font aplikasi dimuat di isolate file test ini.
var _fontAplikasiDimuatR = false;

/// 9-R4: memuat font aplikasi (Plus Jakarta Sans) sekali per file, pola sama
/// dengan grup 7.1b di buat_sirkel_test. Font bawaan test (1 em per huruf)
/// jauh lebih lebar daripada di HP, sehingga skala 1,3 dengan font itu tidak
/// bermakna. Font yang dimuat berlaku untuk test sesudahnya, jadi grup font
/// besar diletakkan paling akhir file.
Future<void> _muatFontAplikasiR(WidgetTester tester) async {
  if (_fontAplikasiDimuatR) return;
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
  _fontAplikasiDimuatR = true;
}

/// 9-R4 (A1): uji render dengan font aplikasi dan skala teks 1,3 di
/// [_ukuranFontBesarR] × tema terang & gelap. Memakai [_ujiRender] (pohon
/// dikosongkan dulu, data direset, [sebelum], layar dipasang, [siapkan]
/// membuka sheet/dialog sungguhan), lalu gagal bila ada overflow.
Future<void> _ujiFontBesarR(
  WidgetTester tester,
  String label,
  Widget Function() bangun, {
  Future<void> Function(WidgetTester tester)? siapkan,
  VoidCallback? sebelum,
}) async {
  await _muatFontAplikasiR(tester);
  tester.platformDispatcher.textScaleFactorTestValue = _skalaFontBesarR;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await _ujiRender(
    tester,
    bangun,
    siapkan: siapkan,
    sebelum: sebelum,
    daftarUkuran: _ukuranFontBesarR,
    label: 'font 1,3 · $label',
  );
}

/// 9-R4: menggulir setiap Scrollable vertikal yang tampil (atau hanya yang
/// [terakhir], mis. isi sheet/dialog di atas halaman) sampai ujung bawah, agar
/// item yang dibangun lazy ikut di-layout dan diperiksa overflow-nya.
/// Scrollable yang ikut dibuang saat Scrollable lain digulir dilewati.
Future<void> _gulirSampaiUjungR(
  WidgetTester tester, {
  bool terakhir = false,
}) async {
  final vertikal = tester
      .stateList<ScrollableState>(find.byType(Scrollable))
      .where((s) => axisDirectionToAxis(s.axisDirection) == Axis.vertical)
      .toList();
  if (vertikal.isEmpty) return;
  for (final state in terakhir ? [vertikal.last] : vertikal) {
    for (var i = 0; i < _maksLangkahGulirR; i++) {
      if (!state.mounted) break;
      final posisi = state.position;
      if (posisi.pixels >= posisi.maxScrollExtent) break;
      posisi.jumpTo(
        (posisi.pixels + _langkahGulirR).clamp(0.0, posisi.maxScrollExtent),
      );
      await tester.pump();
    }
  }
  await tester.pumpAndSettle();
}

/// 9-R4: jarak satu langkah gulir dan batas langkah [_gulirSampaiUjungR].
const _langkahGulirR = 300.0;
const _maksLangkahGulirR = 60;

void main() {
  // Data disimpan statis; dikembalikan ke kondisi awal agar test tidak saling memengaruhi.
  setUp(DummyData.resetUntukTes);

  /// Memasang [layar] (default ponsel 360×800) dengan route Masuk, Daftar, dan Beranda uji.
  Future<void> pasang(
    WidgetTester tester,
    Widget layar, {
    Size ukuran = const Size(360, 800),
  }) async {
    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = ukuran * 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      pasangDenganProvider(
        MaterialApp(
          theme: AppTheme.light(),
          home: layar,
          routes: {
            AppRoutes.masuk: (_) => const MasukScreen(),
            AppRoutes.daftar: (_) => const DaftarScreen(),
            AppRoutes.home: (_) => const Scaffold(body: Text(_tandaBeranda)),
            AppRoutes.pengajuanMentor: (_) => const PengajuanMentorScreen(),
            AppRoutes.simpanan: (_) => const SimpananScreen(),
            AppRoutes.ketentuan: (_) => const KetentuanScreen(),
          },
        ),
      ),
    );
  }

  Future<void> pasangMasuk(WidgetTester tester) =>
      pasang(tester, const MasukScreen());

  Finder tombolMasuk() => find.widgetWithText(FilledButton, AuthStrings.masuk);
  Finder tombolBuatAkun() =>
      find.widgetWithText(FilledButton, AuthStrings.buatAkun);

  /// Menggulir sampai [target] terlihat, lalu mengetuknya. Animasi yang masih
  /// berjalan (mis. kartu akademik di Daftar yang sedang tumbuh) diselesaikan
  /// dulu, agar posisi [target] tidak bergeser lagi setelah digulir (9.5b).
  Future<void> ketuk(WidgetTester tester, Finder target) async {
    await tester.pumpAndSettle();
    await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  /// Menggulir sampai kolom [target] terlihat, lalu mengisinya dengan [teks].
  Future<void> isi(WidgetTester tester, Finder target, String teks) async {
    await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.enterText(target, teks);
    await tester.pump();
  }

  Finder kolomAlasan() =>
      find.widgetWithText(TextFormField, ProfilStrings.labelAlasan);

  /// Mengisi tahap 1 pengajuan mentor sampai lengkap: hari Senin, alasan
  /// ≥ 30 karakter, unggah transkrip (simulasi 2 detik), dan persetujuan.
  Future<void> isiDataPengajuan(WidgetTester tester) async {
    await ketuk(tester, find.widgetWithText(FilterChip, 'Sen'));
    await isi(tester, kolomAlasan(), _alasanContoh);
    await ketuk(tester, find.text(ProfilStrings.unggahTranskrip));
    await ketuk(tester, find.text(ProfilStrings.setujuData));
  }

  group('Validasi halaman Masuk', () {
    testWidgets(
      'menekan Masuk dengan email kosong menampilkan pesan validasi',
      (tester) async {
        await pasangMasuk(tester);

        await tester.tap(tombolMasuk());
        await tester.pump();

        expect(find.text(AuthStrings.emailWajib), findsOneWidget);
        expect(find.text(_tandaBeranda), findsNothing);
      },
    );

    testWidgets('akun terdaftar (Nadia) berhasil masuk ke Beranda', (
      tester,
    ) async {
      await pasangMasuk(tester);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        AkunData.nadia.email,
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        DummyData.kataSandiContoh,
      );
      await tester.tap(tombolMasuk());
      await tester.pumpAndSettle();

      expect(find.text(AuthStrings.emailWajib), findsNothing);
      expect(find.text(AuthStrings.emailBelumTerdaftar), findsNothing);
      expect(find.text(AuthStrings.sandiSalah), findsNothing);
      // Masuk berhasil → route /home, pengguna aktif = Nadia.
      expect(find.text(_tandaBeranda), findsOneWidget);
      expect(authDari(tester).pengguna?.id, AkunData.nadia.id);
    });
  });

  group('Iterasi 6 (6-R1): masuk hanya akun terdaftar', () {
    Future<void> isiDanMasuk(
      WidgetTester tester,
      String email,
      String sandi,
    ) async {
      await pasang(tester, const MasukScreen());
      await tester.enterText(find.byType(TextFormField).at(0), email);
      await tester.enterText(find.byType(TextFormField).at(1), sandi);
      await tester.tap(tombolMasuk());
      await tester.pumpAndSettle();
    }

    String? errorKolom(WidgetTester tester, int i) => tester
        .widget<TextFormField>(find.byType(TextFormField).at(i))
        .forceErrorText;

    testWidgets('email belum terdaftar: pesan di kolom email, tetap di Masuk', (
      tester,
    ) async {
      await isiDanMasuk(tester, 'orang.lain@kampus.ac.id', 'apaSaja123');

      expect(find.text(AuthStrings.emailBelumTerdaftar), findsOneWidget);
      expect(errorKolom(tester, 0), AuthStrings.emailBelumTerdaftar);
      expect(errorKolom(tester, 1), isNull);
      expect(find.text(_tandaBeranda), findsNothing);
    });

    testWidgets('sandi salah: pesan di kolom sandi, hilang saat sandi diubah', (
      tester,
    ) async {
      final suara = nyalakanSuara(tester);
      await isiDanMasuk(tester, AkunData.nadia.email, 'salah123');

      // 9-J22: satu peringatan, tepat saat pesannya tampil.
      expect(ambilSuara(suara), ['peringatan']);
      expect(find.text(AuthStrings.sandiSalah), findsOneWidget);
      expect(errorKolom(tester, 0), isNull);
      expect(errorKolom(tester, 1), AuthStrings.sandiSalah);
      expect(find.text(_tandaBeranda), findsNothing);

      await tester.enterText(find.byType(TextFormField).at(1), 'salah1234');
      await tester.pump();
      expect(find.text(AuthStrings.sandiSalah), findsNothing);
    });

    testWidgets('email tidak peka huruf besar/kecil', (tester) async {
      await isiDanMasuk(
        tester,
        'Andi.Wijaya@kampus.ac.id',
        DummyData.kataSandiContoh,
      );

      expect(find.text(_tandaBeranda), findsOneWidget);
      expect(authDari(tester).pengguna?.id, AkunData.kakakTingkat.id);
    });

    testWidgets(
      'selama proses: spinner di tombol dan form tidak bisa disentuh',
      (tester) async {
        await pasangMasuk(tester);
        await tester.enterText(
          find.byType(TextFormField).at(0),
          AkunData.nadia.email,
        );
        await tester.enterText(
          find.byType(TextFormField).at(1),
          DummyData.kataSandiContoh,
        );
        await tester.tap(tombolMasuk());
        await tester.pump();

        expect(find.byType(SpinnerTombol), findsOneWidget);
        expect(
          tester
              .widgetList<AbsorbPointer>(
                find.ancestor(
                  of: find.byType(Form),
                  matching: find.byType(AbsorbPointer),
                ),
              )
              .any((a) => a.absorbing),
          isTrue,
        );

        // Simulasi ±800 ms selesai → Beranda.
        await tester.pump(AuthProvider(sudahMasuk: true).jedaProses);
        await tester.pumpAndSettle();
        expect(find.byType(SpinnerTombol), findsNothing);
        expect(find.text(_tandaBeranda), findsOneWidget);
      },
    );

    test(
      'AuthProvider: belum masuk → pengguna null; keluar mengosongkan lagi',
      () async {
        final auth = AuthProvider(jedaProses: Duration.zero);
        expect(auth.pengguna, isNull);

        final hasil = await auth.masuk(
          AkunData.nadia.email,
          DummyData.kataSandiContoh,
        );
        expect(hasil.name, 'berhasil');
        expect(auth.pengguna?.nama, 'Nadia Putri');

        auth.keluar();
        expect(auth.pengguna, isNull);
      },
    );
  });

  group('RichText "Belum punya akun? Daftar"', () {
    testWidgets('hanya kata "Daftar" yang membuka layar Daftar', (
      tester,
    ) async {
      await pasangMasuk(tester);

      // Mengetuk bagian kalimat yang bukan "Daftar" tidak melakukan apa pun.
      await tester.tapOnText(find.textRange.ofSubstring('Belum punya akun?'));
      await tester.pumpAndSettle();
      expect(find.text(AuthStrings.daftarSubjudul), findsNothing);

      await tester.tapOnText(find.textRange.ofSubstring(AuthStrings.daftar));
      await tester.pumpAndSettle();
      expect(find.text(AuthStrings.daftarSubjudul), findsOneWidget);
    });
  });

  group('Halaman Daftar', () {
    // 9-R6 (V1): dulu tombol nonaktif sebelum checkbox dicentang.
    testWidgets('Buat akun tanpa centang ketentuan: tombol tetap aktif, galat '
        'tampil di bawah centang, akun tidak dibuat', (tester) async {
      await pasang(tester, const DaftarScreen());
      final kolom = find.byType(TextFormField);
      await tester.enterText(kolom.at(0), 'Budi Santoso');
      await tester.enterText(kolom.at(1), '261100045');
      await tester.enterText(kolom.at(2), 'budi@mhs.ac.id');
      await tester.enterText(kolom.at(3), 'rahasia');
      await tester.pump();

      expect(
        tester.widget<FilledButton>(tombolBuatAkun()).onPressed,
        isNotNull,
      );
      expect(find.text(AuthStrings.ketentuanWajib), findsNothing);
      await ketuk(tester, tombolBuatAkun());
      expect(find.text(AuthStrings.ketentuanWajib), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text(_tandaBeranda), findsNothing);
      expect(DummyData.nimTerdaftar('261100045'), isFalse);

      // Dicentang → galat hilang, akun bisa dibuat.
      await ketuk(tester, find.byType(Checkbox));
      expect(find.text(AuthStrings.ketentuanWajib), findsNothing);
      await ketuk(tester, tombolBuatAkun());
      expect(find.text(_tandaBeranda), findsOneWidget);
    });

    testWidgets('mendaftar sebagai "Budi Santoso" mengubah pengguna aktif', (
      tester,
    ) async {
      await pasang(tester, const DaftarScreen());
      final kolom = find.byType(TextFormField);

      // Urutan kolom: nama, NIM, email, kata sandi.
      await tester.enterText(kolom.at(0), 'Budi Santoso');
      await tester.enterText(kolom.at(1), '261100045');
      await tester.enterText(kolom.at(2), 'budi@mhs.ac.id');
      await tester.enterText(kolom.at(3), 'rahasia');
      await tester.pump();

      await ketuk(tester, find.byType(Checkbox));
      await ketuk(tester, tombolBuatAkun());

      expect(find.text(_tandaBeranda), findsOneWidget);
      final pengguna = DummyData.penggunaAktif;
      expect(pengguna.nama, 'Budi Santoso');
      // Prodi berasal dari data akademik NIM (kode prodi 11 = Teknik Informatika).
      expect(pengguna.prodi, 'Teknik Informatika');
      expect(pengguna.email, 'budi@mhs.ac.id');
      expect(pengguna.nim, '261100045');
      expect(pengguna.angkatan, '2026');
      // Iterasi 5: semua akun mulai sebagai peserta; pengajuan dari Profil.
      expect(pengguna.isMentor, isFalse);
      expect(DummyData.statusMentor, StatusMentor.peserta);
      expect(find.text(AuthStrings.akunDibuat), findsOneWidget);
      // Akun baru: tanpa foto (inisial), tanpa sirkel, jam belajar 0.
      expect(pengguna.avatar, isEmpty);
      expect(DummyData.sirkelDiikuti, isEmpty);
      expect(DummyData.jumlahJamBelajar, 0);
      expect(DummyData.cocokKataSandi('rahasia'), isTrue);
      // Akun baru langsung terdaftar dan ditandai untuk tur pengenalan.
      expect(DummyData.emailTerdaftar('BUDI@mhs.ac.id'), isTrue);
      expect(authDari(tester).akunBaru, isTrue);
    });

    testWidgets(
      'Iterasi 6: email yang sudah terdaftar ditolak di kolom email',
      (tester) async {
        await pasang(tester, const DaftarScreen());
        final kolom = find.byType(TextFormField);

        await tester.enterText(kolom.at(0), 'Budi Santoso');
        await tester.enterText(kolom.at(1), '261100045');
        await tester.enterText(kolom.at(2), 'Nadia.Putri@kampus.ac.id');
        await tester.enterText(kolom.at(3), 'rahasia');
        await ketuk(tester, find.byType(Checkbox));
        await ketuk(tester, tombolBuatAkun());

        expect(find.text(AuthStrings.emailTerdaftar), findsOneWidget);
        expect(find.text(_tandaBeranda), findsNothing);
        expect(DummyData.nimTerdaftar('261100045'), isFalse);
      },
    );
  });

  group('Onboarding', () {
    testWidgets('Lanjut 2× mengubah tombol menjadi "Mulai sekarang"', (
      tester,
    ) async {
      await pasang(tester, const OnboardingScreen());
      expect(find.text(OnboardingStrings.lanjut), findsOneWidget);

      await tester.tap(find.text(OnboardingStrings.lanjut));
      await tester.pumpAndSettle();
      await tester.tap(find.text(OnboardingStrings.lanjut));
      await tester.pumpAndSettle();

      expect(find.text(OnboardingStrings.mulaiSekarang), findsOneWidget);
      expect(find.text(OnboardingStrings.lanjut), findsNothing);
    });

    testWidgets('Lewati membuka layar Masuk', (tester) async {
      await pasang(tester, const OnboardingScreen());

      await tester.tap(find.text(OnboardingStrings.lewati));
      await tester.pumpAndSettle();

      expect(find.text(AuthStrings.masukJudul), findsOneWidget);
    });
  });

  group('Lupa kata sandi', () {
    Finder kolomSheet() => find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextFormField),
    );
    Finder tombolKirim() =>
        find.widgetWithText(FilledButton, AuthStrings.kirimTautan);

    testWidgets('email bukan .ac.id menampilkan pesan error di sheet', (
      tester,
    ) async {
      await pasangMasuk(tester);
      await tester.tap(find.text(AuthStrings.lupaSandi));
      await tester.pumpAndSettle();

      await tester.enterText(kolomSheet(), 'budi@gmail.com');
      await tester.tap(tombolKirim());
      await tester.pump();

      expect(find.text(AuthStrings.emailTidakValid), findsOneWidget);
      expect(find.byType(BottomSheet), findsOneWidget);
    });

    testWidgets(
      'email valid menutup sheet dan menampilkan SnackBar berisi email',
      (tester) async {
        await pasangMasuk(tester);
        await tester.tap(find.text(AuthStrings.lupaSandi));
        await tester.pumpAndSettle();

        await tester.enterText(kolomSheet(), 'budi@mhs.ac.id');
        await tester.tap(tombolKirim());
        await tester.pumpAndSettle();

        expect(find.byType(BottomSheet), findsNothing);
        expect(
          find.text(AuthStrings.tautanTerkirim('budi@mhs.ac.id')),
          findsOneWidget,
        );
      },
    );
  });

  group('Masuk di layar lebar', () {
    testWidgets('1280×800: dua panel dan logo hanya muncul sekali', (
      tester,
    ) async {
      await pasang(tester, const MasukScreen(), ukuran: const Size(1280, 800));

      expect(find.byType(AuthBrandPanel), findsOneWidget);
      // Logo di atas form disembunyikan; yang tersisa hanya logo di panel brand.
      // 8-R3: MerekSirkel (logo + wordmark di atas form) tidak tampil di layar
      // lebar. 9-C16: logonya rumah maskot.
      expect(find.byType(RumahMaskot), findsOneWidget);
      expect(find.byType(LogoSirkel), findsNothing);
      expect(find.byType(MerekSirkel), findsNothing);
    });
  });

  group('Profil', () {
    Future<void> pasangProfil(WidgetTester tester) =>
        pasang(tester, const ProfilScreen());

    testWidgets('Ubah profil menyimpan nama baru dan teks di Profil berubah', (
      tester,
    ) async {
      await pasangProfil(tester);
      expect(find.text('Nadia Putri'), findsOneWidget);

      await ketuk(tester, find.text(ProfilStrings.ubahProfil));
      await tester.enterText(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(TextFormField),
        ),
        'Budi Santoso',
      );
      await ketuk(
        tester,
        find.widgetWithText(FilledButton, ProfilStrings.simpan),
      );

      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(find.text(ProfilStrings.profilDiperbarui), findsOneWidget);
      expect(DummyData.penggunaAktif.nama, 'Budi Santoso');
    });

    testWidgets('dialog Keluar: Batal tetap di Profil', (tester) async {
      await pasangProfil(tester);

      await ketuk(tester, find.text(ProfilStrings.keluar));
      expect(find.text(ProfilStrings.keluarJudul), findsOneWidget);

      await ketuk(tester, find.text(ProfilStrings.batal));
      expect(find.text(ProfilStrings.keluarJudul), findsNothing);
      expect(find.byType(ProfilScreen), findsOneWidget);
    });

    testWidgets(
      'dialog Keluar: Keluar membuka layar Masuk dan mengosongkan sesi',
      (tester) async {
        await pasangProfil(tester);

        await ketuk(tester, find.text(ProfilStrings.keluar));
        // Ada dua teks "Keluar" (menu dan tombol dialog); yang diketuk tombol dialog.
        await ketuk(
          tester,
          find.widgetWithText(TextButton, ProfilStrings.keluar),
        );

        expect(find.text(AuthStrings.masukJudul), findsOneWidget);
        expect(find.byType(ProfilScreen), findsNothing);
        expect(authDari(tester).pengguna, isNull);
      },
    );

    testWidgets('Jadi mentor membuka halaman "Data pengajuan mentor"', (
      tester,
    ) async {
      // 9-R23: formulirnya hanya untuk yang memenuhi syarat (dulu Nadia).
      masukSebagaiKakakTingkat();
      await pasangProfil(tester);

      await ketuk(tester, find.text(ProfilStrings.jadiMentor));

      // Iterasi 6 (6-R3): halaman penuh tahap 1, bukan sheet.
      expect(find.byType(PengajuanMentorScreen), findsOneWidget);
      expect(find.text(ProfilStrings.pengajuanJudul), findsOneWidget);
      expect(DummyData.statusMentor, StatusMentor.peserta);
    });

    testWidgets('mentor: kepala "Membimbing …" dan kartu Manfaat mentor', (
      tester,
    ) async {
      masukSebagaiKakakTingkat();
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await pasangProfil(tester);

      expect(
        find.text(ProfilStrings.membimbing(['Kalkulus I'])),
        findsOneWidget,
      );
      // Status mentor hanya di chip kepala, tidak diulang di menu.
      expect(labelStatus(ProfilStrings.peranMentor), findsOneWidget);
      expect(find.text(ProfilStrings.jadiMentor), findsNothing);
      await Scrollable.ensureVisible(
        tester.element(find.text(ProfilStrings.manfaatMentor)),
        alignment: 0.5,
      );
      expect(find.text(ProfilStrings.statSesiDipandu), findsOneWidget);
      // Mentor baru: 0 jam, belum ada ulasan → rating "–".
      expect(
        find.text(
          ProfilStrings.progresSertifikat(0, DummyData.jamMinimalSertifikat),
        ),
        findsOneWidget,
      );
      expect(find.text(ProfilStrings.tandaKosong), findsOneWidget);
      expect(find.text(ProfilStrings.lihatSertifikat), findsNothing);
    });

    testWidgets('menu Simpanan menampilkan Badge jumlah dan membuka Simpanan', (
      tester,
    ) async {
      DummyData.toggleSimpanSirkel('s1');
      await pasangProfil(tester);

      expect(
        find.descendant(of: find.byType(Badge), matching: find.text('1')),
        findsOneWidget,
      );

      await ketuk(tester, find.text(ProfilStrings.menuSimpanan));
      expect(find.byType(SimpananScreen), findsOneWidget);
    });
  });

  group('Simpanan', () {
    testWidgets('sirkel yang disimpan tampil di tab Sirkel', (tester) async {
      DummyData.toggleSimpanSirkel('s1');
      await pasang(tester, const SimpananScreen());

      expect(find.text(ProfilStrings.tabSirkel(1)), findsOneWidget);
      expect(find.text('Limit & Turunan'), findsOneWidget);
    });

    testWidgets('tanpa simpanan menampilkan pesan kosong', (tester) async {
      await pasang(tester, const SimpananScreen());

      expect(find.text(ProfilStrings.sirkelKosongJudul), findsOneWidget);
    });

    testWidgets('tab Materi menampilkan materi yang disimpan', (tester) async {
      DummyData.toggleSimpanMateri('m1');
      await pasang(tester, const SimpananScreen());

      await ketuk(tester, find.text(ProfilStrings.tabMateri(1)));

      expect(find.text(judulMateriM1), findsOneWidget);
    });
  });

  group('Iterasi 6 (6-R5): Simpanan TabBar & dialog Keluar', () {
    testWidgets('TabBar Sirkel / Materi berpindah isi', (tester) async {
      DummyData.toggleSimpanSirkel('s1');
      DummyData.toggleSimpanMateri('m1');
      await pasang(tester, const SimpananScreen());

      expect(find.byType(TabBar), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is SegmentedButton), findsNothing);
      expect(find.text('Limit & Turunan'), findsOneWidget);
      expect(find.text(judulMateriM1), findsNothing);

      await ketuk(tester, find.text(ProfilStrings.tabMateri(1)));
      expect(find.text(judulMateriM1), findsOneWidget);
      expect(find.text('Limit & Turunan'), findsNothing);

      await ketuk(tester, find.text(ProfilStrings.tabSirkel(1)));
      expect(find.text('Limit & Turunan'), findsOneWidget);
    });

    testWidgets('tab Materi kosong menampilkan pesan kosong', (tester) async {
      DummyData.toggleSimpanSirkel('s1');
      await pasang(tester, const SimpananScreen());
      await ketuk(tester, find.text(ProfilStrings.tabMateri(0)));
      expect(find.text(ProfilStrings.materiKosongJudul), findsOneWidget);
    });

    testWidgets('dialog Keluar: tombol Keluar berwarna error', (tester) async {
      await pasang(tester, const ProfilScreen());
      await ketuk(tester, find.text(ProfilStrings.keluar));

      expect(find.byType(AlertDialog), findsOneWidget);
      final tombol = tester.widget<TextButton>(
        find.widgetWithText(TextButton, ProfilStrings.keluar),
      );
      final skema = Theme.of(tester.element(find.byType(AlertDialog)))
          .colorScheme;
      expect(tombol.style?.foregroundColor?.resolve({}), skema.error);
    });
  });

  group('Iterasi 4: kekuatan kata sandi', () {
    test('kurang dari 6 karakter selalu lemah, walau lengkap', () {
      expect(AuthValidator.kekuatanSandi('Ab1!'), KekuatanSandi.lemah);
    });

    test('6 huruf kecil saja → lemah', () {
      expect(AuthValidator.kekuatanSandi('abcdef'), KekuatanSandi.lemah);
    });

    test('8 karakter + angka → sedang', () {
      expect(AuthValidator.kekuatanSandi('abcdef12'), KekuatanSandi.sedang);
    });

    test('8+ karakter, huruf besar & kecil, angka, simbol → kuat', () {
      expect(AuthValidator.kekuatanSandi('Abcdef12!'), KekuatanSandi.kuat);
    });

    testWidgets('indikator di Daftar berubah saat sandi diketik', (
      tester,
    ) async {
      await pasang(tester, const DaftarScreen());
      // Urutan kolom Iterasi 5: nama, NIM, email, kata sandi.
      final kolomSandi = find.byType(TextFormField).at(3);

      expect(find.text(AuthStrings.sandiLemah), findsNothing);

      await tester.enterText(kolomSandi, 'abcdef');
      await tester.pump();
      expect(find.text(AuthStrings.sandiLemah), findsOneWidget);

      await tester.enterText(kolomSandi, 'Abcdef12!');
      await tester.pump();
      expect(find.text(AuthStrings.sandiKuat), findsOneWidget);
      expect(find.text(AuthStrings.saranSandi), findsNothing);
    });
  });

  group('Iterasi 4: lencana dinamis', () {
    List<String> nama(List<ProgresLencana> daftar) =>
        daftar.map((p) => p.lencana.nama).toList();

    test('data awal: 2 didapat di depan, lalu yang paling dekat tercapai', () {
      final hasil = hitungProgresLencana(
        sirkelDiikuti: 3,
        jamBelajar: 24,
        materiTersimpan: 0,
        sirkelTersimpan: 0,
        mentor: false,
      );

      expect(hasil.where((p) => p.didapat), hasLength(2));
      expect(nama(hasil).take(3).toList(), [
        ProfilStrings.lencanaSirkelPertama,
        ProfilStrings.lencanaRajinHadir,
        ProfilStrings.lencanaAnggotaAktif, // 3/4, paling dekat
      ]);
    });

    test('nilai di atas target dibatasi: 6/4 tampil 4/4 dan rasio 1', () {
      final anggotaAktif = hitungProgresLencana(
        sirkelDiikuti: 6,
        jamBelajar: 0,
        materiTersimpan: 0,
        sirkelTersimpan: 0,
        mentor: false,
      ).firstWhere((p) => p.lencana.nama == ProfilStrings.lencanaAnggotaAktif);

      expect(anggotaAktif.didapat, isTrue);
      expect(anggotaAktif.nilaiTampil, targetAnggotaAktif);
      expect(anggotaAktif.rasio, 1.0);
    });

    test('mentor disetujui membuka lencana Mentor Sebaya', () {
      final mentorSebaya = hitungProgresLencana(
        sirkelDiikuti: 0,
        jamBelajar: 0,
        materiTersimpan: 0,
        sirkelTersimpan: 0,
        mentor: true,
      ).first;

      expect(mentorSebaya.lencana.nama, ProfilStrings.lencanaMentorSebaya);
      expect(mentorSebaya.didapat, isTrue);
    });

    testWidgets('Profil awal: Anggota Aktif masih 3/4', (tester) async {
      await pasang(tester, const ProfilScreen());

      expect(
        find.text(ProfilStrings.progres(3, targetAnggotaAktif)),
        findsOneWidget,
      );
    });

    testWidgets('setelah gabung sirkel ke-4, Anggota Aktif didapat', (
      tester,
    ) async {
      DummyData.gabung('s4');
      await pasang(tester, const ProfilScreen());

      expect(
        find.text(ProfilStrings.progres(3, targetAnggotaAktif)),
        findsNothing,
      );
      // Statistik "Lencana" ikut naik dari 2 menjadi 3.
      expect(progresLencanaSaatIni().where((p) => p.didapat), hasLength(3));
    });

    testWidgets('mengetuk lencana membuka detail berisi syarat', (
      tester,
    ) async {
      await pasang(tester, const ProfilScreen());

      await ketuk(tester, find.text(ProfilStrings.lencanaAnggotaAktif));

      expect(
        find.text(ProfilStrings.syaratAnggotaAktif(targetAnggotaAktif)),
        findsOneWidget,
      );
      expect(find.text(ProfilStrings.belumDidapat), findsOneWidget);
    });

    testWidgets('sheet Semua lencana menampilkan jumlah didapat', (
      tester,
    ) async {
      await pasang(tester, const ProfilScreen());

      await ketuk(tester, find.text(ProfilStrings.semua));

      expect(find.text(ProfilStrings.lencanaTerkumpul(2, 6)), findsOneWidget);
    });
  });

  group('Iterasi 4: Simpanan geser hapus & Urungkan', () {
    test('hapusDariDaftar mengembalikan daftar baru dan posisi asal', () {
      final hasil = hapusDariDaftar(['s1', 's2', 's3'], 's2');
      expect(hasil.daftar, ['s1', 's3']);
      expect(hasil.posisi, 1);
    });

    test(
      'hapusDariDaftar untuk id yang tidak ada → posisi -1, daftar tetap',
      () {
        final hasil = hapusDariDaftar(['s1'], 's9');
        expect(hasil.daftar, ['s1']);
        expect(hasil.posisi, -1);
      },
    );

    test('sisipkanKembali mengembalikan ke posisi semula, tanpa dobel', () {
      expect(sisipkanKembali(['s1', 's3'], 's2', 1), ['s1', 's2', 's3']);
      expect(sisipkanKembali(['s1', 's2'], 's2', 0), ['s1', 's2']);
      // Posisi di luar batas dipotong ke ujung daftar.
      expect(sisipkanKembali(['s1'], 's2', 9), ['s1', 's2']);
    });

    testWidgets(
      'geser kartu menghapus dari simpanan, Urungkan mengembalikannya',
      (tester) async {
        DummyData.toggleSimpanSirkel('s1');
        DummyData.toggleSimpanSirkel('s2');
        await pasang(tester, const SimpananScreen());

        // Kartu teratas = terakhir disimpan (s2). Geser ke kiri sampai terhapus.
        await tester.drag(find.text('Tree & Graph'), const Offset(-600, 0));
        await tester.pumpAndSettle();

        expect(DummyData.idSirkelDisimpan, ['s1']);
        expect(find.text(ProfilStrings.sirkelDihapus), findsOneWidget);

        await tester.tap(find.text(ProfilStrings.urungkan));
        await tester.pumpAndSettle();

        expect(DummyData.idSirkelDisimpan, ['s1', 's2']);
        expect(find.text('Tree & Graph'), findsOneWidget);
      },
    );

    testWidgets('9-E10: SnackBar Urungkan di Simpanan hilang sendiri setelah 4 '
        'detik', (tester) async {
      DummyData.toggleSimpanSirkel('s1');
      DummyData.toggleSimpanSirkel('s2');
      await pasang(tester, const SimpananScreen());
      await tester.drag(find.text('Tree & Graph'), const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(find.text(ProfilStrings.sirkelDihapus), findsOneWidget);
      expect(find.text(ProfilStrings.urungkan), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      expect(DummyData.idSirkelDisimpan, ['s1']);
    });
  });
  group('Iterasi 5 (5-R1–5-R4): akun & profil', () {
    test('AuthValidator.nim: wajib, 9 angka, aktif, dan belum terdaftar', () {
      expect(AuthValidator.nim(''), AuthStrings.nimWajib);
      expect(AuthValidator.nim('12345'), AuthStrings.nimFormat);
      expect(AuthValidator.nim('26110004A'), AuthStrings.nimFormat);
      // Iterasi 6: kode prodi 99 tetap valid (dipetakan ke salah satu prodi).
      expect(AuthValidator.nim('269900001'), isNull);
      expect(AuthValidator.nim('261200123'), isNull);
      // NIM milik akun terdaftar ditolak.
      expect(AuthValidator.nim('261200017'), AuthStrings.nimTerdaftar);
    });

    test('kolom lencana = lebar ÷ 88, dibatasi 3–6; kotak 48–72', () {
      expect(LencanaItem.kolomUntukLebar(200), 3);
      expect(LencanaItem.kolomUntukLebar(376), 4);
      expect(LencanaItem.kolomUntukLebar(2000), 6);
      expect(LencanaItem.ukuranUntukSel(40), LencanaItem.ukuranMin);
      expect(LencanaItem.ukuranUntukSel(200), LencanaItem.ukuranMaks);
    });

    for (final (ukuran, kolom) in [
      (const Size(360, 800), 3),
      (const Size(932, 430), 4),
      (const Size(1280, 800), 4),
    ]) {
      testWidgets(
        'Profil ${ukuran.width.toInt()}: $kolom lencana dalam satu baris',
        (tester) async {
          await pasang(tester, const ProfilScreen(), ukuran: ukuran);

          expect(find.byType(LencanaItem), findsNWidgets(kolom));
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('akun baru: statistik jam belajar 0', (tester) async {
      masukSebagaiKakakTingkat();
      await pasang(tester, const ProfilScreen());

      expect(DummyData.jumlahJamBelajar, 0);
      // Akun kakak tingkat belum pernah ikut sirkel: jam belajar 0.
      expect(
        find.descendant(
          of: find
              .ancestor(
                of: find.text(ProfilStrings.statJamBelajar),
                matching: find.byType(Column),
              )
              .first,
          matching: find.text('0'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Daftar: NIM dikenali → ringkasan prodi, angkatan, KRS', (
      tester,
    ) async {
      await pasang(tester, const DaftarScreen());

      expect(find.text(AuthStrings.infoMentor), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(1), '261200123');
      await tester.pump();

      // KRS mahasiswa baru SI = mata kuliah SI semester 1 + mata kuliah umum.
      final data = DummyData.cariDataAkademik('261200123')!;
      expect(
        find.text(
          AuthStrings.ringkasAkademik(
            'Sistem Informasi',
            2026,
            data.semester,
            data.krs.length,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Daftar: NIM sudah terdaftar → pesan & akun tidak dibuat', (
      tester,
    ) async {
      await pasang(tester, const DaftarScreen());
      final kolom = find.byType(TextFormField);

      await tester.enterText(kolom.at(0), 'Budi');
      await tester.enterText(kolom.at(1), AkunData.kakakTingkat.nim);
      await tester.enterText(kolom.at(2), 'budi@mhs.ac.id');
      await tester.enterText(kolom.at(3), 'rahasia');
      await ketuk(tester, find.byType(Checkbox));
      await ketuk(tester, tombolBuatAkun());

      expect(find.text(AuthStrings.nimTerdaftar), findsOneWidget);
      expect(DummyData.penggunaAktif.nama, 'Nadia Putri');
      expect(DummyData.emailTerdaftar('budi@mhs.ac.id'), isFalse);
    });

    testWidgets('Ubah profil: email, NIM, prodi hanya dibaca', (tester) async {
      await pasang(tester, const ProfilScreen());
      await ketuk(tester, find.text(ProfilStrings.ubahProfil));

      final sheet = find.byType(BottomSheet);
      expect(
        find.descendant(of: sheet, matching: find.byType(TextFormField)),
        findsOneWidget,
      );
      expect(find.text('nadia.putri@kampus.ac.id'), findsOneWidget);
      expect(find.text(ProfilStrings.emailTerhubung), findsOneWidget);
      expect(find.text(ProfilStrings.dataAkademik), findsNWidgets(3));
    });

    testWidgets('Ubah kata sandi: sandi lama salah, lalu berhasil', (
      tester,
    ) async {
      await pasang(tester, const ProfilScreen());
      await ketuk(tester, find.text(ProfilStrings.ubahProfil));
      await ketuk(tester, find.text(ProfilStrings.ubahSandi));

      Finder kolom(String label) => find.widgetWithText(TextFormField, label);
      Finder simpan() =>
          find.widgetWithText(FilledButton, ProfilStrings.simpan).last;

      await tester.enterText(kolom(ProfilStrings.sandiLama), 'salah123');
      await tester.enterText(kolom(ProfilStrings.sandiBaru), 'BaruKuat#9');
      await tester.enterText(
        kolom(ProfilStrings.sandiKonfirmasi),
        'BaruKuat#8',
      );
      await ketuk(tester, simpan());

      expect(find.text(ProfilStrings.sandiLamaSalah), findsOneWidget);
      expect(find.text(ProfilStrings.sandiTidakSama), findsOneWidget);
      expect(find.text(AuthStrings.sandiKuat), findsOneWidget);

      await tester.enterText(
        kolom(ProfilStrings.sandiLama),
        DummyData.kataSandiContoh,
      );
      await tester.enterText(
        kolom(ProfilStrings.sandiKonfirmasi),
        'BaruKuat#9',
      );
      await ketuk(tester, simpan());

      expect(find.text(ProfilStrings.sandiDiperbarui), findsOneWidget);
      expect(DummyData.cocokKataSandi('BaruKuat#9'), isTrue);
    });
  });
  group('Iterasi 5 (5-R6): detail interaksi akun & profil', () {
    testWidgets(
      'label kekuatan sandi berganti sesuai input (setelah animasi)',
      (tester) async {
        await pasang(tester, const DaftarScreen());
        final kolomSandi = find.byType(TextFormField).at(3);

        await tester.enterText(kolomSandi, 'abcdef');
        await tester.pumpAndSettle();
        expect(find.text(AuthStrings.sandiLemah), findsOneWidget);
        expect(find.byType(AnimatedSwitcher), findsWidgets);

        await tester.enterText(kolomSandi, 'Abcdef12!');
        await tester.pumpAndSettle();
        expect(find.text(AuthStrings.sandiKuat), findsOneWidget);
        expect(find.text(AuthStrings.sandiLemah), findsNothing);

        // Bilah AnimatedContainer selebar penuh untuk sandi kuat.
        final bilah = find.descendant(
          of: find.byType(IndikatorSandi),
          matching: find.byType(AnimatedContainer),
        );
        final lebarTrek = tester
            .getSize(
              find.ancestor(of: bilah, matching: find.byType(Container)).first,
            )
            .width;
        expect(tester.getSize(bilah).width, closeTo(lebarTrek, 0.5));
      },
    );

    testWidgets(
      'kartu data akademik muncul untuk NIM valid, hilang bila diubah',
      (tester) async {
        await pasang(tester, const DaftarScreen());
        final kolomNim = find.byType(TextFormField).at(1);
        final data = DummyData.cariDataAkademik('261200123')!;
        final ringkas = find.text(
          AuthStrings.ringkasAkademik(
            'Sistem Informasi',
            2026,
            data.semester,
            data.krs.length,
          ),
        );

        await tester.enterText(kolomNim, '261200123');
        await tester.pumpAndSettle();
        expect(ringkas, findsOneWidget);

        await tester.enterText(kolomNim, '26120012');
        await tester.pumpAndSettle();
        expect(ringkas, findsNothing);
      },
    );

    testWidgets('tombol pengajuan menampilkan jumlah mata kuliah terpilih', (
      tester,
    ) async {
      masukSebagaiKakakTingkat();
      await pasang(tester, const ProfilScreen());
      await ketuk(tester, find.text(ProfilStrings.jadiMentor));
      await isiDataPengajuan(tester);
      await ketuk(
        tester,
        find.widgetWithText(FilledButton, ProfilStrings.kirimData),
      );

      await ketuk(tester, find.widgetWithText(CheckboxListTile, 'Kalkulus I'));
      await ketuk(
        tester,
        find.widgetWithText(CheckboxListTile, 'B. Inggris Akademik'),
      );

      expect(
        find.widgetWithText(FilledButton, ProfilStrings.ajukanJumlah(2)),
        findsOneWidget,
      );
      // Baris tercentang diberi latar lembut (AnimatedContainer).
      expect(
        find.ancestor(
          of: find.widgetWithText(CheckboxListTile, 'Kalkulus I'),
          matching: find.byType(AnimatedContainer),
        ),
        findsWidgets,
      );
    });

    testWidgets(
      'statistik berhitung naik dan bilah lencana terisi penuh nilainya',
      (tester) async {
        await pasang(tester, const ProfilScreen());
        await tester.pumpAndSettle();

        // Nilai akhir sama dengan data (jam belajar Nadia).
        expect(
          find.text(formatJam(DummyData.jumlahJamBelajar)),
          findsOneWidget,
        );

        await ketuk(tester, find.text(ProfilStrings.semua));
        final progres = progresLencanaSaatIni();
        final bilah = tester
            .widgetList<LinearProgressIndicator>(
              find.descendant(
                of: find.byType(BilahProgres),
                matching: find.byType(LinearProgressIndicator),
              ),
            )
            .map((b) => b.value)
            .toList();
        // Urutan sheet sama dengan progresLencanaSaatIni; cek bilah yang terbangun.
        expect(bilah, isNotEmpty);
        for (var i = 0; i < bilah.length; i++) {
          expect(bilah[i], progres[i].rasio);
        }
      },
    );

    testWidgets('onboarding: ilustrasi diam (parallax 0) saat tidak digeser', (
      tester,
    ) async {
      await pasang(tester, const OnboardingScreen());
      await tester.pumpAndSettle();

      final geser = tester
          .widget<FractionalTranslation>(
            find.byType(FractionalTranslation).first,
          )
          .translation;
      expect(geser, Offset.zero);
      expect(find.byType(PageIndicator), findsOneWidget);
    });
  });
  group('Iterasi 5 (5.5b): label peran statis di kepala Profil', () {
    Color warnaLabel(WidgetTester tester, String teks) {
      // 6.5b: label peran = LabelStatus (Text.rich ikon + teks).
      final label = find.byKey(ProfilScreen.kunciLabelPeran);
      expect(tester.widget<LabelStatus>(label).teksTampil, teks);
      return tester
          .widget<Text>(find.descendant(of: label, matching: find.byType(Text)))
          .style!
          .color!;
    }

    ColorScheme skema(WidgetTester tester) =>
        Theme.of(tester.element(find.byType(ProfilScreen))).colorScheme;

    testWidgets('peserta: teks "Peserta" onSurfaceVariant, tanpa Chip', (
      tester,
    ) async {
      await pasang(tester, const ProfilScreen());

      expect(find.byType(Chip), findsNothing);
      expect(
        warnaLabel(tester, ProfilStrings.peranPeserta),
        skema(tester).onSurfaceVariant,
      );
    });

    // 9-R4 (T2): label peran "Sedang ditinjau"; keterangan "Sedang
    // diverifikasi" di bawahnya dihapus (dulu dobel).
    testWidgets(
      'menunggu: "Sedang ditinjau" tertiary, tanpa keterangan dobel',
      (tester) async {
        masukSebagaiKakakTingkat();
        AuthProvider().ajukanMentor(['Kalkulus I']);
        await pasang(tester, const ProfilScreen());

        expect(find.byType(Chip), findsNothing);
        expect(ProfilStrings.peranMenunggu, 'Sedang ditinjau');
        expect(
          warnaLabel(tester, ProfilStrings.peranMenunggu),
          skema(tester).tertiary,
        );
        expect(find.text(ProfilStrings.peranMenunggu), findsNothing);
        expect(labelStatus(ProfilStrings.peranMenunggu), findsOneWidget);
      },
    );

    testWidgets('mentor: "Mentor" primary + "Membimbing …"', (tester) async {
      masukSebagaiKakakTingkat();
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await pasang(tester, const ProfilScreen());

      expect(find.byType(Chip), findsNothing);
      expect(
        warnaLabel(tester, ProfilStrings.peranMentor),
        skema(tester).primary,
      );
      expect(
        find.text(ProfilStrings.membimbing(['Kalkulus I'])),
        findsOneWidget,
      );
    });
  });
  group('Iterasi 6 (6-R2): Daftar unik & layar akun aman keyboard', () {
    testWidgets('NIM & email: pesan dari data akademik dan akun terdaftar', (
      tester,
    ) async {
      await pasang(tester, const DaftarScreen());
      final kolom = find.byType(TextFormField);
      String nimTerisi() =>
          tester.widget<TextFormField>(kolom.at(1)).controller!.text;

      // Keyboard angka: huruf dibuang dan panjang dibatasi 9 digit.
      await tester.enterText(kolom.at(1), 'ab12cd');
      await tester.pump();
      expect(nimTerisi(), '12');
      await tester.enterText(kolom.at(1), '1234567890');
      await tester.pump();
      expect(nimTerisi(), '123456789');

      await tester.enterText(kolom.at(0), 'Budi Santoso');
      await tester.enterText(kolom.at(1), '991100001');
      await tester.enterText(kolom.at(2), 'Nadia.Putri@kampus.ac.id');
      await tester.enterText(kolom.at(3), 'rahasia');
      await ketuk(tester, find.byType(Checkbox));
      await ketuk(tester, tombolBuatAkun());

      expect(find.text(AkademikData.pesanAngkatanBelumMulai), findsOneWidget);
      expect(find.text(AuthStrings.emailTerdaftar), findsOneWidget);
      expect(find.text(_tandaBeranda), findsNothing);

      // Setelah tombol ditekan, pesan diperbarui saat mengetik.
      await tester.enterText(kolom.at(1), '101100001');
      await tester.pump();
      expect(find.text(AkademikData.pesanNimTidakAktif), findsOneWidget);
      await tester.enterText(kolom.at(1), AkunData.nadia.nim);
      await tester.pump();
      expect(find.text(AuthStrings.nimTerdaftar), findsOneWidget);
      expect(DummyData.emailTerdaftar('budi@mhs.ac.id'), isFalse);
    });

    testWidgets('Daftar: proses buat akun menampilkan spinner di tombol', (
      tester,
    ) async {
      await pasang(tester, const DaftarScreen());
      final kolom = find.byType(TextFormField);
      await tester.enterText(kolom.at(0), 'Budi Santoso');
      await tester.enterText(kolom.at(1), '261200123');
      await tester.enterText(kolom.at(2), 'budi@mhs.ac.id');
      await tester.enterText(kolom.at(3), 'rahasia');
      await ketuk(tester, find.byType(Checkbox));

      // Tombol di bawah lipatan layar: gulir dulu. Bukan helper ketuk, karena
      // pumpAndSettle setelah tap membuat spinner tidak sempat terlihat.
      await Scrollable.ensureVisible(
        tester.element(tombolBuatAkun()),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(tombolBuatAkun());
      await tester.pump();
      expect(find.byType(SpinnerTombol), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text(_tandaBeranda), findsOneWidget);
    });

    /// 7.5: batas atas keyboard tiruan di HP landscape 915×412.
    final batasKeyboard = _hpLandscape.height - _tinggiKeyboardLandscape;

    /// 7.5: keyboard tiruan + padding sistem seperti HP nyata.
    void pasangKeyboard(WidgetTester tester) => _aturKeyboardTiruan(tester);

    /// Memfokuskan [kolom] lalu memastikan teksnya tampil di atas keyboard.
    Future<void> fokusDanCekTerlihat(WidgetTester tester, Finder kolom) async {
      await ketuk(tester, kolom);
      final teks = find.descendant(
        of: kolom,
        matching: find.byType(EditableText),
      );
      expect(tester.widget<EditableText>(teks).focusNode.hasFocus, isTrue);
      final kotak = tester.getRect(teks);
      expect(kotak.top, greaterThanOrEqualTo(0));
      expect(kotak.bottom, lessThanOrEqualTo(batasKeyboard));
    }

    testWidgets('Masuk 915×412 + keyboard: tanpa overflow, kolom terlihat', (
      tester,
    ) async {
      await pasang(tester, const MasukScreen(), ukuran: _hpLandscape);
      pasangKeyboard(tester);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      // Panel identitas tetap ada, tetapi ilustrasinya disembunyikan.
      expect(find.byType(AuthBrandPanel), findsOneWidget);
      expect(find.image(const AssetImage(AppAssets.onboarding1)), findsNothing);
      await fokusDanCekTerlihat(tester, find.byType(TextFormField).at(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Daftar 915×412 + keyboard: tanpa overflow, kolom terlihat', (
      tester,
    ) async {
      await pasang(tester, const DaftarScreen(), ukuran: _hpLandscape);
      pasangKeyboard(tester);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await fokusDanCekTerlihat(tester, find.byType(TextFormField).at(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Atur ulang kata sandi di landscape + keyboard: email terlihat',
      (tester) async {
        await pasang(tester, const MasukScreen(), ukuran: _hpLandscape);
        await ketuk(tester, find.text(AuthStrings.lupaSandi));
        pasangKeyboard(tester);
        await tester.pumpAndSettle();

        // Padat: kalimat penjelasan disembunyikan.
        expect(find.text(AuthStrings.lupaSandiPesan), findsNothing);
        await fokusDanCekTerlihat(
          tester,
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(TextFormField),
          ),
        );
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Iterasi 6 (6-R3): pengajuan mentor 2 tahap', () {
    Finder tombolKirimData() =>
        find.widgetWithText(FilledButton, ProfilStrings.kirimData);

    // 9-R6 (V1): dulu Kirim data baru aktif setelah semua isian lengkap.
    testWidgets('tahap 1: Kirim data selalu aktif; galat setiap bagian hilang '
        'begitu diperbaiki', (tester) async {
      masukSebagaiKakakTingkat();
      await pasang(tester, const ProfilScreen());
      await ketuk(tester, find.text(ProfilStrings.jadiMentor));

      // Ringkasan akademik otomatis (IPK dari transkrip).
      expect(
        find.text(ProfilStrings.angkaIpk(DummyData.akademikAktif().ipk)),
        findsOneWidget,
      );
      expect(
        tester.widget<FilledButton>(tombolKirimData()).onPressed,
        isNotNull,
      );

      await ketuk(tester, find.widgetWithText(FilterChip, 'Sen'));
      await isi(tester, kolomAlasan(), 'Saya suka mengajar.');
      expect(find.text(ProfilStrings.alasanMinimal(30)), findsOneWidget);
      await ketuk(tester, find.text(ProfilStrings.setujuData));

      await isi(tester, kolomAlasan(), _alasanContoh);
      // Teks galat memudar beberapa frame sebelum diganti teks bantuan.
      await tester.pumpAndSettle();
      expect(find.text(ProfilStrings.alasanMinimal(30)), findsNothing);
      // Belum unggah transkrip → galat transkrip saja, data tidak dikirim.
      await ketuk(tester, tombolKirimData());
      expect(find.text(ProfilStrings.transkripWajib), findsOneWidget);
      expect(find.byType(TeksGalat), findsOneWidget);
      expect(find.text(ProfilStrings.memeriksaData), findsNothing);
      expect(authDari(tester).pengajuanMentor, isNull);

      final unggah = find.text(ProfilStrings.unggahTranskrip);
      await Scrollable.ensureVisible(tester.element(unggah), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(unggah);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text(ProfilStrings.mengunggah), findsOneWidget);
      await tester.pumpAndSettle();
      expect(
        find.text(
          ProfilStrings.transkripTerunggah(
            ProfilStrings.namaTranskrip(AkunData.kakakTingkat.nim),
          ),
        ),
        findsOneWidget,
      );
      expect(find.byType(TeksGalat), findsNothing);

      // Persetujuan dicabut → galat centang, data tetap tidak dikirim.
      await ketuk(tester, find.text(ProfilStrings.setujuData));
      expect(find.text(ProfilStrings.setujuDataWajib), findsOneWidget);
      await ketuk(tester, tombolKirimData());
      expect(find.text(ProfilStrings.pilihJudul), findsNothing);
      expect(authDari(tester).pengajuanMentor, isNull);
    });

    testWidgets(
      'Nadia (semester 1): langsung "Belum memenuhi syarat", tanpa formulir',
      (tester) async {
        // 9-R23: dulu baru diketahui setelah "Kirim data".
        await pasang(tester, const ProfilScreen());
        await ketuk(tester, find.text(ProfilStrings.jadiMentor));

        expect(find.text(ProfilStrings.hasilJudul), findsOneWidget);
        expect(find.text(ProfilStrings.belumMemenuhiJudul), findsOneWidget);
        expect(find.text(ProfilStrings.kirimData), findsNothing);
        expect(authDari(tester).pengajuanMentor, isNull);
        expect(DummyData.statusMentor, StatusMentor.peserta);

        await ketuk(
          tester,
          find.widgetWithText(FilledButton, ProfilStrings.kembali),
        );
        expect(find.byType(PengajuanMentorScreen), findsNothing);
        expect(find.byType(ProfilScreen), findsOneWidget);
      },
    );

    testWidgets(
      'kakak tingkat: "Kirim data" memeriksa dengan dialog proses ±3 detik',
      (tester) async {
        masukSebagaiKakakTingkat();
        await pasang(tester, const ProfilScreen());
        await ketuk(tester, find.text(ProfilStrings.jadiMentor));
        await isiDataPengajuan(tester);

        await tester.tap(
          find.widgetWithText(FilledButton, ProfilStrings.kirimData),
        );
        await tester.pump();
        // Dialog proses dengan CircularProgressIndicator.
        expect(find.byType(DialogProses), findsOneWidget);
        expect(find.text(ProfilStrings.memeriksaData), findsOneWidget);
        // 9-R10: tombol Kirim data di belakangnya juga berindikator.
        expect(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.byType(CircularProgressIndicator),
          ),
          findsOneWidget,
        );
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        expect(find.text(ProfilStrings.pilihJudul), findsOneWidget);
        expect(authDari(tester).pengajuanMentor, isNotNull);
        expect(DummyData.statusMentor, StatusMentor.peserta);
      },
    );

    testWidgets(
      'kakak tingkat: tahap 2, S&K wajib, tersimpan, mentor setelah 30 detik',
      (tester) async {
        masukSebagaiKakakTingkat();
        await pasang(tester, const ProfilScreen());
        await ketuk(tester, find.text(ProfilStrings.jadiMentor));
        await isiDataPengajuan(tester);
        await ketuk(
          tester,
          find.widgetWithText(FilledButton, ProfilStrings.kirimData),
        );

        // Lolos syarat umum (semester ≥ 3, IPK ≥ 3,00) → tahap 2.
        expect(find.text(ProfilStrings.pilihJudul), findsOneWidget);
        // Yang tidak lolos terkumpul di ExpansionTile tertutup.
        final gagal = DummyData.akademikAktif().transkrip.keys
            .where((mk) => !DummyData.cekSyaratMentor(mk).lolos)
            .length;
        expect(find.widgetWithText(ListTile, 'Basis Data'), findsNothing);
        await ketuk(
          tester,
          find.text(ProfilStrings.belumMemenuhiJumlah(gagal)),
        );
        expect(
          find.descendant(
            of: find.widgetWithText(ListTile, 'Basis Data'),
            matching: find.text('Nilai B (minimal A-)'),
          ),
          findsOneWidget,
        );

        await ketuk(
          tester,
          find.widgetWithText(CheckboxListTile, 'Kalkulus I'),
        );
        final ajukan = find.widgetWithText(
          FilledButton,
          ProfilStrings.ajukanJumlah(1),
        );
        // 9-R6 (V1): S&K belum disetujui → galat di centang, belum terkirim.
        // Kartu S&K sudah terbuka sejak awal.
        expect(find.text(ProfilStrings.syaratKetentuan.first), findsOneWidget);
        await ketuk(tester, ajukan);
        expect(find.text(ProfilStrings.setujuSkWajib), findsOneWidget);
        expect(DummyData.statusMentor, StatusMentor.peserta);
        await ketuk(tester, find.text(ProfilStrings.setujuSk));
        expect(find.text(ProfilStrings.setujuSkWajib), findsNothing);
        expect(find.text(ProfilStrings.manfaatJadwal), findsOneWidget);

        await ketuk(tester, ajukan);

        expect(find.byType(PengajuanMentorScreen), findsNothing);
        expect(find.text(ProfilStrings.pengajuanDikirim), findsOneWidget);
        expect(DummyData.statusMentor, StatusMentor.menunggu);
        expect(labelStatus(ProfilStrings.peranMenunggu), findsOneWidget);
        expect(find.text(ProfilStrings.jadiMentor), findsNothing);

        // Data pengajuan tersimpan di AuthProvider.
        final data = authDari(tester).pengajuanMentor!;
        expect(data.hari, {DateTime.monday});
        expect(data.alasan, _alasanContoh);
        expect(
          data.namaTranskrip,
          'transkrip_${AkunData.kakakTingkat.nim}.pdf',
        );
        expect(data.mataKuliah, ['Kalkulus I']);

        // Persetujuan otomatis 30 detik (waktu acuan).
        final nanti = DateTime.now().add(const Duration(seconds: 31));
        expect(DummyData.statusMentorSejak(nanti), StatusMentor.mentor);
        expect(DummyData.mataKuliahMentorSejak(nanti), ['Kalkulus I']);
      },
    );
  });

  group('Iterasi 6 (6.3a): status mentor berubah tepat waktu', () {
    const kunciLonceng = ValueKey('lonceng-uji');

    /// Profil dengan penghitung lonceng (jumlah notifikasi belum dibaca) di
    /// AppBar, untuk memeriksa badge ikut berubah tanpa navigasi.
    Widget profilDenganLonceng() => Scaffold(
      appBar: AppBar(
        title: const Text('Uji'),
        actions: [
          Builder(
            builder: (context) => Text(
              '${context.watch<NotifikasiProvider>().jumlahBelumDibaca}',
              key: kunciLonceng,
            ),
          ),
        ],
      ),
      body: const ProfilScreen(),
    );

    int lonceng(WidgetTester tester) =>
        int.parse(tester.widget<Text>(find.byKey(kunciLonceng)).data!);

    /// Mengajukan mentor Kalkulus I lewat halaman pengajuan 2 tahap.
    Future<void> ajukanLewatHalaman(WidgetTester tester) async {
      await ketuk(tester, find.text(ProfilStrings.jadiMentor));
      await isiDataPengajuan(tester);
      await ketuk(
        tester,
        find.widgetWithText(FilledButton, ProfilStrings.kirimData),
      );
      await ketuk(tester, find.widgetWithText(CheckboxListTile, 'Kalkulus I'));
      await ketuk(tester, find.text(ProfilStrings.setujuSk));
      await ketuk(
        tester,
        find.widgetWithText(FilledButton, ProfilStrings.ajukanJumlah(1)),
      );
    }

    testWidgets(
      'setelah Ajukan, 30 detik kemudian Profil jadi mentor & lonceng bertambah',
      (tester) async {
        masukSebagaiKakakTingkat();
        await pasang(tester, profilDenganLonceng());
        final awal = lonceng(tester);

        await ajukanLewatHalaman(tester);
        expect(labelStatus(ProfilStrings.peranMenunggu), findsOneWidget);
        // Kabar "sedang diverifikasi".
        expect(lonceng(tester), awal + 1);

        // Belum 30 detik: masih menunggu.
        await tester.pump(const Duration(seconds: 20));
        expect(labelStatus(ProfilStrings.peranMenunggu), findsOneWidget);

        // Timer AuthProvider berbunyi tepat saat peninjauan selesai, tanpa
        // navigasi atau bangun ulang layar dari luar.
        await tester.pump(const Duration(seconds: 10));
        await tester.pump();
        expect(DummyData.statusMentor, StatusMentor.mentor);
        expect(labelStatus(ProfilStrings.peranMenunggu), findsNothing);
        expect(labelStatus(ProfilStrings.peranMentor), findsWidgets);
        // Kabar "Pengajuan mentor disetujui" + 9-R2: kabar lencana baru
        // Mentor Sebaya (PemantauLencana), jadi bertambah 2 sejak pengajuan.
        expect(lonceng(tester), awal + 3);
        final daftar = Provider.of<NotifikasiProvider>(
          tester.element(find.byType(ProfilScreen)),
          listen: false,
        ).daftar;
        expect(daftar.any((n) => n.id == DummyData.idMentorDisetujui), isTrue);
        expect(
          daftar.map((n) => n.teks),
          contains(
            ProfilStrings.kabarLencanaBaru(
              ProfilStrings.lencanaMentorSebaya,
              ProfilStrings.syaratMentorSebaya,
            ),
          ),
        );
      },
    );

    testWidgets('keluar akun membatalkan Timer persetujuan', (tester) async {
      masukSebagaiKakakTingkat();
      await pasang(tester, profilDenganLonceng());
      await ajukanLewatHalaman(tester);

      authDari(tester).keluar();
      await tester.pump(const Duration(seconds: 31));

      // Timer dibatalkan: peninjauan tidak ditandai selesai (waktu nyata di
      // lingkungan test belum lewat 30 detik).
      expect(DummyData.statusMentor, StatusMentor.menunggu);
    });

    test('tanpa pantauPeninjauan (objek uji) tidak menjadwalkan Timer', () {
      masukSebagaiKakakTingkat();
      final auth = AuthProvider(sudahMasuk: true);
      expect(auth.pantauPeninjauan, isFalse);
      expect(auth.ajukanMentor(['Kalkulus I']), isTrue);
      expect(DummyData.sisaPeninjauanMentor(DateTime.now()), isNotNull);
      auth.dispose();
    });
  });

  group('Iterasi 6 (6-R4): tur pengenalan akun baru', () {
    testWidgets(
      'setelah daftar: tur muncul (bisa dilewati), ketuk sorotan maju, terakhir menutup',
      (tester) async {
        tester.view.devicePixelRatio = 3.0;
        tester.view.physicalSize = const Size(360, 800) * 3.0;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              home: const DaftarScreen(),
              routes: {
                AppRoutes.home: (_) => const MainShell(),
                AppRoutes.pengajuanMentor: (_) => const PengajuanMentorScreen(),
              },
            ),
          ),
        );

        final kolom = find.byType(TextFormField);
        await tester.enterText(kolom.at(0), 'Budi Santoso');
        await tester.enterText(kolom.at(1), '261200123');
        await tester.enterText(kolom.at(2), 'budi@mhs.ac.id');
        await tester.enterText(kolom.at(3), 'rahasia');
        await ketuk(tester, find.byType(Checkbox));
        await ketuk(tester, tombolBuatAkun());

        // Tur muncul otomatis. 9-R6: dengan tombol Lewati (keputusan lama
        // "tanpa Lewati" dicabut). 7-R2: kartu sambutan lebih dulu, lalu
        // "Mulai tur" membuka langkah 1.
        expect(find.byType(MainShell), findsOneWidget);
        expect(find.text(TurStrings.sambutanJudul), findsOneWidget);
        expect(find.text(TurStrings.lewati), findsOneWidget);
        await ketuk(tester, find.text(TurStrings.mulaiTur));
        expect(find.text(TurStrings.sambutanJudul), findsNothing);
        expect(indikatorTur(1), findsOneWidget);
        // 9-R1: langkah 1 = langkah lihat: tombol Lanjut, tanpa "Ketuk …".
        expect(find.textContaining('untuk lanjut'), findsNothing);
        expect(
          find.widgetWithText(FilledButton, TurStrings.lanjut),
          findsOneWidget,
        );
        expect(find.text(TurStrings.lewati), findsOneWidget);

        // Ketukan di luar sorotan tidak memajukan tur.
        await tester.tapAt(const Offset(4, 4));
        await tester.pumpAndSettle();
        expect(indikatorTur(1), findsOneWidget);

        MainShellState shell() =>
            tester.state<MainShellState>(find.byType(MainShell));
        // 9-R1: 8 langkah; tab hanya berubah lewat langkah tab.
        for (var ke = 1; ke <= jumlahLangkahTur; ke++) {
          expect(indikatorTur(ke), findsOneWidget);
          expect(shell().indexAktif, tabLangkahTurUji[ke - 1]);
          await majuLangkahTur(tester, ke);
        }

        // 7-R2: langkah terakhir membuka kartu ringkasan (pengganti SnackBar);
        // "Mulai belajar" menutup tur dan kembali ke Beranda.
        expect(find.text(TurStrings.ringkasanJudul), findsOneWidget);
        for (final poin in [
          TurStrings.ringkasanCari,
          TurStrings.ringkasanJadwal,
          TurStrings.ringkasanMateri,
        ]) {
          expect(find.text(poin), findsOneWidget);
        }
        expect(authDari(tester).akunBaru, isTrue);
        await ketuk(tester, find.text(TurStrings.mulaiBelajar));
        expect(find.text(TurStrings.ringkasanJudul), findsNothing);
        expect(find.byType(SnackBar), findsNothing);
        expect(shell().indexAktif, MainShell.tabBeranda);
        expect(authDari(tester).akunBaru, isFalse);
      },
    );
  });

  group('Iterasi 6 (6.3b): tur di layar lebar', () {
    testWidgets(
      '1280×800: sorotan tab Materi di rail mencakup label (ketuk label maju)',
      (tester) async {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(1280, 800);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          pasangDenganProvider(
            MaterialApp(theme: AppTheme.light(), home: const MainShell()),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(NavigationRail), findsOneWidget);

        final shell = tester.state<MainShellState>(find.byType(MainShell));
        // Tidak di-await: Future selesai saat tur ditutup.
        mulaiTur(shell.context, shell: shell);
        await tester.pumpAndSettle();
        await tester.tap(find.text(TurStrings.mulaiTur));
        await tester.pumpAndSettle();

        // 9-R1: langkah 1–4 (Beranda, tab Jelajah di rail, cari, kartu).
        for (var ke = 1; ke <= 4; ke++) {
          expect(indikatorTur(ke), findsOneWidget);
          await majuLangkahTur(tester, ke);
        }

        // Langkah 5: tab Materi di rail. Label dan ikon sama-sama di dalam
        // sorotan, jadi mengetuk tengah LABEL (bukan ikon) memajukan tur.
        expect(indikatorTur(5), findsOneWidget);
        final label = find.byKey(TurKunci.navMateriRailLabel);
        expect(label, findsOneWidget);
        final ikon = tester.getRect(find.byKey(TurKunci.navMateriRail));
        final pusatLabel = tester.getCenter(label);
        // Pusat label berada di bawah ikon (di luar kotak ikon).
        expect(pusatLabel.dy, greaterThan(ikon.bottom));
        await tester.tapAt(pusatLabel);
        await tester.pumpAndSettle();

        expect(indikatorTur(6), findsOneWidget);
      },
    );
  });

  group('6.5 (6-R6): konsistensi tampilan', () {
    testWidgets('Profil: judul halaman & label peran = LabelStatus', (
      tester,
    ) async {
      await pasang(tester, const ProfilScreen());
      expect(find.text(ProfilStrings.judul), findsOneWidget);
      final label = tester.widget<LabelStatus>(
        find.byKey(ProfilScreen.kunciLabelPeran),
      );
      expect(label.jenis, JenisStatus.peserta);
    });

    testWidgets('Profil menunggu & mentor memakai jenis status bersama', (
      tester,
    ) async {
      masukSebagaiKakakTingkat();
      AuthProvider().ajukanMentor(['Kalkulus I']);
      await pasang(tester, const ProfilScreen());
      JenisStatus jenis() => tester
          .widget<LabelStatus>(find.byKey(ProfilScreen.kunciLabelPeran))
          .jenis;
      expect(jenis(), JenisStatus.menunggu);
      // 9-C15: jam pasir yang berjalan menggantikan ikon diamnya.
      expect(find.byType(IkonJamPasir), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      DummyData.resetUntukTes();
      masukSebagaiKakakTingkat();
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await pasang(tester, const ProfilScreen());
      expect(jenis(), JenisStatus.terverifikasi);
      expect(find.byIcon(Icons.verified), findsOneWidget);
    });

    testWidgets('Pengajuan mentor: bar aksi = BarAksiBawah, jam "13.00"', (
      tester,
    ) async {
      masukSebagaiKakakTingkat();
      await pasang(tester, const PengajuanMentorScreen());
      expect(find.byType(BarAksiBawah), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BarAksiBawah),
          matching: find.text(ProfilStrings.kirimData),
        ),
        findsOneWidget,
      );
      expect(find.text(formatJamMenitDari(13, 0)), findsOneWidget);
      expect(find.text(formatJamMenitDari(16, 0)), findsOneWidget);
    });

    testWidgets('ilustrasi onboarding berbingkai hanya di tema gelap', (
      tester,
    ) async {
      Future<Iterable<DecoratedBox>> bingkai(ThemeMode mode) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          KeyedSubtree(
            key: UniqueKey(),
            child: MaterialApp(
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: mode,
              home: const OnboardingScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(BingkaiIlustrasi), findsOneWidget);
        return tester.widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(BingkaiIlustrasi),
            matching: find.byType(DecoratedBox),
          ),
        );
      }

      expect(await bingkai(ThemeMode.light), isEmpty);
      final gelap = await bingkai(ThemeMode.dark);
      expect(gelap, hasLength(1));
      // 9-E15: bingkainya kaca isi.
      final hias = gelap.first.decoration as ShapeDecoration;
      expect(hias.color, AppTheme.dark().extension<BahanIsi>()!.kartu);
      expect(hias.shape, isA<BentukKaca>());
    });
  });

  group('Iterasi 7 (7.5b): tingkat akhir & khusus S1', () {
    testWidgets(
      'Daftar NIM tingkat akhir: "Tingkat akhir", bukan "Semester N"',
      (tester) async {
        // Angkatan yang semester berjalannya 9–14 dicari dari data (tidak
        // menulis angka semester tetap).
        final tahun = DateTime.now().year;
        final nim =
            [
              for (var a = tahun - 7; a <= tahun; a++)
                '${(a % 100).toString().padLeft(2, '0')}1110868',
            ].firstWhere(
              (n) => DummyData.cariDataAkademik(n)?.tingkatAkhir ?? false,
            );
        final data = DummyData.cariDataAkademik(nim)!;

        await pasang(tester, const DaftarScreen());
        await tester.enterText(find.byType(TextFormField).at(1), nim);
        await tester.pump();

        expect(
          find.text(
            AuthStrings.ringkasAkademik(
              data.prodi,
              data.angkatan,
              data.semester,
              data.krs.length,
            ),
          ),
          findsOneWidget,
        );
        expect(find.textContaining(AppStrings.tingkatAkhir), findsOneWidget);
        expect(find.textContaining('Semester ${data.semester}'), findsNothing);
      },
    );

    testWidgets('Daftar: helper NIM S1; Ketentuan memuat poin S1', (
      tester,
    ) async {
      expect(AuthStrings.helperNim, contains('S1'));
      await pasang(tester, const DaftarScreen());
      expect(find.text(AuthStrings.helperNim), findsOneWidget);

      final poinS1 = AuthStrings.poinKetentuan.first;
      expect(poinS1.$1, contains('S1'));
      await pasang(tester, const KetentuanScreen());
      await tester.pumpAndSettle();
      expect(find.text(poinS1.$1), findsOneWidget);
      expect(find.text(poinS1.$2), findsOneWidget);
    });
  });

  group('Iterasi 7 (7-R1): ketentuan penggunaan', () {
    Finder tombolMengerti() =>
        find.widgetWithText(FilledButton, AuthStrings.sayaMengerti);
    bool tercentang(WidgetTester tester) =>
        tester.widget<Checkbox>(find.byType(Checkbox)).value ?? false;

    /// Memasang Daftar lalu menggulir baris persetujuan ke layar.
    Future<void> pasangDaftar(WidgetTester tester) async {
      await pasang(tester, const DaftarScreen());
      await Scrollable.ensureVisible(
        tester.element(find.byType(Checkbox)),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'tautan membuka Ketentuan; "Saya mengerti" mencentang persetujuan',
      (tester) async {
        await pasangDaftar(tester);
        expect(tercentang(tester), isFalse);

        await tester.tapOnText(
          find.textRange.ofSubstring(AuthStrings.tautanKetentuan),
        );
        await tester.pumpAndSettle();
        expect(find.byType(KetentuanScreen), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.text(AuthStrings.ketentuanJudul),
          ),
          findsOneWidget,
        );
        expect(find.text(AuthStrings.poinKetentuan.first.$1), findsOneWidget);
        // 7.5b: poin "Sirkel untuk mahasiswa S1" menambah satu poin (8).
        expect(AuthStrings.poinKetentuan.length, inInclusiveRange(6, 8));

        await tester.tap(tombolMengerti());
        await tester.pumpAndSettle();
        expect(find.byType(KetentuanScreen), findsNothing);
        expect(tercentang(tester), isTrue);
      },
    );

    testWidgets(
      'kembali tanpa "Saya mengerti" tidak mencentang; bagian lain baris tetap mencentang',
      (tester) async {
        await pasangDaftar(tester);
        await tester.tapOnText(
          find.textRange.ofSubstring(AuthStrings.tautanKetentuan),
        );
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.byType(KetentuanScreen), findsNothing);
        expect(tercentang(tester), isFalse);

        // Mengetuk kalimat di luar tautan mencentang lalu melepas Checkbox.
        final awal = find.textRange.ofSubstring(AuthStrings.setujuAwal.trim());
        await tester.tapOnText(awal);
        await tester.pumpAndSettle();
        expect(tercentang(tester), isTrue);
        expect(find.byType(KetentuanScreen), findsNothing);
        await tester.tapOnText(awal);
        await tester.pumpAndSettle();
        expect(tercentang(tester), isFalse);
      },
    );

    testWidgets('dari Tentang: Ketentuan tanpa tombol "Saya mengerti"', (
      tester,
    ) async {
      await pasang(tester, const TentangScreen());
      final baris = find.widgetWithText(ListTile, AuthStrings.ketentuanJudul);
      // ListView lazy: gulir dulu sampai baris terlihat.
      await tester.scrollUntilVisible(
        baris,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await ketuk(tester, baris);

      expect(find.byType(KetentuanScreen), findsOneWidget);
      expect(tombolMengerti(), findsNothing);
      expect(find.byType(BarAksiBawah), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(TentangScreen), findsOneWidget);
    });
  });

  group('Iterasi 7 (7-R3): kelola mata kuliah mentor', () {
    /// Mata kuliah di transkrip pengguna aktif yang lolos syarat mentor tetapi
    /// belum terverifikasi (dibaca dari data, tanpa nama tetap).
    List<String> calonTambahan() => [
      for (final mk in DummyData.akademikAktif().transkrip.keys)
        if (DummyData.cekSyaratMentor(mk).lolos &&
            !DummyData.mataKuliahMentorAktif.contains(mk))
          mk,
    ];

    /// Pilihan di DropdownMenu "Mata kuliah" Buat Sirkel (bukan Lokasi).
    List<String> entriBuatSirkel(WidgetTester tester) => [
      for (final e
          in tester
              .widget<DropdownMenu<String>>(
                find.byWidgetPredicate(
                  (w) =>
                      w is DropdownMenu<String> &&
                      w.label is Text &&
                      (w.label! as Text).data == BuatSirkelStrings.mataKuliah,
                ),
              )
              .dropdownMenuEntries)
        e.value,
    ];

    /// Memasang Buat Sirkel di pohon baru (pengguna aktif DummyData tetap).
    Future<void> pasangBuatSirkel(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await pasang(tester, const BuatSirkelScreen());
      await tester.pumpAndSettle();
    }

    /// Tombol "Lepas" di baris mata kuliah [mk] (mode kelola).
    Finder tombolLepas(String mk) => find.descendant(
      of: find.widgetWithText(ListTile, mk),
      matching: find.widgetWithText(TextButton, ProfilStrings.lepas),
    );

    testWidgets(
      'Andi jadi mentor → tambah mata kuliah: menunggu, 30 detik kemudian '
      'terverifikasi + notifikasi, muncul di Buat Sirkel',
      (tester) async {
        // Andi (TI 2023) = akun semester lanjut; semester dihitung dari data.
        masukSebagaiKakakTingkat();
        expect(
          DummyData.akademikAktif().semester,
          greaterThanOrEqualTo(DummyData.semesterMinimalMentor),
        );
        await pasang(tester, const ProfilScreen());
        await tester.pumpAndSettle();
        final auth = authDari(tester);
        // Alur lama: pengajuan pertama disetujui setelah 30 detik.
        expect(auth.ajukanMentor(['Kalkulus I']), isTrue);
        await tester.pump(DummyData.lamaPeninjauanMentor);
        await tester.pumpAndSettle();
        expect(DummyData.statusMentor, StatusMentor.mentor);

        await ketuk(tester, find.text(ProfilStrings.kelolaMataKuliah));
        expect(
          find.widgetWithText(AppBar, ProfilStrings.kelolaMataKuliah),
          findsOneWidget,
        );
        // Tanpa tahap 1 dan tanpa centang S&K lagi.
        expect(find.text(ProfilStrings.kirimData), findsNothing);
        expect(find.text(ProfilStrings.setujuSk), findsNothing);
        expect(find.widgetWithText(ListTile, 'Kalkulus I'), findsOneWidget);
        final tombolAjukan = find.widgetWithText(
          FilledButton,
          ProfilStrings.ajukan,
        );
        // 9-R6 (V1): tanpa pilihan → galat di atas daftar, bukan tombol mati.
        await ketuk(tester, tombolAjukan);
        expect(find.text(ProfilStrings.pilihMataKuliahWajib), findsOneWidget);
        expect(find.byType(PengajuanMentorScreen), findsOneWidget);

        final mk = calonTambahan().first;
        await ketuk(tester, find.widgetWithText(CheckboxListTile, mk));
        expect(find.text(ProfilStrings.pilihMataKuliahWajib), findsNothing);
        await ketuk(
          tester,
          find.widgetWithText(FilledButton, ProfilStrings.ajukanJumlah(1)),
        );

        expect(find.byType(PengajuanMentorScreen), findsNothing);
        expect(find.text(ProfilStrings.tambahanDikirim), findsOneWidget);
        expect(auth.statusMataKuliah(mk), StatusMataKuliahMentor.menunggu);
        expect(auth.mataKuliahTerverifikasi, isNot(contains(mk)));
        expect(
          labelStatus(ProfilStrings.menungguMataKuliah([mk])),
          findsOneWidget,
        );
        expect(
          DummyData.notifikasi.map((n) => n.teks),
          contains(AuthProvider.teksPengajuanTambahan(1)),
        );

        // Timer AuthProvider (satu Timer) berbunyi 30 detik kemudian.
        await tester.pump(DummyData.lamaPeninjauanMentor);
        await tester.pumpAndSettle();
        expect(auth.statusMataKuliah(mk), StatusMataKuliahMentor.terverifikasi);
        expect(auth.mataKuliahTerverifikasi, containsAll(['Kalkulus I', mk]));
        expect(
          labelStatus(ProfilStrings.menungguMataKuliah([mk])),
          findsNothing,
        );
        expect(
          DummyData.notifikasi.map((n) => n.teks),
          contains(AuthProvider.teksTambahanTerverifikasi(mk)),
        );

        await pasangBuatSirkel(tester);
        expect(entriBuatSirkel(tester), containsAll(['Kalkulus I', mk]));
      },
    );

    testWidgets(
      'lepas mata kuliah tanpa sirkel mendatang: hilang dari terverifikasi & '
      'Buat Sirkel, bisa ditambahkan lagi',
      (tester) async {
        masukSebagaiKakakTingkat();
        final mk = calonTambahan().firstWhere((m) => m != 'Kalkulus I');
        DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I', mk]);
        expect(DummyData.masihMemanduMataKuliah(mk), isFalse);
        await pasang(tester, const ProfilScreen());
        await tester.pumpAndSettle();
        await ketuk(tester, find.text(ProfilStrings.kelolaMataKuliah));

        // Batal: tetap terverifikasi.
        await ketuk(tester, tombolLepas(mk));
        expect(find.text(ProfilStrings.lepasJudul(mk)), findsOneWidget);
        await ketuk(
          tester,
          find.widgetWithText(TextButton, ProfilStrings.batal),
        );
        expect(DummyData.mataKuliahMentorAktif, contains(mk));

        await ketuk(tester, tombolLepas(mk));
        await ketuk(
          tester,
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.widgetWithText(TextButton, ProfilStrings.lepas),
          ),
        );
        final auth = authDari(tester);
        expect(find.text(ProfilStrings.dilepas(mk)), findsOneWidget);
        expect(auth.mataKuliahTerverifikasi, isNot(contains(mk)));
        expect(auth.statusMataKuliah(mk), StatusMataKuliahMentor.dilepas);
        expect(tombolLepas(mk), findsNothing);
        // Mata kuliah yang dilepas boleh diajukan lagi.
        expect(find.widgetWithText(CheckboxListTile, mk), findsOneWidget);
        expect(
          DummyData.notifikasi.map((n) => n.teks),
          contains(AuthProvider.teksBerhentiMemandu(mk)),
        );

        await pasangBuatSirkel(tester);
        expect(entriBuatSirkel(tester), contains('Kalkulus I'));
        expect(entriBuatSirkel(tester), isNot(contains(mk)));
      },
    );

    testWidgets(
      'mentor contoh (Raka): mata kuliah dengan sirkel mendatang tidak bisa '
      'dilepas (dialog Mengerti)',
      (tester) async {
        DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
        final sekarang = DateTime.now();
        final mk = DummyData.semuaSirkel
            .firstWhere(
              (s) =>
                  s.mentor.id == AkunData.raka.id && !s.sudahSelesai(sekarang),
            )
            .mataKuliah;
        await pasang(tester, const ProfilScreen());
        await tester.pumpAndSettle();
        await ketuk(tester, find.text(ProfilStrings.kelolaMataKuliah));

        await ketuk(tester, tombolLepas(mk));
        expect(
          find.text(ProfilStrings.tidakBisaLepasJudul(mk)),
          findsOneWidget,
        );
        expect(find.text(ProfilStrings.lepasJudul(mk)), findsNothing);
        await ketuk(
          tester,
          find.widgetWithText(TextButton, ProfilStrings.mengerti),
        );
        expect(find.byType(AlertDialog), findsNothing);
        expect(DummyData.mataKuliahMentorAktif, contains(mk));
        expect(
          authDari(tester).lepasMataKuliahMentor(mk),
          HasilLepasMataKuliah.masihMemandu,
        );
        expect(
          DummyData.mataKuliahTerverifikasi(AkunData.raka.id),
          contains(mk),
        );
      },
    );

    testWidgets('Nadia (peserta) tidak melihat "Kelola mata kuliah"', (
      tester,
    ) async {
      await pasang(tester, const ProfilScreen());
      await tester.pumpAndSettle();
      expect(find.text(ProfilStrings.jadiMentor), findsOneWidget);
      expect(find.text(ProfilStrings.kelolaMataKuliah), findsNothing);
    });

    testWidgets(
      'Jelajah EmptyState mentor: "Tambah mata kuliah" membuka Kelola dengan '
      'mata kuliah itu tercentang',
      (tester) async {
        masukSebagaiKakakTingkat();
        final adaSirkel = {
          for (final s in DummyData.sirkelMendatang()) s.mataKuliah,
        };
        final mk = calonTambahan().firstWhere(
          (m) => m != 'Kalkulus I' && !adaSirkel.contains(m),
          orElse: () => '',
        );
        expect(mk, isNotEmpty, reason: 'butuh mata kuliah lolos tanpa sirkel');
        DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
        await pasang(tester, JelajahScreen(mataKuliahAwal: mk));
        await tester.pumpAndSettle();

        expect(
          find.text(JelajahStrings.kosongMataKuliahJudul(mk)),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(TextButton, JelajahStrings.jadiMentor),
          findsNothing,
        );
        await ketuk(
          tester,
          find.widgetWithText(TextButton, JelajahStrings.tambahMataKuliah),
        );
        expect(
          find.widgetWithText(AppBar, ProfilStrings.kelolaMataKuliah),
          findsOneWidget,
        );
        expect(
          tester
              .widget<CheckboxListTile>(
                find.widgetWithText(CheckboxListTile, mk),
              )
              .value,
          isTrue,
        );
        expect(
          find.widgetWithText(FilledButton, ProfilStrings.ajukanJumlah(1)),
          findsOneWidget,
        );
      },
    );

    test('data: tambahan hanya untuk mentor, menunggu → terverifikasi dari '
        'waktu, tanpa Timer bila pantauPeninjauan false', () {
      masukSebagaiKakakTingkat();
      final mk = calonTambahan().firstWhere((m) => m != 'Kalkulus I');
      // Peserta tidak bisa memakai pengajuan tambahan.
      expect(DummyData.ajukanTambahanMentor(mataKuliah: [mk]), isEmpty);

      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      final auth = AuthProvider(sudahMasuk: true);
      final sekarang = DateTime.now();
      expect(auth.ajukanTambahanMentor([mk], sekarang: sekarang), isTrue);
      expect(
        DummyData.statusMataKuliahMentor(mk, sekarang: sekarang),
        StatusMataKuliahMentor.menunggu,
      );
      // Sudah menunggu → diabaikan; yang terverifikasi juga diabaikan.
      expect(auth.ajukanTambahanMentor([mk], sekarang: sekarang), isFalse);
      expect(
        auth.ajukanTambahanMentor(['Kalkulus I'], sekarang: sekarang),
        isFalse,
      );
      final nanti = sekarang.add(DummyData.lamaPeninjauanMentor);
      expect(
        DummyData.statusMataKuliahMentor(mk, sekarang: nanti),
        StatusMataKuliahMentor.terverifikasi,
      );
      expect(DummyData.mataKuliahMentorSejak(nanti), ['Kalkulus I', mk]);
      // Menunggu tidak bisa dilepas.
      expect(
        DummyData.lepasMataKuliahMentor(mk, sekarang: sekarang),
        HasilLepasMataKuliah.tidakAda,
      );
      auth.dispose();
    });
  });

  group('Iterasi 7 (7-R2): tur ramah pengguna baru', () {
    /// MainShell 360×800 (Nadia) dengan tur yang sudah dimulai (kartu sambutan).
    Future<MainShellState> mulaiTurUji(
      WidgetTester tester, {
      bool animasiMati = false,
    }) async {
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(360, 800) * 3.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            builder: animasiMati
                ? (context, child) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(disableAnimations: true),
                    child: child!,
                  )
                : null,
            home: const MainShell(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      // Tidak di-await: Future selesai saat tur ditutup.
      mulaiTur(shell.context, shell: shell);
      await tester.pumpAndSettle();
      return shell;
    }

    testWidgets(
      'kartu sambutan: ilustrasi, judul, Lewati; "Mulai tur" → langkah 1',
      (tester) async {
        await mulaiTurUji(tester);
        expect(find.text(TurStrings.sambutanJudul), findsOneWidget);
        expect(find.text(TurStrings.sambutanIsi), findsOneWidget);
        // Ilustrasi onboarding di dalam kartu sambutan.
        final kartu = find
            .ancestor(
              of: find.text(TurStrings.sambutanJudul),
              matching: find.byType(Column),
            )
            .first;
        expect(
          find.descendant(of: kartu, matching: find.byType(Image)),
          findsOneWidget,
        );
        // 9-R6: tur boleh dilewati.
        expect(
          find.widgetWithText(TextButton, TurStrings.lewati),
          findsOneWidget,
        );
        // Ketukan di luar kartu tidak menutup/memajukan tur.
        await tester.tapAt(const Offset(4, 4));
        await tester.pumpAndSettle();
        expect(find.text(TurStrings.sambutanJudul), findsOneWidget);

        await tester.tap(find.text(TurStrings.mulaiTur));
        await tester.pumpAndSettle();
        expect(indikatorTur(1), findsOneWidget);
        // Langkah 1 tanpa tombol Kembali.
        expect(
          find.widgetWithText(TextButton, TurStrings.kembali),
          findsNothing,
        );
      },
    );

    testWidgets(
      'Kembali dari langkah 3 ke langkah 2 beserta tab-nya; indikator titik + '
      'semantics "Langkah 3 dari 8"',
      (tester) async {
        final semantics = tester.ensureSemantics();
        final shell = await mulaiTurUji(tester);
        await tester.tap(find.text(TurStrings.mulaiTur));
        await tester.pumpAndSettle();
        await majuLangkahTur(tester, 1);
        // 9-R1: langkah 2 = tab Jelajah, mengetuknya memindah tab.
        await tester.tapAt(tester.getCenter(find.byKey(TurKunci.navJelajah)));
        await tester.pumpAndSettle();

        expect(indikatorTur(3), findsOneWidget);
        expect(find.text('3/8'), findsNothing);
        expect(
          find.bySemanticsLabel(TurStrings.langkah(3, jumlahLangkahTur)),
          findsOneWidget,
        );
        expect(shell.indexAktif, MainShell.tabJelajah);

        await tester.tap(find.widgetWithText(TextButton, TurStrings.kembali));
        await tester.pumpAndSettle();
        expect(indikatorTur(2), findsOneWidget);
        expect(shell.indexAktif, MainShell.tabBeranda);
        semantics.dispose();
      },
    );

    testWidgets(
      'sorotan berdenyut terbatas (berhenti sendiri), tanpa denyut bila '
      'animasi dimatikan',
      (tester) async {
        await mulaiTurUji(tester);
        await tester.tap(find.text(TurStrings.mulaiTur));
        // Denyut dimulai setelah sorotan diukur (dua frame), lalu tick pertama.
        for (var i = 0; i < 4; i++) {
          await tester.pump();
        }
        await tester.pump(const Duration(milliseconds: 175));
        expect(denyutTur(tester), greaterThan(0));
        // Animasi terbatas: pumpAndSettle selesai, lalu sorotan diam.
        await tester.pumpAndSettle();
        expect(denyutTur(tester), closeTo(0, 1e-9));
        expect(tester.binding.hasScheduledFrame, isFalse);

        await tester.pumpWidget(const SizedBox());
        DummyData.resetUntukTes();
        await mulaiTurUji(tester, animasiMati: true);
        await tester.tap(find.text(TurStrings.mulaiTur));
        for (var i = 0; i < 4; i++) {
          await tester.pump();
        }
        await tester.pump(const Duration(milliseconds: 175));
        expect(denyutTur(tester), 0);
      },
    );
  });

  group('Iterasi 7 (7-R4): audit akhir — Simpanan tanpa jalan buntu', () {
    /// MainShell (Nadia) dengan Simpanan dibuka di atasnya, seperti dari
    /// menu Profil atau Drawer.
    Future<void> bukaSimpananDariShell(WidgetTester tester) async {
      await pasang(tester, const MainShell());
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byType(MainShell)))
          .pushNamed(AppRoutes.simpanan);
      await tester.pumpAndSettle();
      expect(find.byType(SimpananScreen), findsOneWidget);
    }

    int tabAktif(WidgetTester tester) =>
        tester.state<MainShellState>(find.byType(MainShell)).indexAktif;

    testWidgets('tab Sirkel kosong: "Jelajahi sirkel" membuka tab Jelajah', (
      tester,
    ) async {
      await bukaSimpananDariShell(tester);
      expect(find.text(ProfilStrings.sirkelKosongJudul), findsOneWidget);
      await ketuk(
        tester,
        find.widgetWithText(OutlinedButton, ProfilStrings.jelajahiSirkel),
      );
      expect(find.byType(SimpananScreen), findsNothing);
      expect(tabAktif(tester), MainShell.tabJelajah);
    });

    testWidgets('tab Materi kosong: "Lihat materi" membuka tab Materi', (
      tester,
    ) async {
      await bukaSimpananDariShell(tester);
      await ketuk(tester, find.text(ProfilStrings.tabMateri(0)));
      expect(find.text(ProfilStrings.materiKosongJudul), findsOneWidget);
      await ketuk(
        tester,
        find.widgetWithText(OutlinedButton, ProfilStrings.lihatMateri),
      );
      expect(find.byType(SimpananScreen), findsNothing);
      expect(tabAktif(tester), MainShell.tabMateri);
    });

    testWidgets('tanpa MainShell di bawahnya: aksi membuka halaman utama', (
      tester,
    ) async {
      // Simpanan sebagai halaman pertama (tidak bisa kembali): halaman diganti
      // route /home (di test ini penanda Beranda).
      await pasang(tester, const SimpananScreen());
      await ketuk(
        tester,
        find.widgetWithText(OutlinedButton, ProfilStrings.jelajahiSirkel),
      );
      expect(find.byType(SimpananScreen), findsNothing);
      expect(find.text(_tandaBeranda), findsOneWidget);
    });
  });

  group('6.5: render', () {
    testWidgets('Splash, Onboarding, Masuk, Daftar (+ keyboard)', (
      tester,
    ) async {
      await _ujiRender(tester, () => const SplashScreen());
      await _ujiRender(tester, () => const OnboardingScreen());
      // Slide terakhir onboarding (judul & tombol berbeda).
      await _ujiRender(
        tester,
        () => const OnboardingScreen(),
        siapkan: (tester) async {
          for (var i = 0; i < 2; i++) {
            await tester.tap(find.text(OnboardingStrings.lanjut));
            await tester.pumpAndSettle();
          }
          expect(find.text(OnboardingStrings.mulaiSekarang), findsOneWidget);
        },
      );
      await _ujiRender(tester, () => const MasukScreen());
      await _ujiRender(tester, () => const DaftarScreen());
      await _ujiKeyboard(
        tester,
        () => const MasukScreen(),
        find.byType(TextFormField).at(1),
      );
      await _ujiKeyboard(
        tester,
        () => const DaftarScreen(),
        find.byType(TextFormField).at(2),
      );
    });

    testWidgets('Ketentuan penggunaan (dari Daftar & tanpa tombol)', (
      tester,
    ) async {
      // Tanpa argumen (seperti dari Tentang): tanpa BarAksiBawah.
      await _ujiRender(tester, () => const KetentuanScreen());
      // Dari Daftar: dibuka lewat tautan, dengan tombol "Saya mengerti".
      await _ujiRender(
        tester,
        () => const DaftarScreen(),
        siapkan: (tester) async {
          await Scrollable.ensureVisible(
            tester.element(find.byType(Checkbox)),
            alignment: 0.5,
          );
          await tester.pumpAndSettle();
          await tester.tapOnText(
            find.textRange.ofSubstring(AuthStrings.tautanKetentuan),
          );
          await tester.pumpAndSettle();
          expect(find.text(AuthStrings.sayaMengerti), findsOneWidget);
        },
      );
    });

    testWidgets('sheet Lupa sandi (+ keyboard)', (tester) async {
      Future<void> buka(WidgetTester tester) =>
          ketuk(tester, find.text(AuthStrings.lupaSandi));

      await _ujiRender(tester, () => const MasukScreen(), siapkan: buka);
      await _ujiKeyboard(
        tester,
        () => const MasukScreen(),
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(TextFormField),
        ),
        siapkan: buka,
      );
    });

    testWidgets('Profil: peserta, menunggu tinjauan, mentor', (tester) async {
      await _ujiRender(tester, () => const ProfilScreen());
      await _ujiRender(
        tester,
        () => const ProfilScreen(),
        sebelum: () {
          masukSebagaiKakakTingkat();
          AuthProvider().ajukanMentor(['Kalkulus I']);
        },
      );
      await _ujiRender(
        tester,
        () => const ProfilScreen(),
        sebelum: () {
          masukSebagaiKakakTingkat();
          DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
        },
      );
    });

    testWidgets('sheet Ubah profil & Ubah sandi (+ keyboard)', (tester) async {
      Future<void> bukaUbahProfil(WidgetTester tester) =>
          ketuk(tester, find.text(ProfilStrings.ubahProfil));
      Future<void> bukaUbahSandi(WidgetTester tester) async {
        showUbahSandiSheet(tester.element(find.byType(Scaffold).first));
        await tester.pumpAndSettle();
      }

      await _ujiRender(
        tester,
        () => const ProfilScreen(),
        siapkan: bukaUbahProfil,
      );
      await _ujiRender(tester, () => const Scaffold(), siapkan: bukaUbahSandi);
      await _ujiKeyboard(
        tester,
        () => const ProfilScreen(),
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(TextFormField),
        ),
        siapkan: bukaUbahProfil,
      );
      await _ujiKeyboard(
        tester,
        () => const Scaffold(),
        find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(TextFormField),
            )
            .at(1),
        siapkan: bukaUbahSandi,
      );
    });

    testWidgets('sheet Semua lencana, Detail lencana, dialog Keluar', (
      tester,
    ) async {
      await _ujiRender(
        tester,
        () => const ProfilScreen(),
        siapkan: (tester) => ketuk(tester, find.text(ProfilStrings.semua)),
      );
      await _ujiRender(
        tester,
        () => const ProfilScreen(),
        siapkan: (tester) => ketuk(tester, find.byType(LencanaItem).first),
      );
      await _ujiRender(
        tester,
        () => const ProfilScreen(),
        siapkan: (tester) async {
          await ketuk(tester, find.text(ProfilStrings.keluar));
          expect(find.text(ProfilStrings.keluarJudul), findsOneWidget);
          // 7-R5: AlertDialog bisa digulir (aman di HP landscape).
          expect(
            tester.widget<AlertDialog>(find.byType(AlertDialog)).scrollable,
            isTrue,
          );
        },
      );
    });

    testWidgets('Simpanan: tab Sirkel & tab Materi', (tester) async {
      await _ujiRender(tester, () => const SimpananScreen());
      await _ujiRender(
        tester,
        () => const SimpananScreen(),
        siapkan: (tester) => ketuk(tester, find.byType(Tab).last),
      );
    });

    testWidgets('Pengajuan mentor: data, belum memenuhi, pilih (+ keyboard)', (
      tester,
    ) async {
      // Simulasi unggah & verifikasi dipersingkat agar test cepat.
      PengajuanMentorScreen layar() => const PengajuanMentorScreen(
        lamaUnggah: Duration(milliseconds: 10),
        lamaVerifikasi: Duration(milliseconds: 10),
      );
      Future<void> kirimData(WidgetTester tester) async {
        await isiDataPengajuan(tester);
        await ketuk(
          tester,
          find.widgetWithText(FilledButton, ProfilStrings.kirimData),
        );
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pumpAndSettle();
      }

      await _ujiRender(tester, layar, sebelum: masukSebagaiKakakTingkat);
      // Nadia (semester 1) → "Belum memenuhi syarat".
      await _ujiRender(
        tester,
        layar,
        siapkan: (tester) async {
          expect(find.text(ProfilStrings.belumMemenuhiJudul), findsOneWidget);
        },
      );
      // Andi → tahap 2 "Pilih mata kuliah".
      await _ujiRender(
        tester,
        layar,
        sebelum: masukSebagaiKakakTingkat,
        siapkan: (tester) async {
          await kirimData(tester);
          expect(find.text(ProfilStrings.pilihJudul), findsWidgets);
        },
      );
      await _ujiKeyboard(
        tester,
        layar,
        kolomAlasan(),
        sebelum: masukSebagaiKakakTingkat,
      );
    });

    testWidgets('7-R5: dialog verifikasi pengajuan (Memeriksa data…)', (
      tester,
    ) async {
      // Verifikasi dibuat 1 detik agar dialognya sempat dirender, lalu
      // ditunggu sampai tertutup (tidak ada Timer menggantung).
      const lamaVerifikasi = Duration(seconds: 1);
      await _ujiRender(
        tester,
        () => const PengajuanMentorScreen(
          lamaUnggah: Duration(milliseconds: 10),
          lamaVerifikasi: lamaVerifikasi,
        ),
        sebelum: masukSebagaiKakakTingkat,
        siapkan: (tester) async {
          await isiDataPengajuan(tester);
          final kirim = find.widgetWithText(
            FilledButton,
            ProfilStrings.kirimData,
          );
          await Scrollable.ensureVisible(tester.element(kirim), alignment: 0.5);
          await tester.pumpAndSettle();
          await tester.tap(kirim);
          // Spinner berputar terus selama dialog tampil: cukup pump, bukan
          // pumpAndSettle (pumpAndSettle akan menunggu sampai dialog tertutup).
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          expect(find.text(ProfilStrings.memeriksaData), findsOneWidget);
          expect(
            tester.widget<AlertDialog>(find.byType(AlertDialog)).scrollable,
            isTrue,
          );
          expect(tester.takeException(), isNull);
          await tester.pump(lamaVerifikasi);
          await tester.pumpAndSettle();
          expect(find.text(ProfilStrings.memeriksaData), findsNothing);
        },
      );
    });

    testWidgets('Kelola mata kuliah (mentor) + dialog Lepas', (tester) async {
      await _ujiRender(
        tester,
        () => const PengajuanMentorScreen(
          argumen: PengajuanMentorArgumen(kelola: true),
        ),
        sebelum: () {
          masukSebagaiKakakTingkat();
          DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
        },
        siapkan: (tester) async {
          expect(find.text(ProfilStrings.kelolaMataKuliah), findsWidgets);
          final lepas = find
              .widgetWithText(TextButton, ProfilStrings.lepas)
              .first;
          await Scrollable.ensureVisible(tester.element(lepas), alignment: 0.5);
          await tester.pumpAndSettle();
          await tester.tap(lepas);
          await tester.pumpAndSettle();
          expect(find.byType(AlertDialog), findsOneWidget);
          expect(
            tester.widget<AlertDialog>(find.byType(AlertDialog)).scrollable,
            isTrue,
          );
        },
      );
      // 7-R4: dialog "Mengerti" (Raka masih memandu sirkel mendatang).
      late String mkRaka;
      await _ujiRender(
        tester,
        () => const PengajuanMentorScreen(
          argumen: PengajuanMentorArgumen(kelola: true),
        ),
        sebelum: () {
          DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
          final sekarang = DateTime.now();
          mkRaka = DummyData.semuaSirkel
              .firstWhere(
                (s) =>
                    s.mentor.id == AkunData.raka.id &&
                    !s.sudahSelesai(sekarang),
              )
              .mataKuliah;
        },
        siapkan: (tester) async {
          final lepas = find.descendant(
            of: find.widgetWithText(ListTile, mkRaka),
            matching: find.widgetWithText(TextButton, ProfilStrings.lepas),
          );
          await Scrollable.ensureVisible(tester.element(lepas), alignment: 0.5);
          await tester.pumpAndSettle();
          await tester.tap(lepas);
          await tester.pumpAndSettle();
          expect(
            find.text(ProfilStrings.tidakBisaLepasJudul(mkRaka)),
            findsOneWidget,
          );
          expect(
            tester.widget<AlertDialog>(find.byType(AlertDialog)).scrollable,
            isTrue,
          );
        },
      );
    });

    testWidgets('Tur pengenalan: setiap langkah di 4 ukuran × 2 tema', (
      tester,
    ) async {
      // 9-R1: 8 langkah (bar di ponsel, rail di layar lebar).
      await _ujiRender(
        tester,
        () => const MainShell(),
        siapkan: (tester) async {
          final shell = tester.state<MainShellState>(find.byType(MainShell));
          // Tidak di-await: Future selesai saat tur ditutup.
          mulaiTur(shell.context, shell: shell);
          await tester.pumpAndSettle();
          // 7-R2: kartu sambutan → langkah → kartu ringkasan.
          expect(find.text(TurStrings.sambutanJudul), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tester.tap(find.text(TurStrings.mulaiTur));
          await tester.pumpAndSettle();
          for (var ke = 1; ke <= jumlahLangkahTur; ke++) {
            expect(tester.takeException(), isNull);
            await majuLangkahTur(tester, ke);
          }
          expect(find.text(TurStrings.ringkasanJudul), findsOneWidget);
        },
      );
    });
  });

  group('Iterasi 8 (8-R1): LogoSirkel, CincinProgres, PageIndicator', () {
    /// Memasang [isi] di tengah layar dengan tema [mode]; [animasiMati]
    /// meniru pengaturan "kurangi gerak".
    Future<void> pasangIsi(
      WidgetTester tester,
      Widget isi, {
      ThemeMode mode = ThemeMode.light,
      bool animasiMati = false,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: mode,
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

    PelukisLogoSirkel pelukisLogo(WidgetTester tester) =>
        tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byType(LogoSirkel),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as PelukisLogoSirkel;

    PelukisCincin pelukisCincin(WidgetTester tester) =>
        tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byType(CincinProgres),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as PelukisCincin;

    testWidgets('LogoSirkel animasi: ruas berurutan lalu titik, berhenti', (
      tester,
    ) async {
      final semantik = tester.ensureSemantics();
      for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
        await pasangIsi(
          tester,
          LogoSirkel(key: UniqueKey(), ukuran: 120, animasi: true),
          mode: mode,
        );
        // 100 ms: ruas pertama sedang tergambar, ruas ketiga & titik belum.
        await tester.pump(const Duration(milliseconds: 100));
        final awal = pelukisLogo(tester);
        expect(awal.progresRuas[0], greaterThan(0));
        expect(awal.progresRuas[2], 0);
        expect(awal.skalaTitik, 0);

        await tester.pumpAndSettle();
        final akhir = pelukisLogo(tester);
        expect(akhir.progresRuas, everyElement(1.0));
        expect(akhir.skalaTitik, 1);
        expect(find.bySemanticsLabel(AppStrings.logoSirkel), findsOneWidget);
        expect(tester.takeException(), isNull, reason: mode.name);
      }
      semantik.dispose();
    });

    testWidgets('LogoSirkel langsung utuh tanpa animasi / animasi mati', (
      tester,
    ) async {
      await pasangIsi(tester, const LogoSirkel());
      expect(pelukisLogo(tester).progresRuas, everyElement(1.0));
      expect(pelukisLogo(tester).skalaTitik, 1);

      await pasangIsi(
        tester,
        LogoSirkel(key: UniqueKey(), animasi: true),
        animasiMati: true,
      );
      expect(pelukisLogo(tester).progresRuas, everyElement(1.0));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('CincinProgres 0,5 menggambar setengah lingkaran + label', (
      tester,
    ) async {
      final semantik = tester.ensureSemantics();
      for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
        await pasangIsi(
          tester,
          CincinProgres(
            key: UniqueKey(),
            nilai: 0.5,
            ukuran: 80,
            semanticsLabel: 'Setengah',
            child: const Text('5'),
          ),
          mode: mode,
        );
        // Frame pertama: isi mulai dari 0 (beranimasi).
        expect(pelukisCincin(tester).nilai, 0);
        await tester.pumpAndSettle();
        expect(pelukisCincin(tester).nilai, 0.5);
        expect(pelukisCincin(tester).sudutIsi, closeTo(math.pi, 1e-9));
        expect(find.text('5'), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('Setengah')), findsOneWidget);
        expect(tester.takeException(), isNull, reason: mode.name);
      }
      semantik.dispose();
    });

    testWidgets('CincinProgres: nilai baru beranimasi lalu berhenti', (
      tester,
    ) async {
      Widget cincin(double nilai) =>
          CincinProgres(nilai: nilai, semanticsLabel: 'Progres');
      await pasangIsi(tester, cincin(0.25));
      await tester.pumpAndSettle();
      expect(pelukisCincin(tester).nilai, 0.25);

      await pasangIsi(tester, cincin(0.75));
      await tester.pump(AppMotion.cincin ~/ 3);
      final tengah = pelukisCincin(tester).nilai;
      expect(tengah, greaterThan(0.25));
      expect(tengah, lessThan(0.75));
      await tester.pumpAndSettle();
      expect(pelukisCincin(tester).nilai, 0.75);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets(
      'CincinProgres segmen: ruas terisi sesuai nilai; animasi mati',
      (tester) async {
        await pasangIsi(
          tester,
          const CincinProgres(
            nilai: 2 / 4,
            segmen: 4,
            semanticsLabel: '2 dari 4',
          ),
          animasiMati: true,
        );
        // Animasi mati: langsung di nilai akhir tanpa menunggu.
        expect(pelukisCincin(tester).nilai, 0.5);
        expect(pelukisCincin(tester).ruasPenuh, 2);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('PageIndicator: titik aktif berupa pil lebih lebar', (
      tester,
    ) async {
      await pasangIsi(tester, const PageIndicator(count: 4, currentIndex: 1));
      await tester.pumpAndSettle();
      final titik = find.descendant(
        of: find.byType(PageIndicator),
        matching: find.byType(AnimatedContainer),
      );
      expect(titik, findsNWidgets(4));
      // Lebar terukur termasuk margin yang sama di setiap titik.
      final aktif = tester.getSize(titik.at(1)).width;
      for (final i in const [0, 2, 3]) {
        final lain = tester.getSize(titik.at(i)).width;
        expect(aktif, greaterThan(lain));
        expect(aktif - lain, PageIndicator.lebarAktif - 8);
      }
    });
  });
  group('Iterasi 8 (8-R2): Profil & lencana clean-playful', () {
    WarnaSirkel warnaTerang() => AppTheme.light().extension<WarnaSirkel>()!;

    /// Nilai yang tampil di UbinStat berlabel [label].
    Finder nilaiUbin(String label, String nilai) => find.descendant(
      of: find.ancestor(of: find.text(label), matching: find.byType(UbinStat)),
      matching: find.text(nilai),
    );

    testWidgets('cincin avatar kepala = lencana didapat ÷ total (bersegmen, '
        'warna logo)', (tester) async {
      await pasang(tester, const ProfilScreen());
      await tester.pumpAndSettle();
      final progres = progresLencanaSaatIni();
      final didapat = progres.where((p) => p.didapat).length;
      final avatar = tester.widget<UserAvatar>(
        find.byWidgetPredicate((w) => w is UserAvatar && w.cincin != null),
      );
      final cincin = avatar.cincin!;
      expect(cincin.segmen, progres.length);
      expect(cincin.nilai, didapat / progres.length);
      expect(cincin.warnaSegmen, [
        AppTheme.light().colorScheme.primary,
        warnaTerang().aksen,
        warnaTerang().lembut,
      ]);
      expect(
        cincin.semanticsLabel,
        ProfilStrings.lencanaTerkumpul(didapat, progres.length),
      );
      // Prodi · label semester dari data akademik.
      final auth = Provider.of<AuthProvider>(
        tester.element(find.byType(ProfilScreen)),
        listen: false,
      );
      expect(
        find.text(
          ProfilStrings.prodiSemester(
            auth.pengguna!.prodi,
            AppStrings.labelSemester(auth.akademik.semester),
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('3 ubin = masukan lencana: sirkel diikuti, jam belajar, '
        'materi disimpan', (tester) async {
      DummyData.toggleSimpanMateri('m1');
      await pasang(tester, const ProfilScreen());
      await tester.pumpAndSettle();
      expect(
        nilaiUbin(
          ProfilStrings.statSirkel,
          '${DummyData.jadwalPengguna().length}',
        ),
        findsOneWidget,
      );
      expect(
        nilaiUbin(
          ProfilStrings.statJamBelajar,
          formatJam(DummyData.jumlahJamBelajar),
        ),
        findsOneWidget,
      );
      expect(
        nilaiUbin(
          ProfilStrings.statMateriDisimpan,
          '${DummyData.materiTersimpan.length}',
        ),
        findsOneWidget,
      );
      expect(DummyData.materiTersimpan.map((m) => m.id), contains('m1'));
    });

    testWidgets('lencana belum didapat = CincinProgres lembut berisi '
        '"nilai/target"; didapat = lingkaran berikon', (tester) async {
      await pasang(tester, const ProfilScreen());
      await tester.pumpAndSettle();
      final kolom = LencanaItem.kolomUntukLebar(320);
      final tampil = progresLencanaSaatIni().take(kolom);
      for (final p in tampil) {
        final item = find.ancestor(
          of: find.text(p.lencana.nama),
          matching: find.byType(LencanaItem),
        );
        final cincin = find.descendant(
          of: item,
          matching: find.byType(CincinProgres),
        );
        if (p.didapat) {
          expect(cincin, findsNothing, reason: p.lencana.nama);
          expect(
            find.descendant(of: item, matching: find.byIcon(p.lencana.ikon)),
            findsOneWidget,
          );
        } else {
          expect(cincin, findsOneWidget, reason: p.lencana.nama);
          expect(tester.widget<CincinProgres>(cincin).nilai, p.rasio);
          expect(
            tester.widget<CincinProgres>(cincin).warna,
            warnaTerang().lembut,
          );
          expect(
            find.descendant(
              of: cincin,
              matching: find.text(
                ProfilStrings.progres(p.nilaiTampil, p.target),
              ),
            ),
            findsOneWidget,
          );
        }
      }
    });

    testWidgets('peserta: kartu sorotan ajakan mentor bertombol aksen '
        '(TurKunci.jadiMentor tetap)', (tester) async {
      await pasang(tester, const ProfilScreen());
      await tester.pumpAndSettle();
      expect(find.text(ProfilStrings.ajakanMentorJudul), findsOneWidget);
      expect(find.text(ProfilStrings.ajakanMentorManfaat), findsOneWidget);
      final tombol = find.ancestor(
        of: find.text(ProfilStrings.jadiMentor),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      );
      expect(tombol, findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(tombol)
            .style
            ?.backgroundColor
            ?.resolve(const {}),
        warnaTerang().aksen,
      );
      expect(
        find.descendant(
          of: find.byKey(TurKunci.jadiMentor),
          matching: find.text(ProfilStrings.jadiMentor),
        ),
        findsOneWidget,
      );
      expect(find.text(ProfilStrings.statusMentorJudul), findsNothing);
    });

    testWidgets('mentor: kartu status mentor + Kelola mata kuliah, tanpa '
        'ajakan mentor', (tester) async {
      masukSebagaiKakakTingkat();
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await pasang(tester, const ProfilScreen());
      await tester.pumpAndSettle();
      expect(find.text(ProfilStrings.statusMentorJudul), findsOneWidget);
      expect(
        find.text(ProfilStrings.membimbing(['Kalkulus I'])),
        findsOneWidget,
      );
      expect(find.text(ProfilStrings.kelolaMataKuliah), findsOneWidget);
      expect(find.text(ProfilStrings.ajakanMentorJudul), findsNothing);
    });
  });

  group('Iterasi 8 (8-R3): layar pendukung akun clean-playful', () {
    WarnaSirkel warnaDari(WidgetTester tester, Finder di) =>
        Theme.of(tester.element(di)).extension<WarnaSirkel>()!;

    /// Pelukis lapisan tur (tirai + lubang sorotan).
    dynamic pelukisTur(WidgetTester tester) => tester
        .widget<CustomPaint>(
          find.byWidgetPredicate(
            (w) =>
                w is CustomPaint &&
                w.painter.runtimeType.toString() == '_PelukisSorotan',
          ),
        )
        .painter;

    // 9-R6: pil SDG 4 tembus pandang dengan kotak merah "4" (dulu pil merah).
    testWidgets('Splash: LogoSirkel beranimasi, pil SDG 4 berkotak merah, '
        'pindah ke Onboarding setelah AppMotion.splash', (tester) async {
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: const SplashScreen(),
            routes: {AppRoutes.onboarding: (_) => const OnboardingScreen()},
          ),
          sudahMasuk: false,
        ),
      );
      expect(find.byType(LogoSirkel), findsOneWidget);
      expect(
        tester.widget<LogoSirkel>(find.byType(LogoSirkel)).animasi,
        isTrue,
      );
      expect(find.text(AppStrings.appName), findsOneWidget);
      final pil = tester.widget<Container>(
        find.byKey(SplashScreen.kunciPilSdg),
      );
      final warnaPil = (pil.decoration! as ShapeDecoration).color!;
      expect(warnaPil, isNot(AppTheme.sdg4Red));
      expect(warnaPil.a, lessThan(0.5));
      final kotak = find.byKey(SplashScreen.kunciKotakSdg);
      expect(
        (tester.widget<Container>(kotak).decoration! as BoxDecoration).color,
        AppTheme.sdg4Red,
      );
      expect(
        find.descendant(of: kotak, matching: find.text(AppStrings.sdgAngka)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(SplashScreen.kunciPilSdg),
          matching: find.text(AppStrings.sdgLabel),
        ),
        findsOneWidget,
      );

      // 9-R13: 2 → 3,6 detik; belum pindah sesaat sebelumnya.
      expect(AppMotion.splash, const Duration(milliseconds: 3600));
      await tester.pump(const Duration(milliseconds: 3500));
      expect(find.byType(OnboardingScreen), findsNothing);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.byType(PageIndicator), findsOneWidget);
    });

    test('pil SDG 4: kontras teks onPrimary terhadap latar pil dan angka "4" '
        'terhadap sdg4Red ≥ 4,5 di tema terang & gelap', () {
      double rasio(Color a, Color b) {
        final la = a.computeLuminance(), lb = b.computeLuminance();
        final terang = la > lb ? la : lb, gelap = la > lb ? lb : la;
        return (terang + 0.05) / (gelap + 0.05);
      }

      for (final tema in [AppTheme.light(), AppTheme.dark()]) {
        final skema = tema.colorScheme;
        // Latar pil = onPrimary tipis di atas latar Splash (primary).
        final latarPil = Color.alphaBlend(
          skema.onPrimary.withValues(alpha: SplashScreen.opasitasPilSdg),
          skema.primary,
        );
        expect(
          rasio(skema.onPrimary, latarPil),
          greaterThanOrEqualTo(4.5),
          reason: tema.brightness.name,
        );
      }
      expect(
        rasio(AppTheme.onSdg4Red, AppTheme.sdg4Red),
        greaterThanOrEqualTo(4.5),
      );
    });

    testWidgets('Masuk ponsel: MerekSirkel (maskot + wordmark), judul '
        'ExtraBold dari tema', (tester) async {
      await pasang(tester, const MasukScreen());
      await tester.pumpAndSettle();
      expect(find.byType(MerekSirkel), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(MerekSirkel),
          matching: find.byType(MaskotSirkel),
        ),
        findsOneWidget,
      );
      final judul = tester.widget<Text>(find.text(AuthStrings.masukJudul));
      expect(judul.style?.fontWeight, FontWeight.w800);
    });

    testWidgets('Ketentuan: 8 poin dari konstanta dalam satu kartu bernomor', (
      tester,
    ) async {
      await pasang(tester, const KetentuanScreen());
      await tester.pumpAndSettle();
      final kartu = find.byKey(KetentuanScreen.kunciKartuPoin);
      expect(kartu, findsOneWidget);
      expect(AuthStrings.poinKetentuan.length, 8);
      for (final (i, (judul, isi)) in AuthStrings.poinKetentuan.indexed) {
        expect(
          find.descendant(of: kartu, matching: find.text(judul)),
          findsOneWidget,
          reason: judul,
        );
        expect(
          find.descendant(of: kartu, matching: find.text(isi)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: kartu, matching: find.text('${i + 1}')),
          findsOneWidget,
        );
      }
    });

    // 9-R16: logonya kini maskot; tanpa maskot diuji di grup 9-R16.
    testWidgets('tur: maskot di sambutan & ringkasan, garis sorotan '
        'aksen, lubang pil mengikuti kolom cari, ikon explore di ringkasan', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(360, 800) * 3.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const MainShell()),
        ),
      );
      await tester.pumpAndSettle();
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      // Tidak di-await: Future selesai saat tur ditutup.
      mulaiTur(shell.context, shell: shell);
      await tester.pumpAndSettle();

      final kartuSambutan = find
          .ancestor(
            of: find.text(TurStrings.sambutanJudul),
            matching: find.byType(Column),
          )
          .first;
      expect(
        find.descendant(of: kartuSambutan, matching: find.byType(MaskotSirkel)),
        findsOneWidget,
      );

      await tester.tap(find.text(TurStrings.mulaiTur));
      await tester.pumpAndSettle();
      final warna = warnaDari(tester, find.byType(MainShell));
      expect(pelukisTur(tester).garis, warna.aksen);
      // Langkah 1: kartu (sudut tetap), lebih kecil dari setengah sisi lubang.
      final lubang1 = pelukisTur(tester).lubang as Rect;
      final sudut1 = pelukisTur(tester).sudut as double;
      expect(sudut1, greaterThan(0));
      expect(sudut1, lessThanOrEqualTo(lubang1.shortestSide / 2));

      // 9-R1: 8 langkah; kolom cari + filter kini langkah 3.
      for (var ke = 1; ke <= jumlahLangkahTur; ke++) {
        if (ke == 3) {
          // Langkah 3 (kolom cari + filter berbentuk pil): lubang ikut pil.
          final lubang = pelukisTur(tester).lubang as Rect;
          expect(
            pelukisTur(tester).sudut as double,
            closeTo(lubang.shortestSide / 2, 0.01),
          );
        }
        await majuLangkahTur(tester, ke);
      }

      expect(find.text(TurStrings.ringkasanJudul), findsOneWidget);
      final barisCari = find
          .ancestor(
            of: find.text(TurStrings.ringkasanCari),
            matching: find.byType(Row),
          )
          .first;
      expect(
        find.descendant(
          of: barisCari,
          matching: find.byIcon(Icons.explore_outlined),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: barisCari, matching: find.byIcon(Icons.search)),
        findsNothing,
      );
      final kartuRingkasan = find
          .ancestor(
            of: find.text(TurStrings.ringkasanJudul),
            matching: find.byType(Column),
          )
          .first;
      expect(
        find.descendant(
          of: kartuRingkasan,
          matching: find.byType(MaskotSirkel),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text(TurStrings.mulaiBelajar));
      await tester.pumpAndSettle();
    });

    testWidgets('pengajuan mentor: tahap 1 berindikator "1 / 2"; Nadia tanpa '
        'indikator, syaratnya bulat bersilang', (tester) async {
      masukSebagaiKakakTingkat();
      await pasang(tester, const PengajuanMentorScreen());
      await tester.pumpAndSettle();
      expect(
        find.byKey(PengajuanMentorScreen.kunciIndikatorTahap),
        findsOneWidget,
      );
      expect(find.text(ProfilStrings.tahapKe(1, 2)), findsOneWidget);

      // 9-R23: hasil "Belum memenuhi syarat" bukan sebuah tahap.
      await tester.pumpWidget(const SizedBox.shrink());
      DummyData.resetUntukTes();
      await pasang(tester, const PengajuanMentorScreen());
      await tester.pumpAndSettle();
      expect(find.text(ProfilStrings.belumMemenuhiJudul), findsOneWidget);
      expect(
        find.byKey(PengajuanMentorScreen.kunciIndikatorTahap),
        findsNothing,
      );
      final centang = tester
          .widgetList<CentangBulat>(find.byType(CentangBulat))
          .map((c) => c.terpenuhi)
          .toList();
      // Semester 1, belum ada IPK, dan belum ada nilai.
      expect(centang, [false, false, false]);
    });

    testWidgets('pengajuan mentor (kakak tingkat): tahap "2 / 2", centang '
        'bulat, manfaat dalam lingkaran aksenContainer', (tester) async {
      masukSebagaiKakakTingkat();
      await pasang(tester, const ProfilScreen());
      await ketuk(tester, find.text(ProfilStrings.jadiMentor));
      await isiDataPengajuan(tester);
      await ketuk(
        tester,
        find.widgetWithText(FilledButton, ProfilStrings.kirimData),
      );
      expect(find.text(ProfilStrings.pilihJudul), findsOneWidget);
      expect(find.text(ProfilStrings.tahapKe(2, 2)), findsOneWidget);
      final baris = tester.widget<CheckboxListTile>(
        find.widgetWithText(CheckboxListTile, 'Kalkulus I'),
      );
      expect(baris.checkboxShape, isA<CircleBorder>());

      final warna = warnaDari(tester, find.byType(PengajuanMentorScreen));
      final lingkaran = tester.widget<Container>(
        find
            .ancestor(
              // 9-R4: manfaat jadwal (dulu ruang diskusi) berikon event.
              of: find.byIcon(Icons.event_available_outlined),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(
        (lingkaran.decoration! as BoxDecoration).color,
        warna.aksenContainer,
      );
    });

    testWidgets('Simpanan kosong: EmptyState santai berikon sesuai tab dan '
        'tetap beraksi', (tester) async {
      await pasang(tester, const SimpananScreen());
      await tester.pumpAndSettle();
      expect(find.text(ProfilStrings.sirkelKosongJudul), findsOneWidget);
      expect(
        tester.widget<EmptyState>(find.byType(EmptyState)).ikon,
        Icons.bookmark_add_outlined,
      );
      expect(
        find.widgetWithText(OutlinedButton, ProfilStrings.jelajahiSirkel),
        findsOneWidget,
      );
      await ketuk(tester, find.text(ProfilStrings.tabMateri(0)));
      expect(find.text(ProfilStrings.materiKosongJudul), findsOneWidget);
      expect(
        find.widgetWithText(OutlinedButton, ProfilStrings.lihatMateri),
        findsOneWidget,
      );
    });

    testWidgets('dialog Keluar: ikon dalam lingkaran errorContainer', (
      tester,
    ) async {
      await pasang(tester, const ProfilScreen());
      await ketuk(tester, find.text(ProfilStrings.keluar));
      final ikon = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byIcon(Icons.logout),
      );
      expect(ikon, findsOneWidget);
      final lingkaran = tester.widget<Container>(
        find.ancestor(of: ikon, matching: find.byType(Container)).first,
      );
      final skema = Theme.of(tester.element(ikon)).colorScheme;
      expect(
        (lingkaran.decoration! as BoxDecoration).color,
        skema.errorContainer,
      );
      expect(find.byType(AlertDialog), findsOneWidget);
    });
  });

  group('Iterasi 8 (8-R4): audit akhir file Richie', () {
    testWidgets('lencana yang bisa diketuk memakai KetukMengecil; ketuk tetap '
        'membuka detail lencana', (tester) async {
      await pasang(tester, const ProfilScreen());
      await tester.pumpAndSettle();
      final lencana = find.byType(LencanaItem).first;
      expect(
        find.descendant(of: lencana, matching: find.byType(KetukMengecil)),
        findsOneWidget,
      );
      // Gulir ke tengah (bukan tepi atas yang bisa tertutup AppBar).
      await Scrollable.ensureVisible(tester.element(lencana), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(lencana);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
    });

    testWidgets('LencanaItem tanpa onTap tanpa efek tekan', (tester) async {
      final progres = progresLencanaSaatIni().first;
      await pasang(
        tester,
        Scaffold(
          body: Center(
            child: LencanaItem(
              progres: progres,
              latar: Colors.transparent,
              warnaIkon: Colors.transparent,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(KetukMengecil), findsOneWidget);
      expect(
        tester.widget<KetukMengecil>(find.byType(KetukMengecil)).enabled,
        isFalse,
      );
    });

    testWidgets('onboarding: animasi dimatikan → Lanjut langsung pindah slide '
        '(tanpa animateToPage berdurasi 0)', (tester) async {
      await pasang(
        tester,
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: const OnboardingScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(OnboardingStrings.judul1), findsOneWidget);

      await tester.tap(find.text(OnboardingStrings.lanjut));
      await tester.pump();
      expect(tester.takeException(), isNull);
      // Satu frame cukup: slide 2 sudah tampil (dengan animasi 350 ms slide 2
      // belum dibangun pada frame pertama).
      expect(find.text(OnboardingStrings.judul2), findsOneWidget);

      await tester.tap(find.text(OnboardingStrings.lanjut));
      await tester.pump();
      expect(find.text(OnboardingStrings.judul3), findsOneWidget);
      expect(find.text(OnboardingStrings.mulaiSekarang), findsOneWidget);
    });
  });

  group('Iterasi 9 (9-R1): tur 8 langkah yang jujur', () {
    /// MainShell berukuran [ukuran] dengan tur sudah di langkah 1.
    Future<MainShellState> mulaiTurR91(
      WidgetTester tester, {
      Size ukuran = const Size(360, 800),
    }) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = ukuran;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const MainShell()),
        ),
      );
      await tester.pumpAndSettle();
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      // Tidak di-await: Future selesai saat tur ditutup.
      mulaiTur(shell.context, shell: shell);
      await tester.pumpAndSettle();
      await tester.tap(find.text(TurStrings.mulaiTur));
      await tester.pumpAndSettle();
      return shell;
    }

    /// Elemen yang disorot langkah [ke] (1–8): kandidat pertama yang terpasang.
    GlobalKey targetLangkah(int ke) =>
        langkahTurUji[ke - 1].firstWhere((k) => k.currentContext != null);

    /// true bila pusat elemen [kunci] berada di dalam lubang sorotan.
    bool disorot(WidgetTester tester, GlobalKey kunci) {
      final lubang = lubangSorotanTur(tester);
      return lubang != null &&
          lubang.contains(tester.getCenter(find.byKey(kunci)));
    }

    Future<void> ketukSorotanR91(WidgetTester tester, int ke) async {
      await tester.tapAt(tester.getCenter(find.byKey(targetLangkah(ke))));
      await tester.pumpAndSettle();
    }

    Finder tombolLanjutTur() =>
        find.widgetWithText(FilledButton, TurStrings.lanjut);

    /// Petunjuk langkah tab (langkah 2, 5, 7).
    const petunjukTab = {
      2: TurStrings.jelajahPetunjuk,
      5: TurStrings.materiPetunjuk,
      7: TurStrings.profilPetunjuk,
    };

    testWidgets(
      'urutan 8 langkah: langkah lihat maju lewat Lanjut (ketukan '
      'sorotannya hanya menjelaskan) tanpa mengubah tab; langkah tab memindah '
      'tab dan langkah berikutnya menyorot elemen di tab itu',
      (tester) async {
        final shell = await mulaiTurR91(tester);

        for (var ke = 1; ke <= jumlahLangkahTur; ke++) {
          final alasan = 'langkah $ke';
          expect(indikatorTur(ke), findsOneWidget, reason: alasan);
          expect(shell.indexAktif, tabLangkahTurUji[ke - 1], reason: alasan);
          expect(disorot(tester, targetLangkah(ke)), isTrue, reason: alasan);
          final petunjuk = petunjukTab[ke];
          if (petunjuk == null) {
            // Langkah lihat: tombol Lanjut, tanpa petunjuk "Ketuk tab …".
            expect(tombolLanjutTur(), findsOneWidget, reason: alasan);
            for (final p in petunjukTab.values) {
              expect(find.text(p), findsNothing, reason: alasan);
            }
            final tabSebelum = shell.indexAktif;
            // 9-R15: ketukan sorotan tetap di langkah ini & menjelaskan.
            expect(find.text(TurStrings.setelahTur), findsNothing);
            await ketukSorotanR91(tester, ke);
            expect(indikatorTur(ke), findsOneWidget, reason: alasan);
            expect(
              find.text(
                ke == 6 ? TurStrings.krsNyalaJudul : TurStrings.setelahTur,
              ),
              findsOneWidget,
              reason: alasan,
            );
            await tester.tap(tombolLanjutTur());
            await tester.pumpAndSettle();
            expect(shell.indexAktif, tabSebelum, reason: alasan);
          } else {
            // Langkah tab: petunjuk "Ketuk tab …", tanpa tombol Lanjut.
            expect(find.text(petunjuk), findsOneWidget, reason: alasan);
            expect(tombolLanjutTur(), findsNothing, reason: alasan);
            await ketukSorotanR91(tester, ke);
            expect(shell.indexAktif, tabLangkahTurUji[ke], reason: alasan);
          }
        }

        expect(find.text(TurStrings.ringkasanJudul), findsOneWidget);
        expect(shell.indexAktif, MainShell.tabProfil);
      },
    );

    testWidgets('tidak ada perpindahan tab tanpa ketukan: setelah tab Materi '
        'diketuk, tab tetap Materi sampai tab Profil diketuk', (tester) async {
      final shell = await mulaiTurR91(tester);
      for (var ke = 1; ke <= 5; ke++) {
        await majuLangkahTur(tester, ke);
      }
      expect(indikatorTur(6), findsOneWidget);
      expect(shell.indexAktif, MainShell.tabMateri);

      // Langkah 6 (lihat) → Lanjut: masih di Materi.
      await tester.tap(tombolLanjutTur());
      await tester.pumpAndSettle();
      expect(indikatorTur(7), findsOneWidget);
      expect(shell.indexAktif, MainShell.tabMateri);

      // Ketukan di luar sorotan dan waktu yang berlalu tidak memindah tab.
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      expect(indikatorTur(7), findsOneWidget);
      expect(shell.indexAktif, MainShell.tabMateri);

      await ketukSorotanR91(tester, 7);
      expect(indikatorTur(8), findsOneWidget);
      expect(shell.indexAktif, MainShell.tabProfil);
    });

    testWidgets('Kembali: langkah sebelumnya beserta tab tempat langkah itu '
        'tampil', (tester) async {
      final shell = await mulaiTurR91(tester);
      for (var ke = 1; ke <= 7; ke++) {
        await majuLangkahTur(tester, ke);
      }
      expect(indikatorTur(8), findsOneWidget);
      Future<void> kembali() async {
        await tester.tap(find.widgetWithText(TextButton, TurStrings.kembali));
        await tester.pumpAndSettle();
      }

      await kembali();
      expect(indikatorTur(7), findsOneWidget);
      expect(shell.indexAktif, MainShell.tabMateri);
      await kembali();
      expect(indikatorTur(6), findsOneWidget);
      expect(shell.indexAktif, MainShell.tabMateri);
      await kembali();
      expect(indikatorTur(5), findsOneWidget);
      expect(shell.indexAktif, MainShell.tabJelajah);
      expect(disorot(tester, TurKunci.navMateri), isTrue);
      await kembali();
      await kembali();
      await kembali();
      expect(indikatorTur(2), findsOneWidget);
      expect(shell.indexAktif, MainShell.tabBeranda);
      expect(disorot(tester, TurKunci.navJelajah), isTrue);
    });

    testWidgets('layar lebar 1280×800: langkah tab memakai destinasi '
        'NavigationRail (ikon + label) sampai ringkasan', (tester) async {
      final shell = await mulaiTurR91(tester, ukuran: const Size(1280, 800));
      expect(find.byType(NavigationRail), findsOneWidget);
      final labelRail = {
        2: TurKunci.navJelajahRailLabel,
        5: TurKunci.navMateriRailLabel,
        7: TurKunci.navProfilRailLabel,
      };
      for (var ke = 1; ke <= jumlahLangkahTur; ke++) {
        final alasan = 'langkah $ke';
        expect(indikatorTur(ke), findsOneWidget, reason: alasan);
        expect(shell.indexAktif, tabLangkahTurUji[ke - 1], reason: alasan);
        final label = labelRail[ke];
        if (label != null) {
          // Sorotan mencakup ikon dan label destinasi rail.
          expect(disorot(tester, targetLangkah(ke)), isTrue, reason: alasan);
          expect(disorot(tester, label), isTrue, reason: alasan);
        }
        await majuLangkahTur(tester, ke);
      }
      expect(find.text(TurStrings.ringkasanJudul), findsOneWidget);
    });

    testWidgets('akun mentor: langkah 8 menyorot kartu status mentor', (
      tester,
    ) async {
      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      await mulaiTurR91(tester);
      for (var ke = 1; ke <= 7; ke++) {
        await majuLangkahTur(tester, ke);
      }
      expect(indikatorTur(8), findsOneWidget);
      expect(targetLangkah(8), TurKunci.kartuStatusMentor);
      expect(disorot(tester, TurKunci.kartuStatusMentor), isTrue);
      expect(find.text(TurStrings.statusMentorIsi), findsOneWidget);
      expect(find.text(TurStrings.mentorIsi), findsNothing);
      await tester.tap(tombolLanjutTur());
      await tester.pumpAndSettle();
      expect(find.text(TurStrings.ringkasanJudul), findsOneWidget);
    });

    testWidgets('9.1b regresi: ganti filter Ruang materi (Semua → KRS saya → '
        'dropdown → Semua) tanpa galat, kunci tur chip KRS tetap terpasang', (
      tester,
    ) async {
      await pasang(tester, const Scaffold(body: RuangMateriScreen()));
      await tester.pumpAndSettle();
      // 9-E5: pilihan tunggal → ChoiceChip.
      Finder chip(String label) => find.widgetWithText(ChoiceChip, label);
      void periksa(String langkah) {
        expect(tester.takeException(), isNull, reason: langkah);
        expect(TurKunci.materiKrs.currentContext, isNotNull, reason: langkah);
      }

      periksa('awal');
      await tester.tap(chip(MateriStrings.krsSaya));
      await tester.pumpAndSettle();
      periksa('KRS saya');

      // Mata kuliah lewat DropdownMenu (ketik sebagian nama lalu pilih).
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
      await tester.tap(
        find.widgetWithText(MenuItemButton, 'Statistika').hitTestable().first,
      );
      await tester.pumpAndSettle();
      periksa('dropdown Statistika');

      await tester.tap(chip(MateriStrings.semua));
      await tester.pumpAndSettle();
      periksa('Semua');
    });

    test('teks: syarat mentor memakai "minimal", petunjuk hanya "Ketuk tab", '
        'onboarding tanpa "setiap minggu"', () {
      expect(TurStrings.mentorIsi, startsWith('Minimal semester 3'));
      expect(TurStrings.mentorIsi, contains('minimal A-'));
      for (final p in petunjukTab.values) {
        expect(p, startsWith('Ketuk tab '));
        expect(p, isNot(contains('untuk lanjut')));
      }
      expect(OnboardingStrings.deskripsi3, isNot(contains('setiap minggu')));
      expect(TurStrings.langkah(3, jumlahLangkahTur), 'Langkah 3 dari 8');
    });
  });

  group('Iterasi 9 (9-R2): lencana permanen, Sirkel Pertama, kabar lencana '
      'baru', () {
    T baca<T>(WidgetTester tester) => Provider.of<T>(
      tester.element(find.byType(Navigator).first),
      listen: false,
    );

    /// Banyak notifikasi lencana yang menyebut lencana [nama].
    int jumlahKabarLencana(String nama) => DummyData.notifikasi
        .where(
          (n) =>
              n.jenis == JenisNotifikasi.lencana &&
              n.teks.contains('**$nama**'),
        )
        .length;

    /// Akun baru TI 2024: tanpa sirkel, simpanan, dan lencana.
    void daftarAkunBaruLencana() => expect(
      DummyData.daftarAkun(
        nama: 'Uji Lencana',
        nim: '241100123',
        email: 'ti2024.uji@kampus.ac.id',
        kataSandi: 'rahasia1',
      ),
      HasilDaftar.berhasil,
    );

    /// Sirkel mendatang pertama yang bisa digabung akun aktif saat ini.
    String sirkelBisaDigabung() {
      final sekarang = DateTime.now();
      return DummyData.sirkelMendatang()
          .firstWhere(
            (s) =>
                !s.penuh &&
                !s.sedangBerlangsung(sekarang) &&
                !DummyData.sudahGabung(s.id) &&
                !DummyData.adalahMentorSirkel(s.id) &&
                DummyData.cariBentrok(s) == null,
          )
          .id;
    }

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

    /// Aplikasi uji dengan BannerKabar seperti SirkelApp (navigatorKey +
    /// MaterialApp.builder), MainShell sebagai beranda.
    Future<void> pasangAplikasiBanner(WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final kunci = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: pasangDenganProvider(
            MaterialApp(
              navigatorKey: kunci,
              theme: AppTheme.light(),
              builder: BannerKabar.builder(kunci),
              home: const MainShell(),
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

    test('nama lencana "Sirkel Pertama" dengan syarat tetap', () {
      expect(ProfilStrings.lencanaSirkelPertama, 'Sirkel Pertama');
      expect(ProfilStrings.syaratSirkelPertama, 'Bergabung ke 1 sirkel');
      final pertama = hitungProgresLencana(
        sirkelDiikuti: 1,
        jamBelajar: 0,
        materiTersimpan: 0,
        sirkelTersimpan: 0,
        mentor: false,
      ).first;
      expect(pertama.id, IdLencana.sirkelPertama);
      expect(pertama.lencana.nama, ProfilStrings.lencanaSirkelPertama);
      expect(
        ProfilStrings.kabarLencanaBaru(pertama.lencana.nama, pertama.syarat),
        'Lencana baru: **Sirkel Pertama**! Bergabung ke 1 sirkel.',
      );
    });

    test('lencana tercatat tetap didapat walau nilai di bawah target (tampil '
        'penuh); yang belum tercatat tetap nilai kini/target', () {
      final hasil = hitungProgresLencana(
        sirkelDiikuti: 0,
        jamBelajar: 0,
        materiTersimpan: 1,
        sirkelTersimpan: 2,
        mentor: false,
        tercatat: {IdLencana.kolektorMateri},
      );
      final kolektor = hasil.firstWhere(
        (p) => p.id == IdLencana.kolektorMateri,
      );
      expect(kolektor.syaratTerpenuhi, isFalse);
      expect(kolektor.didapat, isTrue);
      expect(kolektor.nilaiTampil, targetKolektorMateri);
      expect(kolektor.rasio, 1.0);
      // Lencana didapat tetap diurutkan paling depan.
      expect(hasil.first.id, IdLencana.kolektorMateri);

      final penjelajah = hasil.firstWhere((p) => p.id == IdLencana.penjelajah);
      expect(penjelajah.didapat, isFalse);
      expect(penjelajah.nilaiTampil, 2);
      expect(penjelajah.target, targetPenjelajah);
    });

    testWidgets('akun baru gabung pertama di Detail → Sirkel Pertama tercatat; '
        'banner kabar lencana tampil SETELAH dialog gabung ditutup; ketuk → '
        'tab Profil', (tester) async {
      daftarAkunBaruLencana();
      final id = sirkelBisaDigabung();
      await pasangAplikasiBanner(tester);
      final getar = catatGetar(tester);
      final banner = find.byKey(BannerKabar.kunciKartu);

      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(AppRoutes.detailSirkel, arguments: id);
      await tester.pumpAndSettle();
      await tester.tap(find.text(SirkelStrings.gabung));
      await tester.pumpAndSettle();

      expect(find.text(SirkelStrings.gabungJudul), findsOneWidget);
      expect(DummyData.lencanaSudahDidapat(IdLencana.sirkelPertama), isTrue);
      expect(jumlahKabarLencana(ProfilStrings.lencanaSirkelPertama), 1);
      // Selama dialog terbuka kabar menunggu di antrean (tidak menimpa dialog).
      final notifikasi = baca<NotifikasiProvider>(tester);
      expect(notifikasi.kabarDitahan, isTrue);
      expect(notifikasi.kabarAktif, isNull);
      expect(notifikasi.jumlahKabar, 1);
      expect(banner, findsNothing);
      expect(getar, ['HapticFeedbackType.mediumImpact']);

      await tester.tap(find.text(SirkelStrings.nanti));
      await tester.pumpAndSettle();
      expect(notifikasi.kabarDitahan, isFalse);
      expect(banner, findsOneWidget);
      expect(
        find.descendant(
          of: banner,
          matching: find.textContaining(ProfilStrings.lencanaSirkelPertama),
        ),
        findsOneWidget,
      );
      // Getar kedua tepat saat kabar lencana terlihat (tidak dobel di dialog).
      expect(getar, hasLength(2));

      await tester.tap(banner);
      await tester.pumpAndSettle();
      expect(find.byType(DetailSirkelScreen), findsNothing);
      expect(
        tester.state<MainShellState>(find.byType(MainShell)).indexAktif,
        MainShell.tabProfil,
      );
      // Membuang pohon: Timer banner & provider ikut dibatalkan.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('keluar sirkel → Sirkel Pertama tetap didapat (tampil penuh); '
        'gabung lagi → kabar lencana tidak dobel', (tester) async {
      daftarAkunBaruLencana();
      await pasang(tester, const Scaffold(body: SizedBox.shrink()));
      await tester.pumpAndSettle();
      final sirkel = baca<SirkelProvider>(tester);
      final id = sirkelBisaDigabung();

      expect(sirkel.gabung(id), HasilGabung.berhasil);
      await tester.pump();
      expect(DummyData.lencanaSudahDidapat(IdLencana.sirkelPertama), isTrue);
      expect(jumlahKabarLencana(ProfilStrings.lencanaSirkelPertama), 1);

      expect(sirkel.keluar(id), HasilKeluar.berhasil);
      await tester.pump();
      final pertama = progresLencanaSaatIni().firstWhere(
        (p) => p.id == IdLencana.sirkelPertama,
      );
      expect(pertama.syaratTerpenuhi, isFalse);
      expect(pertama.didapat, isTrue);
      expect(pertama.nilaiTampil, pertama.target);

      expect(sirkel.gabung(sirkelBisaDigabung()), HasilGabung.berhasil);
      await tester.pump();
      expect(jumlahKabarLencana(ProfilStrings.lencanaSirkelPertama), 1);
    });

    testWidgets('hapus simpanan di bawah target → Penjelajah & Kolektor Materi '
        'tetap didapat; tercapai lagi → kabar tidak dobel', (tester) async {
      DummyData.aturSirkelDisimpan([]);
      DummyData.aturMateriDisimpan([]);
      await pasang(tester, const Scaffold(body: SizedBox.shrink()));
      await tester.pumpAndSettle();
      final sirkel = baca<SirkelProvider>(tester);
      final materi = baca<MateriProvider>(tester);
      final idSirkel = [
        for (final s in DummyData.semuaSirkel.take(targetPenjelajah)) s.id,
      ];
      final idMateri = [
        for (final m in DummyData.semuaMateri.take(targetKolektorMateri)) m.id,
      ];
      bool didapat(String id) =>
          progresLencanaSaatIni().firstWhere((p) => p.id == id).didapat;

      for (final id in idSirkel) {
        sirkel.toggleSimpan(id);
      }
      for (final id in idMateri) {
        materi.toggleSimpan(id);
      }
      await tester.pump();
      expect(jumlahKabarLencana(ProfilStrings.lencanaPenjelajah), 1);
      expect(jumlahKabarLencana(ProfilStrings.lencanaKolektorMateri), 1);

      // Satu simpanan dihapus: nilai di bawah target, lencana tetap.
      sirkel.toggleSimpan(idSirkel.first);
      materi.toggleSimpan(idMateri.first);
      await tester.pump();
      expect(DummyData.sirkelTersimpan, hasLength(targetPenjelajah - 1));
      expect(DummyData.materiTersimpan, hasLength(targetKolektorMateri - 1));
      expect(didapat(IdLencana.penjelajah), isTrue);
      expect(didapat(IdLencana.kolektorMateri), isTrue);

      // Disimpan lagi: syarat tercapai lagi, tetapi tanpa kabar kedua.
      sirkel.toggleSimpan(idSirkel.first);
      materi.toggleSimpan(idMateri.first);
      await tester.pump();
      expect(jumlahKabarLencana(ProfilStrings.lencanaPenjelajah), 1);
      expect(jumlahKabarLencana(ProfilStrings.lencanaKolektorMateri), 1);
    });

    testWidgets('lencana yang sudah dimiliki saat masuk tidak dirayakan ulang; '
        'mentor disetujui → kabar Mentor Sebaya sekali', (tester) async {
      masukSebagaiKakakTingkat();
      final notifikasiAwal = DummyData.notifikasi.length;
      await pasang(tester, const Scaffold(body: SizedBox.shrink()));
      await tester.pumpAndSettle();
      // Dasar awal dicatat diam-diam.
      expect(DummyData.notifikasi.length, notifikasiAwal);

      expect(authDari(tester).ajukanMentor(['Kalkulus I']), isTrue);
      await tester.pump();
      expect(jumlahKabarLencana(ProfilStrings.lencanaMentorSebaya), 0);

      // Timer peninjauan 30 detik selesai → mentor → lencana baru.
      await tester.pump(DummyData.lamaPeninjauanMentor);
      await tester.pumpAndSettle();
      expect(authDari(tester).statusMentor, StatusMentor.mentor);
      expect(DummyData.lencanaSudahDidapat(IdLencana.mentorSebaya), isTrue);
      expect(jumlahKabarLencana(ProfilStrings.lencanaMentorSebaya), 1);
    });

    testWidgets('Profil menampilkan "Sirkel Pertama", tanpa "Sesi Pertama"', (
      tester,
    ) async {
      await pasang(tester, const ProfilScreen());
      await tester.pumpAndSettle();
      expect(find.text(ProfilStrings.lencanaSirkelPertama), findsWidgets);
      expect(find.textContaining('Sesi Pertama'), findsNothing);
    });

    testWidgets('render Profil dengan lencana permanen di bawah target, 4 '
        'ukuran × 2 tema', (tester) async {
      await _ujiRender(
        tester,
        () => const ProfilScreen(),
        sebelum: () {
          DummyData.aturMateriDisimpan([]);
          DummyData.catatLencanaDidapat(IdLencana.kolektorMateri);
        },
      );
      expect(
        progresLencanaSaatIni()
            .firstWhere((p) => p.id == IdLencana.kolektorMateri)
            .didapat,
        isTrue,
      );
    });
  });

  group('Iterasi 9 (9-R3): lencana bisa ditindaklanjuti, kartu status '
      'mentor', () {
    /// Akun baru TI 2024: semua lencana belum didapat.
    void akunBaruR93() => expect(
      DummyData.daftarAkun(
        nama: 'Uji Aksi Lencana',
        nim: '241100124',
        email: 'aksi.lencana@kampus.ac.id',
        kataSandi: 'rahasia1',
      ),
      HasilDaftar.berhasil,
    );

    /// MainShell (semua route aplikasi) di tab Profil.
    Future<void> pasangProfilR93(WidgetTester tester) async {
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(360, 800) * 3.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const SizedBox.shrink());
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
      tester
          .state<MainShellState>(find.byType(MainShell))
          .pindahTab(MainShell.tabProfil);
      await tester.pumpAndSettle();
    }

    /// Membuka sheet detail lencana [id] dari context Profil.
    Future<void> bukaDetailR93(WidgetTester tester, String id) async {
      final konteks = tester.element(find.byType(ProfilScreen));
      final progres = progresLencanaSaatIni().firstWhere((p) => p.id == id);
      final (latar, ikon) = LencanaItem.warnaKe(konteks, 0);
      showDetailLencanaSheet(
        konteks,
        progres: progres,
        latar: latar,
        warnaIkon: ikon,
      );
      await tester.pumpAndSettle();
    }

    test('aksiLencana: setiap lencana punya aksi ke tempat syaratnya; Mentor '
        'Sebaya hanya untuk peserta', () {
      const peserta = StatusMentor.peserta;
      expect(
        aksiLencana(IdLencana.sirkelPertama, peserta)?.label,
        ProfilStrings.aksiCariSirkel,
      );
      expect(
        aksiLencana(IdLencana.anggotaAktif, peserta)?.label,
        ProfilStrings.aksiCariSirkel,
      );
      expect(
        aksiLencana(IdLencana.rajinHadir, peserta)?.label,
        ProfilStrings.aksiLihatJadwal,
      );
      expect(
        aksiLencana(IdLencana.kolektorMateri, peserta)?.label,
        ProfilStrings.aksiLihatMateri,
      );
      expect(
        aksiLencana(IdLencana.penjelajah, peserta)?.label,
        ProfilStrings.aksiJelajahiSirkel,
      );
      expect(
        aksiLencana(IdLencana.mentorSebaya, peserta)?.label,
        ProfilStrings.jadiMentor,
      );
      expect(
        aksiLencana(IdLencana.mentorSebaya, StatusMentor.menunggu),
        isNull,
      );
      expect(aksiLencana(IdLencana.mentorSebaya, StatusMentor.mentor), isNull);
      for (final id in IdLencana.semua) {
        if (id == IdLencana.mentorSebaya) continue;
        expect(aksiLencana(id, peserta), isNotNull, reason: id);
      }
      expect(ProfilStrings.sisaMenujuLencana(2), 'Tinggal 2 lagi');
    });

    testWidgets('lencana belum didapat: "Tinggal N lagi" + aksi membuka '
        'tujuan yang benar', (tester) async {
      // Tujuan tiap aksi: tab MainShell atau route di atasnya.
      final tujuan = <String, void Function()>{
        IdLencana.sirkelPertama: () => expect(
          tester.state<MainShellState>(find.byType(MainShell)).indexAktif,
          MainShell.tabJelajah,
        ),
        IdLencana.anggotaAktif: () => expect(
          tester.state<MainShellState>(find.byType(MainShell)).indexAktif,
          MainShell.tabJelajah,
        ),
        IdLencana.penjelajah: () => expect(
          tester.state<MainShellState>(find.byType(MainShell)).indexAktif,
          MainShell.tabJelajah,
        ),
        IdLencana.kolektorMateri: () => expect(
          tester.state<MainShellState>(find.byType(MainShell)).indexAktif,
          MainShell.tabMateri,
        ),
        IdLencana.rajinHadir: () =>
            expect(find.byType(SirkelSayaScreen), findsOneWidget),
        IdLencana.mentorSebaya: () =>
            expect(find.byType(PengajuanMentorScreen), findsOneWidget),
      };
      for (final MapEntry(key: id, value: periksa) in tujuan.entries) {
        DummyData.resetUntukTes();
        akunBaruR93();
        await pasangProfilR93(tester);
        final progres = progresLencanaSaatIni().firstWhere((p) => p.id == id);
        expect(progres.didapat, isFalse, reason: id);
        await bukaDetailR93(tester, id);
        expect(
          find.text(
            ProfilStrings.sisaMenujuLencana(
              progres.target - progres.nilaiTampil,
            ),
          ),
          findsOneWidget,
          reason: id,
        );
        final aksi = find.widgetWithText(
          OutlinedButton,
          aksiLencana(id, StatusMentor.peserta)!.label,
        );
        await Scrollable.ensureVisible(tester.element(aksi), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(aksi);
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing, reason: id);
        periksa();
      }
    });

    testWidgets('lencana sudah didapat: "Sudah didapat" tanpa tombol aksi', (
      tester,
    ) async {
      // Nadia sudah mendapat Sirkel Pertama (4 sirkel diikuti).
      await pasangProfilR93(tester);
      expect(
        progresLencanaSaatIni()
            .firstWhere((p) => p.id == IdLencana.sirkelPertama)
            .didapat,
        isTrue,
      );
      await bukaDetailR93(tester, IdLencana.sirkelPertama);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(ProfilStrings.didapat),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(OutlinedButton),
        ),
        findsNothing,
      );
    });

    testWidgets('kartu status mentor: "Memandu N sirkel mendatang" dari data; '
        'ketuk membuka Sirkel saya', (tester) async {
      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      final jumlah = DummyData.jumlahSirkelDipanduMendatang(AkunData.raka.id);
      expect(
        jumlah,
        DummyData.sirkelMendatang()
            .where((s) => s.mentor.id == AkunData.raka.id)
            .length,
      );
      await pasangProfilR93(tester);
      final baris = find.text(ProfilStrings.memanduSirkel(jumlah));
      expect(baris, findsOneWidget);
      expect(find.textContaining('/3'), findsNothing);
      await Scrollable.ensureVisible(tester.element(baris), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(baris);
      await tester.pumpAndSettle();
      expect(find.byType(SirkelSayaScreen), findsOneWidget);
    });

    testWidgets('render Profil mentor 4 ukuran × 2 tema', (tester) async {
      await _ujiRender(
        tester,
        () => const ProfilScreen(),
        sebelum: () => DummyData.aktifkanAkunUntukTes(AkunData.raka.email),
        siapkan: (tester) async {
          expect(
            find.text(
              ProfilStrings.memanduSirkel(
                DummyData.jumlahSirkelDipanduMendatang(AkunData.raka.id),
              ),
            ),
            findsOneWidget,
          );
        },
      );
    });

    testWidgets('render sheet detail lencana beraksi 4 ukuran × 2 tema', (
      tester,
    ) async {
      await _ujiRender(
        tester,
        () => const ProfilScreen(),
        sebelum: akunBaruR93,
        siapkan: (tester) async {
          await bukaDetailR93(tester, IdLencana.anggotaAktif);
          expect(
            find.widgetWithText(OutlinedButton, ProfilStrings.aksiCariSirkel),
            findsOneWidget,
          );
        },
      );
    });
  });

  group('Iterasi 9 (9-R4): teks Profil & pengajuan', () {
    test('satu kosakata pengajuan: "Sedang ditinjau", "Memeriksa data…", '
        '"Terverifikasi"; teks kembar satu sumber', () {
      expect(ProfilStrings.peranMenunggu, 'Sedang ditinjau');
      expect(
        LabelStatus.teksBawaan(JenisStatus.menunggu),
        ProfilStrings.peranMenunggu,
      );
      expect(
        ProfilStrings.menungguMataKuliah(['Kalkulus I']),
        'Sedang ditinjau: Kalkulus I',
      );
      expect(ProfilStrings.memeriksaData, 'Memeriksa data…');
      expect(ProfilStrings.hasilJudul, 'Hasil pemeriksaan');
      expect(ProfilStrings.terverifikasi, 'Terverifikasi');
      // SnackBar pengajuan: "ditinjau", tanpa titik.
      for (final snack in [
        ProfilStrings.pengajuanDikirim,
        ProfilStrings.tambahanDikirim,
      ]) {
        expect(snack, endsWith('untuk ditinjau'));
        expect(snack.toLowerCase(), isNot(contains('verifikasi')));
      }
      expect(ProfilStrings.manfaatMentor, 'Manfaat mentor');
      expect(ProfilStrings.bagianKetersediaan, 'Ketersediaan membimbing');
      expect(
        ProfilStrings.manfaatJadwal,
        'Atur jadwal dan ruang kampus sesimu sendiri',
      );
      // Teks kembar merujuk ke konstanta pemilik layar (pola urungkan 9.2).
      expect(
        identical(
          ProfilStrings.sirkelDihapus,
          SirkelStrings.dihapusDariSimpanan,
        ),
        isTrue,
      );
      expect(
        identical(
          ProfilStrings.materiDihapus,
          MateriStrings.dihapusDariSimpanan,
        ),
        isTrue,
      );
    });

    testWidgets('pengajuan ditinjau: Drawer berlabel "Sedang ditinjau"', (
      tester,
    ) async {
      masukSebagaiKakakTingkat();
      AuthProvider().ajukanMentor(['Kalkulus I']);
      await pasang(tester, const MainShell());
      await tester.tap(find.byTooltip(ShellStrings.menu));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(NavigationDrawer),
          matching: labelStatus(ProfilStrings.peranMenunggu),
        ),
        findsOneWidget,
      );
    });

    testWidgets('pengajuan: "Ketersediaan membimbing", lalu tahap 2 '
        '"Manfaat mentor" berisi manfaat jadwal, tanpa "Benefit"', (
      tester,
    ) async {
      masukSebagaiKakakTingkat();
      await pasang(tester, const ProfilScreen());
      await ketuk(tester, find.text(ProfilStrings.jadiMentor));
      expect(find.text(ProfilStrings.bagianKetersediaan), findsOneWidget);
      expect(find.textContaining('mengajar'), findsNothing);

      await isiDataPengajuan(tester);
      await ketuk(
        tester,
        find.widgetWithText(FilledButton, ProfilStrings.kirimData),
      );
      expect(find.text(ProfilStrings.pilihJudul), findsOneWidget);

      final manfaat = find.text(ProfilStrings.manfaatJadwal);
      await tester.scrollUntilVisible(
        manfaat,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(manfaat, findsOneWidget);
      expect(find.text(ProfilStrings.manfaatMentor), findsOneWidget);
      expect(find.textContaining('Benefit'), findsNothing);
      expect(find.textContaining('ruang diskusi'), findsNothing);
    });
  });

  group(
    'Iterasi 9 (9-R6): tur bisa dilewati, galat saat ditekan, kartu S&K',
    () {
      /// MainShell 360×800 (atau [ukuran]) dengan tur di kartu sambutan.
      Future<MainShellState> bukaTurR96(
        WidgetTester tester, {
        Size ukuran = const Size(360, 800),
      }) async {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = ukuran;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          pasangDenganProvider(
            MaterialApp(theme: AppTheme.light(), home: const MainShell()),
          ),
        );
        await tester.pumpAndSettle();
        final shell = tester.state<MainShellState>(find.byType(MainShell));
        // Tidak di-await: Future selesai saat tur ditutup.
        mulaiTur(shell.context, shell: shell);
        await tester.pumpAndSettle();
        return shell;
      }

      /// "Mulai tur" lalu maju sampai langkah [ke].
      Future<void> majuSampaiR96(WidgetTester tester, int ke) async {
        await tester.tap(find.text(TurStrings.mulaiTur));
        await tester.pumpAndSettle();
        for (var i = 1; i < ke; i++) {
          await majuLangkahTur(tester, i);
        }
        expect(indikatorTur(ke), findsOneWidget);
      }

      void cekTurSelesaiR96(MainShellState shell) {
        expect(find.text(TurStrings.sambutanJudul), findsNothing);
        expect(find.text(TurStrings.ringkasanJudul), findsNothing);
        expect(find.byType(PageIndicator), findsNothing);
        expect(find.text(TurStrings.turDilewati), findsOneWidget);
        expect(shell.indexAktif, MainShell.tabBeranda);
      }

      testWidgets('Lewati dari kartu sambutan → tur selesai, tab Beranda, '
          'SnackBar cara membukanya lagi', (tester) async {
        final shell = await bukaTurR96(tester);
        await tester.tap(find.widgetWithText(TextButton, TurStrings.lewati));
        await tester.pumpAndSettle();
        cekTurSelesaiR96(shell);
        expect(authDari(tester).akunBaru, isFalse);
        // Teks menunjuk ke menu yang memang ada.
        expect(TurStrings.turDilewati, contains(ShellStrings.menu));
        expect(TurStrings.turDilewati, contains(ShellStrings.panduan));
      });

      testWidgets(
        'Lewati dari langkah 4 (tab Jelajah) → tur selesai, kembali ke '
        'Beranda',
        (tester) async {
          final shell = await bukaTurR96(tester);
          await majuSampaiR96(tester, 4);
          expect(shell.indexAktif, MainShell.tabJelajah);
          await tester.tap(find.widgetWithText(TextButton, TurStrings.lewati));
          await tester.pumpAndSettle();
          cekTurSelesaiR96(shell);
        },
      );

      testWidgets('tombol kembali Android: langkah 3 → 2 beserta tab-nya; '
          'langkah 1 & kartu sambutan → tur selesai', (tester) async {
        final shell = await bukaTurR96(tester);
        await majuSampaiR96(tester, 3);
        expect(shell.indexAktif, MainShell.tabJelajah);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(indikatorTur(2), findsOneWidget);
        expect(shell.indexAktif, MainShell.tabBeranda);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(indikatorTur(1), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        cekTurSelesaiR96(shell);

        // Kartu sambutan.
        mulaiTur(shell.context, shell: shell);
        await tester.pumpAndSettle();
        expect(find.text(TurStrings.sambutanJudul), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        cekTurSelesaiR96(shell);
      });

      // 9-R15: ajakan utama langkah tab. 9-R17: berupa perintah, bukan tombol.
      testWidgets(
        'petunjuk langkah tab = teks tebal primary berikon jari tanpa '
        'tombol, sama di bar & rail; Lewati dan Kembali tetap ada, tanpa '
        'Lanjut',
        (tester) async {
          for (final ukuran in const [Size(360, 800), Size(1280, 800)]) {
            final alasan = '$ukuran';
            await tester.pumpWidget(const SizedBox.shrink());
            DummyData.resetUntukTes();
            await bukaTurR96(tester, ukuran: ukuran);
            await majuSampaiR96(tester, 2);
            final petunjuk = find.text(TurStrings.jelajahPetunjuk);
            expect(petunjuk, findsOneWidget, reason: alasan);
            expect(
              find.ancestor(
                of: petunjuk,
                matching: find.byWidgetPredicate(
                  (w) => w is ButtonStyleButton || w is InkResponse,
                ),
              ),
              findsNothing,
              reason: alasan,
            );
            final tema = Theme.of(tester.element(petunjuk));
            final gaya = tester.widget<Text>(petunjuk).style!;
            expect(gaya.color, tema.colorScheme.primary, reason: alasan);
            expect(gaya.fontWeight, FontWeight.w800, reason: alasan);
            expect(
              gaya.fontSize,
              tema.textTheme.titleMedium!.fontSize,
              reason: alasan,
            );
            expect(
              find.byIcon(Icons.touch_app),
              findsOneWidget,
              reason: alasan,
            );
            expect(find.text(TurStrings.lewati), findsOneWidget);
            expect(find.text(TurStrings.kembali), findsOneWidget);
            expect(find.text(TurStrings.lanjut), findsNothing);
          }
        },
      );

      testWidgets('Daftar kosong + Buat akun: semua galat tampil sekaligus dan '
          'layar digulir ke galat pertama', (tester) async {
        await pasang(
          tester,
          const DaftarScreen(),
          ukuran: const Size(360, 500),
        );
        await ketuk(tester, tombolBuatAkun());
        for (final galat in [
          AuthStrings.namaWajib,
          AuthStrings.nimWajib,
          AuthStrings.emailWajib,
          AuthStrings.sandiWajib,
          AuthStrings.ketentuanWajib,
        ]) {
          expect(find.text(galat), findsOneWidget, reason: galat);
        }
        // Galat pertama (nama) terlihat di layar.
        final kotak = tester.getRect(find.text(AuthStrings.namaWajib));
        expect(kotak.top, greaterThanOrEqualTo(0));
        expect(kotak.bottom, lessThanOrEqualTo(500));
      });

      testWidgets('pengajuan tahap 1 kosong + Kirim data: galat hari, alasan, '
          'transkrip, persetujuan; digulir ke galat pertama', (tester) async {
        masukSebagaiKakakTingkat();
        await pasang(tester, const PengajuanMentorScreen());
        // V2: aturan panjang alasan terlihat sejak awal.
        expect(
          find.text(
            ProfilStrings.alasanBantuan(PengajuanMentorScreen.panjangMinAlasan),
          ),
          findsOneWidget,
        );
        expect(find.byType(TeksGalat), findsNothing);

        await tester.tap(
          find.widgetWithText(FilledButton, ProfilStrings.kirimData),
        );
        await tester.pumpAndSettle();
        for (final galat in [
          ProfilStrings.pilihHari,
          ProfilStrings.alasanWajib,
          ProfilStrings.transkripWajib,
          ProfilStrings.setujuDataWajib,
        ]) {
          expect(find.text(galat), findsOneWidget, reason: galat);
        }
        expect(find.byType(SnackBar), findsNothing);
        expect(authDari(tester).pengajuanMentor, isNull);
        final hari = tester.getRect(find.text(ProfilStrings.pilihHari));
        expect(hari.top, greaterThanOrEqualTo(0));
        expect(hari.bottom, lessThanOrEqualTo(800));

        // Bagian yang diperbaiki kehilangan galatnya.
        await ketuk(tester, find.widgetWithText(FilterChip, 'Sen'));
        expect(find.text(ProfilStrings.pilihHari), findsNothing);
        await ketuk(tester, find.text(ProfilStrings.setujuData));
        expect(find.text(ProfilStrings.setujuDataWajib), findsNothing);
      });

      // 9-R8: dulu dua segmen multi-pilih; kini tiga kartu bertombol radio.
      testWidgets('mode: tiga kartu radio Online/Offline/Keduanya; satu '
          'terpilih, tersimpan apa adanya', (tester) async {
        masukSebagaiKakakTingkat();
        await pasang(
          tester,
          const PengajuanMentorScreen(
            lamaUnggah: Duration(milliseconds: 10),
            lamaVerifikasi: Duration(milliseconds: 10),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byWidgetPredicate((w) => w is SegmentedButton),
          findsNothing,
        );
        final radio = find.byType(Radio<ModeMengajar>);
        expect(
          tester.widgetList<Radio<ModeMengajar>>(radio).map((x) => x.value),
          [ModeMengajar.online, ModeMengajar.offline, ModeMengajar.keduanya],
        );
        ModeMengajar? terpilih() => tester
            .widget<RadioGroup<ModeMengajar>>(
              find.byType(RadioGroup<ModeMengajar>),
            )
            .groupValue;
        expect(terpilih(), ModeMengajar.keduanya);
        for (final keterangan in [
          ProfilStrings.modeOnlineSub,
          ProfilStrings.modeOfflineSub,
          ProfilStrings.modeKeduanyaSub,
        ]) {
          expect(find.text(keterangan), findsOneWidget);
        }

        await ketuk(tester, find.text(ProfilStrings.modeOffline));
        expect(terpilih(), ModeMengajar.offline);

        await isiDataPengajuan(tester);
        await ketuk(
          tester,
          find.widgetWithText(FilledButton, ProfilStrings.kirimData),
        );
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pumpAndSettle();
        expect(authDari(tester).pengajuanMentor!.mode, ModeMengajar.offline);
      });

      testWidgets(
        'tahap 2: Ajukan tanpa pilihan & tanpa S&K → dua galat; kartu '
        'S&K terbuka, beraksen, terbuka lagi bila ditutup; kartu belum '
        'memenuhi beraksen error',
        (tester) async {
          masukSebagaiKakakTingkat();
          await pasang(
            tester,
            const PengajuanMentorScreen(
              lamaUnggah: Duration(milliseconds: 10),
              lamaVerifikasi: Duration(milliseconds: 10),
            ),
          );
          await isiDataPengajuan(tester);
          await ketuk(
            tester,
            find.widgetWithText(FilledButton, ProfilStrings.kirimData),
          );
          await tester.pump(const Duration(milliseconds: 50));
          await tester.pumpAndSettle();
          expect(find.text(ProfilStrings.pilihJudul), findsOneWidget);

          // Kartu S&K: terbuka, aksenContainer, centang di dalam kartu.
          final layar = tester.element(find.byType(PengajuanMentorScreen));
          final warna = Theme.of(layar).extension<WarnaSirkel>()!;
          final skema = Theme.of(layar).colorScheme;
          Card kartuBerisi(Finder isi) => tester.widget<Card>(
            find.ancestor(of: isi, matching: find.byType(Card)).first,
          );
          expect(find.text(ProfilStrings.syaratKetentuan.last), findsOneWidget);
          expect(find.text(ProfilStrings.skWajibDibaca), findsOneWidget);
          expect(
            kartuBerisi(find.text(ProfilStrings.setujuSk)).color,
            // 9-E15: kaca isi berwarna aksenContainer.
            layar.kacaIsi.berwarna(warna.aksenContainer),
          );

          // Kartu belum memenuhi: ikon & judul error.
          final gagal = DummyData.akademikAktif().transkrip.keys
              .where((mk) => !DummyData.cekSyaratMentor(mk).lolos)
              .length;
          expect(
            tester
                .widget<Text>(
                  find.text(ProfilStrings.belumMemenuhiJumlah(gagal)),
                )
                .style
                ?.color,
            skema.error,
          );
          expect(
            tester.widget<Icon>(find.byIcon(Icons.block)).color,
            skema.error,
          );

          // S&K ditutup lalu Ajukan: kartu terbuka lagi, kedua galat tampil.
          await ketuk(tester, find.text(ProfilStrings.skJudul));
          expect(find.byType(CentangWajib), findsNothing);
          await ketuk(
            tester,
            find.widgetWithText(FilledButton, ProfilStrings.ajukan),
          );
          expect(find.text(ProfilStrings.pilihMataKuliahWajib), findsOneWidget);
          expect(find.text(ProfilStrings.setujuSkWajib), findsOneWidget);
          expect(DummyData.statusMentor, StatusMentor.peserta);
        },
      );
    },
  );

  group('Iterasi 9 (9-R5): nama & ikon aplikasi', () {
    // Test penjaga berkas platform (pola 8-J4: baca file dari root proyek).
    const resR95 = 'android/app/src/main/res';

    /// Ukuran ikon per folder mipmap (px): legacy 48 dp, foreground 108 dp.
    const legacyR95 = {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
    };
    const foregroundR95 = {
      'mdpi': 108,
      'hdpi': 162,
      'xhdpi': 216,
      'xxhdpi': 324,
      'xxxhdpi': 432,
    };

    /// Lebar & tinggi PNG dari header IHDR (byte 16–23, big-endian), setelah
    /// memastikan tanda tangan PNG.
    (int, int) ukuranPngR95(List<int> b) {
      expect(b.sublist(1, 4), 'PNG'.codeUnits);
      int baca(int i) =>
          (b[i] << 24) | (b[i + 1] << 16) | (b[i + 2] << 8) | b[i + 3];
      return (baca(16), baca(20));
    }

    /// Mendekode PNG di [path] (dart:ui, di luar zona waktu palsu test) dan
    /// mengembalikan pembaca nilai RGBA piksel (x, y).
    Future<List<int> Function(int x, int y)> pikselR95(
      WidgetTester tester,
      String path,
    ) async {
      final baca = await tester.runAsync(() async {
        final codec = await ui.instantiateImageCodec(
          File(path).readAsBytesSync(),
        );
        final gambar = (await codec.getNextFrame()).image;
        final lebar = gambar.width;
        final data = (await gambar.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        gambar.dispose();
        return (int x, int y) {
          final i = (y * lebar + x) * 4;
          return [for (var k = 0; k < 4; k++) data.getUint8(i + k)];
        };
      });
      return baca!;
    }

    test('AndroidManifest: nama aplikasi "Sirkel"', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      expect(manifest, contains('android:label="Sirkel"'));
      expect(manifest, isNot(contains('sirkel_mobile')));
      expect(manifest, contains('android:icon="@mipmap/ic_launcher"'));
    });

    test('ikon adaptif merujuk foreground mipmap & warna latar', () {
      final xml = File('$resR95/mipmap-anydpi-v26/ic_launcher.xml')
          .readAsStringSync();
      expect(xml, contains('<adaptive-icon'));
      expect(xml, contains('@mipmap/ic_launcher_foreground'));
      expect(xml, contains('@color/ic_launcher_background'));
      final warna = File('$resR95/values/ic_launcher_background.xml')
          .readAsStringSync();
      expect(warna, contains('name="ic_launcher_background"'));
    });

    test('ic_launcher.png & ic_launcher_foreground.png ada di kelima folder '
        'dengan ukuran baku', () {
      for (final MapEntry(key: folder, value: sisi) in legacyR95.entries) {
        final f = File('$resR95/mipmap-$folder/ic_launcher.png');
        expect(f.existsSync(), isTrue, reason: f.path);
        expect(ukuranPngR95(f.readAsBytesSync()), (sisi, sisi), reason: f.path);
      }
      for (final MapEntry(key: folder, value: sisi) in foregroundR95.entries) {
        final f = File('$resR95/mipmap-$folder/ic_launcher_foreground.png');
        expect(f.existsSync(), isTrue, reason: f.path);
        expect(ukuranPngR95(f.readAsBytesSync()), (sisi, sisi), reason: f.path);
      }
    });

    // "Bukan ikon bawaan" diuji dari isi gambar, bukan ukuran berkas (ukuran
    // berkas berubah tiap kali PNG dikompres ulang): ikon legacy = lingkaran
    // putih (sudut transparan, tepi atas tengah putih); ikon bawaan Flutter
    // tidak punya latar lingkaran putih.
    testWidgets('ikon legacy: lingkaran putih penuh, sudut transparan', (
      tester,
    ) async {
      for (final MapEntry(key: folder, value: sisi) in legacyR95.entries) {
        final rgba = await pikselR95(
          tester,
          '$resR95/mipmap-$folder/ic_launcher.png',
        );
        expect(rgba(0, 0)[3], 0, reason: '$folder sudut');
        // 6% dari atas, di tengah: di dalam lingkaran, di luar logo (70%).
        expect(rgba(sisi ~/ 2, (sisi * 0.06).round()), [
          255,
          255,
          255,
          255,
        ], reason: '$folder latar putih');
      }
    });

    testWidgets('ikon foreground: latar transparan, logo di tengah (zona '
        'aman)', (tester) async {
      for (final MapEntry(key: folder, value: sisi) in foregroundR95.entries) {
        final rgba = await pikselR95(
          tester,
          '$resR95/mipmap-$folder/ic_launcher_foreground.png',
        );
        // Di luar zona aman 66 dp (tepi 21 dp dari 108) harus transparan.
        final tepi = (sisi * 20 / 108).floor();
        for (final (x, y) in [
          (tepi, sisi ~/ 2),
          (sisi - 1 - tepi, sisi ~/ 2),
          (sisi ~/ 2, tepi),
          (sisi ~/ 2, sisi - 1 - tepi),
        ]) {
          expect(rgba(x, y)[3], 0, reason: '$folder ($x,$y)');
        }
        // Titik tengah logo (lingkaran kuning) tidak transparan.
        expect(
          rgba(sisi ~/ 2, sisi ~/ 2)[3],
          greaterThan(0),
          reason: '$folder tengah',
        );
      }
    });
  });

  group('Iterasi 9 (9-R7): dialog, angka berjalan, goyang kolom Masuk', () {
    /// Halaman kosong bertulisan "asal" sebagai pemanggil dialog/widget uji.
    Future<void> pasangR97(
      WidgetTester tester, {
      Widget isi = const Text('asal'),
      bool animasiMati = false,
    }) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(disableAnimations: animasiMati),
              child: child!,
            ),
            home: Scaffold(body: Center(child: isi)),
          ),
        ),
      );
    }

    /// Kepekatan dan skala dialog yang sedang tampil.
    (double, double) gerakDialogR97(WidgetTester tester) {
      final dialog = find.byType(AlertDialog);
      final pudar = tester.widget<FadeTransition>(
        find.ancestor(of: dialog, matching: find.byType(FadeTransition)).first,
      );
      final skala = tester.widget<ScaleTransition>(
        find.ancestor(of: dialog, matching: find.byType(ScaleTransition)).first,
      );
      return (pudar.opacity.value, skala.scale.value);
    }

    Widget dialogR97(BuildContext context) => AlertDialog(
      scrollable: true,
      title: const Text('Judul dialog'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Ya'),
        ),
      ],
    );

    test(
      'showDialog( tidak dipakai langsung di lib/ (lewat tampilkanDialog)',
      () {
        // Test penjaga (pola 8-J4): baris komentar dilewati.
        final pola = RegExp(r'\bshowDialog\s*[<(]');
        final langgar = <String>[];
        var pemakai = 0;
        for (final berkas
            in Directory('lib')
                .listSync(recursive: true)
                .whereType<File>()
                .where((f) => f.path.endsWith('.dart'))) {
          final path = berkas.path.replaceAll(r'\', '/');
          for (final (i, baris) in berkas.readAsLinesSync().indexed) {
            final teks = baris.trim();
            if (teks.startsWith('//')) continue;
            if (pola.hasMatch(teks)) langgar.add('$path:${i + 1}: $teks');
            if (teks.contains('tampilkanDialog<')) pemakai++;
          }
        }
        expect(langgar, isEmpty, reason: langgar.join('\n'));
        expect(pemakai, greaterThan(1));
      },
    );

    testWidgets('tampilkanDialog: memudar masuk sambil membesar ke 1,0; '
        'ditutup hanya memudar; hasil pop dikembalikan', (tester) async {
      await pasangR97(tester);
      Object? hasil = 'belum';
      tampilkanDialog<bool>(
        tester.element(find.text('asal')),
        builder: dialogR97,
      ).then((nilai) => hasil = nilai);
      await tester.pump();
      await tester.pump(AppMotion.dialog ~/ 10);
      final (pudarMasuk, skalaMasuk) = gerakDialogR97(tester);
      expect(pudarMasuk, inExclusiveRange(0, 1));
      // 9-R10: dialog kini membesar dari bawah 1 (dulu mengecil dari 1,1).
      expect(skalaMasuk, inExclusiveRange(AppMotion.skalaDialog, 1));

      await tester.pumpAndSettle();
      expect(gerakDialogR97(tester), (1.0, 1.0));

      await tester.tap(find.text('Ya'));
      await tester.pump();
      await tester.pump(AppMotion.dialog ~/ 5);
      final (pudarKeluar, skalaKeluar) = gerakDialogR97(tester);
      expect(pudarKeluar, inExclusiveRange(0, 1));
      expect(skalaKeluar, 1);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(hasil, isTrue);
    });

    testWidgets('tampilkanDialog: ketuk di luar menutup (hasil null) kecuali '
        'barrierDismissible false; animasi dimatikan → langsung', (
      tester,
    ) async {
      await pasangR97(tester, animasiMati: true);
      Object? hasil = 'belum';
      tampilkanDialog<bool>(
        tester.element(find.text('asal')),
        builder: dialogR97,
      ).then((nilai) => hasil = nilai);
      await tester.pump();
      expect(gerakDialogR97(tester), (1.0, 1.0));
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(hasil, isNull);

      tampilkanDialog<bool>(
        tester.element(find.text('asal')),
        barrierDismissible: false,
        builder: dialogR97,
      );
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
    });

    // 9-R11: dulu blurnya baru muncul tiba-tiba setelah pudar dialog selesai.
    // 9-J16: yang memburamkan kini kaca kartunya sendiri, bukan seluruh latar.
    testWidgets('dialog: kaca kartunya naik bertahap di luar lapisan '
        'opasitas, dan turun bertahap saat ditutup', (tester) async {
      await pasangR97(tester);
      final latar = find.byWidgetPredicate(
        (w) => w is KacaBuram && w.varian == VarianKaca.lembar && w.cair,
      );
      double kekuatan() => tester.widget<KacaBuram>(latar).kekuatan;
      void tanpaOpasitas(String saat) {
        // Mencakup semua kaca yang sedang memburamkan, bukan hanya latarnya.
        for (final e in find.byType(BackdropFilter).evaluate()) {
          e.visitAncestorElements((induk) {
            final w = induk.widget;
            expect(w is Opacity && w.opacity < 1, isFalse, reason: saat);
            expect(
              w is FadeTransition && w.opacity.value < 1,
              isFalse,
              reason: saat,
            );
            return true;
          });
        }
      }

      tampilkanDialog<bool>(
        tester.element(find.text('asal')),
        builder: dialogR97,
      );
      // Frame pertama: kotak kartunya baru akan diukur.
      await tester.pump();
      expect(find.byType(BackdropFilter), findsNothing);
      var sebelumnya = 0.0;
      for (final bagian in const ['1/4', '1/2', '3/4']) {
        await tester.pump(AppMotion.dialog ~/ 4);
        expect(find.byType(BackdropFilter), findsOneWidget, reason: bagian);
        expect(kekuatan(), greaterThan(sebelumnya), reason: bagian);
        expect(kekuatan(), lessThan(1), reason: bagian);
        sebelumnya = kekuatan();
        tanpaOpasitas(bagian);
      }
      await tester.pumpAndSettle();
      expect(kekuatan(), 1);

      await tester.tap(find.text('Ya'));
      await tester.pump();
      sebelumnya = 1.01;
      for (final bagian in const ['1/4', '1/2', '3/4']) {
        await tester.pump(AppMotion.dialog ~/ 4);
        expect(
          kekuatan(),
          lessThanOrEqualTo(sebelumnya),
          reason: 'tutup $bagian',
        );
        expect(kekuatan(), lessThan(1), reason: 'tutup $bagian');
        sebelumnya = kekuatan();
        tanpaOpasitas('tutup $bagian');
      }
      expect(sebelumnya, 0);
      await tester.pumpAndSettle();
      expect(latar, findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('dialog: mode Kurangi → kacanya langsung penuh; Kurangi '
        'transparansi → solid; tirainya sama', (tester) async {
      await pasangR97(tester, animasiMati: true);
      final latar = find.byWidgetPredicate(
        (w) => w is KacaBuram && w.varian == VarianKaca.lembar && w.cair,
      );

      /// Kepekatan tirai bawaan di belakang dialog.
      double tirai() =>
          tester
              .widgetList<ModalBarrier>(find.byType(ModalBarrier))
              .last
              .color
              ?.a ??
          0;
      tampilkanDialog<bool>(
        tester.element(find.text('asal')),
        builder: dialogR97,
      );
      await tester.pump();
      await tester.pump();
      expect(tester.widget<KacaBuram>(latar).kekuatan, 1);
      expect(tirai(), closeTo(alfaTirai, 0.01));
      await tester.tap(find.text('Ya'));
      await tester.pumpAndSettle();
      expect(latar, findsNothing);

      tester
          .element(find.text('asal'))
          .read<PengaturanProvider>()
          .aturKurangiTransparansi(true);
      await tester.pumpAndSettle();
      tampilkanDialog<bool>(
        tester.element(find.text('asal')),
        builder: dialogR97,
      );
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(latar, findsNothing);
      expect(find.byType(BackdropFilter), findsNothing);
      expect(tirai(), closeTo(0.32, 0.01));
    });

    testWidgets('dialog Keluar akun memakai gerak bersama; Batal → tetap '
        'masuk', (tester) async {
      await pasangR97(tester);
      konfirmasiKeluarAkun(tester.element(find.text('asal')));
      await tester.pump();
      await tester.pump(AppMotion.dialogLugas ~/ 5);
      expect(
        gerakDialogR97(tester).$2,
        inExclusiveRange(AppMotion.skalaMasuk, 1),
      );
      await tester.pumpAndSettle();
      expect(find.text(ProfilStrings.keluarJudul), findsOneWidget);
      await tester.tap(find.text(ProfilStrings.batal));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(authDari(tester).pengguna, isNotNull);
    });

    testWidgets('AngkaBerjalan: 0 → nilai → nilai baru, berakhir tepat; '
        'pembaca layar langsung membaca nilai akhir', (tester) async {
      Text teks() => tester.widget<Text>(
        find.descendant(
          of: find.byType(AngkaBerjalan),
          matching: find.byType(Text),
        ),
      );
      // 9-R9: selama berhitung angkanya berupa kolom digit (OdometerDigit).
      final kolom = find.byType(OdometerDigit);
      double kini() => tester.widget<OdometerDigit>(kolom).nilai;
      await pasangR97(tester, isi: const AngkaBerjalan(40));
      expect(kini(), 0);
      expect(find.bySemanticsLabel('40'), findsOneWidget);
      expect(tester.widget<OdometerDigit>(kolom).gaya?.fontFeatures, const [
        ui.FontFeature.tabularFigures(),
      ]);
      await tester.pump(AppMotion.angka ~/ 6);
      expect(kini(), inExclusiveRange(0, 40));
      await tester.pumpAndSettle();
      expect(kolom, findsNothing);
      expect(teks().data, '40');
      expect(teks().semanticsLabel, '40');

      // Nilai berubah: berhitung dari nilai lama, bukan dari 0 lagi.
      await pasangR97(tester, isi: const AngkaBerjalan(50));
      expect(find.bySemanticsLabel('50'), findsOneWidget);
      await tester.pump(AppMotion.angka ~/ 6);
      expect(kini(), inInclusiveRange(40, 50));
      await tester.pumpAndSettle();
      expect(teks().data, '50');

      // Desimal berkoma, dan teks utuh lewat format.
      await pasangR97(
        tester,
        isi: const AngkaBerjalan(25.5, key: ValueKey('desimal'), desimal: 1),
      );
      await tester.pumpAndSettle();
      expect(teks().data, '25,5');
      await pasangR97(
        tester,
        isi: AngkaBerjalan(
          2,
          key: const ValueKey('format'),
          format: (n) => ProfilStrings.lencanaTerkumpul(n.toInt(), 6),
        ),
      );
      expect(
        find.bySemanticsLabel(ProfilStrings.lencanaTerkumpul(2, 6)),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
      expect(teks().data, ProfilStrings.lencanaTerkumpul(2, 6));
    });

    testWidgets(
      'AngkaBerjalan dengan animasi dimatikan: langsung nilai akhir',
      (tester) async {
        await pasangR97(
          tester,
          isi: const AngkaBerjalan(40),
          animasiMati: true,
        );
        await tester.pump();
        expect(find.text('40'), findsOneWidget);
        expect(tester.hasRunningAnimations, isFalse);
      },
    );

    testWidgets('Profil: ketiga ubin statistik memakai AngkaBerjalan', (
      tester,
    ) async {
      await pasang(tester, const ProfilScreen());
      await tester.pumpAndSettle();
      for (final (label, nilai) in [
        (ProfilStrings.statSirkel, '${DummyData.jadwalPengguna().length}'),
        (ProfilStrings.statJamBelajar, formatJam(DummyData.jumlahJamBelajar)),
        (
          ProfilStrings.statMateriDisimpan,
          '${DummyData.materiTersimpan.length}',
        ),
      ]) {
        final angka = find.descendant(
          of: find.ancestor(
            of: find.text(label),
            matching: find.byType(UbinStat),
          ),
          matching: find.byType(AngkaBerjalan),
        );
        expect(angka, findsOneWidget, reason: label);
        expect(
          find.descendant(of: angka, matching: find.text(nilai)),
          findsOneWidget,
          reason: label,
        );
      }
    });

    /// Mencatat panggilan HapticFeedback (argumen 'HapticFeedbackType.*').
    List<String> catatGetarR97(WidgetTester tester) {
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

    /// Mengisi form Masuk lalu menekan Masuk sampai simulasi proses selesai
    /// dan galatnya tampil (animasi goyang baru dimulai).
    Future<void> cobaMasukR97(
      WidgetTester tester, {
      required String email,
      required String sandi,
    }) async {
      await tester.enterText(find.byType(TextFormField).at(0), email);
      await tester.enterText(find.byType(TextFormField).at(1), sandi);
      await tester.pumpAndSettle();
      await tester.tap(tombolMasuk());
      await tester.pump();
      await tester.pump(authDari(tester).jedaProses);
      await tester.pump();
    }

    /// Simpangan mendatar terjauh kolom Masuk ke-[i] selama goyang berjalan,
    /// diukur tiap 10 ms.
    Future<double> simpanganR97(WidgetTester tester, int i) async {
      final awal = tester.getTopLeft(find.byType(KolomBergoyang).at(i)).dx;
      var terjauh = 0.0;
      for (var ms = 0; ms < AppMotion.goyang.inMilliseconds; ms += 10) {
        await tester.pump(const Duration(milliseconds: 10));
        final x = tester.getTopLeft(find.byType(TextFormField).at(i)).dx;
        terjauh = math.max(terjauh, (x - awal).abs());
      }
      return terjauh;
    }

    testWidgets('sandi salah: kolom sandi bergoyang lalu kembali tepat, '
        'getar ringan sekali; kolom email diam', (tester) async {
      await pasangMasuk(tester);
      final getar = catatGetarR97(tester);
      final posisi = [
        for (var i = 0; i < 2; i++)
          tester.getTopLeft(find.byType(TextFormField).at(i)).dx,
      ];
      await cobaMasukR97(
        tester,
        email: AkunData.nadia.email,
        sandi: 'salah123',
      );
      expect(find.text(AuthStrings.sandiSalah), findsOneWidget);
      expect(await simpanganR97(tester, 1), inInclusiveRange(2, 10));

      await tester.pumpAndSettle();
      for (var i = 0; i < 2; i++) {
        expect(
          tester.getTopLeft(find.byType(TextFormField).at(i)).dx,
          posisi[i],
        );
      }
      expect(getar, ['HapticFeedbackType.selectionClick']);

      // Email belum terdaftar: giliran kolom email, kolom sandi diam.
      await cobaMasukR97(
        tester,
        email: 'orang.lain@kampus.ac.id',
        sandi: 'apaSaja123',
      );
      expect(find.text(AuthStrings.emailBelumTerdaftar), findsOneWidget);
      var sandiBergeser = false;
      for (var ms = 0; ms < AppMotion.goyang.inMilliseconds; ms += 50) {
        await tester.pump(const Duration(milliseconds: 50));
        final x = tester.getTopLeft(find.byType(TextFormField).at(1)).dx;
        sandiBergeser = sandiBergeser || x != posisi[1];
      }
      expect(sandiBergeser, isFalse);
      await tester.pumpAndSettle();
      expect(getar, hasLength(2));
    });

    testWidgets('sandi salah dengan animasi dimatikan: tanpa goyang, pesan & '
        'getar tetap ada', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pasangMasuk(tester);
      final getar = catatGetarR97(tester);
      await cobaMasukR97(
        tester,
        email: AkunData.nadia.email,
        sandi: 'salah123',
      );
      expect(await simpanganR97(tester, 1), 0);
      await tester.pumpAndSettle();
      expect(find.text(AuthStrings.sandiSalah), findsOneWidget);
      expect(getar, ['HapticFeedbackType.selectionClick']);
    });
  });

  group('Iterasi 9 (9-J6, 9.6b): Daftar dengan animasi dimatikan', () {
    /// Daftar dengan pengaturan sistem "kurangi gerak" aktif.
    Future<void> pasangDaftarMatiJ96b(WidgetTester tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pasang(tester, const DaftarScreen());
      await tester.pumpAndSettle();
    }

    testWidgets('kartu akademik muncul & hilang mengikuti NIM tanpa '
        'exception', (tester) async {
      await pasangDaftarMatiJ96b(tester);
      final kolomNim = find.byType(TextFormField).at(1);
      final data = DummyData.cariDataAkademik('261200123')!;
      final ringkas = find.text(
        AuthStrings.ringkasAkademik(
          data.prodi,
          data.angkatan,
          data.semester,
          data.krs.length,
        ),
      );

      await tester.enterText(kolomNim, '261200123');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(ringkas, findsOneWidget);

      await tester.enterText(kolomNim, '2612');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(ringkas, findsNothing);
    });

    testWidgets('indikator sandi muncul, berganti, dan hilang tanpa '
        'exception', (tester) async {
      await pasangDaftarMatiJ96b(tester);
      final kolomSandi = find.byType(TextFormField).at(3);
      final indikator = find.byType(IndikatorSandi);
      expect(tester.getSize(indikator).height, 0);

      for (final (sandi, label) in const [
        ('abcdef', AuthStrings.sandiLemah),
        ('Abcdef12!', AuthStrings.sandiKuat),
      ]) {
        await tester.enterText(kolomSandi, sandi);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: sandi);
        expect(find.text(label), findsOneWidget);
        expect(tester.getSize(indikator).height, greaterThan(0));
      }

      await tester.enterText(kolomSandi, '');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(indikator).height, 0);
    });
  });

  group('Iterasi 9 (9-R8): judul besar Profil & Simpanan, pengajuan, momen '
      'sukses, Onboarding, Splash', () {
    /// Posisi gulir vertikal utama halaman.
    ScrollPosition posisiR98(WidgetTester tester) => tester
        .stateList<ScrollableState>(find.byType(Scrollable))
        .firstWhere(
          (s) => axisDirectionToAxis(s.axisDirection) == Axis.vertical,
        )
        .position;

    final besar = find.byKey(SliverJudulBesar.kunciJudulBesar);
    final kecil = find.byKey(SliverJudulBesar.kunciJudulKecil);

    testWidgets('Profil: judul besar → judul di kapsul kaca saat digulir', (
      tester,
    ) async {
      await pasang(tester, const ProfilScreen());
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(besar).data, ProfilStrings.judul);
      expect(kecil, findsNothing);
      posisiR98(tester).jumpTo(200);
      await tester.pumpAndSettle();
      expect(besar, findsNothing);
      expect(tester.widget<Text>(kecil).data, ProfilStrings.judul);
      // 9-C18: hanya kapsulnya yang berkaca, bukan bar selebar layar.
      final kaca = find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(KacaBuram),
      );
      expect(kaca, findsOneWidget);
      expect(tester.widget<KacaBuram>(kaca).key, KapsulJudul.kunciKaca);
      expect(tester.getSize(kaca).height, KapsulJudul.tinggi);
    });

    testWidgets('Simpanan: TabBar menempel di kepala halaman saat digulir', (
      tester,
    ) async {
      for (final id in ['s1', 's2', 's3', 's4']) {
        DummyData.toggleSimpanSirkel(id);
      }
      await pasang(tester, const SimpananScreen());
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(besar).data, ProfilStrings.simpananJudul);
      await tester.drag(find.byType(TabBarView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(besar, findsNothing);
      expect(tester.widget<Text>(kecil).data, ProfilStrings.simpananJudul);
      expect(
        tester.getTopLeft(find.byType(TabBar)).dy,
        moreOrLessEquals(
          kToolbarHeight +
              SliverJudulBesar.sisipBawah +
              TabTersegmen.jarakDalam,
          epsilon: 1,
        ),
      );
      // 9-C29: hanya judul ringkasnya yang berkaca; TabBar tetap menyatu dengan
      // halaman.
      final kaca = find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(KacaBuram),
      );
      expect(kaca, findsOneWidget);
      expect(tester.widget<KacaBuram>(kaca).key, KapsulJudul.kunciKaca);
      // Tab lain tetap bisa dibuka dari bar yang menempel.
      await tester.tap(find.byType(Tab).last);
      await tester.pumpAndSettle();
      expect(find.text(ProfilStrings.materiKosongJudul), findsOneWidget);
    });

    testWidgets('pengajuan: nilai Data akademik rata kiri di kolom yang sama; '
        'pindah tahap beranimasi', (tester) async {
      masukSebagaiKakakTingkat();
      await pasang(tester, const PengajuanMentorScreen());
      await tester.pumpAndSettle();
      final kiri = <double>{
        for (final label in [
          ProfilStrings.labelProdi,
          ProfilStrings.labelAngkatan,
          ProfilStrings.labelSemester,
          ProfilStrings.labelIpk,
        ])
          tester
              .getTopLeft(
                find
                    .descendant(
                      of: find
                          .ancestor(
                            of: find.text(label),
                            matching: find.byType(Row),
                          )
                          .first,
                      matching: find.byType(Text),
                    )
                    .last,
              )
              .dx,
      };
      expect(kiri, hasLength(1));

      final penukar = tester.widget<AnimatedSwitcher>(
        find
            .ancestor(
              of: find.text(ProfilStrings.bagianAkademik),
              matching: find.byType(AnimatedSwitcher),
            )
            .first,
      );
      expect(penukar.duration, AppMotion.panjang);
    });

    // 9-R10: dulu dialog tampilkanMomenSukses; kini centangnya di tombol.
    testWidgets('TombolProses.sukses: centang tergambar sekali lalu selesai '
        'sendiri; animasi dimatikan → langsung selesai', (tester) async {
      for (final mati in const [false, true]) {
        var selesai = false;
        final tombol = GlobalKey<TombolProsesState>();
        await pasang(
          tester,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: mati),
              child: Scaffold(
                body: Center(
                  child: TombolProses(
                    key: tombol,
                    label: 'kirim',
                    onPressed: () async {
                      await tombol.currentState!.sukses();
                      selesai = true;
                    },
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('kirim'));
        await tester.pump();
        await tester.pump(AppMotion.centangTombol ~/ 3);
        expect(
          find.byType(CentangTergambar),
          mati ? findsNothing : findsOneWidget,
        );
        expect(selesai, mati);
        await tester.pumpAndSettle();
        expect(selesai, isTrue);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('Ketentuan dari Daftar: judul besar, bar "Saya mengerti" '
        'berbahan kaca, poin terakhir bisa digulir ke atasnya', (tester) async {
      await pasang(tester, const DaftarScreen());
      final kotak = find.byType(Checkbox);
      await tester.pumpAndSettle();
      await Scrollable.ensureVisible(tester.element(kotak), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tapOnText(
        find.textRange.ofSubstring(AuthStrings.tautanKetentuan),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(besar).data, AuthStrings.ketentuanJudul);
      final bar = find.byType(BarAksiBawah);
      expect(
        find.descendant(of: bar, matching: find.byType(KacaBuram)),
        findsOneWidget,
      );
      final posisi = posisiR98(tester);
      posisi.jumpTo(posisi.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.text(AuthStrings.poinKetentuan.last.$2)).bottom,
        lessThanOrEqualTo(tester.getRect(bar).top),
      );
    });

    testWidgets('Onboarding: digeser → ilustrasi bergerak parallax dan teks '
        'memudar; dilepas → kembali utuh', (tester) async {
      await pasang(tester, const OnboardingScreen());
      await tester.pumpAndSettle();
      double pudar() => tester
          .widget<Opacity>(
            find
                .ancestor(
                  of: find.text(OnboardingStrings.judul1),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity;
      double geser() => tester
          .widget<FractionalTranslation>(
            // Hanya milik slide; transisi halaman juga memakai widget ini.
            find
                .descendant(
                  of: find.byType(PageView),
                  matching: find.byType(FractionalTranslation),
                )
                .first,
          )
          .translation
          .dx;
      expect(pudar(), 1);
      expect(geser(), 0);

      final jari = await tester.startGesture(
        tester.getCenter(find.byType(PageView)),
      );
      await jari.moveBy(const Offset(-30, 0));
      await jari.moveBy(const Offset(-70, 0));
      await tester.pump();
      expect(pudar(), inExclusiveRange(0, 1));
      expect(geser(), isNot(0));

      await jari.moveBy(const Offset(100, 0));
      await jari.up();
      await tester.pumpAndSettle();
      expect(pudar(), 1);
      expect(geser(), 0);
    });

    testWidgets('Splash → Onboarding: pudar (kedua layar tampil sesaat), bukan '
        'berpindah seketika', (tester) async {
      await pasang(tester, const SplashScreen());
      await tester.pump(AppMotion.splash);
      await tester.pump();
      await tester.pump(AppMotion.terbang ~/ 3);
      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(OnboardingScreen), findsOneWidget);
    });
  });

  group('Iterasi 9 (9-R9): odometer, kartu identitas, dialog kaca, Splash '
      'zoom, Masuk kaca, lencana baru', () {
    /// Menyalakan "Kurangi transparansi" di Pengaturan.
    Future<void> kurangiTransparansiR99(WidgetTester tester) async {
      tester
          .element(find.byType(Navigator).first)
          .read<PengaturanProvider>()
          .aturKurangiTransparansi(true);
      await tester.pumpAndSettle();
    }

    test('OdometerDigit.posisi: satuan bergulir terus, puluhan hanya ikut saat '
        'satuan melewati 9; desimal dihitung sebagai kolom', () {
      void sama(List<double> hasil, List<double> harapan) {
        expect(hasil, hasLength(harapan.length));
        for (var i = 0; i < hasil.length; i++) {
          expect(hasil[i], closeTo(harapan[i], 1e-6), reason: '$hasil');
        }
      }

      sama(OdometerDigit.posisi(3.4, panjang: 2), [0, 3.4]);
      sama(OdometerDigit.posisi(9.5, panjang: 2), [0.5, 9.5]);
      sama(OdometerDigit.posisi(19.25, panjang: 2), [1.25, 9.25]);
      sama(OdometerDigit.posisi(95.5, panjang: 2), [9, 5.5]);
      sama(OdometerDigit.posisi(40, panjang: 2), [4, 0]);
      // 25,5 → kolom 2, 5, dan 5 (di belakang koma).
      sama(OdometerDigit.posisi(25.5, panjang: 3, desimal: 1), [2, 5, 5]);
      // Nilai lama lebih panjang dari nilai akhir: kolomnya bertambah.
      expect(OdometerDigit.posisi(120, panjang: 2), hasLength(3));
    });

    testWidgets('odometer muat di ubin sempit pada huruf besar', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: Center(
              child: SizedBox(
                width: 72,
                child: UbinStat(label: 'Jam', nilai: AngkaBerjalan(1250)),
              ),
            ),
          ),
        ),
      );
      await tester.pump(AppMotion.angka ~/ 3);
      expect(find.byType(OdometerDigit), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('Profil: kartu identitas di atas avatar yang diburamkan, '
        'avatar & nama di tengah; akun tanpa foto → latar polos', (
      tester,
    ) async {
      final kartu = find.byType(PanelKacaGambar);
      await pasang(tester, const ProfilScreen());
      await tester.pumpAndSettle();
      final pengguna = authDari(tester).pengguna!;
      expect(tester.widget<PanelKacaGambar>(kartu).path, pengguna.avatar);
      expect(
        find.descendant(of: kartu, matching: find.byType(ImageFiltered)),
        findsOneWidget,
      );
      final avatar = tester.getRect(
        find.descendant(of: kartu, matching: find.byType(UserAvatar)),
      );
      final nama = tester.getRect(
        find.descendant(of: kartu, matching: find.text(pengguna.nama)),
      );
      final tengah = tester.getCenter(kartu).dx;
      expect(avatar.center.dx, closeTo(tengah, 1));
      expect(nama.center.dx, closeTo(tengah, 1));
      expect(nama.top, greaterThanOrEqualTo(avatar.bottom));

      // Akun kakak tingkat tidak punya foto.
      await tester.pumpWidget(const SizedBox.shrink());
      masukSebagaiKakakTingkat();
      await pasang(tester, const ProfilScreen());
      await tester.pumpAndSettle();
      expect(authDari(tester).pengguna!.avatar, isEmpty);
      expect(
        find.descendant(of: kartu, matching: find.byType(ImageFiltered)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('dialog berbahan permukaan besar tepat selebar kartunya, satu '
        'blur; Kurangi transparansi → solid', (tester) async {
      await pasang(tester, const ProfilScreen());
      await tester.pumpAndSettle();
      Color latarDialog() => tester
          .widget<Material>(
            find
                .descendant(
                  of: find.byType(Dialog),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color!;
      Future<void> buka() async {
        konfirmasiKeluarAkun(tester.element(find.byType(ProfilScreen)));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
      }

      final sebelum = find.byType(BackdropFilter).evaluate().length;
      await buka();
      expect(find.byType(BackdropFilter), findsNWidgets(sebelum + 1));
      // Latar & tepinya digambar kaca di belakangnya, bukan Material-nya.
      expect(latarDialog().a, 0);
      final kartuDialog = find
          .descendant(of: find.byType(Dialog), matching: find.byType(Material))
          .first;
      expect(
        tester.getRect(
          find.byWidgetPredicate(
            (w) => w is KacaBuram && w.varian == VarianKaca.lembar && w.cair,
          ),
        ),
        rectMoreOrLessEquals(tester.getRect(kartuDialog), epsilon: 0.01),
      );
      await tester.tap(find.text(ProfilStrings.batal));
      await tester.pumpAndSettle();

      await kurangiTransparansiR99(tester);
      await buka();
      expect(find.byType(BackdropFilter), findsNothing);
      expect(latarDialog().a, 1);
      expect(tester.takeException(), isNull);
    });

    // 9-R14: menggantikan logo yang membesar (9-R9); logonya kini terbang ke
    // maskot. Geraknya diuji di shell_test ("dari Splash ke Onboarding"),
    // suaranya di grup 9-R14 file ini (9-R25).
    testWidgets('Splash tanpa lapisan maskot: Onboarding memudar masuk tanpa '
        'membesar; mode Kurangi → langsung berpindah', (tester) async {
      await pasang(tester, const SplashScreen());
      await tester.pump(AppMotion.splash);
      await tester.pump();
      await tester.pump(AppMotion.terbang ~/ 2);
      final halaman = find.byType(OnboardingScreen);
      final pudar = tester.widget<FadeTransition>(
        find.ancestor(of: halaman, matching: find.byType(FadeTransition)).first,
      );
      expect(pudar.opacity.value, inExclusiveRange(0, 1));
      // Tidak ada yang menerima logonya, jadi ia tetap di Splash.
      expect(find.byKey(SplashScreen.kunciLogo), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(SplashScreen), findsNothing);
      expect(halaman, findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: const SplashScreen(),
          ),
          sudahMasuk: false,
        ),
      );
      // Keadaan akhirnya langsung tampil: maskot senang & ketiga temannya.
      expect(
        tester.widget<MaskotSirkel>(find.byType(MaskotSirkel)).raut,
        RautMaskot.senang,
      );
      expect(find.byType(CircleAvatar), findsNWidgets(3));
      await tester.pump(const Duration(milliseconds: 1400));
      expect(find.byType(OnboardingScreen), findsNothing);
      // Melewati 1,5 detik: Splash langsung digantikan, tanpa transisi.
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(OnboardingScreen), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('Masuk & Daftar: form di permukaan besar di atas ilustrasi '
        'yang diburamkan (360×800 & 1280×800)', (tester) async {
      for (final ukuran in const [Size(360, 800), Size(1280, 800)]) {
        for (final rute in const [AppRoutes.masuk, AppRoutes.daftar]) {
          final alasan = '$rute $ukuran';
          await tester.pumpWidget(const SizedBox.shrink());
          // 9-E15: latarnya LatarHalaman dari AppRoutes, jadi layarnya dibangun
          // lewat tabel route.
          await pasang(
            tester,
            Builder(builder: AppRoutes.routes[rute]!),
            ukuran: ukuran,
          );
          await tester.pumpAndSettle();
          // 9-R18: kartu kaca isi → bahan yang sama dengan sheet.
          final panel = find.ancestor(
            of: find.byType(Form),
            matching: find.byType(KacaBuram),
          );
          expect(panel, findsOneWidget, reason: alasan);
          final kaca = tester.widget<KacaBuram>(panel);
          expect(kaca.varian, VarianKaca.lembar, reason: alasan);
          expect(kaca.cair, isTrue, reason: alasan);
          expect(
            find.byType(TombolKaca),
            rute == AppRoutes.daftar ? findsOneWidget : findsNothing,
            reason: alasan,
          );
          expect(
            tester.widget<LatarBuram>(find.byType(LatarBuram)).path,
            AppAssets.onboarding1,
            reason: alasan,
          );
          expect(
            find.descendant(of: panel, matching: find.byType(BackdropFilter)),
            findsOneWidget,
            reason: alasan,
          );
          expect(tester.takeException(), isNull, reason: alasan);
        }
      }
    });

    testWidgets('Onboarding: pil indikator meluncur meleleh ke titik '
        'berikutnya; tombol Lanjut berupa kapsul kaca isi', (tester) async {
      await pasang(tester, const OnboardingScreen());
      await tester.pumpAndSettle();
      Rect pil() => tester.getRect(find.byKey(PilMeleleh.kunciPil));
      final awal = pil();
      expect(awal.width, closeTo(PageIndicator.lebarAktif, 0.01));
      final lanjut = find.widgetWithText(
        FilledButton,
        OnboardingStrings.lanjut,
      );
      // 9-E15: kapsulnya dari tema, tanpa pembungkus kaca sendiri.
      expect(
        find.ancestor(of: lanjut, matching: find.byType(KacaBuram)),
        findsNothing,
      );
      final bahan = tester.widget<Material>(
        find.descendant(of: lanjut, matching: find.byType(Material)).first,
      );
      expect(bahan.shape, isA<BentukKaca>());
      expect(bahan.color, tester.element(lanjut).kacaIsi.utama);

      await tester.tap(lanjut);
      var terlebar = 0.0;
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        terlebar = math.max(terlebar, pil().width);
      }
      await tester.pumpAndSettle();
      expect(terlebar, greaterThan(awal.width + 1));
      expect(pil().width, closeTo(PageIndicator.lebarAktif, 0.01));
      expect(pil().left, greaterThan(awal.left));
    });

    testWidgets('kartu Tur berbahan permukaan besar', (tester) async {
      await pasang(tester, const MainShell());
      await tester.pumpAndSettle();
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      mulaiTur(shell.context, shell: shell);
      await tester.pumpAndSettle();
      final kaca = find.ancestor(
        of: find.text(TurStrings.sambutanJudul),
        matching: find.byType(KacaBuram),
      );
      expect(kaca, findsOneWidget);
      expect(tester.widget<KacaBuram>(kaca).varian, VarianKaca.lembar);
      expect(tester.widget<KacaBuram>(kaca).cair, isTrue);
      await tester.tap(find.text(TurStrings.lewati));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('lencana baru dirayakan sekali saat pertama terlihat di '
        'Profil, bukan saat tab lain tampil', (tester) async {
      final didapat = progresLencanaSaatIni().firstWhere((p) => p.didapat);
      final perayaan = find.byWidgetPredicate(
        (w) => w is PerayaanLencana && w.id == didapat.id,
      );
      final konfeti = find.descendant(
        of: perayaan,
        matching: find.byType(Konfeti),
      );
      await pasang(tester, const MainShell());
      await tester.pumpAndSettle();
      DummyData.tandaiLencanaBaru(didapat.id);
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      // Tab lain: perayaan menunggu.
      shell.pindahTab(MainShell.tabMateri);
      await tester.pumpAndSettle();

      shell.pindahTab(MainShell.tabProfil);
      await tester.pump();
      await tester.pump(AppMotion.lencanaBaru ~/ 4);
      expect(konfeti, findsOneWidget);
      await tester.pumpAndSettle();
      expect(konfeti, findsNothing);
      expect(DummyData.ambilLencanaBaru(didapat.id), isFalse);

      // Kunjungan berikutnya tidak mengulangnya.
      shell.pindahTab(MainShell.tabBeranda);
      await tester.pumpAndSettle();
      shell.pindahTab(MainShell.tabProfil);
      await tester.pump();
      await tester.pump(AppMotion.lencanaBaru ~/ 4);
      expect(konfeti, findsNothing);
      await tester.pumpAndSettle();
    });

    test('periksaLencanaBaru menandai lencana untuk dirayakan tepat sekali; '
        'pencatatan awal yang diam tidak menandai apa pun', () {
      periksaLencanaBaru();
      for (final id in IdLencana.semua) {
        expect(DummyData.ambilLencanaBaru(id), isFalse, reason: id);
      }
      for (final id in ['m1', 'm2', 'm3']) {
        if (!DummyData.materiTersimpan.any((m) => m.id == id)) {
          DummyData.toggleSimpanMateri(id);
        }
      }
      final baru = periksaLencanaBaru(notifikasi: NotifikasiProvider());
      expect(baru.map((p) => p.id), contains(IdLencana.kolektorMateri));
      expect(DummyData.ambilLencanaBaru(IdLencana.kolektorMateri), isTrue);
      expect(DummyData.ambilLencanaBaru(IdLencana.kolektorMateri), isFalse);
    });

    testWidgets('render Kurangi transparansi: Masuk, Daftar, Onboarding, '
        'Profil (4 ukuran × 2 tema)', (tester) async {
      for (final layar in const <Widget>[
        MasukScreen(),
        DaftarScreen(),
        OnboardingScreen(),
        ProfilScreen(),
      ]) {
        await _ujiRender(
          tester,
          () => layar,
          label: 'Kurangi transparansi · $layar',
          siapkan: (tester) async {
            await kurangiTransparansiR99(tester);
            expect(find.byType(BackdropFilter), findsNothing);
            expect(find.byType(ImageFiltered), findsNothing);
          },
        );
      }
    });
  });

  group('Iterasi 9 (9-R10): tombol proses, dialog membal, kolom, lencana, '
      'onboarding', () {
    /// Seberapa jauh tombol utama menyusut (0 = penuh, 1 = lingkaran).
    double susutR10(WidgetTester tester, String label) {
      final tombol = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, label),
      );
      return (tombol.style!.shape!.resolve(const <WidgetState>{})!
              as BentukProses)
          .susut;
    }

    testWidgets(
      'Masuk: isian salah tidak mengubah bentuk tombol; sandi salah → '
      'menyusut lalu melebar lagi tanpa centang; berhasil → centang',
      (tester) async {
        await pasang(tester, const MasukScreen());
        await tester.pumpAndSettle();
        final tombol = find.widgetWithText(FilledButton, AuthStrings.masuk);
        Future<void> tekan() async {
          await Scrollable.ensureVisible(
            tester.element(tombol),
            alignment: 0.5,
          );
          await tester.pumpAndSettle();
          await tester.tap(tombol);
          await tester.pump();
        }

        await tekan();
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(susutR10(tester, AuthStrings.masuk), 0);
        }

        Future<void> isi(String label, String teks) => tester.enterText(
          find.descendant(
            of: find.widgetWithText(AppTextField, label),
            matching: find.byType(EditableText),
          ),
          teks,
        );
        await isi(AuthStrings.labelEmail, AkunData.nadia.email);
        await isi(AuthStrings.labelSandi, 'bukanSandinya1');
        await tekan();
        await tester.pump(const Duration(milliseconds: 500));
        expect(susutR10(tester, AuthStrings.masuk), closeTo(1, 0.05));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(find.text(AuthStrings.sandiSalah), findsOneWidget);
        expect(susutR10(tester, AuthStrings.masuk), 0);
        expect(find.byType(CentangTergambar), findsNothing);

        await isi(AuthStrings.labelSandi, DummyData.kataSandiContoh);
        await tekan();
        var centang = false;
        for (var i = 0; i < 120 && !centang; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          centang = find.byType(CentangTergambar).evaluate().isNotEmpty;
        }
        expect(centang, isTrue);
        await tester.pumpAndSettle();
        expect(find.text(_tandaBeranda), findsOneWidget);
      },
    );

    testWidgets(
      'dialog masuk dengan satu pantulan (puncak ±1,02) lalu tepat 1; '
      'dialog lugas tanpa pantulan',
      (tester) async {
        for (final lugas in const [false, true]) {
          await pasang(tester, const Scaffold(body: Text('asal')));
          tampilkanDialog<void>(
            tester.element(find.text('asal')),
            lugas: lugas,
            builder: (context) => AlertDialog(
              scrollable: true,
              title: const Text('Judul'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Tutup'),
                ),
              ],
            ),
          );
          await tester.pump();
          double skala() => tester
              .widget<ScaleTransition>(
                find
                    .ancestor(
                      of: find.byType(AlertDialog),
                      matching: find.byType(ScaleTransition),
                    )
                    .first,
              )
              .scale
              .value;
          var puncak = 0.0;
          for (var i = 0; i < 30; i++) {
            await tester.pump(const Duration(milliseconds: 16));
            if (skala() > puncak) puncak = skala();
          }
          expect(
            puncak,
            lugas
                ? lessThanOrEqualTo(1.000001)
                : inInclusiveRange(1.012, 1.028),
          );
          await tester.pumpAndSettle();
          expect(skala(), 1);
          await tester.tap(find.text('Tutup'));
          await tester.pumpAndSettle();
          expect(find.byType(AlertDialog), findsNothing);
        }
      },
    );

    testWidgets('AppTextField: fokus membuat ikon awalan membal, tinggi kolom '
        'tidak berubah', (tester) async {
      await pasang(
        tester,
        const Scaffold(
          body: Column(
            children: [AppTextField(label: 'Email', icon: Icons.mail_outline)],
          ),
        ),
      );
      final kolom = find.byType(AppTextField);
      double ikon() => tester.getRect(find.byIcon(Icons.mail_outline)).width;
      final tinggi = tester.getSize(kolom).height;
      final lebarIkon = ikon();
      var ikonTerbesar = lebarIkon;
      await tester.tap(kolom);
      await tester.pump();
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.getSize(kolom).height, tinggi);
        if (ikon() > ikonTerbesar) ikonTerbesar = ikon();
      }
      expect(ikonTerbesar, greaterThan(lebarIkon + 0.2));
      await tester.pumpAndSettle();
      expect(ikon(), closeTo(lebarIkon, 0.001));
      expect(tester.getSize(kolom).height, tinggi);
    });

    testWidgets(
      'lencana belum didapat bergoyang kecil saat diketuk dan aksinya '
      'langsung berjalan; yang sudah didapat tidak bergoyang',
      (tester) async {
        final semua = progresLencanaSaatIni();
        for (final progres in [
          semua.firstWhere((p) => !p.didapat),
          semua.firstWhere((p) => p.didapat),
        ]) {
          var diketuk = 0;
          await pasang(
            tester,
            Scaffold(
              body: Center(
                child: SizedBox(
                  width: LencanaItem.lebarSel,
                  child: LencanaItem(
                    key: ValueKey(progres.id),
                    progres: progres,
                    latar: Colors.transparent,
                    warnaIkon: Colors.transparent,
                    onTap: () => diketuk++,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final kotak = find.byType(KotakLencana);
          final diam = tester.getCenter(kotak).dx;
          await tester.tap(find.byType(LencanaItem));
          expect(diketuk, 1);
          await tester.pump();
          var geser = 0.0;
          for (var i = 0; i < 30; i++) {
            await tester.pump(const Duration(milliseconds: 10));
            final jarak = (tester.getCenter(kotak).dx - diam).abs();
            if (jarak > geser) geser = jarak;
          }
          expect(geser, progres.didapat ? lessThan(0.01) : greaterThan(1));
          await tester.pumpAndSettle();
          expect(tester.getCenter(kotak).dx, closeTo(diam, 0.001));
        }
      },
    );

    testWidgets('onboarding: ilustrasi mengapung (GerakDiam) dan slide tetap '
        'bisa digeser', (tester) async {
      nyalakanGerakDiam();
      await pasang(tester, const OnboardingScreen());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(
        tester.state<GerakDiamState>(find.byType(GerakDiam).first).berjalan,
        isTrue,
      );
      double halaman() =>
          tester.widget<PageView>(find.byType(PageView)).controller!.page!;
      expect(halaman(), 0);
      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(halaman(), closeTo(1, 0.001));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('penjaga: semua tombol aktif di Masuk, Daftar, Profil, '
        'Pengajuan mentor, dan Simpanan membal', (tester) async {
      for (final (label, layar) in const <(String, Widget)>[
        ('Onboarding', OnboardingScreen()),
        ('Masuk', MasukScreen()),
        ('Daftar', DaftarScreen()),
        ('Profil', ProfilScreen()),
        ('Pengajuan mentor', PengajuanMentorScreen()),
        ('Simpanan', SimpananScreen()),
      ]) {
        DummyData.resetUntukTes();
        masukSebagaiKakakTingkat();
        await tester.pumpWidget(const SizedBox.shrink());
        await pasang(tester, layar);
        await tester.pumpAndSettle();
        periksaTombolMembal(label);
      }
    });
  });

  group('Iterasi 9 (9-R12): info singkat dari Profil & selama tur', () {
    final infoR12 = find.byKey(KapsulInfo.kunciKaca);

    List<InfoSingkat> lencanaR12({
      int sirkel = 0,
      int jam = 0,
      int materi = 0,
      int simpanan = 0,
      StatusMentor status = StatusMentor.peserta,
    }) => infoLencana(
      hitungProgresLencana(
        sirkelDiikuti: sirkel,
        jamBelajar: jam,
        materiTersimpan: materi,
        sirkelTersimpan: simpanan,
        mentor: status == StatusMentor.mentor,
      ),
      status,
    );

    Rect tabR12(WidgetTester tester) =>
        tester.getRect(find.byType(NavigationBar));

    test('lencana hampir didapat: Nadia 3/4 Anggota Aktif tampil; nilai 0 dan '
        'sisa lebih dari 2 tidak; Mentor Sebaya tidak pernah', () {
      final nadia = infoLencana(
        progresLencanaSaatIni(),
        StatusMentor.peserta,
      ).firstWhere((i) => i.id == IdLencana.anggotaAktif);
      expect(nadia.judul, ProfilStrings.lencanaAnggotaAktif);
      expect(nadia.keterangan, ProfilStrings.sisaMenujuLencana(1));
      expect(nadia.nilai, 0.75);

      expect(lencanaR12(), isEmpty);
      // 1/4 Anggota Aktif: masih sisa 3.
      expect(lencanaR12(sirkel: 1), isEmpty);
      expect(lencanaR12(sirkel: 2).single.id, IdLencana.anggotaAktif);
      expect(lencanaR12(jam: targetRajinHadir - 3), isEmpty);
      expect(
        lencanaR12(jam: targetRajinHadir - 2).single.id,
        IdLencana.rajinHadir,
      );
      for (final status in StatusMentor.values) {
        final id = lencanaR12(
          sirkel: 3,
          jam: 19,
          materi: 2,
          simpanan: 1,
          status: status,
        ).map((i) => i.id);
        expect(id, isNot(contains(IdLencana.mentorSebaya)), reason: '$status');
        expect(id, contains(IdLencana.kolektorMateri), reason: '$status');
      }
    });

    test('lencana yang aksinya membuka tab aktif dilewati, diganti lencana '
        'berikutnya; tidak ada di Beranda & Profil', () {
      final lencana = lencanaR12(sirkel: 3, materi: 1);
      InfoSingkat? di(int tab) => pilihInfoSingkat(
        tab: tab,
        sekarang: DateTime.now(),
        jadwal: const [],
        cariSirkel: (_) => null,
        lencana: lencana,
      );
      expect(di(MainShell.tabJelajah)?.id, IdLencana.kolektorMateri);
      expect(di(MainShell.tabMateri)?.id, IdLencana.anggotaAktif);
      expect(di(MainShell.tabBeranda), isNull);
      expect(di(MainShell.tabProfil), isNull);
      // Tab tujuan setiap aksi sama dengan yang dibuka jalankanAksiLencana.
      expect(tabAksiLencana(IdLencana.penjelajah), MainShell.tabJelajah);
      expect(tabAksiLencana(IdLencana.rajinHadir), isNull);
    });

    test('pengajuan mentor: cincin = waktu tinjauan yang sudah lewat; tanpa '
        'pengajuan → tidak ada', () {
      const lama = DummyData.lamaPeninjauanMentor;
      expect(infoPengajuanMentor(null), isNull);
      expect(infoPengajuanMentor(lama)?.nilai, 0);
      expect(infoPengajuanMentor(lama ~/ 2)?.nilai, closeTo(0.5, 0.001));
      expect(infoPengajuanMentor(Duration.zero)?.nilai, 1);
      expect(infoPengajuanMentor(-lama)?.nilai, 1);
      final info = infoPengajuanMentor(lama)!;
      expect(info.judul, ProfilStrings.pengajuanMentor);
      expect(info.keterangan, ProfilStrings.peranMenunggu);
    });

    testWidgets('selama tur tidak ada info singkat, tab & sorotannya tetap di '
        'tempatnya; kembali setelah tur ditutup dengan cara apa pun', (
      tester,
    ) async {
      await pasang(tester, const MainShell());
      await tester.pumpAndSettle();
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      final tab = tabR12(tester);
      shell.pindahTab(MainShell.tabJelajah);
      await tester.pumpAndSettle();
      expect(infoR12, findsOneWidget);
      expect(tabR12(tester), tab);

      for (final caraTutup in <Future<void> Function()>[
        () => tester.tap(find.text(TurStrings.lewati)),
        () => tester.binding.handlePopRoute(),
      ]) {
        shell.pindahTab(MainShell.tabJelajah);
        await tester.pumpAndSettle();
        // Tidak di-await: Future selesai saat tur ditutup.
        mulaiTur(shell.context, shell: shell);
        await tester.pump();
        await tester.pump();
        expect(infoR12, findsNothing);
        await tester.pumpAndSettle();

        // Juga di tab lain selama tur (langkah 3 ada di Jelajah).
        shell.pindahTab(MainShell.tabJelajah);
        await tester.pumpAndSettle();
        expect(infoR12, findsNothing);
        expect(tabR12(tester), tab);

        await caraTutup();
        await tester.pumpAndSettle();
        expect(find.text(TurStrings.sambutanJudul), findsNothing);
        shell.pindahTab(MainShell.tabJelajah);
        await tester.pumpAndSettle();
        expect(infoR12, findsOneWidget);
      }

      // Langkah tab: sorotan tetap tepat di tab-nya.
      mulaiTur(shell.context, shell: shell);
      await tester.pumpAndSettle();
      await tester.tap(find.text(TurStrings.mulaiTur));
      await tester.pumpAndSettle();
      for (var ke = 1; ke <= 4; ke++) {
        await majuLangkahTur(tester, ke);
      }
      expect(indikatorTur(5), findsOneWidget);
      expect(
        lubangSorotanTur(tester)!
            .contains(tester.getCenter(find.byKey(TurKunci.navMateri))),
        isTrue,
      );
      expect(infoR12, findsNothing);
    });

    testWidgets('akun baru: info singkat baru tampil setelah turnya selesai', (
      tester,
    ) async {
      await pasang(tester, const MainShell(initialIndex: MainShell.tabJelajah));
      await tester.pumpAndSettle();
      final auth = authDari(tester);
      final daftar = auth.daftar(
        nama: 'Uji Info',
        nim: '241100125',
        email: 'uji.info@kampus.ac.id',
        kataSandi: 'rahasia1',
      );
      await tester.pump(auth.jedaProses);
      expect(await daftar, HasilDaftar.berhasil);
      final materi = DummyData.semuaMateri.firstWhere(
        (m) => m.jumlahBagian >= 3,
      );
      Provider.of<MateriProvider>(
        tester.element(find.byType(Navigator).first),
        listen: false,
      ).catatBagian(materi.id, 1);
      await tester.pumpAndSettle();
      expect(auth.akunBaru, isTrue);
      expect(infoR12, findsNothing);

      auth.selesaiTur();
      await tester.pumpAndSettle();
      expect(infoR12, findsOneWidget);
      expect(
        find.descendant(of: infoR12, matching: find.text(materi.judul)),
        findsOneWidget,
      );
    });
  });

  group('Iterasi 9 (9-R13 & 9-R14): Onboarding rata kiri, cerita Splash, '
      'maskot', () {
    /// Splash yang baru dipasang; jam ceritanya mulai pada frame ini.
    Future<void> pasangSplashR14(WidgetTester tester) async {
      await pasang(tester, const SplashScreen());
      await tester.pump();
    }

    PelukisMaskot pelukisR14(WidgetTester tester) =>
        tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byType(MaskotSirkel),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as PelukisMaskot;

    Future<void> pasangMaskotR14(
      WidgetTester tester, {
      RautMaskot raut = RautMaskot.diam,
      double ukuran = 44,
      bool hidup = false,
      bool kurangi = false,
      bool pembacaLayar = false,
    }) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(800, 600),
            disableAnimations: kurangi,
            accessibleNavigation: pembacaLayar,
          ),
          child: Scaffold(
            body: Center(
              child: SizedBox.square(
                dimension: ukuran,
                child: MaskotSirkel(raut: raut, hidup: hidup),
              ),
            ),
          ),
        ),
      ),
    );

    testWidgets('Onboarding potret: ilustrasi, judul, deskripsi, dan titik '
        'indikator sejajar di pagePadding; tombol selebar layar', (
      tester,
    ) async {
      await pasang(tester, const OnboardingScreen());
      await tester.pumpAndSettle();
      for (final (judul, deskripsi) in const [
        (OnboardingStrings.judul1, OnboardingStrings.deskripsi1),
        (OnboardingStrings.judul2, OnboardingStrings.deskripsi2),
        (OnboardingStrings.judul3, OnboardingStrings.deskripsi3),
      ]) {
        for (final (nama, bagian) in [
          ('ilustrasi', find.byType(BingkaiIlustrasi)),
          (judul, find.text(judul)),
          (deskripsi, find.text(deskripsi)),
        ]) {
          expect(
            tester.getRect(bagian).left,
            closeTo(AppSizes.pagePadding, 0.01),
            reason: '$judul: $nama',
          );
        }
        // 9-R18: titiknya di dalam kapsul kaca; yang sejajar tepi kapsulnya.
        expect(
          tester
              .getRect(
                find.ancestor(
                  of: find.byType(PageIndicator),
                  matching: find.byType(WadahKaca),
                ),
              )
              .left,
          closeTo(AppSizes.pagePadding, 0.01),
        );
        final tombol = tester.getRect(find.byType(FilledButton));
        expect(tombol.left, closeTo(AppSizes.pagePadding, 0.01));
        expect(tombol.right, closeTo(360 - AppSizes.pagePadding, 0.01));
        if (judul != OnboardingStrings.judul3) {
          await tester.tap(find.text(OnboardingStrings.lanjut));
          await tester.pumpAndSettle();
        }
      }
    });

    testWidgets('cerita Splash: logo → maskot → tiga teman duduk di celah '
        'cincin; yang ketiga dilirik, lalu maskotnya senang', (tester) async {
      await pasangSplashR14(tester);
      expect(find.byType(LogoSirkel), findsOneWidget);
      expect(find.byType(MaskotSirkel), findsNothing);
      expect(find.byType(CircleAvatar), findsNothing);

      await tester.pump(const Duration(milliseconds: 1200));
      expect(find.byType(LogoSirkel), findsNothing);
      expect(pelukisR14(tester).wujud, inExclusiveRange(0, 1));

      await tester.pump(const Duration(milliseconds: 400));
      expect(pelukisR14(tester).wujud, 1);
      expect(find.byType(CircleAvatar), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 700));
      expect(find.byType(CircleAvatar), findsNWidgets(3));
      final menoleh = tester.widget<MaskotSirkel>(find.byType(MaskotSirkel));
      expect(menoleh.raut, RautMaskot.diam);
      expect(menoleh.lirik, const Offset(0, -1));

      await tester.pump(const Duration(milliseconds: 500));
      expect(
        tester.widget<MaskotSirkel>(find.byType(MaskotSirkel)).raut,
        RautMaskot.senang,
      );
      // Ketiganya tepat di tengah celah cincin (150°, 30°, dan atas).
      final pusat = tester.getCenter(find.byKey(SplashScreen.kunciLogo));
      final sudut = [
        for (var i = 0; i < 3; i++)
          (tester.getCenter(find.byType(CircleAvatar).at(i)) - pusat)
                  .direction *
              180 /
              math.pi,
      ];
      expect(sudut[0], closeTo(150, 1));
      expect(sudut[1], closeTo(30, 1));
      expect(sudut[2], closeTo(-90, 1));
      expect(SplashScreen.opasitasPojok, lessThanOrEqualTo(0.08));
      expect(find.byType(OnboardingScreen), findsNothing);

      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingScreen), findsOneWidget);
    });

    testWidgets('Splash dilewati dengan satu ketukan di mana saja; ketukan '
        'beruntun tidak berpindah dua kali', (tester) async {
      await pasangSplashR14(tester);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tapAt(const Offset(20, 780));
      await tester.tapAt(const Offset(180, 200));
      await tester.pumpAndSettle();
      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(OnboardingScreen), findsOneWidget);
      // Timer Splash ikut dibatalkan.
      await tester.pump(AppMotion.splash);
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    // ---- 9-R25: pembuka bersuara, lewat perekam panggilan (9-J22) ----

    const satuFrame = Duration(milliseconds: 16);

    /// Splash di bawah BannerKabar seperti SirkelApp, jadi logonya terbang ke
    /// rumah maskot di Onboarding. Ceritanya mulai pada frame ini.
    Future<void> pasangSplashR25(
      WidgetTester tester, {
      bool animasiMati = false,
    }) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      _aturLayarUji(tester, const Size(360, 800));
      addTearDown(tester.view.reset);
      final kunci = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        pasangDenganProvider(
          sudahMasuk: false,
          MaterialApp(
            navigatorKey: kunci,
            theme: AppTheme.light(),
            routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(disableAnimations: animasiMati),
              child: BannerKabar(navigatorKey: kunci, child: child!),
            ),
            home: const SplashScreen(),
          ),
        ),
      );
      await tester.pump();
    }

    Future<void> bongkarR25(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    test(
      '9-R25: KurvaMembal.sampai = saat pertama kali mencapai tujuannya',
      () {
        for (final lonjakan in const [0.03, 0.05, 0.1]) {
          final kurva = KurvaMembal(lonjakan);
          final sampai = kurva.sampai;
          expect(sampai, inExclusiveRange(0, 1), reason: '$lonjakan');
          expect(
            kurva.transform(sampai),
            closeTo(1, 1e-9),
            reason: '$lonjakan',
          );
          for (var t = 0.01; t < sampai - 0.005; t += 0.01) {
            expect(kurva.transform(t), lessThan(1), reason: '$lonjakan, $t');
          }
          expect(kurva.transform(sampai + 0.02), greaterThan(1));
        }
      },
    );

    testWidgets(
      '9-R25: tiap langkah cerita berbunyi tepat sekali, urut, paling '
      'lambat satu frame setelah geraknya; lalu terbang & mendarat',
      (tester) async {
        /// Saat (ms) avatar yang berangkat pada [awal] pertama kali sampai.
        double mendarat(int awal, int lama) =>
            awal + lama * const KurvaMembal(0.03).sampai;
        final harapan = [
          ('pembuka_ruas1', 0.0),
          ('pembuka_ruas2', 150.0),
          ('pembuka_ruas3', 300.0),
          ('pembuka_maskot', 950.0),
          ('pembuka_teman1', mendarat(1400, 420)),
          ('pembuka_teman2', mendarat(1700, 420)),
          ('pembuka_teman3', mendarat(2100, 500)),
          ('pembuka_lengkap', 2600.0),
          ('pembuka_terbang', AppMotion.splash.inMilliseconds.toDouble()),
          (
            'muncul',
            (AppMotion.splash + AppMotion.terbang).inMilliseconds.toDouble(),
          ),
        ];
        expect(LogoSirkel.mulaiRuas, [0, 150, 300]);

        final suara = nyalakanSuara(tester);
        await pasangSplashR25(tester);
        final mulai = tester.binding.clock.now();
        final akhir = AppMotion.splash + AppMotion.terbang + satuFrame * 10;
        for (var t = Duration.zero; t < akhir; t += satuFrame) {
          await tester.pump(satuFrame);
        }
        expect(
          [for (final (nama, _) in suara) nama],
          [for (final (nama, _) in harapan) nama],
        );
        for (final (i, (nama, saat)) in harapan.indexed) {
          final berbunyi = suara[i].$2.difference(mulai).inMicroseconds / 1000;
          // Terbangnya sendiri baru mulai pada frame berikutnya.
          final batas = nama == 'muncul' ? 3 : 1;
          expect(
            berbunyi - saat,
            inInclusiveRange(-1, satuFrame.inMilliseconds * batas + 1),
            reason: nama,
          );
        }
        await tester.pumpAndSettle();
        expect(find.byType(OnboardingScreen), findsOneWidget);
        await tester.pump(AppMotion.splash);
        expect(suara, hasLength(harapan.length));
        await bongkarR25(tester);
      },
    );

    testWidgets('9-R25: frame yang terlambat tidak menghilangkan atau '
        'mengulang suara', (tester) async {
      final suara = nyalakanSuara(tester);
      await pasangSplashR25(tester);
      expect(ambilSuara(suara), ['pembuka_ruas1']);
      await tester.pump(const Duration(milliseconds: 1000));
      expect(ambilSuara(suara), [
        'pembuka_ruas2',
        'pembuka_ruas3',
        'pembuka_maskot',
      ]);
      await tester.pump(const Duration(milliseconds: 1));
      expect(suara, isEmpty);
      await bongkarR25(tester);
    });

    testWidgets('9-R25: layar diketuk → sisanya tidak diputar, hanya terbang & '
        'mendarat', (tester) async {
      final suara = nyalakanSuara(tester);
      await pasangSplashR25(tester);
      await tester.pump(const Duration(milliseconds: 400));
      expect(ambilSuara(suara), [
        'pembuka_ruas1',
        'pembuka_ruas2',
        'pembuka_ruas3',
      ]);
      await tester.tapAt(const Offset(20, 700));
      await tester.tapAt(const Offset(180, 200));
      await tester.pumpAndSettle();
      await tester.pump(AppMotion.splash);
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(ambilSuara(suara), ['pembuka_terbang', 'muncul']);
      await bongkarR25(tester);
    });

    testWidgets('9-R25: mode Kurangi → hanya "lengkap" sekali; sakelar mati '
        'atau pembaca layar → diam', (tester) async {
      final suara = nyalakanSuara(tester);
      Future<List<String>> sampaiOnboarding({bool animasiMati = false}) async {
        await pasangSplashR25(tester, animasiMati: animasiMati);
        await tester.pump(AppMotion.splash);
        await tester.pumpAndSettle();
        expect(find.byType(OnboardingScreen), findsOneWidget);
        return ambilSuara(suara);
      }

      expect(await sampaiOnboarding(animasiMati: true), ['pembuka_lengkap']);

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(accessibleNavigation: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      expect(await sampaiOnboarding(), isEmpty);
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();

      // Provider yang baru menyalakannya lagi, jadi dimatikan setelahnya.
      await pasangSplashR25(tester);
      suara.clear();
      Suara.nyala = false;
      await tester.pump(AppMotion.splash);
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(suara, isEmpty);
      await bongkarR25(tester);
    });

    test('BentukRaut: berpindah halus di antara dua raut; lirikan ≤ 3% '
        'diameter', () {
      final diam = BentukRaut.untuk(RautMaskot.diam);
      final senang = BentukRaut.untuk(RautMaskot.senang);
      expect(BentukRaut.antara(diam, senang, 0), diam);
      expect(BentukRaut.antara(diam, senang, 1), senang);
      final tengah = BentukRaut.antara(diam, senang, 0.5);
      expect(tengah.senyum, inExclusiveRange(diam.senyum, senang.senyum));
      expect(tengah.lengkung, 0.5);
      expect(BentukRaut.untuk(RautMaskot.tidur).pejam, 1);
      expect(PelukisMaskot.rasioLirik, lessThanOrEqualTo(0.03));
      expect(PelukisMaskot.rasioTebal, lessThan(PelukisLogoSirkel.rasioTebal));
    });

    testWidgets('setiap raut tergambar di 40, 44, dan 120 px; senang memutar '
        'cincin sekali lalu diam', (tester) async {
      for (final ukuran in const [40.0, 44.0, 120.0]) {
        for (final raut in RautMaskot.values) {
          await pasangMaskotR14(tester, raut: raut, ukuran: ukuran);
          await tester.pumpAndSettle();
          expect(
            tester.getSize(find.byType(MaskotSirkel)),
            Size.square(ukuran),
          );
          expect(tester.takeException(), isNull, reason: '$raut, $ukuran');
        }
      }
      await pasangMaskotR14(tester);
      await tester.pumpAndSettle();
      expect(pelukisR14(tester).putar, 0);
      await pasangMaskotR14(tester, raut: RautMaskot.senang);
      await tester.pump();
      await tester.pump(AppMotion.sukses ~/ 4);
      expect(pelukisR14(tester).putar, greaterThan(0));
      await tester.pumpAndSettle();
      expect(pelukisR14(tester).putar, 0);
      expect(pelukisR14(tester).raut, BentukRaut.untuk(RautMaskot.senang));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('hidup saat diam: berkedip sekali-sekali, tidur setelah 12 '
        'detik tanpa frame, dan bangun saat disentuh', (tester) async {
      // 9-R21: batas gerak diam lainnya tidak ikut berubah.
      expect(AppMotion.tidurMaskot, const Duration(seconds: 12));
      expect(AppMotion.batasDiam, const Duration(seconds: 20));
      nyalakanGerakDiam();
      await pasangMaskotR14(tester, hidup: true);
      await tester.pumpAndSettle();
      final keadaan = tester.state<MaskotSirkelState>(
        find.byType(MaskotSirkel),
      );
      expect(keadaan.rautKini, RautMaskot.diam);

      await tester.pump(AppMotion.jedaKedip.first);
      await tester.pump(AppMotion.kedip ~/ 2);
      expect(pelukisR14(tester).kedip, greaterThan(0.5));
      // 9-R16: berkedip tidak menggeser wajahnya.
      expect(pelukisR14(tester).raut, BentukRaut.untuk(RautMaskot.diam));
      await tester.pumpAndSettle();
      expect(pelukisR14(tester).kedip, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);

      await tester.pump(AppMotion.tidurMaskot);
      expect(keadaan.rautKini, RautMaskot.tidur);
      await tester.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(seconds: 10));
        expect(tester.binding.hasScheduledFrame, isFalse, reason: '$i');
      }

      await tester.tapAt(const Offset(700, 300));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(keadaan.rautKini, RautMaskot.diam);
      // Melirik ke arah sentuhannya.
      expect(pelukisR14(tester).lirik.dx, closeTo(1, 0.01));
      // Tepat 12 detik sejak sentuhan terakhir.
      await tester.pump(const Duration(milliseconds: 10900));
      expect(keadaan.rautKini, RautMaskot.diam);
      await tester.pump(const Duration(milliseconds: 200));
      expect(keadaan.rautKini, RautMaskot.tidur);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('tidak hidup saat test, mode Kurangi, atau pembaca layar: '
        'tanpa kedip dan tanpa tidur', (tester) async {
      Future<void> periksa(String alasan) async {
        await tester.pumpAndSettle();
        await tester.pump(AppMotion.batasDiam * 2);
        expect(
          tester.state<MaskotSirkelState>(find.byType(MaskotSirkel)).rautKini,
          RautMaskot.diam,
          reason: alasan,
        );
        expect(tester.hasRunningAnimations, isFalse, reason: alasan);
      }

      expect(GerakDiam.diizinkan, isFalse);
      await pasangMaskotR14(tester, hidup: true);
      await periksa('test');
      nyalakanGerakDiam();
      await tester.pumpWidget(const SizedBox.shrink());
      await pasangMaskotR14(tester, hidup: true, kurangi: true);
      await periksa('Kurangi');
      await tester.pumpWidget(const SizedBox.shrink());
      await pasangMaskotR14(tester, hidup: true, pembacaLayar: true);
      await periksa('pembaca layar');
    });
  });

  group('Iterasi 9 (9-R16): wajah di tengah, raut & tanda kecil', () {
    const hijau = Color(0xFF00FF00);
    const biru = Color(0xFF0000FF);
    const putih = Color(0xFFFFFFFF);

    /// Kotak pembatas piksel yang memenuhi [cocok] pada hasil [lukis] di kanvas
    /// persegi bersisi [sisi].
    Future<Rect?> kotakPikselR16(
      WidgetTester tester,
      int sisi,
      void Function(Canvas canvas) lukis,
      bool Function(int r, int g, int b, int a) cocok,
    ) => tester.runAsync<Rect?>(() async {
      final perekam = ui.PictureRecorder();
      lukis(Canvas(perekam));
      final rekaman = perekam.endRecording();
      final gambar = await rekaman.toImage(sisi, sisi);
      final data = (await gambar.toByteData())!.buffer.asUint8List();
      gambar.dispose();
      rekaman.dispose();
      var kotak = Rect.zero;
      var ada = false;
      for (var y = 0; y < sisi; y++) {
        for (var x = 0; x < sisi; x++) {
          final i = (y * sisi + x) * 4;
          if (!cocok(data[i], data[i + 1], data[i + 2], data[i + 3])) continue;
          final titik = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
          kotak = ada ? kotak.expandToInclude(titik) : titik;
          ada = true;
        }
      }
      return ada ? kotak : null;
    });

    Future<void> pasangR16(
      WidgetTester tester,
      Widget maskot, {
      bool kurangi = false,
    }) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: kurangi),
          child: Center(child: SizedBox.square(dimension: 44, child: maskot)),
        ),
      ),
    );

    CustomPaint lukisanR16(WidgetTester tester) => tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(MaskotSirkel),
        matching: find.byType(CustomPaint),
      ),
    );

    test('kotak mata + mulut berpusat di pusat cincin (≤ 1% diameter) dan '
        'seluruhnya di dalam cincin, untuk setiap raut & peralihannya', () {
      const dalam = 0.5 - PelukisMaskot.rasioTebal;
      for (final a in RautMaskot.values) {
        for (final b in RautMaskot.values) {
          for (final t in const [0.0, 0.3, 0.7, 1.0]) {
            final kotak = SusunanWajah.dari(
              BentukRaut.antara(BentukRaut.untuk(a), BentukRaut.untuk(b), t),
            ).kotak;
            final alasan = '$a → $b, $t';
            expect(kotak.center.distance, lessThan(0.01), reason: alasan);
            expect(kotak.topLeft.distance, lessThan(dalam), reason: alasan);
            expect(kotak.bottomRight.distance, lessThan(dalam), reason: alasan);
          }
        }
      }
    });

    testWidgets('piksel wajah yang tergambar juga berpusat di sana', (
      tester,
    ) async {
      const sisi = 400;
      for (final raut in RautMaskot.values) {
        // Tangan & alis bukan bagian dari kotak mata + mulut.
        if (const {
          RautMaskot.tutupMata,
          RautMaskot.mengintip,
          RautMaskot.cemas,
        }.contains(raut)) {
          continue;
        }
        final kotak = await kotakPikselR16(
          tester,
          sisi,
          (canvas) => PelukisMaskot(
            warnaRuas: const [biru, biru, biru],
            warnaTitik: biru,
            warnaAlas: putih,
            warnaWajah: hijau,
            raut: BentukRaut.untuk(raut),
          ).paint(canvas, const Size.square(400)),
          (r, g, b, a) => g > 200 && r < 80 && b < 80,
        );
        expect(kotak, isNotNull, reason: '$raut');
        expect(kotak!.center.dx, closeTo(sisi / 2, 4), reason: '$raut');
        expect(kotak.center.dy, closeTo(sisi / 2, 4), reason: '$raut');
      }
    });

    testWidgets(
      'tetes keringat terlihat utuh: di luar cincin dan tidak melewati '
      'sisi kanan maskot',
      (tester) async {
        const sisi = 200;
        for (final kemajuan in const [0.2, 0.5, 0.8]) {
          final kotak = await kotakPikselR16(tester, sisi * 2, (canvas) {
            canvas.translate(sisi / 2, sisi / 2);
            PelukisEfek(
              jenis: EfekMaskot.keringat,
              kemajuan: kemajuan,
              warna: hijau,
            ).paint(canvas, const Size.square(200));
          }, (r, g, b, a) => a > 8);
          final tetes = kotak!.translate(-sisi / 2, -sisi / 2);
          expect(tetes.right, lessThanOrEqualTo(sisi), reason: '$kemajuan');
          // Sudut kotaknya; tetesnya sendiri membulat, jadi lebih jauh lagi.
          expect(
            (tetes.bottomLeft - const Offset(sisi / 2, sisi / 2)).distance,
            greaterThan(sisi / 2 - 8),
            reason: '$kemajuan',
          );
        }
      },
    );

    testWidgets('setiap raut baru berpindah halus dari diam; bangga memutar '
        'cincin, kaget membalkannya; mode Kurangi langsung', (tester) async {
      for (final raut in RautMaskot.values.skip(4)) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pasangR16(tester, const MaskotSirkel());
        await pasangR16(tester, MaskotSirkel(raut: raut));
        await tester.pump();
        await tester.pump(AppMotion.sedang ~/ 4);
        final tengah = lukisanR16(tester).painter! as PelukisMaskot;
        expect(tengah.raut, isNot(BentukRaut.untuk(RautMaskot.diam)));
        expect(tengah.raut, isNot(BentukRaut.untuk(raut)), reason: '$raut');
        expect(tengah.putar != 0, raut == RautMaskot.bangga, reason: '$raut');
        expect(
          tengah.skalaCincin != 1,
          raut == RautMaskot.kaget,
          reason: '$raut',
        );
        await tester.pumpAndSettle();
        final akhir = lukisanR16(tester).painter! as PelukisMaskot;
        expect(akhir.raut, BentukRaut.untuk(raut), reason: '$raut');
        expect(tester.hasRunningAnimations, isFalse);

        await tester.pumpWidget(const SizedBox.shrink());
        await pasangR16(tester, const MaskotSirkel(), kurangi: true);
        await pasangR16(tester, MaskotSirkel(raut: raut), kurangi: true);
        expect(
          (lukisanR16(tester).painter! as PelukisMaskot).raut,
          BentukRaut.untuk(raut),
          reason: '$raut',
        );
      }
    });

    testWidgets('tanda kecil: ≤ 600 ms, diputar paling banyak dua kali lalu '
        'berhenti sendiri; tidak melewati sisi kiri & kanan maskot maupun '
        'jarak ke tombol di atasnya; mode Kurangi tanpa tanda', (tester) async {
      expect(AppMotion.efekMaskot.inMilliseconds, lessThanOrEqualTo(600));
      expect(AppMotion.maksEfek, 2);
      // "z" berjalan selama tidurnya: diuji di 9-R21.
      for (final efek in [...EfekMaskot.values]..remove(EfekMaskot.dengkur)) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pasangR16(tester, MaskotSirkel(efek: efek));
        await tester.pump();
        for (var i = 0; i < AppMotion.maksEfek; i++) {
          final alasan = '$efek, ke-$i';
          await tester.pump(AppMotion.efekMaskot ~/ 2);
          final tanda = lukisanR16(tester).foregroundPainter! as PelukisEfek;
          expect(tanda.jenis, efek);
          expect(tanda.kemajuan, closeTo(0.5, 0.01), reason: alasan);
          await tester.pump(
            AppMotion.efekMaskot ~/ 2 + AppMotion.jedaEfek ~/ 2,
          );
          expect(lukisanR16(tester).foregroundPainter, isNull, reason: alasan);
          await tester.pump(AppMotion.jedaEfek ~/ 2);
        }
        for (var i = 0; i < 10; i++) {
          await tester.pump(AppMotion.efekMaskot ~/ 2);
          expect(lukisanR16(tester).foregroundPainter, isNull, reason: '$efek');
        }
        expect(tester.hasRunningAnimations, isFalse);

        await tester.pumpWidget(const SizedBox.shrink());
        await pasangR16(tester, MaskotSirkel(efek: efek), kurangi: true);
        expect(lukisanR16(tester).foregroundPainter, isNull, reason: '$efek');

        // Maskot 100 px di tengah kanvas 200 px.
        for (final t in const [0.2, 0.5, 0.8]) {
          final kotak = await kotakPikselR16(tester, 200, (canvas) {
            canvas.translate(50, 50);
            PelukisEfek(
              jenis: efek,
              kemajuan: t,
              warna: hijau,
            ).paint(canvas, const Size.square(100));
          }, (r, g, b, a) => a > 0);
          expect(kotak, isNotNull, reason: '$efek, $t');
          expect(kotak!.left, greaterThanOrEqualTo(50), reason: '$efek, $t');
          expect(kotak.right, lessThanOrEqualTo(150), reason: '$efek, $t');
          expect(
            kotak.top,
            greaterThanOrEqualTo((50 - 100 * PelukisEfek.batasAtas).floor()),
            reason: '$efek, $t',
          );
        }
      }
    });

    testWidgets('9-R21: rautnya kembali diam → tandanya langsung berhenti, '
        'berapa pun sisa pengulangannya', (tester) async {
      await pasangR16(
        tester,
        const MaskotSirkel(raut: RautMaskot.cemas, efek: EfekMaskot.keringat),
      );
      await tester.pump();
      // Di tengah pengulangan kedua.
      await tester.pump(AppMotion.efekMaskot * 1.5 + AppMotion.jedaEfek);
      expect(lukisanR16(tester).foregroundPainter, isNotNull);
      await pasangR16(tester, const MaskotSirkel());
      for (var i = 0; i < 8; i++) {
        await tester.pump(AppMotion.efekMaskot ~/ 4);
        expect(lukisanR16(tester).foregroundPainter, isNull, reason: '$i');
      }
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
      // Dua kali jalan muat tepat dalam satu reaksi.
      expect(AppMotion.efekMaskot * 2 + AppMotion.jedaEfek, AppMotion.reaksi);
    });

    testWidgets('9-R21: "z" selalu ada yang terlihat, menyambung tanpa '
        'lompatan, membesar ke kanan atas, dan tidak melewati batas tandanya', (
      tester,
    ) async {
      for (var i = 0; i <= 100; i++) {
        final kuat = [
          for (var z = 0; z < 2; z++) PelukisDengkur.z(z, i / 100).$2,
        ];
        expect(kuat.reduce(math.max), greaterThan(0.6), reason: '$i');
        for (final k in kuat) {
          expect(k, inInclusiveRange(0, 1), reason: '$i');
        }
      }
      // Ujung putarannya sama dengan awalnya; z yang berganti giliran tidak
      // terlihat di saat itu.
      final awal = [for (var z = 0; z < 2; z++) PelukisDengkur.z(z, 0)];
      final akhir = [for (var z = 0; z < 2; z++) PelukisDengkur.z(z, 1)];
      expect(akhir, awal);
      expect(awal.first.$2, 0);

      // Rumah besar di bawah ikon & di bawah lingkaran kaca tombol, dan rumah
      // kecil di kapsul judul. Empat piksel gambar untuk satu piksel layar.
      const zoom = 4.0;
      const tepi = 25.0;
      for (final (d, ruang, kanan, tinggi) in const [
        (44.0, 14.0, 52.0, 7.8),
        (44.0, 6.0, 52.0, 7.8),
        // Judulnya mulai di 36 px.
        (28.0, 5.0, 35.5, 6.3),
      ]) {
        for (final putaran in const [0.0, 0.1, 0.2, 0.3, 0.4, 0.45, 0.49]) {
          final alasan = '$d, ruang $ruang, putaran $putaran';
          final piksel = await kotakPikselR16(tester, 400, (canvas) {
            canvas
              ..scale(zoom)
              ..translate(tepi, tepi);
            PelukisDengkur(
              putaran: putaran,
              warna: hijau,
              ruang: ruang,
            ).paint(canvas, Size.square(d));
          }, (r, g, b, a) => a > 8);
          final kotak = Rect.fromLTRB(
            piksel!.left / zoom - tepi,
            piksel.top / zoom - tepi,
            piksel.right / zoom - tepi,
            piksel.bottom / zoom - tepi,
          );
          // Dari kanan atas cincinnya, dan tidak lebih tinggi dari ruangnya.
          expect(kotak.left, greaterThan(d / 2), reason: alasan);
          expect(kotak.right, lessThanOrEqualTo(kanan), reason: alasan);
          expect(
            kotak.top,
            greaterThanOrEqualTo(-ruang - 1 / zoom),
            reason: alasan,
          );
          if (putaran > 0) continue;
          // Hanya satu z, di tengah jalannya: sudah hampir sebesar-besarnya, dan
          // di luar cincinnya.
          expect(kotak.height, closeTo(tinggi, 0.5), reason: alasan);
          expect(
            (kotak.bottomLeft - Offset(d / 2, d / 2)).distance,
            greaterThan(d / 2),
            reason: alasan,
          );
        }
      }
    });
  });

  group('Iterasi 9 (9-C16): rumah maskot sebelum masuk', () {
    final rumah = find.byType(RumahMaskot);

    Future<void> pasangC16(
      WidgetTester tester,
      Widget layar,
      Size ukuran,
    ) async {
      await tester.pumpWidget(const SizedBox.shrink());
      _aturLayarUji(tester, ukuran);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: layar),
          sudahMasuk: false,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('Masuk < 840: menggantikan logo di MerekSirkel; Daftar < 840: '
        '44 di kanan judul tanpa menabraknya; hanya satu maskot', (
      tester,
    ) async {
      for (final ukuran in const [Size(360, 800), Size(393, 852)]) {
        await pasangC16(tester, const MasukScreen(), ukuran);
        expect(rumah, findsOneWidget, reason: '$ukuran');
        expect(
          find.descendant(of: find.byType(MerekSirkel), matching: rumah),
          findsOneWidget,
        );
        expect(find.byType(LogoSirkel), findsNothing);

        await pasangC16(tester, const DaftarScreen(), ukuran);
        expect(rumah, findsOneWidget, reason: '$ukuran');
        expect(find.byType(LogoSirkel), findsNothing);
        final kotak = tester.getRect(rumah);
        // Tombol di bawahnya bisa berlabel sama; judulnya yang pertama.
        final judul = tester.getRect(find.text(AuthStrings.daftarJudul).first);
        expect(kotak.width, closeTo(44, 0.01));
        expect(kotak.height, closeTo(44, 0.01));
        expect(kotak.left - judul.right, closeTo(AppSizes.sm, 0.01));
        expect(kotak.center.dy, closeTo(judul.center.dy, 0.01));
        expect(kotak.right, closeTo(ukuran.width - 20 - 24, 0.01));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('≥ 840 dan HP landscape: satu maskot di AuthBrandPanel dengan '
        'warna di atas primary, tidak ada di area form', (tester) async {
      for (final ukuran in const [Size(1280, 800), Size(915, 412)]) {
        for (final layar in const <Widget>[MasukScreen(), DaftarScreen()]) {
          await pasangC16(tester, layar, ukuran);
          final alasan = '$layar, $ukuran';
          expect(rumah, findsOneWidget, reason: alasan);
          expect(
            find.descendant(of: find.byType(AuthBrandPanel), matching: rumah),
            findsOneWidget,
            reason: alasan,
          );
          expect(
            tester.widget<RumahMaskot>(rumah).warnaRuas,
            LogoSirkel.warnaDiAtasPrimary(tester.element(rumah)),
            reason: alasan,
          );
          expect(find.byType(LogoSirkel), findsNothing, reason: alasan);
          expect(tester.takeException(), isNull, reason: alasan);
        }
      }
    });

    testWidgets('kolom sandi difokuskan dengan keyboard: rumah yang tergulir '
        'keluar layar tidak dipaksa muncul', (tester) async {
      await pasangC16(tester, const MasukScreen(), const Size(360, 640));
      expect(KendaliMaskot.bersama.kotakRumah, isNotNull);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(TextField).last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField).last);
      await tester.pumpAndSettle();
      final gulir = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      gulir.jumpTo(gulir.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(tester.getRect(rumah).bottom, lessThan(_paddingSistem));
      expect(KendaliMaskot.bersama.kotakRumah, isNull);
      expect(find.byType(MaskotSirkel), findsOneWidget);
    });

    testWidgets('Onboarding: kiri atas, sebaris Lewati; maskot dimatikan → '
        'logo biasa di Masuk, Daftar tanpa maskot', (tester) async {
      await pasangC16(tester, const OnboardingScreen(), const Size(360, 800));
      final kotak = tester.getRect(rumah);
      expect(kotak.left, closeTo(AppSizes.pagePadding, 0.01));
      expect(
        kotak.center.dy,
        closeTo(tester.getCenter(find.text(OnboardingStrings.lewati)).dy, 0.5),
      );

      Future<void> pasangTanpaMaskot(Widget layar) async {
        await pasangC16(tester, layar, const Size(360, 800));
        tester
            .element(find.byType(Navigator).first)
            .read<PengaturanProvider>()
            .aturMaskot(false);
        await tester.pumpAndSettle();
        expect(rumah, findsNothing, reason: '$layar');
        expect(tester.takeException(), isNull, reason: '$layar');
      }

      await pasangTanpaMaskot(const DaftarScreen());
      expect(find.byType(LogoSirkel), findsNothing);
      await pasangTanpaMaskot(const MasukScreen());
      expect(
        find.descendant(
          of: find.byType(MerekSirkel),
          matching: find.byType(LogoSirkel),
        ),
        findsOneWidget,
      );
    });
  });

  group('Iterasi 9 (9-R15): tur yang jujur saat diketuk', () {
    Future<MainShellState> mulaiTurR15(
      WidgetTester tester, {
      Size ukuran = const Size(360, 800),
      bool animasiMati = false,
    }) async {
      await tester.pumpWidget(const SizedBox.shrink());
      DummyData.resetUntukTes();
      _aturLayarUji(tester, ukuran);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(disableAnimations: animasiMati),
              child: child!,
            ),
            home: const MainShell(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      // Tidak di-await: Future selesai saat tur ditutup.
      mulaiTur(shell.context, shell: shell);
      await tester.pumpAndSettle();
      await tester.tap(find.text(TurStrings.mulaiTur));
      await tester.pumpAndSettle();
      return shell;
    }

    Future<void> majuSampaiR15(WidgetTester tester, int ke) async {
      for (var i = 1; i < ke; i++) {
        await majuLangkahTur(tester, i);
      }
      expect(indikatorTur(ke), findsOneWidget);
    }

    Offset pusatSorotanR15(WidgetTester tester) =>
        lubangSorotanTur(tester)!.center;

    Finder lanjutR15() => find.widgetWithText(FilledButton, TurStrings.lanjut);

    /// Panah besar tur (bukan ikon panah lain di layar).
    Finder panahR15(IconData ikon) => find.byWidgetPredicate(
      (w) => w is Icon && w.icon == ikon && w.size == 40,
    );

    // 9-R17: yang diajarkan letak tabnya, jadi teks di kartu tidak memindah tab.
    testWidgets('perintah "Ketuk tab …" di kartu tidak bisa diketuk; untuk '
        'pembaca layar area sorotannya tombol yang memindah tab (bar & rail)', (
      tester,
    ) async {
      final semantik = tester.ensureSemantics();
      for (final ukuran in const [Size(360, 800), Size(1280, 800)]) {
        final shell = await mulaiTurR15(tester, ukuran: ukuran);
        const petunjuk = {
          2: TurStrings.jelajahPetunjuk,
          5: TurStrings.materiPetunjuk,
          7: TurStrings.profilPetunjuk,
        };
        for (var ke = 1; ke <= jumlahLangkahTur; ke++) {
          final teks = petunjuk[ke];
          if (teks == null) {
            await majuLangkahTur(tester, ke);
            continue;
          }
          final alasan = '$ukuran, langkah $ke';
          final tab = shell.indexAktif;
          await tester.tap(find.text(teks), warnIfMissed: false);
          await tester.pumpAndSettle();
          expect(indikatorTur(ke), findsOneWidget, reason: alasan);
          expect(shell.indexAktif, tab, reason: alasan);

          // Tepat satu, di atas tab yang disorot (teks di kartu tidak diulang).
          final tombol = find.bySemanticsLabel(teks);
          expect(tombol, findsOneWidget, reason: alasan);
          expect(
            tester.getSemantics(tombol),
            isSemantics(label: teks, isButton: true, hasTapAction: true),
            reason: alasan,
          );
          expect(
            tester.getRect(tombol),
            rectMoreOrLessEquals(lubangSorotanTur(tester)!, epsilon: 0.01),
            reason: alasan,
          );
          tester.semantics.tap(find.semantics.byLabel(teks));
          await tester.pumpAndSettle();
          expect(indikatorTur(ke + 1), findsOneWidget, reason: alasan);
          expect(shell.indexAktif, tabLangkahTurUji[ke], reason: alasan);
        }
        expect(find.text(TurStrings.ringkasanJudul), findsOneWidget);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      semantik.dispose();
    });

    testWidgets('langkah tab: lubang utuh di dalam layar, dan panah di antara '
        'kartu & tab tanpa menimpa keduanya; langkah lihat tanpa panah', (
      tester,
    ) async {
      for (final (ukuran, ikon) in const [
        (Size(360, 800), Icons.arrow_downward_rounded),
        (_hpLandscape, Icons.arrow_back_rounded),
        (Size(768, 1024), Icons.arrow_back_rounded),
        (Size(1280, 800), Icons.arrow_back_rounded),
      ]) {
        await mulaiTurR15(tester, ukuran: ukuran);
        for (var ke = 1; ke <= jumlahLangkahTur; ke++) {
          final alasan = '$ukuran, langkah $ke';
          final lubang = lubangSorotanTur(tester);
          if (langkahTabTurUji.contains(ke)) {
            final layar = Offset.zero & ukuran;
            expect(lubang!.top, greaterThan(layar.top), reason: alasan);
            expect(lubang.left, greaterThan(layar.left), reason: alasan);
            expect(lubang.right, lessThan(layar.right), reason: alasan);
            expect(lubang.bottom, lessThan(layar.bottom), reason: alasan);
            expect(panahR15(ikon), findsOneWidget, reason: alasan);
            final panah = tester.getRect(panahR15(ikon));
            final kartu = tester.getRect(
              find
                  .ancestor(
                    of: find.text(TurStrings.lewati),
                    matching: find.byType(KacaBuram),
                  )
                  .first,
            );
            expect(panah.overlaps(lubang), isFalse, reason: alasan);
            expect(panah.overlaps(kartu), isFalse, reason: alasan);
            expect(kartu.overlaps(lubang), isFalse, reason: alasan);
          } else {
            expect(panahR15(ikon), findsNothing, reason: alasan);
          }
          expect(tester.takeException(), isNull, reason: alasan);
          await majuLangkahTur(tester, ke);
        }
      }
    });

    testWidgets('sorotan langkah lihat diketuk: sorotan membal, Lanjut '
        'bergoyang, dan kartunya menjelaskan; gerak mati → hanya teksnya', (
      tester,
    ) async {
      for (final mati in const [false, true]) {
        final shell = await mulaiTurR15(tester, animasiMati: mati);
        expect(find.text(TurStrings.setelahTur), findsNothing);
        final lubang = lubangSorotanTur(tester)!;
        final diam = tester.getCenter(lanjutR15()).dx;
        await tester.tapAt(pusatSorotanR15(tester));
        await tester.pump();
        var mekar = 0.0;
        var goyang = 0.0;
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 10));
          final tambah = lubangSorotanTur(tester)!.width - lubang.width;
          final geser = (tester.getCenter(lanjutR15()).dx - diam).abs();
          if (tambah > mekar) mekar = tambah;
          if (geser > goyang) goyang = geser;
        }
        expect(mekar, mati ? 0 : greaterThan(4));
        expect(goyang, mati ? 0 : greaterThan(1));
        await tester.pumpAndSettle();
        expect(find.text(TurStrings.setelahTur), findsOneWidget);
        expect(lubangSorotanTur(tester)!.width, closeTo(lubang.width, 0.1));
        expect(tester.getCenter(lanjutR15()).dx, closeTo(diam, 0.01));
        expect(indikatorTur(1), findsOneWidget);
        expect(shell.indexAktif, MainShell.tabBeranda);

        // Penjelasannya hanya untuk langkah itu.
        await majuLangkahTur(tester, 1);
        expect(find.text(TurStrings.setelahTur), findsNothing);
      }
    });

    testWidgets('chip KRS saya sungguh menyala saat diketuk, lalu saringan '
        'kembali seperti sebelum tur (Lanjut, Kembali, dan Lewati)', (
      tester,
    ) async {
      MateriProvider materi() => Provider.of<MateriProvider>(
        tester.element(find.byType(Navigator).first),
        listen: false,
      );
      for (final (cara, tutup) in <(String, Future<void> Function())>[
        ('Lanjut', () => tester.tap(lanjutR15())),
        ('Kembali', () => tester.tap(find.text(TurStrings.kembali))),
        ('Lewati', () => tester.tap(find.text(TurStrings.lewati))),
      ]) {
        await mulaiTurR15(tester);
        materi().aturFilter('Statistika');
        await tester.pumpAndSettle();
        await majuSampaiR15(tester, 6);
        expect(find.text(TurStrings.krsIsi), findsOneWidget, reason: cara);
        expect(materi().hanyaKrs, isFalse, reason: cara);

        await tester.tapAt(pusatSorotanR15(tester));
        await tester.pumpAndSettle();
        expect(materi().hanyaKrs, isTrue, reason: cara);
        expect(find.text(TurStrings.krsNyalaJudul), findsOneWidget);
        expect(find.text(TurStrings.krsNyalaIsi), findsOneWidget);
        expect(find.text(TurStrings.setelahTur), findsNothing);
        expect(indikatorTur(6), findsOneWidget, reason: cara);

        await tutup();
        await tester.pumpAndSettle();
        expect(materi().hanyaKrs, isFalse, reason: cara);
        expect(materi().filterMataKuliah, 'Statistika', reason: cara);
        expect(tester.takeException(), isNull, reason: cara);
      }
    });

    testWidgets('di aplikasi sungguhan tab yang disorot berdenyut terus sampai '
        'diketuk; langkah lihat tetap dua denyut', (tester) async {
      await mulaiTurR15(tester);
      nyalakanGerakDiam();
      Future<double> puncakR15() async {
        // Jauh melewati dua denyut, lalu diamati selama satu putaran penuh.
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await tester.pump(const Duration(seconds: 5));
        var puncak = 0.0;
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 50));
          puncak = math.max(puncak, denyutTur(tester));
        }
        return puncak;
      }

      await tester.tap(lanjutR15());
      expect(await puncakR15(), greaterThan(0.5));
      expect(indikatorTur(2), findsOneWidget);

      await tester.tapAt(pusatSorotanR15(tester));
      expect(await puncakR15(), closeTo(0, 1e-6));
      expect(indikatorTur(3), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('Iterasi 9 (9-R17): form tidak memvalidasi hasil kirimannya '
      'sendiri', () {
    Future<void> isiDaftarR17(
      WidgetTester tester, {
      String nim = '261100045',
      String email = 'budi@mhs.ac.id',
    }) async {
      final kolom = find.byType(TextFormField);
      await tester.enterText(kolom.at(0), 'Budi Santoso');
      await tester.enterText(kolom.at(1), nim);
      await tester.enterText(kolom.at(2), email);
      await tester.enterText(kolom.at(3), 'rahasia1');
      await tester.pumpAndSettle();
    }

    /// Teks galat semua kolom yang sedang tampil.
    List<String> galatR17(WidgetTester tester) => [
      for (final kolom in tester.stateList<FormFieldState<String>>(
        find.byType(TextFormField),
      ))
        ?kolom.errorText,
    ];

    testWidgets('daftar berhasil: tidak ada galat di frame mana pun sampai '
        'berpindah halaman, dan kartu akademiknya tetap', (tester) async {
      await pasang(tester, const DaftarScreen());
      // Percobaan pertama belum lengkap: validasi ulang otomatis menyala.
      await isiDaftarR17(tester);
      await ketuk(tester, tombolBuatAkun());
      expect(find.text(AuthStrings.ketentuanWajib), findsOneWidget);
      await ketuk(tester, find.byType(Checkbox));
      expect(find.byIcon(Icons.school), findsOneWidget);

      await Scrollable.ensureVisible(
        tester.element(tombolBuatAkun()),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(tombolBuatAkun());
      var frame = 0;
      var setelahTerdaftar = 0;
      while (find.byType(DaftarScreen).evaluate().isNotEmpty && frame < 500) {
        await tester.pump(const Duration(milliseconds: 16));
        frame++;
        expect(galatR17(tester), isEmpty, reason: 'frame $frame');
        if (find.byType(DaftarScreen).evaluate().isEmpty) break;
        if (DummyData.nimTerdaftar('261100045')) setelahTerdaftar++;
        expect(
          find.byIcon(Icons.school),
          findsOneWidget,
          reason: 'frame $frame',
        );
      }
      // Benar-benar ada frame Daftar yang tampil setelah akunnya dibuat.
      expect(setelahTerdaftar, greaterThan(1));
      await tester.pumpAndSettle();
      expect(find.byType(DaftarScreen), findsNothing);
      expect(find.text(_tandaBeranda), findsOneWidget);
      expect(authDari(tester).pengguna?.nim, '261100045');
    });

    testWidgets('NIM lalu email yang dipakai akun lain ditolak dan tetap di '
        'Daftar, juga bila baru terpakai selama proses', (tester) async {
      await pasang(tester, const DaftarScreen());
      final akunAwal = DummyData.penggunaAktif.id;
      void tetapDiDaftar(String galat) {
        expect(galatR17(tester), [galat]);
        expect(find.byType(DaftarScreen), findsOneWidget);
        expect(find.text(_tandaBeranda), findsNothing);
        expect(DummyData.penggunaAktif.id, akunAwal);
        expect(authDari(tester).memproses, isFalse);
      }

      await isiDaftarR17(tester, nim: AkunData.kakakTingkat.nim);
      await ketuk(tester, find.byType(Checkbox));
      await ketuk(tester, tombolBuatAkun());
      tetapDiDaftar(AuthStrings.nimTerdaftar);

      await isiDaftarR17(tester, email: AkunData.nadia.email);
      await ketuk(tester, tombolBuatAkun());
      tetapDiDaftar(AuthStrings.emailTerdaftar);

      // Lolos validasi, tetapi emailnya terpakai sebelum prosesnya selesai.
      await isiDaftarR17(tester);
      await Scrollable.ensureVisible(
        tester.element(tombolBuatAkun()),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(tombolBuatAkun());
      await tester.pump();
      expect(authDari(tester).memproses, isTrue);
      expect(
        DummyData.daftarAkun(
          nama: 'Orang Lain',
          nim: '261200123',
          email: 'budi@mhs.ac.id',
          kataSandi: 'rahasia1',
        ),
        HasilDaftar.berhasil,
      );
      DummyData.aktifkanAkunUntukTes(AkunData.nadia.email);
      await tester.pumpAndSettle();
      tetapDiDaftar(AuthStrings.emailTerdaftar);
      expect(DummyData.nimTerdaftar('261100045'), isFalse);
    });

    testWidgets('Ubah kata sandi berhasil setelah sempat ditolak: sheet yang '
        'menutup bersama keyboard tidak menampilkan "sandi lama salah"', (
      tester,
    ) async {
      await pasang(tester, const ProfilScreen());
      await ketuk(tester, find.text(ProfilStrings.ubahProfil));
      await ketuk(tester, find.text(ProfilStrings.ubahSandi));
      Finder kolom(String label) => find.widgetWithText(TextFormField, label);
      Finder simpan() =>
          find.widgetWithText(FilledButton, ProfilStrings.simpan).last;

      await tester.enterText(kolom(ProfilStrings.sandiLama), 'salah123');
      await tester.enterText(kolom(ProfilStrings.sandiBaru), 'BaruKuat#9');
      await tester.enterText(
        kolom(ProfilStrings.sandiKonfirmasi),
        'BaruKuat#9',
      );
      await ketuk(tester, simpan());
      expect(find.text(ProfilStrings.sandiLamaSalah), findsOneWidget);

      tester.view.viewInsets = const FakeViewPadding(bottom: 600);
      addTearDown(tester.view.resetViewInsets);
      await tester.enterText(
        kolom(ProfilStrings.sandiLama),
        DummyData.kataSandiContoh,
      );
      await tester.pumpAndSettle();
      await Scrollable.ensureVisible(tester.element(simpan()), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(simpan());
      // Keyboard menutup sedikit demi sedikit bersama sheetnya.
      var tampil = 0;
      for (var sisa = 500.0; sisa >= 0; sisa -= 100) {
        tester.view.viewInsets = FakeViewPadding(bottom: sisa);
        await tester.pump(const Duration(milliseconds: 16));
        if (kolom(ProfilStrings.sandiLama).evaluate().isNotEmpty) tampil++;
        expect(find.text(ProfilStrings.sandiLamaSalah), findsNothing);
      }
      expect(tampil, greaterThan(1));
      await tester.pumpAndSettle();
      expect(DummyData.cocokKataSandi('BaruKuat#9'), isTrue);
      expect(find.text(ProfilStrings.sandiDiperbarui), findsOneWidget);
    });
  });

  group('Iterasi 9 (9-R18): sebelum masuk & tur berbahan permukaan besar', () {
    testWidgets(
      'Splash: logo di atas cakram kaca cair yang membal sekali, lalu '
      'diam; warna logonya asli',
      (tester) async {
        await pasang(tester, const SplashScreen());
        await tester.pump();
        final cakram = find.byKey(SplashScreen.kunciCakram);
        KacaBuram kaca() => tester.widget<KacaBuram>(cakram);
        expect(kaca().cair, isTrue);
        expect(kaca().varian, VarianKaca.tipis);
        expect(kaca().tenang, isFalse);
        expect(
          tester.widget<LogoSirkel>(find.byType(LogoSirkel)).warnaRuas,
          isNull,
        );
        var terlebar = 0.0;
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          terlebar = math.max(terlebar, tester.getRect(cakram).width);
        }
        expect(kaca().tenang, isTrue);
        expect(kaca().kekuatan, 1);
        final diam = tester.getRect(cakram);
        expect(terlebar, greaterThan(diam.width + 1));
        expect(
          diam.center,
          offsetMoreOrLessEquals(
            tester.getCenter(find.byKey(SplashScreen.kunciLogo)),
            epsilon: 0.01,
          ),
        );
        await tester.pump(AppMotion.splash);
        await tester.pumpAndSettle();
      },
    );

    testWidgets('Masuk: selama isinya memudar masuk, kaca panelnya tidak di '
        'dalam lapisan opasitas', (tester) async {
      await pasang(tester, const MasukScreen());
      await tester.pump(const Duration(milliseconds: 60));
      final panel = find.ancestor(
        of: find.byType(Form),
        matching: find.byType(KacaBuram),
      );
      final blur = find.descendant(
        of: panel,
        matching: find.byType(BackdropFilter),
      );
      expect(blur, findsOneWidget);
      final pudar = [
        for (final p in tester.widgetList<FadeTransition>(
          find.ancestor(of: blur, matching: find.byType(FadeTransition)),
        ))
          p.opacity.value,
      ];
      expect(pudar.every((o) => o == 1), isTrue, reason: '$pudar');
      await tester.pumpAndSettle();
    });

    testWidgets('Daftar: tombol kembali kaca berada di luar panel form', (
      tester,
    ) async {
      await pasang(tester, const MasukScreen());
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byType(MasukScreen)))
          .push(MaterialPageRoute<void>(builder: (_) => const DaftarScreen()));
      await tester.pumpAndSettle();
      final kembali = find.byTooltip(AuthStrings.kembali);
      final panel = find.ancestor(
        of: find.byType(Form),
        matching: find.byType(KacaBuram),
      );
      expect(
        tester.getRect(kembali).bottom,
        lessThan(tester.getRect(panel).top),
      );
      await tester.tap(kembali);
      await tester.pumpAndSettle();
      expect(find.byType(DaftarScreen), findsNothing);
      expect(find.byType(MasukScreen), findsOneWidget);
    });

    testWidgets('tur: tirainya berlubang tepat di balik kaca kartu, di setiap '
        'fase', (tester) async {
      await pasang(tester, const MainShell());
      await tester.pumpAndSettle();
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      mulaiTur(shell.context, shell: shell);
      await tester.pumpAndSettle();
      void periksa(String fase) {
        final kaca = find.byWidgetPredicate(
          (w) => w is KacaBuram && w.varian == VarianKaca.lembar && w.cair,
        );
        final pelukis =
            tester
                    .widget<CustomPaint>(
                      find.byWidgetPredicate(
                        (w) =>
                            w is CustomPaint &&
                            w.painter.runtimeType.toString() ==
                                '_PelukisSorotan',
                      ),
                    )
                    .painter
                as dynamic;
        expect(pelukis.kartu.hadir, 1.0, reason: fase);
        expect(
          (pelukis.kartu.bentuk as RRect).outerRect,
          rectMoreOrLessEquals(tester.getRect(kaca), epsilon: 0.01),
          reason: fase,
        );
        expect(tester.widget<KacaBuram>(kaca).tenang, isTrue, reason: fase);
      }

      periksa('sambutan');
      await tester.tap(find.text(TurStrings.mulaiTur));
      await tester.pumpAndSettle();
      periksa('langkah 1');
      await tester.tap(find.text(TurStrings.lewati));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('Iterasi 9 (9-R16): reaksi maskot & maskot pemandu tur', () {
    final kendali = KendaliMaskot.bersama;
    final rumah = find.byWidgetPredicate((w) => w is RumahMaskot && w.tampil);
    final badan = find.byType(MaskotSirkel);
    final keluar = find.byKey(BannerKabar.kunciMaskot);
    TampilanMaskot kini() => kendali.tampilan.value;
    NavigatorState navigator(WidgetTester tester) =>
        tester.state<NavigatorState>(find.byType(Navigator).first);

    Future<void> pasangReaksi(
      WidgetTester tester,
      Widget halaman, {
      bool kurangi = false,
      bool pembacaLayar = false,
      bool sudahMasuk = true,
    }) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      _aturLayarUji(tester, const Size(360, 800));
      addTearDown(tester.view.reset);
      final kunci = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        pasangDenganProvider(
          sudahMasuk: sudahMasuk,
          MaterialApp(
            navigatorKey: kunci,
            theme: AppTheme.light(),
            routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: kurangi,
                accessibleNavigation: pembacaLayar,
              ),
              child: BannerKabar(navigatorKey: kunci, child: child!),
            ),
            home: halaman,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// Rumah maskot di atas daftar yang panjang.
    Widget halamanUji({bool daftarKartu = false}) => LingkupPintasan(
      hitung: () => const PintasanMaskot('uji'),
      jalankan: (_) {},
      daftarKartu: daftarKartu,
      child: Scaffold(
        body: Column(
          children: [
            const SizedBox(
              height: 120,
              child: Align(
                alignment: Alignment.bottomRight,
                child: RumahMaskot(),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (var i = 0; i < 30; i++)
                    SizedBox(height: 80, child: Text('$i')),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    /// Reaksi diputuskan setelah satu frame, lalu maskotnya dibangun ulang.
    Future<void> duaFrame(WidgetTester tester) async {
      await tester.pump();
      await tester.pump();
    }

    Future<void> bongkar(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(kini(), TampilanMaskot.biasa);
    }

    testWidgets('setiap reaksi tampil dengan raut, tanda & arah matanya, lalu '
        'kembali diam sendiri', (tester) async {
      nyalakanReaksi();
      await pasangReaksi(tester, halamanUji());
      for (final reaksi in ReaksiMaskot.values) {
        kendali.reaksi(reaksi, arah: const Offset(0, 3));
        await duaFrame(tester);
        final maskot = tester.widget<MaskotSirkel>(badan);
        expect(maskot.raut, reaksi.raut, reason: '$reaksi');
        expect(maskot.efek, reaksi.efek, reason: '$reaksi');
        expect(maskot.lirik, const Offset(0, 1), reason: '$reaksi');
        await tester.pump(AppMotion.reaksi);
        await tester.pumpAndSettle();
        expect(kini(), TampilanMaskot.biasa, reason: '$reaksi');
        expect(tester.hasRunningAnimations, isFalse, reason: '$reaksi');
      }
      await bongkar(tester);
    });

    testWidgets('paling banyak satu reaksi per 1,2 detik; yang penting '
        'menyela; yang sama diteruskan', (tester) async {
      nyalakanReaksi();
      await pasangReaksi(tester, halamanUji());
      const setengah = Duration(milliseconds: 600);
      kendali.reaksi(ReaksiMaskot.cari);
      await duaFrame(tester);
      kendali.reaksi(ReaksiMaskot.kaget);
      await duaFrame(tester);
      expect(kini().raut, RautMaskot.penasaran);
      await tester.pump(setengah);
      kendali.reaksi(ReaksiMaskot.cemas);
      await duaFrame(tester);
      expect(kini().raut, RautMaskot.cemas);
      // Dua yang penting tidak saling menyela.
      kendali.reaksi(ReaksiMaskot.bangga);
      await duaFrame(tester);
      expect(kini().raut, RautMaskot.cemas);
      await tester.pump(AppMotion.reaksi);
      expect(kini(), TampilanMaskot.biasa);

      kendali.reaksi(ReaksiMaskot.cari);
      await duaFrame(tester);
      await tester.pump(setengah);
      kendali.reaksi(ReaksiMaskot.cari);
      await duaFrame(tester);
      await tester.pump(setengah * 1.5);
      expect(kini().raut, RautMaskot.penasaran);
      await tester.pump(setengah);
      expect(kini(), TampilanMaskot.biasa);
      await bongkar(tester);
    });

    testWidgets('rumahnya tertutup dialog: bangga ditahan paling lama 3 detik, '
        'yang lain dibuang; begitu juga selama ada pesan', (tester) async {
      nyalakanReaksi();
      await pasangReaksi(tester, halamanUji());
      Future<void> dialog(ReaksiMaskot reaksi, Duration lama) async {
        showDialog<void>(
          context: tester.element(rumah),
          builder: (_) => const AlertDialog(title: Text('uji')),
        );
        await tester.pumpAndSettle();
        kendali.reaksi(reaksi);
        await duaFrame(tester);
        expect(kini(), TampilanMaskot.biasa);
        await tester.pump(lama);
        navigator(tester).pop();
        await tester.pump();
        await tester.pump(AppMotion.langkahTahan * 2);
      }

      await dialog(ReaksiMaskot.bangga, const Duration(seconds: 1));
      expect(kini().raut, RautMaskot.bangga);
      expect(kini().efek, EfekMaskot.percikan);
      await tester.pump(AppMotion.reaksi);
      await tester.pumpAndSettle();

      await dialog(ReaksiMaskot.bangga, const Duration(milliseconds: 3500));
      expect(kini(), TampilanMaskot.biasa);
      await tester.pumpAndSettle();
      await dialog(ReaksiMaskot.cemas, const Duration(seconds: 1));
      expect(kini(), TampilanMaskot.biasa);
      await tester.pumpAndSettle();

      PulauAksi.dari(tester.element(rumah)).tampilkan('uji');
      await tester.pumpAndSettle();
      kendali.reaksi(ReaksiMaskot.kaget);
      await duaFrame(tester);
      expect(kini(), TampilanMaskot.biasa);
      await tester.pump(AppMotion.pulauAksi);
      await tester.pumpAndSettle();
      await bongkar(tester);
    });

    testWidgets('mode Kurangi & pembaca layar: tanpa reaksi pasif; hasil '
        'penting tetap tampil, rautnya langsung berganti', (tester) async {
      nyalakanReaksi(jam: DateTime(2026, 12, 23, 23));
      for (final kurangi in const [true, false]) {
        await pasangReaksi(
          tester,
          halamanUji(),
          kurangi: kurangi,
          pembacaLayar: !kurangi,
        );
        final alasan = 'kurangi $kurangi';
        for (final reaksi in ReaksiMaskot.values.where((r) => r.pasif)) {
          kendali.reaksi(reaksi);
          await duaFrame(tester);
          // Juga tidak mengantuk di jam malam.
          expect(kini(), TampilanMaskot.biasa, reason: '$alasan, $reaksi');
        }
        kendali.reaksi(ReaksiMaskot.cemas);
        await duaFrame(tester);
        expect(kini().raut, RautMaskot.cemas, reason: alasan);
        if (kurangi) expect(tester.hasRunningAnimations, isFalse);
        await tester.pump(AppMotion.reaksi);
        await tester.pumpAndSettle();
        expect(kini(), TampilanMaskot.biasa, reason: alasan);
      }
      await bongkar(tester);
    });

    testWidgets('menggulir: mata mengikuti arahnya; 3 detik diam di daftar '
        'kartu → penasaran + tanda tanya, di halaman lain tidak', (
      tester,
    ) async {
      nyalakanReaksi();
      for (final daftar in const [true, false]) {
        await pasangReaksi(tester, halamanUji(daftarKartu: daftar));
        final jari = await tester.startGesture(const Offset(180, 600));
        for (var i = 0; i < 3; i++) {
          await jari.moveBy(const Offset(0, -40));
          await tester.pump();
        }
        await duaFrame(tester);
        expect(kini().raut, RautMaskot.diam);
        expect(kini().lirik, const Offset(0, 1));
        for (var i = 0; i < 2; i++) {
          await jari.moveBy(const Offset(0, 30));
          await tester.pump();
        }
        await duaFrame(tester);
        expect(kini().lirik, const Offset(0, -1));
        await jari.up();
        await tester.pumpAndSettle();
        // Belum: baru sebentar diam.
        await tester.pump(AppMotion.reaksi * 1.5);
        expect(kini(), TampilanMaskot.biasa, reason: '$daftar');
        await tester.pump(AppMotion.jedaBingung - AppMotion.reaksi * 1.5);
        await duaFrame(tester);
        expect(
          kini(),
          daftar
              ? const TampilanMaskot(
                  raut: RautMaskot.penasaran,
                  efek: EfekMaskot.tanya,
                )
              : TampilanMaskot.biasa,
          reason: '$daftar',
        );
        await tester.pump(AppMotion.reaksi);
        await tester.pumpAndSettle();
      }
      await bongkar(tester);
    });

    testWidgets('Masuk: sandi tersembunyi yang difokuskan → tutup mata, '
        'ditampilkan → mengintip, tidak fokus → biasa; isian salah → cemas', (
      tester,
    ) async {
      nyalakanReaksi();
      await pasangReaksi(tester, const MasukScreen(), sudahMasuk: false);
      final sandi = find.widgetWithText(AppTextField, AuthStrings.labelSandi);
      await tester.tap(
        find.descendant(of: sandi, matching: find.byType(EditableText)),
      );
      await tester.pumpAndSettle();
      expect(kini().raut, RautMaskot.tutupMata);
      // Tidak berubah berapa lama pun, dan apa pun yang diketik.
      await tester.enterText(sandi, 'rahasia');
      await tester.pump(AppMotion.reaksi * 3);
      expect(kini(), const TampilanMaskot(raut: RautMaskot.tutupMata));
      await tester.tap(find.byTooltip(AppStrings.tampilkanSandi));
      await tester.pumpAndSettle();
      expect(kini().raut, RautMaskot.mengintip);
      await tester.tap(find.byTooltip(AppStrings.sembunyikanSandi));
      await tester.pumpAndSettle();
      expect(kini().raut, RautMaskot.tutupMata);

      // Galat mendahului mata yang ditutup, lalu kembali seperti semula.
      kendali.reaksi(ReaksiMaskot.cemas);
      await duaFrame(tester);
      expect(kini().raut, RautMaskot.cemas);
      await tester.pump(AppMotion.reaksi);
      expect(kini().raut, RautMaskot.tutupMata);

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(kini(), TampilanMaskot.biasa);

      // Email yang masih kosong.
      await tester.tap(find.byType(TombolProses));
      await duaFrame(tester);
      await duaFrame(tester);
      expect(kini().raut, RautMaskot.cemas);
      expect(kini().efek, EfekMaskot.keringat);
      await tester.pump(AppMotion.reaksi);
      await tester.pumpAndSettle();
      await bongkar(tester);
    });

    testWidgets('pukul 22.00–04.59 matanya setengah terpejam saat diam', (
      tester,
    ) async {
      for (final (jam, menit, malam) in const [
        (21, 59, false),
        (22, 0, true),
        (0, 0, true),
        (4, 59, true),
        (5, 0, false),
      ]) {
        final waktu = DateTime(2026, 12, 23, jam, menit);
        final alasan = '$jam.$menit';
        expect(KendaliMaskot.malam(waktu), malam, reason: alasan);
        nyalakanReaksi(jam: waktu);
        await pasangReaksi(tester, halamanUji());
        expect(
          tester.widget<MaskotSirkel>(badan).raut,
          malam ? RautMaskot.kantuk : RautMaskot.diam,
          reason: alasan,
        );
      }
      await bongkar(tester);
    });

    final dengkur = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is PelukisDengkur,
    );
    double putaran(WidgetTester tester) =>
        (tester.widget<CustomPaint>(dengkur).painter! as PelukisDengkur)
            .putaran;

    testWidgets('9-R21: tidur setelah 12 detik, "z"-nya berjalan terus selama '
        'tidur; disentuh → z berhenti, kaget, lalu bangun', (tester) async {
      nyalakanGerakDiam();
      nyalakanReaksi();
      await pasangReaksi(tester, halamanUji());
      expect(dengkur, findsNothing);
      await tester.pump(AppMotion.tidurMaskot);
      await duaFrame(tester);
      expect(tester.state<MaskotSirkelState>(badan).rautKini, RautMaskot.tidur);
      expect(kini().efek, EfekMaskot.dengkur);
      final gerak = tester.state<GerakDiamState>(find.byType(GerakDiam));
      expect(gerak.widget.ragam, RagamDiam.mendengkur);
      // Juga jauh setelah batas gerak diam lainnya.
      for (var i = 0; i < 12; i++) {
        final sebelum = putaran(tester);
        await tester.pump(AppMotion.mendengkur * 1.25);
        expect(gerak.berjalan, isTrue, reason: '$i');
        expect(putaran(tester), isNot(closeTo(sebelum, 0.1)), reason: '$i');
      }

      await tester.tapAt(const Offset(60, 700));
      await duaFrame(tester);
      expect(dengkur, findsNothing);
      expect(kini(), const TampilanMaskot(raut: RautMaskot.kaget));
      await tester.pump(AppMotion.reaksi);
      expect(kini(), TampilanMaskot.biasa);
      expect(tester.state<MaskotSirkelState>(badan).rautKini, RautMaskot.diam);
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
      await bongkar(tester);
    });

    testWidgets('9-R21: "z" berhenti saat halamannya tertutup & aplikasinya '
        'tidak di depan; mode Kurangi & pembaca layar tanpa z', (tester) async {
      nyalakanGerakDiam();
      nyalakanReaksi();
      Future<void> keadaanAplikasi(AppLifecycleState keadaan) =>
          tester.binding.defaultBinaryMessenger.handlePlatformMessage(
            SystemChannels.lifecycle.name,
            const StringCodec().encodeMessage('$keadaan'),
            (_) {},
          );
      Future<void> tidurkan() async {
        await tester.pump(AppMotion.tidurMaskot);
        await duaFrame(tester);
        await tester.pump(AppMotion.sedang);
      }

      await pasangReaksi(tester, halamanUji());
      await tidurkan();
      expect(dengkur, findsOneWidget);
      navigator(tester).push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('di atas')),
        ),
      );
      await tester.pumpAndSettle();
      expect(dengkur, findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
      navigator(tester).pop();
      await tester.pumpAndSettle();

      await tidurkan();
      expect(dengkur, findsOneWidget);
      await keadaanAplikasi(AppLifecycleState.inactive);
      await tester.pumpAndSettle();
      expect(dengkur, findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
      await keadaanAplikasi(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      for (final kurangi in const [true, false]) {
        await pasangReaksi(
          tester,
          halamanUji(),
          kurangi: kurangi,
          pembacaLayar: !kurangi,
        );
        await tidurkan();
        expect(dengkur, findsNothing, reason: 'kurangi $kurangi');
        expect(tester.hasRunningAnimations, isFalse);
      }
      await bongkar(tester);
    });

    testWidgets('rumahnya ditekan lama → kaget, panelnya tidak ikut terbuka', (
      tester,
    ) async {
      nyalakanReaksi();
      await pasangReaksi(tester, halamanUji());
      await tester.longPress(rumah);
      await duaFrame(tester);
      expect(kini().raut, RautMaskot.kaget);
      expect(find.byKey(BannerKabar.kunciSapaan), findsNothing);
      await tester.pump(AppMotion.reaksi);
      await tester.pumpAndSettle();
      await tester.tap(rumah);
      await tester.pumpAndSettle();
      expect(find.byKey(BannerKabar.kunciSapaan), findsOneWidget);
      await tester.pump(BannerKabar.lamaTampil);
      await tester.pumpAndSettle();
      await bongkar(tester);
    });

    testWidgets('wajahnya di pesan diketuk 3× cepat → geli, lalu bingkainya '
        'berputar sekali; di kartu kabar tidak membuka tujuannya', (
      tester,
    ) async {
      await pasangReaksi(tester, halamanUji());
      Future<void> ketukWajah(int kali) async {
        for (var i = 0; i < kali; i++) {
          await tester.tapAt(tester.getCenter(keluar));
          await tester.pump(const Duration(milliseconds: 40));
        }
      }

      RautMaskot raut() => tester.widget<MaskotSirkel>(keluar).raut;
      double putar() =>
          tester.widget<BingkaiMaskot>(find.byType(BingkaiMaskot)).gerak.putar;

      PulauAksi.dari(tester.element(rumah)).tampilkan('uji');
      await tester.pumpAndSettle();
      await ketukWajah(2);
      expect(raut(), RautMaskot.senang);
      await ketukWajah(1);
      expect(raut(), RautMaskot.malu);
      expect(putar(), 0);
      await tester.pump(AppMotion.geli * 0.7);
      expect(putar(), inExclusiveRange(0, 2 * math.pi));
      await tester.pumpAndSettle();
      await tester.pump(AppMotion.pulauAksi);
      await tester.pumpAndSettle();
      expect(keluar, findsNothing);

      tester
          .element(rumah)
          .read<NotifikasiProvider>()
          .tambah(
            teks: 'Kabar uji.',
            pesan: const PesanSingkat(inti: 'Kabar uji', tentang: 'Isinya'),
            jenis: JenisNotifikasi.jadwal,
          );
      await tester.pumpAndSettle();
      final jari = await tester.startGesture(
        tester.getCenter(find.byKey(BannerKabar.kunciKartu)),
      );
      for (var i = 0; i < 3; i++) {
        await jari.moveBy(const Offset(0, 21));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await jari.up();
      await tester.pumpAndSettle();
      await ketukWajah(3);
      expect(raut(), RautMaskot.malu);
      expect(find.byKey(BannerKabar.kunciLuar), findsOneWidget);
      await tester.tapAt(const Offset(180, 700));
      await tester.pumpAndSettle();
      await bongkar(tester);
    });

    testWidgets('disimpan: hati di pesannya, bukan di rumahnya; konfirmasi '
        'lain tanpa tanda', (tester) async {
      nyalakanReaksi();
      await pasangReaksi(tester, halamanUji());
      for (final hati in const [true, false]) {
        PulauAksi.dari(tester.element(rumah)).tampilkan('uji', hati: hati);
        await tester.pump();
        // Belum selama ia melompat.
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.widget<MaskotSirkel>(keluar).efek, isNull);
        await tester.pump(AppMotion.pulau);
        expect(
          tester.widget<MaskotSirkel>(keluar).efek,
          hati ? EfekMaskot.hati : null,
        );
        expect(kini(), TampilanMaskot.biasa);
        await tester.pumpAndSettle();
        await tester.pump(AppMotion.pulauAksi);
        await tester.pumpAndSettle();
        expect(keluar, findsNothing);
      }
      await bongkar(tester);
    });

    testWidgets('9-R21: hati di pesan "disimpan" tampil dua kali, dan yang '
        'terakhir selesai sebelum pesannya menutup', (tester) async {
      await pasangReaksi(tester, halamanUji());
      PulauAksi.dari(tester.element(rumah)).tampilkan('uji', hati: true);
      await tester.pump();
      const langkah = Duration(milliseconds: 16);
      final lukisan = find.descendant(
        of: keluar,
        matching: find.byType(CustomPaint),
      );
      var kali = 0;
      var tadi = false;
      var lewat = Duration.zero;
      var terakhir = Duration.zero;
      // 9-J25: waktu bacanya tetap, ditambah selisih geraknya.
      final tampil =
          AppMotion.pulauAksi + AppMotion.selisihMaskot(AppMotion.pulau);
      while (lewat + langkah < tampil) {
        await tester.pump(langkah);
        lewat += langkah;
        final ada =
            tester.widget<CustomPaint>(lukisan.first).foregroundPainter
                is PelukisEfek;
        if (ada && !tadi) kali++;
        if (ada) terakhir = lewat;
        tadi = ada;
      }
      expect(kali, 2);
      expect(terakhir, lessThan(tampil - const Duration(milliseconds: 40)));
      // Pesannya sendiri masih terbuka.
      expect(tester.widget<MaskotSirkel>(keluar).efek, EfekMaskot.hati);
      await tester.pump(langkah);
      await tester.pumpAndSettle();
      expect(keluar, findsNothing);
      await bongkar(tester);
    });

    testWidgets('9-R21: ruang "z" di setiap halaman: tidak menyentuh ikon di '
        'atasnya, juga saat tergulir sedikit; di Detail sirkel di bawah '
        'lingkaran kaca tombol; di rumah kecil di dalam kapsulnya', (
      tester,
    ) async {
      await pasangReaksi(tester, const Scaffold());
      Future<ScrollPosition> buka(String rute, [Object? argumen]) async {
        navigator(tester).pushNamed(rute, arguments: argumen);
        await tester.pumpAndSettle();
        return tester
            .state<ScrollableState>(
              find
                  .byWidgetPredicate(
                    (w) =>
                        w is Scrollable &&
                        w.axisDirection == AxisDirection.down,
                  )
                  .first,
            )
            .position;
      }

      Future<void> tutup() async {
        navigator(tester).pop();
        await tester.pumpAndSettle();
      }

      double ruang() => tester
          .widget<MaskotSirkel>(find.descendant(of: rumah, matching: badan))
          .ruangTanda;

      var diperiksa = 0;
      for (final rute in const [AppRoutes.home, AppRoutes.notifikasi]) {
        final posisi = await buka(rute);
        expect(ruang(), 14, reason: rute);
        for (final gulir in const [0.0, 6.0, 12.0]) {
          posisi.jumpTo(gulir);
          await tester.pump();
          final kotak = tester.getRect(rumah);
          final puncak = kotak.top - ruang() * kotak.width / RumahMaskot.besar;
          for (final e in find.byType(Icon).evaluate()) {
            final kotakIkon = e.renderObject! as RenderBox;
            final ikon = kotakIkon.localToGlobal(Offset.zero) & kotakIkon.size;
            if (ikon.center.dy > kotak.top || ikon.right < kotak.center.dx) {
              continue;
            }
            diperiksa++;
            expect(
              ikon.bottom,
              lessThan(puncak),
              reason: '$rute, $gulir, ${e.widget}',
            );
          }
        }
        await tutup();
      }
      expect(diperiksa, greaterThanOrEqualTo(6));

      await buka(AppRoutes.detailSirkel, 's4');
      expect(ruang(), (kToolbarHeight - TombolKaca.ukuran) / 2);
      await tutup();

      // 9-C27: Pengaturan tidak lagi cukup panjang untuk digulir.
      (await buka(AppRoutes.bantuan)).jumpTo(300);
      await tester.pumpAndSettle();
      final kotak = tester.getRect(rumah);
      expect(kotak.width, closeTo(RumahMaskot.kecil, 0.01));
      final kapsul = tester.getRect(find.byKey(KapsulJudul.kunciKaca));
      expect(ruang(), greaterThan(0));
      expect(kotak.top - ruang(), greaterThan(kapsul.top));
      await bongkar(tester);
    });

    testWidgets('MainShell: pindah tab → menoleh ke tab itu; mengetik di kolom '
        'cari → melirik ke kolomnya; segarkan → melihat ke indikatornya, lalu '
        'senang', (tester) async {
      nyalakanReaksi();
      await pasangReaksi(tester, const MainShell());
      Future<void> tunggu() async {
        await tester.pumpAndSettle();
        await tester.pump(AppMotion.reaksi);
        await tester.pumpAndSettle();
        expect(kini(), TampilanMaskot.biasa);
      }

      tester
          .state<MainShellState>(find.byType(MainShell))
          .pindahTab(MainShell.tabJelajah);
      await duaFrame(tester);
      expect(kini().raut, RautMaskot.diam);
      // Tab Jelajah: di kiri bawah maskotnya.
      expect(kini().lirik.dy, greaterThan(0.7));
      expect(kini().lirik.dx, lessThan(0));
      await tunggu();

      await tester.enterText(find.byType(SearchBar), 'kal');
      await duaFrame(tester);
      expect(kini().raut, RautMaskot.penasaran);
      expect(kini().lirik.dx, lessThan(0));
      expect(kini().lirik.dy, greaterThan(0));
      await tester.enterText(find.byType(SearchBar), '');
      await tunggu();

      final selesai = tester
          .widget<CupertinoSliverRefreshControl>(
            // Selama tidak ditarik tingginya nol, jadi dianggap tidak tampil.
            find.descendant(
              of: find.byType(JelajahScreen),
              matching: find.byType(
                CupertinoSliverRefreshControl,
                skipOffstage: false,
              ),
              skipOffstage: false,
            ),
          )
          .onRefresh!();
      await duaFrame(tester);
      expect(kini().raut, RautMaskot.diam);
      expect(kini().lirik.dy, greaterThan(0));
      await tester.pump(AppMotion.segarkan);
      await selesai;
      await duaFrame(tester);
      expect(kini().raut, RautMaskot.senang);
      await tunggu();
      await bongkar(tester);
    });

    testWidgets('tur dengan maskot: tepat satu di setiap kartu, rautnya '
        'mengikuti langkah, matanya ke yang disorot, dan ia memperkenalkan '
        'diri di ringkasan', (tester) async {
      await pasangReaksi(tester, const MainShell());
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      mulaiTur(shell.context, shell: shell);
      await tester.pumpAndSettle();
      MaskotSirkel maskot() => tester.widget<MaskotSirkel>(badan);
      expect(badan, findsOneWidget);
      expect(maskot().raut, RautMaskot.senang);
      expect(tester.getSize(badan).width, greaterThan(44));
      expect(find.byType(LogoSirkel), findsNothing);
      await tester.tap(find.text(TurStrings.mulaiTur));
      await tester.pumpAndSettle();

      for (var ke = 1; ke <= jumlahLangkahTur; ke++) {
        final alasan = 'langkah $ke';
        expect(badan, findsOneWidget, reason: alasan);
        expect(tester.getSize(badan).width, 44, reason: alasan);
        expect(
          maskot().raut,
          langkahTabTurUji.contains(ke)
              ? RautMaskot.kabar
              : RautMaskot.penasaran,
          reason: alasan,
        );
        final arah = lubangSorotanTur(tester)!.center - tester.getCenter(badan);
        expect(
          (maskot().lirik - arah / arah.distance).distance,
          lessThan(0.1),
          reason: alasan,
        );
        // Tidak menyentuh indikator langkahnya.
        expect(
          tester.getRect(badan).overlaps(tester.getRect(indikatorTur(ke))),
          isFalse,
          reason: alasan,
        );
        await majuLangkahTur(tester, ke);
      }
      expect(badan, findsOneWidget);
      expect(maskot().raut, RautMaskot.bangga);
      expect(maskot().efek, EfekMaskot.percikan);
      expect(find.text(TurStrings.perkenalanMaskot), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
      await ketuk(tester, find.text(TurStrings.mulaiBelajar));
      // Maskot di halaman kembali.
      expect(badan, findsOneWidget);
      await bongkar(tester);
    });

    testWidgets('tur dengan maskot dimatikan: LogoSirkel di sambutan & '
        'ringkasan, tanpa maskot & tanpa kalimatnya', (tester) async {
      await pasangReaksi(tester, const MainShell());
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      shell.context.read<PengaturanProvider>().aturMaskot(false);
      await tester.pumpAndSettle();
      mulaiTur(shell.context, shell: shell);
      await tester.pumpAndSettle();
      expect(find.byType(LogoSirkel), findsOneWidget);
      await tester.tap(find.text(TurStrings.mulaiTur));
      await tester.pumpAndSettle();
      for (var ke = 1; ke <= jumlahLangkahTur; ke++) {
        expect(badan, findsNothing, reason: 'langkah $ke');
        await majuLangkahTur(tester, ke);
      }
      expect(badan, findsNothing);
      expect(find.byType(LogoSirkel), findsOneWidget);
      expect(find.text(TurStrings.perkenalanMaskot), findsNothing);
      await ketuk(tester, find.text(TurStrings.mulaiBelajar));
      await bongkar(tester);
    });
  });

  group('Iterasi 9 (9-R20): kartu tur tidak menutupi yang disorot', () {
    final badan = find.byType(MaskotSirkel);

    /// MainShell berukuran [ukuran] dengan tur di langkah 1.
    Future<void> mulaiTurR20(WidgetTester tester, Size ukuran) async {
      _aturLayarUji(tester, ukuran);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(theme: AppTheme.light(), home: const MainShell()),
        ),
      );
      await tester.pumpAndSettle();
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      // Tidak di-await: Future selesai saat tur ditutup.
      mulaiTur(shell.context, shell: shell);
      await tester.pumpAndSettle();
      await tester.tap(find.text(TurStrings.mulaiTur));
      await tester.pumpAndSettle();
    }

    testWidgets('HP landscape: kartu merapat ke kanan, lubangnya berhenti '
        'sebelum kartu; yang bisa diketuk & dilirik hanya yang terlihat', (
      tester,
    ) async {
      await mulaiTurR20(tester, _hpLandscape);
      final asli = sorotanAsliTur(tester)!;
      final lubang = lubangSorotanTur(tester)!;
      final kartu = kartuLangkahTur(tester, 1);
      expect(kartu.right, closeTo(915 - AppSizes.m, 0.01));
      expect(kartu.center.dy, closeTo(412 / 2, 0.01));
      expect(lubang.right, closeTo(kartu.left - AppSizes.m, 0.01));
      expect(asli.right, greaterThan(lubang.right));
      expect(lubang.left, asli.left);
      expect(lubang.top, asli.top);
      expect(lubang.bottom, asli.bottom);
      final arah = lubang.center - tester.getCenter(badan);
      final lirik = tester.widget<MaskotSirkel>(badan).lirik;
      expect((lirik - arah / arah.distance).distance, lessThan(0.1));

      // Bagian elemen yang tidak disorot lagi.
      await tester.tapAt(lubang.centerRight + const Offset(8, 0));
      await tester.pumpAndSettle();
      expect(find.text(TurStrings.setelahTur), findsNothing);
      await tester.tapAt(lubang.center);
      await tester.pumpAndSettle();
      expect(find.text(TurStrings.setelahTur), findsOneWidget);
      expect(indikatorTur(1), findsOneWidget);
      expect(
        kartuLangkahTur(tester, 1).overlaps(lubangSorotanTur(tester)!),
        isFalse,
      );
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('potret yang pendek: kartu di dasar layar, elemennya naik, dan '
        'lubangnya berhenti di atas kartu', (tester) async {
      const layar = Size(360, 500);
      await mulaiTurR20(tester, layar);
      final asli = sorotanAsliTur(tester)!;
      final lubang = lubangSorotanTur(tester)!;
      final kartu = kartuLangkahTur(tester, 1);
      expect(
        kartu.bottom,
        closeTo(layar.height - tester.view.padding.bottom - AppSizes.m, 0.01),
      );
      expect(lubang.bottom, closeTo(kartu.top - AppSizes.m, 0.01));
      expect(asli.bottom, greaterThan(lubang.bottom));
      expect(lubang.height, greaterThanOrEqualTo(48));
      // Tepat di bawah bar yang menempel.
      expect(
        lubang.top,
        lessThan(tester.view.padding.top + kToolbarHeight + AppSizes.xxl),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });

  group('Iterasi 9 (9-R22): tautan Masuk & Daftar di dalam kartu', () {
    Finder kartuForm() =>
        find.ancestor(of: find.byType(Form), matching: find.byType(KacaBuram));

    testWidgets('tautannya di dalam kartu form, di bawah tombolnya; tidak ada '
        'kapsul lain di layar', (tester) async {
      for (final (layar, tombol) in <(Widget, String)>[
        (const MasukScreen(), AuthStrings.masuk),
        (const DaftarScreen(), AuthStrings.buatAkun),
      ]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pasang(tester, layar);
        await tester.pumpAndSettle();
        final tautan = find.byType(TautanAkun);
        expect(
          find.descendant(of: kartuForm(), matching: tautan),
          findsOneWidget,
          reason: tombol,
        );
        expect(find.byType(WadahKaca), findsNothing, reason: tombol);
        expect(
          tester.getRect(tautan).top,
          greaterThan(
            tester.getRect(find.widgetWithText(FilledButton, tombol)).bottom,
          ),
          reason: tombol,
        );
        expect(
          tester.getSize(tautan).height,
          greaterThanOrEqualTo(kMinInteractiveDimension),
          reason: tombol,
        );
      }
    });

    testWidgets('Daftar: "Masuk" kembali ke Masuk; tanpa halaman sebelumnya '
        'digantikan Masuk', (tester) async {
      Future<void> ketukMasuk() async {
        final tautan = find.byType(TautanAkun);
        await Scrollable.ensureVisible(tester.element(tautan), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tapOnText(
          find.textRange.ofSubstring(
            AuthStrings.masuk,
            descendentOf: find.byType(TautanAkun),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pasang(tester, const MasukScreen());
      await tester.pumpAndSettle();
      await tester.tapOnText(find.textRange.ofSubstring(AuthStrings.daftar));
      await tester.pumpAndSettle();
      expect(find.byType(DaftarScreen), findsOneWidget);
      await ketukMasuk();
      expect(find.byType(DaftarScreen), findsNothing);
      expect(find.byType(MasukScreen), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await pasang(tester, const DaftarScreen());
      await tester.pumpAndSettle();
      await ketukMasuk();
      expect(find.byType(DaftarScreen), findsNothing);
      expect(find.byType(MasukScreen), findsOneWidget);
      expect(
        Navigator.of(tester.element(find.byType(MasukScreen))).canPop(),
        isFalse,
      );
    });

    testWidgets('selama proses masuk, tautannya tidak bisa diketuk', (
      tester,
    ) async {
      await pasang(tester, const MasukScreen());
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(0),
        AkunData.nadia.email,
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        DummyData.kataSandiContoh,
      );
      await Scrollable.ensureVisible(
        tester.element(tombolMasuk()),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(tombolMasuk());
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(tester.getCenter(find.byType(TautanAkun)));
      await tester.pumpAndSettle();
      expect(find.byType(DaftarScreen), findsNothing);
      expect(find.text(_tandaBeranda), findsOneWidget);
    });
  });

  group('Iterasi 9 (9-R23): syarat mentor dicek sebelum mengisi', () {
    /// Data akademik uji; [nilai] = isi transkripnya.
    DataAkademik dataR23({
      required int semester,
      required double ipk,
      List<String> nilai = const ['A', 'B'],
    }) => DataAkademik(
      nim: '241100900',
      nama: 'Uji Syarat',
      prodi: 'Teknik Informatika',
      angkatan: 2024,
      semester: semester,
      krs: const [],
      transkrip: {for (final (i, n) in nilai.indexed) 'Mata kuliah $i': n},
      ipk: ipk,
    );

    List<(bool, String)> barisR23(DataAkademik data) => [
      for (final s in PengajuanMentorScreen.daftarSyarat(data))
        (s.terpenuhi, s.teks),
    ];

    /// Mendaftarkan akun TI 2025 pertama yang IPK-nya di bawah 3,00 tetapi
    /// punya nilai A- ke atas. Nilainya dari NIM, jadi selalu sama.
    DataAkademik daftarIpkKurangR23() {
      for (var urut = 200; urut < 999; urut++) {
        final nim = '251100$urut';
        final data = DummyData.cariDataAkademik(nim)!;
        if (data.ipk >= AuthProvider.ipkMinimalMentor ||
            DummyData.jumlahNilaiMentor(data) == 0) {
          continue;
        }
        expect(
          DummyData.daftarAkun(
            nama: 'Uji Syarat',
            nim: nim,
            email: 'syarat.uji@kampus.ac.id',
            kataSandi: 'rahasia1',
          ),
          HasilDaftar.berhasil,
        );
        return data;
      }
      fail('tidak ada NIM uji ber-IPK di bawah 3,00');
    }

    /// MainShell dengan semua route aplikasi, 360×800.
    Future<MainShellState> pasangShellR23(WidgetTester tester) async {
      _aturLayarUji(tester, const Size(360, 800));
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const SizedBox.shrink());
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
      final shell = tester.state<MainShellState>(find.byType(MainShell))
        ..pindahTab(MainShell.tabProfil);
      await tester.pumpAndSettle();
      return shell;
    }

    void periksaHasilR23(String alasan) {
      expect(
        find.text(ProfilStrings.belumMemenuhiJudul),
        findsOneWidget,
        reason: alasan,
      );
      expect(find.text(ProfilStrings.kirimData), findsNothing, reason: alasan);
      expect(find.byType(DialogProses), findsNothing, reason: alasan);
    }

    test('empat kombinasi semester & IPK: nilai saat ini dan batasnya, yang '
        'belum terpenuhi paling atas', () {
      const semester1 = 'Semester 1 · minimal semester 3';
      const semester5 = 'Semester 5 · minimal semester 3';
      const ipkKurang = 'IPK 2,75 · minimal 3,00';
      const ipkCukup = 'IPK 3,40 · minimal 3,00';
      const nilai = '1 mata kuliah bernilai A- ke atas · minimal 1';
      expect(barisR23(dataR23(semester: 1, ipk: 2.75)), [
        (false, semester1),
        (false, ipkKurang),
        (true, nilai),
      ]);
      expect(barisR23(dataR23(semester: 1, ipk: 3.4)), [
        (false, semester1),
        (true, ipkCukup),
        (true, nilai),
      ]);
      expect(barisR23(dataR23(semester: 5, ipk: 2.75)), [
        (false, ipkKurang),
        (true, semester5),
        (true, nilai),
      ]);
      expect(barisR23(dataR23(semester: 5, ipk: 3.4)), [
        (true, semester5),
        (true, ipkCukup),
        (true, nilai),
      ]);
    });

    test('syarat nilai ikut dihitung; tanpa transkrip IPK-nya belum ada; '
        'tingkat akhir', () {
      expect(
        barisR23(dataR23(semester: 5, ipk: 3.1, nilai: const ['B+', 'B', 'B+']))
            .first,
        (false, 'Belum ada nilai A- ke atas · minimal 1'),
      );
      expect(barisR23(dataR23(semester: 1, ipk: 0, nilai: const [])), [
        (false, 'Semester 1 · minimal semester 3'),
        (false, 'Belum ada IPK · minimal 3,00'),
        (false, 'Belum ada nilai A- ke atas · minimal 1'),
      ]);
      expect(
        barisR23(
          dataR23(semester: 11, ipk: 2.5, nilai: const ['A', 'A-', 'C']),
        ),
        [
          (false, 'IPK 2,50 · minimal 3,00'),
          (true, 'Tingkat akhir · minimal semester 3'),
          (true, '2 mata kuliah bernilai A- ke atas · minimal 1'),
        ],
      );
    });

    test('penutup mengikuti syarat pertama yang belum terpenuhi, tanpa titik '
        '& seru', () {
      String penutup(DataAkademik data) =>
          PengajuanMentorScreen.daftarSyarat(data).first.penutup;
      final semua = [
        penutup(dataR23(semester: 1, ipk: 2.5)),
        penutup(dataR23(semester: 5, ipk: 2.5)),
        penutup(dataR23(semester: 5, ipk: 3.2, nilai: const ['B+'])),
      ];
      expect(semua, [
        'Kamu bisa mengajukan mulai semester 3',
        'Kamu bisa mengajukan setelah IPK-mu mencapai 3,00',
        'Kamu bisa mengajukan setelah ada nilai A- ke atas',
      ]);
      for (final teks in semua) {
        expect(teks, isNot(matches(RegExp(r'[.!]$'))));
      }
    });

    testWidgets('Profil, lencana, dan Panduan: IPK kurang → langsung hasilnya, '
        'dengan IPK pengguna & satu silang', (tester) async {
      final data = daftarIpkKurangR23();
      final shell = await pasangShellR23(tester);

      void periksa(String alasan) {
        periksaHasilR23(alasan);
        final baris = barisR23(data);
        for (final (_, teks) in baris) {
          expect(find.text(teks), findsOneWidget, reason: alasan);
        }
        expect(
          [
            for (final c in tester.widgetList<CentangBulat>(
              find.byType(CentangBulat),
            ))
              c.terpenuhi,
          ],
          [false, true, true],
          reason: alasan,
        );
        expect(find.byIcon(Icons.close), findsOneWidget, reason: alasan);
        // Yang belum terpenuhi paling atas.
        expect(
          tester.getTopLeft(find.text(baris[0].$2)).dy,
          lessThan(tester.getTopLeft(find.text(baris[1].$2)).dy),
          reason: alasan,
        );
      }

      Future<void> kembali() async {
        await tester.tap(
          find.widgetWithText(FilledButton, ProfilStrings.kembali),
        );
        await tester.pumpAndSettle();
        expect(find.byType(PengajuanMentorScreen), findsNothing);
      }

      await ketuk(tester, find.text(ProfilStrings.jadiMentor));
      periksa('Profil');
      await kembali();

      jalankanAksiLencana(shell.context, IdLencana.mentorSebaya);
      await tester.pumpAndSettle();
      periksa('lencana');
      await kembali();

      bukaPengajuanMentor(shell.context);
      await tester.pumpAndSettle();
      periksa('langsung');
      await kembali();
    });

    test('semua pintu masuk lewat bukaPengajuanMentor', () {
      final pembuka = <String>[];
      final pemanggil = <String>[];
      for (final f in Directory('lib').listSync(recursive: true)) {
        if (f is! File || !f.path.endsWith('.dart')) continue;
        final nama = f.uri.pathSegments.last;
        final isi = f.readAsStringSync();
        if (nama != 'app_routes.dart' &&
            isi.contains(RegExp(r'AppRoutes\.pengajuanMentor[,)]'))) {
          pembuka.add(nama);
        }
        if (nama != 'pengajuan_mentor_screen.dart' &&
            isi.contains('bukaPengajuanMentor(')) {
          pemanggil.add(nama);
        }
      }
      expect(pembuka.toSet(), {'pengajuan_mentor_screen.dart'});
      expect(
        pemanggil,
        unorderedEquals([
          'aksi_mata_kuliah.dart',
          'buka_buat_sirkel.dart',
          'panduan_screen.dart',
          'profil_screen.dart',
          'semua_lencana_sheet.dart',
        ]),
      );
    });

    testWidgets('halaman hasil: tombol utamanya "Kembali", di bawahnya "Cari '
        'sirkel" → tab Jelajah', (tester) async {
      final shell = await pasangShellR23(tester);
      await ketuk(tester, find.text(ProfilStrings.jadiMentor));
      periksaHasilR23('Nadia');
      expect(
        find.text(
          ProfilStrings.bisaMulaiSemester(DummyData.semesterMinimalMentor),
        ),
        findsOneWidget,
      );
      final bar = find.byType(BarAksiBawah);
      final kembali = find.descendant(
        of: bar,
        matching: find.widgetWithText(FilledButton, ProfilStrings.kembali),
      );
      final cari = find.descendant(
        of: bar,
        matching: find.widgetWithText(TextButton, AppStrings.cariSirkel),
      );
      expect(
        tester.getRect(cari).top,
        greaterThanOrEqualTo(tester.getRect(kembali).bottom),
      );
      await tester.tap(cari);
      await tester.pumpAndSettle();
      expect(find.byType(PengajuanMentorScreen), findsNothing);
      expect(shell.indexAktif, MainShell.tabJelajah);
    });

    testWidgets('memenuhi semuanya: formulir, dialog verifikasi, lalu pilih '
        'mata kuliah, sama seperti dulu', (tester) async {
      masukSebagaiKakakTingkat();
      final data = DummyData.akademikAktif();
      expect(AuthProvider.periksaSyaratMentor(data), (
        semester: true,
        ipk: true,
        nilai: true,
      ));
      await pasangShellR23(tester);
      await ketuk(tester, find.text(ProfilStrings.jadiMentor));
      expect(find.text(ProfilStrings.belumMemenuhiJudul), findsNothing);
      await isiDataPengajuan(tester);
      await ketuk(
        tester,
        find.widgetWithText(FilledButton, ProfilStrings.kirimData),
      );
      expect(find.text(ProfilStrings.pilihJudul), findsWidgets);
    });

    testWidgets('Panduan: langkah mentor untuk Nadia juga langsung hasilnya', (
      tester,
    ) async {
      final shell = await pasangShellR23(tester);
      Navigator.of(shell.context).pushNamed(AppRoutes.panduan);
      await tester.pumpAndSettle();
      expect(find.byType(PanduanScreen), findsOneWidget);
      for (var i = 1; i < PengaturanStrings.langkahPanduanIsi.length; i++) {
        await tester.tap(
          find.widgetWithText(FilledButton, PengaturanStrings.berikutnya),
        );
        await tester.pumpAndSettle();
      }
      await tester.tap(
        find.text(PengaturanStrings.cobaSekarang).hitTestable().first,
      );
      await tester.pumpAndSettle();
      expect(shell.indexAktif, MainShell.tabProfil);
      periksaHasilR23('Panduan');
    });
  });

  group('Iterasi 9 (9-R24): avatar yang bisa diganti', () {
    const kucing = 'assets/avatars/kucing.png';
    const rubah = 'assets/avatars/rubah.png';
    final sheet = find.byType(PilihAvatarSheet);
    final aksi = find.byKey(BannerKabar.kunciAksi);
    final panel = find.byKey(BannerKabar.kunciSapaan);

    Future<void> pasangR24(
      WidgetTester tester,
      Widget halaman, {
      bool sudahMasuk = true,
      Size ukuran = const Size(360, 800),
      ThemeMode mode = ThemeMode.light,
    }) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      _aturLayarUji(tester, ukuran);
      addTearDown(tester.view.reset);
      final kunci = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        pasangDenganProvider(
          sudahMasuk: sudahMasuk,
          MaterialApp(
            navigatorKey: kunci,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: mode,
            routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
            builder: BannerKabar.builder(kunci),
            home: halaman,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> bongkarR24(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    NavigatorState navigatorR24(WidgetTester tester) =>
        tester.state<NavigatorState>(find.byType(Navigator).first);

    PengaturanProvider pengaturanR24(WidgetTester tester) =>
        navigatorR24(tester).context.read<PengaturanProvider>();

    /// Ubin di kisi yang dibacakan sebagai [nama].
    Finder ubinR24(String nama, {bool? terpilih}) => find.descendant(
      of: sheet,
      matching: find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.label == nama &&
            (terpilih == null || w.properties.selected == terpilih),
      ),
    );

    Finder tombolR24(String teks) => find.descendant(
      of: sheet,
      matching: find.widgetWithText(FilledButton, teks),
    );

    /// Avatar setiap orang yang terpasang (juga di tab yang tertutup).
    Map<String, Set<String>> avatarR24(WidgetTester tester, [Finder? di]) {
      final semua = find.byType(UserAvatar, skipOffstage: false);
      final hasil = <String, Set<String>>{};
      for (final a in tester.widgetList<UserAvatar>(
        di == null ? semua : find.descendant(of: di, matching: semua),
      )) {
        final nama = a.nama;
        if (nama != null) (hasil[nama] ??= {}).add(a.imagePath);
      }
      return hasil;
    }

    test('12 avatar: berkasnya ada, 300×300, bernama, dan tidak ada yang '
        'sama', () {
      const daftar = AppAssets.avatarPilihan;
      expect(daftar, hasLength(12));
      expect({for (final a in daftar) a.path}, hasLength(12));
      expect({for (final a in daftar) a.nama}, hasLength(12));
      for (final (:path, :nama) in daftar) {
        expect(nama.trim(), isNotEmpty);
        final isi = File(path).readAsBytesSync();
        // IHDR: lebar & tinggi PNG di bita 16–23.
        int angka(int awal) =>
            (isi[awal] << 24) |
            (isi[awal + 1] << 16) |
            (isi[awal + 2] << 8) |
            isi[awal + 3];
        expect((angka(16), angka(20)), (300, 300), reason: path);
      }
    });

    test('disimpan per akun: keluar lalu masuk lagi tetap sama, juga setelah '
        'akun lain masuk; nama mengikuti aturan yang sama', () async {
      final auth = AuthProvider(sudahMasuk: true, jedaProses: Duration.zero);
      Future<void> masuk(AppUser akun) async {
        auth.keluar();
        expect(
          await auth.masuk(akun.email, DummyData.kataSandiContoh),
          HasilMasuk.berhasil,
        );
      }

      expect(auth.fotoAsal, AppAssets.avatarNadia);
      auth
        ..ubahAvatar(kucing)
        ..ubahNama('Nadia Baru');
      await masuk(AkunData.dimas);
      expect(auth.pengguna!.avatar, AppAssets.avatarDimas);
      expect(auth.pengguna!.nama, AkunData.dimas.nama);
      auth.ubahAvatar('');

      await masuk(AkunData.nadia);
      expect(auth.pengguna!.avatar, kucing);
      expect(auth.pengguna!.nama, 'Nadia Baru');
      // Foto asalnya tetap bisa dipilih lagi.
      expect(auth.fotoAsal, AppAssets.avatarNadia);
      await masuk(AkunData.dimas);
      expect(auth.pengguna!.avatar, isEmpty);
      auth.dispose();
    });

    test(
      'nama & avatar baru: SirkelProvider ikut memberi tahu sekali; hal lain '
      'dan ganti akun tidak',
      () {
        final auth = AuthProvider(sudahMasuk: true, jedaProses: Duration.zero);
        final sirkel = SirkelProvider()..auth = auth;
        var kali = 0;
        sirkel.addListener(() => kali++);
        auth.ubahAvatar(kucing);
        expect(kali, 1);
        expect(
          sirkel
              .cari('s1')!
              .anggota
              .singleWhere((a) => a.id == AkunData.nadia.id)
              .avatar,
          kucing,
        );
        auth.ubahNama('Nadia Baru');
        expect(kali, 2);
        auth
          ..segarkan()
          ..keluar();
        expect(kali, 2);
        sirkel.dispose();
        auth.dispose();
      },
    );

    testWidgets(
      'berubah di semua tempatnya tanpa membuka ulang: keempat tab, '
      'Drawer, kartu & Detail sirkel, kursi, kartu mentor; orang lain tetap',
      (tester) async {
        for (final akun in const [AkunData.nadia, AkunData.raka]) {
          DummyData.resetUntukTes();
          DummyData.aktifkanAkunUntukTes(akun.email);
          await pasangR24(tester, const MainShell());
          final shell = tester.state<MainShellState>(find.byType(MainShell));
          for (final tab in const [
            MainShell.tabJelajah,
            MainShell.tabMateri,
            MainShell.tabProfil,
            MainShell.tabBeranda,
          ]) {
            shell.pindahTab(tab);
            await tester.pumpAndSettle();
          }
          final sebelum = avatarR24(tester);
          expect(sebelum[akun.nama], {akun.avatar});
          expect(sebelum.length, greaterThan(3));

          authDari(tester).ubahAvatar(kucing);
          await tester.pumpAndSettle();
          final sesudah = avatarR24(tester);
          expect(sesudah[akun.nama], {kucing});
          for (final MapEntry(key: nama, value: avatar) in sebelum.entries) {
            if (nama == akun.nama) continue;
            expect(sesudah[nama], avatar, reason: nama);
          }

          await tester.tap(find.byTooltip(ShellStrings.menu).first);
          await tester.pumpAndSettle();
          expect(avatarR24(tester, find.byType(NavigationDrawer)), {
            akun.nama: {kucing},
          });
          navigatorR24(tester).pop();
          await tester.pumpAndSettle();

          // s1: Raka mentornya, Nadia anggotanya.
          navigatorR24(tester)
              .pushNamed(AppRoutes.detailSirkel, arguments: 's1');
          await tester.pumpAndSettle();
          await _gulirSampaiUjungR(tester);
          final diDetail = avatarR24(tester, find.byType(DetailSirkelScreen));
          expect(diDetail[akun.nama], {kucing}, reason: akun.nama);
          expect(diDetail[AkunData.sinta.nama], {AkunData.sinta.avatar});
          expect(tester.takeException(), isNull);
          await bongkarR24(tester);
        }
      },
    );

    testWidgets('sheetnya: 4 kolom berisi 12 avatar, foto asal (bila ada), dan '
        'inisial; yang dipakai berbingkai & bercentang; "Tutup" menjadi '
        '"Simpan" setelah dipilih', (tester) async {
      final semantik = tester.ensureSemantics();
      for (final (akun, banyak) in const [
        (AkunData.nadia, 14),
        (AkunData.kakakTingkat, 13),
      ]) {
        DummyData.resetUntukTes();
        DummyData.aktifkanAkunUntukTes(akun.email);
        await pasangR24(
          tester,
          const MainShell(initialIndex: MainShell.tabProfil),
        );
        final avatar = find.byKey(ProfilScreen.kunciAvatar);
        expect(tester.getSize(avatar).shortestSide, greaterThanOrEqualTo(48));
        expect(
          find.descendant(of: avatar, matching: find.byType(LencanaPensil)),
          findsOneWidget,
        );
        expect(
          tester.getSemantics(avatar).getSemanticsData().label,
          contains(ProfilStrings.ubahAvatar),
        );
        await ketuk(tester, avatar);
        expect(sheet, findsOneWidget);

        final ubin = find.descendant(
          of: find.byType(GridView),
          matching: find.byType(InkWell),
        );
        expect(ubin, findsNWidgets(banyak));
        final kiri = <int>{};
        for (final e in ubin.evaluate()) {
          final kotak = tester.getRect(find.byWidget(e.widget));
          expect(kotak.shortestSide, greaterThanOrEqualTo(48));
          kiri.add(kotak.left.round());
        }
        expect(kiri, hasLength(4));
        for (final a in AppAssets.avatarPilihan) {
          expect(ubinR24(a.nama), findsOneWidget, reason: a.nama);
        }
        final awal = akun.avatar.isEmpty
            ? ProfilStrings.inisialNama
            : ProfilStrings.fotoAsal;
        expect(ubinR24(ProfilStrings.inisialNama), findsOneWidget);
        expect(
          ubinR24(ProfilStrings.fotoAsal),
          akun.avatar.isEmpty ? findsNothing : findsOneWidget,
        );
        expect(ubinR24(awal, terpilih: true), findsOneWidget);
        expect(find.byKey(PilihAvatarSheet.kunciBingkai), findsOneWidget);
        expect(tombolR24(ProfilStrings.tutup), findsOneWidget);

        String pratinjau() => tester
            .widget<UserAvatar>(
              find.descendant(
                of: find.byKey(PilihAvatarSheet.kunciPratinjau),
                matching: find.byType(UserAvatar),
              ),
            )
            .imagePath;
        await ketuk(tester, ubinR24('Kucing'));
        expect(pratinjau(), kucing);
        expect(ubinR24('Kucing', terpilih: true), findsOneWidget);
        expect(ubinR24(awal, terpilih: false), findsOneWidget);
        expect(find.byKey(PilihAvatarSheet.kunciBingkai), findsOneWidget);
        // Belum berlaku sebelum disimpan.
        expect(authDari(tester).pengguna!.avatar, akun.avatar);
        expect(tombolR24(ProfilStrings.simpan), findsOneWidget);
        await ketuk(tester, ubinR24(awal));
        expect(tombolR24(ProfilStrings.tutup), findsOneWidget);
        await tester.tap(tombolR24(ProfilStrings.tutup));
        await tester.pumpAndSettle();
        expect(sheet, findsNothing);
        expect(aksi, findsNothing);
        expect(authDari(tester).pengguna!.avatar, akun.avatar);
        await bongkarR24(tester);
      }
      semantik.dispose();
    });

    testWidgets('"Simpan": avatarnya berganti dan maskot mengabarkannya; dari '
        'Profil dan dari sheet Ubah profil; inisial juga bisa dipilih', (
      tester,
    ) async {
      await pasangR24(
        tester,
        const MainShell(initialIndex: MainShell.tabProfil),
      );
      Future<void> pilih(String nama) async {
        await ketuk(tester, ubinR24(nama));
        await tester.tap(tombolR24(ProfilStrings.simpan));
        await tester.pump();
        await tester.pump(AppMotion.pulau);
        expect(
          find.descendant(
            of: aksi,
            matching: find.text(ProfilStrings.avatarDiperbarui),
          ),
          findsOneWidget,
        );
        await tester.pump(AppMotion.pulauAksi);
        await tester.pumpAndSettle();
        expect(sheet, findsNothing);
        expect(aksi, findsNothing);
      }

      String diProfil() => tester
          .widget<UserAvatar>(
            find.descendant(
              of: find.byKey(ProfilScreen.kunciAvatar),
              matching: find.byType(UserAvatar),
            ),
          )
          .imagePath;

      await ketuk(tester, find.byKey(ProfilScreen.kunciAvatar));
      await pilih('Kucing');
      expect(diProfil(), kucing);

      await ketuk(tester, find.text(ProfilStrings.ubahProfil));
      final baris = find.widgetWithText(ListTile, ProfilStrings.ubahAvatar);
      await ketuk(tester, baris);
      expect(ubinR24('Kucing', terpilih: true), findsOneWidget);
      await pilih('Rubah');
      // Sheet Ubah profilnya masih terbuka dan sudah menampilkan yang baru.
      expect(
        tester
            .widget<UserAvatar>(
              find.descendant(of: baris, matching: find.byType(UserAvatar)),
            )
            .imagePath,
        rubah,
      );
      await ketuk(tester, baris);
      await pilih(ProfilStrings.inisialNama);
      navigatorR24(tester).pop();
      await tester.pumpAndSettle();
      expect(diProfil(), isEmpty);
      expect(tester.takeException(), isNull);
      await bongkarR24(tester);
    });

    /// Akun yang baru mendaftar, di Beranda dengan kartu sambutan turnya.
    Future<void> akunBaruR24(WidgetTester tester, {bool maskot = true}) async {
      DummyData.resetUntukTes();
      await pasangR24(tester, const Scaffold(), sudahMasuk: false);
      pengaturanR24(tester).aturMaskot(maskot);
      final auth = authDari(tester);
      final daftar = auth.daftar(
        nama: 'Uji Informatika',
        nim: '241100123',
        email: 'ti2024.uji@kampus.ac.id',
        kataSandi: 'rahasia1',
      );
      await tester.pump(auth.jedaProses);
      expect(await daftar, HasilDaftar.berhasil);
      navigatorR24(tester).pushReplacementNamed(AppRoutes.home);
      await tester.pumpAndSettle();
      expect(auth.akunBaru, isTrue);
      expect(find.text(TurStrings.sambutanJudul), findsOneWidget);
      expect(panel, findsNothing);
    }

    Finder diPanelR24(String teks) =>
        find.descendant(of: panel, matching: find.text(teks));

    testWidgets('akun baru: tur dilewati → panel "Mau pilih avatarmu dulu?" '
        'sekali, SnackBarnya tetap; "Pilih avatar" membuka sheetnya; tur '
        'diputar ulang & masuk lagi → tidak ditawarkan', (tester) async {
      await akunBaruR24(tester);
      await tester.tap(find.text(TurStrings.lewati));
      await tester.pumpAndSettle();
      expect(diPanelR24(MaskotStrings.tawaranAvatar), findsOneWidget);
      expect(diPanelR24(MaskotStrings.nantiSaja), findsOneWidget);
      expect(find.text(TurStrings.turDilewati), findsOneWidget);
      expect(KendaliMaskot.bersama.kartuTerbuka, isTrue);

      await tester.tap(diPanelR24(MaskotStrings.pilihAvatar));
      await tester.pumpAndSettle();
      expect(panel, findsNothing);
      expect(sheet, findsOneWidget);
      // Akun baru belum punya foto: inisialnya yang terpilih.
      expect(
        ubinR24(ProfilStrings.inisialNama, terpilih: true),
        findsOneWidget,
      );
      expect(ubinR24(ProfilStrings.fotoAsal), findsNothing);
      await ketuk(tester, ubinR24('Rubah'));
      await tester.tap(tombolR24(ProfilStrings.simpan));
      await tester.pumpAndSettle();
      final auth = authDari(tester);
      expect(auth.pengguna!.avatar, rubah);
      await tester.pump(AppMotion.pulauAksi);
      await tester.pumpAndSettle();

      final shell = tester.state<MainShellState>(find.byType(MainShell));
      mulaiTur(shell.context, shell: shell);
      await tester.pumpAndSettle();
      await tester.tap(find.text(TurStrings.lewati));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      expect(panel, findsNothing);

      // Alur keluar_akun.dart & masuk_screen.dart: MainShell lama dibuang dulu,
      // karena dua MainShell sekaligus berarti GlobalKey TurKunci kembar.
      navigatorR24(tester)
          .pushNamedAndRemoveUntil(AppRoutes.masuk, (_) => false);
      auth.keluar();
      await tester.pumpAndSettle();
      expect(find.byType(MainShell, skipOffstage: false), findsNothing);
      final masuk = auth.masuk('ti2024.uji@kampus.ac.id', 'rahasia1');
      await tester.pump(auth.jedaProses);
      expect(await masuk, HasilMasuk.berhasil);
      navigatorR24(tester)
          .pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
      await tester.pumpAndSettle();
      expect(find.byType(MainShell), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(panel, findsNothing);
      expect(auth.pengguna!.avatar, rubah);
      await bongkarR24(tester);
    });

    testWidgets(
      'akun baru: "Mulai belajar" juga menawarkan; "Nanti saja" hanya '
      'menutupnya; maskot dimatikan → tidak ada tawaran',
      (tester) async {
        await akunBaruR24(tester);
        await tester.tap(find.text(TurStrings.mulaiTur));
        await tester.pumpAndSettle();
        for (var ke = 1; ke <= jumlahLangkahTur; ke++) {
          await majuLangkahTur(tester, ke);
          expect(panel, findsNothing, reason: 'langkah $ke');
        }
        await ketuk(tester, find.text(TurStrings.mulaiBelajar));
        expect(diPanelR24(MaskotStrings.tawaranAvatar), findsOneWidget);
        await tester.tap(diPanelR24(MaskotStrings.nantiSaja));
        await tester.pumpAndSettle();
        expect(panel, findsNothing);
        expect(sheet, findsNothing);
        expect(authDari(tester).pengguna!.avatar, isEmpty);

        await akunBaruR24(tester, maskot: false);
        await tester.tap(find.text(TurStrings.lewati));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 2));
        expect(panel, findsNothing);
        expect(find.text(TurStrings.turDilewati), findsOneWidget);
        // Dinyalakan setelahnya: tawarannya tidak menyusul.
        pengaturanR24(tester).aturMaskot(true);
        await tester.pumpAndSettle();
        expect(panel, findsNothing);
        await bongkarR24(tester);
      },
    );

    testWidgets('sheetnya di 360×800 & 915×412, terang & gelap; tombolnya '
        'selalu terlihat', (tester) async {
      for (final ukuran in const [Size(360, 800), _hpLandscape]) {
        for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
          final alasan = '$ukuran ${mode.name}';
          await pasangR24(
            tester,
            const MainShell(initialIndex: MainShell.tabProfil),
            ukuran: ukuran,
            mode: mode,
          );
          await ketuk(tester, find.byKey(ProfilScreen.kunciAvatar));
          await ketuk(tester, ubinR24(ProfilStrings.inisialNama));
          final tombol = tester.getRect(tombolR24(ProfilStrings.simpan));
          expect(
            tombol.bottom,
            lessThanOrEqualTo(ukuran.height),
            reason: alasan,
          );
          expect(tester.takeException(), isNull, reason: alasan);
        }
      }
      await bongkarR24(tester);
    });
  });

  // 9-R4 (A1): grup font besar PALING AKHIR file, karena font aplikasi yang
  // dimuat berlaku untuk test sesudahnya dalam isolate yang sama.
  group('Iterasi 9 (9-R4): font besar', () {
    // 9-R13: diukur dengan font aplikasi, karena font test jauh lebih lebar.
    testWidgets('Onboarding 360, skala 1,0: deskripsi paling banyak 3 baris', (
      tester,
    ) async {
      await _muatFontAplikasiR(tester);
      await _ujiRender(
        tester,
        () => const OnboardingScreen(),
        daftarUkuran: const [Size(360, 800)],
        siapkan: (tester) async {
          for (final (i, deskripsi) in const [
            OnboardingStrings.deskripsi1,
            OnboardingStrings.deskripsi2,
            OnboardingStrings.deskripsi3,
          ].indexed) {
            if (i > 0) {
              await tester.tap(find.text(OnboardingStrings.lanjut));
              await tester.pumpAndSettle();
            }
            final teks = find.text(deskripsi);
            final gaya = tester.widget<Text>(teks).style!;
            final baris = gaya.fontSize! * gaya.height!;
            expect(
              tester.getSize(teks).height,
              lessThanOrEqualTo(baris * 3 + 1),
              reason: deskripsi,
            );
          }
        },
      );
    });

    testWidgets('Masuk & Daftar', (tester) async {
      await _ujiFontBesarR(tester, 'Masuk', () => const MasukScreen());
      await _ujiFontBesarR(
        tester,
        'Daftar',
        () => const DaftarScreen(),
        siapkan: _gulirSampaiUjungR,
      );
    });

    testWidgets('Profil peserta: lencana & kartu Jadi mentor', (tester) async {
      await _ujiFontBesarR(
        tester,
        'Profil peserta',
        () => const ProfilScreen(),
        siapkan: (tester) async {
          expect(find.text(ProfilStrings.ajakanMentorJudul), findsOneWidget);
          await _gulirSampaiUjungR(tester);
        },
      );
    });

    testWidgets('9-R24: sheet Pilih avatar, dari Profil & Ubah profil', (
      tester,
    ) async {
      await _ujiFontBesarR(
        tester,
        'Pilih avatar',
        () => const ProfilScreen(),
        siapkan: (tester) async {
          await ketuk(tester, find.byKey(ProfilScreen.kunciAvatar));
          // Semuanya: yang terakhir kisinya, yang tidak bergulir sendiri.
          await _gulirSampaiUjungR(tester);
          expect(
            find.widgetWithText(FilledButton, ProfilStrings.tutup),
            findsOneWidget,
          );
        },
      );
      await _ujiFontBesarR(
        tester,
        'Ubah profil',
        () => const ProfilScreen(),
        siapkan: (tester) async {
          await ketuk(tester, find.text(ProfilStrings.ubahProfil));
          await _gulirSampaiUjungR(tester, terakhir: true);
          expect(find.text(ProfilStrings.ubahAvatar), findsOneWidget);
        },
      );
    });

    testWidgets('Profil mentor: kartu status & "Memandu N sirkel mendatang"', (
      tester,
    ) async {
      await _ujiFontBesarR(
        tester,
        'Profil mentor',
        () => const ProfilScreen(),
        sebelum: () => DummyData.aktifkanAkunUntukTes(AkunData.raka.email),
        siapkan: (tester) async {
          expect(
            find.text(
              ProfilStrings.memanduSirkel(
                DummyData.jumlahSirkelDipanduMendatang(AkunData.raka.id),
              ),
            ),
            findsOneWidget,
          );
          await _gulirSampaiUjungR(tester);
        },
      );
      // Pengajuan masih ditinjau: label peran "Sedang ditinjau".
      await _ujiFontBesarR(
        tester,
        'Profil sedang ditinjau',
        () => const ProfilScreen(),
        sebelum: () {
          masukSebagaiKakakTingkat();
          AuthProvider().ajukanMentor(['Kalkulus I']);
        },
      );
    });

    testWidgets('sheet Semua lencana & detail lencana dengan tombol aksi', (
      tester,
    ) async {
      await _ujiFontBesarR(
        tester,
        'Semua lencana',
        () => const ProfilScreen(),
        siapkan: (tester) async {
          await ketuk(tester, find.text(ProfilStrings.semua));
          await _gulirSampaiUjungR(tester, terakhir: true);
        },
      );
      await _ujiFontBesarR(
        tester,
        'Detail lencana belum didapat',
        () => const ProfilScreen(),
        siapkan: (tester) async {
          await ketuk(
            tester,
            find
                .byWidgetPredicate(
                  (w) => w is LencanaItem && !w.progres.didapat,
                )
                .first,
          );
          // Lencana belum didapat: "Tinggal N lagi" + satu tombol aksi.
          expect(find.textContaining('Tinggal '), findsOneWidget);
          expect(
            find.descendant(
              of: find.byType(BottomSheet),
              matching: find.byWidgetPredicate((w) => w is OutlinedButton),
            ),
            findsOneWidget,
          );
        },
      );
    });

    testWidgets('pengajuan mentor: tahap 1, hasil, tahap 2', (tester) async {
      PengajuanMentorScreen layar() => const PengajuanMentorScreen(
        lamaUnggah: Duration(milliseconds: 10),
        lamaVerifikasi: Duration(milliseconds: 10),
      );
      Future<void> kirimData(WidgetTester tester) async {
        await isiDataPengajuan(tester);
        await ketuk(
          tester,
          find.widgetWithText(FilledButton, ProfilStrings.kirimData),
        );
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pumpAndSettle();
      }

      await _ujiFontBesarR(
        tester,
        'Pengajuan tahap 1',
        layar,
        sebelum: masukSebagaiKakakTingkat,
        siapkan: _gulirSampaiUjungR,
      );
      await _ujiFontBesarR(
        tester,
        'Pengajuan hasil',
        layar,
        siapkan: (tester) async {
          expect(find.text(ProfilStrings.belumMemenuhiJudul), findsOneWidget);
          await _gulirSampaiUjungR(tester);
        },
      );
      await _ujiFontBesarR(
        tester,
        'Pengajuan tahap 2',
        layar,
        sebelum: masukSebagaiKakakTingkat,
        siapkan: (tester) async {
          await kirimData(tester);
          expect(find.text(ProfilStrings.pilihJudul), findsWidgets);
          await _gulirSampaiUjungR(tester);
        },
      );
    });

    testWidgets('Simpanan: tab Sirkel (dengan sirkel dibatalkan) & Materi', (
      tester,
    ) async {
      void siapkanSimpanan() {
        // Raka (mentor s1) membatalkan s1; Nadia menyimpan s1 & s2.
        DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
        expect(DummyData.batalkanSirkel('s1'), HasilBatal.berhasil);
        DummyData.aktifkanAkunUntukTes(AkunData.nadia.email);
        DummyData.toggleSimpanSirkel('s1');
        DummyData.toggleSimpanSirkel('s2');
        DummyData.toggleSimpanMateri('m1');
      }

      await _ujiFontBesarR(
        tester,
        'Simpanan sirkel',
        () => const SimpananScreen(),
        sebelum: siapkanSimpanan,
        siapkan: (tester) async {
          expect(labelStatus(SirkelStrings.dibatalkan), findsOneWidget);
        },
      );
      await _ujiFontBesarR(
        tester,
        'Simpanan materi',
        () => const SimpananScreen(),
        sebelum: siapkanSimpanan,
        siapkan: (tester) => ketuk(tester, find.byType(Tab).last),
      );
    });

    testWidgets('kartu tur: langkah lihat & langkah tab', (tester) async {
      await _ujiFontBesarR(
        tester,
        'Tur',
        () => const MainShell(),
        siapkan: (tester) async {
          final shell = tester.state<MainShellState>(find.byType(MainShell));
          // Tidak di-await: Future selesai saat tur ditutup.
          mulaiTur(shell.context, shell: shell);
          await tester.pumpAndSettle();
          expect(find.text(TurStrings.sambutanJudul), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tester.tap(find.text(TurStrings.mulaiTur));
          await tester.pumpAndSettle();
          for (var ke = 1; ke <= jumlahLangkahTur; ke++) {
            expect(tester.takeException(), isNull);
            await majuLangkahTur(tester, ke);
          }
          expect(find.text(TurStrings.ringkasanJudul), findsOneWidget);
        },
      );
    });

    // 9-R20: yang empat letaknya sudah cukup tidak berubah; selain itu lubangnya
    // yang dipotong, bukan ditutupi.
    testWidgets('kartu tur tidak pernah menutupi sorotannya: 8 langkah × 4 '
        'ukuran × skala 1,0 & 1,3 × peserta & mentor', (tester) async {
      await _muatFontAplikasiR(tester);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.view.reset);
      for (final ukuran in _ukuranRender) {
        for (final skala in const [1.0, _skalaFontBesarR]) {
          for (final mentor in const [false, true]) {
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump();
            DummyData.resetUntukTes();
            if (mentor) {
              DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
            }
            _aturLayarUji(tester, ukuran);
            tester.platformDispatcher.textScaleFactorTestValue = skala;
            await tester.pumpWidget(
              pasangDenganProvider(
                MaterialApp(theme: AppTheme.light(), home: const MainShell()),
              ),
            );
            await tester.pumpAndSettle();
            final shell = tester.state<MainShellState>(find.byType(MainShell));
            mulaiTur(shell.context, shell: shell);
            await tester.pumpAndSettle();
            await tester.tap(find.text(TurStrings.mulaiTur));
            await tester.pumpAndSettle();
            final layar = Offset.zero & ukuran;
            final padding = tester.view.padding;
            final aman = Rect.fromLTRB(
              0,
              padding.top,
              ukuran.width,
              ukuran.height - padding.bottom,
            );
            bool memuat(Rect luar, Rect dalam) =>
                luar.inflate(0.01).contains(dalam.topLeft) &&
                luar.inflate(0.01).contains(dalam.bottomRight);

            for (var ke = 1; ke <= jumlahLangkahTur; ke++) {
              final alasan =
                  '$ukuran, skala $skala, mentor $mentor, langkah $ke';
              final asli = sorotanAsliTur(tester)!;
              final lubang = lubangSorotanTur(tester)!;
              final kartu = kartuLangkahTur(tester, ke);
              expect(kartu.overlaps(lubang), isFalse, reason: alasan);
              expect(memuat(layar, lubang), isTrue, reason: alasan);
              expect(memuat(aman, kartu), isTrue, reason: alasan);
              final tab = langkahTabTurUji.contains(ke);
              final lama = _letakKartuLama(
                asli,
                kartu.size,
                layar: ukuran,
                aman: aman,
                panah: !tab
                    ? null
                    : ukuran.width < 600
                    ? Axis.vertical
                    : Axis.horizontal,
              );
              if (tab) {
                expect(lama, isNotNull, reason: alasan);
              } else {
                expect(lubang.width, greaterThanOrEqualTo(48), reason: alasan);
                expect(lubang.height, greaterThanOrEqualTo(48), reason: alasan);
              }
              if (lama != null) {
                expect(lubang, asli, reason: alasan);
                expect(
                  (kartu.topLeft - lama).distance,
                  lessThan(0.01),
                  reason: '$alasan: ${kartu.topLeft}, seharusnya $lama',
                );
              }
              expect(tester.takeException(), isNull, reason: alasan);
              await majuLangkahTur(tester, ke);
            }
          }
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    // 9-R16: maskotnya menempati ruang kosong di kartu, jadi kartunya tidak lebih
    // tinggi. 9-R20: dengan maupun tanpa maskot tidak menutupi sorotannya.
    testWidgets(
      'kartu tur bermaskot: setinggi tanpa maskot, dan keduanya tidak '
      'menutupi sorotannya',
      (tester) async {
        await _muatFontAplikasiR(tester);
        tester.platformDispatcher.textScaleFactorTestValue = _skalaFontBesarR;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        addTearDown(tester.view.reset);
        for (final ukuran in _ukuranFontBesarR) {
          final tinggi = <bool, List<double>>{false: [], true: []};
          for (final maskot in const [false, true]) {
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump();
            DummyData.resetUntukTes();
            _aturLayarUji(tester, ukuran);
            await tester.pumpWidget(
              pasangDenganProvider(
                MaterialApp(theme: AppTheme.light(), home: const MainShell()),
              ),
            );
            await tester.pumpAndSettle();
            final shell = tester.state<MainShellState>(find.byType(MainShell));
            shell.context.read<PengaturanProvider>().aturMaskot(maskot);
            await tester.pumpAndSettle();
            mulaiTur(shell.context, shell: shell);
            await tester.pumpAndSettle();
            await tester.tap(find.text(TurStrings.mulaiTur));
            await tester.pumpAndSettle();
            for (var ke = 1; ke <= jumlahLangkahTur; ke++) {
              final kartu = kartuLangkahTur(tester, ke);
              tinggi[maskot]!.add(kartu.height);
              expect(
                kartu.overlaps(lubangSorotanTur(tester)!),
                isFalse,
                reason: '$ukuran, maskot $maskot, langkah $ke',
              );
              await majuLangkahTur(tester, ke);
            }
          }
          for (var i = 0; i < jumlahLangkahTur; i++) {
            expect(
              tinggi[true]![i],
              closeTo(tinggi[false]![i], 0.5),
              reason: '$ukuran, langkah ${i + 1}',
            );
          }
        }
      },
    );

    // 9-R6 (V3): teks penting tidak terpotong di huruf besar.
    // 9-R8: kartu mode & label jam ("Mulai", "Selesai") juga utuh.
    testWidgets('kartu mode, label jam & teks pil SDG 4 tidak terpotong', (
      tester,
    ) async {
      await _ujiFontBesarR(
        tester,
        'Kartu mode & jam',
        () => const PengajuanMentorScreen(),
        sebelum: masukSebagaiKakakTingkat,
        siapkan: (tester) async {
          for (final label in [
            ProfilStrings.modeOnline,
            ProfilStrings.modeOffline,
            ProfilStrings.modeKeduanya,
            ProfilStrings.jamMulai,
            ProfilStrings.jamSelesai,
          ]) {
            expect(_terpotongR96(tester, find.text(label)), isFalse);
          }
        },
      );
      await _ujiFontBesarR(
        tester,
        'Splash',
        () => const SplashScreen(),
        siapkan: (tester) async {
          final teks = find.text(AppStrings.sdgLabel);
          expect(_terpotongR96(tester, teks), isFalse);
          // 9-R13: satu baris (labelLarge 20 × 1,3), dan tidak dikecilkan
          // FittedBox: lebarnya di layar sama dengan lebar teksnya.
          expect(
            tester.getSize(teks).height,
            lessThanOrEqualTo(20 * _skalaFontBesarR + 1),
          );
          expect(
            tester.getRect(teks).width,
            closeTo(tester.getSize(teks).width, 0.5),
          );
        },
      );
      // Skala 1,0 di lebar 360: satu baris.
      tester.platformDispatcher.textScaleFactorTestValue = 1;
      await _ujiRender(
        tester,
        () => const SplashScreen(),
        daftarUkuran: const [Size(360, 800)],
        siapkan: (tester) async {
          expect(
            tester.getSize(find.text(AppStrings.sdgLabel)).height,
            lessThanOrEqualTo(21),
          );
        },
      );
    });

    testWidgets('9-R22: kartu Masuk di tengah layar 360×800, tautannya '
        'terlihat tanpa menggulir; keyboard terbuka → di atas', (tester) async {
      await _muatFontAplikasiR(tester);
      await _ujiRender(
        tester,
        () => const MasukScreen(),
        daftarUkuran: const [Size(360, 800)],
        siapkan: (tester) async {
          final kartu = find.ancestor(
            of: find.byType(Form),
            matching: find.byType(KacaBuram),
          );
          final gulir = tester
              .state<ScrollableState>(
                find.ancestor(of: kartu, matching: find.byType(Scrollable)),
              )
              .position;
          expect(gulir.maxScrollExtent, 0);
          expect(tester.getCenter(kartu).dy, closeTo(400, 0.5));

          final tautan = tester.getRect(find.byType(TautanAkun));
          final teks = tester.getRect(
            find.descendant(
              of: find.byType(TautanAkun),
              matching: find.byType(RichText),
            ),
          );
          final tombol = tester.getRect(
            find.widgetWithText(FilledButton, AuthStrings.masuk),
          );
          expect(tautan.bottom, lessThan(800 - _paddingSistem));
          expect(teks.top - tombol.bottom, closeTo(AppSizes.m, 0.5));
          expect(teks.center.dx, closeTo(180, 0.5));

          _aturKeyboardTiruan(tester);
          await tester.pumpAndSettle();
          expect(
            tester.getRect(kartu).top,
            closeTo(_paddingSistem + AppSizes.pagePadding, 0.5),
          );
          tester.view.resetViewInsets();
          await tester.pumpAndSettle();
        },
      );
    });

    testWidgets('9-R22: area ketuk tautannya setinggi 48, tetapi hanya di atas '
        '& bawah kata "Daftar"', (tester) async {
      await _muatFontAplikasiR(tester);
      _aturLayarUji(tester, const Size(360, 800));
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final skala in const [1.0, _skalaFontBesarR]) {
        tester.platformDispatcher.textScaleFactorTestValue = skala;
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              home: const MasukScreen(),
              routes: {AppRoutes.daftar: (_) => const DaftarScreen()},
            ),
            sudahMasuk: false,
          ),
        );
        await tester.pumpAndSettle();
        await Scrollable.ensureVisible(
          tester.element(find.byType(TautanAkun)),
          alignment: 0.5,
        );
        await tester.pumpAndSettle();
        final tautan = tester.getRect(find.byType(TautanAkun));
        final teks = tester.getRect(
          find.descendant(
            of: find.byType(TautanAkun),
            matching: find.byType(RichText),
          ),
        );
        expect(tautan.height, 48, reason: 'skala $skala');
        // Jauh di samping teksnya: tidak terjadi apa pun.
        await tester.tapAt(Offset(teks.right + 24, teks.center.dy));
        await tester.pumpAndSettle();
        expect(find.byType(DaftarScreen), findsNothing, reason: '$skala');
        // Tepi atas & tepi bawah ruang 48, di luar hurufnya.
        for (final dy in [tautan.top + 2, tautan.bottom - 2]) {
          final alasan = 'skala $skala, dy $dy';
          // Di atas & bawah "Belum punya akun?": juga tidak.
          await tester.tapAt(Offset(teks.left + 10, dy));
          await tester.pumpAndSettle();
          expect(find.byType(DaftarScreen), findsNothing, reason: alasan);
          // Tepat di atas & bawah "Daftar".
          await tester.tapAt(Offset(teks.right - 10, dy));
          await tester.pumpAndSettle();
          expect(find.byType(DaftarScreen), findsOneWidget, reason: alasan);
          tester.state<NavigatorState>(find.byType(Navigator)).pop();
          await tester.pumpAndSettle();
          expect(find.byType(DaftarScreen), findsNothing, reason: alasan);
        }
      }
    });

    testWidgets('9-R23: "Belum memenuhi syarat" & bar dua tombolnya', (
      tester,
    ) async {
      await _ujiFontBesarR(
        tester,
        'Belum memenuhi syarat',
        () => const PengajuanMentorScreen(),
        siapkan: (tester) async {
          expect(find.text(AppStrings.cariSirkel), findsOneWidget);
          for (final s in PengajuanMentorScreen.daftarSyarat(
            DummyData.akademikAktif(),
          )) {
            expect(find.text(s.teks), findsOneWidget);
          }
          await _gulirSampaiUjungR(tester);
        },
      );
    });
  });
}

/// 9-R6 (V3): true bila [teks] terpotong (melebihi maxLines atau berelipsis).
bool _terpotongR96(WidgetTester tester, Finder teks) =>
    tester.renderObject<RenderParagraph>(teks).didExceedMaxLines;
