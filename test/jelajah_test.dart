import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui show Image, ImageFilter, PictureRecorder;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/cupertino.dart' show CupertinoContextMenuAction;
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
import 'package:sirkel_mobile/core/theme/transisi_halaman.dart';
import 'package:sirkel_mobile/core/theme/warna_sirkel.dart';
import 'package:sirkel_mobile/core/utils/suara.dart';
import 'package:sirkel_mobile/data/dummy/akun_data.dart';
import 'package:sirkel_mobile/data/dummy/dummy_data.dart';
import 'package:sirkel_mobile/data/dummy/kurikulum_data.dart';
import 'package:sirkel_mobile/data/models/akun.dart';
import 'package:sirkel_mobile/data/models/notifikasi.dart';
import 'package:sirkel_mobile/data/models/pesan_singkat.dart';
import 'package:sirkel_mobile/data/dummy/sirkel_data.dart';
import 'package:sirkel_mobile/data/models/sesi.dart';
import 'package:sirkel_mobile/data/models/sirkel.dart';
import 'package:sirkel_mobile/data/util/waktu_data.dart';
import 'package:sirkel_mobile/features/beranda/beranda_screen.dart';
import 'package:sirkel_mobile/features/beranda/beranda_strings.dart';
import 'package:sirkel_mobile/features/buat_sirkel/buat_sirkel_screen.dart';
import 'package:sirkel_mobile/features/buat_sirkel/buat_sirkel_strings.dart';
import 'package:sirkel_mobile/features/jelajah/filter_sheet.dart';
import 'package:sirkel_mobile/features/jelajah/jelajah_screen.dart';
import 'package:sirkel_mobile/features/jelajah/jelajah_strings.dart';
import 'package:sirkel_mobile/features/jelajah/menu_pilihan.dart';
import 'package:sirkel_mobile/features/maskot/fakta_maskot.dart';
import 'package:sirkel_mobile/features/maskot/jadwal_fakta.dart';
import 'package:sirkel_mobile/features/maskot/maskot_strings.dart';
import 'package:sirkel_mobile/features/maskot/pintasan_maskot.dart';
import 'package:sirkel_mobile/features/materi/pembaca_materi_screen.dart';
import 'package:sirkel_mobile/features/materi/ruang_materi_screen.dart';
import 'package:sirkel_mobile/features/notifikasi/notifikasi_strings.dart';
import 'package:sirkel_mobile/features/notifikasi/widgets/banner_kabar.dart';
import 'package:sirkel_mobile/features/pengaturan/pengaturan_screen.dart';
import 'package:sirkel_mobile/features/pengaturan/pengaturan_strings.dart';
import 'package:sirkel_mobile/features/profil/pengajuan_mentor_screen.dart';
import 'package:sirkel_mobile/features/profil/profil_strings.dart';
import 'package:sirkel_mobile/features/profil/simpanan_screen.dart';
import 'package:sirkel_mobile/features/shell/kapsul_info.dart';
import 'package:sirkel_mobile/features/shell/main_shell.dart';
import 'package:sirkel_mobile/features/shell/tetesan_tab.dart';
import 'package:sirkel_mobile/features/sirkel/ajak_teman.dart';
import 'package:sirkel_mobile/features/sirkel/denah_data.dart';
import 'package:sirkel_mobile/features/sirkel/denah_painter.dart';
import 'package:sirkel_mobile/features/sirkel/denah_screen.dart';
import 'package:sirkel_mobile/features/sirkel/detail_sirkel_screen.dart';
import 'package:sirkel_mobile/features/sirkel/gabung_dialog.dart';
import 'package:sirkel_mobile/features/sirkel/profil_mentor_sheet.dart';
import 'package:sirkel_mobile/features/sirkel/simpan_sirkel.dart';
import 'package:sirkel_mobile/features/sirkel/sirkel_strings.dart';
import 'package:sirkel_mobile/features/sirkel/sirkel_waktu.dart';
import 'package:sirkel_mobile/features/sirkel/widgets/lingkaran_kursi.dart';
import 'package:sirkel_mobile/features/sirkel_saya/jadwal_util.dart';
import 'package:sirkel_mobile/features/sirkel_saya/sirkel_saya_screen.dart';
import 'package:sirkel_mobile/features/sirkel_saya/sirkel_saya_strings.dart';
import 'package:sirkel_mobile/features/sirkel_saya/widgets/sesi_sheet.dart';
import 'package:sirkel_mobile/features/tur/tur_kunci.dart';
import 'package:sirkel_mobile/routes/app_routes.dart';
import 'package:sirkel_mobile/shared/widgets/alas_kaca.dart';
import 'package:sirkel_mobile/shared/widgets/bar_aksi_bawah.dart';
import 'package:sirkel_mobile/shared/widgets/bar_mengambang.dart';
import 'package:sirkel_mobile/shared/widgets/cincin_latar.dart';
import 'package:sirkel_mobile/shared/widgets/cincin_progres.dart';
import 'package:sirkel_mobile/shared/widgets/cover_image.dart';
import 'package:sirkel_mobile/shared/widgets/empty_state.dart';
import 'package:sirkel_mobile/shared/widgets/gambar_matang.dart';
import 'package:sirkel_mobile/shared/widgets/gerak_diam.dart';
import 'package:sirkel_mobile/shared/widgets/gerak_pesan.dart';
import 'package:sirkel_mobile/shared/widgets/ikon_jam_pasir.dart';
import 'package:sirkel_mobile/shared/widgets/ikon_simpan.dart';
import 'package:sirkel_mobile/shared/widgets/info_row.dart';
import 'package:sirkel_mobile/shared/widgets/judul_besar.dart';
import 'package:sirkel_mobile/shared/widgets/kaca_buram.dart';
import 'package:sirkel_mobile/shared/widgets/kaca_cair.dart';
import 'package:sirkel_mobile/shared/widgets/kaca_isi.dart';
import 'package:sirkel_mobile/shared/widgets/kartu_kaca.dart';
import 'package:sirkel_mobile/shared/widgets/kendali_maskot.dart';
import 'package:sirkel_mobile/shared/widgets/ketuk_mengecil.dart';
import 'package:sirkel_mobile/shared/widgets/ketuk_tutup_keyboard.dart';
import 'package:sirkel_mobile/shared/widgets/konfeti.dart';
import 'package:sirkel_mobile/shared/widgets/label_status.dart';
import 'package:sirkel_mobile/shared/widgets/latar_buram.dart';
import 'package:sirkel_mobile/shared/widgets/lingkup_pintasan.dart';
import 'package:sirkel_mobile/shared/widgets/maskot_sirkel.dart';
import 'package:sirkel_mobile/shared/widgets/masuk_bertahap.dart';
import 'package:sirkel_mobile/shared/widgets/menu_kaca.dart';
import 'package:sirkel_mobile/shared/widgets/mode_badge.dart';
import 'package:sirkel_mobile/shared/widgets/momen_sukses.dart';
import 'package:sirkel_mobile/shared/widgets/pil_kaca.dart';
import 'package:sirkel_mobile/shared/widgets/potong_bayangan.dart';
import 'package:sirkel_mobile/shared/widgets/pulau_aksi.dart';
import 'package:sirkel_mobile/shared/widgets/reaksi_gulir.dart';
import 'package:sirkel_mobile/shared/widgets/rumah_maskot.dart';
import 'package:sirkel_mobile/shared/widgets/sheet_form.dart';
import 'package:sirkel_mobile/shared/widgets/sirkel_card.dart';
import 'package:sirkel_mobile/shared/widgets/tombol_kaca.dart';
import 'package:sirkel_mobile/shared/widgets/tombol_proses.dart';
import 'package:sirkel_mobile/shared/widgets/ubin_stat.dart';
import 'package:sirkel_mobile/shared/widgets/ukuran_halus.dart';
import 'package:sirkel_mobile/shared/widgets/user_avatar.dart';
import 'package:sirkel_mobile/state/auth_provider.dart';
import 'package:sirkel_mobile/state/notifikasi_provider.dart';
import 'package:sirkel_mobile/state/pengaturan_provider.dart';
import 'package:sirkel_mobile/state/provider_aplikasi.dart';
import 'package:sirkel_mobile/state/sirkel_provider.dart';

import 'bantuan_gerak.dart';

/// Membungkus [widget] dengan semua provider aplikasi. Bawaan: Nadia sudah masuk.
Widget pasangDenganProvider(Widget widget, {bool sudahMasuk = true}) =>
    ProviderAplikasi(sudahMasuk: sudahMasuk, child: widget);

/// SirkelProvider yang dipakai layar saat ini.
SirkelProvider sirkelDari(WidgetTester tester) =>
    tester.element(find.byType(Navigator).first).read<SirkelProvider>();

/// Ukuran layar uji (logical pixel). 7.5: HP landscape = Pixel 8 (915×412),
/// menggantikan 932×430.
const hpPortrait = Size(360, 800);
const hpLandscape = Size(915, 412);
const desktop = Size(1280, 800);

/// 7.5: padding sistem HP (status bar di atas, nav bar di bawah), logis.
const paddingSistem = 24.0;

/// 7.5b: tinggi keyboard tiruan (logis), mendekati Gboard di Pixel 8:
/// HP potret 300, HP landscape 200.
const tinggiKeyboardPotret = 300.0;
const tinggiKeyboardLandscape = 200.0;

/// 7.5b: tinggi keyboard tiruan untuk layar [ukuran] (landscape bila lebar >
/// tinggi).
double tinggiKeyboardUntuk(Size ukuran) => ukuran.width > ukuran.height
    ? tinggiKeyboardLandscape
    : tinggiKeyboardPotret;

/// 7.5: mengatur layar uji seperti perangkat nyata. Ukuran HP (sisi
/// terpendek < 600) diberi padding sistem atas & bawah [paddingSistem];
/// tablet dan desktop tanpa padding. Dikembalikan oleh `tester.view.reset`.
void aturLayarUji(WidgetTester tester, Size ukuran) {
  tester.view.physicalSize = ukuran;
  tester.view.devicePixelRatio = 1.0;
  final sistem = ukuran.shortestSide < 600
      ? const FakeViewPadding(top: paddingSistem, bottom: paddingSistem)
      : const FakeViewPadding();
  tester.view.padding = sistem;
  tester.view.viewPadding = sistem;
}

/// 7.5/7.5b: keyboard tiruan setinggi [tinggi] (bawaan mengikuti orientasi,
/// lihat [tinggiKeyboardUntuk]). Seperti di HP nyata, nav bar tertutup keyboard
/// (padding bawah 0, viewPadding tetap) dan status bar tetap ada (padding atas
/// [paddingSistem]). Mengembalikan tinggi keyboard yang dipakai (logis).
double aturKeyboardTiruan(WidgetTester tester, {double? tinggi}) {
  final dpr = tester.view.devicePixelRatio;
  final keyboard =
      tinggi ?? tinggiKeyboardUntuk(tester.view.physicalSize / dpr);
  tester.view.viewInsets = FakeViewPadding(bottom: keyboard * dpr);
  tester.view.padding = FakeViewPadding(top: paddingSistem * dpr);
  tester.view.viewPadding = FakeViewPadding(
    top: paddingSistem * dpr,
    bottom: paddingSistem * dpr,
  );
  addTearDown(tester.view.resetViewInsets);
  addTearDown(tester.view.resetPadding);
  addTearDown(tester.view.resetViewPadding);
  return keyboard;
}

/// Memasang [layar] dengan tema aplikasi pada [ukuran] (bawaan: HP portrait 360×800).
Future<void> pasang(
  WidgetTester tester,
  Widget layar, {
  Size ukuran = hpPortrait,
}) async {
  tester.view.physicalSize = ukuran;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    pasangDenganProvider(MaterialApp(theme: AppTheme.light(), home: layar)),
  );
}

/// Membuka dialog Gabung (sirkel s4) dari tombol sementara pada [ukuran].
Future<void> bukaDialogGabung(WidgetTester tester, Size ukuran) async {
  await pasang(
    tester,
    Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () =>
                showGabungDialog(context, DummyData.cariSirkel('s4')!),
            child: const Text('buka'),
          ),
        ),
      ),
    ),
    ukuran: ukuran,
  );
  await tester.tap(find.text('buka'));
  await tester.pumpAndSettle();
}

/// Ilustrasi di dalam dialog Gabung. 8-J2: ilustrasi PNG diganti
/// LingkaranKursi, jadi yang dicari LingkaranKursi di dalam Dialog.
Finder get ilustrasiDialog => find.descendant(
  of: find.byType(Dialog),
  matching: find.byType(LingkaranKursi),
);

/// 8-J2: avatar anggota bernama [nama] di LingkaranKursi Detail Sirkel (bukan
/// di dialog Gabung yang juga memuat LingkaranKursi).
Finder avatarDiKursiDetail(String nama) => find.descendant(
  of: find.descendant(
    of: find.byType(DetailSirkelScreen),
    matching: find.byType(LingkaranKursi),
  ),
  matching: find.byWidgetPredicate((w) => w is UserAvatar && w.nama == nama),
);

/// Waktu sesi sirkel buatan test: besok pukul 16.00.
DateTime besokJam16() {
  final s = DateTime.now();
  return DateTime(s.year, s.month, s.day + 1, 16);
}

/// Membuat sirkel baru (besok 13.00) lewat fungsi Buat Sirkel; Nadia jadi
/// mentornya. Hanya mentor terverifikasi yang bisa membuat sirkel, jadi Nadia
/// dijadikan mentor Kalkulus I lebih dulu. 9-E1: bukan 16.00 lagi, karena
/// besok 16.00 bentrok dengan s3 yang diikuti Nadia (penjaga terpadu).
String buatSirkelBesok() {
  DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
  final besok = besokJam16();
  return DummyData.tambahSirkel(
    mataKuliah: 'Kalkulus I',
    judul: 'Latihan Integral',
    deskripsi: 'Latihan soal integral tak tentu bersama-sama.',
    mode: ModeBelajar.online,
    lokasi: 'Google Meet',
    waktuMulai: DateTime(besok.year, besok.month, besok.day, 13),
    kuota: 6,
    cover: AppAssets.coverKalkulus,
  ).id!;
}

/// 6.5/7.5: empat ukuran uji render (HP potret, HP landscape Pixel 8, tablet,
/// desktop). Ukuran HP diberi padding sistem lewat [aturLayarUji].
const ukuranRender = [hpPortrait, hpLandscape, Size(768, 1024), desktop];

/// 6.5: memasang layar dari [bangun] di setiap [ukuranRender] × tema terang &
/// gelap. Sebelum dipasang data direset lalu [sebelum] dipanggil (misalnya
/// mengganti akun); sesudahnya [siapkan] dijalankan (misalnya membuka sheet).
/// Setiap kombinasi harus tanpa exception (BOTTOM/RIGHT OVERFLOWED).
Future<void> ujiRender(
  WidgetTester tester,
  Widget Function() bangun, {
  Future<void> Function(WidgetTester tester)? siapkan,
  VoidCallback? sebelum,
  Map<String, WidgetBuilder> routes = const {},
  List<Size> daftarUkuran = ukuranRender,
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
      aturLayarUji(tester, ukuran);
      // Key baru tiap kombinasi → pohon widget & provider dibuat baru.
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: mode,
              routes: routes,
              home: bangun(),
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
/// keyboard tiruan setinggi [tinggiKeyboardLandscape], memfokuskan [kolom], lalu memastikan kolom tetap terlihat di atas
/// keyboard dan tidak ada overflow.
Future<void> ujiKeyboard(
  WidgetTester tester,
  Widget Function() bangun,
  Finder kolom, {
  Future<void> Function(WidgetTester tester)? siapkan,
  VoidCallback? sebelum,
}) async {
  // 6.5b: kosongkan pohon lama dulu (GlobalKey static tur, lihat helper
  // render di atas).
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  DummyData.resetUntukTes();
  sebelum?.call();
  aturLayarUji(tester, hpLandscape);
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
  aturKeyboardTiruan(tester);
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
    lessThanOrEqualTo(hpLandscape.height - tinggiKeyboardLandscape),
  );
  expect(tester.takeException(), isNull);
}

/// 8.2b: menggulir [target] ke TENGAH layar. `tester.ensureVisible`
/// menaruh target di tepi atas viewport, yang di Detail Sirkel tertutup
/// SliverAppBar ber-pin (ensureVisible tidak memperhitungkan header pinned).
Future<void> gulirKeTengah(WidgetTester tester, Finder target) async {
  await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
  await tester.pumpAndSettle();
}

/// Menggulir sampai [target] terlihat (di tengah layar, 8.2b), lalu
/// mengetuknya (6.5).
Future<void> ketukTerlihat(WidgetTester tester, Finder target) async {
  await gulirKeTengah(tester, target);
  await tester.tap(target);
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

/// 9-J5: chip bermenu bernama [nama] (Mode/Waktu), apa pun labelnya saat ini.
Finder chipMenuJ95(String nama) =>
    find.byWidgetPredicate((w) => w is ChipMenu && w.nama == nama);

/// 9-J5: membuka menu chip [nama] (baris chip digulir dulu), lalu memilih
/// [pilihan] di menunya.
Future<void> pilihChipMenuJ95(
  WidgetTester tester,
  String nama,
  String pilihan,
) async {
  await ketukTerlihat(tester, chipMenuJ95(nama));
  await tester.tap(entriMenuJ95(pilihan));
  await tester.pumpAndSettle();
}

/// 9-J5: pilihan bertombol radio berlabel [label] di menu yang sedang terbuka.
Finder entriMenuJ95(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((w) => w is RadioMenuButton<int>),
);

/// 9-J5: paragraf yang digambar widget Text [teks]. Dicari lewat RichText di
/// dalamnya, karena Text ber-semanticsLabel dibungkus Semantics sehingga
/// render object terluarnya bukan RenderParagraph.
RenderParagraph paragrafJ95(WidgetTester tester, Finder teks) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: teks, matching: find.byType(RichText)).first,
    );

// ---------------- 9-J4 (A1): uji font besar ----------------

/// 9-J4: skala teks sistem besar (130%), banyak dipakai pengguna HP.
const _skalaFontBesarJ = 1.3;

/// 9-J4: font besar diuji di dua ukuran tersempit: HP potret dan HP
/// landscape Pixel 8 (keduanya dengan padding sistem 24).
const _ukuranFontBesarJ = [Size(360, 800), hpLandscape];

/// 9-J4: true setelah font aplikasi dimuat di isolate file test ini.
var _fontAplikasiDimuatJ = false;

/// 9-J4: memuat font aplikasi (Plus Jakarta Sans) sekali per file, pola sama
/// dengan grup 7.1b di buat_sirkel_test. Font bawaan test (1 em per huruf)
/// jauh lebih lebar daripada di HP, sehingga skala 1,3 dengan font itu tidak
/// bermakna. Font yang dimuat berlaku untuk test sesudahnya, jadi grup font
/// besar diletakkan paling akhir file.
Future<void> _muatFontAplikasiJ(WidgetTester tester) async {
  if (_fontAplikasiDimuatJ) return;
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
  _fontAplikasiDimuatJ = true;
}

/// 9-J4 (A1): uji render dengan font aplikasi dan skala teks 1,3 di
/// [_ukuranFontBesarJ] × tema terang & gelap. Memakai [ujiRender] (pohon
/// dikosongkan dulu, data direset, [sebelum], layar dipasang, [siapkan]
/// membuka sheet/dialog sungguhan), lalu gagal bila ada overflow.
Future<void> ujiFontBesarJ(
  WidgetTester tester,
  String label,
  Widget Function() bangun, {
  Future<void> Function(WidgetTester tester)? siapkan,
  VoidCallback? sebelum,
}) async {
  await _muatFontAplikasiJ(tester);
  tester.platformDispatcher.textScaleFactorTestValue = _skalaFontBesarJ;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await ujiRender(
    tester,
    bangun,
    siapkan: siapkan,
    sebelum: sebelum,
    daftarUkuran: _ukuranFontBesarJ,
    label: 'font 1,3 · $label',
  );
}

/// 9-J4: menggulir setiap Scrollable vertikal yang tampil (atau hanya yang
/// [terakhir], mis. isi sheet/dialog di atas halaman) sampai ujung bawah, agar
/// item yang dibangun lazy ikut di-layout dan diperiksa overflow-nya.
/// Scrollable yang ikut dibuang saat Scrollable lain digulir dilewati.
Future<void> _gulirSampaiUjungJ(
  WidgetTester tester, {
  bool terakhir = false,
}) async {
  final vertikal = tester
      .stateList<ScrollableState>(find.byType(Scrollable))
      .where((s) => axisDirectionToAxis(s.axisDirection) == Axis.vertical)
      .toList();
  if (vertikal.isEmpty) return;
  for (final state in terakhir ? [vertikal.last] : vertikal) {
    for (var i = 0; i < _maksLangkahGulirJ; i++) {
      if (!state.mounted) break;
      final posisi = state.position;
      if (posisi.pixels >= posisi.maxScrollExtent) break;
      posisi.jumpTo(
        (posisi.pixels + _langkahGulirJ).clamp(0.0, posisi.maxScrollExtent),
      );
      await tester.pump();
    }
  }
  await tester.pumpAndSettle();
}

/// 9-J4: jarak satu langkah gulir dan batas langkah [_gulirSampaiUjungJ].
const _langkahGulirJ = 300.0;
const _maksLangkahGulirJ = 60;

/// 9-J26: gambar denah [lantai] yang sedang tampil, dan pelukisnya.
Finder gambarDenahJ26(int lantai) => find.byWidgetPredicate((w) {
  final pelukis = w is CustomPaint ? w.painter : null;
  return pelukis is DenahPainter && pelukis.lantai.nomor == lantai;
}, description: 'gambar denah lantai $lantai');
DenahPainter pelukisDenahJ26(WidgetTester tester, int lantai) =>
    tester.widget<CustomPaint>(gambarDenahJ26(lantai)).painter!
        as DenahPainter;

void main() {
  // Data DummyData statis; dikembalikan ke kondisi awal sebelum setiap test.
  setUp(DummyData.resetUntukTes);

  group('saringSirkel (unit test)', () {
    List<Sirkel> semua() => DummyData.sirkelMendatang();
    List<String> idDari(List<Sirkel> daftar) =>
        daftar.map((s) => s.id).toList();

    test('tanpa kata kunci dan filter mengembalikan semua sirkel', () {
      expect(saringSirkel(semua()).length, semua().length);
    });

    test('pencarian mata kuliah tidak peka huruf besar/kecil', () {
      expect(idDari(saringSirkel(semua(), kataKunci: 'KALKULUS')), ['s1']);
    });

    test('pencarian juga mencocokkan judul', () {
      expect(idDari(saringSirkel(semua(), kataKunci: 'turunan')), ['s1']);
    });

    test('filter mode Online hanya menyisakan sirkel online', () {
      final hasil = saringSirkel(
        semua(),
        filter: const FilterSirkel(mode: ModeBelajar.online),
      );
      expect(hasil, isNotEmpty);
      expect(hasil.every((s) => s.mode == ModeBelajar.online), isTrue);
    });

    test('kata kunci dan mode Offline bisa dikombinasikan', () {
      final hasil = saringSirkel(
        semua(),
        kataKunci: 'data',
        filter: const FilterSirkel(mode: ModeBelajar.offline),
      );
      expect(idDari(hasil), containsAll(['s2', 's3']));
      for (final s in hasil) {
        expect(s.mode, ModeBelajar.offline);
        expect('${s.mataKuliah} ${s.judul}'.toLowerCase(), contains('data'));
      }
    });

    test('filter tanggal = sirkel yang sesinya pada tanggal itu saja', () {
      // Tanggal sesi sirkel mendatang pertama (data bertanggal relatif).
      final tanggal = semua().first.waktuMulai;
      final hasil = saringSirkel(
        semua(),
        filter: FilterSirkel(tanggal: tanggal),
      );
      expect(hasil, isNotEmpty);
      expect(
        idDari(hasil),
        unorderedEquals(
          idDari(
            semua().where((s) => tanggalSama(s.waktuMulai, tanggal)).toList(),
          ),
        ),
      );
    });

    test(
      '"Minggu ini": hanya sesi hari ini s.d. Minggu, urut dari terdekat',
      () {
        final hariIni = DateTime.now();
        final seninDepan = DateTime(
          hariIni.year,
          hariIni.month,
          hariIni.day + 8 - hariIni.weekday,
        );
        // 9-J5: waktu cepat kini bagian dari FilterSirkel.
        final hasil = saringSirkel(
          semua(),
          filter: const FilterSirkel(waktu: WaktuCepat.mingguIni),
          hariIni: hariIni,
        );
        expect(
          idDari(hasil),
          unorderedEquals(
            idDari(
              semua().where((s) => s.waktuMulai.isBefore(seninDepan)).toList(),
            ),
          ),
        );
        for (var i = 1; i < hasil.length; i++) {
          expect(
            hasil[i].waktuMulai.isBefore(hasil[i - 1].waktuMulai),
            isFalse,
          );
        }
      },
    );

    test('"Minggu ini" jauh setelah semua sesi menghasilkan list kosong', () {
      final nanti = DateTime.now().add(const Duration(days: 60));
      expect(
        saringSirkel(
          semua(),
          filter: const FilterSirkel(waktu: WaktuCepat.mingguIni),
          hariIni: nanti,
        ),
        isEmpty,
      );
    });

    test('"Hanya yang masih ada kursi" membuang sirkel penuh', () {
      final hasil = saringSirkel(
        semua(),
        filter: const FilterSirkel(hanyaAdaKursi: true),
      );
      expect(semua().any((s) => s.penuh), isTrue);
      expect(hasil.every((s) => !s.penuh), isTrue);
    });
  });

  group('JelajahScreen (widget test)', () {
    Future<void> pasangLayar(WidgetTester tester) =>
        pasang(tester, const JelajahScreen());

    testWidgets('mengetik "kalkulus" hanya menyisakan satu SirkelCard', (
      tester,
    ) async {
      await pasangLayar(tester);
      expect(find.byType(SirkelCard), findsWidgets);

      await tester.enterText(find.byType(SearchBar), 'kalkulus');
      await tester.pump();

      expect(find.byType(SirkelCard), findsOneWidget);
      expect(find.text('Limit & Turunan'), findsOneWidget);
    });

    testWidgets('kata kunci tanpa hasil menampilkan EmptyState', (
      tester,
    ) async {
      await pasangLayar(tester);

      await tester.enterText(find.byType(SearchBar), 'zzz');
      await tester.pump();

      expect(find.byType(SirkelCard), findsNothing);
      expect(find.text(JelajahStrings.kosongJudul), findsOneWidget);
    });

    testWidgets(
      'kataKunciAwal "Kalkulus" langsung menampilkan satu SirkelCard',
      (tester) async {
        await pasang(tester, const JelajahScreen(kataKunciAwal: 'Kalkulus'));

        expect(find.byType(SirkelCard), findsOneWidget);
      },
    );

    testWidgets('"Minggu ini" tanpa sesi tersisa menampilkan pesan khusus', (
      tester,
    ) async {
      await pasang(
        tester,
        JelajahScreen(hariIni: DateTime.now().add(const Duration(days: 60))),
      );

      // 9-J5: dipilih lewat menu chip Waktu.
      await pilihChipMenuJ95(
        tester,
        JelajahStrings.chipWaktu,
        JelajahStrings.waktuMingguIni,
      );

      expect(find.byType(SirkelCard), findsNothing);
      expect(find.text(JelajahStrings.kosongMingguIniJudul), findsOneWidget);
      expect(find.text(JelajahStrings.kosongJudul), findsNothing);
    });
  });

  group('Iterasi 6 (6-J1): sirkel per tanggal di Jelajah', () {
    test(
      'sirkel baru besok lolos filter tanggal besok dan ikut sumber Jelajah',
      () {
        final id = buatSirkelBesok();
        final hasil = saringSirkel(
          DummyData.sirkelMendatang(),
          filter: FilterSirkel(tanggal: besokJam16()),
        );
        expect(hasil.map((s) => s.id), contains(id));
      },
    );

    test('sirkel selesai tidak ada di sumber Jelajah (sirkelMendatang)', () {
      final selesai = DummyData.sirkelSelesai().map((s) => s.id);
      expect(selesai, contains(SirkelData.idSelesaiNadia));
      expect(
        DummyData.sirkelMendatang().map((s) => s.id),
        isNot(contains(SirkelData.idSelesaiNadia)),
      );
    });

    testWidgets('Jelajah tidak menampilkan sirkel yang sudah selesai', (
      tester,
    ) async {
      await pasang(tester, const JelajahScreen(kataKunciAwal: 'Flowchart'));

      // s8 "Flowchart & Pseudocode" sudah selesai 2 hari lalu.
      expect(find.byType(SirkelCard), findsNothing);
      expect(find.text(JelajahStrings.kosongJudul), findsOneWidget);
      expect(
        find.text(
          JelajahStrings.jumlahHasil(DummyData.sirkelMendatang().length),
        ),
        findsNothing,
      );
    });

    testWidgets(
      'gabung/keluar lewat provider memperbarui Jelajah & Detail tanpa muat ulang',
      (tester) async {
        await pasang(
          tester,
          const Row(
            children: [
              Expanded(child: JelajahScreen(kataKunciAwal: 'Uji Hipotesis')),
              Expanded(child: DetailSirkelScreen(sirkelId: 's4')),
            ],
          ),
          ukuran: desktop,
        );
        // s4 sisa 1 kursi: tampil di kartu Jelajah dan bar Detail.
        expect(find.text(SirkelStrings.sisaKursi(1)), findsNWidgets(2));

        sirkelDari(tester).gabung('s4');
        await tester.pumpAndSettle();
        expect(find.text(SirkelStrings.sisaKursi(1)), findsNothing);
        expect(labelStatus(SirkelStrings.penuh), findsWidgets);
        expect(find.text(SirkelStrings.keluarSirkel), findsOneWidget);

        sirkelDari(tester).keluar('s4');
        await tester.pumpAndSettle();
        expect(find.text(SirkelStrings.sisaKursi(1)), findsNWidgets(2));
        expect(find.text(SirkelStrings.gabung), findsOneWidget);
      },
    );

    testWidgets(
      'Detail sirkel selesai: "Sudah selesai" nonaktif, tidak bisa digabung',
      (tester) async {
        final selesai = DummyData.sirkelSelesai().firstWhere(
          (s) => !DummyData.sudahGabung(s.id),
        );
        await pasang(tester, DetailSirkelScreen(sirkelId: selesai.id));

        final tombol = find.widgetWithText(
          FilledButton,
          SirkelStrings.sudahSelesai,
        );
        expect(tombol, findsOneWidget);
        expect(tester.widget<FilledButton>(tombol).onPressed, isNull);
        expect(find.text(SirkelStrings.gabung), findsNothing);
        expect(sirkelDari(tester).gabung(selesai.id), HasilGabung.sudahLewat);
      },
    );

    testWidgets(
      'sirkel penuh: tombol Gabung nonaktif, provider menolak gabung',
      (tester) async {
        final penuh = DummyData.sirkelMendatang().firstWhere((s) => s.penuh);
        await pasang(tester, DetailSirkelScreen(sirkelId: penuh.id));

        final tombol = find.widgetWithText(FilledButton, SirkelStrings.gabung);
        expect(tester.widget<FilledButton>(tombol).onPressed, isNull);
        expect(sirkelDari(tester).gabung(penuh.id), HasilGabung.penuh);
        expect(DummyData.sudahGabung(penuh.id), isFalse);
      },
    );
  });

  group('DetailSirkelScreen (widget test)', () {
    testWidgets('sheet "Lihat" anggota: hanya peserta, mentor tidak ikut', (
      tester,
    ) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
      final s1 = DummyData.cariSirkel('s1')!;

      final lihat = find.text(SirkelStrings.lihat);
      await gulirKeTengah(tester, lihat);
      await tester.tap(lihat);
      await tester.pumpAndSettle();

      Finder diSheet(String teks) => find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text(teks),
      );
      // Iterasi 6 (6-J3): mentor (Raka Pratama) tidak masuk daftar anggota.
      expect(diSheet(s1.mentor.nama), findsNothing);
      expect(diSheet(s1.anggota.first.nama), findsOneWidget);
      expect(
        diSheet(SirkelStrings.anggota(s1.anggota.length, s1.kuota)),
        findsOneWidget,
      );
    });

    testWidgets('mengetuk bookmark mengubah ikon menjadi Icons.bookmark', (
      tester,
    ) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
      expect(find.byIcon(Icons.bookmark), findsNothing);

      await tester.tap(find.byIcon(Icons.bookmark_border));
      // 9-J9: ikonnya terisi dari bawah, jadi ditunggu sampai selesai.
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.bookmark), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_border), findsNothing);
      expect(DummyData.sirkelDisimpan('s1'), isTrue);
    });

    testWidgets('sirkel buatan sendiri menampilkan "Kamu mentor sirkel ini"', (
      tester,
    ) async {
      final id = buatSirkelBesok();
      await pasang(tester, DetailSirkelScreen(sirkelId: id));

      expect(find.text(SirkelStrings.kamuMentor), findsOneWidget);
      expect(find.text(SirkelStrings.gabung), findsNothing);
    });
  });

  group('Iterasi 3: orientasi Detail & dialog Gabung (widget test)', () {
    testWidgets('header Detail 220 px di desktop 1280×800', (tester) async {
      await pasang(
        tester,
        const DetailSirkelScreen(sirkelId: 's1'),
        ukuran: desktop,
      );
      // 9-E15: latar buramnya milik LatarHalaman, jadi yang diukur ruangnya.
      expect(tester.getSize(find.byType(FlexibleSpaceBar)).height, 220);
    });

    testWidgets('header Detail 140 px di HP landscape 915×412', (tester) async {
      await pasang(
        tester,
        const DetailSirkelScreen(sirkelId: 's1'),
        ukuran: hpLandscape,
      );
      expect(tester.getSize(find.byType(FlexibleSpaceBar)).height, 140);
    });

    testWidgets('dialog Gabung menampilkan ilustrasi di desktop 1280×800', (
      tester,
    ) async {
      await bukaDialogGabung(tester, desktop);
      expect(ilustrasiDialog, findsOneWidget);
    });

    testWidgets(
      'dialog Gabung di HP landscape: ilustrasi tampil di samping teks',
      (tester) async {
        await bukaDialogGabung(tester, hpLandscape);

        expect(ilustrasiDialog, findsOneWidget);
        // Iterasi 5: berdampingan, jadi tepi kanan ilustrasi di kiri judul.
        final kananIlustrasi = tester.getTopRight(ilustrasiDialog).dx;
        final kiriJudul = tester
            .getTopLeft(find.text(SirkelStrings.gabungJudul))
            .dx;
        expect(kananIlustrasi, lessThan(kiriJudul));
        // Tinggi ilustrasi tidak lebih dari 40% tinggi layar.
        expect(
          tester.getSize(ilustrasiDialog).height,
          lessThanOrEqualTo(hpLandscape.height * 0.4),
        );
      },
    );

    testWidgets('dialog Gabung di HP potret: ilustrasi di atas judul', (
      tester,
    ) async {
      await bukaDialogGabung(tester, hpPortrait);

      final bawahIlustrasi = tester.getBottomLeft(ilustrasiDialog).dy;
      final atasJudul = tester
          .getTopLeft(find.text(SirkelStrings.gabungJudul))
          .dy;
      expect(bawahIlustrasi, lessThan(atasJudul));
    });
  });

  group('Iterasi 3: keluar sirkel & penanda simpan (widget test)', () {
    testWidgets(
      'keluar sirkel s1: konfirmasi → tombol "Gabung sirkel" kembali',
      (tester) async {
        await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
        expect(find.text(SirkelStrings.kamuAnggota), findsOneWidget);

        await tester.tap(find.text(SirkelStrings.keluarSirkel));
        await tester.pumpAndSettle();
        expect(
          find.text(SirkelStrings.keluarJudul('Limit & Turunan')),
          findsOneWidget,
        );

        await tester.tap(find.text(SirkelStrings.keluar));
        await tester.pumpAndSettle();

        expect(find.text(SirkelStrings.gabung), findsOneWidget);
        expect(find.text(SirkelStrings.keluarBerhasil), findsOneWidget);
        expect(DummyData.sirkelDiikuti.map((s) => s.id), isNot(contains('s1')));
        expect(
          DummyData.jadwalPengguna().any((sesi) => sesi.sirkelId == 's1'),
          isFalse,
        );
      },
    );

    testWidgets('"Batal" di dialog keluar tidak mengubah apa pun', (
      tester,
    ) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
      final anggotaAwal = DummyData.cariSirkel('s1')!.anggota.length;

      await tester.tap(find.text(SirkelStrings.keluarSirkel));
      await tester.pumpAndSettle();
      await tester.tap(find.text(SirkelStrings.batal));
      await tester.pumpAndSettle();

      expect(find.text(SirkelStrings.keluarSirkel), findsOneWidget);
      expect(DummyData.sudahGabung('s1'), isTrue);
      expect(DummyData.cariSirkel('s1')!.anggota.length, anggotaAwal);
    });

    testWidgets('sirkel buatan sendiri tidak menampilkan "Keluar sirkel"', (
      tester,
    ) async {
      final id = buatSirkelBesok();
      await pasang(tester, DetailSirkelScreen(sirkelId: id));

      expect(find.text(SirkelStrings.keluarSirkel), findsNothing);
      expect(find.text(SirkelStrings.lihatJadwal), findsOneWidget);
    });

    testWidgets('SirkelCard menampilkan Icons.bookmark setelah disimpan', (
      tester,
    ) async {
      Widget kartu() =>
          Scaffold(body: SirkelCard(sirkel: DummyData.cariSirkel('s1')!));

      await pasang(tester, kartu());
      expect(find.byIcon(Icons.bookmark), findsNothing);

      DummyData.toggleSimpanSirkel('s1');
      await pasang(tester, kartu());
      expect(find.byIcon(Icons.bookmark), findsOneWidget);
    });
  });

  group('Iterasi 4: urutan hasil Jelajah (unit test)', () {
    List<Sirkel> semua() => DummyData.sirkelMendatang();

    test('Jadwal terdekat: waktu mulai tidak pernah mundur', () {
      final hasil = saringSirkel(
        semua(),
        filter: const FilterSirkel(urutan: UrutanSirkel.terdekat),
      );
      expect(hasil.length, semua().length);
      for (var i = 1; i < hasil.length; i++) {
        expect(hasil[i].waktuMulai.isBefore(hasil[i - 1].waktuMulai), isFalse);
      }
      // Sesi paling dekat Nadia (besok) ada di bagian atas.
      expect(hasil.first.waktuMulai.isAfter(DateTime.now()), isTrue);
    });

    test('Kursi terbanyak: sisa kursi tidak pernah naik', () {
      final hasil = saringSirkel(
        semua(),
        filter: const FilterSirkel(urutan: UrutanSirkel.kursiTerbanyak),
      );
      for (var i = 1; i < hasil.length; i++) {
        expect(hasil[i].sisaKursi, lessThanOrEqualTo(hasil[i - 1].sisaKursi));
      }
    });

    test('Rating mentor: rating (rata-rata ulasan) tidak pernah naik', () {
      final hasil = saringSirkel(
        semua(),
        filter: const FilterSirkel(urutan: UrutanSirkel.ratingMentor),
      );
      // Iterasi 5: sumbernya DummyData.ratingMentor, sama dengan Detail Sirkel.
      double rating(Sirkel s) => DummyData.ratingMentor(s.mentor.id) ?? 0;
      for (var i = 1; i < hasil.length; i++) {
        expect(rating(hasil[i]), lessThanOrEqualTo(rating(hasil[i - 1])));
      }
    });

    test('urutan tidak mengubah isi hasil, hanya posisinya', () {
      final biasa = saringSirkel(semua(), kataKunci: 'data');
      final urut = saringSirkel(
        semua(),
        kataKunci: 'data',
        filter: const FilterSirkel(urutan: UrutanSirkel.kursiTerbanyak),
      );
      expect(urut.map((s) => s.id), unorderedEquals(biasa.map((s) => s.id)));
    });
  });

  group('Iterasi 6: jadwal bentrok = waktu tumpang tindih (unit test)', () {
    Sirkel sirkel(String id) => DummyData.cariSirkel(id)!;

    test(
      'State Management (19.30) bentrok dengan Kalkulus I (19.00–20.30)',
      () {
        expect(
          sirkel('s7').waktuMulai.difference(sirkel('s1').waktuMulai),
          const Duration(minutes: 30),
        );
        expect(DummyData.cariBentrok(sirkel('s7'))?.id, 's1');
      },
    );

    test('Statistika (s4) tidak bentrok dengan sirkel yang diikuti', () {
      expect(DummyData.cariBentrok(sirkel('s4')), isNull);
    });

    test('sesi berurutan pas (mulai saat Kalkulus selesai) tidak bentrok', () {
      final berurutan = sirkel('s7')
          .copyWith(waktuMulai: sirkel('s1').waktuSelesai);
      expect(DummyData.cariBentrok(berurutan), isNull);
    });

    test(
      'jam sama di tanggal lain tidak bentrok (tidak ada pola mingguan)',
      () {
        final besoknya = sirkel('s7').copyWith(
          waktuMulai: sirkel('s1').waktuMulai.add(const Duration(days: 1)),
        );
        expect(DummyData.cariBentrok(besoknya), isNull);
        final tujuhHari = sirkel('s7').copyWith(
          waktuMulai: sirkel('s1').waktuMulai.add(const Duration(days: 7)),
        );
        expect(DummyData.cariBentrok(tujuhHari), isNull);
        expect(Sesi.durasiBawaan, const Duration(minutes: 90));
      },
    );
  });

  group('Iterasi 6: gabung ditolak bila jadwal bentrok (widget test)', () {
    Future<void> ketukGabung(WidgetTester tester) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's7'));
      await tester.tap(find.text(SirkelStrings.gabung));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'gabung s7 menampilkan dialog bentrok tanpa pilihan tetap gabung',
      (tester) async {
        await ketukGabung(tester);
        expect(find.text(SirkelStrings.bentrokJudul), findsOneWidget);
        expect(find.text(SirkelStrings.mengerti), findsOneWidget);
        expect(find.text(SirkelStrings.batal), findsNothing);

        await tester.tap(find.text(SirkelStrings.mengerti));
        await tester.pumpAndSettle();

        expect(DummyData.sudahGabung('s7'), isFalse);
        expect(find.text(SirkelStrings.gabung), findsOneWidget);
      },
    );

    testWidgets(
      'provider juga menolak gabung s7 (bentrok) tanpa mengubah data',
      (tester) async {
        await pasang(tester, const DetailSirkelScreen(sirkelId: 's7'));
        final anggota = DummyData.cariSirkel('s7')!.anggota.length;

        expect(sirkelDari(tester).gabung('s7'), HasilGabung.bentrok);
        await tester.pumpAndSettle();

        expect(DummyData.cariSirkel('s7')!.anggota.length, anggota);
        expect(find.text(SirkelStrings.gabung), findsOneWidget);
      },
    );

    testWidgets(
      'gabung sirkel tanpa bentrok langsung membuka dialog berhasil',
      (tester) async {
        await pasang(tester, const DetailSirkelScreen(sirkelId: 's4'));
        await tester.tap(find.text(SirkelStrings.gabung));
        await tester.pumpAndSettle();

        expect(find.text(SirkelStrings.bentrokJudul), findsNothing);
        expect(find.text(SirkelStrings.gabungJudul), findsOneWidget);
      },
    );
  });

  group('Iterasi 4: riwayat pencarian', () {
    test('kata dirapikan, kata kosong diabaikan', () {
      expect(perbaruiRiwayat([], '  Kalkulus '), ['Kalkulus']);
      expect(perbaruiRiwayat(['data'], '   '), ['data']);
    });

    test('kata yang sama tidak dobel dan naik ke paling atas', () {
      expect(perbaruiRiwayat(['data', 'Kalkulus'], 'kalkulus'), [
        'kalkulus',
        'data',
      ]);
    });

    test('hanya 5 kata terbaru yang disimpan', () {
      var riwayat = <String>[];
      for (final kata in ['a', 'b', 'c', 'd', 'e', 'f']) {
        riwayat = perbaruiRiwayat(riwayat, kata);
      }
      expect(riwayat, ['f', 'e', 'd', 'c', 'b']);
    });

    testWidgets('Enter mencatat riwayat; chip riwayat memakai kata itu lagi', (
      tester,
    ) async {
      await pasang(tester, const JelajahScreen());

      await tester.enterText(find.byType(SearchBar), 'kalkulus');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(DummyData.riwayatPencarian, ['kalkulus']);

      // Kolom dikosongkan → chip riwayat muncul.
      await tester.enterText(find.byType(SearchBar), '');
      await tester.pump();
      expect(find.widgetWithText(InputChip, 'kalkulus'), findsOneWidget);

      await tester.tap(find.widgetWithText(InputChip, 'kalkulus'));
      await tester.pump();
      expect(find.byType(SirkelCard), findsOneWidget);
    });
  });
  group('Iterasi 5: SirkelCard, filter, dan chip Jelajah', () {
    Future<void> pasangKartu(
      WidgetTester tester,
      Sirkel sirkel, {
      Size ukuran = hpPortrait,
      double? lebarKartu,
    }) => pasang(
      tester,
      Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: lebarKartu,
            child: SirkelCard(sirkel: sirkel),
          ),
        ),
      ),
      ukuran: ukuran,
    );

    testWidgets('baris mentor: nama lengkap tanpa kata "Mentor"', (
      tester,
    ) async {
      await pasangKartu(tester, DummyData.cariSirkel('s1')!);

      expect(find.text('Raka Pratama'), findsOneWidget);
      expect(find.textContaining('Mentor'), findsNothing);
    });

    testWidgets('anggota lebih dari 3 ditulis "+N"', (tester) async {
      // s2 punya 6 anggota → 3 foto + "+3".
      await pasangKartu(tester, DummyData.cariSirkel('s2')!);
      expect(find.text('+3'), findsOneWidget);
    });

    testWidgets('kuota ditulis "Sisa N kursi", atau "Penuh" bila habis', (
      tester,
    ) async {
      final s1 = DummyData.cariSirkel('s1')!; // 5 dari 8
      await pasangKartu(tester, s1);
      expect(find.text(SirkelStrings.sisaKursi(3)), findsOneWidget);

      await pasangKartu(tester, s1.copyWith(kuota: s1.anggota.length));
      expect(labelStatus(SirkelStrings.penuh), findsOneWidget);
    });

    testWidgets(
      'kartu tidak overflow di layar 320 px dan kartu selebar 200 px',
      (tester) async {
        // s4: 7 anggota (+4) dan sisa 1 kursi, isi baris bawah paling panjang.
        final s4 = DummyData.cariSirkel('s4')!;
        await pasangKartu(tester, s4, ukuran: const Size(320, 800));
        await pasangKartu(tester, s4, lebarKartu: 200);
        // Overflow akan menggagalkan test secara otomatis.
        expect(find.text(SirkelStrings.sisaKursi(1)), findsOneWidget);
      },
    );

    test('urutAbjad mengurutkan salinan, daftar asli tetap', () {
      final asli = ['Statistika', 'Basis Data', 'Kalkulus I'];
      expect(urutAbjad(asli), ['Basis Data', 'Kalkulus I', 'Statistika']);
      expect(asli.first, 'Statistika');
      // daftarMataKuliah = mata kuliah yang punya sirkel, sudah urut abjad.
      expect(DummyData.daftarMataKuliah, urutAbjad(DummyData.daftarMataKuliah));
    });

    testWidgets('sheet Filter: chip mata kuliah tampil urut abjad', (
      tester,
    ) async {
      await pasang(tester, const JelajahScreen());
      await tester.tap(find.byTooltip(JelajahStrings.tooltipFilter));
      await tester.pumpAndSettle();
      // 6.3b: daftar ringkas 8 chip; buka semua lewat "+N lainnya".
      final lainnya = find.textContaining('lainnya');
      await Scrollable.ensureVisible(tester.element(lainnya), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(lainnya);
      await tester.pumpAndSettle();

      final label = tester
          .widgetList<FilterChip>(
            find.descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(FilterChip),
            ),
          )
          .map((chip) => (chip.label as Text).data)
          .where(DummyData.daftarMataKuliah.contains)
          .toList();
      // Hanya mata kuliah yang punya sirkel mendatang, urut abjad.
      expect(
        label,
        urutAbjad({for (final s in DummyData.sirkelMendatang()) s.mataKuliah}),
      );
    });

    testWidgets(
      'chip cepat tanpa "Semua", satu baris di 360 px, filter tetap bekerja',
      (tester) async {
        await pasang(tester, const JelajahScreen());

        // 9-J5: KRS saya + chip bermenu Mode & Waktu (dulu 5 chip: KRS saya,
        // Online, Offline, Hari ini, Minggu ini).
        final chip = find.byType(FilterChip);
        expect(chip, findsNWidgets(3));
        expect(find.byType(ChipMenu), findsNWidgets(2));
        expect(find.widgetWithText(FilterChip, 'Semua'), findsNothing);
        // 7-J2: satu baris yang bisa digeser (y sama), awal baris sejajar
        // padding halaman, tanpa overflow.
        final atas = {
          for (var i = 0; i < 3; i++) tester.getRect(chip.at(i)).top,
        };
        expect(atas, hasLength(1));
        expect(tester.getRect(chip.first).left, AppSizes.pagePadding);
        expect(tester.takeException(), isNull);

        // Dipersempit dulu agar kartu s2 (offline) pasti terbangun di layar.
        await tester.enterText(find.byType(SearchBar), 'graph');
        await tester.pump();
        expect(find.text('Tree & Graph'), findsOneWidget); // s2 offline
        // 9-J5: mode dipilih lewat menu chip Mode.
        await pilihChipMenuJ95(
          tester,
          JelajahStrings.chipMode,
          SirkelStrings.online,
        );
        expect(find.text('Tree & Graph'), findsNothing);
      },
    );
  });
  group('Iterasi 5 (5-J4, 5-J5): Detail Sirkel tepercaya & laporkan', () {
    testWidgets(
      'label mode/level statis, mentor terverifikasi, rating ulasan',
      (tester) async {
        await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
        final s1 = DummyData.cariSirkel('s1')!;

        // Bukan Chip bergaya tombol lagi.
        expect(find.byType(Chip), findsNothing);
        expect(find.byType(ModeBadge), findsOneWidget);
        expect(find.text(s1.level), findsOneWidget);
        expect(
          find.text(SirkelStrings.terverifikasi('A', 'Kalkulus I')),
          findsOneWidget,
        );
        expect(
          find.text(
            SirkelStrings.ratingUlasan(
              SirkelStrings.angkaRating(DummyData.ratingMentor('u2')!),
              DummyData.jumlahUlasan('u2'),
            ),
          ),
          findsOneWidget,
        );
        // Istilah kursi seragam dengan SirkelCard.
        expect(
          find.text(SirkelStrings.sisaKursi(s1.sisaKursi)),
          findsOneWidget,
        );
      },
    );

    testWidgets('ketuk kartu mentor membuka profil mentor berisi ulasan', (
      tester,
    ) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));

      final kartu = find.text(SirkelStrings.terverifikasi('A', 'Kalkulus I'));
      await gulirKeTengah(tester, kartu);
      await tester.tap(kartu);
      await tester.pumpAndSettle();

      final sheet = find.byType(BottomSheet);
      expect(
        find.descendant(
          of: sheet,
          matching: find.text(SirkelStrings.mataKuliahTerverifikasi),
        ),
        findsOneWidget,
      );
      // Ulasan berada di bawah chip mata kuliah; ListView di sheet hanya
      // membangun item yang dekat layar, jadi digulir dulu sampai terlihat.
      final ulasan = DummyData.ulasanMentor('u2').first;
      final komentar = find.descendant(
        of: sheet,
        matching: find.text(ulasan.komentar),
      );
      await tester.scrollUntilVisible(
        komentar,
        200,
        scrollable: find
            .descendant(of: sheet, matching: find.byType(Scrollable))
            .first,
      );
      await tester.pumpAndSettle();
      expect(komentar, findsOneWidget);
    });

    testWidgets(
      'profil mentor: > 4 mata kuliah → chip "+N lainnya" membuka semua',
      (tester) async {
        // Raka memandu lebih dari 4 mata kuliah (data sirkel per prodi).
        final semua = DummyData.mataKuliahTerverifikasi('u2');
        expect(semua.length, greaterThan(4));
        await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));

        final kartu = find.text(SirkelStrings.terverifikasi('A', 'Kalkulus I'));
        await gulirKeTengah(tester, kartu);
        await tester.tap(kartu);
        await tester.pumpAndSettle();

        final sheet = find.byType(BottomSheet);
        Finder chipMk(String mk) => find.descendant(
          of: sheet,
          matching: find.text(SirkelStrings.mataKuliahNilai(mk, 'A')),
        );
        final lainnya = find.descendant(
          of: sheet,
          matching: find.text(SirkelStrings.chipLainnya(semua.length - 4)),
        );
        // Awalnya hanya 4 chip + "+N lainnya".
        expect(chipMk(semua[3]), findsOneWidget);
        expect(chipMk(semua[4]), findsNothing);
        expect(lainnya, findsOneWidget);

        await Scrollable.ensureVisible(tester.element(lainnya), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(lainnya);
        await tester.pumpAndSettle();

        for (final mk in semua) {
          expect(chipMk(mk), findsOneWidget, reason: mk);
        }
        expect(lainnya, findsNothing);
      },
    );

    testWidgets('mentor tanpa ulasan: "Belum ada ulasan"', (tester) async {
      final id = buatSirkelBesok();
      await pasang(tester, DetailSirkelScreen(sirkelId: id));

      final nama = find.text(DummyData.penggunaAktif.nama);
      await gulirKeTengah(tester, nama.first);
      await tester.tap(nama.first);
      await tester.pumpAndSettle();

      expect(find.text(SirkelStrings.belumAdaUlasan), findsOneWidget);
    });

    testWidgets('sirkel offline: lokasi diberi keterangan "Di area kampus"', (
      tester,
    ) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's2'));
      expect(find.text(SirkelStrings.areaKampus), findsOneWidget);
    });

    testWidgets(
      'Laporkan sirkel: pilih alasan → pulau aksi & notifikasi baru',
      (tester) async {
        await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
        final jumlahNotifikasi = DummyData.notifikasi.length;

        await tester.tap(find.byTooltip(SirkelStrings.lainnya));
        await tester.pumpAndSettle();
        await tester.tap(find.text(SirkelStrings.laporkan));
        await tester.pumpAndSettle();

        final kirim = find.widgetWithText(
          FilledButton,
          SirkelStrings.kirimLaporan,
        );
        // 9-J5 (V1): tanpa alasan → galat di atas pilihan, belum terkirim (dulu
        // tombolnya nonaktif).
        await Scrollable.ensureVisible(tester.element(kirim), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(kirim);
        await tester.pumpAndSettle();
        expect(find.text(SirkelStrings.alasanLaporanWajib), findsOneWidget);
        expect(DummyData.laporanTerkirim, isEmpty);

        await ketukTerlihat(tester, find.text('Lokasi tidak aman'));
        expect(find.text(SirkelStrings.alasanLaporanWajib), findsNothing);
        await Scrollable.ensureVisible(tester.element(kirim), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(kirim);
        await tester.pumpAndSettle();

        expect(find.text(SirkelStrings.laporanTerkirim), findsOneWidget);
        expect(DummyData.laporanTerkirim.single.alasan, 'Lokasi tidak aman');
        expect(DummyData.notifikasi.length, jumlahNotifikasi + 1);
      },
    );
  });
  group('Iterasi 5 (5-J6): pola gerak & detail interaksi', () {
    testWidgets('AppMotion.durasi nol saat animasi dimatikan', (tester) async {
      late Duration normal;
      late Duration mati;
      await tester.pumpWidget(
        pasangDenganProvider(
          Column(
            children: [
              Builder(
                builder: (context) {
                  normal = AppMotion.durasi(context, AppMotion.sedang);
                  return const SizedBox.shrink();
                },
              ),
              MediaQuery(
                data: const MediaQueryData(disableAnimations: true),
                child: Builder(
                  builder: (context) {
                    mati = AppMotion.durasi(context, AppMotion.sedang);
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      );

      expect(normal, AppMotion.sedang);
      expect(mati, Duration.zero);
    });

    // 9-J8: jalur Jelajah → Detail memakai zoom kartu, jadi sampulnya tidak
    // lagi terbang sendiri (dua gerak sekaligus).
    testWidgets('Jelajah → Detail: RuteZoom tanpa Hero di kartu; id terkirim '
        'sebagai argumen', (tester) async {
      tester.view.physicalSize = hpPortrait;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: {AppRoutes.detailSirkel: (_) => const DetailSirkelScreen()},
            home: const JelajahScreen(),
          ),
        ),
      );

      final kartu = find.byType(SirkelCard).first;
      expect(
        find.descendant(of: kartu, matching: find.byType(Hero)),
        findsNothing,
      );
      final id = tester.widget<SirkelCard>(kartu).sirkel.id;

      await tester.tap(kartu);
      await tester.pumpAndSettle();

      final rute = ModalRoute.of(
        tester.element(find.byType(DetailSirkelScreen)),
      )!;
      expect(rute, isA<RuteZoom<dynamic>>());
      expect(rute.settings.name, AppRoutes.detailSirkel);
      expect(rute.settings.arguments, id);
    });

    testWidgets(
      'gabung: sisa kursi berkurang, tombol berganti, avatar muncul',
      (tester) async {
        // Sirkel yang belum diikuti, sisa kursi ≥ 2 (setelah gabung masih
        // "Sisa N kursi", bukan "Penuh"), dan jadwalnya tidak bentrok.
        final sirkel = DummyData.sirkelMendatang().firstWhere(
          (s) =>
              !DummyData.sudahGabung(s.id) &&
              !DummyData.adalahMentorSirkel(s.id) &&
              s.sisaKursi >= 2 &&
              DummyData.cariBentrok(s) == null,
        );
        final awal = sirkel.sisaKursi;
        await pasang(tester, DetailSirkelScreen(sirkelId: sirkel.id));
        expect(find.text(SirkelStrings.sisaKursi(awal)), findsOneWidget);

        await tester.tap(find.text(SirkelStrings.gabung));
        await tester.pumpAndSettle();

        // Animasi berhitung dari TweenAnimationBuilder<int>.
        expect(find.byType(TweenAnimationBuilder<int>), findsOneWidget);
        expect(find.text(SirkelStrings.sisaKursi(awal - 1)), findsOneWidget);
        expect(find.text(SirkelStrings.keluarSirkel), findsOneWidget);
        expect(find.text(SirkelStrings.gabung), findsNothing);
        // 8-J2: wajah pengguna kini menempati kursi di LingkaranKursi.
        expect(
          avatarDiKursiDetail(DummyData.penggunaAktif.nama),
          findsOneWidget,
        );
      },
    );

    testWidgets('gabung ke s4 (sisa 1 kursi) menampilkan "Penuh"', (
      tester,
    ) async {
      expect(DummyData.cariSirkel('s4')!.sisaKursi, 1);
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's4'));
      expect(find.text(SirkelStrings.sisaKursi(1)), findsOneWidget);

      await tester.tap(find.text(SirkelStrings.gabung));
      await tester.pumpAndSettle();

      // Hitung turun berakhir di 0 → "Penuh" (aturan 5-J1), bukan "Sisa 0 kursi".
      expect(labelStatus(SirkelStrings.penuh), findsOneWidget);
      expect(find.text(SirkelStrings.sisaKursi(0)), findsNothing);
      expect(find.text(SirkelStrings.keluarSirkel), findsOneWidget);
    });

    testWidgets('bookmark Detail memakai IkonSimpan dan berganti ikon', (
      tester,
    ) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
      expect(find.byType(IkonSimpan), findsOneWidget);

      await tester.tap(find.byTooltip(SirkelStrings.simpan));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.bookmark), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_border), findsNothing);
      // Skala kembali normal setelah denyut.
      final skala = tester.widget<AnimatedScale>(
        find.descendant(
          of: find.byType(IkonSimpan),
          matching: find.byType(AnimatedScale),
        ),
      );
      expect(skala.scale, 1);
    });

    testWidgets(
      'baris "Online · Pemula" memakai ModeBadge polos (rata judul)',
      (tester) async {
        await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
        expect(tester.widget<ModeBadge>(find.byType(ModeBadge)).polos, isTrue);
      },
    );

    testWidgets(
      'chip Online: jumlah hasil berganti dan kartu masuk dengan fade',
      (tester) async {
        await pasang(tester, const JelajahScreen());
        // Sirkel yang sudah selesai tidak dihitung.
        final semua = DummyData.sirkelMendatang().length;
        expect(find.text(JelajahStrings.jumlahHasil(semua)), findsOneWidget);

        // 9-J5: mode dipilih lewat menu chip Mode.
        await pilihChipMenuJ95(
          tester,
          JelajahStrings.chipMode,
          SirkelStrings.online,
        );

        final online = DummyData.sirkelMendatang()
            .where((s) => s.mode == ModeBelajar.online)
            .length;
        expect(find.text(JelajahStrings.jumlahHasil(online)), findsOneWidget);
        expect(find.byType(SirkelCard), findsWidgets);
        // Kartu hasil dibungkus TweenAnimationBuilder (fade masuk).
        expect(
          find.ancestor(
            of: find.byType(SirkelCard).first,
            matching: find.byType(TweenAnimationBuilder<double>),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('dialog Gabung: lingkaran kursi + konfeti, animasi berhenti', (
      tester,
    ) async {
      await bukaDialogGabung(tester, hpPortrait);

      // 8-J2: ilustrasi = LingkaranKursi dengan Konfeti di belakangnya; semua
      // gerak (pop kursi, konfeti sekali) sudah berhenti setelah settle.
      expect(ilustrasiDialog, findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.byType(Konfeti),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is PelukisKonfeti,
          ),
        ),
        findsNothing,
      );
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
  group('Iterasi 5 (5.5): tindak lanjut gerak & ikon simpan', () {
    testWidgets('keluar sirkel: avatar pengguna dilepas dari lingkaran kursi', (
      tester,
    ) async {
      final awal = DummyData.cariSirkel('s1')!.sisaKursi;
      final nama = DummyData.penggunaAktif.nama;
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
      await tester.pumpAndSettle();
      // 8-J2: wajah pengguna ada di LingkaranKursi.
      expect(avatarDiKursiDetail(nama), findsOneWidget);

      await tester.tap(find.text(SirkelStrings.keluarSirkel));
      await tester.pumpAndSettle();
      await tester.tap(find.text(SirkelStrings.keluar));
      await tester.pumpAndSettle();

      // Data langsung berubah; avatar yang ditahan selama animasi sudah lepas.
      expect(DummyData.sudahGabung('s1'), isFalse);
      // Kursi berganti (animasi skala) lalu wajah pengguna lepas dari
      // lingkaran; tidak ada animasi yang tersisa.
      expect(avatarDiKursiDetail(nama), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.text(SirkelStrings.sisaKursi(awal + 1)), findsOneWidget);
    });

    testWidgets('penanda simpan di SirkelCard memakai IkonSimpan', (
      tester,
    ) async {
      DummyData.toggleSimpanSirkel('s1');
      await pasang(
        tester,
        Scaffold(body: SirkelCard(sirkel: DummyData.cariSirkel('s1')!)),
      );

      expect(
        find.descendant(
          of: find.byType(SirkelCard),
          matching: find.byType(IkonSimpan),
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.bookmark), findsOneWidget);
    });
  });
  group('Iterasi 6 (6-J2): sheet aman keyboard, ketuk luar, tema gelap', () {
    testWidgets(
      'Laporkan di 915×412 + keyboard: kolom keterangan di atas keyboard',
      (tester) async {
        await pasang(
          tester,
          const DetailSirkelScreen(sirkelId: 's1'),
          ukuran: hpLandscape,
        );
        await tester.tap(find.byTooltip(SirkelStrings.lainnya));
        await tester.pumpAndSettle();
        await tester.tap(find.text(SirkelStrings.laporkan));
        await tester.pumpAndSettle();

        // Keyboard tiruan + padding sistem seperti HP nyata (7.5).
        aturKeyboardTiruan(tester);
        await tester.pumpAndSettle();
        // Sheet padat: kalimat penjelasan disembunyikan.
        expect(find.text(SirkelStrings.laporkanPesan), findsNothing);

        final kolom = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(TextField),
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
        expect(
          kotak.center.dy,
          lessThanOrEqualTo(hpLandscape.height - tinggiKeyboardLandscape),
        );
        // Tombol Kirim laporan tetap bisa dicapai dengan menggulir.
        final kirim = find.widgetWithText(
          FilledButton,
          SirkelStrings.kirimLaporan,
        );
        await Scrollable.ensureVisible(tester.element(kirim), alignment: 0.5);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(kirim).bottom,
          lessThanOrEqualTo(hpLandscape.height - tinggiKeyboardLandscape),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('ketuk area kosong melepas fokus; ketuk tombol tidak', (
      tester,
    ) async {
      tester.view.physicalSize = hpPortrait;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      var diketuk = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          builder: KetukTutupKeyboard.builder,
          home: Scaffold(
            body: Column(
              children: [
                const TextField(),
                TextButton(
                  onPressed: () => diketuk++,
                  child: const Text('Tombol'),
                ),
              ],
            ),
          ),
        ),
      );
      bool fokus() => tester
          .widget<EditableText>(find.byType(EditableText))
          .focusNode
          .hasFocus;

      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(fokus(), isTrue);

      // Tombol tetap menerima ketukan dan fokus tidak dilepas.
      await tester.tap(find.text('Tombol'));
      await tester.pump();
      expect(diketuk, 1);
      expect(fokus(), isTrue);

      // Area kosong di bawah kolom → keyboard turun.
      await tester.tapAt(const Offset(180, 600));
      await tester.pump();
      expect(fokus(), isFalse);
    });

    testWidgets('AppTheme.dark() merender Detail Sirkel tanpa error', (
      tester,
    ) async {
      tester.view.physicalSize = hpPortrait;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: ThemeMode.dark,
            home: const DetailSirkelScreen(sirkelId: 's1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final tema = Theme.of(tester.element(find.byType(DetailSirkelScreen)));
      expect(tema.brightness, Brightness.dark);
      expect(tema.colorScheme.brightness, Brightness.dark);
      // Tema komponen sama dengan tema terang (misalnya tombol pil 48).
      expect(
        tema.filledButtonTheme.style?.minimumSize?.resolve({}),
        AppTheme.light().filledButtonTheme.style?.minimumSize?.resolve({}),
      );
    });
  });

  group('Iterasi 6 (6-J3): Detail & Jelajah per tanggal', () {
    List<Sirkel> semua() => DummyData.sirkelMendatang();

    testWidgets(
      'Detail: jadwal tanggal lengkap + keterangan, anggota tanpa mentor',
      (tester) async {
        await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
        final s1 = DummyData.cariSirkel('s1')!;

        // "Kamis, 24 Desember 2026 · 19.00–20.30" + "3 hari lagi"/"Besok"/...
        expect(find.text(jadwalPanjang(s1)), findsOneWidget);
        expect(
          jadwalPanjang(s1),
          contains(formatRentangJam(s1.waktuMulai, s1.waktuSelesai)),
        );
        expect(find.text(keteranganWaktu(s1, DateTime.now())), findsOneWidget);
        // Judul "Anggota (n/kuota)" hanya menghitung peserta.
        expect(s1.anggota.any((a) => a.id == s1.mentor.id), isFalse);
        expect(
          find.text(SirkelStrings.anggota(s1.anggota.length, s1.kuota)),
          findsOneWidget,
        );
      },
    );

    test(
      'keteranganWaktu: "N hari lagi", "Besok", "Hari ini", "Sudah selesai"',
      () {
        final s1 = DummyData.cariSirkel('s1')!;
        final mulai = s1.waktuMulai;
        final tigaHariSebelum = mulai.subtract(const Duration(days: 3));
        expect(keteranganWaktu(s1, tigaHariSebelum), SirkelStrings.hariLagi(3));
        expect(
          keteranganWaktu(s1, mulai.subtract(const Duration(days: 1))),
          SirkelStrings.besok,
        );
        expect(
          keteranganWaktu(s1, mulai.subtract(const Duration(minutes: 1))),
          SirkelStrings.hariIni,
        );
        expect(
          keteranganWaktu(s1, mulai.add(const Duration(minutes: 1))),
          SirkelStrings.sedangBerlangsung,
        );
        expect(
          keteranganWaktu(s1, s1.waktuSelesai),
          SirkelStrings.sudahSelesai,
        );
      },
    );

    test(
      'format tanggal: "Kam, 24 Des · 19.00" dan "Kamis, 24 Desember 2026"',
      () {
        final waktu = DateTime(2026, 12, 24, 19);
        expect(formatTanggalJamSingkat(waktu), 'Kam, 24 Des · 19.00');
        expect(formatTanggalPanjang(waktu), 'Kamis, 24 Desember 2026');
        expect(
          formatRentangJam(waktu, waktu.add(const Duration(minutes: 90))),
          '19.00–20.30',
        );
      },
    );

    testWidgets(
      'SirkelCard: tanggal ringkas; sirkel selesai berlabel "Selesai"',
      (tester) async {
        final s1 = DummyData.cariSirkel('s1')!;
        await pasang(tester, Scaffold(body: SirkelCard(sirkel: s1)));
        expect(
          find.text(formatTanggalJamSingkat(s1.waktuMulai)),
          findsOneWidget,
        );

        final selesai = DummyData.cariSirkel(SirkelData.idSelesaiNadia)!;
        await pasang(tester, Scaffold(body: SirkelCard(sirkel: selesai)));
        expect(labelStatus(SirkelStrings.selesai), findsOneWidget);
        final warna = warnaLabelStatus(tester, SirkelStrings.selesai);
        final skema = Theme.of(tester.element(find.byType(SirkelCard)))
            .colorScheme;
        expect(warna, skema.onSurfaceVariant);
      },
    );

    test('rentang jam mulai: hanya sesi yang mulai di dalam rentang', () {
      const filter = FilterSirkel(jamDari: 18, jamSampai: 21);
      final hasil = saringSirkel(semua(), filter: filter);
      expect(filter.aktif, isTrue);
      expect(hasil, isNotEmpty);
      for (final s in hasil) {
        expect(s.waktuMulai.hour, inInclusiveRange(18, 21));
      }
      expect(
        hasil.length,
        semua()
            .where(
              (s) => s.waktuMulai.hour * 60 + s.waktuMulai.minute >= 18 * 60,
            )
            .where(
              (s) => s.waktuMulai.hour * 60 + s.waktuMulai.minute <= 21 * 60,
            )
            .length,
      );
      // Rentang penuh 07.00–21.00 tidak menyaring apa pun.
      expect(const FilterSirkel().aktif, isFalse);
      expect(saringSirkel(semua()).length, semua().length);
    });

    test('chip "Hari ini": hanya sesi pada tanggal acuan', () {
      final acuan = semua().first.waktuMulai;
      final hasil = saringSirkel(
        semua(),
        filter: const FilterSirkel(waktu: WaktuCepat.hariIni),
        hariIni: acuan,
      );
      expect(hasil, isNotEmpty);
      expect(hasil.every((s) => tanggalSama(s.waktuMulai, acuan)), isTrue);
    });

    Future<void> bukaFilter(WidgetTester tester) async {
      await pasang(tester, const JelajahScreen(), ukuran: const Size(400, 900));
      await tester.tap(find.byTooltip(JelajahStrings.tooltipFilter));
      await tester.pumpAndSettle();
    }

    Future<void> tampilkan(WidgetTester tester) async {
      final tombol = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(FilledButton),
      );
      await Scrollable.ensureVisible(tester.element(tombol), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(tombol);
      await tester.pumpAndSettle();
    }

    testWidgets(
      'filter Tanggal: DatePicker → InputChip, hasil hanya tanggal itu',
      (tester) async {
        await bukaFilter(tester);
        expect(find.text(JelajahStrings.kapanSaja), findsOneWidget);

        final pilih = find.text(JelajahStrings.pilihTanggal);
        await Scrollable.ensureVisible(tester.element(pilih), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(pilih);
        await tester.pumpAndSettle();
        expect(find.byType(DatePickerDialog), findsOneWidget);

        // Tanggal awal picker = hari ini; langsung OK.
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        final hariIni = DateTime.now();
        final chip = find.widgetWithText(
          InputChip,
          formatTanggalSingkat(hariIni),
        );
        expect(chip, findsOneWidget);

        await tampilkan(tester);
        final harapan = semua()
            .where((s) => tanggalSama(s.waktuMulai, hariIni))
            .length;
        expect(find.text(JelajahStrings.jumlahHasil(harapan)), findsOneWidget);

        // InputChip bisa dihapus → kembali "Kapan saja".
        await tester.tap(find.byTooltip(JelajahStrings.tooltipFilter));
        await tester.pumpAndSettle();
        final hapus = find.byTooltip(JelajahStrings.hapusTanggal);
        await Scrollable.ensureVisible(tester.element(hapus), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(hapus);
        await tester.pumpAndSettle();
        // Finder spesifik: Jelajah juga punya InputChip riwayat pencarian.
        expect(chip, findsNothing);
        await tampilkan(tester);
        expect(
          find.text(JelajahStrings.jumlahHasil(semua().length)),
          findsOneWidget,
        );
      },
    );

    testWidgets('filter Mata kuliah ringkas: 8 chip + "+N lainnya"', (
      tester,
    ) async {
      await bukaFilter(tester);
      final semuaMk = urutAbjad({for (final s in semua()) s.mataKuliah});
      expect(semuaMk.length, greaterThan(maksChipMataKuliah));
      List<String> labelChip() => tester
          .widgetList<FilterChip>(
            find.descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(FilterChip),
            ),
          )
          .map((c) => (c.label as Text).data!)
          .toList();
      final sisa = semuaMk.length - maksChipMataKuliah;

      // Ringkas: 8 mata kuliah pertama (abjad) + "+N lainnya".
      expect(labelChip(), semuaMk.take(maksChipMataKuliah).toList());
      final lainnya = find.text(SirkelStrings.chipLainnya(sisa));
      await Scrollable.ensureVisible(tester.element(lainnya), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(lainnya);
      await tester.pumpAndSettle();
      expect(labelChip(), semuaMk);

      // Pilih mata kuliah terakhir (di luar 8 pertama), lalu ringkas lagi:
      // mata kuliah terpilih tetap terlihat.
      final terakhir = semuaMk.last;
      final chipTerakhir = find.widgetWithText(FilterChip, terakhir);
      await Scrollable.ensureVisible(
        tester.element(chipTerakhir),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(chipTerakhir);
      await tester.pumpAndSettle();
      final ringkas = find.text(JelajahStrings.lebihSedikit);
      await Scrollable.ensureVisible(tester.element(ringkas), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(ringkas);
      await tester.pumpAndSettle();
      expect(labelChip(), [...semuaMk.take(maksChipMataKuliah), terakhir]);
      expect(find.text(SirkelStrings.chipLainnya(sisa - 1)), findsOneWidget);
    });

    testWidgets('filter Jam mulai: RangeSlider 18.00–21.00 menyaring hasil', (
      tester,
    ) async {
      await bukaFilter(tester);
      final slider = find.byType(RangeSlider);
      await Scrollable.ensureVisible(tester.element(slider), alignment: 0.5);
      await tester.pumpAndSettle();
      expect(tester.widget<RangeSlider>(slider).min, 7);
      expect(tester.widget<RangeSlider>(slider).max, 21);

      tester.widget<RangeSlider>(slider).onChanged!(const RangeValues(18, 21));
      await tester.pumpAndSettle();
      expect(
        find.text(JelajahStrings.rentangJam('18.00', '21.00')),
        findsOneWidget,
      );

      await tampilkan(tester);
      final harapan = saringSirkel(
        semua(),
        filter: const FilterSirkel(jamDari: 18),
      ).length;
      expect(find.text(JelajahStrings.jumlahHasil(harapan)), findsOneWidget);
      expect(harapan, lessThan(semua().length));
    });

    testWidgets('filter tanpa pilihan Hari; Switch kursi tetap ada', (
      tester,
    ) async {
      await bukaFilter(tester);
      expect(find.text('Hari'), findsNothing);
      expect(find.widgetWithText(FilterChip, 'Sen'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Switch),
        ),
        findsOneWidget,
      );
    });

    testWidgets('FAB "Buat sirkel" hanya untuk mentor', (tester) async {
      await pasang(tester, const JelajahScreen());
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.text(JelajahStrings.buatSirkel), findsNothing);

      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await tester.pumpWidget(const SizedBox());
      await pasang(tester, const JelajahScreen());
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.text(JelajahStrings.buatSirkel), findsOneWidget);
    });

    testWidgets('sirkel selesai: "Sudah selesai" di jadwal & tombol nonaktif', (
      tester,
    ) async {
      final selesai = DummyData.sirkelSelesai().firstWhere(
        (s) => !DummyData.sudahGabung(s.id),
      );
      await pasang(tester, DetailSirkelScreen(sirkelId: selesai.id));
      // Satu di keterangan jadwal, satu di tombol bar bawah.
      expect(find.text(SirkelStrings.sudahSelesai), findsNWidgets(2));
      final tombol = find.widgetWithText(
        FilledButton,
        SirkelStrings.sudahSelesai,
      );
      expect(tester.widget<FilledButton>(tombol).onPressed, isNull);
      expect(sirkelDari(tester).gabung(selesai.id), HasilGabung.sudahLewat);
    });
  });

  group('Iterasi 6 (6-J4): denah lokasi', () {
    Future<void> pasangDetail(
      WidgetTester tester,
      String id, {
      Size ukuran = hpPortrait,
    }) async {
      tester.view.physicalSize = ukuran;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            routes: {AppRoutes.denah: (_) => const DenahScreen()},
            home: DetailSirkelScreen(sirkelId: id),
          ),
        ),
      );
    }

    Future<void> ketukLihatDenah(WidgetTester tester) async {
      final tombol = find.text(SirkelStrings.lihatDenah);
      await Scrollable.ensureVisible(tester.element(tombol), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(tombol);
      await tester.pumpAndSettle();
    }

    int indeksTab(WidgetTester tester) =>
        DefaultTabController.of(tester.element(find.byType(TabBar))).index;

    testWidgets('Detail offline (Perpustakaan Lt. 2) → denah tab Lt. 2', (
      tester,
    ) async {
      final s2 = DummyData.cariSirkel('s2')!;
      expect(s2.lokasi, 'Perpustakaan Lt. 2');
      await pasangDetail(tester, 's2');
      await ketukLihatDenah(tester);

      expect(find.byType(DenahScreen), findsOneWidget);
      // Judul AppBar = nama ruang tujuan; kartu info juga menyebutnya.
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text(s2.lokasi),
        ),
        findsOneWidget,
      );
      expect(find.text(s2.lokasi), findsNWidgets(2));
      expect(find.text(SirkelStrings.lantai(1)), findsOneWidget);
      expect(find.text(SirkelStrings.lantai(3)), findsOneWidget);
      expect(indeksTab(tester), 1);
      expect(find.text(DenahData.cari(s2.lokasi)!.petunjuk), findsOneWidget);
      expect(find.text(jadwalRingkas(s2)), findsOneWidget);
      // 9-J26: denahnya diam, satu lantai yang tampil.
      expect(find.byType(InteractiveViewer), findsNothing);
      expect(gambarDenahJ26(2), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Ruang Diskusi B (Lt. 1) → tab Lt. 1; tab lain bisa dibuka', (
      tester,
    ) async {
      await pasangDetail(tester, 's3');
      await ketukLihatDenah(tester);
      expect(indeksTab(tester), 0);
      expect(find.text('Ruang Diskusi B'), findsWidgets);

      await tester.tap(find.text(SirkelStrings.lantai(3)));
      await tester.pumpAndSettle();
      expect(indeksTab(tester), 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sirkel online tidak punya tombol "Lihat denah"', (
      tester,
    ) async {
      await pasangDetail(tester, 's1');
      expect(find.text(SirkelStrings.lihatDenah), findsNothing);
    });

    testWidgets(
      'denah landscape 915×412: denah kiri, info kanan, tanpa error',
      (tester) async {
        await pasangDetail(tester, 's2', ukuran: hpLandscape);
        await ketukLihatDenah(tester);
        final denah = tester.getRect(gambarDenahJ26(2));
        final info = tester.getRect(find.byKey(DenahScreen.kunciInfo));
        expect(info.left, greaterThanOrEqualTo(denah.right - 1));
        expect(tester.takeException(), isNull);
      },
    );

    test('rute: Lt. 1 berakhir di tangga bila tujuan di Lt. 2', () {
      final tujuan = DenahData.cari('Perpustakaan Lt. 2')!;
      final lt1 = DenahData.rute(1, tujuan);
      expect(lt1.first, DenahData.pintuMasuk);
      expect(lt1.last, DenahData.pintuTangga);
      final lt2 = DenahData.rute(2, tujuan);
      expect(lt2.first, DenahData.pintuTangga);
      expect(lt2.last, DenahData.lantai[1].cari('Perpustakaan')!.pintu);
      expect(DenahData.rute(3, tujuan), isEmpty);
      // Semua ruang kampus sesi offline ada di denah.
      for (final ruang in DummyData.ruangKampus) {
        expect(DenahData.cari(ruang), isNotNull, reason: ruang);
      }
    });
  });

  group('6.5 (6-J5): konsistensi tampilan', () {
    testWidgets('LabelStatus: warna & ikon tetap tiap status', (tester) async {
      await pasang(
        tester,
        const Scaffold(
          body: Column(
            children: [
              LabelStatus(JenisStatus.penuh),
              LabelStatus(JenisStatus.selesai),
              LabelStatus(JenisStatus.berlangsung),
              LabelStatus(JenisStatus.terverifikasi),
              LabelStatus(JenisStatus.menunggu),
            ],
          ),
        ),
      );
      final skema = Theme.of(tester.element(find.byType(LabelStatus).first))
          .colorScheme;
      Color? warnaTeks(String teks) => warnaLabelStatus(tester, teks);
      Color? warnaIkon(IconData ikon) =>
          tester.widget<Icon>(find.byIcon(ikon)).color;

      expect(warnaTeks(SirkelStrings.penuh), skema.error);
      expect(warnaIkon(Icons.do_not_disturb_on_outlined), skema.error);
      expect(warnaTeks(SirkelStrings.selesai), skema.onSurfaceVariant);
      expect(warnaTeks(SirkelStrings.sedangBerlangsung), skema.tertiary);
      expect(warnaIkon(Icons.verified), skema.primary);
      // 9-C15: jam pasir digambar sendiri, warnanya tetap mengikuti teksnya.
      expect(warnaTeks(ProfilStrings.peranMenunggu), skema.tertiary);
      expect(
        tester.widget<IkonJamPasir>(find.byType(IkonJamPasir)).warna,
        skema.tertiary,
      );
      for (final jenis in JenisStatus.values) {
        expect(gayaStatus(skema, jenis).ikon, isNotNull);
      }
    });

    testWidgets('6.5b: LabelStatus aman di lebar sempit dan di FittedBox', (
      tester,
    ) async {
      // Lebar 80 px: teks terlipat/elipsis, tidak overflow ke kanan.
      await pasang(
        tester,
        const Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 80,
              child: LabelStatus(JenisStatus.berlangsung),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(labelStatus(SirkelStrings.sedangBerlangsung), findsOneWidget);
      expect(
        tester.getSize(labelStatus(SirkelStrings.sedangBerlangsung)).width,
        lessThanOrEqualTo(80),
      );

      // FittedBox: lebar tak terbatas, label tetap satu baris tanpa error.
      await pasang(
        tester,
        const Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 60,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: LabelStatus(JenisStatus.berlangsung),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(labelStatus(SirkelStrings.sedangBerlangsung), findsOneWidget);
    });

    testWidgets('kartu sirkel penuh memakai LabelStatus "Penuh"', (
      tester,
    ) async {
      final s1 = DummyData.cariSirkel('s1')!;
      await pasang(
        tester,
        Scaffold(
          body: SirkelCard(sirkel: s1.copyWith(kuota: s1.anggota.length)),
        ),
      );
      expect(labelStatus(SirkelStrings.penuh), findsOneWidget);
    });

    testWidgets('Detail: BarAksiBawah; Keluar sirkel berwarna error', (
      tester,
    ) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
      expect(find.byType(BarAksiBawah), findsOneWidget);

      final keluar = tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, SirkelStrings.keluarSirkel),
      );
      final skema = Theme.of(tester.element(find.byType(DetailSirkelScreen)))
          .colorScheme;
      expect(keluar.style?.foregroundColor?.resolve({}), skema.error);
      expect(keluar.style?.side?.resolve({})?.color, skema.error);
    });

    testWidgets('kolom keterangan Laporkan punya ikon awalan & penghitung', (
      tester,
    ) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
      await tester.tap(find.byTooltip(SirkelStrings.lainnya));
      await tester.pumpAndSettle();
      await tester.tap(find.text(SirkelStrings.laporkan));
      await tester.pumpAndSettle();

      final kolom = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      );
      final dekorasi = tester.widget<TextField>(kolom).decoration!;
      expect(dekorasi.labelText, SirkelStrings.komentarOpsional);
      // 9-R6: ikon kolom beberapa baris digambar sejajar baris pertama.
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byIcon(Icons.notes),
        ),
        findsOneWidget,
      );
      expect(tester.widget<TextField>(kolom).maxLength, 200);
    });

    testWidgets('Detail: SliverAppBar, kapsul judul tampil setelah digulir', (
      tester,
    ) async {
      final s1 = DummyData.cariSirkel('s1')!;
      for (final ukuran in [hpPortrait, hpLandscape]) {
        await pasang(
          tester,
          KeyedSubtree(
            key: UniqueKey(),
            child: const DetailSirkelScreen(sirkelId: 's1'),
          ),
          ukuran: ukuran,
        );
        await tester.pumpAndSettle();
        final appBar = find.byType(SliverAppBar);
        expect(appBar, findsOneWidget);
        expect(tester.widget<SliverAppBar>(appBar).pinned, isTrue);
        final judul = find.descendant(
          of: find.byType(AppBar),
          matching: find.text(s1.judul),
        );
        final kapsul = find.byKey(KapsulJudul.kunciKaca);

        // Header terbuka: judul hanya di konten, belum ada kapsulnya.
        expect(judul, findsNothing);
        expect(kapsul, findsNothing);
        expect(find.byTooltip(SirkelStrings.simpan), findsOneWidget);
        expect(find.byTooltip(SirkelStrings.lainnya), findsOneWidget);

        await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
        await tester.pumpAndSettle();
        expect(judul, findsOneWidget, reason: '$ukuran');
        expect(kapsul, findsOneWidget, reason: '$ukuran');
        // AppBar tetap terlihat (pinned) setelah digulir.
        expect(tester.getRect(find.byType(AppBar)).top, 0);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('id sirkel tidak ada: AppBar berjudul + EmptyState', (
      tester,
    ) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 'tidak-ada'));
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text(SirkelStrings.judulDetail),
        ),
        findsOneWidget,
      );
      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.text(SirkelStrings.tidakDitemukan), findsOneWidget);
    });

    testWidgets('label jam Filter memakai format jam bersama', (tester) async {
      await pasang(tester, const JelajahScreen());
      await tester.tap(find.byTooltip(JelajahStrings.tooltipFilter));
      await tester.pumpAndSettle();
      final rentang = JelajahStrings.rentangJam(
        formatJamMenitDari(FilterSirkel.jamMinimum, 0),
        formatJamMenitDari(FilterSirkel.jamMaksimum, 0),
      );
      await tester.dragUntilVisible(
        find.text(rentang),
        find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(Scrollable),
            )
            .first,
        const Offset(0, -200),
      );
      expect(find.text(rentang), findsOneWidget);
      expect(find.text(JelajahStrings.reset), findsOneWidget);
    });
  });

  group('Iterasi 7 (7-J1, 7-J2): FAB, chip satu baris, EmptyState kontekstual', () {
    /// Memasang ulang dari pohon kosong (GlobalKey static tur, lihat 6.5b).
    Future<void> pasangBaru(
      WidgetTester tester,
      Widget layar, {
      Size ukuran = hpPortrait,
      Map<String, WidgetBuilder> routes = const {},
    }) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      tester.view.physicalSize = ukuran;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: pasangDenganProvider(
            MaterialApp(theme: AppTheme.light(), home: layar, routes: routes),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder fabBuat() =>
        find.widgetWithText(FloatingActionButton, JelajahStrings.buatSirkel);

    /// Mata kuliah KRS pengguna aktif yang belum punya sirkel mendatang.
    String mataKuliahTanpaSirkel(Iterable<String> calon) {
      final ada = {for (final s in DummyData.sirkelMendatang()) s.mataKuliah};
      return calon.firstWhere((mk) => !ada.contains(mk));
    }

    testWidgets('FAB Buat sirkel melayang untuk mentor di 360, 915, 1280', (
      tester,
    ) async {
      for (final ukuran in [hpPortrait, hpLandscape, desktop]) {
        DummyData.resetUntukTes();
        await pasangBaru(tester, const JelajahScreen(), ukuran: ukuran);
        expect(fabBuat(), findsNothing, reason: 'peserta $ukuran');

        DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
        await pasangBaru(tester, const JelajahScreen(), ukuran: ukuran);
        expect(fabBuat(), findsOneWidget, reason: 'mentor $ukuran');
        // Kanan bawah layar.
        final fab = tester.getRect(fabBuat());
        expect(fab.right, greaterThan(ukuran.width / 2));
        expect(fab.bottom, greaterThan(ukuran.height / 2));
      }
    });

    testWidgets('kartu terakhir tidak tertutup FAB setelah digulir ke akhir', (
      tester,
    ) async {
      for (final ukuran in [hpPortrait, hpLandscape, desktop]) {
        DummyData.resetUntukTes();
        DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
        await pasangBaru(tester, const JelajahScreen(), ukuran: ukuran);
        final gulir = tester.state<ScrollableState>(
          find
              .descendant(
                of: find.byType(CustomScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        // 9-J5: tinggi kartu mengikuti isi, jadi maxScrollExtent hanya
        // perkiraan sampai kartu terakhir dibangun. Digulir ulang sampai
        // nilainya tetap (ujung daftar yang sebenarnya).
        final posisi = gulir.position;
        for (var i = 0; i < 10; i++) {
          final ujung = posisi.maxScrollExtent;
          posisi.jumpTo(ujung);
          await tester.pumpAndSettle();
          if (posisi.maxScrollExtent == ujung) break;
        }
        expect(posisi.pixels, posisi.maxScrollExtent, reason: '$ukuran');
        final idTerakhir = saringSirkel(DummyData.sirkelMendatang()).last.id;
        final kartuTerakhir = find.byWidgetPredicate(
          (w) => w is SirkelCard && w.sirkel.id == idTerakhir,
        );
        expect(kartuTerakhir, findsOneWidget, reason: '$ukuran');
        final kartu = tester.getRect(kartuTerakhir);
        // 9-J5: setelah digulir FAB bulat tanpa teks.
        final fab = tester.getRect(find.byType(FloatingActionButton));
        expect(kartu.bottom, lessThanOrEqualTo(fab.top), reason: '$ukuran');
      }
    });

    testWidgets(
      'mataKuliahAwal: InputChip + hasil terfilter; × menghapus filter',
      (tester) async {
        const mk = 'Struktur Data';
        await pasangBaru(tester, const JelajahScreen(mataKuliahAwal: mk));
        expect(find.widgetWithText(InputChip, mk), findsOneWidget);
        expect(
          tester.widget<SearchBar>(find.byType(SearchBar)).controller?.text,
          isEmpty,
        );
        final harapan = DummyData.sirkelMendatang()
            .where((s) => s.mataKuliah == mk)
            .length;
        expect(harapan, greaterThan(0));
        expect(find.text(JelajahStrings.jumlahHasil(harapan)), findsOneWidget);
        for (final k in tester.widgetList<SirkelCard>(
          find.byType(SirkelCard),
        )) {
          expect(k.sirkel.mataKuliah, mk);
        }

        await tester.tap(find.byTooltip(JelajahStrings.hapusFilterMataKuliah));
        await tester.pumpAndSettle();
        expect(find.byType(InputChip), findsNothing);
        expect(
          find.text(
            JelajahStrings.jumlahHasil(DummyData.sirkelMendatang().length),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Beranda akun TI angkatan 2024: kartu mata kuliah → Jelajah terfilter',
      (tester) async {
        expect(
          DummyData.daftarAkun(
            nama: 'Uji Informatika',
            nim: '241100123',
            email: 'ti2024.uji@kampus.ac.id',
            kataSandi: 'rahasia1',
          ),
          HasilDaftar.berhasil,
        );
        final ada = {for (final s in DummyData.sirkelMendatang()) s.mataKuliah};
        final krs = DummyData.mataKuliahKrs;
        final mk = krs.firstWhere(ada.contains);
        // Kartu di awal deretannya agar sudah dibangun (lazy).
        expect(krs.indexOf(mk), lessThan(2));

        await pasangBaru(tester, const MainShell());
        final item = find.descendant(
          of: find.byKey(BerandaScreen.kunciMataKuliah),
          matching: find.text(mk),
        );
        await Scrollable.ensureVisible(tester.element(item), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(item);
        await tester.pumpAndSettle();
        // 7-C1: kartu membuka sheet; "Lihat sirkel (N)" → Jelajah terfilter.
        final jumlah = DummyData.sirkelMendatang()
            .where((s) => s.mataKuliah == mk)
            .length;
        await tester.tap(find.text(BerandaStrings.lihatSirkel(jumlah)));
        await tester.pumpAndSettle();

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
      },
    );

    testWidgets(
      'EmptyState mata kuliah: Nadia tanpa aksi tambahan; "Lihat semua sirkel"',
      (tester) async {
        final mk = mataKuliahTanpaSirkel(DummyData.mataKuliahKrs);
        await pasangBaru(tester, JelajahScreen(mataKuliahAwal: mk));
        expect(
          find.text(JelajahStrings.kosongMataKuliahJudul(mk)),
          findsOneWidget,
        );
        expect(find.byType(TextButton), findsNothing);

        await ketukTerlihat(
          tester,
          find.widgetWithText(OutlinedButton, JelajahStrings.lihatSemuaSirkel),
        );
        expect(find.byType(InputChip), findsNothing);
        expect(
          find.text(
            JelajahStrings.jumlahHasil(DummyData.sirkelMendatang().length),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('EmptyState mata kuliah: Andi lolos syarat → "Jadi mentor"', (
      tester,
    ) async {
      DummyData.aktifkanAkunUntukTes(AkunData.kakakTingkat.email);
      final lolos = [
        for (final m in DummyData.akademikAktif().transkrip.keys)
          if (DummyData.cekSyaratMentor(m).lolos) m,
      ];
      final mk = mataKuliahTanpaSirkel(lolos);
      await pasangBaru(
        tester,
        JelajahScreen(mataKuliahAwal: mk),
        routes: {
          AppRoutes.pengajuanMentor: (_) => const PengajuanMentorScreen(),
        },
      );
      final jadiMentor = find.widgetWithText(
        TextButton,
        JelajahStrings.jadiMentor,
      );
      expect(jadiMentor, findsOneWidget);
      await ketukTerlihat(tester, jadiMentor);
      expect(find.byType(PengajuanMentorScreen), findsOneWidget);
    });

    testWidgets(
      'EmptyState mata kuliah: mentor terverifikasi → "Buat sirkel"',
      (tester) async {
        final mk = mataKuliahTanpaSirkel(DummyData.mataKuliahKrs);
        DummyData.jadikanMentorUntukTes(mataKuliah: [mk]);
        await pasangBaru(
          tester,
          JelajahScreen(mataKuliahAwal: mk),
          routes: {AppRoutes.buatSirkel: (_) => const BuatSirkelScreen()},
        );
        final buat = find.widgetWithText(TextButton, JelajahStrings.buatSirkel);
        expect(buat, findsOneWidget);
        expect(
          find.widgetWithText(TextButton, JelajahStrings.jadiMentor),
          findsNothing,
        );
        await ketukTerlihat(tester, buat);
        expect(find.byType(BuatSirkelScreen), findsOneWidget);
      },
    );

    testWidgets('EmptyState waktu: "Lihat semua tanggal" → Kapan saja', (
      tester,
    ) async {
      await pasangBaru(
        tester,
        JelajahScreen(hariIni: DateTime.now().add(const Duration(days: 60))),
      );
      await pilihChipMenuJ95(
        tester,
        JelajahStrings.chipWaktu,
        JelajahStrings.waktuMingguIni,
      );
      expect(find.text(JelajahStrings.kosongMingguIniJudul), findsOneWidget);

      await ketukTerlihat(
        tester,
        find.widgetWithText(OutlinedButton, JelajahStrings.lihatSemuaTanggal),
      );
      final chip = tester.widget<FilterChip>(
        find.widgetWithText(FilterChip, JelajahStrings.chipWaktu),
      );
      expect(chip.selected, isFalse);
      expect(find.byType(SirkelCard), findsWidgets);
    });

    testWidgets(
      'EmptyState kata kunci: "Atur ulang filter" mengosongkan pencarian',
      (tester) async {
        await pasangBaru(tester, const JelajahScreen());
        await tester.enterText(find.byType(SearchBar), 'zzz');
        await tester.pumpAndSettle();
        expect(find.text(JelajahStrings.kosongJudul), findsOneWidget);

        await ketukTerlihat(
          tester,
          find.widgetWithText(OutlinedButton, JelajahStrings.aturUlangFilter),
        );
        expect(
          tester.widget<SearchBar>(find.byType(SearchBar)).controller?.text,
          isEmpty,
        );
        expect(find.byType(SirkelCard), findsWidgets);
      },
    );
  });

  group('Iterasi 7 (7-J3): Selector di Detail Sirkel', () {
    testWidgets(
      'Detail memakai Selector<SirkelProvider, (int, int, bool, bool)>; gabung & '
      'keluar memperbarui "Anggota (n/kuota)" dan sisa kursi',
      (tester) async {
        // Sirkel mendatang yang belum diikuti, masih ada kursi, tidak bentrok.
        final sirkel = DummyData.sirkelMendatang().firstWhere(
          (s) =>
              !DummyData.sudahGabung(s.id) &&
              s.sisaKursi > 1 &&
              DummyData.cariBentrok(s) == null,
        );
        await pasang(tester, DetailSirkelScreen(sirkelId: sirkel.id));
        await tester.pumpAndSettle();

        expect(
          find.byWidgetPredicate(
            // 9-J3: record bertambah status dibatalkan (bar bawah berganti).
            (w) => w is Selector<SirkelProvider, (int, int, bool, bool)>,
          ),
          findsWidgets,
        );
        final awal = sirkel.anggota.length;
        final anggota = find.text(SirkelStrings.anggota(awal, sirkel.kuota));
        await gulirKeTengah(tester, anggota);
        expect(anggota, findsOneWidget);
        expect(
          find.text(SirkelStrings.sisaKursi(sirkel.sisaKursi)),
          findsOneWidget,
        );

        sirkelDari(tester).gabung(sirkel.id);
        await tester.pumpAndSettle();
        expect(
          find.text(SirkelStrings.anggota(awal + 1, sirkel.kuota)),
          findsOneWidget,
        );
        expect(
          find.text(SirkelStrings.sisaKursi(sirkel.sisaKursi - 1)),
          findsOneWidget,
        );
        expect(find.text(SirkelStrings.keluarSirkel), findsOneWidget);

        sirkelDari(tester).keluar(sirkel.id);
        await tester.pumpAndSettle();
        expect(anggota, findsOneWidget);
        expect(
          find.text(SirkelStrings.sisaKursi(sirkel.sisaKursi)),
          findsOneWidget,
        );
        expect(find.text(SirkelStrings.gabung), findsOneWidget);
      },
    );
  });

  group('Iterasi 7 (7-J4): audit akhir — Detail Sirkel tidak ditemukan', () {
    Finder tombolKembali() =>
        find.widgetWithText(OutlinedButton, SirkelStrings.kembaliKeJelajah);

    testWidgets('dari MainShell: "Kembali ke Jelajah" menutup Detail dan '
        'membuka tab Jelajah', (tester) async {
      await pasang(tester, const MainShell());
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byType(MainShell))).push(
        MaterialPageRoute<void>(
          builder: (_) => const DetailSirkelScreen(sirkelId: 'tidak-ada'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(SirkelStrings.tidakDitemukan), findsOneWidget);
      // Aksi utama OutlinedButton, tanpa FilledButton di EmptyState.
      expect(
        find.descendant(
          of: find.byType(EmptyState),
          matching: find.byType(FilledButton),
        ),
        findsNothing,
      );

      await ketukTerlihat(tester, tombolKembali());
      expect(find.byType(DetailSirkelScreen), findsNothing);
      expect(
        tester.state<MainShellState>(find.byType(MainShell)).indexAktif,
        MainShell.tabJelajah,
      );
    });

    testWidgets('tanpa halaman sebelumnya: diganti MainShell di tab Jelajah', (
      tester,
    ) async {
      tester.view.physicalSize = hpPortrait;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: const DetailSirkelScreen(sirkelId: 'tidak-ada'),
            routes: {AppRoutes.home: AppRoutes.routes[AppRoutes.home]!},
          ),
        ),
      );
      await tester.pumpAndSettle();

      await ketukTerlihat(tester, tombolKembali());
      expect(find.byType(DetailSirkelScreen), findsNothing);
      expect(
        tester.state<MainShellState>(find.byType(MainShell)).indexAktif,
        MainShell.tabJelajah,
      );
    });
  });

  group('6.5: render', () {
    testWidgets('Jelajah & sheet Filter: 4 ukuran × 2 tema, keyboard', (
      tester,
    ) async {
      await ujiRender(tester, () => const JelajahScreen());
      // 7-J2: InputChip filter mata kuliah dan EmptyState mata kuliah.
      await ujiRender(
        tester,
        () => const JelajahScreen(mataKuliahAwal: 'Struktur Data'),
      );
      await ujiRender(
        tester,
        () => const JelajahScreen(mataKuliahAwal: 'Pendidikan Pancasila'),
      );
      // Mentor: FAB Buat sirkel ikut tampil di semua ukuran (7-J1).
      await ujiRender(
        tester,
        () => const JelajahScreen(),
        sebelum: () =>
            DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']),
      );
      // 7-J4: EmptyState mentor "Tambah mata kuliah" (Andi mentor Kalkulus I,
      // mata kuliah lolos syarat tanpa sirkel). Setelah digulir ke akhir,
      // aksi EmptyState tidak tertutup FAB Buat sirkel.
      late String mkTambah;
      await ujiRender(
        tester,
        () => JelajahScreen(mataKuliahAwal: mkTambah),
        sebelum: () {
          DummyData.aktifkanAkunUntukTes(AkunData.kakakTingkat.email);
          final ada = {
            for (final s in DummyData.sirkelMendatang()) s.mataKuliah,
          };
          mkTambah = DummyData.akademikAktif().transkrip.keys.firstWhere(
            (m) =>
                m != 'Kalkulus I' &&
                !ada.contains(m) &&
                DummyData.cekSyaratMentor(m).lolos,
          );
          DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
        },
        siapkan: (tester) async {
          final tambah = find.widgetWithText(
            TextButton,
            JelajahStrings.tambahMataKuliah,
          );
          expect(tambah, findsOneWidget);
          await tester.drag(
            find.byType(CustomScrollView).first,
            const Offset(0, -2000),
          );
          await tester.pumpAndSettle();
          final fab = tester.getRect(find.byType(FloatingActionButton));
          for (final aksi in [
            tambah,
            find.widgetWithText(
              OutlinedButton,
              JelajahStrings.lihatSemuaSirkel,
            ),
          ]) {
            expect(
              tester.getRect(aksi).overlaps(fab),
              isFalse,
              reason:
                  'aksi ${tester.getRect(aksi)} vs FAB $fab di '
                  '${tester.view.physicalSize} '
                  '${Theme.of(tester.element(find.byType(FloatingActionButton))).brightness.name}',
            );
          }
        },
      );
      await ujiRender(
        tester,
        () => const JelajahScreen(),
        siapkan: (tester) async {
          await tester.tap(find.byTooltip(JelajahStrings.tooltipFilter));
          await tester.pumpAndSettle();
          expect(find.byType(BottomSheet), findsOneWidget);
        },
      );
      await ujiKeyboard(
        tester,
        () => const JelajahScreen(),
        find.byType(SearchBar),
      );
    });

    testWidgets('Detail Sirkel: anggota, gabung, penuh, selesai, mentor', (
      tester,
    ) async {
      final sekarang = DateTime.now();
      final penuh = DummyData.semuaSirkel
          .firstWhere((s) => s.penuh && !s.sudahSelesai(sekarang))
          .id;
      for (final id in ['s1', 's4', penuh, SirkelData.idSelesaiNadia]) {
        await ujiRender(tester, () => DetailSirkelScreen(sirkelId: id));
      }
      late String idMentor;
      await ujiRender(
        tester,
        () => DetailSirkelScreen(sirkelId: idMentor),
        sebelum: () => idMentor = buatSirkelBesok(),
      );
      await ujiRender(
        tester,
        () => const DetailSirkelScreen(sirkelId: 'tidak-ada'),
      );
      // Header sampul diciutkan (SliverAppBar ber-pin, judul di AppBar).
      await ujiRender(
        tester,
        () => const DetailSirkelScreen(sirkelId: 's1'),
        siapkan: (tester) async {
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -400),
          );
          await tester.pumpAndSettle();
        },
      );
    });

    testWidgets('dialog Gabung, Jadwal bentrok, dan konfirmasi Keluar', (
      tester,
    ) async {
      // Gabung s4 → dialog "Kamu resmi gabung!".
      await ujiRender(
        tester,
        () => const DetailSirkelScreen(sirkelId: 's4'),
        siapkan: (tester) async {
          await tester.tap(find.text(SirkelStrings.gabung));
          await tester.pumpAndSettle();
          expect(find.text(SirkelStrings.gabungJudul), findsOneWidget);
        },
      );
      // Gabung s7 → dialog jadwal bentrok.
      await ujiRender(
        tester,
        () => const DetailSirkelScreen(sirkelId: 's7'),
        siapkan: (tester) async {
          await tester.tap(find.text(SirkelStrings.gabung));
          await tester.pumpAndSettle();
          expect(find.text(SirkelStrings.bentrokJudul), findsOneWidget);
          // 7-J5: AlertDialog bisa digulir (aman di HP landscape).
          expect(
            tester.widget<AlertDialog>(find.byType(AlertDialog)).scrollable,
            isTrue,
          );
        },
      );
      // Keluar sirkel s1 → dialog konfirmasi.
      await ujiRender(
        tester,
        () => const DetailSirkelScreen(sirkelId: 's1'),
        siapkan: (tester) async {
          await tester.tap(find.text(SirkelStrings.keluarSirkel));
          await tester.pumpAndSettle();
          expect(find.text(SirkelStrings.keluarPesan), findsOneWidget);
          expect(
            tester.widget<AlertDialog>(find.byType(AlertDialog)).scrollable,
            isTrue,
          );
        },
      );
    });

    testWidgets('sheet Anggota, Profil mentor, dan Laporkan (+ keyboard)', (
      tester,
    ) async {
      await ujiRender(
        tester,
        () => const DetailSirkelScreen(sirkelId: 's1'),
        siapkan: (tester) async {
          await ketukTerlihat(tester, find.text(SirkelStrings.lihat));
          expect(find.byType(BottomSheet), findsOneWidget);
        },
      );
      await ujiRender(
        tester,
        () => const DetailSirkelScreen(sirkelId: 's1'),
        siapkan: (tester) async {
          await ketukTerlihat(
            tester,
            find.text(DummyData.cariSirkel('s1')!.mentor.nama),
          );
          expect(find.byType(BottomSheet), findsOneWidget);
        },
      );
      Future<void> bukaLaporkan(WidgetTester tester) async {
        await tester.tap(find.byTooltip(SirkelStrings.lainnya));
        await tester.pumpAndSettle();
        await tester.tap(find.text(SirkelStrings.laporkan));
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsOneWidget);
      }

      await ujiRender(
        tester,
        () => const DetailSirkelScreen(sirkelId: 's1'),
        siapkan: bukaLaporkan,
      );
      await ujiKeyboard(
        tester,
        () => const DetailSirkelScreen(sirkelId: 's1'),
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(TextField),
        ),
        siapkan: bukaLaporkan,
      );
    });

    testWidgets(
      '7-J5: showSheetPilihan — isi panjang utuh, bisa digulir, aturan sheet',
      (tester) async {
        const jumlah = 12;
        await ujiRender(
          tester,
          () => Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showSheetPilihan<int>(
                    context,
                    builder: (sheetContext) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < jumlah; i++)
                          ListTile(
                            title: Text('Pilihan $i'),
                            subtitle: const Text('Keterangan singkat'),
                            onTap: () => Navigator.of(sheetContext).pop(i),
                          ),
                      ],
                    ),
                  ),
                  child: const Text('buka'),
                ),
              ),
            ),
          ),
          siapkan: (tester) async {
            await tester.tap(find.text('buka'));
            await tester.pumpAndSettle();
            final sheet = tester.widget<BottomSheet>(find.byType(BottomSheet));
            // 9-J8: pegangan digambar di atas kaca, bukan bawaan BottomSheet.
            expect(sheet.showDragHandle, isFalse);
            expect(find.byType(PeganganSheet), findsOneWidget);
            expect(sheet.constraints?.maxWidth, AppSizes.sheetMaxWidth);
            // useSafeArea: sheet tidak menutupi status bar.
            final kotak = tester.getRect(find.byType(BottomSheet));
            final view = tester.view;
            expect(
              kotak.top,
              greaterThanOrEqualTo(view.padding.top / view.devicePixelRatio),
            );
            // Seluruh isi bisa digulir: pilihan terakhir bisa dicapai & diketuk.
            final terakhir = find.text('Pilihan ${jumlah - 1}');
            await Scrollable.ensureVisible(
              tester.element(terakhir),
              alignment: 0.5,
            );
            await tester.pumpAndSettle();
            expect(terakhir.hitTestable(), findsOneWidget);
          },
        );
      },
    );

    testWidgets('Denah lokasi (offline s2)', (tester) async {
      await ujiRender(
        tester,
        () => DenahScreen(
          argumen: DenahArgumen(
            lokasi: DummyData.cariSirkel('s2')!.lokasi,
            sirkelId: 's2',
          ),
        ),
      );
    });
  });

  group('Iterasi 8 (8-J1): tema, WarnaSirkel, dan gerak bersama', () {
    /// Rasio kontras WCAG dua warna (luminansi relatif).
    double kontras(Color a, Color b) {
      final la = a.computeLuminance();
      final lb = b.computeLuminance();
      final terang = la > lb ? la : lb;
      final gelap = la > lb ? lb : la;
      return (terang + 0.05) / (gelap + 0.05);
    }

    /// Memasang [isi] dengan tema terang; [animasiMati] meniru pengaturan
    /// "kurangi gerak" (MediaQuery.disableAnimations).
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
          home: Scaffold(body: isi),
        ),
      );
    }

    test(
      'tema terang & gelap mendaftarkan WarnaSirkel; sorotan dari skema',
      () {
        final terang = AppTheme.light();
        final gelap = AppTheme.dark();
        final wTerang = terang.extension<WarnaSirkel>();
        final wGelap = gelap.extension<WarnaSirkel>();
        expect(wTerang, isNotNull);
        expect(wGelap, isNotNull);
        expect(wTerang!.sorotan, terang.colorScheme.primary);
        expect(wTerang.onSorotan, terang.colorScheme.onPrimary);
        expect(wGelap!.sorotan, gelap.colorScheme.primaryContainer);
        expect(wGelap.onSorotan, gelap.colorScheme.onPrimaryContainer);
        // Aksen terang & gelap berbeda (gelap sedikit lebih terang).
        expect(wTerang.aksen, isNot(wGelap.aksen));
      },
    );

    test('kontras teks on* terhadap latarnya ≥ 4,5 di terang & gelap', () {
      for (final tema in [AppTheme.light(), AppTheme.dark()]) {
        final w = tema.extension<WarnaSirkel>()!;
        final pasangan = {
          'aksen': (w.onAksen, w.aksen),
          'aksenContainer': (w.onAksenContainer, w.aksenContainer),
          'lembutContainer': (w.onLembutContainer, w.lembutContainer),
          'sorotan': (w.onSorotan, w.sorotan),
        };
        for (final MapEntry(key: nama, value: (teks, latar))
            in pasangan.entries) {
          expect(
            kontras(teks, latar),
            greaterThanOrEqualTo(4.5),
            reason: '$nama ${tema.brightness.name}',
          );
        }
      }
    });

    test('lerp WarnaSirkel di t = 0 dan t = 1 sama dengan ujungnya', () {
      final a = AppTheme.light().extension<WarnaSirkel>()!;
      final b = AppTheme.dark().extension<WarnaSirkel>()!;
      expect(a.lerp(b, 0).aksen, a.aksen);
      expect(a.lerp(b, 1).aksen, b.aksen);
      expect(a.copyWith(aksen: b.aksen).aksen, b.aksen);
    });

    testWidgets('context.warna membaca WarnaSirkel tema aktif', (tester) async {
      WarnaSirkel? dibaca;
      await pasangIsi(
        tester,
        Builder(
          builder: (context) {
            dibaca = context.warna;
            return const SizedBox.shrink();
          },
        ),
      );
      final harapan = AppTheme.light().extension<WarnaSirkel>()!;
      expect(dibaca?.aksen, harapan.aksen);
      expect(dibaca?.lembutContainer, harapan.lembutContainer);
      expect(dibaca?.sorotan, harapan.sorotan);
    });

    test('FAB memakai warna aksen (Von Restorff), kartu radius 24', () {
      final tema = AppTheme.light();
      final w = tema.extension<WarnaSirkel>()!;
      expect(tema.floatingActionButtonTheme.backgroundColor, w.aksen);
      expect(tema.floatingActionButtonTheme.foregroundColor, w.onAksen);
      // 9-J15: kartu & chip berbahan kaca isi.
      final bentuk = tema.cardTheme.shape! as BentukKaca;
      expect(bentuk.borderRadius, BorderRadius.circular(AppSizes.radiusM));
      expect(AppSizes.radiusM, 24);
      expect((tema.chipTheme.shape! as BentukKaca).borderRadius, isNull);
      // 9-C20: kaca biru muda, bukan lagi primary pekat.
      expect(
        tema.navigationBarTheme.indicatorColor,
        tema.colorScheme.primaryContainer,
      );
      expect(tema.textTheme.titleLarge?.fontWeight, FontWeight.w800);
    });

    testWidgets('KetukMengecil: mengecil saat ditekan, onTap tetap jalan', (
      tester,
    ) async {
      var diketuk = 0;
      await pasangIsi(
        tester,
        Center(
          child: KetukMengecil(
            child: InkWell(
              onTap: () => diketuk++,
              child: const SizedBox(
                width: 200,
                height: 80,
                child: Text('kartu'),
              ),
            ),
          ),
        ),
      );
      // 9-J9: skalanya digerakkan pegas (dulu AnimatedScale).
      double skala() =>
          tester.state<KetukMengecilState>(find.byType(KetukMengecil)).skala;
      expect(skala(), 1);

      final jari = await tester.startGesture(
        tester.getCenter(find.text('kartu')),
      );
      await tester.pump();
      await tester.pump(AppMotion.tekan);
      expect(skala(), AppMotion.skalaTekan);
      await jari.up();
      await tester.pumpAndSettle();
      expect(skala(), 1);
      expect(diketuk, 1);

      // Ketukan biasa tetap sampai ke InkWell (Listener tidak merebutnya).
      await tester.tap(find.text('kartu'));
      await tester.pumpAndSettle();
      expect(diketuk, 2);
      expect(skala(), 1);
    });

    testWidgets('KetukMengecil enabled: false tidak bergerak saat ditekan', (
      tester,
    ) async {
      await pasangIsi(
        tester,
        const KetukMengecil(enabled: false, child: Text('kartu')),
      );
      expect(find.text('kartu'), findsOneWidget);
      final jari = await tester.startGesture(
        tester.getCenter(find.text('kartu')),
      );
      await tester.pump();
      await tester.pump(AppMotion.tekan);
      expect(
        tester.state<KetukMengecilState>(find.byType(KetukMengecil)).skala,
        1,
      );
      await jari.up();
      await tester.pumpAndSettle();
    });

    List<double> opasitas(WidgetTester tester) => [
      for (final f in tester.widgetList<FadeTransition>(
        find.descendant(
          of: find.byType(ItemMasukBertahap),
          matching: find.byType(FadeTransition),
        ),
      ))
        f.opacity.value,
    ];

    testWidgets('MasukBertahap: mulai transparan, selesai semua opasitas 1', (
      tester,
    ) async {
      await pasangIsi(
        tester,
        SingleChildScrollView(
          child: MasukBertahap(
            children: [for (var i = 0; i < 8; i++) Text('item $i')],
          ),
        ),
      );
      expect(find.byType(ItemMasukBertahap), findsNWidgets(8));
      expect(opasitas(tester).first, 0);
      await tester.pumpAndSettle();
      expect(opasitas(tester), everyElement(1.0));
      // Item terakhir sudah di tempatnya (geser 12 px selesai).
      expect(
        tester.getTopLeft(find.text('item 7')).dy,
        tester.getBottomLeft(find.text('item 6')).dy,
      );
    });

    testWidgets('MasukBertahap tidak diulang saat rebuild', (tester) async {
      Widget susun(String akhiran) => MasukBertahap.builder(
        itemCount: 3,
        itemBuilder: (context, i) => Text('item $i$akhiran'),
      );
      await pasangIsi(tester, susun(''));
      await tester.pumpAndSettle();
      await pasangIsi(tester, susun('!'));
      await tester.pump();
      expect(find.text('item 0!'), findsOneWidget);
      expect(opasitas(tester), everyElement(1.0));
    });

    // 8.1c: tema yang isinya sama harus setara (==), agar MaterialApp tidak
    // menjalankan animasi tema setiap kali dibangun ulang.
    test(
      'AppTheme.light()/dark() dibuat ulang tetap setara (== & hashCode)',
      () {
        expect(AppTheme.light(), AppTheme.light());
        expect(AppTheme.light().hashCode, AppTheme.light().hashCode);
        expect(AppTheme.dark(), AppTheme.dark());
        expect(AppTheme.dark().hashCode, AppTheme.dark().hashCode);
        expect(AppTheme.light(), isNot(AppTheme.dark()));
      },
    );

    test('WarnaSirkel: warna sama setara, satu warna beda tidak setara', () {
      final skema = AppTheme.light().colorScheme;
      final a = WarnaSirkel.terang(skema);
      final b = WarnaSirkel.terang(skema);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      final beda = a.copyWith(aksen: a.onAksen);
      expect(beda, isNot(a));
      expect(a.copyWith(onSorotan: a.sorotan), isNot(a));
      expect(a.copyWith(cincinIndigo: a.cincinUngu), isNot(a));
    });

    testWidgets('MaterialApp dipasang ulang dengan AppTheme.light() baru: '
        'tanpa animasi tema', (tester) async {
      Widget aplikasi() => MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: SizedBox.shrink()),
      );
      await tester.pumpWidget(aplikasi());
      await tester.pumpAndSettle();
      await tester.pumpWidget(aplikasi());
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('MasukBertahap langsung tampil bila animasi dimatikan', (
      tester,
    ) async {
      await pasangIsi(
        tester,
        MasukBertahap(children: [for (var i = 0; i < 4; i++) Text('item $i')]),
        animasiMati: true,
      );
      expect(opasitas(tester), everyElement(1.0));
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
  group('Iterasi 8 (8-J2): SirkelCard, Jelajah, Detail, LingkaranKursi', () {
    final scheme = AppTheme.light().colorScheme;

    /// Pil merah "Sisa N kursi" di sampul SirkelCard.
    Finder pilKritis(int sisa) => find.ancestor(
      of: find.text(SirkelStrings.sisaKursi(sisa)),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is ShapeDecoration &&
            (w.decoration! as ShapeDecoration).color == scheme.errorContainer,
      ),
    );

    LinearProgressIndicator barKartu(WidgetTester tester) => tester.widget(
      find.descendant(
        of: find.byType(SirkelCard),
        matching: find.byType(LinearProgressIndicator),
      ),
    );

    testWidgets('SirkelCard: bar keterisian = anggota/kuota; sisa > 2 di '
        'baris jadwal, sisa ≤ 2 jadi pil merah di sampul', (tester) async {
      final s1 = DummyData.cariSirkel('s1')!;
      expect(s1.sisaKursi, greaterThan(SirkelCard.batasKursiKritis));
      await pasang(tester, Scaffold(body: SirkelCard(sirkel: s1)));
      expect(barKartu(tester).value, s1.anggota.length / s1.kuota);
      expect(barKartu(tester).color, scheme.primary);
      expect(find.text(SirkelStrings.sisaKursi(s1.sisaKursi)), findsOneWidget);
      expect(pilKritis(s1.sisaKursi), findsNothing);
      // Pil kiri atas: mode + lokasi singkat.
      expect(
        tester.widget<ModeBadge>(find.byType(ModeBadge)).lokasi,
        s1.lokasi,
      );

      final s4 = DummyData.cariSirkel('s4')!; // sisa 1 kursi
      await pasang(tester, Scaffold(body: SirkelCard(sirkel: s4)));
      // Sampul & badge berganti dengan cross-fade; tunggu sampai selesai.
      await tester.pumpAndSettle();
      expect(barKartu(tester).value, s4.anggota.length / s4.kuota);
      expect(barKartu(tester).color, scheme.error);
      expect(find.text(SirkelStrings.sisaKursi(1)), findsOneWidget);
      expect(pilKritis(1), findsOneWidget);
      expect(
        tester.getRect(pilKritis(1)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(CoverImage)).bottom),
      );
      expect(
        barKartu(tester).semanticsLabel,
        SirkelStrings.semantikKeterisian(s4.anggota.length, s4.kuota),
      );
    });

    testWidgets('8.2b: SirkelCard selebar 165 (Sisa 1 kursi + disimpan + '
        'lokasi panjang) tanpa overflow, status tetap tampil', (tester) async {
      DummyData.toggleSimpanSirkel('s4');
      final s4 = DummyData.cariSirkel(
        's4',
      )!.copyWith(lokasi: 'Ruang Diskusi Lantai 3 Gedung Utama Kampus Selatan');
      expect(s4.sisaKursi, 1);
      for (final lebar in [165.0, 200.0, 320.0]) {
        await pasang(
          tester,
          Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: lebar,
                child: SirkelCard(sirkel: s4, compact: true),
              ),
            ),
          ),
          ukuran: desktop,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'lebar $lebar');
        expect(
          find.text(SirkelStrings.sisaKursi(1)),
          findsOneWidget,
          reason: 'lebar $lebar',
        );
        expect(find.byIcon(Icons.bookmark), findsOneWidget);
      }
      // Sempit: lokasi disembunyikan lebih dulu; lebar: lokasi tampil.
      await pasang(
        tester,
        Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 165, child: SirkelCard(sirkel: s4)),
          ),
        ),
        ukuran: desktop,
      );
      await tester.pumpAndSettle();
      expect(tester.widget<ModeBadge>(find.byType(ModeBadge)).lokasi, isNull);
      await pasang(
        tester,
        Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 400, child: SirkelCard(sirkel: s4)),
          ),
        ),
        ukuran: desktop,
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<ModeBadge>(find.byType(ModeBadge)).lokasi,
        s4.lokasi,
      );
    });

    testWidgets('LingkaranKursi: kursi terisi = anggota, kosong = sisa, '
        'semantics; kuota di atas maksKursi: wajah + titik', (tester) async {
      final semantik = tester.ensureSemantics();
      final s1 = DummyData.cariSirkel('s1')!;
      await pasang(
        tester,
        Scaffold(
          body: Center(
            child: LingkaranKursi(kuota: s1.kuota, anggota: s1.anggota),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final lingkaran = find.byType(LingkaranKursi);
      expect(
        find.descendant(of: lingkaran, matching: find.byType(UserAvatar)),
        findsNWidgets(s1.anggota.length),
      );
      expect(
        find.descendant(
          of: lingkaran,
          matching: find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is PelukisKursiKosong,
          ),
        ),
        findsNWidgets(s1.sisaKursi),
      );
      expect(
        find.text(SirkelStrings.kursiTerisiAngka(s1.anggota.length, s1.kuota)),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          SirkelStrings.semantikKeterisian(s1.anggota.length, s1.kuota),
        ),
        findsOneWidget,
      );
      expect(tester.hasRunningAnimations, isFalse);

      await pasang(
        tester,
        Scaffold(
          body: Center(
            child: LingkaranKursi(
              key: const ValueKey('kuota-besar'),
              kuota: LingkaranKursi.maksKursi + 8,
              anggota: s1.anggota,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // 9-E13: wajah tetap tampil; kursi lainnya berupa titik.
      expect(s1.anggota.length, lessThanOrEqualTo(LingkaranKursi.maksWajah));
      expect(find.byType(UserAvatar), findsNWidgets(s1.anggota.length));
      final titik = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((c) => c.painter)
          .whereType<PelukisTitikKursi>()
          .single;
      expect(titik.jumlah, LingkaranKursi.maksKursi + 8 - s1.anggota.length);
      expect(titik.terisi, 0);
      expect(
        find.text(
          SirkelStrings.kursiTerisiAngka(
            s1.anggota.length,
            LingkaranKursi.maksKursi + 8,
          ),
        ),
        findsOneWidget,
      );
      semantik.dispose();
    });

    test('LingkaranKursi: ukuran kursi tidak saling menempel', () {
      for (final n in [2, 4, 6, 8, 10, 12]) {
        const u = 200.0;
        final d = LingkaranKursi.ukuranKursi(n, u);
        final a = LingkaranKursi.pusatKursi(0, n, u);
        final b = LingkaranKursi.pusatKursi(1, n, u);
        expect((a - b).distance, greaterThanOrEqualTo(d), reason: 'n = $n');
        // Kursi pertama di jam 12.
        expect(a.dx, closeTo(u / 2, 1e-9));
      }
    });

    testWidgets('LingkaranKursi sorotIndeks: kursi berbingkai aksen', (
      tester,
    ) async {
      final s1 = DummyData.cariSirkel('s1')!;
      await pasang(
        tester,
        Scaffold(
          body: Center(
            child: LingkaranKursi(
              kuota: s1.kuota,
              anggota: s1.anggota,
              sorotIndeks: 0,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final aksen = AppTheme.light().extension<WarnaSirkel>()!.aksen;
      expect(
        find.descendant(
          of: find.byType(LingkaranKursi),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Container &&
                w.decoration is BoxDecoration &&
                (w.decoration! as BoxDecoration).color == aksen,
          ),
        ),
        findsOneWidget,
      );
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('gabung lewat tombol: dialog memuat LingkaranKursi (kursi '
        'pengguna disorot) + Konfeti; "Lihat jadwal" membuka Sirkel Saya', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      tester.view.physicalSize = hpPortrait;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: const DetailSirkelScreen(sirkelId: 's4'),
            routes: {AppRoutes.sirkelSaya: (_) => const SirkelSayaScreen()},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(SirkelStrings.gabung));
      await tester.pumpAndSettle();

      expect(find.text(SirkelStrings.gabungJudul), findsOneWidget);
      expect(ilustrasiDialog, findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.byType(Konfeti),
        ),
        findsOneWidget,
      );
      final s4 = DummyData.cariSirkel('s4')!;
      final indeks = s4.anggota.indexWhere(
        (a) => a.id == DummyData.penggunaAktif.id,
      );
      expect(indeks, greaterThanOrEqualTo(0));
      expect(
        tester.widget<LingkaranKursi>(ilustrasiDialog).sorotIndeks,
        indeks,
      );
      // Kursi pengguna di Detail juga "mendarat" (sorot).
      expect(
        tester
            .widget<LingkaranKursi>(
              find.descendant(
                of: find.byType(DetailSirkelScreen),
                matching: find.byType(LingkaranKursi),
              ),
            )
            .sorotIndeks,
        indeks,
      );
      // Aksi utama lebar penuh (selebar TextButton "Nanti" di bawahnya).
      final lihat = find.widgetWithText(
        FilledButton,
        SirkelStrings.lihatJadwal,
      );
      final nanti = find.widgetWithText(TextButton, SirkelStrings.nanti);
      expect(tester.getSize(lihat).width, tester.getSize(nanti).width);
      expect(tester.getSize(lihat).width, greaterThan(200));
      expect(
        tester.getTopLeft(lihat).dy,
        lessThan(tester.getTopLeft(nanti).dy),
      );
      await tester.tap(lihat);
      await tester.pumpAndSettle();
      expect(find.byType(SirkelSayaScreen), findsOneWidget);
    });

    testWidgets('Detail: eyebrow mata kuliah · semester, "Gratis", ajakan '
        'kursi untuk yang belum gabung', (tester) async {
      final s4 = DummyData.cariSirkel('s4')!;
      expect(DummyData.sudahGabung('s4'), isFalse);
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's4'));
      await tester.pumpAndSettle();
      final semester = KurikulumData.cari(s4.mataKuliah)?.semester;
      final eyebrow = semester == null
          ? s4.mataKuliah
          : SirkelStrings.mataKuliahSemester(
              s4.mataKuliah,
              AppStrings.labelSemester(semester),
            );
      expect(find.text(eyebrow.toUpperCase()), findsOneWidget);
      expect(find.text(SirkelStrings.gratis), findsOneWidget);
      expect(
        find.text(SirkelStrings.kursiKosong(s4.sisaKursi)),
        findsOneWidget,
      );
      await gulirKeTengah(tester, find.text(SirkelStrings.ajakanKursi));
      expect(find.text(SirkelStrings.ajakanKursi), findsOneWidget);

      // Anggota (Nadia di s1): label "Kamu anggota", tanpa ajakan.
      await pasang(
        tester,
        const DetailSirkelScreen(key: ValueKey('s1'), sirkelId: 's1'),
      );
      await tester.pumpAndSettle();
      expect(find.text(SirkelStrings.kamuAnggota), findsOneWidget);
      expect(find.text(SirkelStrings.ajakanKursi), findsNothing);
    });

    testWidgets('Detail: ketuk LingkaranKursi membuka sheet anggota', (
      tester,
    ) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
      await tester.pumpAndSettle();
      final lingkaran = find.byType(LingkaranKursi);
      await gulirKeTengah(tester, lingkaran);
      await tester.tap(lingkaran);
      await tester.pumpAndSettle();
      final s1 = DummyData.cariSirkel('s1')!;
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(
            SirkelStrings.anggota(s1.anggota.length, s1.kuota),
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Jelajah: judul + subjudul, tombol filter di luar kolom cari '
        'dengan Badge jumlah filter aktif, urutan aktif tertulis', (
      tester,
    ) async {
      await pasang(tester, const JelajahScreen());
      await tester.pumpAndSettle();
      expect(find.text(JelajahStrings.judul), findsOneWidget);
      expect(find.text(JelajahStrings.subjudul), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SearchBar),
          matching: find.byTooltip(JelajahStrings.tooltipFilter),
        ),
        findsNothing,
      );
      Badge badge() => tester.widget<Badge>(find.byType(Badge));
      expect(badge().isLabelVisible, isFalse);
      // 9-J5: cukup nama urutannya (ikon swap_vert sudah menjelaskan).
      expect(
        find.widgetWithText(
          TextButton,
          JelajahStrings.labelUrutan(UrutanSirkel.relevan),
        ),
        findsOneWidget,
      );

      // Filter mata kuliah awal + chip Online = 2 filter aktif.
      await pasang(
        tester,
        const JelajahScreen(
          key: ValueKey('mk'),
          mataKuliahAwal: 'Struktur Data',
        ),
      );
      await tester.pumpAndSettle();
      expect(badge().isLabelVisible, isTrue);
      expect(
        find.descendant(of: find.byType(Badge), matching: find.text('1')),
        findsOneWidget,
      );
      // 9-J5: Online lewat menu chip Mode (helper menggulir baris chip dulu).
      await pilihChipMenuJ95(
        tester,
        JelajahStrings.chipMode,
        SirkelStrings.online,
      );
      expect(
        find.descendant(of: find.byType(Badge), matching: find.text('2')),
        findsOneWidget,
      );
    });

    test('FilterSirkel.jumlahAktif menghitung setiap penyaring', () {
      expect(const FilterSirkel().jumlahAktif, 0);
      expect(const FilterSirkel(urutan: UrutanSirkel.terdekat).jumlahAktif, 0);
      // 9-J5: waktu cepat dihitung satu, sama dengan tanggal.
      expect(const FilterSirkel(waktu: WaktuCepat.hariIni).jumlahAktif, 1);
      expect(
        FilterSirkel(
          mataKuliah: const {'Kalkulus I', 'Struktur Data'},
          mode: ModeBelajar.online,
          tanggal: DateTime(2026, 12, 24),
          jamDari: 9,
          hanyaAdaKursi: true,
        ).jumlahAktif,
        6,
      );
    });

    testWidgets('render Detail setelah gabung (kursi disorot): 4 ukuran × 2 '
        'tema', (tester) async {
      await ujiRender(
        tester,
        () => const DetailSirkelScreen(sirkelId: 's4'),
        siapkan: (tester) async {
          await tester.tap(find.text(SirkelStrings.gabung));
          await tester.pumpAndSettle();
          // 9.3b: dialog gabung lebih tinggi (Ajak teman); di 915×412 "Nanti"
          // berada di bawah area gulir dialog → digulir dulu.
          await ketukTerlihat(tester, find.text(SirkelStrings.nanti));
          expect(find.byType(Dialog), findsNothing);
          expect(find.byType(LingkaranKursi), findsOneWidget);
        },
      );
    });
  });

  group('Iterasi 8 (8-J3): sheet & widget sirkel clean-playful', () {
    WarnaSirkel warnaDari(WidgetTester tester, Finder di) =>
        Theme.of(tester.element(di)).extension<WarnaSirkel>()!;

    Future<void> bukaProfilMentor(WidgetTester tester, String sirkelId) async {
      await pasang(tester, DetailSirkelScreen(sirkelId: sirkelId));
      final mentor = DummyData.cariSirkel(sirkelId)!.mentor;
      final nama = find.text(mentor.nama).first;
      await gulirKeTengah(tester, nama);
      await tester.tap(nama);
      await tester.pumpAndSettle();
    }

    testWidgets('Filter: jumlah filter aktif di judul sheet = '
        'FilterSirkel.jumlahAktif = Badge Jelajah; Atur ulang = TextButton', (
      tester,
    ) async {
      await pasang(tester, const JelajahScreen(), ukuran: const Size(400, 900));
      await tester.tap(find.byTooltip(JelajahStrings.tooltipFilter));
      await tester.pumpAndSettle();
      final sheet = find.byType(BottomSheet);
      Badge badgeSheet() =>
          tester.widget<Badge>(find.byKey(kunciBadgeFilterSheet));
      expect(badgeSheet().isLabelVisible, isFalse);

      // 8.3b: isi sheet lebih panjang; segmen Online di bawah lipatan 400×900,
      // jadi digulir ke tengah dulu di dalam sheet.
      await ketukTerlihat(
        tester,
        find.descendant(of: sheet, matching: find.text(SirkelStrings.online)),
      );
      await ketukTerlihat(
        tester,
        find.descendant(of: sheet, matching: find.byType(Switch)),
      );
      const harapan = FilterSirkel(
        mode: ModeBelajar.online,
        hanyaAdaKursi: true,
      );
      expect(harapan.jumlahAktif, 2);
      expect(badgeSheet().isLabelVisible, isTrue);
      expect(
        find.descendant(
          of: find.byKey(kunciBadgeFilterSheet),
          matching: find.text('${harapan.jumlahAktif}'),
        ),
        findsOneWidget,
      );

      // Atur ulang kini TextButton (aksi tambahan), Tampilkan FilledButton.
      final aturUlang = find.widgetWithText(TextButton, JelajahStrings.reset);
      expect(aturUlang, findsOneWidget);
      await Scrollable.ensureVisible(tester.element(aturUlang), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(aturUlang);
      await tester.pumpAndSettle();
      expect(badgeSheet().isLabelVisible, isFalse);

      // 8.3b: isi sheet lebih panjang; segmen Online di bawah lipatan 400×900,
      // jadi digulir ke tengah dulu di dalam sheet.
      await ketukTerlihat(
        tester,
        find.descendant(of: sheet, matching: find.text(SirkelStrings.online)),
      );
      final tampilkan = find.descendant(
        of: sheet,
        matching: find.byType(FilledButton),
      );
      await Scrollable.ensureVisible(tester.element(tampilkan), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(tampilkan);
      await tester.pumpAndSettle();
      final badgeJelajah = find.ancestor(
        of: find.byTooltip(JelajahStrings.tooltipFilter),
        matching: find.byType(Badge),
      );
      expect(tester.widget<Badge>(badgeJelajah).isLabelVisible, isTrue);
      expect(
        find.descendant(of: badgeJelajah, matching: find.text('1')),
        findsOneWidget,
      );
    });

    testWidgets('profil mentor dengan rating: avatar dalam cincin rating ÷ 5 '
        '(aksen) + semantics, 3 ubin dari data', (tester) async {
      final semantics = tester.ensureSemantics();
      final mentor = DummyData.cariSirkel('s1')!.mentor;
      final rating = DummyData.ratingMentor(mentor.id)!;
      await bukaProfilMentor(tester, 's1');

      final avatar = tester.widget<UserAvatar>(find.byKey(kunciAvatarMentor));
      expect(avatar.cincin, isNotNull);
      expect(avatar.cincin!.nilai, closeTo(rating / 5, 1e-9));
      expect(
        avatar.cincin!.warna,
        warnaDari(tester, find.byKey(kunciAvatarMentor)).aksen,
      );
      expect(
        find.bySemanticsLabel(
          SirkelStrings.semantikRating(SirkelStrings.angkaRating(rating)),
        ),
        findsOneWidget,
      );
      final sheet = find.byType(BottomSheet);
      expect(
        find.descendant(of: sheet, matching: find.byType(UbinStat)),
        findsNWidgets(3),
      );
      expect(
        find.descendant(
          of: sheet,
          matching: find.text('${DummyData.jamMembimbing(mentor.id)}'),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: sheet,
          matching: labelStatus(
            LabelStatus.teksBawaan(JenisStatus.terverifikasi),
          ),
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets(
      'profil mentor tanpa ulasan: tanpa cincin, "Belum ada ulasan"',
      (tester) async {
        final id = buatSirkelBesok();
        await bukaProfilMentor(tester, id);
        expect(DummyData.ratingMentor(DummyData.penggunaAktif.id), isNull);
        final avatar = tester.widget<UserAvatar>(find.byKey(kunciAvatarMentor));
        expect(avatar.cincin, isNull);
        expect(
          find.descendant(
            of: find.byKey(kunciAvatarMentor),
            matching: find.byType(CincinProgres),
          ),
          findsNothing,
        );
        expect(find.text(SirkelStrings.belumAdaUlasan), findsOneWidget);
      },
    );

    testWidgets('Laporkan: alasan dalam kartu bergrup, konfirmasi santai', (
      tester,
    ) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
      await tester.tap(find.byTooltip(SirkelStrings.lainnya));
      await tester.pumpAndSettle();
      await tester.tap(find.text(SirkelStrings.laporkan));
      await tester.pumpAndSettle();
      expect(
        find.ancestor(
          of: find.byType(RadioListTile<String>).first,
          matching: find.byType(Card),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text(DummyData.alasanLaporan.first));
      await tester.pump();
      final kirim = find.widgetWithText(
        FilledButton,
        SirkelStrings.kirimLaporan,
      );
      await Scrollable.ensureVisible(tester.element(kirim), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(kirim);
      await tester.pumpAndSettle();
      expect(find.text(SirkelStrings.laporanTerkirim), findsOneWidget);
    });

    testWidgets('denah: pin ruang tujuan warna aksen, rute primary', (
      tester,
    ) async {
      tester.view.physicalSize = hpPortrait;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            routes: {AppRoutes.denah: (_) => const DenahScreen()},
            home: const DetailSirkelScreen(sirkelId: 's2'),
          ),
        ),
      );
      final tombol = find.text(SirkelStrings.lihatDenah);
      await Scrollable.ensureVisible(tester.element(tombol), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(tombol);
      await tester.pumpAndSettle();
      final pelukis =
          tester
                  .widget<CustomPaint>(
                    find.byWidgetPredicate(
                      (w) => w is CustomPaint && w.painter is DenahPainter,
                    ),
                  )
                  .painter!
              as DenahPainter;
      final warna = warnaDari(tester, find.byType(DenahScreen));
      expect(pelukis.warnaPin, warna.aksen);
      expect(pelukis.warnaTitikPin, warna.onAksen);
      expect(find.byType(TabBar), findsOneWidget);
    });

    testWidgets('IkonSimpan: membesar dengan kurva pegas lalu berhenti; diam '
        'saat animasi dimatikan', (tester) async {
      Future<void> pasangIkon(bool disimpan, {bool animasiMati = false}) =>
          tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light(),
              builder: animasiMati
                  ? (context, child) => MediaQuery(
                      data: MediaQuery.of(context)
                          .copyWith(disableAnimations: true),
                      child: child!,
                    )
                  : null,
              home: Scaffold(
                body: Center(child: IkonSimpan(disimpan: disimpan)),
              ),
            ),
          );
      AnimatedScale skala() =>
          tester.widget<AnimatedScale>(find.byType(AnimatedScale));

      await pasangIkon(false);
      await pasangIkon(true);
      expect(skala().scale, greaterThan(1));
      expect(skala().curve, AppMotion.kurvaPegas);
      await tester.pumpAndSettle();
      expect(skala().scale, 1);
      expect(tester.hasRunningAnimations, isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await pasangIkon(false, animasiMati: true);
      await pasangIkon(true, animasiMati: true);
      expect(skala().scale, 1);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.byIcon(Icons.bookmark), findsOneWidget);
    });

    testWidgets('InfoRow: ikon dalam lingkaran surfaceContainerHigh 36, '
        'nilai tebal', (tester) async {
      await pasang(
        tester,
        const Scaffold(
          body: InfoRow(icon: Icons.schedule, label: 'Waktu', value: '19.00'),
        ),
      );
      final lingkaran = tester.widget<Container>(
        find
            .ancestor(
              of: find.byIcon(Icons.schedule),
              matching: find.byType(Container),
            )
            .first,
      );
      final skema = Theme.of(tester.element(find.byType(InfoRow))).colorScheme;
      expect(
        (lingkaran.decoration! as BoxDecoration).color,
        skema.surfaceContainerHigh,
      );
      expect(lingkaran.constraints?.maxWidth, InfoRow.ukuranIkon);
      expect(
        tester.widget<Text>(find.text('19.00')).style?.fontWeight,
        FontWeight.w700,
      );
    });
  });

  group('Iterasi 8 (8-J4): aturan kode', () {
    // Test penjaga: membaca semua file Dart di lib/ dan memastikan aturan
    // tampilan Iterasi 8 tetap berlaku untuk perubahan berikutnya (Iterasi 9).
    // Baris komentar penuh (diawali //) dilewati, agar penjelasan aturan di
    // komentar tidak dihitung sebagai pelanggaran.

    /// Semua file Dart di lib/ → isi per baris. Path memakai garis miring maju
    /// agar sama di Windows dan Linux.
    Map<String, List<String>> bacaLib() => {
      for (final f
          in Directory('lib')
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart')))
        f.path.replaceAll(r'\', '/'): f.readAsLinesSync(),
    };

    /// Baris yang cocok dengan [pola] sebagai "path:baris: isi", kecuali file
    /// yang [dilewati].
    List<String> cari(RegExp pola, {bool Function(String path)? dilewati}) {
      final hasil = <String>[];
      bacaLib().forEach((path, baris) {
        if (dilewati?.call(path) ?? false) return;
        for (var i = 0; i < baris.length; i++) {
          final teks = baris[i].trim();
          if (teks.startsWith('//')) continue;
          if (pola.hasMatch(teks)) hasil.add('$path:${i + 1}: $teks');
        }
      });
      return hasil;
    }

    bool diTema(String path) => path.startsWith('lib/core/theme/');

    test('pemindai membaca file lib/ (bukan lolos karena kosong)', () {
      final berkas = bacaLib();
      expect(berkas.keys, contains('lib/main.dart'));
      expect(berkas.keys, contains('lib/core/theme/warna_sirkel.dart'));
      expect(berkas.length, greaterThan(50));
    });

    test('tidak ada Color(0x… di luar lib/core/theme/', () {
      final langgar = cari(RegExp(r'Color\(0x'), dilewati: diTema);
      expect(langgar, isEmpty, reason: langgar.join('\n'));
    });

    test('tidak ada Colors.<warna> langsung (kecuali Colors.transparent) di '
        'luar lib/core/theme/', () {
      final langgar = cari(
        RegExp(r'\bColors\.(?!transparent\b)[a-zA-Z]'),
        dilewati: diTema,
      );
      expect(langgar, isEmpty, reason: langgar.join('\n'));
    });

    test('tidak ada BoxShadow (tanpa bayangan)', () {
      final langgar = cari(RegExp(r'BoxShadow\('));
      expect(langgar, isEmpty, reason: langgar.join('\n'));
    });

    // 9-J13: satu-satunya pelukis bayangan di aplikasi (9-J18: kartu & tombol
    // memakainya lewat BayanganKaca & BayanganTombol di berkas yang sama).
    // Teks di atas kaca cair hanya onSurface, jadi tempatnya didaftar di sini.
    // 9-J16: menu kini permukaan besar (KacaBuram.permukaan), yang tengahnya
    // cukup pekat untuk warna lain, jadi tidak lagi di daftar ini.
    test('kaca cair & bayangannya hanya di tempat yang terdaftar', () {
      const bahan = 'lib/shared/widgets/kaca_buram.dart';
      final bayangan = cari(
        RegExp(r'PelukisBayanganKaca\('),
        dilewati: (path) => path == bahan,
      );
      expect(bayangan, isEmpty, reason: bayangan.join('\n'));

      const tempat = {
        'lib/features/shell/main_shell.dart',
        'lib/features/shell/kapsul_info.dart',
        'lib/features/jelajah/jelajah_screen.dart',
        'lib/shared/widgets/tombol_kaca.dart',
        'lib/shared/widgets/bar_mengambang.dart',
        // Hanya logo di atas cakramnya, tanpa teks.
        'lib/features/splash/splash_screen.dart',
        // 9-J24: kapsul judul yang sedang menjadi pesan atau kembali.
        'lib/shared/widgets/kartu_maskot.dart',
      };
      // 9-C21: pesan maskot yang terbuka bukan kaca cair, dan hanya ia yang boleh
      // sepekat itu.
      final pesan = cari(
        RegExp(r'KacaBuram\.pesan\('),
        dilewati: (path) =>
            path == bahan || path == 'lib/shared/widgets/kartu_maskot.dart',
      );
      expect(pesan, isEmpty, reason: pesan.join('\n'));

      final pola = RegExp(r'\bcair: (true|!)');
      final langgar = cari(
        pola,
        dilewati: (path) => path == bahan || tempat.contains(path),
      );
      expect(langgar, isEmpty, reason: langgar.join('\n'));
      final berkas = bacaLib();
      for (final path in tempat) {
        expect(berkas[path]!.any(pola.hasMatch), isTrue, reason: path);
      }
    });

    // 9-J9: GerakDiam (syarat berhentinya diuji) adalah satu-satunya tambahan.
    test('tidak ada animasi berulang .repeat( di luar GerakDiam & '
        'lib/features/tur/', () {
      const gerakDiam = 'lib/shared/widgets/gerak_diam.dart';
      final pola = RegExp(r'\.repeat\(');
      final langgar = cari(
        pola,
        dilewati: (path) =>
            path == gerakDiam || path.startsWith('lib/features/tur/'),
      );
      expect(langgar, isEmpty, reason: langgar.join('\n'));
      expect(bacaLib()[gerakDiam]!.where(pola.hasMatch), hasLength(1));
    });

    // Pengecualian bernama: durasi literal yang sengaja tidak memakai
    // konstanta AppMotion. Tambahkan di sini beserta alasannya bila memang
    // perlu (bukan untuk melonggarkan aturan).
    const pengecualianDurasi = {
      // Koreografi logo (3 ruas + titik, dalam ms) yang saling bergantung;
      // tetap dibungkus AppMotion.durasi (0 ms bila animasi dimatikan).
      'lib/shared/widgets/logo_sirkel.dart',
    };

    test('tidak ada Duration(milliseconds: di lib/features & lib/shared '
        '(durasi animasi lewat AppMotion), kecuali pengecualian bernama', () {
      final langgar = cari(
        RegExp(r'Duration\(\s*milliseconds:'),
        dilewati: (path) =>
            !(path.startsWith('lib/features/') ||
                path.startsWith('lib/shared/')) ||
            pengecualianDurasi.contains(path),
      );
      expect(langgar, isEmpty, reason: langgar.join('\n'));
      // Pengecualian yang sudah tidak berisi durasi literal harus dihapus
      // dari daftar agar daftar tetap jujur.
      final berkas = bacaLib();
      for (final path in pengecualianDurasi) {
        expect(berkas.keys, contains(path), reason: path);
        expect(
          berkas[path]!.any((b) => b.contains('Duration(milliseconds:')),
          isTrue,
          reason: '$path tidak lagi perlu dikecualikan',
        );
      }
    });

    test('AppSizes.avatarAnggota sudah dihapus (kode mati)', () {
      final langgar = cari(RegExp(r'avatarAnggota'));
      expect(langgar, isEmpty, reason: langgar.join('\n'));
    });

    // 9-J4: penjaga Iterasi 9. Getar hanya lewat AppHaptik, Clipboard hanya
    // lewat ajak_teman.dart, dan skala teks pengguna tidak dibatasi.
    test('HapticFeedback. hanya di lib/core/constants/app_haptik.dart', () {
      final langgar = cari(
        RegExp(r'\bHapticFeedback\.'),
        dilewati: (path) => path == 'lib/core/constants/app_haptik.dart',
      );
      expect(langgar, isEmpty, reason: langgar.join('\n'));
      expect(
        bacaLib()['lib/core/constants/app_haptik.dart']!.any(
          (b) => b.contains('HapticFeedback.'),
        ),
        isTrue,
      );
    });

    // 9-J22: satu pintu suara, sehingga semua keadaan diamnya selalu berlaku.
    test('MethodChannel hanya di lib/core/utils/suara.dart', () {
      const pintu = 'lib/core/utils/suara.dart';
      final langgar = cari(
        RegExp(r'\bMethodChannel\('),
        dilewati: (path) => path == pintu,
      );
      expect(langgar, isEmpty, reason: langgar.join('\n'));
      expect(
        bacaLib()[pintu]!.any((b) => b.contains('MethodChannel(')),
        isTrue,
      );
    });

    test('Clipboard.setData hanya di lib/features/sirkel/ajak_teman.dart', () {
      final langgar = cari(
        RegExp(r'\bClipboard\.setData\('),
        dilewati: (path) => path == 'lib/features/sirkel/ajak_teman.dart',
      );
      expect(langgar, isEmpty, reason: langgar.join('\n'));
      expect(
        bacaLib()['lib/features/sirkel/ajak_teman.dart']!.any(
          (b) => b.contains('Clipboard.setData('),
        ),
        isTrue,
      );
    });

    // Pengecualian bernama pembatasan skala teks (9-X4 font besar): hanya
    // elemen bertinggi tetap yang sangat kecil, masing-masing dengan alasan.
    // Kosong: tidak ada layar yang membatasi skala teks pengguna.
    const pengecualianSkalaTeks = <String>{};

    test('withClampedTextScaling / TextScaler.noScaling hanya di pengecualian '
        'bernama', () {
      final langgar = cari(
        RegExp(r'withClampedTextScaling|TextScaler\.noScaling'),
        dilewati: pengecualianSkalaTeks.contains,
      );
      expect(langgar, isEmpty, reason: langgar.join('\n'));
      final berkas = bacaLib();
      for (final path in pengecualianSkalaTeks) {
        expect(
          berkas[path]?.any(
                (b) =>
                    b.contains('withClampedTextScaling') ||
                    b.contains('TextScaler.noScaling'),
              ) ??
              false,
          isTrue,
          reason: '$path tidak lagi perlu dikecualikan',
        );
      }
    });

    // 9-J6: rasa Apple. Kaca buram, transisi halaman, dan umpan balik tekan
    // masing-masing hanya punya satu sumber.
    for (final (nama, pola, berkas) in [
      (
        'BackdropFilter',
        RegExp(r'\bBackdropFilter\b'),
        'lib/shared/widgets/kaca_buram.dart',
      ),
      // 9-J8: gambar latar buram juga satu sumber.
      (
        'ImageFiltered',
        RegExp(r'\bImageFiltered\b'),
        'lib/shared/widgets/latar_buram.dart',
      ),
      (
        'CupertinoPageTransitionsBuilder',
        RegExp(r'\bCupertinoPageTransitionsBuilder\b'),
        'lib/core/theme/transisi_halaman.dart',
      ),
      (
        'splashFactory',
        RegExp(r'\bsplashFactory\b'),
        'lib/core/theme/app_theme.dart',
      ),
      // 9.6b: AnimatedSize berdurasi 0 melanggar layout (lihat UkuranHalus).
      (
        'AnimatedSize(',
        RegExp(r'\bAnimatedSize\('),
        'lib/shared/widgets/ukuran_halus.dart',
      ),
      // 9-J7: semua sheet lewat satu pintu, agar gerak & batasnya sama.
      (
        'showModalBottomSheet',
        RegExp(r'\bshowModalBottomSheet\b'),
        'lib/shared/widgets/sheet_form.dart',
      ),
      // 9-E10: SnackBar beraksi harus lewat snackBarUrungkan, agar tetap
      // hilang sendiri.
      (
        'SnackBarAction(',
        RegExp(r'\bSnackBarAction\('),
        'lib/shared/widgets/snack_bar_urungkan.dart',
      ),
      // 9-J11: filter shader hanya jalan di Impeller; syaratnya dijaga di satu
      // berkas.
      (
        'ImageFilter.shader(',
        RegExp(r'\bImageFilter\.shader\('),
        'lib/shared/widgets/kaca_cair.dart',
      ),
    ]) {
      test('$nama hanya di $berkas', () {
        final langgar = cari(pola, dilewati: (path) => path == berkas);
        expect(langgar, isEmpty, reason: langgar.join('\n'));
        expect(bacaLib()[berkas]!.any(pola.hasMatch), isTrue);
      });
    }

    // 9-J15: satu latar per halaman. Dipasang pembungkus route; MainShell satu-
    // satunya pengecualian, karena gambarnya mengikuti tab yang tampil.
    test('LatarHalaman( hanya di app_routes & main_shell; layar tidak memasang '
        'latar buramnya sendiri', () {
      const pemasang = {
        'lib/routes/app_routes.dart',
        'lib/features/shell/main_shell.dart',
      };
      const bahan = 'lib/shared/widgets/latar_buram.dart';
      final pola = RegExp(r'\bLatarHalaman\(');
      final langgar = [
        ...cari(
          pola,
          dilewati: (path) => path == bahan || pemasang.contains(path),
        ),
        ...cari(RegExp(r'\bLatarBuram\('), dilewati: (path) => path == bahan),
      ];
      expect(langgar, isEmpty, reason: langgar.join('\n'));
      final berkas = bacaLib();
      for (final path in pemasang) {
        expect(berkas[path]!.where(pola.hasMatch), hasLength(1), reason: path);
      }
    });

    // 9-J15: warna kartu dari CardTheme, atau warna container lewat BahanIsi.
    test('tidak ada Card berwarna solid sendiri', () {
      final langgar = <String>[];
      final pola = RegExp(
        r'\b(?:KartuKaca|Card(?:\.filled|\.outlined)?)\(\s*'
        r'(?:(?:key|margin|clipBehavior|shape|ragam): [^\n]*,\s*)*'
        r'color:\s*(?!\s|context\.kacaIsi\b|bahan\b)',
      );
      bacaLib().forEach((path, baris) {
        // KartuKaca meneruskan warnanya ke Card; pemakainya tetap dijaga.
        if (path == 'lib/shared/widgets/kartu_kaca.dart') return;
        final isi = baris.where((b) => !b.trim().startsWith('//')).join('\n');
        if (pola.hasMatch(isi)) langgar.add(path);
      });
      expect(langgar, isEmpty, reason: langgar.join('\n'));
    });

    // 9-J12: bentuk menu hanya dari app_theme; menu_kaca membuat latar
    // bawaannya tembus pandang di belakang kacanya.
    test('gaya & bentuk menu tidak ditulis langsung di layar', () {
      const kaca = 'lib/shared/widgets/menu_kaca.dart';
      final langgar = cari(
        RegExp(
          r'\b(MenuStyle|PopupMenuThemeData|MenuThemeData|'
          r'DropdownMenuThemeData)\(',
        ),
        dilewati: (path) => diTema(path) || path == kaca,
      );
      expect(langgar, isEmpty, reason: langgar.join('\n'));
      // Widget menu di layar tidak memakai bentuk selain bentukMenu.
      bacaLib().forEach((path, baris) {
        if (diTema(path)) return;
        final isi = baris.join('\n');
        for (final m in RegExp(r'PopupMenuButton<\w+>\(').allMatches(isi)) {
          expect(
            isi.substring(m.start, m.start + 900),
            contains('shape: AppTheme.bentukMenu'),
            reason: path,
          );
        }
      });
    });

    // 9-J7: setiap layar memakai SliverJudulBesar atau header melar.
    // Pengecualian bernama: layar imersif, dan Detail materi di HP landscape
    // yang pratinjaunya diam di kiri.
    const pengecualianAppBar = {
      'lib/features/materi/detail_materi_screen.dart',
      'lib/features/materi/pembaca_materi_screen.dart',
      'lib/features/sirkel/denah_screen.dart',
    };

    test('AppBar( biasa hanya di pengecualian bernama', () {
      // \b: SliverAppBar( tidak ikut terhitung.
      final pola = RegExp(r'\bAppBar\(');
      final langgar = cari(pola, dilewati: pengecualianAppBar.contains);
      expect(langgar, isEmpty, reason: langgar.join('\n'));
      final berkas = bacaLib();
      for (final path in pengecualianAppBar) {
        expect(
          berkas[path]!.any(pola.hasMatch),
          isTrue,
          reason: '$path tidak lagi perlu dikecualikan',
        );
      }
    });

    testWidgets('LingkaranKursi yang bisa diketuk memakai KetukMengecil dan '
        'onTap tetap jalan; tanpa onTap tanpa efek tekan', (tester) async {
      final s1 = DummyData.cariSirkel('s1')!;
      var diketuk = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Center(
              child: LingkaranKursi(
                kuota: s1.kuota,
                anggota: s1.anggota,
                onTap: () => diketuk++,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final lingkaran = find.byType(LingkaranKursi);
      expect(
        find.descendant(of: lingkaran, matching: find.byType(KetukMengecil)),
        findsOneWidget,
      );
      await tester.tap(lingkaran);
      await tester.pumpAndSettle();
      expect(diketuk, 1);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Center(
              child: LingkaranKursi(
                key: const ValueKey('tanpa-ketuk'),
                kuota: s1.kuota,
                anggota: s1.anggota,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(LingkaranKursi),
          matching: find.byType(KetukMengecil),
        ),
        findsNothing,
      );
    });
  });

  group('Iterasi 9 (9-J1): Detail saat berlangsung, bentrok peran ganda, '
      'pencarian mentor & kode', () {
    /// Sirkel Kalkulus I yang SEDANG BERLANGSUNG (mulai 10 menit lalu),
    /// dipandu Nadia. Bila [anggotaKakakTingkat], akun kakak tingkat menjadi
    /// pengguna aktif dan sudah bergabung (gabung dengan waktu acuan sebelum
    /// sesi dimulai); bila [kakakTingkat] saja, ia pengguna aktif tanpa gabung.
    String sirkelBerlangsung({
      ModeBelajar mode = ModeBelajar.online,
      bool kakakTingkat = false,
      bool anggotaKakakTingkat = false,
    }) {
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      final mulai = DateTime.now().subtract(const Duration(minutes: 10));
      final id = DummyData.tambahSirkel(
        mataKuliah: 'Kalkulus I',
        judul: 'Sesi Berjalan',
        deskripsi: 'Latihan soal limit yang sedang berlangsung.',
        mode: mode,
        lokasi: mode == ModeBelajar.online ? 'Zoom' : 'Ruang Diskusi A',
        waktuMulai: mulai,
        kuota: 6,
        cover: AppAssets.coverKalkulus,
      ).id!;
      if (kakakTingkat || anggotaKakakTingkat) {
        DummyData.aktifkanAkunUntukTes(AkunData.kakakTingkat.email);
      }
      if (anggotaKakakTingkat) {
        expect(
          DummyData.gabung(
            id,
            sekarang: mulai.subtract(const Duration(hours: 1)),
          ),
          HasilGabung.berhasil,
        );
      }
      return id;
    }

    Finder diBar(Finder f) =>
        find.descendant(of: find.byType(BarAksiBawah), matching: f);

    testWidgets('berlangsung + anggota (online) → "Masuk sesi", tanpa Keluar', (
      tester,
    ) async {
      final id = sirkelBerlangsung(anggotaKakakTingkat: true);
      await pasang(tester, DetailSirkelScreen(sirkelId: id));
      await tester.pumpAndSettle();
      expect(diBar(find.text(SirkelSayaStrings.masukSesi)), findsOneWidget);
      expect(find.text(SirkelStrings.keluarSirkel), findsNothing);
      expect(find.text(SirkelStrings.gabung), findsNothing);
    });

    testWidgets(
      'berlangsung + anggota (offline) → "Lihat denah", tanpa Keluar',
      (tester) async {
        final id = sirkelBerlangsung(
          mode: ModeBelajar.offline,
          anggotaKakakTingkat: true,
        );
        await pasang(tester, DetailSirkelScreen(sirkelId: id));
        await tester.pumpAndSettle();
        expect(diBar(find.text(SirkelSayaStrings.lihatDenah)), findsOneWidget);
        expect(find.text(SirkelStrings.keluarSirkel), findsNothing);
      },
    );

    testWidgets('berlangsung + bukan anggota → tombol nonaktif "Sedang '
        'berlangsung" + label status di kiri', (tester) async {
      final id = sirkelBerlangsung(kakakTingkat: true);
      await pasang(tester, DetailSirkelScreen(sirkelId: id));
      await tester.pumpAndSettle();
      final tombol = tester.widget<FilledButton>(
        diBar(
          find.widgetWithText(FilledButton, SirkelStrings.sedangBerlangsung),
        ),
      );
      expect(tombol.onPressed, isNull);
      expect(
        diBar(labelStatus(SirkelStrings.sedangBerlangsung)),
        findsOneWidget,
      );
      expect(find.text(SirkelStrings.gabung), findsNothing);
    });

    testWidgets(
      'mentor saat berlangsung: "Kamu mentor sirkel ini" + aksi masuk',
      (tester) async {
        final id = sirkelBerlangsung();
        await pasang(tester, DetailSirkelScreen(sirkelId: id));
        await tester.pumpAndSettle();
        expect(diBar(find.text(SirkelStrings.kamuMentor)), findsOneWidget);
        expect(diBar(find.text(SirkelSayaStrings.masukSesi)), findsOneWidget);
        expect(find.text(SirkelStrings.lihatJadwal), findsNothing);
      },
    );

    test(
      'keluar saat berlangsung ditolak lewat provider (pesan di Detail)',
      () {
        final id = sirkelBerlangsung(anggotaKakakTingkat: true);
        expect(SirkelProvider().keluar(id), HasilKeluar.sudahDimulai);
        expect(DummyData.sudahGabung(id), isTrue);
        expect(SirkelStrings.keluarDitolakDimulai, isNot(endsWith('.')));
      },
    );

    testWidgets('akun mentor: dialog bentrok dengan sesi yang DIPANDU memakai '
        'varian pesan', (tester) async {
      final s4 = DummyData.cariSirkel('s4')!;
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      final dipandu = DummyData.tambahSirkel(
        mataKuliah: 'Kalkulus I',
        judul: 'Sesi Mentor Malam',
        deskripsi: 'Latihan soal integral bersama-sama.',
        mode: ModeBelajar.online,
        lokasi: 'Zoom',
        waktuMulai: s4.waktuMulai,
        kuota: 6,
        cover: AppAssets.coverKalkulus,
      );
      expect(dipandu.berhasil, isTrue);
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's4'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(SirkelStrings.gabung));
      await tester.pumpAndSettle();

      expect(find.text(SirkelStrings.bentrokJudul), findsOneWidget);
      expect(
        find.textContaining('bertabrakan dengan sesi yang kamu pandu'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Kalkulus I · Sesi Mentor Malam'),
        findsOneWidget,
      );
      expect(find.textContaining('yang sudah kamu ikuti'), findsNothing);
      expect(DummyData.sudahGabung('s4'), isFalse);
    });

    testWidgets('bentrok dengan sesi yang diikuti tetap memakai pesan lama', (
      tester,
    ) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's7'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(SirkelStrings.gabung));
      await tester.pumpAndSettle();
      expect(find.textContaining('yang sudah kamu ikuti'), findsOneWidget);
      expect(find.textContaining('sesi yang kamu pandu'), findsNothing);
    });

    test(
      'cari nama mentor (dari data) menemukan sirkelnya, tidak peka huruf',
      () {
        final semua = DummyData.sirkelMendatang();
        final mentor = semua.first.mentor;
        final milikMentor = {
          for (final s in semua)
            if (s.mentor.id == mentor.id) s.id,
        };
        final hasil = saringSirkel(
          semua,
          kataKunci: mentor.nama.toUpperCase(),
        ).map((s) => s.id);
        expect(hasil, containsAll(milikMentor));
        // Nama depan saja (huruf kecil) juga cocok.
        final namaDepan = mentor.nama.split(' ').first.toLowerCase();
        expect(
          saringSirkel(semua, kataKunci: namaDepan).map((s) => s.id),
          containsAll(milikMentor),
        );
      },
    );

    test('cari kode mata kuliah (dari KurikulumData) menemukan sirkelnya', () {
      final semua = DummyData.sirkelMendatang();
      final sirkel = semua.firstWhere(
        (s) => KurikulumData.cari(s.mataKuliah, prodi: s.mentor.prodi) != null,
      );
      final kode = KurikulumData.cari(
        sirkel.mataKuliah,
        prodi: sirkel.mentor.prodi,
      )!.kode;
      expect(
        saringSirkel(semua, kataKunci: kode.toLowerCase()).map((s) => s.id),
        contains(sirkel.id),
      );
      expect(
        saringSirkel(semua, kataKunci: kode.toUpperCase()).map((s) => s.id),
        contains(sirkel.id),
      );
    });

    testWidgets('hint pencarian = "Cari sirkel" (konstanta bersama)', (
      tester,
    ) async {
      await pasang(tester, const JelajahScreen());
      await tester.pumpAndSettle();
      // 9-J10: dipendekkan agar utuh juga di huruf besar (lihat 'font besar').
      expect(JelajahStrings.cariHint, 'Cari sirkel');
      expect(
        tester.widget<SearchBar>(find.byType(SearchBar)).hintText,
        JelajahStrings.cariHint,
      );
    });

    testWidgets('render Detail berlangsung (anggota & bukan anggota) 4 ukuran '
        '× 2 tema', (tester) async {
      var id = '';
      await ujiRender(
        tester,
        () => DetailSirkelScreen(sirkelId: id),
        sebelum: () => id = sirkelBerlangsung(anggotaKakakTingkat: true),
      );
      await ujiRender(
        tester,
        () => DetailSirkelScreen(sirkelId: id),
        sebelum: () => id = sirkelBerlangsung(
          mode: ModeBelajar.offline,
          kakakTingkat: true,
        ),
      );
    });
  });

  group('Iterasi 9 (9-J2): getar halus, Urungkan, Detail tidak bertumpuk', () {
    /// Mencatat setiap panggilan HapticFeedback lewat kanal platform tiruan.
    /// Isi daftar = argumen 'HapticFeedbackType.<jenis>'.
    List<String> catatHaptik(WidgetTester tester) {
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

    const getarRingan = 'HapticFeedbackType.selectionClick';
    const getarBerhasil = 'HapticFeedbackType.mediumImpact';

    test('SnackBar simpan Detail Sirkel tanpa titik; Urungkan dari konstanta '
        'bersama', () {
      expect(SirkelStrings.disimpan, 'Sirkel disimpan');
      expect(SirkelStrings.dihapusDariSimpanan, isNot(endsWith('.')));
      expect(ProfilStrings.urungkan, same(AppStrings.urungkan));
    });

    testWidgets('simpan → pulau "Sirkel disimpan" + getar ringan sekali', (
      tester,
    ) async {
      DummyData.aturSirkelDisimpan([]);
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's4'));
      await tester.pumpAndSettle();
      final haptik = catatHaptik(tester);

      await tester.tap(find.byTooltip(SirkelStrings.simpan));
      // Waktu tetap: pumpAndSettle menunggu hatinya selesai, dan pesannya sudah
      // pergi (9-R21).
      await tester.pump();
      await tester.pump(AppMotion.pulau);

      expect(DummyData.sirkelDisimpan('s4'), isTrue);
      expect(find.text(SirkelStrings.disimpan), findsOneWidget);
      // Simpan bukan aksi yang bisa merugikan: tanpa Urungkan.
      // 9-C9: konfirmasi sukses tanpa tombol = pulau aksi.
      expect(find.byType(SnackBar), findsNothing);
      expect(haptik, [getarRingan]);
    });

    testWidgets('hapus simpanan → SnackBar + Urungkan memulihkan simpanan di '
        'posisi semula', (tester) async {
      DummyData.aturSirkelDisimpan(['s1', 's4', 's5']);
      final awal = DummyData.idSirkelDisimpan;
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's4'));
      await tester.pumpAndSettle();
      final haptik = catatHaptik(tester);

      await tester.tap(find.byTooltip(SirkelStrings.hapusSimpanan));
      await tester.pumpAndSettle();
      expect(DummyData.sirkelDisimpan('s4'), isFalse);
      expect(find.text(SirkelStrings.dihapusDariSimpanan), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_border), findsOneWidget);
      expect(haptik, [getarRingan]);

      await tester.tap(find.text(AppStrings.urungkan));
      await tester.pumpAndSettle();
      expect(DummyData.sirkelDisimpan('s4'), isTrue);
      expect(DummyData.idSirkelDisimpan, awal);
      // Ikon AppBar ikut kembali terisi (context.select status simpan).
      expect(find.byIcon(Icons.bookmark), findsOneWidget);
      expect(find.byTooltip(SirkelStrings.hapusSimpanan), findsOneWidget);
    });

    testWidgets('gabung berhasil → getar berhasil sekali saat dialog tampil', (
      tester,
    ) async {
      expect(DummyData.sudahGabung('s4'), isFalse);
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's4'));
      await tester.pumpAndSettle();
      final haptik = catatHaptik(tester);

      await tester.tap(find.text(SirkelStrings.gabung));
      await tester.pumpAndSettle();
      expect(find.text(SirkelStrings.gabungJudul), findsOneWidget);
      expect(haptik.where((h) => h == getarBerhasil), hasLength(1));
      expect(haptik.where((h) => h == getarRingan), isEmpty);

      // 9.3b: digulir dulu di dalam dialog (lebih tinggi karena Ajak teman).
      await ketukTerlihat(tester, find.text(SirkelStrings.nanti));
      expect(find.byType(Dialog), findsNothing);
      // Menutup dialog tidak menambah getar.
      expect(haptik.where((h) => h == getarBerhasil), hasLength(1));
    });

    testWidgets('gabung ditolak (bentrok, s7) → tanpa getar', (tester) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's7'));
      await tester.pumpAndSettle();
      final haptik = catatHaptik(tester);
      await tester.tap(find.text(SirkelStrings.gabung));
      await tester.pumpAndSettle();
      expect(find.text(SirkelStrings.bentrokJudul), findsOneWidget);
      expect(haptik, isEmpty);
    });

    testWidgets('Masuk sesi di Detail → sheet sesi TANPA "Lihat detail '
        'sirkel" (Detail tidak bertumpuk)', (tester) async {
      // Sirkel online yang sedang berlangsung, dipandu Nadia → bar Detail
      // berisi aksi "Masuk sesi".
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      final id = DummyData.tambahSirkel(
        mataKuliah: 'Kalkulus I',
        judul: 'Sesi Berjalan',
        deskripsi: 'Latihan soal limit yang sedang berlangsung.',
        mode: ModeBelajar.online,
        lokasi: 'Zoom',
        waktuMulai: DateTime.now().subtract(const Duration(minutes: 10)),
        kuota: 6,
        cover: AppAssets.coverKalkulus,
      ).id!;
      await pasang(tester, DetailSirkelScreen(sirkelId: id));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(BarAksiBawah),
          matching: find.text(SirkelSayaStrings.masukSesi),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text(SirkelSayaStrings.lihatDetailSirkel), findsNothing);
      expect(find.byType(DetailSirkelScreen), findsOneWidget);
    });

    testWidgets('sheet sesi dari Sirkel saya/Beranda (bawaan) tetap berisi '
        '"Lihat detail sirkel"', (tester) async {
      await pasang(tester, const Scaffold(body: SizedBox.expand()));
      final s1 = DummyData.cariSirkel('s1')!;
      showSesiSheet(
        tester.element(find.byType(Scaffold).first),
        sirkel: s1,
        sesi: s1.sesi,
      );
      await tester.pumpAndSettle();
      expect(find.text(SirkelSayaStrings.lihatDetailSirkel), findsOneWidget);
    });
  });

  group('Iterasi 9 (9-J3): menu mentor, ajak teman, sirkel dibatalkan, chip '
      'KRS saya', () {
    /// Mencatat panggilan kanal platform: teks Clipboard.setData dan jenis
    /// HapticFeedback.vibrate.
    ({List<String> salin, List<String> getar}) catatPlatformJ93(
      WidgetTester tester,
    ) {
      final salin = <String>[];
      final getar = <String>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (
        panggilan,
      ) async {
        if (panggilan.method == 'Clipboard.setData') {
          salin.add('${(panggilan.arguments as Map)['text']}');
        } else if (panggilan.method == 'HapticFeedback.vibrate') {
          getar.add('${panggilan.arguments}');
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      return (salin: salin, getar: getar);
    }

    /// Sirkel Kalkulus I yang dipandu Nadia pada [mulai] (bawaan besok 13.00).
    String panduJ93({DateTime? mulai, String judul = 'Sesi Uji Mentor'}) {
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      final besok = besokJam16();
      final hasil = DummyData.tambahSirkel(
        mataKuliah: 'Kalkulus I',
        judul: judul,
        deskripsi: 'Latihan soal integral tak tentu bersama-sama.',
        mode: ModeBelajar.online,
        lokasi: 'Zoom',
        waktuMulai: mulai ?? DateTime(besok.year, besok.month, besok.day, 13),
        kuota: 6,
        cover: AppAssets.coverKalkulus,
      );
      expect(hasil.berhasil, isTrue);
      return hasil.id!;
    }

    /// Raka (mentor s1) membatalkan s1, lalu Nadia aktif lagi.
    void rakaBatalkanS1J93() {
      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      expect(DummyData.batalkanSirkel('s1'), HasilBatal.berhasil);
      DummyData.aktifkanAkunUntukTes(AkunData.nadia.email);
    }

    Future<void> bukaMenuJ93(WidgetTester tester) async {
      await tester.tap(find.byTooltip(SirkelStrings.lainnya));
      await tester.pumpAndSettle();
    }

    /// MainShell lalu Detail [id] di atasnya.
    Future<void> pasangShellDetailJ93(WidgetTester tester, String id) async {
      await pasang(tester, const MainShell());
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byType(MainShell))).push(
        MaterialPageRoute<void>(
          builder: (_) => DetailSirkelScreen(sirkelId: id),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('menu mentor: Ubah & Batalkan hanya untuk mentor sebelum sesi '
        'dimulai; peserta tetap Laporkan', (tester) async {
      final id = panduJ93();
      await pasang(tester, DetailSirkelScreen(key: ValueKey(id), sirkelId: id));
      await tester.pumpAndSettle();
      await bukaMenuJ93(tester);
      expect(find.text(SirkelStrings.ubahSirkel), findsOneWidget);
      expect(find.text(SirkelStrings.batalkanSirkel), findsOneWidget);
      expect(find.text(SirkelStrings.laporkan), findsNothing);
      // 9-J16: "Batalkan sirkel" kembali berwarna error, dan tetap berhuruf
      // tebal; Ubah sirkel tetap biasa.
      final barisBatal = tester.widget<ListTile>(
        find.widgetWithText(ListTile, SirkelStrings.batalkanSirkel),
      );
      final galat = Theme.of(tester.element(find.byType(DetailSirkelScreen)))
          .colorScheme
          .error;
      expect(barisBatal.textColor, galat);
      expect(barisBatal.iconColor, galat);
      expect(
        tester.widget<Text>(find.text(SirkelStrings.batalkanSirkel)).style,
        PanelMenuKaca.tebal,
      );
      expect(
        tester.widget<Text>(find.text(SirkelStrings.ubahSirkel)).style,
        isNull,
      );
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      // Peserta (s1): hanya Laporkan.
      await pasang(
        tester,
        const DetailSirkelScreen(key: ValueKey('s1'), sirkelId: 's1'),
      );
      await tester.pumpAndSettle();
      await bukaMenuJ93(tester);
      expect(find.text(SirkelStrings.laporkan), findsOneWidget);
      expect(find.text(SirkelStrings.ubahSirkel), findsNothing);
      expect(find.text(SirkelStrings.batalkanSirkel), findsNothing);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      // Mentor setelah sesi dimulai: tanpa Ubah/Batalkan (menu tidak tampil).
      final berjalan = panduJ93(
        mulai: DateTime.now().subtract(const Duration(minutes: 10)),
        judul: 'Sesi Berjalan',
      );
      await pasang(
        tester,
        DetailSirkelScreen(key: ValueKey(berjalan), sirkelId: berjalan),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip(SirkelStrings.lainnya), findsNothing);
      expect(find.text(SirkelStrings.ubahSirkel), findsNothing);
    });

    testWidgets(
      'Batalkan: Kembali tidak mengubah apa pun; konfirmasi → kembali '
      'ke layar sebelumnya, SnackBar, sirkel hilang dari Jelajah',
      (tester) async {
        const judul = 'Sesi Uji Batal';
        final id = panduJ93(judul: judul);
        await pasangShellDetailJ93(tester, id);

        await bukaMenuJ93(tester);
        await tester.tap(find.text(SirkelStrings.batalkanSirkel));
        await tester.pumpAndSettle();
        expect(find.text(SirkelStrings.batalkanJudul(judul)), findsOneWidget);
        expect(find.text(SirkelStrings.batalkanPesan), findsOneWidget);
        await tester.tap(
          find.widgetWithText(TextButton, SirkelStrings.kembali),
        );
        await tester.pumpAndSettle();
        expect(DummyData.cariSirkel(id)!.dibatalkan, isFalse);
        expect(find.byType(DetailSirkelScreen), findsOneWidget);

        await bukaMenuJ93(tester);
        await tester.tap(find.text(SirkelStrings.batalkanSirkel));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.widgetWithText(
              TextButton,
              SirkelStrings.batalkanSirkel,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(DetailSirkelScreen), findsNothing);
        expect(find.byType(MainShell), findsOneWidget);
        expect(find.text(SirkelStrings.sirkelDibatalkanSnack), findsOneWidget);
        expect(DummyData.cariSirkel(id)!.dibatalkan, isTrue);
        expect(
          saringSirkel(SirkelProvider().mendatang(), kataKunci: judul),
          isEmpty,
        );
      },
    );

    testWidgets('Ubah sirkel membuka Buat Sirkel mode ubah', (tester) async {
      final id = panduJ93();
      tester.view.physicalSize = hpPortrait;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: DetailSirkelScreen(sirkelId: id),
            routes: {AppRoutes.buatSirkel: (_) => const BuatSirkelScreen()},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await bukaMenuJ93(tester);
      await tester.tap(find.text(SirkelStrings.ubahSirkel));
      await tester.pumpAndSettle();
      expect(find.byType(BuatSirkelScreen), findsOneWidget);
      expect(
        find.widgetWithText(AppBar, BuatSirkelStrings.judulUbah),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(FilledButton, BuatSirkelStrings.simpanPerubahan),
        findsOneWidget,
      );
    });

    testWidgets('Ajak teman: AppBar & dialog gabung menyalin tautan + pulau '
        '+ getar ringan', (tester) async {
      final log = catatPlatformJ93(tester);
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's4'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(SirkelStrings.ajakTeman));
      await tester.pumpAndSettle();
      expect(log.salin, [SirkelStrings.tautanSirkel('s4')]);
      expect(log.getar, ['HapticFeedbackType.selectionClick']);
      expect(find.text(SirkelStrings.tautanDisalin), findsOneWidget);

      // Dari dialog gabung (di bawah "Lihat jadwal"); dialog tetap terbuka.
      await bukaDialogGabung(tester, hpPortrait);
      final ajak = find.descendant(
        of: find.byType(Dialog),
        matching: find.text(SirkelStrings.ajakTeman),
      );
      expect(ajak, findsOneWidget);
      expect(
        tester.getTopLeft(ajak).dy,
        greaterThan(tester.getTopLeft(find.text(SirkelStrings.lihatJadwal)).dy),
      );
      await Scrollable.ensureVisible(tester.element(ajak), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(ajak);
      await tester.pumpAndSettle();
      expect(log.salin.last, SirkelStrings.tautanSirkel('s4'));
      expect(find.byType(Dialog), findsOneWidget);
    });

    testWidgets(
      'Detail sirkel dibatalkan: label Dibatalkan, tombol nonaktif, '
      'tanpa Ajak teman/Gabung/Keluar; Cari sirkel lain → Jelajah ber-filter',
      (tester) async {
        final s1 = DummyData.cariSirkel('s1')!;
        rakaBatalkanS1J93();
        await pasangShellDetailJ93(tester, 's1');

        expect(labelStatus(SirkelStrings.dibatalkan), findsOneWidget);
        final nonaktif = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, SirkelStrings.sirkelDibatalkan),
        );
        expect(nonaktif.onPressed, isNull);
        expect(find.byTooltip(SirkelStrings.ajakTeman), findsNothing);
        expect(find.text(SirkelStrings.keluarSirkel), findsNothing);
        expect(find.text(SirkelStrings.gabung), findsNothing);
        expect(find.text(SirkelSayaStrings.masukSesi), findsNothing);

        await tester.tap(
          find.widgetWithText(OutlinedButton, SirkelStrings.cariSirkelLain),
        );
        await tester.pumpAndSettle();
        expect(find.byType(DetailSirkelScreen), findsNothing);
        expect(
          tester.state<MainShellState>(find.byType(MainShell)).indexAktif,
          MainShell.tabJelajah,
        );
        expect(find.widgetWithText(InputChip, s1.mataKuliah), findsOneWidget);
      },
    );

    testWidgets('Simpanan: SirkelCard sirkel dibatalkan berlabel Dibatalkan', (
      tester,
    ) async {
      SirkelProvider().toggleSimpan('s1');
      rakaBatalkanS1J93();
      await pasang(tester, const SimpananScreen());
      await tester.pumpAndSettle();
      expect(find.byType(SirkelCard), findsOneWidget);
      expect(labelStatus(SirkelStrings.dibatalkan), findsOneWidget);
    });

    test('FilterSirkel KRS saya: dihitung di jumlahAktif; bersama mata kuliah '
        'hasilnya irisan', () {
      final krs = DummyData.mataKuliahKrs.toSet();
      final mendatang = DummyData.sirkelMendatang();
      final filter = const FilterSirkel().denganKrs(true, krs);
      expect(filter.aktif, isTrue);
      expect(filter.jumlahAktif, 1);
      expect(
        saringSirkel(mendatang, filter: filter).map((s) => s.id).toList(),
        [
          for (final s in mendatang)
            if (krs.contains(s.mataKuliah)) s.id,
        ],
      );
      // Mata kuliah di KRS → irisan = sirkel mata kuliah itu.
      final diKrs = mendatang.firstWhere((s) => krs.contains(s.mataKuliah));
      final irisan = filter.denganMataKuliah({diKrs.mataKuliah});
      expect(irisan.jumlahAktif, 2);
      expect(
        saringSirkel(
          mendatang,
          filter: irisan,
        ).map((s) => s.mataKuliah).toSet(),
        {diKrs.mataKuliah},
      );
      // Mata kuliah di luar KRS → kosong.
      final luar = mendatang.firstWhere((s) => !krs.contains(s.mataKuliah));
      expect(
        saringSirkel(
          mendatang,
          filter: filter.denganMataKuliah({luar.mataKuliah}),
        ),
        isEmpty,
      );
      // Mode tetap membawa KRS; dimatikan → tanpa KRS.
      expect(filter.denganMode(ModeBelajar.online).hanyaKrs, isTrue);
      expect(filter.denganKrs(false, krs).aktif, isFalse);
    });

    testWidgets('chip KRS saya di Jelajah menyaring sesuai KRS dan menambah '
        'badge filter', (tester) async {
      await pasang(tester, const JelajahScreen());
      await tester.pumpAndSettle();
      final krs = DummyData.mataKuliahKrs;
      final semua = DummyData.sirkelMendatang().length;
      final diKrs = DummyData.sirkelMendatang()
          .where((s) => krs.contains(s.mataKuliah))
          .length;
      expect(diKrs, greaterThan(0));
      expect(find.text(JelajahStrings.jumlahHasil(semua)), findsOneWidget);

      final chip = find.widgetWithText(FilterChip, JelajahStrings.chipKrs);
      // Chip KRS saya sebelum chip Mode.
      expect(
        tester.getTopLeft(chip).dx,
        lessThan(
          tester
              .getTopLeft(
                find.widgetWithText(FilterChip, JelajahStrings.chipMode),
              )
              .dx,
        ),
      );
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(tester.widget<FilterChip>(chip).selected, isTrue);
      expect(find.text(JelajahStrings.jumlahHasil(diKrs)), findsOneWidget);
      final badge = tester.widget<Badge>(
        find.ancestor(
          of: find.byTooltip(JelajahStrings.tooltipFilter),
          matching: find.byType(Badge),
        ),
      );
      expect(badge.isLabelVisible, isTrue);

      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(find.text(JelajahStrings.jumlahHasil(semua)), findsOneWidget);
    });

    testWidgets('KRS saya tanpa hasil → EmptyState santai + "Lihat semua '
        'sirkel"', (tester) async {
      final sirkel = _SirkelTanpaKrsJ93();
      tester.view.physicalSize = hpPortrait;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          ChangeNotifierProvider<SirkelProvider>.value(
            value: sirkel,
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const JelajahScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, JelajahStrings.chipKrs));
      await tester.pumpAndSettle();
      expect(find.text(JelajahStrings.kosongKrsJudul), findsOneWidget);
      final lihat = find.widgetWithText(
        OutlinedButton,
        JelajahStrings.lihatSemuaSirkel,
      );
      expect(lihat, findsOneWidget);
      await ketukTerlihat(tester, lihat);
      expect(find.text(JelajahStrings.kosongKrsJudul), findsNothing);
      expect(
        tester
            .widget<FilterChip>(
              find.widgetWithText(FilterChip, JelajahStrings.chipKrs),
            )
            .selected,
        isFalse,
      );
      expect(
        find.text(JelajahStrings.jumlahHasil(sirkel.mendatang().length)),
        findsOneWidget,
      );
    });

    testWidgets('9.3b: "Atur ulang" di sheet Filter juga mematikan KRS saya; '
        'badge kembali tersembunyi', (tester) async {
      await pasang(tester, const JelajahScreen());
      await tester.pumpAndSettle();
      final chipKrs = find.widgetWithText(FilterChip, JelajahStrings.chipKrs);
      await ketukTerlihat(tester, chipKrs);
      expect(tester.widget<FilterChip>(chipKrs).selected, isTrue);

      await tester.tap(find.byTooltip(JelajahStrings.tooltipFilter));
      await tester.pumpAndSettle();
      final diSheet = find.byType(BottomSheet);
      await ketukTerlihat(
        tester,
        find.descendant(of: diSheet, matching: find.text(SirkelStrings.online)),
      );
      // Badge judul sheet: KRS saya + mode = 2.
      expect(
        tester.widget<Badge>(find.byKey(kunciBadgeFilterSheet)).isLabelVisible,
        isTrue,
      );
      expect(
        find.descendant(
          of: find.byKey(kunciBadgeFilterSheet),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );

      await ketukTerlihat(
        tester,
        find.descendant(
          of: diSheet,
          matching: find.widgetWithText(TextButton, JelajahStrings.reset),
        ),
      );
      expect(
        tester.widget<Badge>(find.byKey(kunciBadgeFilterSheet)).isLabelVisible,
        isFalse,
      );
      await ketukTerlihat(
        tester,
        find.descendant(of: diSheet, matching: find.byType(FilledButton)),
      );
      expect(find.byType(BottomSheet), findsNothing);
      expect(tester.widget<FilterChip>(chipKrs).selected, isFalse);
      final badge = tester.widget<Badge>(
        find.ancestor(
          of: find.byTooltip(JelajahStrings.tooltipFilter),
          matching: find.byType(Badge),
        ),
      );
      expect(badge.isLabelVisible, isFalse);
      expect(
        find.text(
          JelajahStrings.jumlahHasil(DummyData.sirkelMendatang().length),
        ),
        findsOneWidget,
      );
    });

    testWidgets('9.3b: EmptyState "Atur ulang filter" juga mematikan KRS '
        'saya', (tester) async {
      await pasang(tester, const JelajahScreen());
      await tester.pumpAndSettle();
      final chipKrs = find.widgetWithText(FilterChip, JelajahStrings.chipKrs);
      await ketukTerlihat(tester, chipKrs);
      // Kata kunci yang tidak cocok dengan apa pun → EmptyState umum (KRS
      // saya sendiri masih punya hasil).
      await tester.enterText(find.byType(SearchBar), 'zzqx-tidak-ada');
      await tester.pumpAndSettle();
      final aturUlang = find.widgetWithText(
        OutlinedButton,
        JelajahStrings.aturUlangFilter,
      );
      expect(aturUlang, findsOneWidget);
      await ketukTerlihat(tester, aturUlang);
      expect(tester.widget<FilterChip>(chipKrs).selected, isFalse);
      expect(
        find.text(
          JelajahStrings.jumlahHasil(DummyData.sirkelMendatang().length),
        ),
        findsOneWidget,
      );
    });

    testWidgets('render Detail mentor + dialog batalkan 4 ukuran × 2 tema', (
      tester,
    ) async {
      var id = '';
      await ujiRender(
        tester,
        () => DetailSirkelScreen(sirkelId: id),
        sebelum: () => id = panduJ93(),
        siapkan: (tester) async {
          await bukaMenuJ93(tester);
          await tester.tap(find.text(SirkelStrings.batalkanSirkel));
          await tester.pumpAndSettle();
          expect(find.byType(AlertDialog), findsOneWidget);
        },
      );
    });

    testWidgets('render Detail sirkel dibatalkan 4 ukuran × 2 tema', (
      tester,
    ) async {
      await ujiRender(
        tester,
        () => const DetailSirkelScreen(sirkelId: 's1'),
        sebelum: rakaBatalkanS1J93,
      );
    });
  });

  group('Iterasi 9 (9-J4): audit teks & satu pintu Clipboard', () {
    test(
      'SnackBar batal = teks tombol nonaktif (satu sumber), tanpa titik',
      () {
        expect(
          identical(
            SirkelStrings.sirkelDibatalkanSnack,
            SirkelStrings.sirkelDibatalkan,
          ),
          isTrue,
        );
        for (final snack in [
          SirkelStrings.sirkelDibatalkanSnack,
          SirkelStrings.tautanDisalin,
          SirkelStrings.disimpan,
          SirkelStrings.keluarBerhasil,
          SirkelStrings.laporanTerkirim,
          SirkelStrings.keluarDitolakDimulai,
          SirkelStrings.batalkanGagal,
        ]) {
          expect(snack, isNot(endsWith('.')), reason: snack);
        }
        // Subjudul Jelajah tanpa titik; nama layar = judul AppBar.
        expect(JelajahStrings.subjudul, isNot(endsWith('.')));
        expect(SirkelStrings.judulDetail, 'Detail sirkel');
      },
    );

    testWidgets('salinKeClipboard (dipakai Ajak teman & Salin tautan sheet '
        'sesi) menyalin teks lewat Clipboard.setData', (tester) async {
      final salin = <String>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (
        panggilan,
      ) async {
        if (panggilan.method == 'Clipboard.setData') {
          salin.add('${(panggilan.arguments as Map)['text']}');
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      final tautan = SirkelSayaStrings.tautanOnline('s1');
      await salinKeClipboard(tautan);
      expect(salin, [tautan]);
    });
  });

  group('Iterasi 9 (9-J5): chip bermenu, menu urutan, FAB, tinggi kartu', () {
    int jumlahJ95(FilterSirkel filter, {DateTime? hariIni}) => saringSirkel(
      DummyData.sirkelMendatang(),
      filter: filter,
      hariIni: hariIni,
    ).length;

    /// Teks label chip bermenu [nama] saat ini.
    String labelJ95(WidgetTester tester, String nama) => tester
        .widget<Text>(
          find.descendant(of: chipMenuJ95(nama), matching: find.byType(Text)),
        )
        .data!;

    Badge badgeFilterJ95(WidgetTester tester) => tester.widget<Badge>(
      find.ancestor(
        of: find.byTooltip(JelajahStrings.tooltipFilter),
        matching: find.byType(Badge),
      ),
    );

    testWidgets('chip Mode: menu bertombol radio; Online menyaring & jadi '
        'label chip; Semua mengembalikan', (tester) async {
      await pasang(tester, const JelajahScreen());
      await tester.pumpAndSettle();
      expect(labelJ95(tester, JelajahStrings.chipMode), 'Mode');

      await ketukTerlihat(tester, chipMenuJ95(JelajahStrings.chipMode));
      expect(
        find.byWidgetPredicate((w) => w is RadioMenuButton<int>),
        findsNWidgets(3),
      );
      await tester.tap(entriMenuJ95(SirkelStrings.online));
      await tester.pumpAndSettle();
      expect(labelJ95(tester, JelajahStrings.chipMode), SirkelStrings.online);
      expect(
        find.text(
          JelajahStrings.jumlahHasil(
            jumlahJ95(const FilterSirkel(mode: ModeBelajar.online)),
          ),
        ),
        findsOneWidget,
      );
      expect(badgeFilterJ95(tester).isLabelVisible, isTrue);
      // Pembaca layar & tooltip menyebut nama + nilai.
      expect(
        find.byTooltip(
          JelajahStrings.namaNilai(
            JelajahStrings.chipMode,
            SirkelStrings.online,
          ),
        ),
        findsOneWidget,
      );

      await pilihChipMenuJ95(
        tester,
        JelajahStrings.chipMode,
        JelajahStrings.modeSemua,
      );
      expect(
        labelJ95(tester, JelajahStrings.chipMode),
        JelajahStrings.chipMode,
      );
      expect(badgeFilterJ95(tester).isLabelVisible, isFalse);
      expect(
        find.text(
          JelajahStrings.jumlahHasil(DummyData.sirkelMendatang().length),
        ),
        findsOneWidget,
      );
    });

    testWidgets('chip Waktu: Hari ini lalu Minggu ini saling menggantikan; '
        'Badge menghitung waktu sekali; sheet Filter sinkron', (tester) async {
      // Acuan = tanggal sesi pertama, agar "Hari ini" pasti berisi.
      final acuan = DummyData.sirkelMendatang().first.waktuMulai;
      await pasang(
        tester,
        JelajahScreen(hariIni: acuan),
        ukuran: const Size(400, 900),
      );
      await tester.pumpAndSettle();
      for (final (waktu, label) in [
        (WaktuCepat.hariIni, JelajahStrings.waktuHariIni),
        (WaktuCepat.mingguIni, JelajahStrings.waktuMingguIni),
      ]) {
        await pilihChipMenuJ95(tester, JelajahStrings.chipWaktu, label);
        expect(labelJ95(tester, JelajahStrings.chipWaktu), label);
        expect(
          find.text(
            JelajahStrings.jumlahHasil(
              jumlahJ95(FilterSirkel(waktu: waktu), hariIni: acuan),
            ),
          ),
          findsOneWidget,
          reason: label,
        );
        expect(
          (badgeFilterJ95(tester).label! as Text).data,
          '1',
          reason: label,
        );
      }

      // Sheet Filter menampilkan Minggu ini sebagai pilihan aktif.
      await tester.tap(find.byTooltip(JelajahStrings.tooltipFilter));
      await tester.pumpAndSettle();
      bool terpilihDiSheet(String label) => tester
          .widget<ChoiceChip>(
            find.descendant(
              of: find.byType(BottomSheet),
              matching: find.widgetWithText(ChoiceChip, label),
            ),
          )
          .selected;
      expect(terpilihDiSheet(JelajahStrings.waktuMingguIni), isTrue);
      expect(terpilihDiSheet(JelajahStrings.waktuHariIni), isFalse);
      expect(terpilihDiSheet(JelajahStrings.kapanSaja), isFalse);
    });

    testWidgets('tanggal dari sheet Filter menjadi label chip Waktu dan '
        'mengosongkan Hari ini; menunya memuat tanggal itu', (tester) async {
      await pasang(tester, const JelajahScreen(), ukuran: const Size(400, 900));
      await tester.pumpAndSettle();
      await pilihChipMenuJ95(
        tester,
        JelajahStrings.chipWaktu,
        JelajahStrings.waktuMingguIni,
      );

      await tester.tap(find.byTooltip(JelajahStrings.tooltipFilter));
      await tester.pumpAndSettle();
      await ketukTerlihat(tester, find.text(JelajahStrings.pilihTanggal));
      // Tanggal awal picker = hari ini; langsung OK.
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await ketukTerlihat(
        tester,
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(FilledButton),
        ),
      );

      final tanggal = formatTanggalSingkat(DateTime.now());
      expect(labelJ95(tester, JelajahStrings.chipWaktu), tanggal);
      expect((badgeFilterJ95(tester).label! as Text).data, '1');
      expect(
        find.text(
          JelajahStrings.jumlahHasil(
            jumlahJ95(FilterSirkel(tanggal: DateTime.now())),
          ),
        ),
        findsOneWidget,
      );

      await ketukTerlihat(tester, chipMenuJ95(JelajahStrings.chipWaktu));
      expect(entriMenuJ95(tanggal), findsOneWidget);
      await tester.tap(entriMenuJ95(JelajahStrings.waktuHariIni));
      await tester.pumpAndSettle();
      expect(
        labelJ95(tester, JelajahStrings.chipWaktu),
        JelajahStrings.waktuHariIni,
      );
      // Tanggal hilang dari menu setelah diganti.
      await ketukTerlihat(tester, chipMenuJ95(JelajahStrings.chipWaktu));
      expect(entriMenuJ95(tanggal), findsNothing);
    });

    testWidgets('menu urutan memilih langsung (tanpa sheet) & label berubah', (
      tester,
    ) async {
      await pasang(tester, const JelajahScreen());
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(
          TextButton,
          JelajahStrings.labelUrutan(UrutanSirkel.relevan),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(
        find.byWidgetPredicate((w) => w is RadioMenuButton<int>),
        findsNWidgets(UrutanSirkel.values.length),
      );
      final kursi = JelajahStrings.labelUrutan(UrutanSirkel.kursiTerbanyak);
      await tester.tap(entriMenuJ95(kursi));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextButton, kursi), findsOneWidget);
      final harapan = saringSirkel(
        DummyData.sirkelMendatang(),
        filter: const FilterSirkel(urutan: UrutanSirkel.kursiTerbanyak),
      ).first;
      expect(
        tester.widget<SirkelCard>(find.byType(SirkelCard).first).sirkel.id,
        harapan.id,
      );
      // Urutan bukan penyaring: Badge tetap tersembunyi.
      expect(badgeFilterJ95(tester).isLabelVisible, isFalse);
    });

    testWidgets('FAB: berteks di puncak, bulat setelah digulir, berteks lagi '
        'di puncak; tooltip tetap', (tester) async {
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await pasang(tester, const JelajahScreen());
      await tester.pumpAndSettle();
      final fab = find.byType(FloatingActionButton);
      final teks = find.descendant(
        of: fab,
        matching: find.text(JelajahStrings.buatSirkel),
      );
      expect(teks, findsOneWidget);
      final lebarAwal = tester.getSize(fab).width;

      final daftar = find.byType(CustomScrollView);
      await tester.drag(daftar, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(teks, findsNothing);
      final bulat = tester.getSize(fab);
      expect(bulat.width, lessThan(lebarAwal));
      expect(bulat.width, closeTo(bulat.height, 0.5));
      expect(find.byTooltip(JelajahStrings.buatSirkel), findsOneWidget);

      await tester.drag(daftar, const Offset(0, 1200));
      await tester.pumpAndSettle();
      expect(teks, findsOneWidget);
      expect(tester.getSize(fab).width, closeTo(lebarAwal, 0.5));
    });

    testWidgets('kartu 1 kolom setinggi isinya (Jelajah & Simpanan); grid '
        '2 kolom tetap sama tinggi', (tester) async {
      /// Ruang kosong di bawah bar keterisian kartu pertama. 9-J7: bar
      /// ditengahkan di baris setinggi avatar, jadi batasnya padding kartu +
      /// setengah avatar.
      const batasSisa = AppSizes.m + AppSizes.avatarS / 2;
      double sisaBawah() {
        final kartu = find.byType(SirkelCard).first;
        final bar = find.descendant(
          of: kartu,
          matching: find.byType(LinearProgressIndicator),
        );
        return tester.getRect(kartu).bottom - tester.getRect(bar).bottom;
      }

      await pasang(tester, const JelajahScreen());
      await tester.pumpAndSettle();
      expect(sisaBawah(), lessThanOrEqualTo(batasSisa));

      await tester.pumpWidget(const SizedBox.shrink());
      DummyData.toggleSimpanSirkel('s1');
      await pasang(tester, const SimpananScreen());
      await tester.pumpAndSettle();
      expect(sisaBawah(), lessThanOrEqualTo(batasSisa));

      await tester.pumpWidget(const SizedBox.shrink());
      await pasang(
        tester,
        const JelajahScreen(),
        ukuran: const Size(768, 1024),
      );
      await tester.pumpAndSettle();
      final kartu = find.byType(SirkelCard);
      expect(
        tester.getSize(kartu.at(0)).height,
        closeTo(tester.getSize(kartu.at(1)).height, 0.01),
      );
      expect(
        tester.getTopLeft(kartu.at(0)).dy,
        tester.getTopLeft(kartu.at(1)).dy,
      );
    });

    testWidgets('jumlah kolom berubah (rotasi): kunci tur kartu pertama tetap '
        'terpasang tanpa galat', (tester) async {
      final semantics = tester.ensureSemantics();
      await pasang(tester, const JelajahScreen());
      await tester.pumpAndSettle();
      for (final ukuran in [hpLandscape, hpPortrait, desktop]) {
        tester.view.physicalSize = ukuran;
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$ukuran');
        expect(TurKunci.kartuSirkel.currentContext, isNotNull);
      }
      semantics.dispose();
    });
  });

  group('Iterasi 9 (9-J6): transisi halaman, gulir memantul, KacaBuram, '
      'sheet', () {
    /// Builder MaterialApp yang meniru pengaturan sistem "kurangi gerak".
    TransitionBuilder tanpaGerakJ96({required bool mati}) =>
        (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: mati),
          child: child!,
        );

    test('tema: transisi iOS di semua platform, tanpa riak, tetap setara saat '
        'dibuat ulang', () {
      for (final tema in [AppTheme.light(), AppTheme.dark()]) {
        for (final platform in TargetPlatform.values) {
          expect(
            tema.pageTransitionsTheme.builders[platform],
            isA<TransisiHalamanSirkel>(),
            reason: platform.name,
          );
        }
        expect(tema.splashFactory, NoSplash.splashFactory);
      }
      expect(AppTheme.light(), AppTheme.light());
      expect(AppTheme.dark(), AppTheme.dark());
    });

    testWidgets('halaman baru meluncur dari kanan; animasi dimatikan → '
        'langsung di posisi akhir', (tester) async {
      tester.view.physicalSize = hpPortrait;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      const kunci = ValueKey('halaman-baru');
      for (final mati in const [false, true]) {
        await tester.pumpWidget(
          MaterialApp(
            // Key berbeda agar Navigator dibuat baru.
            key: ValueKey(mati),
            theme: AppTheme.light(),
            builder: tanpaGerakJ96(mati: mati),
            home: const Scaffold(body: Text('asal')),
          ),
        );
        tester
            .state<NavigatorState>(find.byType(Navigator))
            .push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    const Scaffold(body: SizedBox.expand(key: kunci)),
              ),
            );
        // Frame pertama memasang halaman (Hero menahannya offstage satu
        // frame), frame kedua menggambarnya. Waktu belum maju sama sekali.
        await tester.pump();
        await tester.pump();
        final x = tester.getTopLeft(find.byKey(kunci)).dx;
        expect(x, mati ? 0 : greaterThan(hpPortrait.width / 2));

        await tester.pumpAndSettle();
        expect(tester.getTopLeft(find.byKey(kunci)).dx, 0);
      }
    });

    testWidgets('geser dari tepi kiri menutup Detail Sirkel; halaman yang '
        'PopScope-nya melarang kembali tetap terbuka', (tester) async {
      await pasang(tester, const Scaffold(body: Text('asal')));
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      Future<void> geserTepiKiri() async {
        await tester.dragFrom(const Offset(5, 400), const Offset(300, 0));
        await tester.pumpAndSettle();
      }

      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => const DetailSirkelScreen(sirkelId: 's1'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(DetailSirkelScreen), findsOneWidget);
      await geserTepiKiri();
      expect(find.byType(DetailSirkelScreen), findsNothing);
      expect(find.text('asal'), findsOneWidget);

      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => const PopScope<Object?>(
            canPop: false,
            child: Scaffold(body: Text('terkunci')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final posisi = tester.getTopLeft(find.text('terkunci'));
      await geserTepiKiri();
      expect(find.text('terkunci'), findsOneWidget);
      expect(tester.getTopLeft(find.text('terkunci')), posisi);
    });

    testWidgets('Jelajah: daftar memantul di ujung atas tanpa glow/stretch', (
      tester,
    ) async {
      tester.view.physicalSize = hpPortrait;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            scrollBehavior: const PerilakuGulirSirkel(),
            home: const JelajahScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final posisi = tester
          .stateList<ScrollableState>(find.byType(Scrollable))
          .firstWhere(
            (s) => axisDirectionToAxis(s.axisDirection) == Axis.vertical,
          )
          .position;
      // Physics milik daftar dirangkai di atas perilaku gulir aplikasi.
      var memantul = false;
      for (
        ScrollPhysics? fisika = posisi.physics;
        fisika != null;
        fisika = fisika.parent
      ) {
        memantul = memantul || fisika is BouncingScrollPhysics;
      }
      expect(memantul, isTrue);

      final jari = await tester.startGesture(const Offset(180, 500));
      await jari.moveBy(const Offset(0, 40));
      await jari.moveBy(const Offset(0, 120));
      await tester.pump();
      expect(posisi.pixels, lessThan(0));
      expect(find.byType(StretchingOverscrollIndicator), findsNothing);
      expect(find.byType(GlowingOverscrollIndicator), findsNothing);
      await jari.up();
      await tester.pumpAndSettle();
      expect(posisi.pixels, moreOrLessEquals(0, epsilon: 0.5));
    });

    testWidgets(
      'KacaBuram: hadir = blur & lapisan tembus pandang; kekuatan 0 = '
      'tanpa filter dan tidak terlihat; ukurannya sama (terang & gelap)',
      (tester) async {
        for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
          final ukuran = <Size>{};
          for (final kekuatan in const [1.0, 0.0]) {
            await tester.pumpWidget(
              MaterialApp(
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: mode,
                home: Scaffold(
                  body: Align(
                    alignment: Alignment.topLeft,
                    child: KacaBuram.tebal(
                      kekuatan: kekuatan,
                      child: const SizedBox(width: 200, height: 56),
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            final kaca = find.byType(KacaBuram);
            ukuran.add(tester.getSize(kaca));
            final scheme = Theme.of(tester.element(kaca)).colorScheme;
            final alasan = '${mode.name} kekuatan=$kekuatan';
            expect(
              find.descendant(of: kaca, matching: find.byType(BackdropFilter)),
              kekuatan == 0 ? findsNothing : findsOneWidget,
              reason: alasan,
            );
            final wadah = tester.widget<AnimatedContainer>(
              find.descendant(
                of: kaca,
                matching: find.byType(AnimatedContainer),
              ),
            );
            expect(
              (wadah.decoration! as BoxDecoration).color!.a,
              moreOrLessEquals(KacaBuram.alfaTebal * kekuatan, epsilon: 1e-6),
              reason: alasan,
            );
            expect(
              (wadah.decoration! as BoxDecoration).color!.withValues(alpha: 1),
              scheme.surface,
              reason: alasan,
            );
            expect(
              tester
                  .widget<TepiCahaya>(
                    find.descendant(
                      of: kaca,
                      matching: find.byType(TepiCahaya),
                    ),
                  )
                  .kekuatan,
              kekuatan,
              reason: alasan,
            );
          }
          expect(ukuran, {const Size(200, 56)});
        }
      },
    );

    testWidgets('showSheetForm & showSheetPilihan: masuk melambat, keluar '
        'lebih cepat; animasi dimatikan → tanpa animasi', (tester) async {
      Widget isi(BuildContext context) =>
          const SizedBox(height: 100, child: Text('isi sheet'));
      for (final mati in const [false, true]) {
        for (final pilihan in const [false, true]) {
          await tester.pumpWidget(
            MaterialApp(
              key: ValueKey('$mati-$pilihan'),
              theme: AppTheme.light(),
              builder: tanpaGerakJ96(mati: mati),
              home: const Scaffold(body: Text('asal')),
            ),
          );
          final asal = tester.element(find.text('asal'));
          if (pilihan) {
            showSheetPilihan<void>(asal, builder: isi);
          } else {
            showSheetForm<void>(asal, builder: isi);
          }
          await tester.pumpAndSettle();
          final rute = ModalRoute.of(tester.element(find.text('isi sheet')));
          final gaya =
              (rute! as ModalBottomSheetRoute<void>).sheetAnimationStyle;
          if (mati) {
            expect(gaya, AnimationStyle.noAnimation);
            continue;
          }
          expect(gaya?.duration, AppMotion.sheetMasuk);
          expect(gaya?.reverseDuration, AppMotion.sheetKeluar);
          expect(gaya?.curve, AppMotion.kurvaMelambat);
          expect(AppMotion.sheetKeluar, lessThan(AppMotion.sheetMasuk));
        }
      }
    });

    // 9.6b: AnimatedSize berdurasi 0 melanggar layout; UkuranHalus
    // melewatinya bila animasi dimatikan.
    testWidgets('UkuranHalus: ukuran berubah halus; animasi dimatikan → '
        'langsung ukuran akhir tanpa exception', (tester) async {
      for (final mati in const [false, true]) {
        Future<void> pasangTinggi(double tinggi) => tester.pumpWidget(
          MaterialApp(
            key: ValueKey(mati),
            theme: AppTheme.light(),
            builder: tanpaGerakJ96(mati: mati),
            home: Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: UkuranHalus(
                  alignment: Alignment.topLeft,
                  child: SizedBox(width: 100, height: tinggi),
                ),
              ),
            ),
          ),
        );
        Size ukuran() => tester.getSize(find.byType(UkuranHalus));

        await pasangTinggi(40);
        await tester.pumpAndSettle();
        expect(ukuran(), const Size(100, 40));

        await pasangTinggi(120);
        expect(tester.takeException(), isNull, reason: 'mati=$mati');
        if (!mati) {
          await tester.pump(AppMotion.sedang ~/ 5);
          expect(ukuran().height, inExclusiveRange(40, 120));
          await tester.pumpAndSettle();
        }
        expect(ukuran(), const Size(100, 120), reason: 'mati=$mati');
        expect(tester.hasRunningAnimations, isFalse);
      }
    });

    /// Memasang [layar] di HP potret dengan animasi sistem dimatikan.
    Future<void> pasangMatiJ96b(WidgetTester tester, Widget layar) async {
      tester.view.physicalSize = hpPortrait;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            builder: tanpaGerakJ96(mati: true),
            home: layar,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('animasi dimatikan: sheet Filter dibuka penuh & diringkas '
        'tanpa exception', (tester) async {
      await pasangMatiJ96b(tester, const Scaffold(body: Text('asal')));
      final sumber = DummyData.sirkelMendatang();
      final jumlahMk = {for (final s in sumber) s.mataKuliah}.length;
      expect(jumlahMk, greaterThan(maksChipMataKuliah));
      showFilterSheet(
        tester.element(find.text('asal')),
        awal: const FilterSirkel(),
        sumber: sumber,
      );
      await tester.pumpAndSettle();
      final chip = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(FilterChip),
      );
      expect(chip, findsNWidgets(maksChipMataKuliah));

      await ketukTerlihat(
        tester,
        find.text(SirkelStrings.chipLainnya(jumlahMk - maksChipMataKuliah)),
      );
      expect(tester.takeException(), isNull);
      expect(chip, findsNWidgets(jumlahMk));

      await ketukTerlihat(tester, find.text(JelajahStrings.lebihSedikit));
      expect(tester.takeException(), isNull);
      expect(chip, findsNWidgets(maksChipMataKuliah));
    });

    testWidgets('animasi dimatikan: FAB Jelajah mengecil & kembali berteks '
        'tanpa exception', (tester) async {
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await pasangMatiJ96b(tester, const JelajahScreen());
      final fab = find.byType(FloatingActionButton);
      final teks = find.descendant(
        of: fab,
        matching: find.text(JelajahStrings.buatSirkel),
      );
      expect(teks, findsOneWidget);

      final daftar = find.byType(CustomScrollView);
      await tester.drag(daftar, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(teks, findsNothing);
      final bulat = tester.getSize(fab);
      expect(bulat.width, closeTo(bulat.height, 0.5));

      await tester.drag(daftar, const Offset(0, 1200));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(teks, findsOneWidget);
    });

    testWidgets('animasi dimatikan: profil mentor "+N lainnya" membuka semua '
        'mata kuliah tanpa exception', (tester) async {
      await pasangMatiJ96b(tester, const Scaffold(body: Text('asal')));
      // Mentor s1 (Raka) memandu lebih dari 4 mata kuliah.
      final mentor = DummyData.cariSirkel('s1')!.mentor;
      final semua = DummyData.mataKuliahTerverifikasi(mentor.id);
      expect(semua.length, greaterThan(4));
      showProfilMentorSheet(tester.element(find.text('asal')), mentor);
      await tester.pumpAndSettle();
      final chip = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(Chip),
      );
      final lainnya = find.text(SirkelStrings.chipLainnya(semua.length - 4));
      final jumlahAwal = chip.evaluate().length;

      await ketukTerlihat(tester, lainnya);
      expect(tester.takeException(), isNull);
      expect(lainnya, findsNothing);
      expect(chip.evaluate().length, greaterThan(jumlahAwal));
      expect(
        find.text(
          SirkelStrings.mataKuliahNilai(
            semua.last,
            DummyData.nilaiMataKuliah(mentor.id, semua.last)!,
          ),
        ),
        findsOneWidget,
      );
    });
  });

  group('Iterasi 9 (9-J7): kaca, seret mouse, Jelajah menempel, menu konteks, '
      'pin denah', () {
    /// Memasang [layar] seperti di aplikasi (gulir memantul, padding sistem
    /// HP). [animasiMati] meniru mode gerak "Kurangi".
    Future<void> pasangJ97(
      WidgetTester tester,
      Widget layar, {
      Size ukuran = hpPortrait,
      bool animasiMati = false,
    }) async {
      aturLayarUji(tester, ukuran);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              scrollBehavior: const PerilakuGulirSirkel(),
              routes: {
                AppRoutes.detailSirkel: (_) => const DetailSirkelScreen(),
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
    }

    /// Posisi gulir vertikal utama halaman.
    ScrollPosition posisiJ97(WidgetTester tester) => tester
        .stateList<ScrollableState>(find.byType(Scrollable))
        .firstWhere(
          (s) => axisDirectionToAxis(s.axisDirection) == Axis.vertical,
        )
        .position;

    /// Mencatat panggilan HapticFeedback (argumen 'HapticFeedbackType.*').
    List<String> catatGetarJ97(WidgetTester tester) {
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

    Finder tombolBatalJ97() =>
        find.widgetWithText(TextButton, JelajahStrings.batalCari);

    test('KacaBuram: teks bar berkontras ≥ 4,5 di atas sampul paling gelap, '
        'paling terang, dan warna primary (terang & gelap)', () {
      double kontras(Color a, Color b) {
        final x = a.computeLuminance() + 0.05;
        final y = b.computeLuminance() + 0.05;
        return x > y ? x / y : y / x;
      }

      // Rata-rata sampul mata kuliah paling gelap & paling terang setelah
      // diburamkan (assets/images).
      const sampul = {
        'sampul gelap': Color(0xFFD48C7A),
        'sampul terang': Color(0xFFD5F2E6),
      };
      for (final tema in [AppTheme.light(), AppTheme.dark()]) {
        final scheme = tema.colorScheme;
        const alfa = KacaBuram.alfaTebal;
        // 9-J10: isi di belakang kaca disesuaikan nadanya lebih dulu.
        final nada = NadaKaca.untuk(VarianKaca.tebal, scheme.brightness);
        for (final MapEntry(key: nama, value: latar) in {
          ...sampul,
          'primary': scheme.primary,
        }.entries) {
          for (final dasar in [scheme.surface, scheme.surfaceContainer]) {
            final hasil = Color.alphaBlend(
              dasar.withValues(alpha: alfa),
              nada.terapkan(latar),
            );
            for (final teks in [scheme.onSurface, scheme.onSurfaceVariant]) {
              expect(
                kontras(teks, hasil),
                greaterThanOrEqualTo(4.5),
                reason: '${scheme.brightness.name} $nama',
              );
            }
          }
        }
      }
    });

    test('tema: judul besar dirapatkan, angka tabular', () {
      for (final tema in [AppTheme.light(), AppTheme.dark()]) {
        final teks = tema.textTheme;
        for (final gaya in [
          teks.displaySmall,
          teks.headlineMedium,
          teks.headlineSmall,
        ]) {
          expect(gaya!.letterSpacing, lessThan(0));
        }
        const tabular = FontFeature.tabularFigures();
        expect(teks.headlineMedium!.fontFeatures, contains(tabular));
        expect(teks.labelMedium!.fontFeatures, contains(tabular));
      }
    });

    testWidgets('PerilakuGulirSirkel: daftar bisa diseret dengan mouse', (
      tester,
    ) async {
      await pasangJ97(
        tester,
        Scaffold(
          body: ListView(
            children: [for (var i = 0; i < 80; i++) Text('baris $i')],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(
        find.byType(ListView),
        const Offset(0, -200),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(posisiJ97(tester).pixels, greaterThan(0));
    });

    testWidgets('BarAksiBawah = kapsul kaca yang mengambang; isi Detail sirkel '
        'lewat di baliknya dan akhirnya bisa digulir ke atasnya', (
      tester,
    ) async {
      await pasangJ97(tester, const DetailSirkelScreen(sirkelId: 's1'));
      await tester.pumpAndSettle();
      final kapsul = find.descendant(
        of: find.byType(BarAksiBawah),
        matching: find.byType(KacaBuram),
      );
      final kaca = tester.widget<KacaBuram>(kapsul);
      expect(kaca.varian, VarianKaca.lembar);
      expect(kaca.cair, isTrue);
      final kotak = tester.getRect(kapsul);
      expect(kotak.left, BarAksiBawah.jarakTepi);
      expect(kotak.right, 360 - BarAksiBawah.jarakTepi);
      expect(kotak.bottom, lessThanOrEqualTo(800 - BarAksiBawah.jarakBawah));
      final daftar = find.byType(CustomScrollView);
      expect(tester.getRect(daftar).bottom, 800);

      final posisi = posisiJ97(tester);
      posisi.jumpTo(posisi.maxScrollExtent);
      await tester.pumpAndSettle();
      final atasBar = tester.getRect(find.byType(BarAksiBawah)).top;
      for (final teks
          in find
              .descendant(of: daftar, matching: find.byType(Text))
              .evaluate()) {
        final kotak = teks.renderObject! as RenderBox;
        expect(
          kotak.localToGlobal(Offset(0, kotak.size.height)).dy,
          lessThanOrEqualTo(atasBar),
          reason: '${teks.widget}',
        );
      }
    });

    testWidgets('Jelajah: judul besar tergulir; kolom cari & chip menempel di '
        'kepala yang menyatu, dan deretan chip bebas sampai ke tepi layar', (
      tester,
    ) async {
      await pasangJ97(tester, const JelajahScreen());
      await tester.pumpAndSettle();
      final besar = find.byKey(SliverJudulBesar.kunciJudulBesar);
      final kecil = find.byKey(SliverJudulBesar.kunciJudulKecil);
      expect(tester.widget<Text>(besar).data, JelajahStrings.judul);
      expect(kecil, findsNothing);
      final lebarCari = tester.getSize(find.byType(SearchBar)).width;

      posisiJ97(tester).jumpTo(500);
      await tester.pumpAndSettle();
      expect(besar, findsNothing);
      expect(tester.widget<Text>(kecil).data, JelajahStrings.judul);
      final bar = tester.getRect(find.byType(AppBar));
      final cari = tester.getRect(find.byType(SearchBar));
      expect(cari.top, greaterThan(paddingSistem + kToolbarHeight));
      expect(cari.left, AppSizes.pagePadding);
      expect(cari.width, lebarCari);
      final chip = find.widgetWithText(FilterChip, JelajahStrings.chipKrs);
      expect(chip.hitTestable(), findsOneWidget);
      expect(tester.getRect(chip).bottom, lessThanOrEqualTo(bar.bottom));
      // 9-C29: hanya judul ringkasnya yang berkaca, dan tidak menyentuh kolom.
      final kaca = find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(KacaBuram),
      );
      expect(kaca, findsOneWidget);
      expect(tester.widget<KacaBuram>(kaca).key, KapsulJudul.kunciKaca);
      expect(tester.getRect(kaca).bottom, lessThan(cari.top));
      // Area guliran chip selebar layar, dan tidak ada yang memotongnya.
      final deretan = find.ancestor(
        of: chip,
        matching: find.byType(SingleChildScrollView),
      );
      expect(tester.getRect(deretan).left, 0);
      expect(tester.getRect(deretan).right, 360);
      expect(
        find.descendant(
          of: find.byKey(SliverJudulBesar.kunciBawah),
          matching: find.byWidgetPredicate(
            (w) => w is ClipPath && w.clipper is! ShapeBorderClipper,
          ),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('Jelajah 915×412: hanya kolom cari yang menempel, chip ikut '
        'tergulir', (tester) async {
      await pasangJ97(tester, const JelajahScreen(), ukuran: hpLandscape);
      await tester.pumpAndSettle();
      final chip = find.widgetWithText(FilterChip, JelajahStrings.chipKrs);
      expect(chip.hitTestable(), findsOneWidget);
      posisiJ97(tester).jumpTo(400);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(SearchBar)).dy,
        moreOrLessEquals(
          paddingSistem + SliverJudulBesar.sisipBawah + AppSizes.s,
          epsilon: 1,
        ),
      );
      expect(chip.hitTestable(), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Jelajah: Batal muncul saat kolom cari difokuskan; ketuk → '
        'kata kunci kosong, fokus lepas, tombol hilang', (tester) async {
      await pasangJ97(tester, const JelajahScreen());
      await tester.pumpAndSettle();
      expect(tombolBatalJ97(), findsNothing);

      await tester.tap(find.byType(SearchBar));
      await tester.enterText(find.byType(SearchBar), 'kalkulus');
      await tester.pumpAndSettle();
      expect(tombolBatalJ97(), findsOneWidget);
      expect(find.byType(SirkelCard), findsOneWidget);

      await tester.tap(tombolBatalJ97());
      await tester.pumpAndSettle();
      expect(tombolBatalJ97(), findsNothing);
      expect(
        tester.widget<SearchBar>(find.byType(SearchBar)).controller?.text,
        isEmpty,
      );
      expect(
        find.text(
          JelajahStrings.jumlahHasil(DummyData.sirkelMendatang().length),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Jelajah: ditarik ke bawah → SirkelProvider & '
        'NotifikasiProvider disegarkan, lalu kembali ke puncak', (
      tester,
    ) async {
      await pasangJ97(tester, const JelajahScreen());
      await tester.pumpAndSettle();
      final konteks = tester.element(find.byType(JelajahScreen));
      var sirkel = 0;
      var notifikasi = 0;
      konteks.read<SirkelProvider>().addListener(() => sirkel++);
      konteks.read<NotifikasiProvider>().addListener(() => notifikasi++);

      final jari = await tester.startGesture(const Offset(180, 400));
      await jari.moveBy(const Offset(0, 40));
      for (var i = 0; i < 8; i++) {
        await jari.moveBy(const Offset(0, 50));
        await tester.pump();
      }
      await jari.up();
      await tester.pump(AppMotion.segarkan);
      await tester.pumpAndSettle();
      expect(sirkel, greaterThan(0));
      expect(notifikasi, greaterThan(0));
      expect(posisiJ97(tester).pixels, moreOrLessEquals(0, epsilon: 0.5));
      expect(tester.takeException(), isNull);
    });

    testWidgets('SirkelCard: tekan-lama → menu Buka, Simpan, Ajak teman; '
        'Simpan mengubah status + pulau aksi', (tester) async {
      DummyData.aturSirkelDisimpan([]);
      await pasangJ97(tester, const JelajahScreen());
      await tester.pumpAndSettle();
      final kartu = find.byType(SirkelCard).first;
      final id = tester.widget<SirkelCard>(kartu).sirkel.id;
      await gulirKeTengah(tester, kartu);

      final jari = await tester.startGesture(tester.getCenter(kartu));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      await jari.up();
      await tester.pumpAndSettle();
      Finder aksi(String label) =>
          find.widgetWithText(CupertinoContextMenuAction, label);
      expect(aksi(SirkelStrings.buka), findsOneWidget);
      expect(aksi(SirkelStrings.ajakTeman), findsOneWidget);
      // Menahan kartu tidak membuka Detail.
      expect(find.byType(DetailSirkelScreen), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(aksi(SirkelStrings.simpan));
      // Menunya menutup dulu, baru pesannya; waktu tetap karena pumpAndSettle
      // menunggu hatinya selesai (9-R21).
      for (var i = 0; i < 2; i++) {
        await tester.pump();
        await tester.pump(AppMotion.pulau);
      }
      expect(find.byType(CupertinoContextMenuAction), findsNothing);
      expect(DummyData.sirkelDisimpan(id), isTrue);
      expect(find.text(SirkelStrings.disimpan), findsOneWidget);
    });

    testWidgets('SirkelCard di mode Kurangi: tekan-lama membuka sheet aksi '
        'yang sama', (tester) async {
      DummyData.aturSirkelDisimpan([]);
      await pasangJ97(tester, const JelajahScreen(), animasiMati: true);
      await tester.pumpAndSettle();
      final kartu = find.byType(SirkelCard).first;
      final id = tester.widget<SirkelCard>(kartu).sirkel.id;
      await gulirKeTengah(tester, kartu);
      await tester.longPress(kartu);
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoContextMenuAction), findsNothing);
      final simpan = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.widgetWithText(ListTile, SirkelStrings.simpan),
      );
      expect(simpan, findsOneWidget);
      await tester.tap(simpan);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(DummyData.sirkelDisimpan(id), isTrue);
    });

    // 9.7b: aksi yang membuka halaman menunggu menu selesai menutup.
    testWidgets('SirkelCard: tekan-lama → Buka → menu menutup dulu, lalu '
        'Detail sirkel terbuka tanpa exception (juga di mode Kurangi)', (
      tester,
    ) async {
      for (final mati in const [false, true]) {
        await pasangJ97(tester, const JelajahScreen(), animasiMati: mati);
        await tester.pumpAndSettle();
        final kartu = find.byType(SirkelCard).first;
        final judul = tester.widget<SirkelCard>(kartu).sirkel.judul;
        await gulirKeTengah(tester, kartu);

        if (mati) {
          await tester.longPress(kartu);
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(
              of: find.byType(BottomSheet),
              matching: find.widgetWithText(ListTile, SirkelStrings.buka),
            ),
          );
        } else {
          final jari = await tester.startGesture(tester.getCenter(kartu));
          await tester.pump(const Duration(milliseconds: 200));
          await tester.pumpAndSettle();
          await jari.up();
          await tester.pumpAndSettle();
          await tester.tap(
            find.widgetWithText(CupertinoContextMenuAction, SirkelStrings.buka),
          );
          // Menu masih menutup: halaman belum dibuka.
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          expect(find.byType(CupertinoContextMenuAction), findsWidgets);
          expect(find.byType(DetailSirkelScreen), findsNothing);
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Kurangi: $mati');
        expect(find.byType(CupertinoContextMenuAction), findsNothing);
        expect(find.byType(DetailSirkelScreen), findsOneWidget);
        expect(find.text(judul), findsWidgets);

        // Kembali: kartu yang tadi disembunyikan menu tampil lagi.
        Navigator.of(tester.element(find.byType(DetailSirkelScreen))).pop();
        await tester.pumpAndSettle();
        expect(find.byType(DetailSirkelScreen), findsNothing);
        expect(kartu.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'Kurangi: $mati');
      }
    });

    testWidgets('Denah: pin jatuh lalu mendarat dengan getar ringan sekali; '
        'pindah lantai lalu kembali tidak mengulangnya', (tester) async {
      final s2 = DummyData.cariSirkel('s2')!;
      final tujuan = DenahData.cari(s2.lokasi)!;
      final getar = catatGetarJ97(tester);
      await pasangJ97(
        tester,
        DenahScreen(
          argumen: DenahArgumen(lokasi: s2.lokasi, sirkelId: 's2'),
        ),
      );
      double tinggiPin() => tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((c) => c.painter)
          .whereType<DenahPainter>()
          .firstWhere((p) => p.lantai.nomor == tujuan.lantai)
          .jatuhPin!
          .value;
      expect(tinggiPin(), greaterThan(0));
      await tester.pumpAndSettle();
      expect(tinggiPin(), 0);
      const sekali = ['HapticFeedbackType.selectionClick'];
      expect(getar, sekali);

      // 9-C8: setiap ketukan tab lantai juga bergetar ringan sekali. Dihitung
      // per ketukan: bila pin ikut bergetar lagi, jumlahnya menjadi dua.
      for (final nomor in [3, tujuan.lantai]) {
        getar.clear();
        await tester.tap(find.text(SirkelStrings.lantai(nomor)));
        await tester.pumpAndSettle();
        expect(getar, sekali, reason: 'lantai $nomor');
      }
      expect(tinggiPin(), 0);
    });
  });

  group('Iterasi 9 (9-J8): bahan kaca, TombolKaca, zoom kartu', () {
    /// Memasang [layar] seperti di aplikasi: gulir memantul, padding sistem,
    /// route Detail, dan mode Kurangi ([animasiMati]).
    Future<void> pasangJ98(
      WidgetTester tester,
      Widget layar, {
      Size ukuran = hpPortrait,
      ThemeMode mode = ThemeMode.light,
      bool animasiMati = false,
    }) async {
      aturLayarUji(tester, ukuran);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: mode,
              scrollBehavior: const PerilakuGulirSirkel(),
              routes: {
                // 9-J15: route aplikasi, termasuk LatarHalaman-nya.
                AppRoutes.detailSirkel:
                    AppRoutes.routes[AppRoutes.detailSirkel]!,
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

    /// Menyalakan "Kurangi transparansi" di Pengaturan.
    Future<void> kurangiTransparansiJ98(WidgetTester tester) async {
      tester
          .element(find.byType(Navigator).first)
          .read<PengaturanProvider>()
          .aturKurangiTransparansi(true);
      await tester.pumpAndSettle();
    }

    double kontrasJ98(Color a, Color b) {
      final x = a.computeLuminance() + 0.05;
      final y = b.computeLuminance() + 0.05;
      return x > y ? x / y : y / x;
    }

    /// Warna lapisan kaca yang tergambar di [kaca].
    Color warnaKacaJ98(WidgetTester tester, Finder kaca) {
      final wadah = tester.widget<AnimatedContainer>(
        find
            .descendant(of: kaca, matching: find.byType(AnimatedContainer))
            .first,
      );
      return (wadah.decoration! as BoxDecoration).color!;
    }

    testWidgets('KacaBuram tipis/tebal: kepekatan sesuai varian & bertepi '
        'cahaya; Kurangi transparansi → solid tanpa BackdropFilter', (
      tester,
    ) async {
      const kunciTipis = ValueKey('tipis');
      const kunciTebal = ValueKey('tebal');
      for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
        await pasangJ98(
          tester,
          const Scaffold(
            body: Column(
              children: [
                KacaBuram.tipis(
                  key: kunciTipis,
                  child: SizedBox(width: 44, height: 44),
                ),
                KacaBuram.tebal(
                  key: kunciTebal,
                  child: SizedBox(width: 200, height: 64),
                ),
              ],
            ),
          ),
          mode: mode,
        );
        final scheme = Theme.of(tester.element(find.byKey(kunciTipis)))
            .colorScheme;
        for (final (kunci, varian) in const [
          (kunciTipis, VarianKaca.tipis),
          (kunciTebal, VarianKaca.tebal),
        ]) {
          final kaca = find.byKey(kunci);
          final alfa = KacaBuram.alfaVarian(varian);
          expect(
            warnaKacaJ98(tester, kaca),
            scheme.surface.withValues(alpha: alfa),
            reason: '${mode.name} ${varian.name}',
          );
          expect(
            find.descendant(of: kaca, matching: find.byType(BackdropFilter)),
            findsOneWidget,
          );
          // Tepi cahaya: hanya garisnya (kilaunya di belakang isi), dan tidak
          // menambah ukuran kaca.
          final tepi = find.descendant(
            of: kaca,
            matching: find.byType(TepiCahaya),
          );
          expect(tepi, findsOneWidget);
          final pelukis =
              tester
                      .widget<CustomPaint>(
                        find.descendant(
                          of: tepi,
                          matching: find.byType(CustomPaint),
                        ),
                      )
                      .painter!
                  as PelukisTepiCahaya;
          expect(pelukis.terang, CahayaKaca.warna(scheme.brightness).$1);
          expect(pelukis.kilau, isNull);
          expect(tester.getSize(tepi), tester.getSize(kaca));
        }
        expect(tester.getSize(find.byKey(kunciTipis)), const Size(44, 44));

        await kurangiTransparansiJ98(tester);
        expect(find.byType(BackdropFilter), findsNothing);
        for (final kunci in const [kunciTipis, kunciTebal]) {
          expect(warnaKacaJ98(tester, find.byKey(kunci)), scheme.surface);
        }
      }
    });

    testWidgets('sorot sentuh: muncul di titik jari lalu hilang ≤ 300 ms; '
        'tanpa sorot di mode Kurangi & Kurangi transparansi', (tester) async {
      expect(
        AppMotion.sorot,
        lessThanOrEqualTo(const Duration(milliseconds: 300)),
      );
      const kunci = ValueKey('kaca');
      PelukisSorot sorot() => tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.byKey(kunci),
              matching: find.byType(CustomPaint),
            ),
          )
          .map((c) => c.foregroundPainter)
          .whereType<PelukisSorot>()
          .single;
      const layar = Scaffold(
        body: Center(
          child: KacaBuram.tebal(
            key: kunci,
            sorotSentuh: true,
            child: SizedBox(width: 200, height: 64),
          ),
        ),
      );
      Future<void> tekan({required bool tampil}) async {
        expect(sorot().kepekatan, 0);
        final pojok = tester.getTopLeft(find.byKey(kunci));
        await tester.tapAt(pojok + const Offset(40, 20));
        await tester.pump();
        await tester.pump(AppMotion.sorot ~/ 4);
        expect(sorot().kepekatan, tampil ? greaterThan(0) : 0);
        if (tampil) expect(sorot().titik, const Offset(40, 20));
        await tester.pump(AppMotion.sorot);
        expect(sorot().kepekatan, 0);
        expect(tester.hasRunningAnimations, isFalse);
      }

      await pasangJ98(tester, layar);
      await tekan(tampil: true);
      await kurangiTransparansiJ98(tester);
      await tekan(tampil: false);
      await pasangJ98(tester, layar, animasiMati: true);
      await tekan(tampil: false);
    });

    testWidgets('Detail sirkel: tombol kembali, simpan, dan menu = TombolKaca '
        '44 ber-tooltip; di layar lebar di atas latar sampul buram', (
      tester,
    ) async {
      // 9-J13: di HP sampulnya penuh, tanpa latar buram (diuji di 9-J13).
      await pasangJ98(
        tester,
        const Scaffold(body: Text('asal')),
        ukuran: desktop,
      );
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .pushNamed(AppRoutes.detailSirkel, arguments: 's1');
      await tester.pumpAndSettle();
      final tombol = find.byType(TombolKaca);
      expect(tombol, findsAtLeastNWidgets(2));
      for (var i = 0; i < tombol.evaluate().length; i++) {
        final satu = tombol.at(i);
        expect(
          tester.getSize(
            find.descendant(of: satu, matching: find.byType(SorotSentuh)),
          ),
          const Size.square(TombolKaca.ukuran),
        );
        expect(
          find.descendant(of: satu, matching: find.byType(Tooltip)),
          findsOneWidget,
        );
      }
      final latar = tester.widget<LatarBuram>(find.byType(LatarBuram).first);
      expect(latar.path, DummyData.cariSirkel('s1')!.cover);
      expect(find.byType(ImageFiltered), findsWidgets);

      await kurangiTransparansiJ98(tester);
      expect(find.byType(ImageFiltered), findsNothing);
      expect(find.byType(BackdropFilter), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(DetailSirkelScreen), findsNothing);
    });

    test('BentukZoom: penuh tanpa tarikan, mengecil & membulat saat ditarik, '
        'dan berawal dari kotak kartu', () {
      const layar = Size(360, 800);
      final penuh = BentukZoom.ditarik(layar, Offset.zero);
      expect(penuh.kotak, Offset.zero & layar);
      expect(penuh.sudut, 0);

      final sedikit = BentukZoom.ditarik(layar, const Offset(0, 80));
      final banyak = BentukZoom.ditarik(layar, const Offset(0, 240));
      expect(sedikit.kotak.width, lessThan(layar.width));
      expect(banyak.kotak.width, lessThan(sedikit.kotak.width));
      expect(sedikit.sudut, greaterThan(0));
      expect(
        BentukZoom.ditarik(layar, const Offset(0, 2000)).kotak.width,
        closeTo(layar.width * BentukZoom.skalaTarik, 0.001),
      );

      const kartu = BentukZoom(Rect.fromLTWH(20, 300, 320, 260), 24);
      final awal = BentukZoom.antara(kartu, penuh, 0);
      expect(awal.kotak, kartu.kotak);
      expect(awal.sudut, 24);
      expect(BentukZoom.antara(kartu, penuh, 1).kotak, penuh.kotak);
    });

    /// Kotak Detail di layar (sudah termasuk skala & geser zoom).
    Rect kotakDetailJ98(WidgetTester tester) =>
        tester.getRect(find.byType(DetailSirkelScreen));

    testWidgets('Jelajah → Detail: frame pertama seletak & selebar kartu, lalu '
        'penuh; ditutup kembali ke kartu', (tester) async {
      await pasangJ98(tester, const JelajahScreen());
      final kartu = find.byType(SirkelCard).first;
      final asal = tester.getRect(kartu);
      await tester.tap(kartu);
      // Frame pertama memasang halaman (Hero menahannya offstage satu frame),
      // frame kedua menggambarnya. Waktu belum maju sama sekali.
      await tester.pump();
      await tester.pump();
      var kotak = kotakDetailJ98(tester);
      expect(kotak.width, closeTo(asal.width, 12));
      expect(kotak.left, closeTo(asal.left, 12));
      expect(kotak.top, closeTo(asal.top, 12));

      await tester.pump(AppMotion.zoom ~/ 4);
      kotak = kotakDetailJ98(tester);
      expect(kotak.width, inExclusiveRange(asal.width, hpPortrait.width));
      await tester.pumpAndSettle();
      expect(kotakDetailJ98(tester), Offset.zero & hpPortrait);

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pump();
      await tester.pump(AppMotion.zoomTutup * 0.9);
      expect(kotakDetailJ98(tester).width, lessThan(hpPortrait.width));
      await tester.pumpAndSettle();
      expect(find.byType(DetailSirkelScreen), findsNothing);
      expect(tester.getRect(kartu), asal);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Detail ditarik ke bawah: di bawah ambang kembali penuh, '
        'melewati ambang menutup dengan getar ringan sekali', (tester) async {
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
      await pasangJ98(tester, const JelajahScreen());
      await tester.tap(find.byType(SirkelCard).first);
      await tester.pumpAndSettle();
      getar.clear();

      /// Menarik isi Detail ke bawah sebanyak [langkah] × 20 px tanpa lemparan.
      Future<TestGesture> tarik(int langkah) async {
        final jari = await tester.startGesture(const Offset(180, 330));
        await jari.moveBy(const Offset(0, 40));
        await tester.pump();
        for (var i = 0; i < langkah; i++) {
          await jari.moveBy(const Offset(0, 20));
          await tester.pump();
        }
        return jari;
      }

      var jari = await tarik(4);
      expect(kotakDetailJ98(tester).width, lessThan(hpPortrait.width));
      await jari.up();
      await tester.pumpAndSettle();
      expect(kotakDetailJ98(tester), Offset.zero & hpPortrait);
      expect(getar, isEmpty);

      jari = await tarik(12);
      expect(getar, ['HapticFeedbackType.selectionClick']);
      await jari.up();
      await tester.pumpAndSettle();
      expect(find.byType(DetailSirkelScreen), findsNothing);
      expect(find.byType(JelajahScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Detail dari zoom: geser dari tepi kiri menutup', (
      tester,
    ) async {
      await pasangJ98(tester, const JelajahScreen());
      await tester.tap(find.byType(SirkelCard).first);
      await tester.pumpAndSettle();
      await tester.dragFrom(const Offset(5, 400), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(find.byType(DetailSirkelScreen), findsNothing);
      expect(find.byType(JelajahScreen), findsOneWidget);
    });

    testWidgets('mode Kurangi: Detail dibuka dengan route biasa, langsung '
        'penuh', (tester) async {
      await pasangJ98(tester, const JelajahScreen(), animasiMati: true);
      await tester.tap(find.byType(SirkelCard).first);
      await tester.pumpAndSettle();
      final rute = ModalRoute.of(
        tester.element(find.byType(DetailSirkelScreen)),
      )!;
      expect(rute, isNot(isA<RuteZoom<dynamic>>()));
      expect(rute.settings.name, AppRoutes.detailSirkel);
      expect(kotakDetailJ98(tester), Offset.zero & hpPortrait);
    });

    testWidgets('Beranda & Simpanan: kartu sirkel membesar menjadi Detail', (
      tester,
    ) async {
      DummyData.aturSirkelDisimpan(['s1']);
      for (final layar in const <Widget>[MainShell(), SimpananScreen()]) {
        await pasangJ98(tester, layar);
        final kartu = find.byType(SirkelCard).first;
        await gulirKeTengah(tester, kartu);
        await tester.tap(kartu);
        await tester.pumpAndSettle();
        expect(
          ModalRoute.of(tester.element(find.byType(DetailSirkelScreen))),
          isA<RuteZoom<dynamic>>(),
          reason: '$layar',
        );
        expect(tester.takeException(), isNull, reason: '$layar');
      }
    });

    testWidgets('sheet Filter & menu Mode berlatar kaca lembar; Kurangi '
        'transparansi → solid', (tester) async {
      await pasangJ98(tester, const JelajahScreen());
      for (final solid in const [false, true]) {
        if (solid) await kurangiTransparansiJ98(tester);
        final blur = solid ? findsNothing : findsOneWidget;

        await tester.tap(find.byTooltip(JelajahStrings.tooltipFilter));
        await tester.pumpAndSettle();
        final sheet = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byWidgetPredicate(
            (w) => w is KacaBuram && w.varian == VarianKaca.lembar,
          ),
        );
        expect(sheet, findsOneWidget);
        expect(find.byType(PeganganSheet), findsOneWidget);
        expect(
          find.descendant(of: sheet, matching: find.byType(BackdropFilter)),
          blur,
        );
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
        await tester.pumpAndSettle();

        await ketukTerlihat(tester, chipMenuJ95(JelajahStrings.chipMode));
        final menu = find.ancestor(
          of: entriMenuJ95(JelajahStrings.modeSemua),
          matching: find.byWidgetPredicate(
            (w) => w is KacaBuram && w.varian == VarianKaca.lembar,
          ),
        );
        expect(menu, findsOneWidget);
        expect(
          find.descendant(of: menu, matching: find.byType(BackdropFilter)),
          blur,
        );
        await tester.tap(entriMenuJ95(JelajahStrings.modeSemua));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });

    test('kontras ≥ 4,5 di setiap bahan kaca di atas putih, hitam, dan sampul '
        'paling terang & gelap', () {
      const hitam = Color(0xFF000000);
      const putih = Color(0xFFFFFFFF);
      // Rata-rata sampul paling gelap & paling terang setelah diburamkan.
      const sampul = [Color(0xFFD48C7A), Color(0xFFD5F2E6)];
      const semuaLatar = [hitam, putih, ...sampul];
      for (final tema in [AppTheme.light(), AppTheme.dark()]) {
        final s = tema.colorScheme;
        final terang = s.brightness;
        void periksa(
          String nama,
          Color dasar,
          double alfa,
          Iterable<Color> latar,
          List<Color> teks, {
          double minimum = 4.5,
        }) {
          for (final l in latar) {
            final hasil = Color.alphaBlend(dasar.withValues(alpha: alfa), l);
            for (final t in teks) {
              expect(
                kontrasJ98(t, hasil),
                greaterThanOrEqualTo(minimum),
                reason: '${terang.name} · $nama · latar $l · teks $t',
              );
            }
          }
        }

        /// 9-J10: isi di belakang kaca setelah matriks warnanya.
        List<Color> bernada(NadaKaca nada, List<Color> latar) => [
          for (final l in latar) nada.terapkan(l),
        ];

        final teksBiasa = [s.onSurface, s.onSurfaceVariant];
        final teksWarna = [s.primary, s.error];
        for (final dasar in [s.surface, s.surfaceContainer]) {
          // Tipis (kapsul tab, tombol bulat): teks biasa; ikon berwarna ≥ 3.
          final belakang = bernada(
            NadaKaca.untuk(VarianKaca.tipis, terang),
            semuaLatar,
          );
          periksa('tipis', dasar, KacaBuram.alfaTipis, belakang, teksBiasa);
          periksa(
            'tipis, ikon',
            dasar,
            KacaBuram.alfaTipis,
            belakang,
            teksWarna,
            minimum: 3,
          );
          // Tebal: rail & kartu info denah.
          periksa(
            'tebal',
            dasar,
            KacaBuram.alfaTebal,
            bernada(NadaKaca.untuk(VarianKaca.tebal, terang), semuaLatar),
            [...teksBiasa, ...teksWarna],
          );
        }
        // 9-C21: pesan maskot: kedua barisnya & isi kartunya.
        periksa(
          'pesan',
          KacaBuram.warnaPesan(s),
          KacaBuram.alfaPesan(terang),
          bernada(NadaKaca.untuk(VarianKaca.tebal, terang), semuaLatar),
          [...teksBiasa, ...teksWarna],
        );
        // Lembar: sheet, dialog, menu, Drawer, kartu tur (tengahnya; tepinya
        // yang bening diuji di grup 9-J16).
        periksa(
          'lembar',
          s.surface,
          KacaBuram.alfaLembar,
          bernada(NadaKaca.untuk(VarianKaca.lembar, terang), semuaLatar),
          [...teksBiasa, ...teksWarna],
        );
        periksa(
          'latar buram',
          s.surface,
          terang == Brightness.dark
              ? LatarBuram.alfaGelap
              : LatarBuram.alfaTerang,
          bernada(LatarBuram.nada(terang), sampul),
          teksBiasa,
        );
        // Latar pekat memuat teks primary, di atas gambar apa pun.
        periksa(
          'latar pekat',
          s.surface,
          LatarBuram.alfaPekat,
          bernada(LatarBuram.nada(terang, pekat: true), semuaLatar),
          [...teksBiasa, ...teksWarna],
        );
      }
    });

    test('9-J10: kepekatan kaca ≤ 0,55 (tipis < tebal < lembar); nada pada '
        'kekuatan 0 tidak mengubah warna, dan matriksnya = rumus kontras', () {
      const alfa = [
        KacaBuram.alfaTipis,
        KacaBuram.alfaTebal,
        KacaBuram.alfaLembar,
      ];
      for (var i = 0; i < alfa.length; i++) {
        expect(alfa[i], inInclusiveRange(0.35, 0.55));
        if (i > 0) expect(alfa[i], greaterThan(alfa[i - 1]));
      }
      for (final terang in Brightness.values) {
        for (final varian in VarianKaca.values) {
          final nada = NadaKaca.untuk(varian, terang);
          final diam = nada.matriks(0);
          for (var i = 0; i < 20; i++) {
            expect(diam[i], closeTo(i % 6 == 0 ? 1 : 0, 1e-9), reason: '$i');
          }
          // Warna isi di baliknya hampir tidak dikurangi.
          expect(nada.kejenuhan, greaterThanOrEqualTo(0.9));

          const warna = Color(0xFFD48C7A);
          final m = nada.matriks();
          double kanal(int baris) =>
              (m[baris * 5] * warna.r +
                      m[baris * 5 + 1] * warna.g +
                      m[baris * 5 + 2] * warna.b +
                      m[baris * 5 + 4] / 255)
                  .clamp(0.0, 1.0);
          final hasil = nada.terapkan(warna);
          expect(hasil.r, closeTo(kanal(0), 1e-6));
          expect(hasil.g, closeTo(kanal(1), 1e-6));
          expect(hasil.b, closeTo(kanal(2), 1e-6));
        }
      }
    });

    testWidgets('9-J10: kaca memakai blur + matriks warna sesuai varian; '
        'keduanya hilang di Kurangi transparansi', (tester) async {
      const kunci = ValueKey('kaca-bernada');
      for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
        for (final varian in VarianKaca.values) {
          await pasangJ98(
            tester,
            Scaffold(
              body: Center(
                child: KacaBuram.tebal(
                  key: kunci,
                  varian: varian,
                  child: const SizedBox(width: 200, height: 64),
                ),
              ),
            ),
            mode: mode,
          );
          final alasan = '${mode.name} ${varian.name}';
          final terang = mode == ThemeMode.dark
              ? Brightness.dark
              : Brightness.light;
          expect(
            tester.widget<BackdropFilter>(find.byType(BackdropFilter)).filter,
            NadaKaca.untuk(varian, terang).saringan(KacaBuram.kekuatanBlur),
            reason: alasan,
          );
          await kurangiTransparansiJ98(tester);
          expect(find.byType(BackdropFilter), findsNothing, reason: alasan);
          expect(warnaKacaJ98(tester, find.byKey(kunci)).a, 1, reason: alasan);
        }
      }
    });

    testWidgets('9-R11: kekuatan kaca 0 → tanpa filter & tidak terlihat; naik '
        '→ blur, warna, dan tepinya ikut naik', (tester) async {
      const kunci = ValueKey('kaca-bertahap');
      final kepekatan = <double>[];
      for (final kekuatan in const [0.0, 0.25, 0.5, 1.0]) {
        await pasangJ98(
          tester,
          Scaffold(
            body: Center(
              child: KacaBuram.tebal(
                key: kunci,
                kekuatan: kekuatan,
                child: const SizedBox(width: 200, height: 64),
              ),
            ),
          ),
        );
        final filter = find.byType(BackdropFilter);
        if (kekuatan == 0) {
          expect(filter, findsNothing);
        } else {
          expect(
            tester.widget<BackdropFilter>(filter).filter,
            NadaKaca.tebalTerang.saringan(
              KacaBuram.kekuatanBlur,
              kekuatan: kekuatan,
            ),
            reason: '$kekuatan',
          );
        }
        kepekatan.add(warnaKacaJ98(tester, find.byKey(kunci)).a);
        expect(tester.getSize(find.byKey(kunci)), const Size(200, 64));
        expect(tester.takeException(), isNull);
      }
      expect(kepekatan.first, 0);
      for (var i = 1; i < kepekatan.length; i++) {
        expect(kepekatan[i], greaterThan(kepekatan[i - 1]));
      }
    });

    testWidgets('9-E10: SnackBar Urungkan sirkel hilang sendiri setelah 4 '
        'detik; pembaca layar aktif → menetap', (tester) async {
      for (final pembacaLayar in const [false, true]) {
        DummyData.aturSirkelDisimpan(['s4']);
        await tester.pumpWidget(const SizedBox.shrink());
        await pasang(
          tester,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(accessibleNavigation: pembacaLayar),
              child: const DetailSirkelScreen(sirkelId: 's4'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(SirkelStrings.hapusSimpanan));
        await tester.pumpAndSettle();
        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.text(AppStrings.urungkan), findsOneWidget);

        await tester.pump(const Duration(seconds: 2));
        expect(find.byType(SnackBar), findsOneWidget);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(
          find.byType(SnackBar),
          pembacaLayar ? findsOneWidget : findsNothing,
          reason: 'pembaca layar: $pembacaLayar',
        );
        // Tidak diurungkan: tetap terhapus dari simpanan.
        expect(DummyData.sirkelDisimpan('s4'), isFalse);
      }
      // Yang menetap masih bisa diurungkan.
      await tester.tap(find.text(AppStrings.urungkan));
      await tester.pumpAndSettle();
      expect(DummyData.sirkelDisimpan('s4'), isTrue);
    });

    testWidgets('9-E10: SnackBar Urungkan ditutup saat pindah tab atau membuka '
        'halaman lain, dan bertahan saat kembali dari Detail', (tester) async {
      DummyData.aturSirkelDisimpan(['s1', 's4']);
      await pasangJ98(tester, const MainShell());
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      Future<void> hapusS4() async {
        if (!DummyData.sirkelDisimpan('s4')) {
          toggleSimpanSirkel(shell.context, 's4');
          await tester.pumpAndSettle();
        }
        toggleSimpanSirkel(shell.context, 's4');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(SnackBar), findsOneWidget);
      }

      /// Cukup untuk animasi menutup, jauh sebelum batas 4 detiknya.
      Future<void> tungguTutup() async {
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 250));
        }
      }

      await hapusS4();
      shell.pindahTab(MainShell.tabProfil);
      await tungguTutup();
      expect(find.byType(SnackBar), findsNothing);
      await tester.pumpAndSettle();

      await hapusS4();
      final navigator = tester.state<NavigatorState>(find.byType(Navigator))
        ..push(
          MaterialPageRoute<void>(
            builder: (_) => const DetailSirkelScreen(sirkelId: 's4'),
          ),
        );
      await tungguTutup();
      expect(find.byType(SnackBar), findsNothing);
      await tester.pumpAndSettle();

      // Dihapus dari Detail lalu kembali: Urungkan masih tersedia.
      DummyData.aturSirkelDisimpan(['s1', 's4']);
      toggleSimpanSirkel(tester.element(find.byType(DetailSirkelScreen)), 's4');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      navigator.pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(DetailSirkelScreen), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
      await tester.tap(find.text(AppStrings.urungkan));
      await tester.pumpAndSettle();
      expect(DummyData.idSirkelDisimpan, ['s1', 's4']);
    });

    testWidgets('render Kurangi transparansi: Jelajah, Detail, dan Denah '
        '(4 ukuran × 2 tema)', (tester) async {
      for (final (label, layar) in <(String, Widget)>[
        ('Jelajah', const JelajahScreen()),
        ('Detail', const DetailSirkelScreen(sirkelId: 's1')),
        (
          'Denah',
          DenahScreen(
            argumen: DenahArgumen(
              lokasi: DummyData.cariSirkel('s2')!.lokasi,
              sirkelId: 's2',
            ),
          ),
        ),
      ]) {
        await ujiRender(
          tester,
          () => layar,
          label: 'Kurangi transparansi · $label',
          siapkan: (tester) async {
            await kurangiTransparansiJ98(tester);
            expect(find.byType(BackdropFilter), findsNothing);
            expect(find.byType(ImageFiltered), findsNothing);
          },
        );
      }
    });
  });

  group('Iterasi 9 (9-J9): pegas membal, reaksi gulir, gerak diam, tombol '
      'proses, FAB zoom', () {
    KetukMengecilState ketukKe(WidgetTester tester, Finder f) =>
        tester.state<KetukMengecilState>(f);

    test('AppMotion.membal: puncak tepat di rentang tiap jenis elemen, satu '
        'lonjakan, diam di 1 dalam ≤ 600 ms', () {
      expect(UkuranKetuk.kartu.puncak, inInclusiveRange(1.01, 1.02));
      expect(UkuranKetuk.tombol.puncak, inInclusiveRange(1.03, 1.05));
      expect(UkuranKetuk.ikon.puncak, inInclusiveRange(1.03, 1.05));
      expect(AppMotion.puncakPil, inInclusiveRange(1.06, 1.08));
      for (final u in UkuranKetuk.values) {
        // Dari tekanan penuh, dari ketukan yang sangat cepat, dan dari 1.
        for (final awal in [u.tekan, 0.99, 1.0]) {
          final pegas = AppMotion.membal(awal: awal, puncak: u.puncak);
          var puncak = awal;
          var lembahSetelahnya = double.infinity;
          var ms = 0;
          while (!pegas.isDone(ms / 1000) && ms < 2000) {
            final x = pegas.x(ms / 1000);
            if (x > puncak) {
              puncak = x;
              lembahSetelahnya = x;
            } else if (x < lembahSetelahnya) {
              lembahSetelahnya = x;
            }
            ms++;
          }
          final alasan = '${u.name} dari $awal';
          expect(puncak, closeTo(u.puncak, 0.002), reason: alasan);
          expect(ms, lessThanOrEqualTo(600), reason: alasan);
          // Ayunan baliknya tidak terlihat: hanya satu lonjakan.
          expect(
            1 - lembahSetelahnya,
            lessThan((u.puncak - 1) * 0.2),
            reason: alasan,
          );
          expect(pegas.x(2), 1, reason: alasan);
        }
      }
    });

    test('KurvaMembal: melewati tujuan sebesar lonjakannya lalu tepat 1', () {
      for (final lonjakan in const [0.07, 0.18, 0.3]) {
        final kurva = KurvaMembal(lonjakan);
        var puncak = 0.0;
        for (var i = 0; i <= 1000; i++) {
          final x = kurva.transform(i / 1000);
          if (x > puncak) puncak = x;
        }
        expect(puncak, closeTo(1 + lonjakan, 0.005));
        expect(kurva.transform(0), 0);
        expect(kurva.transform(1), 1);
      }
    });

    testWidgets('KetukMengecil: ketukan sangat cepat tetap memantul; menggulir '
        'mengembalikannya tanpa pantulan', (tester) async {
      await pasang(
        tester,
        Scaffold(
          body: ListView(
            children: [
              for (var i = 0; i < 20; i++)
                KetukMengecil(
                  child: SizedBox(
                    height: 100,
                    width: double.infinity,
                    child: Center(child: Text('kartu $i')),
                  ),
                ),
            ],
          ),
        ),
      );
      final kartu = ketukKe(tester, find.byType(KetukMengecil).at(2));

      await tester.tap(find.text('kartu 2'));
      await tester.pump();
      var puncak = 0.0;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        if (kartu.skala > puncak) puncak = kartu.skala;
      }
      expect(puncak, greaterThan(1.008));
      expect(puncak, lessThanOrEqualTo(AppMotion.puncakKartu + 0.002));
      await tester.pumpAndSettle();
      expect(kartu.skala, 1);

      final jari = await tester.startGesture(
        tester.getCenter(find.text('kartu 2')),
      );
      await tester.pump();
      await tester.pump(AppMotion.tekan);
      expect(kartu.skala, AppMotion.skalaTekan);
      await jari.moveBy(const Offset(0, -30));
      await tester.pump();
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(kartu.skala, lessThanOrEqualTo(1));
      }
      // Kembali penuh walau jari masih menahan.
      expect(kartu.skala, 1);
      await jari.up();
      await tester.pumpAndSettle();
      expect(kartu.skala, 1);
    });

    testWidgets('KetukMengecil: tombol nonaktif & mode Kurangi diam; tombol di '
        'dalam kartu bergerak sendiri', (tester) async {
      Future<void> tekan(Finder f, void Function() periksa) async {
        final jari = await tester.startGesture(tester.getCenter(f));
        await tester.pump();
        await tester.pump(AppMotion.tekan);
        periksa();
        await jari.up();
        await tester.pumpAndSettle();
      }

      for (final mati in const [false, true]) {
        await pasang(
          tester,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: mati),
              child: Scaffold(
                body: Column(
                  children: [
                    const KetukMengecil(
                      child: FilledButton(
                        onPressed: null,
                        child: Text('nonaktif'),
                      ),
                    ),
                    KetukMengecil(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: KetukMengecil(
                            child: IconButton(
                              onPressed: () {},
                              icon: const Icon(Icons.add),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final ketuk = find.byType(KetukMengecil);
        await tekan(
          find.text('nonaktif'),
          () => expect(ketukKe(tester, ketuk.at(0)).skala, 1),
        );
        await tekan(find.byIcon(Icons.add), () {
          expect(ketukKe(tester, ketuk.at(1)).skala, 1);
          expect(
            ketukKe(tester, ketuk.at(2)).skala,
            mati ? 1 : AppMotion.skalaTekanIkon,
          );
        });
      }
    });

    testWidgets(
      'ReaksiGulir: kartu di tepi mengecil tanpa memudar, di tengah tepat '
      '1; kartu pertama di puncak & terakhir di ujung penuh',
      (tester) async {
        Future<void> pasangDaftar({required bool mati}) => pasang(
          tester,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: mati),
              child: Scaffold(
                body: ListView(
                  children: [
                    for (var i = 0; i < 12; i++)
                      ReaksiGulir(
                        child: SizedBox(height: 200, child: Text('kartu $i')),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
        RenderReaksiGulir kartu(int i) {
          RenderObject? objek = tester.renderObject(find.text('kartu $i'));
          while (objek is! RenderReaksiGulir) {
            objek = objek!.parent;
          }
          return objek;
        }

        ScrollPosition posisi() =>
            tester.state<ScrollableState>(find.byType(Scrollable)).position;

        await pasangDaftar(mati: false);
        expect(kartu(0).skala, 1);

        // Kartu 0 tinggal 40 px di layar = setengah zona 80 px.
        posisi().jumpTo(160);
        await tester.pump();
        expect(kartu(0).kehadiran, closeTo(0.5, 0.001));
        expect(kartu(0).skala, closeTo(0.97, 0.001));
        // 9-E16: hanya transform, tanpa lapisan opasitas.
        final lapisan = kartu(0).child!.debugLayer!.parent;
        expect(lapisan, isA<TransformLayer>());
        expect(lapisan!.parent, isNot(isA<OpacityLayer>()));
        expect(kartu(2).skala, 1);
        // Kotak yang diukur (tur, semantics) tetap ukuran sebenarnya.
        expect(kartu(0).size.height, 200);

        posisi().jumpTo(posisi().maxScrollExtent);
        await tester.pump();
        expect(kartu(11).skala, 1);

        await pasangDaftar(mati: true);
        await tester.pump();
        posisi().jumpTo(160);
        await tester.pump();
        expect(kartu(0).skala, 1);
      },
    );

    /// Halaman berisi satu GerakDiam di atas isi yang bisa digulir.
    Widget halamanDiam({bool kurangi = false, bool pembacaLayar = false}) =>
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: kurangi,
              accessibleNavigation: pembacaLayar,
            ),
            child: const Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    GerakDiam(
                      ragam: RagamDiam.apung,
                      child: SizedBox.square(dimension: 100),
                    ),
                    // Selebar layar: tanpa lebar, area gulirnya menyusut
                    // selebar kotak 100 px dan seretan jatuh di luarnya.
                    SizedBox(width: double.infinity, height: 2000),
                  ],
                ),
              ),
            ),
          ),
        );

    testWidgets('GerakDiam: bawaannya mati (pumpAndSettle aman); mode Kurangi, '
        'pembaca layar, dan tab tersembunyi tidak menjalankannya', (
      tester,
    ) async {
      GerakDiamState gerak() => tester.state<GerakDiamState>(
        find.byType(GerakDiam, skipOffstage: false),
      );
      expect(GerakDiam.diizinkan, isFalse);
      await pasang(tester, halamanDiam());
      await tester.pumpAndSettle();
      expect(gerak().berjalan, isFalse);

      nyalakanGerakDiam();
      for (final layar in [
        halamanDiam(kurangi: true),
        halamanDiam(pembacaLayar: true),
        const Scaffold(
          body: IndexedStack(
            index: 1,
            children: [
              GerakDiam(ragam: RagamDiam.napas, child: SizedBox.square()),
              SizedBox.shrink(),
            ],
          ),
        ),
      ]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pasang(tester, layar);
        await tester.pump();
        expect(gerak().berjalan, isFalse);
        expect(tester.hasRunningAnimations, isFalse);
      }
    });

    testWidgets('GerakDiam: berjalan saat layar diam; berhenti saat digulir, '
        'aplikasi di belakang, halaman tertutup, dan 20 detik tanpa sentuhan', (
      tester,
    ) async {
      nyalakanGerakDiam();
      await pasang(tester, halamanDiam());
      await tester.pump();
      final gerak = tester.state<GerakDiamState>(find.byType(GerakDiam));
      expect(gerak.berjalan, isTrue);

      final jari = await tester.startGesture(const Offset(180, 500));
      await jari.moveBy(const Offset(0, -40));
      await jari.moveBy(const Offset(0, -40));
      await tester.pump();
      expect(
        tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels,
        greaterThan(0),
        reason: 'halaman benar-benar tergulir',
      );
      expect(gerak.berjalan, isFalse);
      await jari.up();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(gerak.berjalan, isTrue);

      Future<void> keadaanAplikasi(AppLifecycleState keadaan) =>
          tester.binding.defaultBinaryMessenger.handlePlatformMessage(
            SystemChannels.lifecycle.name,
            const StringCodec().encodeMessage('$keadaan'),
            (_) {},
          );
      await keadaanAplikasi(AppLifecycleState.inactive);
      await tester.pump();
      expect(gerak.berjalan, isFalse);
      await keadaanAplikasi(AppLifecycleState.resumed);
      await tester.pump();
      expect(gerak.berjalan, isTrue);

      final navigator = tester.state<NavigatorState>(find.byType(Navigator))
        ..push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('di atas')),
          ),
        );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(gerak.berjalan, isFalse);
      navigator.pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(gerak.berjalan, isTrue);

      await tester.pump(AppMotion.batasDiam);
      expect(gerak.berjalan, isFalse);
      await tester.tapAt(const Offset(180, 500));
      await tester.pump();
      expect(gerak.berjalan, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    test('GerakDiam.bentuk: di awal & akhir putaran tepat di posisi diam, dan '
        'tidak melewati batasnya', () {
      for (final ragam in RagamDiam.values) {
        final (diam, skalaDiam) = GerakDiamState.bentuk(ragam, 0);
        final (akhir, skalaAkhir) = GerakDiamState.bentuk(ragam, 1);
        expect(diam.distance, closeTo(0, 1e-9));
        expect(akhir.distance, closeTo(0, 1e-9));
        expect(skalaAkhir, closeTo(skalaDiam, 1e-9));
        for (var i = 0; i <= 100; i++) {
          final (geser, skala) = GerakDiamState.bentuk(ragam, i / 100);
          switch (ragam) {
            case RagamDiam.apung:
              expect(geser.dy, inInclusiveRange(-GerakDiam.tinggiApung, 0));
            case RagamDiam.napas:
              expect(skala, inInclusiveRange(1, GerakDiam.skalaNapas + 1e-9));
            case RagamDiam.jamPasir || RagamDiam.mendengkur:
              // Digambar IkonJamPasir & MaskotSirkel sendiri; tidak digeser &
              // diperbesar.
              expect(geser, Offset.zero);
              expect(skala, 1);
            case RagamDiam.hanyut:
              expect(geser.dx.abs(), lessThanOrEqualTo(GerakDiam.jarakHanyut));
              expect(skala, greaterThanOrEqualTo(GerakDiam.skalaHanyut));
          }
        }
      }
    });

    testWidgets('TombolProses: penuh → lingkaran berindikator → gagal melebar '
        'lagi; berhasil → centang; tidak bisa ditekan dua kali', (
      tester,
    ) async {
      final kunci = GlobalKey<TombolProsesState>();
      var ditekan = 0;
      var memproses = false;
      late StateSetter ubah;
      await pasang(
        tester,
        Scaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              child: StatefulBuilder(
                builder: (context, setState) {
                  ubah = setState;
                  return TombolProses(
                    key: kunci,
                    label: 'Kirim',
                    memproses: memproses,
                    onPressed: () => setState(() {
                      ditekan++;
                      memproses = true;
                    }),
                  );
                },
              ),
            ),
          ),
        ),
      );
      final tombol = find.byType(FilledButton);
      final ukuran = tester.getSize(tombol);
      double lebar() {
        final bentuk =
            tester
                    .widget<FilledButton>(tombol)
                    .style!
                    .shape!
                    .resolve(const <WidgetState>{})!
                as BentukProses;
        return bentuk.kotak(Offset.zero & ukuran).width;
      }

      Finder keadaan(String label) => find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == label,
      );
      expect(lebar(), ukuran.width);

      await tester.tap(tombol);
      await tester.pump();
      await tester.pump(AppMotion.lamaMembal);
      expect(lebar(), closeTo(ukuran.height, 2));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(keadaan(AppStrings.tombolMemproses('Kirim')), findsOneWidget);
      // Tempatnya di layout tidak berubah, dan ketukan kedua diabaikan.
      expect(tester.getSize(tombol), ukuran);
      await tester.tap(tombol, warnIfMissed: false);
      await tester.pump();
      expect(ditekan, 1);

      // Gagal: melebar lagi, tanpa centang.
      ubah(() => memproses = false);
      await tester.pumpAndSettle();
      expect(lebar(), ukuran.width);
      expect(find.byType(CentangTergambar), findsNothing);

      // Berhasil: centang tergambar, lalu penunggunya dilanjutkan.
      var selesai = false;
      kunci.currentState!.sukses().then((_) => selesai = true);
      await tester.pump();
      expect(find.byType(CentangTergambar), findsOneWidget);
      expect(keadaan(AppStrings.tombolBerhasil('Kirim')), findsOneWidget);
      expect(selesai, isFalse);
      await tester.pumpAndSettle();
      expect(selesai, isTrue);
      expect(ditekan, 1);
    });

    testWidgets('FAB Buat sirkel membesar menjadi halaman (RuteZoom) dan '
        'mengecil kembali; mode Kurangi → route biasa', (tester) async {
      for (final mati in const [false, true]) {
        DummyData.resetUntukTes();
        DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
        await tester.pumpWidget(const SizedBox.shrink());
        aturLayarUji(tester, hpPortrait);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: mati),
                child: child!,
              ),
              home: const JelajahScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        final halaman = find.byType(BuatSirkelScreen);
        expect(halaman, findsOneWidget);
        expect(
          ModalRoute.of(tester.element(halaman)),
          mati ? isNot(isA<RuteZoom<dynamic>>()) : isA<RuteZoom<dynamic>>(),
        );
        expect(tester.getRect(halaman), Offset.zero & hpPortrait);
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
        await tester.pumpAndSettle();
        expect(halaman, findsNothing);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('penjaga: semua tombol aktif di Jelajah, Detail sirkel, dan '
        'sheet Filter membal', (tester) async {
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await pasang(tester, const JelajahScreen());
      await tester.pumpAndSettle();
      periksaTombolMembal('Jelajah');
      showFilterSheet(
        tester.element(find.byType(JelajahScreen)),
        awal: const FilterSirkel(),
        sumber: DummyData.sirkelMendatang(),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      periksaTombolMembal('Filter');

      DummyData.resetUntukTes();
      for (final id in const ['s1', 's4']) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pasang(tester, DetailSirkelScreen(sirkelId: id));
        await tester.pumpAndSettle();
        periksaTombolMembal('Detail $id');
      }
    });
  });

  group('Iterasi 9 (9-J12): menu membulat & seragam', () {
    Future<void> pasangJ12(
      WidgetTester tester,
      Widget layar,
      ThemeMode mode,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: mode,
            home: layar,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// Bentuk, latar, dan garis tepi panel dropdown yang sedang terbuka.
    void periksaPanelJ12(WidgetTester tester, String alasan) {
      final butir = find.byType(MenuItemButton).last;
      final panel = tester.widget<Material>(
        find.ancestor(of: butir, matching: find.byType(Material)).first,
      );
      final scheme = Theme.of(tester.element(butir)).colorScheme;
      expect(panel.elevation, 0, reason: alasan);
      expect(panel.color, scheme.surfaceContainerHigh, reason: alasan);
      expect(
        panel.shape,
        AppTheme.bentukMenu.copyWith(
          side: BorderSide(color: scheme.outlineVariant),
        ),
        reason: alasan,
      );
      expect(panel.clipBehavior, isNot(Clip.none), reason: alasan);
    }

    test('tema: satu bentuk menu (radius 24, tanpa bayangan) untuk popup, '
        'menu, dan dropdown, terang & gelap', () {
      expect(
        AppTheme.bentukMenu.borderRadius,
        const BorderRadius.all(Radius.circular(24)),
      );
      for (final tema in [AppTheme.light(), AppTheme.dark()]) {
        final garis = BorderSide(color: tema.colorScheme.outlineVariant);
        final latar = tema.colorScheme.surfaceContainerHigh;
        final popup = tema.popupMenuTheme;
        expect(popup.elevation, 0);
        expect(popup.color, latar);
        expect(popup.shape, AppTheme.bentukMenu.copyWith(side: garis));
        expect(popup.menuPadding, AppTheme.jarakMenu);
        for (final gaya in [
          tema.menuTheme.style!,
          tema.dropdownMenuTheme.menuStyle!,
        ]) {
          expect(gaya.elevation!.resolve({}), 0);
          expect(gaya.backgroundColor!.resolve({}), latar);
          expect(gaya.shape!.resolve({}), AppTheme.bentukMenu);
          expect(gaya.side!.resolve({}), garis);
          expect(gaya.padding!.resolve({}), AppTheme.jarakMenu);
        }
      }
    });

    testWidgets('menu titik tiga Detail sirkel & menu Jelajah: kaca yang sama '
        'bersudut 24, setiap baris ≥ 48', (tester) async {
      for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
        for (final (layar, buka, baris) in [
          (
            const DetailSirkelScreen(sirkelId: 's4'),
            find.byTooltip(SirkelStrings.lainnya),
            find.byType(PopupMenuItem<void>),
          ),
          (
            const Scaffold(body: JelajahScreen()),
            find.byType(MenuPilihan).first,
            find.byType(RadioMenuButton<int>),
          ),
        ]) {
          final alasan = '$layar, ${mode.name}';
          await pasangJ12(tester, layar, mode);
          await tester.tap(buka);
          await tester.pumpAndSettle();
          final panel = find.byType(PanelMenuKaca);
          expect(panel, findsOneWidget, reason: alasan);
          final kaca = tester.widget<KacaBuram>(
            find.descendant(of: panel, matching: find.byType(KacaBuram)),
          );
          expect(kaca.bentuk, AppTheme.bentukMenu, reason: alasan);
          expect(kaca.varian, VarianKaca.lembar, reason: alasan);
          expect(kaca.kekuatan, 1, reason: alasan);
          // Material di sekeliling kacanya tidak berbayangan.
          final induk = tester.widget<Material>(
            find.ancestor(of: panel, matching: find.byType(Material)).first,
          );
          expect(induk.elevation, 0, reason: alasan);
          expect(baris, findsWidgets, reason: alasan);
          for (final e in baris.evaluate()) {
            expect(e.size!.height, greaterThanOrEqualTo(48), reason: alasan);
          }
          expect(tester.takeException(), isNull, reason: alasan);
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('dropdown Ruang materi & Buat sirkel: panel bersudut 24 tanpa '
        'bayangan, berjarak 4 dari kolomnya', (tester) async {
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
        for (final layar in const <Widget>[
          Scaffold(body: RuangMateriScreen()),
          BuatSirkelScreen(),
        ]) {
          final alasan = '$layar, ${mode.name}';
          await pasangJ12(tester, layar, mode);
          // Ruang materi: dropdown-nya sudah terlihat di puncak halaman.
          final dropdown = find.byType(DropdownMenu<String>).first;
          expect(
            tester.widget<DropdownMenu<String>>(dropdown).alignmentOffset,
            const Offset(0, AppSizes.xs),
            reason: alasan,
          );
          if (layar is BuatSirkelScreen) {
            await tester.ensureVisible(dropdown);
            await tester.pumpAndSettle();
          }
          await tester.tap(
            find
                .descendant(of: dropdown, matching: find.byType(TextField))
                .first,
          );
          await tester.pumpAndSettle();
          periksaPanelJ12(tester, alasan);
          expect(tester.takeException(), isNull, reason: alasan);
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('Iterasi 9 (9-J11): kaca cair', () {
    test('bawaan: diizinkan, tanpa pewarnaan periksa; shadernya terdaftar di '
        'pubspec', () {
      expect(KacaCair.diizinkan, isTrue);
      expect(KacaCair.periksa, isFalse);
      expect(File(KacaCair.aset).existsSync(), isTrue);
      expect(
        File('pubspec.yaml').readAsStringSync(),
        contains('- ${KacaCair.aset}'),
      );
    });

    test('shader: uniform pertama vec2 & sampler (diisi mesin), dan penjaga '
        'arah y OpenGL ES', () {
      final kode = File(KacaCair.aset).readAsStringSync();
      final uniform = RegExp(
        r'^uniform (\w+) (\w+);',
        multiLine: true,
      ).allMatches(kode).map((m) => m[1]).toList();
      // 9-J13: ukuran tekstur, kotak, layar, sudut, lima kelompok nilai
      // (optik, nada, warna & arah cahaya, kilau); 9-J16: nada tengah, lapisan
      // permukaan besar, peralihannya, ujung yang terlihat; lalu kekuatan,
      // periksa, pisah warna (9-J21), gambar.
      expect(uniform, [
        'vec2',
        'vec4',
        'vec2',
        'vec4',
        'vec4',
        'vec4',
        'vec4',
        'vec4',
        'vec4',
        'vec4',
        'vec4',
        'vec2',
        'vec2',
        'float',
        'float',
        'float',
        'sampler2D',
      ]);
      expect(
        kode,
        contains(
          '#if defined(IMPELLER_TARGET_OPENGLES) && '
          '!defined(IMPELLER_OPENGLES_UNFLIPPED_DEPRECATED)',
        ),
      );
    });

    testWidgets('tidak didukung atau belum siap → cadangan tanpa galat; di '
        'Jelajah dipakai kapsul tab, info singkat, dan FAB', (tester) async {
      // Mesin gambar test (Skia) tidak mendukung filter shader.
      if (!ui.ImageFilter.isShaderFilterSupported) {
        await tester.runAsync(KacaCair.muat);
        expect(KacaCair.siap.value, isFalse);
      }
      expect(KacaCair.aktif, isFalse);

      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await pasang(tester, const MainShell(initialIndex: MainShell.tabJelajah));
      await tester.pumpAndSettle();
      final cair = find.byWidgetPredicate((w) => w is KacaBuram && w.cair);
      expect(cair, findsNWidgets(3));
      for (final isi in [
        find.byType(NavigationBar),
        find.byKey(KapsulInfo.kunciKaca),
        find.byType(FloatingActionButton),
      ]) {
        final kaca = isi.evaluate().single.widget is KacaBuram
            ? isi
            : find.ancestor(of: isi, matching: cair);
        expect(kaca, findsOneWidget);
        expect(tester.widget<KacaBuram>(kaca).cair, isTrue);
        expect(
          find.descendant(of: kaca, matching: find.byType(BackdropFilter)),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);

      // Drawer mematikan pembelokannya, dan menyala lagi setelah ditutup.
      final rangka = tester.state<ScaffoldState>(find.byType(Scaffold).first)
        ..openDrawer();
      await tester.pumpAndSettle();
      expect(KacaCair.terhalang.value, isTrue);
      rangka.closeDrawer();
      await tester.pumpAndSettle();
      expect(KacaCair.terhalang.value, isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });

  group('Iterasi 9 (9-J13): kaca cair pekat & sampul penuh', () {
    const hitam = Color(0xFF000000);
    const putih = Color(0xFFFFFFFF);

    /// Warna rata-rata keenam sampul (assets/covers), urut AppAssets.covers.
    const sampulJ13 = [
      Color(0xFFD1D5F8),
      Color(0xFFC5E7D8),
      Color(0xFFF6D89C),
      Color(0xFFF7C6BB),
      Color(0xFFF3D1E9),
      Color(0xFFD7D7EA),
    ];

    double kontrasJ13(Color a, Color b) {
      final x = a.computeLuminance() + 0.05;
      final y = b.computeLuminance() + 0.05;
      return x > y ? x / y : y / x;
    }

    /// Warna [latar] yang terlihat di balik kaca bernada [nada].
    Color dibalikJ13(Color latar, NadaKaca nada, Color dasar, double alfa) =>
        Color.alphaBlend(dasar.withValues(alpha: alfa), nada.terapkan(latar));

    test('onSurface ≥ 4,5:1 di atas kaca cair: putih, hitam, warna murni, dan '
        'keenam sampul, terang & gelap', () {
      expect(sampulJ13, hasLength(AppAssets.covers.length));
      // 9.16c: warna murni; di tema gelap yang paling menyilaukan hijau.
      const murni = [
        Color(0xFFFF0000),
        Color(0xFF00FF00),
        Color(0xFF0000FF),
        Color(0xFFFFFF00),
        Color(0xFF00FFFF),
        Color(0xFFFF00FF),
      ];
      for (final tema in [AppTheme.light(), AppTheme.dark()]) {
        final s = tema.colorScheme;
        for (final dasar in [s.surface, s.surfaceContainer]) {
          for (final latar in [hitam, putih, ...murni, ...sampulJ13]) {
            final hasil = dibalikJ13(
              latar,
              NadaKaca.untukCair(s.brightness),
              dasar,
              KacaBuram.alfaCair,
            );
            expect(
              kontrasJ13(s.onSurface, hasil),
              greaterThanOrEqualTo(4.5),
              reason: '${s.brightness.name} · latar $latar',
            );
          }
        }
      }
    });

    test('kaca cair menyisakan jauh lebih banyak kontras daripada kaca biasa '
        'paling bening', () {
      for (final tema in [AppTheme.light(), AppTheme.dark()]) {
        final s = tema.colorScheme;
        double sisa(NadaKaca nada, double alfa) =>
            dibalikJ13(putih, nada, s.surface, alfa).r -
            dibalikJ13(hitam, nada, s.surface, alfa).r;
        expect(
          sisa(NadaKaca.untukCair(s.brightness), KacaBuram.alfaCair),
          // 9.16c: tema gelap 1,25 → 1,2, karena rentangnya diturunkan demi
          // label tab yang ≥ 4,5:1.
          greaterThan(
            (s.brightness == Brightness.dark ? 1.2 : 1.25) *
                sisa(
                  NadaKaca.untuk(VarianKaca.tipis, s.brightness),
                  KacaBuram.alfaTipis,
                ),
          ),
          reason: s.brightness.name,
        );
      }
    });

    test('optik: tepi 30 & geseran 46 di kaca besar; di kaca kecil keduanya '
        'mengecil bersama dan tepinya tidak sampai ke tengah', () {
      // 9-J15: lebih cair (tepi 26 → 30, geseran 34 → 46).
      expect(KacaCair.lebarTepi, 30);
      expect(KacaCair.geseranTerjauh, 46);
      final besar = KacaCair.optik(const Size(328, 80));
      expect(besar.tepi, KacaCair.lebarTepi);
      expect(besar.geser, KacaCair.geseranTerjauh);
      // Kapsul setinggi 64: dibatasi porsiTepi (0,9 × 32).
      final kapsul = KacaCair.optik(const Size(328, 64));
      expect(kapsul.tepi, closeTo(28.8, 1e-9));
      expect(kapsul.geser, closeTo(44.16, 1e-9));
      final tombol = KacaCair.optik(const Size.square(TombolKaca.ukuran));
      expect(tombol.tepi, lessThan(TombolKaca.ukuran / 2));
      expect(
        tombol.geser / tombol.tepi,
        closeTo(kapsul.geser / kapsul.tepi, 1e-9),
      );
    });

    test(
      'cahaya tepi (9-J18): satu garis yang paling terang di kiri atas dan '
      'tidak pernah hilang; kilaunya hanya di sisi yang menghadap cahaya',
      () {
        const kiriAtas = Offset(-0.7071, -0.7071);
        const kananBawah = Offset(0.7071, 0.7071);
        const kananAtas = Offset(0.7071, -0.7071);
        expect(CahayaKaca.garis(kiriAtas), greaterThan(0.95));
        expect(CahayaKaca.garis(kananBawah), closeTo(0.48, 0.01));
        expect(
          CahayaKaca.garis(kananAtas),
          inExclusiveRange(CahayaKaca.dasar, CahayaKaca.garis(kananBawah)),
        );
        expect(
          PelukisTepiCahaya.garisPada(putih, kananBawah).a,
          closeTo(CahayaKaca.garis(kananBawah), 1e-6),
        );

        expect(CahayaKaca.kilau(kiriAtas, 0), greaterThan(0.95));
        expect(
          CahayaKaca.kilau(kiriAtas, CahayaKaca.lebarKilau),
          closeTo(math.exp(-1), 0.02),
        );
        for (final bawah in const [kananBawah, Offset(0, 1), Offset(1, 0)]) {
          expect(CahayaKaca.kilau(bawah, 0), 0);
        }
      },
    );

    testWidgets('paling banyak enam kaca ber-shader sekaligus; yang ketujuh '
        'mendapat jatah setelah ada yang pergi', (tester) async {
      final pemakai = [
        for (var i = 0; i <= KacaCair.maksBersamaan; i++) Object(),
      ];
      expect(KacaCair.maksBersamaan, 6);
      pemakai.forEach(KacaCair.minta);
      for (final (i, p) in pemakai.indexed) {
        expect(KacaCair.punyaJatah(p), i < KacaCair.maksBersamaan);
      }
      final sebelum = KacaCair.perubahanJatah.value;
      KacaCair.lepas(pemakai.first);
      tester.binding.scheduleFrame();
      await tester.pump();
      expect(KacaCair.perubahanJatah.value, sebelum + 1);
      expect(KacaCair.punyaJatah(pemakai.first), isFalse);
      expect(KacaCair.punyaJatah(pemakai.last), isTrue);
      pemakai.forEach(KacaCair.lepas);
    });

    testWidgets('cadangan tanpa shader: nada & buram kaca cair, bertepi '
        'cahaya, berbayangan satu lapis; Kurangi transparansi → solid tanpa '
        'bayangan', (tester) async {
      const kunci = ValueKey('kaca-cair');
      await pasang(
        tester,
        const Scaffold(
          body: Center(
            child: KacaBuram.tebal(
              key: kunci,
              cair: true,
              child: SizedBox(width: 200, height: 64),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      List<PelukisBayanganKaca> bayangan() => tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.byKey(kunci),
              matching: find.byType(CustomPaint),
            ),
          )
          .map((c) => c.painter)
          .whereType<PelukisBayanganKaca>()
          .toList();
      expect(
        tester.widget<BackdropFilter>(find.byType(BackdropFilter)).filter,
        NadaKaca.cairTerang.saringan(KacaCair.sigmaCadangan),
      );
      expect(tester.widget<TepiCahaya>(find.byType(TepiCahaya)).kilau, isTrue);
      expect(
        bayangan().single.warna.a,
        closeTo(RagamBayangan.cair.alfaTerang, 0.01),
      );
      expect(tester.getSize(find.byKey(kunci)), const Size(200, 64));
      expect(tester.takeException(), isNull);

      tester
          .element(find.byType(Navigator).first)
          .read<PengaturanProvider>()
          .aturKurangiTransparansi(true);
      await tester.pumpAndSettle();
      expect(find.byType(BackdropFilter), findsNothing);
      expect(bayangan(), isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Detail sirkel: di HP sampul penuh dari tepi ke tepi sampai ke '
        'balik status bar; ≥ 600 px kartu di atas LatarHalaman', (
      tester,
    ) async {
      final header = find.byType(SliverAppBar);
      final sampul = find.descendant(
        of: header,
        matching: find.byType(CoverImage),
      );
      final buram = find.descendant(
        of: header,
        matching: find.byType(LatarBuram),
      );
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
      await tester.pumpAndSettle();
      final penuh = tester.getRect(sampul);
      expect(penuh.topLeft, Offset.zero);
      expect(penuh.width, hpPortrait.width);
      expect(tester.widget<CoverImage>(sampul).radius, 0);
      expect(buram, findsNothing);
      expect(
        tester
            .widget<SliverAppBar>(header)
            .systemOverlayStyle
            ?.statusBarIconBrightness,
        Brightness.dark,
      );
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await pasang(
        tester,
        const DetailSirkelScreen(sirkelId: 's1'),
        ukuran: const Size(600, 960),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<CoverImage>(sampul).radius, AppSizes.radiusM);
      expect(tester.getRect(sampul).left, greaterThan(0));
      // 9-E15: tidak menumpuk latar buram kedua di atas LatarHalaman.
      expect(buram, findsNothing);
      expect(tester.widget<SliverAppBar>(header).systemOverlayStyle, isNull);
    });

    testWidgets('teks & ikon di atas kaca cair onSurface: FAB, kapsul tab, '
        'menu titik tiga', (tester) async {
      for (final tema in [AppTheme.light(), AppTheme.dark()]) {
        expect(
          tema.navigationBarTheme.iconTheme!.resolve({})!.color,
          tema.colorScheme.onSurface,
        );
      }
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await pasang(tester, const JelajahScreen());
      await tester.pumpAndSettle();
      final fab = find.byType(FloatingActionButton);
      final skema = Theme.of(tester.element(fab)).colorScheme;
      expect(
        tester.widget<FloatingActionButton>(fab).foregroundColor,
        skema.onSurface,
      );
      final kacaFab = tester.widget<KacaBuram>(
        find.ancestor(of: fab, matching: find.byType(KacaBuram)).first,
      );
      expect(kacaFab.cair, isTrue);
      expect(kacaFab.alfa, isNull, reason: 'tanpa tint primary');

      DummyData.resetUntukTes();
      await tester.pumpWidget(const SizedBox.shrink());
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's4'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(SirkelStrings.lainnya));
      await tester.pumpAndSettle();
      final kacaMenu = tester.widget<KacaBuram>(
        find.descendant(
          of: find.byType(PanelMenuKaca),
          matching: find.byType(KacaBuram),
        ),
      );
      expect(kacaMenu.cair, isTrue);
      expect(kacaMenu.bayangan, isFalse);
      final gayaBaris = ListTileTheme.of(
        tester.element(find.text(SirkelStrings.laporkan)),
      );
      expect(gayaBaris.textColor, skema.onSurface);
      expect(gayaBaris.iconColor, skema.onSurface);
      expect(tester.takeException(), isNull);
    });
  });

  /// Warna paling gelap & paling terang setiap sampul (urut nama berkas) dan
  /// ketiga ilustrasi onboarding setelah diburamkan LatarHalaman, diukur dari
  /// asetnya di enam ukuran layar (320×690 sampai 1280×800).
  const gambarJ15 = [
    ('basisdata', Color(0xFF968C8E), Color(0xFFFFFFFF)),
    ('inggris', Color(0xFF8F98D1), Color(0xFFFFFFFF)),
    ('kalkulus', Color(0xFFA99EA2), Color(0xFFDEE0FF)),
    ('mobile', Color(0xFFBAA3B3), Color(0xFFFFFFFF)),
    ('statistika', Color(0xFFA1442D), Color(0xFFFFDAD2)),
    ('strukdat', Color(0xFFA3AC71), Color(0xFFFFFFFF)),
    ('onboarding 1', Color(0xFF876C50), Color(0xFFFFFFFF)),
    ('onboarding 2', Color(0xFF5C6696), Color(0xFFFFFFFF)),
    ('onboarding 3', Color(0xFF7E6449), Color(0xFFFFFFFF)),
  ];

  double kontrasJ15(Color a, Color b) {
    final x = a.computeLuminance() + 0.05;
    final y = b.computeLuminance() + 0.05;
    return x > y ? x / y : y / x;
  }

  /// 9-J17: semua yang bisa berada di balik kaca isi pada [tema]: setiap warna
  /// di atas, polos dan di bawah busur cincin kuning, indigo, atau ungu.
  List<(String, Color)> latarTerburukJ15(ThemeData tema) {
    final s = tema.colorScheme;
    final cincin = LatarHalaman.cincinUntuk(s, tema.extension<WarnaSirkel>()!);
    return [
      for (final (nama, gelap, terang) in gambarJ15)
        for (final asal in [gelap, terang])
          for (final (busur, warna) in <(String, Color?)>[
            ('polos', null),
            ('kuning', cincin.kuning),
            ('indigo', cincin.indigo),
            ('ungu', cincin.ungu),
          ])
            (
              '$nama $busur',
              Color.alphaBlend(
                (warna ?? s.surface).withValues(
                  alpha: warna == null ? 0 : cincin.alfa,
                ),
                Color.alphaBlend(
                  s.surface.withValues(alpha: LatarHalaman.alfa(s.brightness)),
                  LatarHalaman.nada.terapkan(asal),
                ),
              ),
            ),
    ];
  }

  group('Iterasi 9 (9-J15): kaca isi & latar halaman', () {
    /// Memasang [layar] di dalam LatarHalaman, tanpa route.
    Future<void> pasangLatarJ15(
      WidgetTester tester,
      Widget layar, {
      String path = '',
      bool animasiMati = false,
    }) => pasang(
      tester,
      MediaQuery(
        data: MediaQueryData(size: hpPortrait, disableAnimations: animasiMati),
        child: LatarHalaman(
          path: path.isEmpty ? AppAssets.covers.first : path,
          child: Scaffold(body: layar),
        ),
      ),
    );

    double geserJ15(WidgetTester tester) => tester
        .widget<Transform>(
          find
              .descendant(
                of: find.byType(LatarHalaman),
                matching: find.byType(Transform),
              )
              .first,
        )
        .transform
        .getTranslation()
        .y;

    String latarJ15(WidgetTester tester) =>
        tester.widget<LatarHalaman>(find.byType(LatarHalaman)).path;

    test('kontras teks ≥ 4,5 di atas latar halaman & setiap lapisan kaca isi '
        'untuk semua sampul, ilustrasi & busur cincin, dua tema', () {
      expect(gambarJ15, hasLength(AppAssets.covers.length + 3));
      for (final tema in [AppTheme.light(), AppTheme.dark()]) {
        final s = tema.colorScheme;
        final w = tema.extension<WarnaSirkel>()!;
        final b = tema.extension<BahanIsi>()!;
        for (final (nama, latar) in latarTerburukJ15(tema)) {
          Color di(Color lapisan, [Color? bawah]) =>
              Color.alphaBlend(lapisan, bawah ?? latar);
          void periksa(String bahan, Color dasar, List<Color> teks) {
            for (final t in teks) {
              expect(
                kontrasJ15(Color.alphaBlend(t, dasar), dasar),
                greaterThanOrEqualTo(4.5),
                reason: '${s.brightness.name} · $nama · $bahan · $t',
              );
            }
          }

          final biasa = [s.onSurface, s.onSurfaceVariant];
          final semua = [...biasa, s.primary, s.error];
          // Langsung di atas latar hanya teks biasa: primary & error di tema
          // terang ±3,3, jadi keduanya selalu di atas kaca.
          periksa('latar', latar, biasa);
          periksa('kartu', di(b.kartu), semua);
          periksa('isian', di(b.isian), semua);
          periksa('isian di kartu', di(b.isian, di(b.kartu)), semua);
          periksa('bacaan', di(b.bacaan), semua);
          periksa('utama', di(b.utama), [s.onPrimary]);
          periksa('sorotan', di(b.pekat(w.sorotan)), [
            w.onSorotan,
            // Teks sekunder kartu sorotan Beranda.
            w.onSorotan.withValues(alpha: 0.92),
          ]);
          for (final (bahan, kaca, teks) in [
            ('aksen', w.aksenContainer, w.onAksenContainer),
            ('lembut', w.lembutContainer, w.onLembutContainer),
            ('primary', s.primaryContainer, s.onPrimaryContainer),
            ('secondary', s.secondaryContainer, s.onSecondaryContainer),
            ('tertiary', s.tertiaryContainer, s.onTertiaryContainer),
          ]) {
            periksa(bahan, di(b.berwarna(kaca)), [teks]);
          }
        }
      }
    });

    test('kepekatan lapisan, dan "Kurangi transparansi" membuat semuanya solid '
        'tanpa tepi cahaya', () {
      final terang = AppTheme.light();
      final gelap = AppTheme.dark();
      final bt = terang.extension<BahanIsi>()!;
      final bg = gelap.extension<BahanIsi>()!;
      Color pudar(Color warna, double alfa) => warna.withValues(alpha: alfa);
      expect(bt.kartu, pudar(terang.colorScheme.surfaceContainerLowest, 0.60));
      expect(bg.kartu, pudar(gelap.colorScheme.surfaceContainerHigh, 0.62));
      expect(bt.isian, pudar(terang.colorScheme.surfaceContainerLowest, 0.50));
      expect(bg.isian, pudar(gelap.colorScheme.surfaceContainerHighest, 0.45));
      expect(bt.bacaan.a, closeTo(0.78, 1e-6));
      for (final (b, s) in [
        (bt, terang.colorScheme),
        (bg, gelap.colorScheme),
      ]) {
        expect(b.utama, pudar(s.primary, 0.92));
        expect(b.berwarna(s.primaryContainer).a, closeTo(0.80, 1e-6));
        expect(b.solid, isFalse);
      }

      for (final tema in [
        AppTheme.light(solid: true),
        AppTheme.dark(solid: true),
      ]) {
        final b = tema.extension<BahanIsi>()!;
        final s = tema.colorScheme;
        for (final warna in [
          b.kartu,
          b.isian,
          b.utama,
          b.bacaan,
          b.berwarna(s.primaryContainer),
          b.pekat(s.primary),
          tema.cardTheme.color!,
          tema.filledButtonTheme.style!.backgroundColor!.resolve({})!,
          tema.chipTheme.backgroundColor!,
          tema.searchBarTheme.backgroundColor!.resolve({})!,
          tema.snackBarTheme.backgroundColor!,
        ]) {
          expect(warna.a, 1);
        }
        expect(tema.cardTheme.shape, isA<RoundedRectangleBorder>());
        expect(b.kapsul, isA<StadiumBorder>());
        expect(tema.inputDecorationTheme.filled, isFalse);
      }
    });

    test('tema memasang kaca isi di kartu, tombol, chip, kolom cari, segmen, '
        'tab, SnackBar, dan Tooltip; tema yang sama tetap setara', () {
      for (final buat in <ThemeData Function({bool solid})>[
        AppTheme.light,
        AppTheme.dark,
      ]) {
        final tema = buat();
        for (final (nama, bentuk) in <(String, Object?)>[
          ('kartu', tema.cardTheme.shape),
          ('utama', tema.filledButtonTheme.style?.shape?.resolve({})),
          ('garis', tema.outlinedButtonTheme.style?.shape?.resolve({})),
          ('teks', tema.textButtonTheme.style?.shape?.resolve({})),
          ('chip', tema.chipTheme.shape),
          ('cari', tema.searchBarTheme.shape?.resolve({})),
          ('segmen', tema.segmentedButtonTheme.style?.shape?.resolve({})),
          ('tab', (tema.tabBarTheme.indicator! as ShapeDecoration).shape),
          ('pesan', tema.snackBarTheme.shape),
          ('tooltip', (tema.tooltipTheme.decoration! as ShapeDecoration).shape),
        ]) {
          expect(bentuk, isA<BentukKaca>(), reason: nama);
        }
        // Bayangannya hanya dari BayanganKaca, bukan dari elevation.
        expect(tema.cardTheme.elevation, 0);
        expect(tema.scaffoldBackgroundColor.a, 0);
        // 8.1c: dibuat ulang tetap setara, dan mode solid berbeda.
        expect(buat(), tema);
        expect(buat(solid: true), buat(solid: true));
        expect(buat(solid: true), isNot(tema));
        // Label chip mengikuti keadaannya.
        final label = tema.chipTheme.labelStyle!.color!;
        Color pada(Set<WidgetState> keadaan) =>
            WidgetStateProperty.resolveAs<Color>(label, keadaan);
        expect(pada({}), tema.colorScheme.onSurfaceVariant);
        expect(pada({WidgetState.selected}), tema.colorScheme.onPrimary);
      }
    });

    test('BentukKaca: ==, hashCode, copyWith, scale, dan lerp', () {
      const dasar = BentukKaca(
        borderRadius: BorderRadius.all(Radius.circular(24)),
        terang: Color(0xFFFFFFFF),
      );
      final sama = BentukKaca(
        borderRadius: BorderRadius.circular(24),
        terang: const Color(0xFFFFFFFF),
      );
      expect(sama, dasar);
      expect(sama.hashCode, dasar.hashCode);
      const kapsul = BentukKaca.kapsul(terang: Color(0xFFFFFFFF));
      expect(kapsul, isNot(dasar));

      const garis = BorderSide(color: Color(0xFFBA1A1A), width: 2);
      final bergaris = dasar.copyWith(side: garis);
      expect(bergaris.side, garis);
      expect(bergaris.borderRadius, dasar.borderRadius);
      expect(bergaris, isNot(dasar));
      expect(bergaris.copyWith(side: BorderSide.none), dasar);
      expect(dasar.scale(0.5).borderRadius, BorderRadius.circular(12));
      expect(kapsul.scale(0.5), kapsul);

      final kecil = dasar.copyWith(borderRadius: BorderRadius.circular(8));
      final tengah = ShapeBorder.lerp(kecil, dasar, 0.5)! as BentukKaca;
      expect(tengah.borderRadius, BorderRadius.circular(16));
      expect(ShapeBorder.lerp(kecil, dasar, 0), kecil);
      expect(ShapeBorder.lerp(kecil, dasar, 1), dasar);
      // Kapsul ↔ persegi membulat berganti di tengah jalan.
      final keKapsul = ShapeBorder.lerp(dasar, kapsul, 0.9)! as BentukKaca;
      expect(keKapsul.borderRadius, isNull);

      // Sudut kapsul = setengah sisi terpendeknya.
      const kotak = Rect.fromLTWH(0, 0, 100, 40);
      expect(sudutKaca(kapsul, kotak.size).topLeft.x, 20);
      expect(sudutKaca(dasar, kotak.size).topLeft.x, 20);
      expect(sudutKaca(kecil, kotak.size).topLeft.x, 8);
      expect(kapsul.getOuterPath(kotak).contains(const Offset(1, 1)), isFalse);
      expect(kapsul.getOuterPath(kotak).contains(const Offset(50, 1)), isTrue);
      expect(bergaris.getInnerPath(kotak).getBounds(), kotak.deflate(2));
    });

    testWidgets('kartu sejenis memakai satu simpanan kuas; jumlahnya '
        'terbatas', (tester) async {
      Future<int> gambar(int banyak, double Function(int i) lebar) async {
        await tester.pumpWidget(const SizedBox.shrink());
        await pasang(
          tester,
          Scaffold(
            body: ListView(
              children: [
                for (var i = 0; i < banyak; i++)
                  Align(
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: lebar(i),
                      height: 6,
                      child: const Card(),
                    ),
                  ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        return PelukisTepiCahaya.jumlahTersimpan;
      }

      final satu = await gambar(1, (_) => 201);
      expect(await gambar(8, (_) => 201), satu);
      await gambar(PelukisTepiCahaya.maksTersimpan + 10, (i) => 60.0 + i);
      expect(
        PelukisTepiCahaya.jumlahTersimpan,
        lessThanOrEqualTo(PelukisTepiCahaya.maksTersimpan),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('LatarHalaman: satu gambar buram di atas surface pekat, dan '
        'bergeser 0,25 × guliran sampai 96 px', (tester) async {
      await pasangLatarJ15(
        tester,
        ListView(children: const [SizedBox(height: 4000)]),
      );
      await tester.pumpAndSettle();
      final latar = find.byType(LatarHalaman);
      expect(
        find.descendant(of: latar, matching: find.byType(ImageFiltered)),
        findsOneWidget,
      );
      expect(find.byType(BackdropFilter), findsNothing);
      final skema = Theme.of(tester.element(latar)).colorScheme;
      final alas = tester.widget<ColoredBox>(
        find.descendant(of: latar, matching: find.byType(ColoredBox)).first,
      );
      expect(alas.color, skema.surface);
      expect(alas.color.a, 1);
      expect(tester.getSize(latar), hpPortrait);

      final posisi = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      expect(geserJ15(tester), 0);
      posisi.jumpTo(100);
      await tester.pump();
      expect(geserJ15(tester), closeTo(-25, 1e-6));
      posisi.jumpTo(3000);
      await tester.pump();
      expect(geserJ15(tester), closeTo(-96, 1e-6));
      expect(tester.takeException(), isNull);
    });

    testWidgets('LatarHalaman diam bila gerak dikurangi; Kurangi transparansi '
        '→ polos', (tester) async {
      await pasangLatarJ15(
        tester,
        ListView(children: const [SizedBox(height: 4000)]),
        animasiMati: true,
      );
      await tester.pumpAndSettle();
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(1000);
      await tester.pump();
      expect(geserJ15(tester), 0);

      tester
          .element(find.byType(Navigator).first)
          .read<PengaturanProvider>()
          .aturKurangiTransparansi(true);
      await tester.pumpAndSettle();
      expect(find.byType(ImageFiltered), findsNothing);
      expect(tester.takeException(), isNull);
    });

    test('blur latar halaman ikut membesar di layar yang lebih panjang dari '
        '800 px', () {
      expect(LatarHalaman.sigmaUntuk(const Size(320, 640)), 28);
      expect(LatarHalaman.sigmaUntuk(const Size(360, 800)), 28);
      expect(
        LatarHalaman.sigmaUntuk(const Size(1280, 800)),
        closeTo(44.8, 1e-9),
      );
      expect(LatarHalaman.geserUntuk(-50), 0);
    });

    /// Menyalakan latar matang untuk satu test, dari keadaan kosong. Bawaannya
    /// mati di test (lihat GambarMatang.diizinkan).
    void nyalakanMatangJ15() {
      // Pemuatan gambar dari test sebelumnya bisa tertinggal di waktu tiruannya.
      imageCache
        ..clear()
        ..clearLiveImages();
      GambarMatang.kosongkan();
      GambarMatang.diizinkan = true;
      addTearDown(() {
        GambarMatang.diizinkan = false;
        GambarMatang.kosongkan();
      });
    }

    /// true bila gambar latarnya (cara lama maupun matang) sudah tampil.
    bool latarTampilJ15(WidgetTester tester) {
      final gambar = find.byType(RawImage);
      return gambar.evaluate().isNotEmpty &&
          tester.widget<RawImage>(gambar.first).image != null;
    }

    /// Dekode aset & toImage selesai di waktu nyata, sedangkan kelanjutannya
    /// berjalan di waktu tiruan: keduanya dijalankan bergantian.
    Future<void> tungguLatarJ15(WidgetTester tester) async {
      for (var i = 0; i < 200 && !latarTampilJ15(tester); i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      expect(latarTampilJ15(tester), isTrue, reason: 'latar tidak tampil');
    }

    ResepLatar resepJ15(double lebar, {String? path}) => (
      path: path ?? AppAssets.covers.first,
      tema: Brightness.light,
      warna: const Color(0xFFFFFFFF),
      alfa: 0.6,
      nada: (rentang: 1, angkat: 0, kejenuhan: 1.7),
      sigma: 28,
      ukuran: Size(lebar, 80),
      cincin: null,
      berpasangan: false,
    );

    testWidgets('latar matang: dibuat sekali untuk kunci yang sama, tanpa '
        'ImageFiltered; halaman berikutnya tampil langsung', (tester) async {
      nyalakanMatangJ15();
      final awal = GambarMatang.jumlahDimatangkan;
      await pasangLatarJ15(tester, const SizedBox.expand());
      // Sebelum siap: warna surface polos.
      expect(find.byType(RawImage), findsNothing);
      expect(find.byType(ImageFiltered), findsNothing);
      await tungguLatarJ15(tester);
      double tampil() =>
          tester.widget<RawImage>(find.byType(RawImage)).opacity!.value;
      expect(tampil(), lessThan(1));
      await tester.pumpAndSettle();
      expect(tampil(), 1);
      expect(find.byType(RawImage), findsOneWidget);
      expect(find.byType(ImageFiltered), findsNothing);
      expect(GambarMatang.jumlahDimatangkan, awal + 1);

      // Halaman baru dengan kunci yang sama: sudah penuh di frame pertamanya.
      await tester.pumpWidget(const SizedBox.shrink());
      await pasangLatarJ15(tester, const SizedBox.expand());
      expect(find.byType(RawImage), findsOneWidget);
      expect(tampil(), 1);
      await tester.pumpAndSettle();
      expect(GambarMatang.jumlahDimatangkan, awal + 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('latar matang: paling banyak 6 tersimpan; yang dibuang baru '
        'dilepas setelah tidak dipakai; aset rusak → gagal', (tester) async {
      nyalakanMatangJ15();
      final awal = GambarMatang.jumlahDimatangkan;
      Future<bool> siapkan(ResepLatar resep) async => (await tester.runAsync(
        () => GambarMatang.siapkan(resep, ImageConfiguration.empty),
      ))!;

      // Dua permintaan bersamaan berbagi satu proses.
      final pertama = resepJ15(80);
      final hasil = await tester.runAsync(
        () => Future.wait([
          GambarMatang.siapkan(pertama, ImageConfiguration.empty),
          GambarMatang.siapkan(pertama, ImageConfiguration.empty),
        ]),
      );
      expect(hasil, [true, true]);
      expect(GambarMatang.jumlahDimatangkan, awal + 1);

      final ui.Image dipakai = GambarMatang.ambil(pertama)!.tajam;
      expect(dipakai.debugGetOpenHandleStackTraces(), hasLength(2));
      for (var i = 1; i <= GambarMatang.maksTersimpan; i++) {
        expect(await siapkan(resepJ15(80 + 8.0 * i)), isTrue);
      }
      expect(GambarMatang.jumlahTersimpan, GambarMatang.maksTersimpan);
      expect(GambarMatang.ambil(pertama), isNull);
      // Simpanannya sudah melepas; tinggal pegangan pemakainya.
      expect(dipakai.debugDisposed, isFalse);
      expect(dipakai.debugGetOpenHandleStackTraces(), hasLength(1));
      dipakai.dispose();
      expect(dipakai.debugDisposed, isTrue);

      expect(
        await siapkan(resepJ15(80, path: 'assets/covers/tidak_ada.png')),
        isFalse,
      );
      expect(GambarMatang.jumlahTersimpan, GambarMatang.maksTersimpan);
      expect(tester.takeException(), isNull);
    });

    testWidgets('latar matang: warna rata-ratanya sama dengan cara lama '
        '(selisih ≤ 3/255) untuk semua sampul, terang & gelap', (tester) async {
      nyalakanMatangJ15();
      tester.view.physicalSize = hpPortrait;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      const kunci = ValueKey('potret latar');

      /// Rata-rata merah, hijau, biru (0–255) latar yang tampil di layar.
      Future<List<double>> rata(
        String path,
        ThemeMode mode, {
        required bool matang,
      }) async {
        GambarMatang.diizinkan = matang;
        await tester.pumpWidget(
          KeyedSubtree(
            key: UniqueKey(),
            child: pasangDenganProvider(
              MaterialApp(
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: mode,
                home: RepaintBoundary(
                  key: kunci,
                  child: LatarHalaman(
                    path: path,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        );
        await tungguLatarJ15(tester);
        await tester.pumpAndSettle();
        expect(
          find.byType(ImageFiltered),
          matang ? findsNothing : findsOneWidget,
        );
        final batas = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(kunci),
        );
        final piksel = await tester.runAsync(() async {
          final gambar = await batas.toImage();
          final data = await gambar.toByteData();
          gambar.dispose();
          return data!.buffer.asUint8List();
        });
        final jumlah = [0.0, 0.0, 0.0];
        for (var i = 0; i < piksel!.length; i += 4) {
          for (var k = 0; k < 3; k++) {
            jumlah[k] += piksel[i + k];
          }
        }
        return [for (final j in jumlah) j * 4 / piksel.length];
      }

      for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
        for (final path in AppAssets.covers) {
          final lama = await rata(path, mode, matang: false);
          final baru = await rata(path, mode, matang: true);
          for (var k = 0; k < 3; k++) {
            expect(
              baru[k],
              closeTo(lama[k], 3),
              reason: '${mode.name} · $path · kanal $k',
            );
          }
        }
      }
    });

    testWidgets('setiap route berlatar gambarnya sendiri: Detail = sampulnya, '
        'layar lain = mata kuliah pertama', (tester) async {
      aturLayarUji(tester, hpPortrait);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: Text('asal')),
            routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
          ),
        ),
      );
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      final krs = KurikulumData.sampul(DummyData.mataKuliahKrs.first);
      for (final (rute, argumen, gambar) in <(String, Object?, String)>[
        (AppRoutes.masuk, null, AppAssets.onboarding1),
        (AppRoutes.detailSirkel, 's1', DummyData.cariSirkel('s1')!.cover),
        (AppRoutes.detailMateri, 'm1', DummyData.cariMateri('m1')!.cover),
        (AppRoutes.notifikasi, null, krs),
        (AppRoutes.pengaturan, null, krs),
        (AppRoutes.simpanan, null, krs),
      ]) {
        navigator.pushNamed(rute, arguments: argumen);
        await tester.pumpAndSettle();
        expect(latarJ15(tester), gambar, reason: rute);
        expect(tester.takeException(), isNull, reason: rute);
        navigator.pop();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('MainShell: satu latar untuk keempat tab; hanya Beranda yang '
        'memakai sampul sesi terdekat', (tester) async {
      await pasang(tester, const MainShell());
      await tester.pumpAndSettle();
      final sesi = sesiTerdekat(sirkelDari(tester).jadwal(), DateTime.now())!;
      expect(latarJ15(tester), DummyData.cariSirkel(sesi.sirkelId)!.cover);
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      final krs = KurikulumData.sampul(DummyData.mataKuliahKrs.first);
      for (final tab in const [
        MainShell.tabJelajah,
        MainShell.tabMateri,
        MainShell.tabProfil,
      ]) {
        shell.pindahTab(tab);
        await tester.pumpAndSettle();
        expect(latarJ15(tester), krs, reason: 'tab $tab');
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('SirkelCard: sampul disisipkan 8 px bersudut 16, tinggi kartu '
        'tetap, tanpa blur di dalam kartunya', (tester) async {
      await pasang(
        tester,
        Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 320,
              child: SirkelCard(sirkel: DummyData.cariSirkel('s1')!),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final kartu = tester.getRect(find.byType(SirkelCard));
      final sampul = tester.getRect(
        find.descendant(
          of: find.byType(SirkelCard),
          matching: find.byType(CoverImage),
        ),
      );
      expect(sampul.left - kartu.left, AppSizes.sisipanSampul);
      expect(sampul.top - kartu.top, AppSizes.sisipanSampul);
      expect(kartu.right - sampul.right, AppSizes.sisipanSampul);
      expect(sampul.bottom - kartu.top, AppSizes.coverCard);
      final potong = tester.widget<ClipRRect>(
        find
            .descendant(
              of: find.byType(SampulSisipan),
              matching: find.byType(ClipRRect),
            )
            .first,
      );
      expect(potong.borderRadius, BorderRadius.circular(16));
      expect(find.byType(BackdropFilter), findsNothing);
      expect(find.byType(ImageFiltered), findsNothing);
    });

    testWidgets(
      'aplikasi: menyalakan Kurangi transparansi mengganti kedua tema '
      'menjadi solid',
      (tester) async {
        await tester.pumpWidget(const SirkelApp());
        MaterialApp aplikasi() =>
            tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(aplikasi().theme, AppTheme.light());
        tester
            .element(find.byType(Navigator).first)
            .read<PengaturanProvider>()
            .aturKurangiTransparansi(true);
        await tester.pump();
        expect(aplikasi().theme, AppTheme.light(solid: true));
        expect(aplikasi().darkTheme, AppTheme.dark(solid: true));
        // Biarkan Timer Splash selesai agar tidak ada Timer tertunda.
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
      },
    );

    test('shader kaca cair: pisah warna 0,11, dan tanpa garis pantulan kedua '
        '(9-J18)', () {
      final isi = File(KacaCair.aset).readAsStringSync();
      double angka(String nama) => double.parse(
        RegExp('const float $nama = ([0-9.]+);').firstMatch(isi)!.group(1)!,
      );
      expect(angka('PISAH'), 0.11);
      expect(isi, isNot(contains('PANTULAN')));
      expect(KacaCair.sigma, 1.0);
      expect(KacaCair.jariRata, 5.5);
      expect(KacaCair.tambahTekan, 0.35);
    });
  });

  group('Iterasi 9 (9-J17): latar bercincin & kartu yang membelokkannya', () {
    /// Menyalakan alas kaca seperti di main.dart, dengan shader yang sebenarnya.
    Future<void> nyalakanAlasJ17(WidgetTester tester) async {
      imageCache
        ..clear()
        ..clearLiveImages();
      GambarMatang.kosongkan();
      GambarMatang.diizinkan = true;
      KacaIsi.diizinkan = true;
      addTearDown(() {
        GambarMatang.diizinkan = false;
        GambarMatang.kosongkan();
        KacaIsi.diizinkan = false;
        KacaIsi.lupakan();
      });
      await tester.runAsync(KacaIsi.muat);
      expect(
        KacaIsi.siap.value,
        isTrue,
        reason: 'shader kaca isi tidak dimuat',
      );
    }

    /// [layar] di atas LatarHalaman, sampai latarnya matang & alasnya hadir.
    Future<void> pasangJ17(
      WidgetTester tester,
      Widget layar, {
      Offset geserHalaman = Offset.zero,
      bool solid = false,
    }) async {
      tester.view.physicalSize = hpPortrait;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(solid: solid),
            themeAnimationStyle: AnimationStyle.noAnimation,
            home: Transform.translate(
              offset: geserHalaman,
              child: LatarHalaman(
                path: AppAssets.covers.first,
                child: Scaffold(body: layar),
              ),
            ),
          ),
        ),
      );
      if (solid) return;
      for (
        var i = 0;
        i < 200 && !semuaAlasKaca(tester).any((a) => a.letak != null);
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pumpAndSettle();
    }

    /// Warna (RGBA) di titik-titik [titik] hasil [lukis] di kanvas [ukuran].
    Future<List<List<int>>> pikselJ17(
      WidgetTester tester,
      Size ukuran,
      void Function(Canvas canvas) lukis,
      List<Offset> titik,
    ) async => (await tester.runAsync(() async {
      final perekam = ui.PictureRecorder();
      lukis(Canvas(perekam));
      final rekaman = perekam.endRecording();
      final gambar = await rekaman.toImage(
        ukuran.width.round(),
        ukuran.height.round(),
      );
      final data = (await gambar.toByteData())!.buffer.asUint8List();
      gambar.dispose();
      rekaman.dispose();
      return [
        for (final t in titik)
          data.sublist(
            (t.dy.floor() * ukuran.width.round() + t.dx.floor()) * 4,
            (t.dy.floor() * ukuran.width.round() + t.dx.floor()) * 4 + 4,
          ),
      ];
    }))!;

    test('kepekatan alas & optiknya: tepi 28, geseran 30, mengecil bersama di '
        'alas kecil', () {
      // 9-J18: selisih tepi & tengahnya kecil, jadi tidak ada pita pucat.
      expect(RagamKaca.kartu.terang, (0.62, 0.34));
      expect(RagamKaca.kartu.gelap, (0.54, 0.30));
      expect(RagamKaca.utama.terang, (0.93, 0.84));
      expect(RagamKaca.utama.gelap, (0.90, 0.80));
      for (final (ragam, nilai) in const [
        (RagamKaca.warna, (0.66, 0.48)),
        (RagamKaca.sekunder, (0.66, 0.50)),
        (RagamKaca.isian, (0.50, 0.50)),
        (RagamKaca.bacaan, (0.80, 0.60)),
      ]) {
        expect(ragam.terang, nilai, reason: ragam.name);
        expect(ragam.gelap, nilai, reason: ragam.name);
      }

      final kartu = KacaIsi.optik(const Size(320, 150));
      expect(kartu.tepi, 28);
      expect(kartu.geser, 30);
      expect(kartu.dalam, 22);
      final pil = KacaIsi.optik(const Size(80, AppSizes.tinggiPil));
      expect(pil.tepi, closeTo(0.95 * AppSizes.tinggiPil / 2, 1e-9));
      expect(pil.geser / pil.tepi, closeTo(30 / 28, 1e-9));
      // Isinya mencapai kepekatan penuh tepat di tengah pil.
      expect(pil.dalam, AppSizes.tinggiPil / 2);

      final isi = File(KacaIsi.aset).readAsStringSync();
      double angka(String nama) => double.parse(
        RegExp('const float $nama = ([0-9.]+);').firstMatch(isi)!.group(1)!,
      );
      expect(angka('PISAH'), 0.05);
      expect(angka('TAJAM'), 1.25);
      expect(angka('PANGKAT_ISI'), KacaIsi.pangkatIsi);
      expect(isi, isNot(contains('PANTULAN')));
    });

    testWidgets('dua cincin logo di tempatnya, bertepi tegas; di layar lebar '
        'cincin kanan tetap di kanan', (tester) async {
      final tema = AppTheme.light();
      final warna = tema.extension<WarnaSirkel>()!;
      final cincin = (
        kuning: warna.cincinKuning,
        indigo: warna.cincinIndigo,
        ungu: warna.cincinUngu,
        alfa: 1.0,
        ruangBawah: LatarHalaman.geserMaks,
      );
      void cocok(List<int> piksel, Color harapan, String nama) {
        for (final (i, n) in [harapan.r, harapan.g, harapan.b].indexed) {
          expect(piksel[i], closeTo(n * 255, 2), reason: '$nama kanal $i');
        }
        expect(piksel[3], 255, reason: nama);
      }

      const hp = Size(360, 800 + LatarHalaman.geserMaks);
      final diHp = await pikselJ17(
        tester,
        hp,
        (canvas) => PelukisCincinLatar.lukis(canvas, hp, cincin),
        const [
          Offset(145, 229), // cincin 1, 169°
          Offset(272, 26), // cincin 1, 255°
          Offset(333, 371), // cincin 1, 85°
          Offset(48, 755), // cincin 2, 80°
          Offset(171, 605), // cincin 2, 359°
          Offset(60, 463), // cincin 2, 285°
          Offset(318, 196), // pusat cincin 1
          Offset(228, 45), // celah di antara dua busur
        ],
      );
      cocok(diHp[0], cincin.kuning, 'kuning 1');
      cocok(diHp[1], cincin.indigo, 'indigo 1');
      cocok(diHp[2], cincin.ungu, 'ungu 1');
      cocok(diHp[3], cincin.kuning, 'kuning 2');
      cocok(diHp[4], cincin.ungu, 'ungu 2');
      cocok(diHp[5], cincin.indigo, 'indigo 2');
      expect(diHp[6][3], 0, reason: 'pusat kosong');
      expect(diHp[7][3], 0, reason: 'celah kosong');

      // 800 px: diperbesar 480/360, pusatnya 42 × skala dari tepi kanan.
      const lebar = Size(800, 700 + LatarHalaman.geserMaks);
      final diLebar = await pikselJ17(
        tester,
        lebar,
        (canvas) => PelukisCincinLatar.lukis(canvas, lebar, cincin),
        const [Offset(683, 34), Offset(744, 261)],
      );
      cocok(diLebar[0], cincin.indigo, 'indigo layar lebar');
      expect(diLebar[1][3], 0);

      // Kepekatannya di aplikasi.
      for (final (t, alfa) in [
        (AppTheme.light(), 0.20),
        (AppTheme.dark(), 0.12),
      ]) {
        expect(
          LatarHalaman.cincinUntuk(
            t.colorScheme,
            t.extension<WarnaSirkel>()!,
          ).alfa,
          alfa,
        );
      }
    });

    testWidgets(
      'shader: titik yang dibaca benar arahnya, tengah memakai gambar '
      'lembut & warna isinya, dan hasilnya pekat',
      (tester) async {
        await nyalakanAlasJ17(tester);
        const merah = Color(0xFFFF0000);
        const biru = Color(0xFF0000FF);
        const hijau = Color(0xFF00FF00);
        const putih = Color(0xFFFFFFFF);
        Future<ui.Image> rekam(void Function(Canvas canvas) lukis) async {
          final perekam = ui.PictureRecorder();
          lukis(Canvas(perekam));
          final rekaman = perekam.endRecording();
          final gambar = await rekaman.toImage(100, 200);
          rekaman.dispose();
          return gambar;
        }

        // Tajam: merah di atas, biru di bawah. Lembut: hijau seluruhnya.
        final pasangan = (await tester.runAsync(() async {
          final tajam = await rekam(
            (c) => c
              ..drawRect(
                const Rect.fromLTWH(0, 0, 100, 100),
                Paint()..color = merah,
              )
              ..drawRect(
                const Rect.fromLTWH(0, 100, 100, 100),
                Paint()..color = biru,
              ),
          );
          final lembut = await rekam(
            (c) => c.drawRect(
              const Rect.fromLTWH(0, 0, 100, 200),
              Paint()..color = hijau,
            ),
          );
          return PasanganMatang(tajam, lembut);
        }))!;
        addTearDown(pasangan.dispose);

        const alas = Size(80, 80);
        Future<List<List<int>>> gambarAlas(
          double atas, {
          double tengah = 0,
          double hadir = 1,
        }) async {
          final shader = KacaIsi.buat()!;
          KacaIsi.isi(
            shader,
            gambar: pasangan,
            alas: alas,
            letak: Rect.fromLTWH(10, atas, 80, 80),
            latar: const Size(100, 200),
            sudut: BorderRadius.zero,
            isi: putih,
            tengah: tengah,
            diTepi: 0,
            terang: putih.withValues(alpha: 0),
            kilau: putih.withValues(alpha: 0),
            gambarTepi: false,
            belok: 1,
            lapisan: putih.withValues(alpha: 0),
            hadir: hadir,
          );
          final piksel = await pikselJ17(
            tester,
            alas,
            (c) => c.drawRect(Offset.zero & alas, Paint()..shader = shader),
            const [Offset(3, 40), Offset(40, 40)],
          );
          shader.dispose();
          return piksel;
        }

        void dekat(List<int> piksel, List<int> harapan, String nama) {
          for (var i = 0; i < 4; i++) {
            expect(piksel[i], closeTo(harapan[i], 4), reason: '$nama kanal $i');
          }
        }

        // Alas di paruh atas latar → tepinya merah; di paruh bawah → biru.
        final diAtas = await gambarAlas(5);
        dekat(diAtas[0], [255, 0, 0, 255], 'tepi, alas di atas');
        dekat(diAtas[1], [0, 255, 0, 255], 'tengah');
        final diBawah = await gambarAlas(115);
        dekat(diBawah[0], [0, 0, 255, 255], 'tepi, alas di bawah');
        // Warna isi hanya di tengah.
        final berisi = await gambarAlas(5, tengah: 1);
        dekat(berisi[1], [255, 255, 255, 255], 'isi di tengah');
        expect(berisi[0][1], lessThan(60), reason: 'tepinya tetap bening');
        // Memudar: alfanya sudah dikalikan ke warnanya.
        dekat((await gambarAlas(5, hadir: 0.5))[1], [
          0,
          128,
          0,
          128,
        ], 'memudar');
      },
    );

    testWidgets('letak kartu di latar tepat saat digulir (tanpa tertinggal satu '
        'frame) & saat halamannya bergeser; satu pasang gambar per halaman; '
        'diam → 0 penggambaran ulang', (tester) async {
      await nyalakanAlasJ17(tester);
      final awal = GambarMatang.jumlahDimatangkan;
      Widget layar() => ListView(
        children: [
          for (var i = 0; i < 12; i++)
            Padding(
              padding: const EdgeInsets.all(20),
              child: KartuKaca(
                child: SizedBox(height: 160, child: Text('kartu $i')),
              ),
            ),
        ],
      );
      await pasangJ17(tester, layar());
      expect(GambarMatang.jumlahDimatangkan, awal + 1);

      void periksaLetak() {
        final latar = tester.renderObject<RenderBox>(find.byType(LatarHalaman));
        final posisi = tester
            .state<ScrollableState>(find.byType(Scrollable))
            .position;
        final daftar = semuaAlasKaca(tester);
        expect(daftar, isNotEmpty);
        var terlihat = 0;
        for (final alas in daftar) {
          final kotak =
              alas.localToGlobal(Offset.zero, ancestor: latar) & alas.size;
          // Kartu cadangan di luar layar tidak digambar.
          if (!kotak.overlaps(Offset.zero & latar.size)) continue;
          terlihat++;
          final harapan = kotak.translate(
            0,
            LatarHalaman.geserUntuk(posisi.pixels),
          );
          final letak = alas.letak!;
          expect(letak.left, closeTo(harapan.left, 0.01));
          expect(letak.top, closeTo(harapan.top, 0.01));
          expect(letak.width, closeTo(harapan.width, 0.01));
          expect(letak.height, closeTo(harapan.height, 0.01));
        }
        expect(terlihat, greaterThan(2));
      }

      periksaLetak();
      final posisi = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      for (final ke in const [37.0, 210.0, 900.0]) {
        posisi.jumpTo(ke);
        await tester.pump();
        periksaLetak();
      }
      await tester.pumpAndSettle();

      // Diam: frame lain tidak menggambar ulang satu alas pun.
      Map<RenderAlasKaca, int> jumlah() => {
        for (final a in semuaAlasKaca(tester)) a: a.jumlahGambar,
      };
      final sebelum = jumlah();
      for (var i = 0; i < 5; i++) {
        tester.binding.scheduleFrame();
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(jumlah(), sebelum);

      // Halamannya sendiri bergeser (transisi): kartu tetap di tempat yang sama
      // terhadap latarnya.
      await pasangJ17(tester, layar(), geserHalaman: const Offset(120, 0));
      periksaLetak();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('ditekan: tekukannya +35% lalu membal kembali', (tester) async {
      await nyalakanAlasJ17(tester);
      await pasangJ17(
        tester,
        Center(
          child: KetukMengecil(
            child: KartuKaca(
              child: InkWell(
                onTap: () {},
                child: const SizedBox(width: 200, height: 120),
              ),
            ),
          ),
        ),
      );
      final alas = semuaAlasKaca(tester).single;
      expect(alas.belok, 1);
      final jari = await tester.startGesture(
        tester.getCenter(find.byType(KartuKaca)),
      );
      await tester.pump();
      await tester.pump(AppMotion.tekan);
      await tester.pump(const Duration(milliseconds: 16));
      expect(alas.belok, closeTo(1 + KacaCair.tambahTekan, 0.01));
      // Alasnya menyusut bersama kartunya.
      expect(alas.letak!.width, lessThan(200));
      await jari.up();
      var terendah = 1.0;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        if (alas.belok < terendah) terendah = alas.belok;
      }
      expect(terendah, lessThan(0.99), reason: 'membal melewati 1');
      await tester.pumpAndSettle();
      expect(alas.belok, closeTo(1, 0.001));
      expect(alas.letak!.width, closeTo(200, 0.01));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('cadangan: Kurangi transparansi memudar ke kartu solid; di '
        'dalam kartu lain dan di dalam kaca buram tanpa alas', (tester) async {
      await nyalakanAlasJ17(tester);
      Widget layar() => Column(
        children: [
          KartuKaca(
            child: Column(
              children: [
                const KartuKaca(child: SizedBox(width: 200, height: 40)),
                OutlinedButton(onPressed: () {}, child: const Text('dalam')),
              ],
            ),
          ),
          const KacaBuram.tebal(
            child: KartuKaca(child: SizedBox(width: 200, height: 40)),
          ),
          FilledButton(onPressed: () {}, child: const Text('luar')),
        ],
      );
      await pasangJ17(tester, layar());
      // Hanya kartu terluar dan tombol yang langsung di atas latar.
      expect(semuaAlasKaca(tester), hasLength(2));
      expect(semuaAlasKaca(tester).every((a) => a.letak != null), isTrue);

      await pasangJ17(tester, layar(), solid: true);
      await tester.pump(AppMotion.latarMuncul ~/ 2);
      expect(semuaAlasKaca(tester).first.letak, isNotNull, reason: 'memudar');
      await tester.pumpAndSettle();
      expect(semuaAlasKaca(tester).every((a) => a.letak == null), isTrue);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('alas di belakang: tepat di badan chip & kotak kolom, bukan '
        'ruang ketuk atau helper-nya; warna chip tetap miliknya', (
      tester,
    ) async {
      await nyalakanAlasJ17(tester);
      Widget layar() => Column(
        children: [
          const SizedBox(height: 100),
          KetukMengecil(
            child: FilterChip(label: const Text('chip'), onSelected: (_) {}),
          ),
          AlasBelakang(
            sasaran: SasaranAlas.kolom,
            bentuk: AppTheme.light().extension<BahanIsi>()!.kapsul,
            child: const TextField(
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search),
                labelText: 'kolom',
                helperText: 'bantuan',
              ),
            ),
          ),
        ],
      );
      await pasangJ17(tester, layar());
      final [chip, kolom] = semuaAlasKaca(tester);
      final badan = tester.getRect(
        find
            .descendant(
              of: find.byType(FilterChip),
              matching: find.byType(PhysicalShape),
            )
            .first,
      );
      expect(badan.height, lessThan(kMinInteractiveDimension));
      expect(chip.letak!.top, closeTo(badan.top, 0.01));
      expect(chip.letak!.size.height, closeTo(badan.height, 0.01));
      expect(chip.letak!.size.width, closeTo(badan.width, 0.01));
      // Tidak ada warna pekat di antara alas dan warna chip itu sendiri.
      expect(
        Theme.of(tester.element(find.byType(FilterChip))).canvasColor.a,
        0,
      );
      final seluruhnya = tester.getRect(find.byType(TextField));
      expect(kolom.letak!.top, closeTo(seluruhnya.top, 0.01));
      expect(kolom.letak!.width, closeTo(seluruhnya.width, 0.01));
      expect(kolom.letak!.bottom, lessThan(seluruhnya.bottom - 10));
      expect(kolom.letak!.height, greaterThanOrEqualTo(48));

      // Kurangi transparansi: susunannya sama, elemennya tidak dibuat ulang.
      List<Element> isi() => [
        tester.element(find.byType(FilterChip)),
        tester.element(find.byType(TextField)),
      ];
      final sebelum = isi();
      await pasangJ17(tester, layar(), solid: true);
      await tester.pumpAndSettle();
      expect(isi(), sebelum);
      expect(chip.letak, isNull);
      expect(kolom.letak, isNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    test('kontras teks ≥ 4,5 di atas alas kaca, di tengah dan 12 px dari tepi, '
        'untuk semua sampul & busur, dua tema', () {
      for (final tema in [AppTheme.light(), AppTheme.dark()]) {
        final s = tema.colorScheme;
        final w = tema.extension<WarnaSirkel>()!;
        final b = tema.extension<BahanIsi>()!;
        final gelap = s.brightness == Brightness.dark;
        final latar = latarTerburukJ15(tema);
        void periksa(
          RagamKaca ragam,
          Color isi,
          List<Color> teks, {
          bool diTepi = true,
        }) {
          final (tengah, tepi) = gelap ? ragam.gelap : ragam.terang;
          // 9-J18: rumus shadernya; di sisi yang menghadap cahaya kilaunya
          // masih tersisa di 12 px.
          final di12 = KacaIsi.kepekatan(
            12,
            const Size(320, 150),
            tengah: tengah,
            tepi: tepi,
          );
          final (_, kilau) = CahayaKaca.warna(
            s.brightness,
            utama: ragam == RagamKaca.utama,
          );
          final sisa = kilau.withValues(
            alpha: kilau.a * CahayaKaca.kilau(CahayaKaca.arah, 12),
          );
          for (final (tempat, alfa, cahaya) in [
            ('tengah', tengah, sisa.withValues(alpha: 0)),
            if (diTepi) ...[
              ('12 px', di12, sisa.withValues(alpha: 0)),
              ('12 px berkilau', di12, sisa),
            ],
          ]) {
            for (final (nama, dasar) in latar) {
              final hasil = Color.alphaBlend(
                cahaya,
                Color.alphaBlend(isi.withValues(alpha: alfa), dasar),
              );
              for (final t in teks) {
                expect(
                  kontrasJ15(Color.alphaBlend(t, hasil), hasil),
                  greaterThanOrEqualTo(4.5),
                  reason:
                      '${s.brightness.name} · $nama · ${ragam.name} $tempat · '
                      '$t',
                );
              }
            }
          }
        }

        final semua = [s.onSurface, s.onSurfaceVariant, s.primary, s.error];
        periksa(RagamKaca.kartu, b.kartu, semua);
        periksa(RagamKaca.sekunder, b.kartu, semua);
        periksa(RagamKaca.bacaan, b.bacaan, semua);
        periksa(RagamKaca.isian, b.isian, [s.onSurface, s.onSurfaceVariant]);
        periksa(RagamKaca.utama, s.primary, [s.onPrimary]);
        // Kartu sorotan: teksnya berjarak 20 dari tepi, jadi selalu di tengah.
        periksa(RagamKaca.utama, w.sorotan, [
          w.onSorotan,
          w.onSorotan.withValues(alpha: 0.92),
        ], diTepi: false);
        for (final (kaca, teks) in [
          (w.aksenContainer, w.onAksenContainer),
          (w.lembutContainer, w.onLembutContainer),
          (s.primaryContainer, s.onPrimaryContainer),
          (s.secondaryContainer, s.onSecondaryContainer),
          (s.tertiaryContainer, s.onTertiaryContainer),
        ]) {
          periksa(RagamKaca.warna, kaca, [teks]);
        }
      }
    });
  });

  group('Iterasi 9 (9-J18): kaca lebih halus, bayangan lembut, latar mulus', () {
    const putihJ18 = Color(0xFFFFFFFF);

    /// [isi] di tengah halaman bertema terang; [solid] = Kurangi transparansi.
    Future<void> pasangJ18(
      WidgetTester tester,
      Widget isi, {
      bool solid = false,
    }) async {
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            theme: AppTheme.light(solid: solid),
            themeAnimationStyle: AnimationStyle.noAnimation,
            home: Scaffold(body: Center(child: isi)),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// Semua pelukis berjenis [T] di dalam [induk].
    List<T> pelukisJ18<T extends CustomPainter>(
      WidgetTester tester,
      Finder induk,
    ) => [
      for (final lukisan in tester.widgetList<CustomPaint>(
        find.descendant(of: induk, matching: find.byType(CustomPaint)),
      )) ...[
        if (lukisan.painter case final T pelukis) pelukis,
        if (lukisan.foregroundPainter case final T pelukis) pelukis,
      ],
    ];

    test('geseran & kepekatan isi monoton dan tidak melompat: antar-1 px '
        '≤ 5 px dan ≤ 0,08, di semua ragam & ukuran', () {
      for (final alas in const [
        Size(320, 150),
        Size(360, 1200),
        Size(80, AppSizes.tinggiPil),
        Size.square(AppSizes.circleButton),
      ]) {
        final (:tepi, :geser, :dalam) = KacaIsi.optik(alas);
        expect(KacaIsi.geseran(0, alas), closeTo(geser, 1e-9));
        expect(KacaIsi.geseran(tepi, alas), 0);
        for (var d = 0; d < 60; d++) {
          final lompat =
              KacaIsi.geseran(d.toDouble(), alas) -
              KacaIsi.geseran(d + 1.0, alas);
          expect(lompat, greaterThanOrEqualTo(0), reason: '$alas $d px');
          // Selama ditekan geserannya lebih jauh.
          expect(
            lompat * (1 + KacaCair.tambahTekan),
            lessThanOrEqualTo(5),
            reason: '$alas $d px',
          );
        }
        for (final ragam in RagamKaca.values) {
          for (final (tengah, diTepi) in [ragam.terang, ragam.gelap]) {
            double alfa(double d) =>
                KacaIsi.kepekatan(d, alas, tengah: tengah, tepi: diTepi);
            expect(alfa(0), closeTo(diTepi, 1e-9));
            expect(alfa(dalam), closeTo(tengah, 1e-9));
            for (var d = 0; d < 60; d++) {
              final lompat = alfa(d + 1.0) - alfa(d.toDouble());
              expect(
                lompat,
                inInclusiveRange(-1e-9, 0.08),
                reason: '$alas ${ragam.name} $d px',
              );
            }
          }
        }
      }
    });

    test(
      'pelukis cadangan: hanya satu garis tepi, dan kilaunya meluruh seperti '
      'di shader',
      () {
        const kaca = Rect.fromLTWH(0, 0, 200, 100);
        const bentuk = RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(24)),
        );
        for (final kecerahan in Brightness.values) {
          final (terang, kilau) = CahayaKaca.warna(kecerahan);
          final gelap = kecerahan == Brightness.dark;
          expect(terang.a, closeTo(gelap ? 0.42 : 0.95, 1e-6));
          expect(kilau.a, closeTo(gelap ? 0.10 : 0.22, 1e-6));
          final (terangUtama, kilauUtama) = CahayaKaca.warna(
            kecerahan,
            utama: true,
          );
          expect(terangUtama.a, closeTo(gelap ? 0.42 : 0.57, 1e-6));
          expect(kilauUtama.a, closeTo(kilau.a * 0.55, 1e-6));

          final garis = PelukisTepiCahaya(
            bentuk: bentuk,
            terang: terang,
          ).susunan(kaca);
          final (kotak, kuas) = garis.single;
          expect(kuas.strokeWidth, closeTo(CahayaKaca.tebalGaris, 1e-6));
          expect(kotak.left, closeTo(CahayaKaca.letakGaris, 1e-6));

          final lengkap = PelukisTepiCahaya(
            bentuk: bentuk,
            terang: terang,
            kilau: kilau,
          ).susunan(kaca);
          expect(lengkap, hasLength(PelukisTepiCahaya.banyakPita + 1));
          expect(
            PelukisTepiCahaya(
              bentuk: bentuk,
              terang: terang,
              kilau: kilau,
              garisTepi: false,
            ).susunan(kaca),
            hasLength(PelukisTepiCahaya.banyakPita),
          );
        }
        for (var i = 0; i < PelukisTepiCahaya.banyakPita; i++) {
          final pita = PelukisTepiCahaya.pita(i);
          expect(
            pita.terang,
            closeTo(math.exp(-pita.tengah / CahayaKaca.lebarKilau), 0.02),
            reason: 'pita $i',
          );
        }
      },
    );

    testWidgets('kartu: satu bayangan di luar Card, satu kilau di belakang '
        'isinya; kartu di dalam kartu & bahan solid tanpa bayangan', (
      tester,
    ) async {
      const isi = SizedBox(width: 200, height: 100);
      final kartu = find.byType(KartuKaca);
      await pasangJ18(tester, const KartuKaca(child: isi));
      final bayangan = pelukisJ18<PelukisBayanganKaca>(tester, kartu).single;
      expect(bayangan.ragam, RagamBayangan.kartu);
      expect(bayangan.warna.a, closeTo(0.10, 1e-6));
      expect(
        pelukisJ18<PelukisBayanganKaca>(tester, find.byType(Card)),
        isEmpty,
        reason: 'di dalam Card bayangannya terpotong',
      );
      final kilau = pelukisJ18<PelukisTepiCahaya>(tester, kartu).single;
      expect(kilau.garisTepi, isFalse, reason: 'garisnya dari bentuk Card');
      expect(tester.getSize(kartu), const Size(200, 100));

      await pasangJ18(
        tester,
        const KartuKaca(
          margin: EdgeInsets.all(20),
          child: KartuKaca(child: isi),
        ),
      );
      expect(
        pelukisJ18<PelukisBayanganKaca>(tester, kartu.first),
        hasLength(1),
      );
      expect(tester.getSize(kartu.first), const Size(240, 140));
      expect(tester.getSize(find.byType(Card).first), const Size(200, 100));

      await pasangJ18(tester, const KartuKaca(child: isi), solid: true);
      expect(pelukisJ18<PelukisBayanganKaca>(tester, kartu), isEmpty);
      expect(pelukisJ18<PelukisTepiCahaya>(tester, kartu), isEmpty);
    });

    testWidgets('tombol & pil berbayangan tombol; tombol nonaktif, chip, dan '
        'wadah isian tidak', (tester) async {
      Color? warnaBayangan() => tester
          .renderObject<RenderBayanganTombol>(find.byType(BayanganTombol))
          .warna;
      for (final onPressed in <VoidCallback?>[() {}, null]) {
        await pasangJ18(
          tester,
          KetukMengecil(
            child: FilledButton(
              onPressed: onPressed,
              child: const Text('Simpan'),
            ),
          ),
        );
        expect(
          warnaBayangan()?.a,
          onPressed == null ? isNull : closeTo(0.05, 1e-6),
        );
      }
      await pasangJ18(
        tester,
        TombolProses(label: 'Kirim', memproses: false, onPressed: () {}),
      );
      expect(warnaBayangan(), isNotNull);

      await pasangJ18(
        tester,
        KetukMengecil(
          child: FilterChip(label: const Text('chip'), onSelected: (_) {}),
        ),
      );
      expect(find.byType(BayanganTombol), findsNothing);

      await pasangJ18(tester, const PilKaca(child: Text('pil')));
      expect(
        pelukisJ18<PelukisBayanganKaca>(
          tester,
          find.byType(PilKaca),
        ).single.ragam,
        RagamBayangan.tombol,
      );
      await pasangJ18(
        tester,
        const WadahKaca(ragam: RagamKaca.isian, child: Text('wadah')),
      );
      expect(
        pelukisJ18<PelukisBayanganKaca>(tester, find.byType(WadahKaca)),
        isEmpty,
      );
    });

    testWidgets('bayangan: tidak digambar di balik kacanya, lebih pekat di '
        'bawah, dan habis di luar jangkauannya', (tester) async {
      const kanvas = Size(200, 180);
      const kaca = Rect.fromLTWH(50, 50, 100, 80);
      final piksel = (await tester.runAsync(() async {
        final perekam = ui.PictureRecorder();
        PelukisBayanganKaca.lukis(
          Canvas(perekam),
          kaca,
          bentuk: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(24)),
          ),
          warna: const Color(0xFF000000),
          ragam: RagamBayangan.kartu,
        );
        final rekaman = perekam.endRecording();
        final gambar = await rekaman.toImage(
          kanvas.width.round(),
          kanvas.height.round(),
        );
        final data = (await gambar.toByteData())!.buffer.asUint8List();
        gambar.dispose();
        rekaman.dispose();
        return data;
      }))!;
      int alfa(int x, int y) => piksel[(y * kanvas.width.round() + x) * 4 + 3];
      expect(alfa(100, 90), 0, reason: 'di balik kaca');
      final bawah = alfa(100, 132);
      final atas = alfa(100, 47);
      expect(atas, greaterThan(0));
      expect(bawah, greaterThan(atas));
      expect(alfa(100, 145), inExclusiveRange(0, bawah));
      expect(alfa(100, 172), lessThanOrEqualTo(2), reason: 'di luar jangkauan');
      expect(RagamBayangan.kartu.jangkauan, 38);
    });

    // 9-C18: dulu bar kaca selebar layar; kini setiap kaca berbentuk & mengambang.
    test('tidak ada lagi kaca selebar layar: semua KacaBuram berbentuk', () {
      final langgar = <String>[];
      for (final f in Directory('lib').listSync(recursive: true)) {
        if (f is! File || !f.path.endsWith('.dart')) continue;
        if (RegExp(r'\bKacaBuram\(').hasMatch(f.readAsStringSync())) {
          langgar.add(f.path);
        }
      }
      expect(langgar, isEmpty);
    });

    test('warna cincin dari WarnaSirkel, dan bayangannya sesuai tema', () {
      for (final (tema, kuning, indigo, ungu) in [
        (
          AppTheme.light(),
          const Color(0xFFFFC454),
          const Color(0xFF8492FF),
          const Color(0xFFF092CE),
        ),
        (
          AppTheme.dark(),
          const Color(0xFFFFCD6E),
          const Color(0xFF96A4FF),
          const Color(0xFFF0A0D7),
        ),
      ]) {
        final warna = tema.extension<WarnaSirkel>()!;
        expect(warna.cincinKuning, kuning);
        expect(warna.cincinIndigo, indigo);
        expect(warna.cincinUngu, ungu);
        final cincin = LatarHalaman.cincinUntuk(tema.colorScheme, warna);
        expect(
          (cincin.kuning, cincin.indigo, cincin.ungu),
          (kuning, indigo, ungu),
        );

        final gelap = tema.brightness == Brightness.dark;
        for (final (ragam, alfa) in [
          (RagamBayangan.kartu, gelap ? 0.30 : 0.10),
          (RagamBayangan.tombol, gelap ? 0.15 : 0.05),
        ]) {
          final bayangan = ragam.warna(tema.colorScheme);
          expect(bayangan.a, closeTo(alfa, 1e-6), reason: ragam.name);
          // Terang: kebiruan; gelap: hitam.
          expect(
            bayangan.b,
            gelap ? 0 : greaterThan(bayangan.r),
            reason: ragam.name,
          );
        }
      }
    });

    testWidgets(
      'latar matang: gambar yang tampil 2 px per piksel logis, paling '
      'panjang 2048 px; versi lembutnya 1/4',
      (tester) async {
        expect(
          GambarMatang.ukuranTajam(const Size(360, 896)),
          const Size(720, 1792),
        );
        expect(
          GambarMatang.ukuranTajam(const Size(800, 1376)).longestSide,
          closeTo(GambarMatang.sisiMaks, 1e-6),
        );

        imageCache
          ..clear()
          ..clearLiveImages();
        GambarMatang.kosongkan();
        addTearDown(GambarMatang.kosongkan);
        final resep = (
          path: AppAssets.covers.first,
          tema: Brightness.light,
          warna: putihJ18,
          alfa: LatarHalaman.alfaTerang,
          nada: (rentang: 1.0, angkat: 0.0, kejenuhan: 1.7),
          sigma: 28.0,
          ukuran: const Size(80, 160),
          cincin: LatarHalaman.cincinUntuk(
            AppTheme.light().colorScheme,
            AppTheme.light().extension<WarnaSirkel>()!,
          ),
          berpasangan: true,
        );
        expect(
          await tester.runAsync(
            () => GambarMatang.siapkan(resep, ImageConfiguration.empty),
          ),
          isTrue,
        );
        final gambar = GambarMatang.ambil(resep)!;
        expect((gambar.tajam.width, gambar.tajam.height), (160, 320));
        expect((gambar.lembut!.width, gambar.lembut!.height), (20, 40));
        gambar.dispose();
      },
    );

    testWidgets(
      'MembukaHalus: tingginya mengikuti animasi, dan setelah terbuka '
      'penuh ruang bayangannya tidak terpotong',
      (tester) async {
        final animasi = AnimationController(vsync: tester);
        addTearDown(animasi.dispose);
        await pasangJ18(
          tester,
          MembukaHalus(
            animasi: animasi,
            child: const SizedBox(width: 100, height: 80),
          ),
        );
        final kotak = find.byType(MembukaHalus);
        expect(tester.getSize(kotak).height, 0);
        Rect potongan() => tester
            .widget<ClipRect>(
              find.descendant(of: kotak, matching: find.byType(ClipRect)),
            )
            .clipper!
            .getClip(const Size(100, 80));
        expect(potongan(), const Rect.fromLTWH(0, 0, 100, 80));
        animasi.value = 0.5;
        await tester.pump();
        expect(tester.getSize(kotak).height, 40);
        animasi.value = 1;
        await tester.pump();
        expect(tester.getSize(kotak).height, 80);
        expect(
          potongan(),
          const Rect.fromLTWH(
            0,
            0,
            100,
            80,
          ).inflate(RagamBayangan.kartu.jangkauan),
        );
      },
    );
  });

  group('Iterasi 9 (9-J16): permukaan besar, mengental, sheet mengambang', () {
    final permukaanJ16 = find.byWidgetPredicate(
      (w) => w is KacaBuram && w.cair && w.varian == VarianKaca.lembar,
    );

    double kontrasJ16(Color a, Color b) {
      final x = a.computeLuminance() + 0.05;
      final y = b.computeLuminance() + 0.05;
      return x > y ? x / y : y / x;
    }

    /// Tombol yang membuka sheet berisi [isi].
    Widget pembukaJ16(WidgetBuilder isi) => Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () => showSheetPilihan<void>(context, builder: isi),
            child: const Text('buka'),
          ),
        ),
      ),
    );

    test('kontras ≥ 4,5 di 16 px dari tepi dan di tengah: onSurface, Variant, '
        'primary, error, dengan & tanpa tirai', () {
      const dasar = [0.0, 0.5, 1.0];
      for (final tema in [AppTheme.light(), AppTheme.dark()]) {
        final s = tema.colorScheme;
        final tengah = NadaKaca.untuk(VarianKaca.lembar, s.brightness);
        final racik = KacaCair.racikan(
          1,
          lembar: (
            warna: s.surface,
            porsiTepi: KacaCair.porsiAlfaTepi(s.brightness),
          ),
          nada: tengah,
          nadaTepi: NadaKaca.untukTepiBesar(s.brightness),
        );
        for (final dalam in const [16.0, KacaCair.kedalaman]) {
          final penuh = KacaCair.kepekatan(dalam);
          double antara(double tepi, double tengah) =>
              tepi + (tengah - tepi) * penuh;
          final nada = NadaKaca(
            rentang: antara(racik.tepi.rentang, tengah.rentang),
            angkat: antara(racik.tepi.angkat, tengah.angkat),
            kejenuhan: antara(racik.tepi.kejenuhan, tengah.kejenuhan),
          );
          final lapisan = s.surface.withValues(
            alpha: KacaBuram.alfaLembar * antara(racik.porsiTepi, 1),
          );
          for (final tirai in const [0.0, alfaTirai]) {
            for (final r in dasar) {
              for (final g in dasar) {
                for (final b in dasar) {
                  final latar = Color.alphaBlend(
                    s.scrim.withValues(alpha: tirai),
                    Color.from(alpha: 1, red: r, green: g, blue: b),
                  );
                  final hasil = Color.alphaBlend(lapisan, nada.terapkan(latar));
                  for (final teks in [
                    s.onSurface,
                    s.onSurfaceVariant,
                    s.primary,
                    s.error,
                  ]) {
                    expect(
                      kontrasJ16(teks, hasil),
                      greaterThanOrEqualTo(4.5),
                      reason:
                          '${s.brightness.name} · $dalam px · tirai $tirai · '
                          'latar $latar · teks $teks',
                    );
                  }
                }
              }
            }
          }
        }
      }
    });

    test('racikan: tahap 0 sama dengan cadangannya, tahap 1 penuh; peralihan '
        'tepi ke tengah tidak melompat dan sama dengan shadernya', () {
      // Tepi permukaan besar tidak sebening kaca cair, agar halaman yang
      // diredupkan tirai tidak terlihat sebagai pita keabu-abuan.
      expect(KacaCair.porsiAlfaTepi(Brightness.light), 0.80);
      expect(KacaCair.porsiAlfaTepi(Brightness.dark), 0.65);
      for (final terang in Brightness.values) {
        expect(
          NadaKaca.untukTepiBesar(terang).rentang,
          closeTo(
            (NadaKaca.untuk(VarianKaca.lembar, terang).rentang +
                    NadaKaca.untukCair(terang).rentang) /
                2,
            1e-9,
          ),
        );
      }
      final porsi = KacaCair.porsiAlfaTepi(Brightness.light);
      final LapisanLembar lapisan = (
        warna: const Color(0xFFFFFFFF),
        porsiTepi: porsi,
      );
      for (final besar in const [false, true]) {
        final nada = besar ? NadaKaca.tebalTerang : NadaKaca.cairTerang;
        final tepi = besar ? NadaKaca.tepiBesarTerang : NadaKaca.cairTerang;
        final awal = KacaCair.racikan(
          0,
          lembar: besar ? lapisan : null,
          nada: nada,
          nadaTepi: tepi,
        );
        expect(
          awal.sigma,
          besar ? KacaCair.sigmaCadanganLembar : KacaCair.sigmaCadangan,
        );
        expect(awal.jari, 0);
        expect(awal.belok, 0);
        expect(awal.porsiTepi, 1);
        expect(awal.tepi.rentang, nada.rentang);
        expect(awal.tepi.angkat, nada.angkat);
        final akhir = KacaCair.racikan(
          1,
          lembar: besar ? lapisan : null,
          nada: nada,
          nadaTepi: tepi,
        );
        expect(
          akhir.sigma,
          closeTo(besar ? KacaCair.sigmaLembar : KacaCair.sigma, 1e-9),
        );
        expect(akhir.jari, besar ? KacaCair.jariLembar : KacaCair.jariRata);
        expect(akhir.belok, 1);
        expect(akhir.tepi.rentang, closeTo(tepi.rentang, 1e-9));
        expect(akhir.porsiTepi, closeTo(besar ? porsi : 1, 1e-9));
      }
      expect(KacaCair.kepekatan(0), 0);
      expect(KacaCair.kepekatan(KacaCair.kedalaman), closeTo(1, 1e-9));
      for (var d = 0; d < 30; d++) {
        expect(
          KacaCair.kepekatan(d + 1.0) - KacaCair.kepekatan(d.toDouble()),
          inInclusiveRange(-1e-9, 0.08),
          reason: '$d px',
        );
      }
      final pangkat = RegExp(r'const float PANGKAT_ISI = ([0-9.]+);');
      double dari(String aset) => double.parse(
        pangkat.firstMatch(File(aset).readAsStringSync())!.group(1)!,
      );
      expect(dari(KacaCair.aset), KacaIsi.pangkatIsi);
      expect(dari(KacaIsi.aset), KacaIsi.pangkatIsi);
      // Sakelar perbandingan di HP bawaannya mati.
      expect(KacaCair.ringan, isFalse);
    });

    testWidgets('mengental: naik selama 280 ms lalu selesai; bergerak → rata '
        'saat itu juga; hanya tertutup → turun bertahap; Kurangi → langsung', (
      tester,
    ) async {
      final kental = Pengental(tester);
      addTearDown(kental.dispose);
      void arahkan({
        bool boleh = false,
        bool bergerak = false,
        bool langsung = false,
      }) =>
          kental.arahkan(boleh: boleh, bergerak: bergerak, langsung: langsung);

      expect(AppMotion.mengental, const Duration(milliseconds: 280));
      expect(kental.rata, isTrue);
      arahkan(boleh: true);
      await tester.pump();
      await tester.pump(AppMotion.mengental ~/ 2);
      expect(kental.nilai, inExclusiveRange(0, 1));
      // Diminta lagi di tengah jalan: tidak mengulang dari awal.
      final sebelum = kental.nilai;
      arahkan(boleh: true);
      expect(kental.nilai, sebelum);
      await tester.pumpAndSettle();
      expect(kental.nilai, 1);

      arahkan(bergerak: true);
      expect(kental.rata, isTrue);
      expect(tester.hasRunningAnimations, isFalse);

      arahkan(boleh: true);
      await tester.pumpAndSettle();
      arahkan();
      await tester.pump();
      await tester.pump(AppMotion.mengental ~/ 2);
      expect(kental.nilai, inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(kental.rata, isTrue);

      arahkan(boleh: true, langsung: true);
      expect(kental.nilai, 1);
      arahkan(langsung: true);
      expect(kental.rata, isTrue);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('sheet mengambang 8 px bersudut 32; di atas keyboard juga; '
        'setinggi layar → menempel ke tepi', (tester) async {
      addTearDown(tester.view.resetViewInsets);
      var tinggi = 200.0;
      await pasang(tester, pembukaJ16((_) => SizedBox(height: tinggi)));
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();
      Rect lembar() => tester.getRect(permukaanJ16);
      BorderRadius sudut() =>
          (tester.widget<KacaBuram>(permukaanJ16).bentuk
                      as RoundedRectangleBorder)
                  .borderRadius
              as BorderRadius;
      const jarak = AppSizes.jarakMengambang;
      expect(jarak, 8);
      expect(lembar().left, jarak);
      expect(lembar().right, hpPortrait.width - jarak);
      expect(lembar().bottom, hpPortrait.height - jarak);
      expect(lembar().height, PeganganSheet.tinggi + tinggi);
      expect(sudut(), BorderRadius.circular(32));

      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(lembar().bottom, hpPortrait.height - 300 - jarak);
      expect(lembar().height, PeganganSheet.tinggi + tinggi);
      tester.view.resetViewInsets();
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();

      tinggi = 2000;
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();
      expect(lembar().left, 0);
      expect(lembar().right, hpPortrait.width);
      expect(lembar().bottom, hpPortrait.height);
      expect(sudut().topLeft, const Radius.circular(32));
      expect(sudut().bottomLeft, Radius.zero);
      expect(tester.takeException(), isNull);
    });

    // Dulu isinya disusun dua kali (344 lalu 360 px) setiap tata letak, sehingga
    // AnimatedSize di dalamnya memulai animasi baru tanpa henti.
    testWidgets(
      'sheet setinggi layar berisi UkuranHalus: berhenti sendiri, dan '
      'isinya disusun paling banyak sekali per frame',
      (tester) async {
        final tinggi = ValueNotifier<double>(2000);
        addTearDown(tinggi.dispose);
        var susun = 0;
        await pasang(
          tester,
          pembukaJ16(
            (_) => _PenghitungSusunJ16(
              saatDisusun: () => susun++,
              child: UkuranHalus(
                child: ValueListenableBuilder<double>(
                  valueListenable: tinggi,
                  builder: (context, t, _) =>
                      SizedBox(width: double.infinity, height: t),
                ),
              ),
            ),
          ),
        );
        Future<void> bingkai(String saat) async {
          for (var i = 0; i < 60; i++) {
            susun = 0;
            await tester.pump(const Duration(milliseconds: 16));
            expect(susun, lessThanOrEqualTo(1), reason: '$saat, frame $i');
          }
          expect(tester.hasRunningAnimations, isFalse, reason: saat);
        }

        await tester.tap(find.text('buka'));
        await bingkai('dibuka');
        expect(tester.getRect(permukaanJ16).left, 0);
        tinggi.value = 1500;
        await bingkai('isi berubah');
        expect(tester.getRect(permukaanJ16).left, 0);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'sheet mengambang ↔ menempel: isi memanjang & memendek, keyboard '
      'dibuka & ditutup berakhir di keadaan yang benar',
      (tester) async {
        addTearDown(tester.view.resetViewInsets);
        final tinggi = ValueNotifier<double>(200);
        addTearDown(tinggi.dispose);
        await pasang(
          tester,
          pembukaJ16(
            (_) => UkuranHalus(
              child: ValueListenableBuilder<double>(
                valueListenable: tinggi,
                builder: (context, t, _) =>
                    SizedBox(width: double.infinity, height: t),
              ),
            ),
          ),
        );
        await tester.tap(find.text('buka'));
        await tester.pumpAndSettle();
        Future<void> periksa(
          String saat, {
          required bool menempel,
          double keyboard = 0,
        }) async {
          await tester.pumpAndSettle();
          final jarak = menempel ? 0.0 : AppSizes.jarakMengambang;
          final lembar = tester.getRect(permukaanJ16);
          expect(lembar.left, jarak, reason: saat);
          expect(lembar.right, hpPortrait.width - jarak, reason: saat);
          expect(
            lembar.bottom,
            hpPortrait.height - keyboard - jarak,
            reason: saat,
          );
          final sudut =
              (tester.widget<KacaBuram>(permukaanJ16).bentuk
                          as RoundedRectangleBorder)
                      .borderRadius
                  as BorderRadius;
          expect(
            sudut.bottomLeft,
            menempel
                ? Radius.zero
                : const Radius.circular(AppSizes.radiusMengambang),
            reason: saat,
          );
        }

        await periksa('pendek', menempel: false);
        tinggi.value = 2000;
        await periksa('memanjang', menempel: true);
        // 700 + pegangan 48 = 94% layar: belum cukup pendek untuk lepas.
        tinggi.value = 700;
        await periksa('sedikit memendek', menempel: true);
        tester.view.viewInsets = const FakeViewPadding(bottom: 300);
        await periksa('keyboard dibuka', menempel: true, keyboard: 300);
        // Ruangnya berubah, jadi dinilai ulang: 748 < 792.
        tester.view.resetViewInsets();
        await periksa('keyboard ditutup', menempel: false);
        tinggi.value = 2000;
        await periksa('memanjang lagi', menempel: true);
        tinggi.value = 300;
        await periksa('jauh memendek', menempel: false);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('tombol teks di dalam sheet tanpa pil; di halaman tetap pil', (
      tester,
    ) async {
      await pasang(
        tester,
        pembukaJ16(
          (_) => TextButton(onPressed: () {}, child: const Text('di sheet')),
        ),
      );
      double latar(String teks) => tester
          .widget<Material>(
            find
                .descendant(
                  of: find.widgetWithText(TextButton, teks),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color!
          .a;
      expect(latar('buka'), greaterThan(0));
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();
      expect(latar('di sheet'), 0);
    });

    testWidgets('Drawer mengambang 8 px bersudut 32 dan diam setelah terbuka '
        'penuh', (tester) async {
      await pasang(tester, const MainShell());
      await tester.pumpAndSettle();
      final rangka = tester.state<ScaffoldState>(find.byType(Scaffold).first)
        ..openDrawer();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expect(tester.widget<KacaBuram>(permukaanJ16).tenang, isFalse);
      await tester.pumpAndSettle();
      final kaca = tester.widget<KacaBuram>(permukaanJ16);
      expect(kaca.tenang, isTrue);
      expect(kaca.abaikanHalangan, isTrue);
      expect(
        (kaca.bentuk as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(AppSizes.radiusMengambang),
      );
      final kotak = tester.getRect(permukaanJ16);
      expect(kotak.left, closeTo(8, 0.5));
      expect(kotak.top, 8);
      expect(kotak.bottom, hpPortrait.height - 8);
      rangka.closeDrawer();
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });

  group('Iterasi 9 (9-J14): panel pintasan & sapaan otomatis', () {
    final sapaan = find.byKey(BannerKabar.kunciSapaan);
    final keluar = find.byKey(BannerKabar.kunciMaskot);
    final luar = find.byKey(BannerKabar.kunciLuar);
    final rumah = find.byWidgetPredicate((w) => w is RumahMaskot && w.tampil);
    final kendali = KendaliMaskot.bersama;
    const jarak = Duration(milliseconds: 16);

    const uji = PintasanMaskot(
      'Tinggal judul, lokasi, dan jadwal',
      sapaan: 'uji',
      aksi: [
        AksiPintasan(
          'Isi judul',
          Icons.edit_outlined,
          TujuanPintasan(JenisTujuan.isian, 'judul'),
        ),
        AksiPintasan(
          'Isi lokasi',
          Icons.place_outlined,
          TujuanPintasan(JenisTujuan.isian, 'lokasi'),
        ),
        AksiPintasan(
          'Isi jadwal',
          Icons.event_outlined,
          TujuanPintasan(JenisTujuan.isian, 'jadwal'),
        ),
      ],
    );

    /// Halaman berpintasan [uji]; tujuan yang dipilih dicatat ke [dipilih],
    /// bersama keadaan kartunya saat itu.
    Widget halamanJ14([List<(TujuanPintasan, bool)>? dipilih]) =>
        LingkupPintasan(
          hitung: () => uji,
          jalankan: (t) => dipilih?.add((t, kendali.kartuTerbuka)),
          child: const Scaffold(
            body: SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.pagePadding),
                  child: RumahMaskot(),
                ),
              ),
            ),
          ),
        );

    Future<void> pasangJ14(
      WidgetTester tester,
      Widget halaman, {
      Size ukuran = hpPortrait,
      double skala = 1,
      bool animasiMati = false,
      ThemeMode mode = ThemeMode.light,
    }) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      aturLayarUji(tester, ukuran);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = skala;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final kunci = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        pasangDenganProvider(
          MaterialApp(
            navigatorKey: kunci,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: mode,
            routes: {...AppRoutes.routes}..remove(AppRoutes.splash),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(disableAnimations: animasiMati),
              child: BannerKabar(navigatorKey: kunci, child: child!),
            ),
            home: halaman,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> bongkarJ14(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    NotifikasiProvider notifikasiJ14(WidgetTester tester) =>
        tester.element(find.byType(Navigator).first).read<NotifikasiProvider>();

    void kabarJ14(WidgetTester tester) => notifikasiJ14(tester).tambah(
      teks: 'Kabar uji.',
      pesan: const PesanSingkat(inti: 'Kabar uji', tentang: 'Isinya'),
      jenis: JenisNotifikasi.jadwal,
    );

    /// Seperti di main.dart, dengan catatan sapaan yang masih kosong.
    void nyalakanSapaan() {
      LingkupPintasan.sapaanDiizinkan = true;
      kendali.sudahDisapa.clear();
      addTearDown(() {
        LingkupPintasan.sapaanDiizinkan = false;
        kendali.sudahDisapa.clear();
      });
    }

    Finder diSapaan(String teks) =>
        find.descendant(of: sapaan, matching: find.text(teks));

    /// Tombol panel berlabel [label].
    Finder tombolJ14(String label) => find.ancestor(
      of: diSapaan(label),
      matching: find.byWidgetPredicate((w) => w is OutlinedButton),
    );

    testWidgets('ketuk maskot: membuka lalu menjadi kartu dalam satu gerak; '
        'tombolnya ≥ 44, di dalam kartu, di 4 ukuran × skala 1,0 & 1,3 × 2 '
        'tema; tidak menutup sendiri', (tester) async {
      for (final ukuran in ukuranRender) {
        for (final (skala, mode) in const [
          (1.0, ThemeMode.light),
          (_skalaFontBesarJ, ThemeMode.dark),
        ]) {
          final alasan = '$ukuran, skala $skala';
          await pasangJ14(
            tester,
            halamanJ14(),
            ukuran: ukuran,
            skala: skala,
            mode: mode,
          );
          await tester.tap(rumah);
          await tester.pump();
          final awal = tester.getRect(sapaan);
          expect(awal.width, closeTo(44, 0.5), reason: alasan);
          var tinggi = awal.height;
          for (var i = 0; i < 70; i++) {
            await tester.pump(jarak);
            final kotak = tester.getRect(sapaan);
            expect(kotak.left, greaterThanOrEqualTo(0), reason: '$alasan, $i');
            expect(
              kotak.right,
              lessThanOrEqualTo(ukuran.width),
              reason: '$alasan, $i',
            );
            // Satu gerak: tidak pernah berhenti sebagai kapsul lalu menutup.
            expect(kotak.height, greaterThan(tinggi - 14), reason: '$i');
            tinggi = kotak.height;
          }
          await tester.pumpAndSettle();
          final kartu = tester.getRect(sapaan);
          expect(
            kartu.width,
            closeTo(LetakPesan.lebarUntuk(ukuran, EdgeInsets.zero), 0.5),
            reason: alasan,
          );
          expect(kartu.bottom, lessThanOrEqualTo(ukuran.height));
          expect(diSapaan(uji.kalimat), findsOneWidget, reason: alasan);
          for (final a in uji.aksi) {
            final tombol = tombolJ14(a.label);
            final kotak = tester.getRect(tombol);
            expect(kotak.height, greaterThanOrEqualTo(44), reason: alasan);
            expect(kartu.contains(kotak.topLeft), isTrue, reason: alasan);
            expect(kartu.contains(kotak.bottomRight), isTrue, reason: alasan);
          }
          expect(tester.hasRunningAnimations, isFalse, reason: alasan);
          await tester.pump(BannerKabar.lamaTampil * 5);
          expect(luar, findsOneWidget, reason: alasan);
          expect(tester.takeException(), isNull, reason: alasan);
        }
      }
      await bongkarJ14(tester);
    });

    testWidgets('panel ditutup dengan empat cara; aksinya dijalankan sekali, '
        'setelah kartunya mulai menutup', (tester) async {
      final dipilih = <(TujuanPintasan, bool)>[];
      await pasangJ14(tester, halamanJ14(dipilih));
      for (final (nama, tutup) in <(String, Future<void> Function())>[
        ('ketuk di luar', () => tester.tapAt(const Offset(180, 700))),
        (
          'geser ke atas',
          () => tester.drag(diSapaan(uji.kalimat), const Offset(0, -60)),
        ),
        ('tombol kembali', () => tester.binding.handlePopRoute()),
        ('pilih aksi', () => tester.tap(diSapaan('Isi lokasi'))),
      ]) {
        await tester.tap(rumah);
        await tester.pumpAndSettle();
        expect(kendali.kartuTerbuka, isTrue, reason: nama);
        expect(dipilih, isEmpty, reason: nama);
        await tutup();
        await tester.pump();
        expect(kendali.kartuTerbuka, isFalse, reason: nama);
        await tester.pumpAndSettle();
        expect(sapaan, findsNothing, reason: nama);
        expect(keluar, findsNothing, reason: nama);
        expect(find.byType(RumahMaskot), findsOneWidget, reason: nama);
      }
      expect(dipilih, [
        (const TujuanPintasan(JenisTujuan.isian, 'lokasi'), false),
      ]);
      await bongkarJ14(tester);
    });

    testWidgets('kabar & konfirmasi menunggu sampai panelnya ditutup', (
      tester,
    ) async {
      await pasangJ14(tester, halamanJ14());
      await tester.tap(rumah);
      await tester.pumpAndSettle();
      final kartu = tester.getRect(sapaan);
      PulauAksi.dari(tester.element(rumah)).tampilkan(SirkelStrings.disimpan);
      kabarJ14(tester);
      await tester.pumpAndSettle();
      await tester.pump(BannerKabar.lamaTampil * 2);
      expect(tester.getRect(sapaan), kartu);
      expect(find.byKey(BannerKabar.kunciKartu), findsNothing);

      await tester.tapAt(const Offset(180, 700));
      await tester.pumpAndSettle();
      expect(sapaan, findsNothing);
      expect(luar, findsNothing);
      expect(find.byKey(BannerKabar.kunciKartu), findsOneWidget);
      await tester.pump(BannerKabar.lamaTampil);
      await tester.pumpAndSettle();
      expect(find.byKey(BannerKabar.kunciAksi), findsOneWidget);
      await tester.pump(AppMotion.pulauAksi);
      await tester.pumpAndSettle();
      expect(keluar, findsNothing);
      await bongkarJ14(tester);
    });

    testWidgets('halaman tanpa pintasan: hanya disapa, sesuai layarnya', (
      tester,
    ) async {
      await pasangJ14(tester, const Scaffold());
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      final belum = DummyData.jumlahNotifikasiBelumDibaca;
      expect(belum, greaterThan(0));
      for (final (rute, dibaca, kalimat) in [
        (
          AppRoutes.pengaturan,
          false,
          NotifikasiStrings.kabarBelumDibaca(belum),
        ),
        (AppRoutes.notifikasi, false, MaskotStrings.notifikasi),
        (AppRoutes.pengaturan, true, MaskotStrings.pengaturan),
        (AppRoutes.sirkelSaya, true, MaskotStrings.sirkelSaya),
        (AppRoutes.tentang, true, NotifikasiStrings.semuaSudahDibaca),
      ]) {
        if (dibaca) notifikasiJ14(tester).tandaiSemuaDibaca();
        navigator.pushNamed(rute);
        await tester.pumpAndSettle();
        await tester.tap(rumah);
        await tester.pumpAndSettle();
        expect(diSapaan(kalimat), findsOneWidget, reason: '$rute, $dibaca');
        expect(luar, findsNothing, reason: rute);
        await tester.pump(BannerKabar.lamaTampil);
        await tester.pumpAndSettle();
        expect(sapaan, findsNothing, reason: rute);
        navigator.pop();
        await tester.pumpAndSettle();
      }
      await bongkarJ14(tester);
    });

    testWidgets('mode Kurangi: panelnya langsung terbuka & langsung tertutup', (
      tester,
    ) async {
      await pasangJ14(tester, halamanJ14(), animasiMati: true);
      await tester.tap(rumah);
      await tester.pump();
      final kartu = tester.getRect(sapaan);
      expect(kartu.width, closeTo(336, 0.5));
      expect(tombolJ14('Isi judul'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(tester.getRect(sapaan), kartu);
      await tester.tapAt(const Offset(180, 700));
      await tester.pump();
      expect(sapaan, findsNothing);
      await bongkarJ14(tester);
    });

    testWidgets('sapaan otomatis: kapsul 2,5 detik, sekali untuk setiap hal; '
        'ditarik atau diketuk → panelnya', (tester) async {
      nyalakanSapaan();
      await pasangJ14(tester, halamanJ14());
      expect(sapaan, findsNothing);
      await tester.pump(AppMotion.jedaSapaan);
      await tester.pumpAndSettle();
      expect(diSapaan(uji.kalimat), findsOneWidget);
      // Kapsul, bukan kartu: halamannya tetap bisa dipakai.
      expect(luar, findsNothing);
      await tester.pump(AppMotion.sapaan);
      await tester.pumpAndSettle();
      expect(sapaan, findsNothing);

      // Tidak diulang, juga setelah halaman lain dibuka & ditutup.
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      navigator.pushNamed(AppRoutes.tentang);
      await tester.pumpAndSettle();
      navigator.pop();
      await tester.pumpAndSettle();
      await tester.pump(AppMotion.jedaSapaan * 3);
      await tester.pumpAndSettle();
      expect(sapaan, findsNothing);

      for (final tarik in const [true, false]) {
        kendali.sudahDisapa.clear();
        await pasangJ14(tester, halamanJ14());
        await tester.pump(AppMotion.jedaSapaan);
        await tester.pumpAndSettle();
        if (tarik) {
          final jari = await tester.startGesture(tester.getCenter(sapaan));
          for (var i = 0; i < 3; i++) {
            await jari.moveBy(const Offset(0, 21));
            await tester.pump(jarak);
          }
          await jari.up();
        } else {
          await tester.tap(sapaan);
        }
        await tester.pumpAndSettle();
        expect(luar, findsOneWidget, reason: '$tarik');
        await tester.pump(AppMotion.sapaan * 3);
        expect(tombolJ14('Isi lokasi'), findsOneWidget, reason: '$tarik');
      }
      await bongkarJ14(tester);
    });

    testWidgets('sapaan otomatis tidak muncul saat tur, Drawer, dialog, sheet, '
        'keyboard, pembaca layar, akun baru, ada pesan lain, atau dimatikan; '
        'setelahnya baru muncul', (tester) async {
      nyalakanSapaan();
      final pemilik = Object();
      T baca<T>() => tester.element(find.byType(Navigator).first).read<T>();
      NavigatorState navigator() =>
          tester.state<NavigatorState>(find.byType(Navigator).first);
      for (final (nama, halangi, lepas)
          in <(String, VoidCallback, VoidCallback)>[
            (
              'tur',
              () => kendali.halangi(pemilik, hanyaMenutupi: false),
              () => kendali.lepasHalangan(pemilik),
            ),
            (
              'Drawer',
              () => kendali.halangi(pemilik, hanyaMenutupi: true),
              () => kendali.lepasHalangan(pemilik),
            ),
            (
              'dialog',
              () => showDialog<void>(
                context: tester.element(rumah),
                builder: (_) => const AlertDialog(title: Text('uji')),
              ),
              () => navigator().pop(),
            ),
            (
              'sheet',
              () => showModalBottomSheet<void>(
                context: tester.element(rumah),
                builder: (_) => const SizedBox(height: 200),
              ),
              () => navigator().pop(),
            ),
            (
              'keyboard',
              () => tester.view.viewInsets = const FakeViewPadding(bottom: 300),
              () => tester.view.resetViewInsets(),
            ),
            (
              'pembaca layar',
              () => tester.platformDispatcher.accessibilityFeaturesTestValue =
                  const FakeAccessibilityFeatures(accessibleNavigation: true),
              () => tester.platformDispatcher
                  .clearAccessibilityFeaturesTestValue(),
            ),
            (
              'kabar',
              () => kabarJ14(tester),
              () => baca<NotifikasiProvider>().tutupKabar(),
            ),
            (
              'sakelar sapaan',
              () => baca<PengaturanProvider>().aturSapaanMaskot(false),
              () => baca<PengaturanProvider>().aturSapaanMaskot(true),
            ),
            (
              'maskot dimatikan',
              () => baca<PengaturanProvider>().aturMaskot(false),
              () => baca<PengaturanProvider>().aturMaskot(true),
            ),
          ]) {
        kendali.sudahDisapa.clear();
        await pasangJ14(tester, halamanJ14());
        halangi();
        await tester.pumpAndSettle();
        await tester.pump(AppMotion.jedaSapaan * 2);
        await tester.pumpAndSettle();
        expect(sapaan, findsNothing, reason: nama);
        expect(kendali.sudahDisapa, isEmpty, reason: nama);

        lepas();
        await tester.pumpAndSettle();
        // Sakelarnya ada di halaman lain: kembali dari sana memeriksa ulang.
        navigator().pushNamed(AppRoutes.tentang);
        await tester.pumpAndSettle();
        navigator().pop();
        await tester.pumpAndSettle();
        await tester.pump(AppMotion.jedaSapaan);
        await tester.pumpAndSettle();
        expect(diSapaan(uji.kalimat), findsOneWidget, reason: nama);
      }

      // Akun baru: menunggu turnya selesai.
      kendali.sudahDisapa.clear();
      await pasangJ14(tester, halamanJ14());
      kendali.halangi(pemilik, hanyaMenutupi: false);
      final auth = baca<AuthProvider>();
      final daftar = auth.daftar(
        nama: 'Uji Informatika',
        nim: '241100123',
        email: 'ti2024.uji@kampus.ac.id',
        kataSandi: 'rahasia1',
      );
      await tester.pump(const Duration(seconds: 1));
      await daftar;
      expect(auth.akunBaru, isTrue);
      for (final selesai in const [false, true]) {
        if (selesai) auth.selesaiTur();
        kendali
          ..halangi(pemilik, hanyaMenutupi: false)
          ..lepasHalangan(pemilik);
        await tester.pump();
        await tester.pump(AppMotion.jedaSapaan);
        await tester.pumpAndSettle();
        expect(sapaan, selesai ? findsOneWidget : findsNothing);
      }
      await bongkarJ14(tester);
    });

    testWidgets(
      'Detail sirkel: bentrok disapa setiap kali dibuka (9-J19); yang '
      'tidak bentrok atau sudah diikuti tidak',
      (tester) async {
        nyalakanSapaan();
        final s1 = DummyData.cariSirkel('s1')!;
        for (final (id, disapa) in const [
          ('r1', false),
          ('s1', false),
          ('s7', true),
          ('s7', true),
        ]) {
          await pasangJ14(tester, DetailSirkelScreen(sirkelId: id));
          await tester.pump(AppMotion.jedaSapaan);
          await tester.pumpAndSettle();
          expect(sapaan, disapa ? findsOneWidget : findsNothing, reason: id);
          if (!disapa) continue;
          expect(
            diSapaan(
              MaskotStrings.bentrok(
                ringkasJudul(s1.judul),
                formatJamMenit(s1.waktuMulai),
              ),
            ),
            findsOneWidget,
          );
          expect(tester.widget<MaskotSirkel>(keluar).raut, RautMaskot.cemas);
        }
        await bongkarJ14(tester);
      },
    );

    testWidgets('9-J19: dalam satu pembukaan Detail bentrok tetap sekali '
        '(halaman di atasnya, dialog, layar diputar); dibuka lagi → disapa '
        'lagi', (tester) async {
      nyalakanSapaan();
      await pasangJ14(tester, const Scaffold());
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      Future<void> buka() async {
        navigator.pushNamed(AppRoutes.detailSirkel, arguments: 's7');
        await tester.pumpAndSettle();
      }

      /// Menunggu sapaannya; true bila muncul, lalu sampai hilang lagi.
      Future<bool> disapa() async {
        await tester.pump(AppMotion.jedaSapaan);
        await tester.pumpAndSettle();
        final muncul = sapaan.evaluate().isNotEmpty;
        await tester.pump(AppMotion.sapaan);
        await tester.pumpAndSettle();
        expect(sapaan, findsNothing);
        return muncul;
      }

      await buka();
      expect(await disapa(), isTrue);
      expect(await disapa(), isFalse, reason: 'didiamkan');

      navigator.pushNamed(AppRoutes.tentang);
      await tester.pumpAndSettle();
      navigator.pop();
      await tester.pumpAndSettle();
      expect(await disapa(), isFalse, reason: 'halaman di atasnya');

      showDialog<void>(
        context: tester.element(rumah),
        builder: (_) => const AlertDialog(title: Text('uji')),
      );
      await tester.pumpAndSettle();
      navigator.pop();
      await tester.pumpAndSettle();
      expect(await disapa(), isFalse, reason: 'dialog');

      aturLayarUji(tester, hpLandscape);
      await tester.pumpAndSettle();
      expect(await disapa(), isFalse, reason: 'diputar');
      aturLayarUji(tester, hpPortrait);
      await tester.pumpAndSettle();
      expect(await disapa(), isFalse, reason: 'diputar kembali');

      for (var i = 0; i < 2; i++) {
        navigator.pop();
        await tester.pumpAndSettle();
        await buka();
        expect(await disapa(), isTrue, reason: 'dibuka lagi, $i');
      }
      await bongkarJ14(tester);
    });

    testWidgets('sesi segera mulai: disapa di Profil layar lebar; tidak di '
        'Beranda, dan tidak di ponsel yang info singkatnya menampilkannya', (
      tester,
    ) async {
      nyalakanSapaan();
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      final sebentarLagi = DateTime.now().add(const Duration(minutes: 40));
      final id = DummyData.tambahSirkel(
        mataKuliah: 'Kalkulus I',
        judul: 'Latihan Integral',
        deskripsi: 'Latihan soal integral tak tentu bersama-sama.',
        mode: ModeBelajar.online,
        lokasi: 'Google Meet',
        waktuMulai: sebentarLagi,
        kuota: 6,
        cover: AppAssets.coverKalkulus,
      ).id!;
      for (final (tab, ukuran, disapa) in const [
        (MainShell.tabBeranda, desktop, false),
        (MainShell.tabJelajah, hpPortrait, false),
        (MainShell.tabProfil, desktop, true),
        // Sesi yang sama tidak disapa lagi di layar lain.
        (MainShell.tabJelajah, desktop, false),
      ]) {
        final alasan = '$tab, $ukuran';
        await pasangJ14(
          tester,
          MainShell(key: UniqueKey(), initialIndex: tab),
          ukuran: ukuran,
        );
        await tester.pump(AppMotion.jedaSapaan);
        await tester.pumpAndSettle();
        expect(sapaan, disapa ? findsOneWidget : findsNothing, reason: alasan);
        if (!disapa) continue;
        await tester.tap(sapaan);
        await tester.pumpAndSettle();
        await tester.tap(diSapaan(MaskotStrings.lihatSesiItu));
        await tester.pumpAndSettle();
        expect(find.byType(DetailSirkelScreen), findsOneWidget);
        expect(find.text(DummyData.cariSirkel(id)!.judul), findsWidgets);
      }
      await bongkarJ14(tester);
    });

    testWidgets('keluar akun: catatan sapaannya dikosongkan, jadi akun '
        'berikutnya tetap disapa', (tester) async {
      nyalakanSapaan();
      await pasangJ14(tester, halamanJ14());
      await tester.pump(AppMotion.jedaSapaan);
      await tester.pumpAndSettle();
      expect(diSapaan(uji.kalimat), findsOneWidget);
      expect(kendali.sudahDisapa, {'uji'});
      await tester.pump(AppMotion.sapaan);
      await tester.pumpAndSettle();

      // Selama masih akun yang sama tidak diulang.
      await pasangJ14(tester, halamanJ14());
      await tester.pump(AppMotion.jedaSapaan);
      await tester.pumpAndSettle();
      expect(sapaan, findsNothing);

      tester.element(rumah).read<AuthProvider>().keluar();
      await tester.pumpAndSettle();
      expect(kendali.sudahDisapa, isEmpty);

      await pasangJ14(tester, halamanJ14());
      await tester.pump(AppMotion.jedaSapaan);
      await tester.pumpAndSettle();
      expect(diSapaan(uji.kalimat), findsOneWidget);
      await tester.pump(AppMotion.sapaan);
      await tester.pumpAndSettle();
      await bongkarJ14(tester);
    });

    testWidgets('Pengaturan: sakelar "Sapaan maskot" di bawah "Tampilkan '
        'maskot"; nonaktif & mati selama maskotnya dimatikan, pilihannya '
        'kembali', (tester) async {
      await pasangJ14(tester, const PengaturanScreen());
      SwitchListTile baris(String judul) => tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, judul),
      );
      final maskot = find.widgetWithText(
        SwitchListTile,
        PengaturanStrings.maskot,
      );
      final sakelar = find.widgetWithText(
        SwitchListTile,
        PengaturanStrings.sapaanMaskot,
      );
      expect(baris(PengaturanStrings.sapaanMaskot).value, isTrue);
      final jarakBaris =
          tester.getTopLeft(sakelar).dy - tester.getBottomLeft(maskot).dy;
      expect(jarakBaris, inInclusiveRange(0, 24));
      await ketukTerlihat(tester, maskot);
      expect(baris(PengaturanStrings.sapaanMaskot).value, isFalse);
      expect(baris(PengaturanStrings.sapaanMaskot).onChanged, isNull);
      await ketukTerlihat(tester, maskot);
      expect(baris(PengaturanStrings.sapaanMaskot).value, isTrue);
      await ketukTerlihat(tester, sakelar);
      expect(baris(PengaturanStrings.sapaanMaskot).value, isFalse);
      expect(baris(PengaturanStrings.maskot).value, isTrue);
      await bongkarJ14(tester);
    });

    // ---- 9-J20: fakta acak, dengan penyampai & larangan yang sama ----

    /// Seperti di main.dart; jeda acaknya selalu yang terpendek (60 detik).
    void nyalakanFakta() {
      JadwalFakta.diizinkan = true;
      JadwalFakta.pengacak = () => _AcakTetap((_) => 0);
      addTearDown(() {
        JadwalFakta.diizinkan = false;
        JadwalFakta.pengacak = math.Random.new;
      });
    }

    /// Fakta yang sedang tampil; null = tidak ada.
    FaktaMaskot? faktaKini() {
      for (final f in FaktaMaskot.semua) {
        if (diSapaan(f.ringkas).evaluate().isNotEmpty) return f;
      }
      return null;
    }

    /// Mendiamkan layarnya sampai ada fakta, paling lama [detik]; null = tidak
    /// muncul.
    Future<FaktaMaskot?> tungguFakta(WidgetTester tester, int detik) async {
      for (var i = 0; i < detik; i++) {
        await tester.pump(const Duration(seconds: 1));
        if (sapaan.evaluate().isNotEmpty) return faktaKini();
      }
      return null;
    }

    /// Halaman kecil bernama route Beranda, tempat fakta boleh tampil.
    Future<void> pasangJ20(
      WidgetTester tester, {
      bool animasiMati = false,
    }) async {
      await pasangJ14(tester, const Scaffold(), animasiMati: animasiMati);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<void>(
              settings: const RouteSettings(name: AppRoutes.home),
              builder: (_) => halamanJ14(),
            ),
          );
      await tester.pumpAndSettle();
    }

    testWidgets('9-J20: jadwalnya: 20 detik sejak masuk & 8 detik diam, lalu '
        'jeda acak 60–150 detik, 5 menit setelah digeser; belum boleh → '
        'ditanya lagi; berhenti tanpa sisa Timer', (tester) async {
      nyalakanFakta();
      var dipanggil = 0;
      var boleh = true;
      var acak = 0;
      final jadwal = JadwalFakta(
        sampaikan: () {
          dipanggil++;
          return boleh;
        },
        acak: _AcakTetap((maks) => acak < 0 ? maks - 1 : acak),
      );
      addTearDown(jadwal.berhenti);
      Future<void> tunggu(int detik) => tester.pump(Duration(seconds: detik));

      await tester.pumpWidget(const SizedBox.expand());
      jadwal
        ..mulai()
        ..mulai();
      await tunggu(19);
      expect(dipanggil, 0);
      await tunggu(1);
      expect(dipanggil, 1);

      // Jedanya dihitung sejak faktanya pergi: acak, 60 sampai 150 detik.
      for (final (nilai, jeda) in const [(0, 60), (30, 90), (-1, 150)]) {
        acak = nilai;
        final sebelum = dipanggil;
        await tunggu(200);
        expect(dipanggil, sebelum, reason: 'belum selesai');
        jadwal.selesai();
        await tunggu(jeda - 1);
        expect(dipanggil, sebelum, reason: '$jeda');
        await tunggu(1);
        expect(dipanggil, sebelum + 1, reason: '$jeda');
      }

      jadwal.selesai(digeser: true);
      await tunggu(299);
      expect(dipanggil, 4);
      await tunggu(1);
      expect(dipanggil, 5);

      // Disentuh: menunggu 8 detik lagi sejak sentuhannya.
      acak = 0;
      jadwal.selesai();
      await tunggu(58);
      await tester.tapAt(const Offset(100, 100));
      await tunggu(7);
      expect(dipanggil, 5);
      await tunggu(1);
      expect(dipanggil, 6);

      // Belum boleh: ditanya lagi setiap 8 detik, sampai boleh.
      boleh = false;
      jadwal.selesai();
      await tunggu(60);
      expect(dipanggil, 7);
      await tunggu(8);
      expect(dipanggil, 8);
      boleh = true;
      await tunggu(8);
      expect(dipanggil, 9);
      await tunggu(30);
      expect(dipanggil, 9);

      jadwal
        ..selesai()
        ..berhenti();
      await tunggu(400);
      expect(dipanggil, 9);
    });

    testWidgets('9-J20: di keempat tab & Sirkel saya; tidak di Detail, '
        'Pembaca, form, atau halaman lain; di test mati bawaan', (
      tester,
    ) async {
      expect(JadwalFakta.diizinkan, isFalse);
      await pasangJ20(tester);
      expect(await tungguFakta(tester, 60), isNull);

      nyalakanFakta();
      await pasangJ14(tester, const Scaffold());
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      )..pushNamed(AppRoutes.home);
      await tester.pumpAndSettle();
      final shell = tester.state<MainShellState>(find.byType(MainShell));
      final terlihat = <FaktaMaskot>{};
      Future<void> muncul(String alasan, int detik) async {
        final fakta = await tungguFakta(tester, detik);
        expect(fakta, isNotNull, reason: alasan);
        expect(terlihat.add(fakta!), isTrue, reason: alasan);
        await tester.pump(AppMotion.fakta);
        await tester.pumpAndSettle();
        expect(sapaan, findsNothing, reason: alasan);
        expect(keluar, findsNothing, reason: alasan);
      }

      for (final tab in const [
        MainShell.tabBeranda,
        MainShell.tabJelajah,
        MainShell.tabMateri,
        MainShell.tabProfil,
      ]) {
        shell.pindahTab(tab);
        await tester.pumpAndSettle();
        await muncul('tab $tab', 75);
      }
      for (final (rute, argumen) in <(String, Object?)>[
        (AppRoutes.detailSirkel, 's4'),
        (
          AppRoutes.pembacaMateri,
          PembacaMateriArgumen(DummyData.semuaMateri.first.id),
        ),
        (AppRoutes.pengajuanMentor, null),
        (AppRoutes.pengaturan, null),
      ]) {
        // Yang berikutnya menggantikan, jadi Beranda tidak sempat di depan.
        if (rute == AppRoutes.detailSirkel) {
          navigator.pushNamed(rute, arguments: argumen);
        } else {
          navigator.pushReplacementNamed(rute, arguments: argumen);
        }
        await tester.pumpAndSettle();
        expect(await tungguFakta(tester, 90), isNull, reason: rute);
      }
      navigator.pushReplacementNamed(AppRoutes.sirkelSaya);
      await tester.pumpAndSettle();
      await muncul('Sirkel saya', 10);
      await bongkarJ14(tester);
    });

    testWidgets('9-J20: kapsulnya 5 detik dengan ikon lampu & raut senang, '
        'berikutnya paling cepat 60 detik; digeser ke atas → 5 menit', (
      tester,
    ) async {
      nyalakanFakta();
      await pasangJ20(tester);
      final pertama = await tungguFakta(tester, 21);
      expect(pertama, isNotNull);
      await tester.pump(const Duration(seconds: 1));
      expect(luar, findsNothing);
      expect(tester.widget<MaskotSirkel>(keluar).raut, RautMaskot.senang);
      expect(
        find.descendant(
          of: sapaan,
          matching: find.byIcon(Icons.lightbulb_outline),
        ),
        findsOneWidget,
      );
      await tester.pump(const Duration(milliseconds: 2500));
      expect(diSapaan(pertama!.ringkas), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(sapaan, findsNothing);
      expect(tester.hasRunningAnimations, isFalse);

      expect(await tungguFakta(tester, 55), isNull);
      final kedua = await tungguFakta(tester, 10);
      expect(kedua, isNotNull);
      expect(kedua, isNot(pertama));
      await tester.pumpAndSettle();
      await tester.drag(sapaan, const Offset(0, -60));
      await tester.pumpAndSettle();
      expect(sapaan, findsNothing);
      expect(await tungguFakta(tester, 290), isNull);
      expect(await tungguFakta(tester, 15), isNotNull);
      await bongkarJ14(tester);
    });

    testWidgets('9-J20: ditarik atau diketuk → kartu berisi teks lengkapnya; '
        '"Satu lagi" mengganti isinya tanpa menutup, dan semua fakta tampil '
        'sekali', (tester) async {
      nyalakanFakta();
      for (final (tarik, animasiMati) in const [(true, false), (false, true)]) {
        final alasan = 'tarik $tarik, animasi mati $animasiMati';
        await pasangJ20(tester, animasiMati: animasiMati);
        var fakta = (await tungguFakta(tester, 21))!;
        await tester.pumpAndSettle();
        expect(diSapaan(fakta.lengkap), findsNothing, reason: alasan);
        if (tarik) {
          final jari = await tester.startGesture(tester.getCenter(sapaan));
          for (var i = 0; i < 3; i++) {
            await jari.moveBy(const Offset(0, 21));
            await tester.pump(jarak);
          }
          await jari.up();
        } else {
          await tester.tap(sapaan);
        }
        await tester.pumpAndSettle();
        expect(luar, findsOneWidget, reason: alasan);
        // Tidak menutup sendiri.
        await tester.pump(AppMotion.fakta * 4);
        final terlihat = {fakta};
        for (var i = 1; i < FaktaMaskot.semua.length; i++) {
          expect(diSapaan(fakta.lengkap), findsOneWidget, reason: alasan);
          await tester.tap(diSapaan(MaskotStrings.satuLagi));
          for (var j = 0; j < 40; j++) {
            await tester.pump(jarak);
            expect(luar, findsOneWidget, reason: '$alasan, $i, $j');
            expect(
              tester.getSize(sapaan).height,
              greaterThan(LetakPesan.tinggiDuaBaris * 2),
              reason: '$alasan, $i, $j',
            );
          }
          await tester.pumpAndSettle();
          expect(diSapaan(fakta.lengkap), findsNothing, reason: alasan);
          fakta = faktaKini()!;
          expect(terlihat.add(fakta), isTrue, reason: alasan);
        }
        expect(tester.hasRunningAnimations, isFalse, reason: alasan);

        await tester.tapAt(const Offset(180, 700));
        await tester.pumpAndSettle();
        expect(sapaan, findsNothing, reason: alasan);
        expect(keluar, findsNothing, reason: alasan);
        expect(tester.hasRunningAnimations, isFalse, reason: alasan);
        expect(tester.takeException(), isNull, reason: alasan);
      }
      await bongkarJ14(tester);
    });

    testWidgets('9-J20: prioritasnya paling rendah: kabar & sapaan otomatis '
        'mengganti kapsulnya; selama kartunya terbuka mereka menunggu', (
      tester,
    ) async {
      nyalakanFakta();
      await pasangJ20(tester);
      expect(await tungguFakta(tester, 21), isNotNull);
      kabarJ14(tester);
      await tester.pumpAndSettle();
      expect(sapaan, findsNothing);
      expect(find.byKey(BannerKabar.kunciKartu), findsOneWidget);
      await tester.pump(BannerKabar.lamaTampil);
      await tester.pumpAndSettle();
      expect(keluar, findsNothing);
      // Yang disela tidak diulang; jedanya tetap berlaku.
      expect(await tungguFakta(tester, 45), isNull);

      expect(await tungguFakta(tester, 20), isNotNull);
      await tester.pumpAndSettle();
      await tester.tap(sapaan);
      await tester.pumpAndSettle();
      kabarJ14(tester);
      await tester.pumpAndSettle();
      expect(luar, findsOneWidget);
      expect(find.byKey(BannerKabar.kunciKartu), findsNothing);
      await tester.tapAt(const Offset(180, 700));
      await tester.pumpAndSettle();
      expect(find.byKey(BannerKabar.kunciKartu), findsOneWidget);
      await tester.pump(BannerKabar.lamaTampil);
      await tester.pumpAndSettle();

      nyalakanSapaan();
      kendali.sudahDisapa.add('uji');
      await pasangJ20(tester);
      expect(await tungguFakta(tester, 21), isNotNull);
      kendali.sudahDisapa.clear();
      await tester.pump(AppMotion.jedaSapaan);
      await tester.pumpAndSettle();
      expect(faktaKini(), isNull);
      expect(diSapaan(uji.kalimat), findsOneWidget);
      await tester.pump(AppMotion.sapaan);
      await tester.pumpAndSettle();
      expect(keluar, findsNothing);
      await bongkarJ14(tester);
    });

    testWidgets('9-J20: fakta tidak muncul saat tur, Drawer, dialog, sheet, '
        'keyboard, pembaca layar, sakelarnya mati, maskot dimatikan, akun '
        'baru, atau belum masuk; setelahnya baru muncul', (tester) async {
      nyalakanFakta();
      final pemilik = Object();
      T baca<T>() => tester.element(find.byType(Navigator).first).read<T>();
      NavigatorState navigator() =>
          tester.state<NavigatorState>(find.byType(Navigator).first);
      for (final (nama, halangi, lepas)
          in <(String, VoidCallback, VoidCallback)>[
            (
              'tur',
              () => kendali.halangi(pemilik, hanyaMenutupi: false),
              () => kendali.lepasHalangan(pemilik),
            ),
            (
              'Drawer',
              () => kendali.halangi(pemilik, hanyaMenutupi: true),
              () => kendali.lepasHalangan(pemilik),
            ),
            (
              'dialog',
              () => showDialog<void>(
                context: tester.element(rumah),
                builder: (_) => const AlertDialog(title: Text('uji')),
              ),
              () => navigator().pop(),
            ),
            (
              'sheet',
              () => showModalBottomSheet<void>(
                context: tester.element(rumah),
                builder: (_) => const SizedBox(height: 200),
              ),
              () => navigator().pop(),
            ),
            (
              'keyboard',
              () => tester.view.viewInsets = const FakeViewPadding(bottom: 300),
              () => tester.view.resetViewInsets(),
            ),
            (
              'pembaca layar',
              () => tester.platformDispatcher.accessibilityFeaturesTestValue =
                  const FakeAccessibilityFeatures(accessibleNavigation: true),
              () => tester.platformDispatcher
                  .clearAccessibilityFeaturesTestValue(),
            ),
            (
              'sakelar sapaan',
              () => baca<PengaturanProvider>().aturSapaanMaskot(false),
              () => baca<PengaturanProvider>().aturSapaanMaskot(true),
            ),
            (
              'maskot dimatikan',
              () => baca<PengaturanProvider>().aturMaskot(false),
              () => baca<PengaturanProvider>().aturMaskot(true),
            ),
          ]) {
        await pasangJ20(tester);
        halangi();
        await tester.pumpAndSettle();
        expect(await tungguFakta(tester, 40), isNull, reason: nama);
        lepas();
        await tester.pumpAndSettle();
        expect(await tungguFakta(tester, 10), isNotNull, reason: nama);
      }

      await pasangJ20(tester);
      final auth = baca<AuthProvider>();
      final daftar = auth.daftar(
        nama: 'Uji Informatika',
        nim: '241100123',
        email: 'ti2024.uji@kampus.ac.id',
        kataSandi: 'rahasia1',
      );
      await tester.pump(const Duration(seconds: 1));
      await daftar;
      expect(auth.akunBaru, isTrue);
      expect(await tungguFakta(tester, 40), isNull);
      auth.selesaiTur();
      expect(await tungguFakta(tester, 10), isNotNull);
      await tester.pump(AppMotion.fakta);
      await tester.pumpAndSettle();
      auth.keluar();
      await tester.pumpAndSettle();
      expect(await tungguFakta(tester, 200), isNull);
      await bongkarJ14(tester);
    });

    // ---- 9-J22: suara pesan-pesan yang sama, lewat perekam panggilan ----

    test('9-J22: setiap suara punya WAV PCM 16-bit mono 44,1 kHz ≤ 1,2 detik, '
        'terdaftar di pubspec; nama kanalnya sama di sisi Android', () {
      final berkas = {
        for (final f in Directory(Suara.folder).listSync().whereType<File>())
          f.uri.pathSegments.last,
      };
      expect(berkas, {for (final n in NadaSuara.values) '${n.berkas}.wav'});
      expect(berkas, hasLength(17));
      for (final nada in NadaSuara.values) {
        final isi = File(nada.aset).readAsBytesSync();
        // Kepala WAV: angka 16-bit, byte terkecil lebih dulu.
        int angka(int letak) => isi[letak] + (isi[letak + 1] << 8);
        final alasan = nada.berkas;
        expect(String.fromCharCodes(isi, 0, 4), 'RIFF', reason: alasan);
        expect(angka(20), 1, reason: '$alasan: PCM');
        expect(angka(22), 1, reason: '$alasan: mono');
        expect(angka(24), 44100, reason: alasan);
        expect(angka(34), 16, reason: '$alasan: 16-bit');
        expect(isi.length / (44100 * 2), lessThan(1.2), reason: alasan);
      }
      expect(
        File('pubspec.yaml').readAsStringSync(),
        contains('- ${Suara.folder}'),
      );
      final android = File(
        'android/app/src/main/kotlin/com/sirkelkomting/sirkel_mobile/'
        'MainActivity.kt',
      ).readAsStringSync();
      expect(android, contains('"${Suara.kanal.name}"'));
      expect(android, contains('getLookupKeyForAsset("assets/suara")'));
      expect(android, contains('"putar"'));
    });

    testWidgets('9-J22: di test mati bawaan; paling banyak satu suara per 150 '
        'ms, yang terlalu cepat dilewati, bukan diantrekan', (tester) async {
      expect(Suara.diizinkan, isFalse);
      final suara = nyalakanSuara(tester);
      Suara.diizinkan = false;
      Suara.putar(NadaSuara.berhasil);
      expect(suara, isEmpty);

      Suara.diizinkan = true;
      Suara.putar(NadaSuara.muncul);
      Suara.putar(NadaSuara.berhasil);
      await tester.pump(Suara.jarak - const Duration(milliseconds: 1));
      Suara.putar(NadaSuara.berhasil);
      expect(ambilSuara(suara), ['muncul']);
      await tester.pump(const Duration(milliseconds: 1));
      Suara.putar(NadaSuara.peringatan);
      await tester.pump(Suara.jarak * 4);
      expect(ambilSuara(suara), ['peringatan']);

      // Jam HP dimundurkan: tidak diam sampai jamnya terkejar.
      final dulu = tester.binding.clock.now().subtract(const Duration(days: 1));
      Suara.jam = () => dulu;
      Suara.putar(NadaSuara.berhasil);
      expect(ambilSuara(suara), ['berhasil']);
    });

    testWidgets('9-J22: diam tanpa galat: sakelar mati, aplikasi tidak di '
        'depan, dan sisi Android yang gagal atau tidak ada; pembaca layar '
        'hanya peringatan & berhasil', (tester) async {
      final suara = nyalakanSuara(tester);
      Future<List<String>> semua() async {
        for (final nada in NadaSuara.values) {
          Suara.putar(nada);
          await tester.pump(Suara.jarak);
        }
        return ambilSuara(suara);
      }

      final lengkap = [for (final n in NadaSuara.values) n.berkas];
      expect(await semua(), lengkap);

      Suara.nyala = false;
      expect(await semua(), isEmpty);
      Suara.nyala = true;

      Future<void> keadaanAplikasi(AppLifecycleState keadaan) =>
          tester.binding.defaultBinaryMessenger.handlePlatformMessage(
            SystemChannels.lifecycle.name,
            const StringCodec().encodeMessage('$keadaan'),
            (_) {},
          );
      for (final keadaan in const [
        AppLifecycleState.inactive,
        AppLifecycleState.paused,
      ]) {
        await keadaanAplikasi(keadaan);
        expect(await semua(), isEmpty, reason: '$keadaan');
      }
      await keadaanAplikasi(AppLifecycleState.resumed);
      expect(await semua(), lengkap);

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(accessibleNavigation: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      expect(await semua(), ['berhasil', 'peringatan']);
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();

      final pengirim = tester.binding.defaultBinaryMessenger;
      pengirim.setMockMethodCallHandler(
        Suara.kanal,
        (_) async => throw PlatformException(code: 'uji'),
      );
      await semua();
      expect(tester.takeException(), isNull);
      // Balasan kosong = tidak ada yang mendengarkan kanalnya.
      pengirim.setMockMessageHandler(Suara.kanal.name, (_) async => null);
      await semua();
      expect(tester.takeException(), isNull);
    });

    testWidgets('9-J22: platform selain Android → diam', (tester) async {
      final suara = nyalakanSuara(tester);
      for (final nada in NadaSuara.values) {
        Suara.putar(nada);
        await tester.pump(Suara.jarak);
      }
      expect(suara, isEmpty);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    // ---- 9-J23: suara pesan mengikuti geraknya ----

    const satuFrameJ23 = Duration(milliseconds: 16);

    /// Suara (nama & saatnya, ms) selama [lama] sejak dipanggil, frame demi
    /// frame. Gerak yang baru dimulai berangkat pada frame pertamanya.
    Future<List<(String, int)>> rekamJ23(
      WidgetTester tester,
      List<PanggilanSuara> suara, [
      Duration lama = const Duration(milliseconds: 1300),
    ]) async {
      final mulai = tester.binding.clock.now();
      await tester.pump();
      while (tester.binding.clock.now().difference(mulai) < lama) {
        await tester.pump(satuFrameJ23);
      }
      final hasil = [
        for (final (nama, saat) in suara)
          (nama, saat.difference(mulai).inMilliseconds),
      ];
      suara.clear();
      return hasil;
    }

    /// Nama & urutannya sama, dan masing-masing paling lambat satu frame setelah
    /// saatnya. [mulaiTimer] = sejak saat ini (ms) geraknya dimulai Timer, yang
    /// bisa jatuh di antara dua frame.
    void cocokJ23(
      List<(String, int)> hasil,
      List<(String, int)> harapan, {
      required String alasan,
      int? mulaiTimer,
    }) {
      expect(
        [for (final (nama, _) in hasil) nama],
        [for (final (nama, _) in harapan) nama],
        reason: alasan,
      );
      final frame = satuFrameJ23.inMilliseconds;
      for (final (i, (nama, saat)) in harapan.indexed) {
        final dariTimer = mulaiTimer != null && saat > mulaiTimer;
        expect(
          hasil[i].$2 - saat,
          inInclusiveRange(0, dariTimer ? frame * 2 : frame),
          reason: '$alasan: $nama',
        );
      }
    }

    /// 9-J25: [dasar] = ms pada kecepatan dasar → ms di layar.
    int msJ23(num dasar) => (dasar * AppMotion.pengaliMaskot).floor();

    final membukaJ23 = [('lompat', msJ23(80)), ('buka', msJ23(345))];
    final membukaKabarJ23 = [...membukaJ23, ('kabar', msJ23(480))];
    final menutupJ23 = [('tutup', msJ23(50)), ('mendarat', msJ23(460))];

    /// Lama [tampil] pesan yang datang lewat [gerak] (ms): waktu membacanya
    /// tetap, jadi ditambah selisih geraknya (9-J25).
    int tampilJ23(Duration tampil, [Duration gerak = AppMotion.pulau]) =>
        (tampil + AppMotion.selisihMaskot(gerak)).inMilliseconds;

    /// [harapan] digeser [ms] kemudian.
    List<(String, int)> geserJ23(List<(String, int)> harapan, int ms) => [
      for (final (nama, saat) in harapan) (nama, saat + ms),
    ];

    /// Sampai semua pesannya pergi dan tidak ada gerak yang tersisa.
    Future<void> habiskanJ23(
      WidgetTester tester,
      List<PanggilanSuara> suara,
    ) async {
      await tester.pump(BannerKabar.lamaTampil);
      await tester.pumpAndSettle();
      expect(keluar, findsNothing);
      suara.clear();
    }

    test('9-J23: saatnya sama dengan geraknya: maskot baru melompat, kapsul '
        'baru melebar & menyusut, dan ikon baru muncul tepat setelahnya', () {
      final lama = TahapPesan.msDasar(AppMotion.pulau);
      expect(TahapPesan.mulaiLompat * lama, closeTo(80, 1e-9));
      expect(TahapPesan.mulaiLebar * lama, closeTo(345, 1e-9));
      expect(TahapPesan.mulaiIkon * lama, closeTo(480, 1e-9));
      expect(
        TahapPesan.mulaiSusut * TahapPesan.msDasar(AppMotion.pulauTutup),
        closeTo(50, 1e-9),
      );
      for (final (saat, nilai) in <(double, double Function(TahapPesan))>[
        (TahapPesan.mulaiLompat, (t) => t.pindah),
        (TahapPesan.mulaiLebar, (t) => t.lebar),
        (TahapPesan.mulaiIkon, (t) => t.ikon),
      ]) {
        expect(nilai(TahapPesan.buka(saat - 0.01)), 0, reason: '$saat');
        expect(
          nilai(TahapPesan.buka(saat + 0.03)),
          greaterThan(0),
          reason: '$saat',
        );
      }
      expect(TahapPesan.tutup(TahapPesan.mulaiSusut - 0.01).lebar, 1);
      expect(TahapPesan.tutup(TahapPesan.mulaiSusut + 0.05).lebar, lessThan(1));
    });

    testWidgets('9-J23: ketuk maskot, simpan, dan salin tautan: melompat, '
        'membuka, menutup, mendarat, masing-masing sekali, tanpa nada', (
      tester,
    ) async {
      final pengirim = tester.binding.defaultBinaryMessenger
        ..setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
      addTearDown(
        () => pengirim.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      final suara = nyalakanSuara(tester);
      await pasangJ14(tester, halamanJ14());
      expect(suara, isEmpty);

      await tester.tap(rumah);
      cocokJ23(await rekamJ23(tester, suara), membukaJ23, alasan: 'panel');
      await tester.tapAt(const Offset(180, 700));
      cocokJ23(await rekamJ23(tester, suara), menutupJ23, alasan: 'panel');
      expect(sapaan, findsNothing);

      final tutup = tampilJ23(AppMotion.pulauAksi);
      for (final (nama, tampilkan) in <(String, VoidCallback)>[
        (
          'simpan',
          () =>
              PulauAksi.dari(tester.element(rumah))
                  .tampilkan(SirkelStrings.disimpan, hati: true),
        ),
        ('salin tautan', () => salinTautanSirkel(tester.element(rumah), 's4')),
      ]) {
        tampilkan();
        // Clipboard dijawab lewat microtask; jamnya belum bergerak.
        await tester.idle();
        cocokJ23(
          await rekamJ23(tester, suara, const Duration(seconds: 4)),
          [...membukaJ23, ...geserJ23(menutupJ23, tutup)],
          alasan: nama,
          mulaiTimer: tutup,
        );
        await tester.pumpAndSettle();
        expect(suara, isEmpty, reason: nama);
      }
      await bongkarJ14(tester);
    });

    testWidgets('9-J23: hanya kabar & lencana yang bernada, saat ikonnya '
        'muncul; lencana karena menyimpan bernada saat ia menggantikan '
        'konfirmasinya', (tester) async {
      final suara = nyalakanSuara(tester);
      await pasangJ14(tester, halamanJ14());
      final tutup = tampilJ23(BannerKabar.lamaTampil);
      void tambah(JenisNotifikasi jenis, {bool karenaAksi = false}) =>
          notifikasiJ14(tester).tambah(
            teks: 'Kabar uji.',
            pesan: const PesanSingkat(inti: 'Kabar uji', tentang: 'Isinya'),
            jenis: jenis,
            karenaAksi: karenaAksi,
          );

      for (final jenis in const [
        JenisNotifikasi.jadwal,
        JenisNotifikasi.lencana,
      ]) {
        tambah(jenis);
        cocokJ23(
          await rekamJ23(tester, suara, const Duration(seconds: 5)),
          [...membukaKabarJ23, ...geserJ23(menutupJ23, tutup)],
          alasan: '$jenis',
          mulaiTimer: tutup,
        );
        await tester.pumpAndSettle();
      }

      tambah(JenisNotifikasi.lencana, karenaAksi: true);
      PulauAksi.dari(tester.element(rumah))
          .tampilkan(SirkelStrings.disimpan, hati: true);
      final ganti = tampilJ23(AppMotion.pulauAksi);
      cocokJ23(
        await rekamJ23(tester, suara, const Duration(seconds: 8)),
        [
          ...membukaJ23,
          ('kabar', ganti),
          ...geserJ23(
            menutupJ23,
            ganti + tampilJ23(BannerKabar.lamaTampil, AppMotion.gantiPesan),
          ),
        ],
        alasan: 'simpan lalu lencana',
        mulaiTimer: ganti,
      );
      await tester.pumpAndSettle();
      await bongkarJ14(tester);
    });

    testWidgets('9-J23: fakta & sapaan otomatis tanpa nada; "Satu lagi" '
        'melompat sekali; membuka kartunya diam', (tester) async {
      final suara = nyalakanSuara(tester);
      nyalakanFakta();
      await pasangJ20(tester);
      expect(await tungguFakta(tester, 21), isNotNull);
      cocokJ23(await rekamJ23(tester, suara), membukaJ23, alasan: 'fakta');
      await tester.tap(sapaan);
      expect(await rekamJ23(tester, suara), isEmpty);
      await tester.tap(diSapaan(MaskotStrings.satuLagi));
      cocokJ23(await rekamJ23(tester, suara), const [
        ('lompat', 0),
      ], alasan: 'Satu lagi');
      await tester.tapAt(const Offset(180, 700));
      cocokJ23(await rekamJ23(tester, suara), menutupJ23, alasan: 'fakta');

      nyalakanSapaan();
      await pasangJ14(tester, halamanJ14());
      suara.clear();
      await tester.pump(AppMotion.jedaSapaan);
      final hasil = await rekamJ23(tester, suara, AppMotion.sapaan ~/ 2);
      expect([for (final (nama, _) in hasil) nama], ['lompat', 'buka']);
      await tester.pump(AppMotion.sapaan);
      await tester.pumpAndSettle();
      expect(ambilSuara(suara), ['tutup', 'mendarat']);
      await bongkarJ14(tester);
    });

    testWidgets('9-J23: ditutup di tengah gerak membukanya: hanya yang '
        'benar-benar terjadi yang berbunyi', (tester) async {
      final suara = nyalakanSuara(tester);
      await pasangJ14(tester, halamanJ14());
      for (final (saat, membuka, menutup)
          in <(int, List<String>, List<(String, int)>)>[
            // Maskotnya belum melompat: tidak ada yang pulang.
            (msJ23(48), [], []),
            // Di udara: ia langsung berbalik.
            (msJ23(208), ['lompat'], [('mendarat', msJ23(230))]),
            // Lingkarannya sudah berbingkai, tetapi belum melebar.
            (msJ23(320), ['lompat'], [('mendarat', msJ23(460))]),
            (msJ23(400), ['lompat', 'buka'], menutupJ23),
          ]) {
        kabarJ14(tester);
        final awal = await rekamJ23(
          tester,
          suara,
          Duration(milliseconds: saat),
        );
        expect(
          [for (final (nama, _) in awal) nama],
          membuka,
          reason: '$saat ms',
        );
        notifikasiJ14(tester).tutupKabar();
        cocokJ23(await rekamJ23(tester, suara), menutup, alasan: '$saat ms');
        expect(keluar, findsNothing, reason: '$saat ms');
      }
      await bongkarJ14(tester);
    });

    testWidgets('9-J23: dilempar ke atas: porsi waktunya sama; yang mengantre '
        'membuka sendiri setelah maskotnya mendarat', (tester) async {
      final suara = nyalakanSuara(tester);
      await pasangJ14(tester, halamanJ14());
      final kartu = find.byKey(BannerKabar.kunciKartu);
      final porsi =
          AppMotion.pulauLempar.inMilliseconds /
          AppMotion.pulauTutup.inMilliseconds;

      kabarJ14(tester);
      await rekamJ23(tester, suara);
      await tester.drag(kartu, const Offset(0, -60));
      cocokJ23(await rekamJ23(tester, suara), [
        ('tutup', msJ23(50 * porsi)),
        ('mendarat', AppMotion.pulauLempar.inMilliseconds),
      ], alasan: 'dilempar');
      expect(kartu, findsNothing);

      kabarJ14(tester);
      kabarJ14(tester);
      await rekamJ23(tester, suara);
      await tester.drag(kartu, const Offset(0, -60));
      final hasil = await rekamJ23(
        tester,
        suara,
        const Duration(milliseconds: 1800),
      );
      expect(
        [for (final (nama, _) in hasil) nama],
        ['tutup', 'mendarat', 'lompat', 'buka', 'kabar'],
      );
      await habiskanJ23(tester, suara);
      await bongkarJ14(tester);
    });

    testWidgets('9-J23: isinya diganti tanpa menutup: "kabar" untuk kabar, '
        '"lompat" untuk yang lain, sekali, juga di tengah membuka', (
      tester,
    ) async {
      final suara = nyalakanSuara(tester);
      await pasangJ14(tester, halamanJ14());
      void konfirmasi() =>
          PulauAksi.dari(tester.element(rumah))
              .tampilkan(SirkelStrings.disimpan);

      konfirmasi();
      await rekamJ23(tester, suara);
      konfirmasi();
      cocokJ23(await rekamJ23(tester, suara), const [
        ('lompat', 0),
      ], alasan: 'konfirmasi berikutnya');
      kabarJ14(tester);
      cocokJ23(await rekamJ23(tester, suara), const [
        ('kabar', 0),
      ], alasan: 'kabar');
      await habiskanJ23(tester, suara);

      // Belum melebar saat diganti: kapsulnya tetap berbunyi saat melebar, dan
      // kabarnya tidak dua kali.
      konfirmasi();
      // Kelipatan satu frame, jadi saatnya tepat.
      const sela = 272;
      cocokJ23(
        await rekamJ23(tester, suara, const Duration(milliseconds: sela)),
        [('lompat', msJ23(80))],
        alasan: 'sebelum diganti',
      );
      kabarJ14(tester);
      cocokJ23(await rekamJ23(tester, suara), [
        ('kabar', 0),
        ('buka', msJ23(345) - sela),
      ], alasan: 'diganti di tengah membuka');
      await habiskanJ23(tester, suara);
      await bongkarJ14(tester);
    });

    testWidgets('9-J23: kabar yang ditahan dialog menghilang & tampil lagi '
        'tanpa suara, juga setelah ada konfirmasi di antaranya', (
      tester,
    ) async {
      final suara = nyalakanSuara(tester);
      await pasangJ14(tester, halamanJ14());
      final kartu = find.byKey(BannerKabar.kunciKartu);
      for (final diselingi in const [false, true]) {
        final alasan = 'diselingi $diselingi';
        kabarJ14(tester);
        cocokJ23(
          await rekamJ23(tester, suara),
          membukaKabarJ23,
          alasan: alasan,
        );
        final notifikasi = notifikasiJ14(tester)..tahanKabar();
        expect(await rekamJ23(tester, suara), isEmpty, reason: alasan);
        expect(kartu, findsNothing, reason: alasan);
        if (diselingi) {
          PulauAksi.dari(tester.element(rumah))
              .tampilkan(SirkelStrings.disimpan);
          cocokJ23(await rekamJ23(tester, suara), membukaJ23, alasan: alasan);
        }
        notifikasi.lepasKabar();
        expect(await rekamJ23(tester, suara), isEmpty, reason: alasan);
        expect(kartu, findsOneWidget, reason: alasan);
        // Menutupnya sendiri berbunyi seperti biasa.
        notifikasi.tutupKabar();
        cocokJ23(await rekamJ23(tester, suara), menutupJ23, alasan: alasan);
      }
      await bongkarJ14(tester);
    });

    testWidgets('9-J23: rumah tidak terlihat → tanpa "mendarat"; maskot '
        'dimatikan → tanpa "lompat" & "mendarat"', (tester) async {
      final suara = nyalakanSuara(tester);
      await pasangJ14(tester, halamanJ14());
      final hanyaTutup = [('tutup', msJ23(50))];
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      showDialog<void>(
        context: tester.element(rumah),
        builder: (_) => const AlertDialog(title: Text('uji')),
      );
      await tester.pumpAndSettle();
      kabarJ14(tester);
      cocokJ23(
        await rekamJ23(tester, suara),
        membukaKabarJ23,
        alasan: 'rumah tertutup',
      );
      notifikasiJ14(tester).tutupKabar();
      cocokJ23(
        await rekamJ23(tester, suara),
        hanyaTutup,
        alasan: 'rumah tertutup',
      );
      navigator.pop();
      await tester.pumpAndSettle();

      navigator.context.read<PengaturanProvider>().aturMaskot(false);
      await tester.pumpAndSettle();
      kabarJ14(tester);
      // Tanpa lompatan, geraknya berangkat dari saat kacanya hadir (150 ms).
      cocokJ23(await rekamJ23(tester, suara), [
        ('buka', msJ23(345 - 150)),
        ('kabar', msJ23(480 - 150)),
      ], alasan: 'maskot dimatikan');
      notifikasiJ14(tester).tutupKabar();
      cocokJ23(
        await rekamJ23(tester, suara),
        hanyaTutup,
        alasan: 'maskot dimatikan',
      );
      await bongkarJ14(tester);
    });

    testWidgets('9-J23: mode Kurangi, atau satu frame 1.000 ms: hanya yang '
        'terpenting yang berbunyi', (tester) async {
      final suara = nyalakanSuara(tester);
      for (final kurangi in const [true, false]) {
        await pasangJ14(tester, halamanJ14(), animasiMati: kurangi);
        for (final (nama, tampilkan) in <(String, VoidCallback)>[
          ('kabar', () => kabarJ14(tester)),
          (
            'buka',
            () =>
                PulauAksi.dari(tester.element(rumah))
                    .tampilkan(SirkelStrings.disimpan),
          ),
        ]) {
          final alasan = '$nama, Kurangi $kurangi';
          tampilkan();
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          expect(ambilSuara(suara), [nama], reason: alasan);
          // Timernya habis di pump pertama; yang kedua menyelesaikan geraknya.
          await tester.pump(BannerKabar.lamaTampil);
          await tester.pump(const Duration(seconds: 1));
          expect(ambilSuara(suara), ['tutup'], reason: alasan);
          await tester.pumpAndSettle();
          expect(keluar, findsNothing, reason: alasan);
        }
      }
      await bongkarJ14(tester);
    });

    // ---- 9-J24: pesan yang tumbuh dari kapsul judulnya ----

    final kapsulJ24 = find.byKey(KapsulJudul.kunciKaca);
    final kartuJ24 = find.byKey(BannerKabar.kunciKartu);

    /// Halaman berjudul besar yang bisa digulir, berpintasan [uji].
    Widget halamanJ24() => LingkupPintasan(
      hitung: () => uji,
      jalankan: (_) {},
      child: const Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverJudulBesar(judul: 'Halaman uji'),
            SliverToBoxAdapter(child: SizedBox(height: 3000)),
          ],
        ),
      ),
    );

    /// Menggulir halaman yang tampil ke [sejauh] px, tanpa menunggu.
    void gulirJ24(WidgetTester tester, double sejauh) {
      final posisi = tester
          .stateList<ScrollableState>(find.byType(Scrollable))
          .firstWhere(
            (s) => axisDirectionToAxis(s.axisDirection) == Axis.vertical,
          )
          .position;
      posisi.jumpTo(math.min(sejauh, posisi.maxScrollExtent));
    }

    void samaJ24(Rect a, Rect b, String alasan) =>
        expect(a, rectMoreOrLessEquals(b, epsilon: 0.5), reason: alasan);

    /// [banyak] frame berturut-turut: selalu satu maskot, dan pesannya tidak
    /// pernah melompat. Memberi kotak terakhirnya sebelum ia hilang.
    Future<Rect> amatiJ24(
      WidgetTester tester,
      int banyak,
      String alasan, {
      Finder? pesan,
    }) async {
      final f = pesan ?? kartuJ24;
      var lalu = tester.getRect(f);
      for (var i = 0; i < banyak; i++) {
        await tester.pump(jarak);
        expect(
          find.byType(MaskotSirkel),
          findsOneWidget,
          reason: '$alasan, $i',
        );
        if (f.evaluate().isEmpty) break;
        final kini = tester.getRect(f);
        final saat = '$alasan, frame $i: $lalu → $kini';
        expect((kini.width - lalu.width).abs(), lessThan(60), reason: saat);
        expect((kini.height - lalu.height).abs(), lessThan(45), reason: saat);
        expect(
          (kini.center - lalu.center).distance,
          lessThan(80),
          reason: saat,
        );
        lalu = kini;
      }
      return lalu;
    }

    /// true bila judul di kapsulnya tidak terlihat, tetapi tetap dibacakan.
    bool judulKosongJ24(WidgetTester tester) {
      final judul = tester.widget<Opacity>(
        find
            .descendant(
              of: find.byType(KapsulJudul),
              matching: find.byType(Opacity),
            )
            .first,
      );
      return judul.opacity == 0 && judul.alwaysIncludeSemantics;
    }

    testWidgets('9-J24: di setiap jenis halaman berkapsul: frame pertama & '
        'terakhirnya = kapsul judulnya; satu maskot & satu judul; tepi atasnya '
        'tetap', (tester) async {
      final materi = DummyData.semuaMateri.firstWhere(
        (m) => m.jumlahBagian >= 3,
      );
      for (final (nama, halaman, rute, argumen, digulir)
          in <(String, Widget, String?, Object?, bool)>[
            for (final (nama, tab) in const [
              ('Beranda', MainShell.tabBeranda),
              ('Jelajah', MainShell.tabJelajah),
              ('Ruang materi', MainShell.tabMateri),
              ('Profil', MainShell.tabProfil),
            ])
              (nama, MainShell(initialIndex: tab), null, null, true),
            (
              'Detail sirkel',
              const Scaffold(),
              AppRoutes.detailSirkel,
              's4',
              true,
            ),
            (
              'Detail materi',
              const Scaffold(),
              AppRoutes.detailMateri,
              materi.id,
              true,
            ),
            ('Pembaca', PembacaMateriScreen(materi: materi), null, null, false),
            ('Denah', const DenahScreen(), null, null, false),
            ('Bantuan', const Scaffold(), AppRoutes.bantuan, null, true),
            ('Ketentuan', const Scaffold(), AppRoutes.ketentuan, null, true),
          ]) {
        await pasangJ14(tester, halaman);
        if (rute != null) {
          tester
              .state<NavigatorState>(find.byType(Navigator).first)
              .pushNamed(rute, arguments: argumen);
          await tester.pumpAndSettle();
        }
        if (digulir) {
          gulirJ24(tester, 400);
          await tester.pumpAndSettle();
        }
        expect(kapsulJ24, findsOneWidget, reason: nama);
        final asli = tester.getRect(kapsulJ24);
        final wajah = tester.getRect(rumah);

        kabarJ14(tester);
        await tester.pump();
        samaJ24(tester.getRect(kartuJ24), asli, '$nama, pertama');
        samaJ24(tester.getRect(keluar), wajah, '$nama, wajah pertama');
        expect(kapsulJ24, findsNothing, reason: nama);
        expect(judulKosongJ24(tester), isTrue, reason: nama);

        await amatiJ24(tester, 70, '$nama, membuka');
        await tester.pumpAndSettle();
        final diam = tester.getRect(kartuJ24);
        expect(diam.top, closeTo(asli.top, 0.01), reason: nama);
        expect(diam.center.dx, closeTo(180, 0.01), reason: nama);
        expect(judulKosongJ24(tester), isTrue, reason: nama);

        notifikasiJ14(tester).tutupKabar();
        final akhir = await amatiJ24(tester, 60, '$nama, menutup');
        expect(kartuJ24, findsNothing, reason: nama);
        samaJ24(akhir, asli, '$nama, terakhir');
        // Langsung diam: tidak ada yang mendarat.
        samaJ24(tester.getRect(kapsulJ24), asli, '$nama, sesudahnya');
        samaJ24(tester.getRect(rumah), wajah, '$nama, wajah sesudahnya');
        expect(judulKosongJ24(tester), isFalse, reason: nama);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: nama);
      }
      await bongkarJ14(tester);
    });

    testWidgets('9-J24: kabar, simpan, panel, dan sapaan dari kapsulnya: hanya '
        '"buka" & "tutup" ("kabar" saat ikonnya), tepat pada geraknya', (
      tester,
    ) async {
      final suara = nyalakanSuara(tester);
      await pasangJ14(tester, halamanJ24());
      gulirJ24(tester, 400);
      await tester.pumpAndSettle();
      final asli = tester.getRect(kapsulJ24);
      final membuka = [('buka', msJ23(60))];
      final menutup = [('tutup', msJ23(50))];

      kabarJ14(tester);
      cocokJ23(await rekamJ23(tester, suara), [
        ...membuka,
        ('kabar', msJ23(320)),
      ], alasan: 'kabar');
      notifikasiJ14(tester).tutupKabar();
      cocokJ23(await rekamJ23(tester, suara), menutup, alasan: 'kabar');

      PulauAksi.dari(tester.element(rumah)).tampilkan(SirkelStrings.disimpan);
      final tutup = tampilJ23(AppMotion.pulauAksi, AppMotion.pulauKapsul);
      cocokJ23(
        await rekamJ23(tester, suara, const Duration(seconds: 4)),
        [...membuka, ...geserJ23(menutup, tutup)],
        alasan: 'simpan',
        mulaiTimer: tutup,
      );

      await tester.tap(rumah);
      cocokJ23(await rekamJ23(tester, suara), membuka, alasan: 'panel');
      await tester.pumpAndSettle();
      expect(luar, findsOneWidget);
      expect(tester.getRect(sapaan).top, closeTo(asli.top, 0.01));
      await tester.tapAt(const Offset(180, 700));
      final akhir = await amatiJ24(tester, 60, 'panel', pesan: sapaan);
      samaJ24(akhir, asli, 'panel');
      expect(ambilSuara(suara), ['tutup']);

      expect(
        kendali.saatMenyapa!(
          const PintasanMaskot('Uji sapaan'),
          kendali.rumahAktif!.sumberPintasan!,
        ),
        isTrue,
      );
      cocokJ23(await rekamJ23(tester, suara), membuka, alasan: 'sapaan');
      await tester.pump(AppMotion.sapaan);
      await tester.pumpAndSettle();
      expect(ambilSuara(suara), ['tutup']);
      samaJ24(tester.getRect(kapsulJ24), asli, 'sesudah semuanya');
      expect(tester.takeException(), isNull);
      await bongkarJ14(tester);
    });

    testWidgets('9-J24: disela saat membuka & menutup: berangkat dari bentuk '
        'saat itu, tidak pernah melompat', (tester) async {
      await pasangJ14(tester, halamanJ24());
      gulirJ24(tester, 400);
      await tester.pumpAndSettle();
      final asli = tester.getRect(kapsulJ24);
      final notifikasi = notifikasiJ14(tester);
      for (final buka in const [2, 6, 12, 20, 40]) {
        for (final tutup in const [2, 8, 16, 26]) {
          final alasan = 'buka $buka frame, tutup $tutup frame';
          kabarJ14(tester);
          await tester.pump();
          await amatiJ24(tester, buka, alasan);
          notifikasi.tahanKabar();
          await amatiJ24(tester, tutup, alasan);
          notifikasi.lepasKabar();
          await amatiJ24(tester, 70, alasan);
          await tester.pumpAndSettle();
          expect(
            tester.getRect(kartuJ24).top,
            closeTo(asli.top, 0.01),
            reason: alasan,
          );
          notifikasi.tutupKabar();
          samaJ24(await amatiJ24(tester, 60, alasan), asli, alasan);
          expect(kartuJ24, findsNothing, reason: alasan);
          await tester.pumpAndSettle();
        }
      }
      await bongkarJ14(tester);
    });

    testWidgets('9-J24: bentuk menutupnya mengikuti rumah yang aktif saat itu: '
        'digulir ke puncak, dari puncak digulir, halaman lain, HP diputar, dan '
        'rumah yang tertutup dialog', (tester) async {
      final suara = nyalakanSuara(tester);
      NavigatorState navigator() =>
          tester.state<NavigatorState>(find.byType(Navigator).first);

      /// Memasang halamannya di [awal] px, menampilkan kabar, lalu [ubah].
      Future<void> siapkan(double awal, VoidCallback ubah) async {
        await pasangJ14(tester, halamanJ24());
        gulirJ24(tester, awal);
        await tester.pumpAndSettle();
        kabarJ14(tester);
        await tester.pumpAndSettle();
        ubah();
        await tester.pumpAndSettle();
        expect(find.byType(MaskotSirkel), findsOneWidget);
        suara.clear();
        notifikasiJ14(tester).tutupKabar();
      }

      Future<void> keRumahBesar(String alasan) async {
        final akhir = await amatiJ24(tester, 70, alasan);
        expect(kartuJ24, findsNothing, reason: alasan);
        await tester.pumpAndSettle();
        final besar = tester.getRect(rumah);
        expect(besar.width, closeTo(44, 0.01), reason: alasan);
        expect(
          (akhir.center - besar.center).distance,
          lessThan(4),
          reason: alasan,
        );
        expect(kapsulJ24, findsNothing, reason: alasan);
        expect(ambilSuara(suara), ['tutup', 'mendarat'], reason: alasan);
      }

      Future<void> keKapsul(String alasan) async {
        final akhir = await amatiJ24(tester, 70, alasan);
        expect(kartuJ24, findsNothing, reason: alasan);
        samaJ24(tester.getRect(kapsulJ24), akhir, alasan);
        await tester.pumpAndSettle();
        expect(ambilSuara(suara), ['tutup'], reason: alasan);
      }

      await siapkan(400, () => gulirJ24(tester, 0));
      await keRumahBesar('digulir ke puncak');

      await siapkan(0, () => gulirJ24(tester, 400));
      await keKapsul('dari puncak lalu digulir');

      await siapkan(400, () => navigator().pushNamed(AppRoutes.tentang));
      await keRumahBesar('halaman lain');

      await siapkan(0, () => navigator().pushNamed(AppRoutes.denah));
      await keKapsul('halaman lain yang berkapsul');

      await siapkan(400, () => aturLayarUji(tester, hpLandscape));
      await keKapsul('HP diputar');

      await siapkan(
        400,
        () => showDialog<void>(
          context: tester.element(rumah),
          builder: (_) => const AlertDialog(title: Text('uji')),
        ),
      );
      final akhir = await amatiJ24(tester, 70, 'rumah tertutup');
      expect(akhir.center.dx, closeTo(180, 2));
      expect(akhir.width, lessThan(10));
      await tester.pumpAndSettle();
      expect(ambilSuara(suara), ['tutup']);

      // Rumahnya berganti di tengah geraknya.
      for (final (awal, ke) in const [(400.0, 0.0), (0.0, 400.0)]) {
        for (final saat in const [3, 12, 20]) {
          final alasan = '$awal → $ke, frame $saat';
          await siapkan(awal, () {});
          await amatiJ24(tester, saat, alasan);
          gulirJ24(tester, ke);
          final akhir = await amatiJ24(tester, 90, alasan);
          expect(kartuJ24, findsNothing, reason: alasan);
          if (ke > 0) samaJ24(tester.getRect(kapsulJ24), akhir, alasan);
          await tester.pumpAndSettle();
          expect(
            tester.getRect(rumah).width,
            closeTo(ke > 0 ? 28 : 44, 0.01),
            reason: alasan,
          );
          expect(find.byType(MaskotSirkel), findsOneWidget, reason: alasan);
        }
      }
      expect(tester.takeException(), isNull);
      await bongkarJ14(tester);
    });

    testWidgets('9-J24: tombol yang tertutup pesannya menyingkir & kembali, '
        'dari kapsul maupun rumah besar; yang tidak tertutup diam', (
      tester,
    ) async {
      List<double> pekat() => [
        for (final e in find.byType(TombolKaca).evaluate())
          (find
                      .descendant(
                        of: find.byElementPredicate((x) => x == e),
                        matching: find.byWidgetPredicate(
                          (w) => w is Opacity && w.alwaysIncludeSemantics,
                        ),
                      )
                      .evaluate()
                      .first
                      .widget
                  as Opacity)
              .opacity,
      ];
      for (final (ukuran, gulir, tertutup) in const [
        (hpPortrait, 0.0, true),
        (hpPortrait, 400.0, true),
        (desktop, 0.0, false),
      ]) {
        final alasan = '$ukuran, $gulir';
        await pasangJ14(tester, const Scaffold(), ukuran: ukuran);
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .pushNamed(AppRoutes.detailSirkel, arguments: 's4');
        await tester.pumpAndSettle();
        gulirJ24(tester, gulir);
        await tester.pumpAndSettle();
        final banyak = pekat().length;
        expect(banyak, greaterThanOrEqualTo(2), reason: alasan);
        expect(pekat(), everyElement(1), reason: alasan);

        // Cukup panjang untuk selebar pesan terlebar.
        notifikasiJ14(tester).tambah(
          teks: 'Kabar uji.',
          pesan: const PesanSingkat(
            inti: 'Kabar uji yang panjang',
            tentang: 'Isinya juga panjang sekali',
          ),
          jenis: JenisNotifikasi.jadwal,
        );
        await tester.pumpAndSettle();
        expect(pekat(), hasLength(banyak), reason: alasan);
        expect(pekat(), everyElement(tertutup ? 0 : 1), reason: alasan);
        // Tetap ada bagi pembaca layar.
        expect(find.byTooltip(SirkelStrings.simpan), findsOneWidget);

        notifikasiJ14(tester).tutupKabar();
        await tester.pumpAndSettle();
        expect(pekat(), everyElement(1), reason: alasan);
      }
      expect(tester.takeException(), isNull);
      await bongkarJ14(tester);
    });

    // ---- 9-J25: gerak maskot lebih lambat ----

    test('9-J25: semua gerak maskot dari satu pengali; yang mengikuti jari & '
        'waktu lainnya tidak berubah', () {
      expect(AppMotion.pengaliMaskot, 1.25);
      for (final (gerak, dasar) in const [
        (AppMotion.pulau, 900),
        (AppMotion.pulauTutup, 460),
        (AppMotion.pulauLempar, 368),
        (AppMotion.pulauKapsul, 720),
        (AppMotion.pulauKapsulTutup, 480),
        (AppMotion.pulauKapsulLempar, 384),
        (AppMotion.gantiPesan, 480),
        (AppMotion.rautMaskot, 250),
        (AppMotion.lirikMaskot, 150),
        (AppMotion.cincinMaskot, 600),
        (AppMotion.geli, 1200),
      ]) {
        expect(
          gerak,
          Duration(milliseconds: dasar) * AppMotion.pengaliMaskot,
          reason: '$dasar',
        );
        expect(
          gerak - AppMotion.selisihMaskot(gerak),
          Duration(milliseconds: dasar),
          reason: '$dasar',
        );
      }
      // Pegas yang 1,25× lebih lama: rasio redamnya sama.
      const p = AppMotion.pengaliMaskot;
      const kartu = AppMotion.pegasKartu;
      expect(kartu.stiffness, closeTo(230 / (p * p), 1e-9));
      expect(kartu.damping, closeTo(22.45 / p, 1e-9));
      final biasa = AppMotion.membal(awal: 0.86, puncak: 1.12);
      final maskot = AppMotion.membalMaskot(awal: 0.86, puncak: 1.12);
      for (var i = 1; i <= 10; i++) {
        final t = i * 0.04;
        expect(maskot.x(t * p), closeTo(biasa.x(t), 1e-9), reason: '$t');
      }

      expect(AppMotion.pegasTekan.stiffness, 420);
      expect(AppMotion.tidurMaskot, const Duration(seconds: 12));
      expect(AppMotion.pulauAksi, const Duration(seconds: 2));
      expect(AppMotion.sapaan, const Duration(milliseconds: 2500));
      expect(AppMotion.fakta, const Duration(seconds: 5));
      expect(AppMotion.jedaSapaan, const Duration(milliseconds: 1200));
      expect(BannerKabar.lamaTampil, const Duration(seconds: 4));
      expect(AppMotion.splash, const Duration(milliseconds: 3600));
    });

    test('9-J25: TahapPesan dari kapsul: judul pergi dulu, kapsul melebar 7% '
        'melewati ukurannya, lalu teks & ikon; menutup kebalikannya', () {
      TahapPesan buka(num ms) => TahapPesan.bukaKapsul(ms / 720);
      TahapPesan tutup(num ms) => TahapPesan.tutupKapsul(ms / 480);
      double puncak(double Function(TahapPesan) nilai) =>
          [for (var ms = 0; ms <= 720; ms++) nilai(buka(ms))].reduce(math.max);

      expect(TahapPesan.msDasar(AppMotion.pulauKapsul), closeTo(720, 1e-9));
      expect(buka(0).judul, 1);
      expect(buka(0).lebar, 0);
      expect(buka(0).bahan, 0);
      expect(buka(120).judul, closeTo(0, 1e-9));
      expect(buka(59).lebar, 0);
      expect(buka(80).lebar, greaterThan(0));
      expect(puncak((t) => t.lebar), closeTo(1.07, 0.005));
      expect(buka(340).pindah, closeTo(1, 1e-9));
      expect(buka(89).bingkai, 0);
      expect(buka(280).bingkai, closeTo(1, 1e-9));
      expect(buka(319).ikon, 0);
      expect(identical(TahapPesan.bukaKapsul(1), TahapPesan.penuh), isTrue);

      expect(tutup(49).lebar, 1);
      expect(tutup(229).judul, 0);
      final akhir = tutup(480);
      expect(akhir.judul, closeTo(1, 1e-9));
      for (final nilai in [
        akhir.lebar,
        akhir.kaca,
        akhir.pindah,
        akhir.bingkai,
        akhir.bahan,
        akhir.sisih,
        akhir.baris1,
        akhir.ikon,
      ]) {
        expect(nilai, closeTo(0, 1e-9));
      }

      // Disela di mana pun: bentuk pertamanya = bentuk yang disela.
      for (final ms in const [30, 100, 200, 340, 500]) {
        final sela = buka(ms);
        final balik = TahapPesan.tutupKapsul(0, dari: sela);
        final lagi = TahapPesan.bukaKapsul(0, dari: balik);
        for (final t in [balik, lagi]) {
          expect(t.lebar, closeTo(sela.lebar, 1e-9), reason: '$ms');
          expect(t.kaca, closeTo(sela.kaca, 1e-9), reason: '$ms');
          expect(t.pindah, closeTo(sela.pindah, 1e-9), reason: '$ms');
          expect(t.judul, closeTo(sela.judul, 1e-9), reason: '$ms');
          expect(t.bahan, closeTo(sela.bahan, 1e-9), reason: '$ms');
        }
      }
    });

    testWidgets('9-J25: raut berpindah 1,25× lebih lama, kecuali di Splash', (
      tester,
    ) async {
      for (final dasar in const [false, true]) {
        Future<void> pasangRaut(RautMaskot raut) => tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Center(
              child: MaskotSirkel(
                key: ValueKey(dasar),
                raut: raut,
                kecepatanDasar: dasar,
              ),
            ),
          ),
        );
        await pasangRaut(RautMaskot.diam);
        await tester.pumpAndSettle();
        await pasangRaut(RautMaskot.senang);
        await tester.pump(
          AppMotion.rautMaskot - AppMotion.selisihMaskot(AppMotion.rautMaskot),
        );
        final pelukis = tester
            .widgetList<CustomPaint>(
              find.descendant(
                of: find.byType(MaskotSirkel),
                matching: find.byType(CustomPaint),
              ),
            )
            .map((c) => c.painter)
            .whereType<PelukisMaskot>()
            .single;
        expect(
          pelukis.raut == BentukRaut.untuk(RautMaskot.senang),
          dasar,
          reason: 'kecepatan dasar: $dasar',
        );
        await tester.pumpAndSettle();
      }
    });

    testWidgets('9-J23: rangkaian pesan tidak menahan peringatan & berhasil, '
        'dan tidak ditahan olehnya', (tester) async {
      final suara = nyalakanSuara(tester);
      const sebentar = Duration(milliseconds: 50);
      for (final nada in const [NadaSuara.peringatan, NadaSuara.berhasil]) {
        Suara.putar(NadaSuara.buka);
        await tester.pump(sebentar);
        Suara.putar(nada);
        await tester.pump(sebentar);
        Suara.putar(NadaSuara.kabar);
        // Batasnya tetap berlaku di antara keduanya.
        Suara.putar(NadaSuara.peringatan);
        expect(ambilSuara(suara), ['buka', nada.berkas, 'kabar']);
        await tester.pump(Suara.jarak);
      }
    });

    testWidgets('9-J22: gabung → "berhasil" & bentrok → "peringatan", masing-'
        'masing sekali; menggulir & menutup dialognya diam', (tester) async {
      final suara = nyalakanSuara(tester);
      for (final (id, dialog, nama) in const [
        ('s4', SirkelStrings.gabungJudul, 'berhasil'),
        ('s7', SirkelStrings.bentrokJudul, 'peringatan'),
      ]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pasang(tester, DetailSirkelScreen(sirkelId: id));
        await tester.pumpAndSettle();
        await tester.dragFrom(const Offset(180, 420), const Offset(0, -200));
        await tester.pumpAndSettle();
        expect(suara, isEmpty, reason: id);
        await tester.tap(find.text(SirkelStrings.gabung));
        await tester.pumpAndSettle();
        expect(find.text(dialog), findsOneWidget);
        expect(ambilSuara(suara), [nama]);
        tester.state<NavigatorState>(find.byType(Navigator).first).pop();
        await tester.pumpAndSettle();
        expect(suara, isEmpty, reason: id);
      }
    });
  });

  group('Iterasi 9 (9-J21): kapsul tab & info singkat lebih tenang', () {
    final navigasi = find.byWidgetPredicate(
      (w) => w is KacaBuram && w.navigasi,
    );

    test('buramnya sama di semua tahap & di cadangannya, tepinya hampir tidak '
        'membelok, tanpa perataan; lebih pekat daripada kaca cair lain', () {
      for (final kecerahan in Brightness.values) {
        final nada = NadaKaca.untukNavigasi(kecerahan);
        for (final kental in const [0.0, 0.5, 1.0]) {
          final racik = KacaCair.racikan(
            kental,
            lembar: null,
            nada: nada,
            nadaTepi: nada,
            navigasi: true,
          );
          expect(racik.sigma, KacaCair.sigmaNavigasi);
          expect(racik.jari, 0);
          expect(racik.belok, closeTo(KacaCair.belokNavigasi * kental, 1e-9));
          expect(racik.porsiTepi, 1);
        }
        expect(nada.rentang, lessThan(NadaKaca.untukCair(kecerahan).rentang));
      }
      expect(KacaCair.belokNavigasi, lessThanOrEqualTo(0.2));
      expect(KacaCair.sigmaNavigasi, greaterThan(KacaCair.sigmaCadangan * 2));
      expect(KacaBuram.alfaNavigasi, greaterThan(KacaBuram.alfaCair));
      expect(KacaBuram.alfaNavigasi, lessThanOrEqualTo(0.55));
      // Tepinya tidak memisah warna: hanya bila uPisah menyala.
      expect(
        File(KacaCair.aset).readAsStringSync(),
        contains('&& uPisah > 0.0'),
      );
    });

    testWidgets('hanya kedua kapsul itu; rail, FAB, tombol, dan kapsul judul '
        'tetap', (tester) async {
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await pasang(
        tester,
        const MainShell(initialIndex: MainShell.tabJelajah),
        ukuran: hpPortrait,
      );
      await tester.pumpAndSettle();
      expect(navigasi, findsNWidgets(2));
      for (final isi in const [NavigationBar, KapsulInfo]) {
        final kapsul = find.byType(isi);
        expect(kapsul, findsOneWidget, reason: '$isi');
        final diDalam = isi == KapsulInfo
            ? find.descendant(of: kapsul, matching: navigasi)
            : find.ancestor(of: kapsul, matching: navigasi);
        expect(diDalam, findsOneWidget, reason: '$isi');
      }
      expect(
        tester
            .widgetList<KacaBuram>(find.byType(KacaBuram))
            .where((k) => k.cair && !k.navigasi),
        isNotEmpty,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's4'));
      await tester.pumpAndSettle();
      expect(navigasi, findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await pasang(tester, const MainShell(), ukuran: const Size(1280, 800));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(navigasi, findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('diukur dari gambarnya, di atas isi terburuk: tidak ada huruf '
        'atau garis yang tersisa, label & ikon ≥ 4,5:1; terang & gelap', (
      tester,
    ) async {
      double kontras(Color a, Color b) {
        final x = a.computeLuminance() + 0.05;
        final y = b.computeLuminance() + 0.05;
        return x > y ? x / y : y / x;
      }

      const ukuran = Size(360, 200);
      const kapsul = Rect.fromLTWH(16, 68, 328, 64);
      const kunci = ValueKey('potret-j21');
      const sampul = AssetImage(AppAssets.coverKalkulus);
      tester.view.physicalSize = ukuran;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      // Sampul yang masih dimuat dari test sebelumnya tidak akan pernah selesai.
      imageCache
        ..clear()
        ..clearLiveImages();

      Widget teks(Color alas, Color huruf) => ColoredBox(
        color: alas,
        child: Text(
          'Sisa 3 kursi lagi ' * 12,
          style: TextStyle(
            color: huruf,
            fontSize: 16,
            height: 1.5,
            decoration: TextDecoration.none,
          ),
        ),
      );

      /// Piksel RGBA layar berisi [isi], dengan atau tanpa kapsul di atasnya.
      Future<List<int>> potret(
        ThemeData tema,
        Widget isi, {
        required bool berkapsul,
      }) async {
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: tema,
            home: RepaintBoundary(
              key: kunci,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRect(child: isi),
                  if (berkapsul)
                    Positioned.fromRect(
                      rect: kapsul,
                      child: KacaBuram.tipis(
                        cair: true,
                        navigasi: true,
                        warna: tema.colorScheme.surfaceContainer,
                        child: const SizedBox.expand(),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
        await tester.runAsync(
          () => precacheImage(sampul, tester.element(find.byKey(kunci))),
        );
        await tester.pumpAndSettle();
        final batas = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(kunci),
        );
        final data = await tester.runAsync(() async {
          final gambar = await batas.toImage();
          final isinya = await gambar.toByteData();
          gambar.dispose();
          return isinya!.buffer.asUint8List();
        });
        return data!;
      }

      final lebar = ukuran.width.round();
      Color warnaDi(List<int> data, int x, int y) {
        final i = (y * lebar + x) * 4;
        return Color.fromARGB(255, data[i], data[i + 1], data[i + 2]);
      }

      // Bagian dalam kapsulnya, di luar garis cahaya tepinya.
      final dalam = kapsul.deflate(20);

      /// Selisih terbesar dua piksel bersebelahan (0–255).
      int garisTertajam(List<int> data) {
        var terbesar = 0;
        for (var y = dalam.top.round(); y < dalam.bottom.round() - 1; y++) {
          for (var x = dalam.left.round(); x < dalam.right.round() - 1; x++) {
            final i = (y * lebar + x) * 4;
            for (var k = 0; k < 3; k++) {
              terbesar = math.max(
                terbesar,
                math.max(
                  (data[i + k] - data[i + k + 4]).abs(),
                  (data[i + k] - data[i + k + lebar * 4]).abs(),
                ),
              );
            }
          }
        }
        return terbesar;
      }

      for (final tema in [AppTheme.light(), AppTheme.dark()]) {
        final skema = tema.colorScheme;
        final aksen = tema.extension<WarnaSirkel>()!.aksen;
        for (final (nama, isi) in [
          ('teks hitam di kartu putih', teks(Colors.white, Colors.black)),
          ('teks putih di kartu hitam', teks(Colors.black, Colors.white)),
          ('tombol kuning', teks(aksen, Colors.black)),
          ('sampul', const Image(image: sampul, fit: BoxFit.cover)),
        ]) {
          final alasan = '${skema.brightness.name}, $nama';
          final telanjang = await potret(tema, isi, berkapsul: false);
          if (nama != 'sampul') {
            expect(garisTertajam(telanjang), greaterThan(60), reason: alasan);
          }
          final data = await potret(tema, isi, berkapsul: true);
          expect(garisTertajam(data), lessThanOrEqualTo(6), reason: alasan);
          for (var y = dalam.top.round(); y < dalam.bottom; y += 3) {
            for (var x = dalam.left.round(); x < dalam.right; x += 5) {
              final alas = warnaDi(data, x, y);
              expect(
                kontras(skema.onSurface, alas),
                greaterThanOrEqualTo(4.5),
                reason: '$alasan ($x, $y)',
              );
              expect(
                kontras(
                  skema.onPrimaryContainer,
                  Color.alphaBlend(
                    skema.primaryContainer.withValues(
                      alpha: KeadaanTetesan.pekat,
                    ),
                    alas,
                  ),
                ),
                greaterThanOrEqualTo(4.5),
                reason: '$alasan, penanda ($x, $y)',
              );
            }
          }
          expect(tester.takeException(), isNull, reason: alasan);
        }
      }
    });
  });

  // 9-J4 (A1): grup font besar PALING AKHIR file, karena font aplikasi yang
  // dimuat berlaku untuk test sesudahnya dalam isolate yang sama.
  group('Iterasi 9 (9-J4): font besar', () {
    /// Mata kuliah KRS Nadia pertama yang punya sirkel mendatang (InputChip).
    String mkKrsJ94() {
      final ada = {for (final s in DummyData.sirkelMendatang()) s.mataKuliah};
      return DummyData.mataKuliahKrs.firstWhere(ada.contains);
    }

    /// Raka (mentor s1) membatalkan s1, lalu Nadia aktif lagi.
    void rakaBatalkanS1J94() {
      DummyData.aktifkanAkunUntukTes(AkunData.raka.email);
      expect(DummyData.batalkanSirkel('s1'), HasilBatal.berhasil);
      DummyData.aktifkanAkunUntukTes(AkunData.nadia.email);
    }

    testWidgets('Jelajah: SearchBar, chip satu baris (KRS saya & InputChip '
        'mata kuliah), SirkelCard di lebar terkecil', (tester) async {
      await ujiFontBesarJ(
        tester,
        'Jelajah',
        () => const JelajahScreen(),
        siapkan: _gulirSampaiUjungJ,
      );
      late String mk;
      await ujiFontBesarJ(
        tester,
        'Jelajah mata kuliah + KRS saya',
        () => JelajahScreen(mataKuliahAwal: mk),
        sebelum: () => mk = mkKrsJ94(),
        siapkan: (tester) async {
          expect(find.byType(InputChip), findsOneWidget);
          await ketukTerlihat(
            tester,
            find.widgetWithText(FilterChip, JelajahStrings.chipKrs),
          );
          await _gulirSampaiUjungJ(tester);
        },
      );
    });

    // 9-J7 (V3): jam di kartu tidak pernah terpotong, juga di sel tersempit.
    testWidgets('SirkelCard: jadwal utuh di lebar 165 & 360, skala 1,0 & 1,3', (
      tester,
    ) async {
      await _muatFontAplikasiJ(tester);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      // Teks jadwal terpanjang: dua digit tanggal & jam.
      final sirkel = DummyData.cariSirkel('s1')!
          .copyWith(waktuMulai: DateTime(2026, 12, 30, 20, 30));
      final jadwal = find.text(formatTanggalJamSingkat(sirkel.waktuMulai));
      for (final skala in [1.0, 1.3]) {
        tester.platformDispatcher.textScaleFactorTestValue = skala;
        for (final lebar in [165.0, 360.0]) {
          final alasan = 'lebar $lebar, skala $skala';
          await pasang(
            tester,
            Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: lebar,
                  child: SirkelCard(sirkel: sirkel),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(jadwal, findsOneWidget, reason: alasan);
          expect(
            tester.renderObject<RenderParagraph>(jadwal).didExceedMaxLines,
            isFalse,
            reason: alasan,
          );
          expect(tester.takeException(), isNull, reason: alasan);
        }
      }
    });

    // 9-J5 (V3): baris jumlah, urutan, dan chip utuh di huruf besar.
    testWidgets('Jelajah: jumlah hasil, nama urutan, dan label chip tidak '
        'terpotong', (tester) async {
      await ujiFontBesarJ(
        tester,
        'Jelajah tidak terpotong',
        () => const JelajahScreen(),
        siapkan: (tester) async {
          for (final u in UrutanSirkel.values) {
            // Setiap urutan dipilih lewat menunya, lalu diperiksa.
            await tester.tap(find.byIcon(Icons.swap_vert));
            await tester.pumpAndSettle();
            await tester.tap(entriMenuJ95(JelajahStrings.labelUrutan(u)));
            await tester.pumpAndSettle();
            final layar = tester.getRect(find.byType(JelajahScreen));
            for (final teks in [
              JelajahStrings.labelUrutan(u),
              JelajahStrings.jumlahHasil(DummyData.sirkelMendatang().length),
            ]) {
              expect(
                paragrafJ95(tester, find.text(teks)).didExceedMaxLines,
                isFalse,
                reason: teks,
              );
              expect(
                tester.getRect(find.text(teks)).right,
                lessThanOrEqualTo(layar.right),
                reason: teks,
              );
            }
          }
          for (final nama in [
            JelajahStrings.chipKrs,
            JelajahStrings.chipMode,
            JelajahStrings.chipWaktu,
          ]) {
            expect(
              paragrafJ95(tester, find.text(nama)).didExceedMaxLines,
              isFalse,
              reason: nama,
            );
          }
        },
      );
    });

    testWidgets('Jelajah: hint kolom cari utuh', (tester) async {
      await ujiFontBesarJ(
        tester,
        'hint kolom cari',
        () => const JelajahScreen(),
        siapkan: (tester) async {
          final hint = find.descendant(
            of: find.byType(SearchBar),
            matching: find.text(JelajahStrings.cariHint),
          );
          expect(paragrafJ95(tester, hint).didExceedMaxLines, isFalse);
          final kolom = tester.getRect(find.byType(SearchBar));
          expect(tester.getRect(hint).right, lessThanOrEqualTo(kolom.right));
        },
      );
    });

    testWidgets('Jelajah mentor (FAB) & sheet Filter', (tester) async {
      await ujiFontBesarJ(
        tester,
        'Jelajah mentor',
        () => const JelajahScreen(),
        sebelum: () =>
            DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']),
        siapkan: (tester) async {
          expect(find.byType(FloatingActionButton), findsOneWidget);
          await _gulirSampaiUjungJ(tester);
        },
      );
      await ujiFontBesarJ(
        tester,
        'Filter',
        () => const JelajahScreen(),
        siapkan: (tester) async {
          await tester.tap(find.byTooltip(JelajahStrings.tooltipFilter));
          await tester.pumpAndSettle();
          expect(find.byType(BottomSheet), findsOneWidget);
          await _gulirSampaiUjungJ(tester, terakhir: true);
        },
      );
    });

    testWidgets('Detail Sirkel peserta (bar Gabung) & anggota', (tester) async {
      for (final id in ['s4', 's1']) {
        await ujiFontBesarJ(
          tester,
          'Detail $id',
          () => DetailSirkelScreen(sirkelId: id),
          siapkan: _gulirSampaiUjungJ,
        );
      }
    });

    testWidgets('Detail mentor: menu titik tiga + dialog Batalkan sirkel', (
      tester,
    ) async {
      var id = '';
      await ujiFontBesarJ(
        tester,
        'Detail mentor menu',
        () => DetailSirkelScreen(sirkelId: id),
        sebelum: () => id = buatSirkelBesok(),
        siapkan: (tester) async {
          await tester.tap(find.byTooltip(SirkelStrings.lainnya));
          await tester.pumpAndSettle();
          expect(find.text(SirkelStrings.batalkanSirkel), findsOneWidget);
        },
      );
      await ujiFontBesarJ(
        tester,
        'Dialog batalkan',
        () => DetailSirkelScreen(sirkelId: id),
        sebelum: () => id = buatSirkelBesok(),
        siapkan: (tester) async {
          await tester.tap(find.byTooltip(SirkelStrings.lainnya));
          await tester.pumpAndSettle();
          await tester.tap(find.text(SirkelStrings.batalkanSirkel));
          await tester.pumpAndSettle();
          expect(find.byType(AlertDialog), findsOneWidget);
        },
      );
    });

    testWidgets('Detail sirkel dibatalkan', (tester) async {
      await ujiFontBesarJ(
        tester,
        'Detail dibatalkan',
        () => const DetailSirkelScreen(sirkelId: 's1'),
        sebelum: rakaBatalkanS1J94,
        siapkan: (tester) async {
          expect(labelStatus(SirkelStrings.dibatalkan), findsWidgets);
          await _gulirSampaiUjungJ(tester);
        },
      );
    });

    testWidgets('dialog gabung (dengan Ajak teman) & dialog bentrok', (
      tester,
    ) async {
      await ujiFontBesarJ(
        tester,
        'Dialog gabung',
        () => const DetailSirkelScreen(sirkelId: 's4'),
        siapkan: (tester) async {
          await ketukTerlihat(tester, find.text(SirkelStrings.gabung));
          expect(find.text(SirkelStrings.gabungJudul), findsOneWidget);
          expect(find.text(SirkelStrings.ajakTeman), findsWidgets);
          await _gulirSampaiUjungJ(tester, terakhir: true);
        },
      );
      await ujiFontBesarJ(
        tester,
        'Dialog bentrok',
        () => const DetailSirkelScreen(sirkelId: 's7'),
        siapkan: (tester) async {
          await ketukTerlihat(tester, find.text(SirkelStrings.gabung));
          expect(find.text(SirkelStrings.bentrokJudul), findsOneWidget);
          await _gulirSampaiUjungJ(tester, terakhir: true);
        },
      );
    });

    testWidgets('sheet profil mentor, sheet Laporkan, denah', (tester) async {
      await ujiFontBesarJ(
        tester,
        'Profil mentor',
        () => const DetailSirkelScreen(sirkelId: 's1'),
        siapkan: (tester) async {
          await ketukTerlihat(
            tester,
            find.text(DummyData.cariSirkel('s1')!.mentor.nama),
          );
          expect(find.byType(BottomSheet), findsOneWidget);
          await _gulirSampaiUjungJ(tester, terakhir: true);
        },
      );
      await ujiFontBesarJ(
        tester,
        'Laporkan',
        () => const DetailSirkelScreen(sirkelId: 's1'),
        siapkan: (tester) async {
          await tester.tap(find.byTooltip(SirkelStrings.lainnya));
          await tester.pumpAndSettle();
          await tester.tap(find.text(SirkelStrings.laporkan));
          await tester.pumpAndSettle();
          expect(find.byType(BottomSheet), findsOneWidget);
          await _gulirSampaiUjungJ(tester, terakhir: true);
        },
      );
      await ujiFontBesarJ(
        tester,
        'Denah',
        () => DenahScreen(
          argumen: DenahArgumen(
            lokasi: DummyData.cariSirkel('s2')!.lokasi,
            sirkelId: 's2',
          ),
        ),
        siapkan: _gulirSampaiUjungJ,
      );
    });

    // ---- 9-J26: denah diam & di tengah ----

    const ukuranJ26 = [Size(360, 800), Size(412, 915), hpLandscape, desktop];

    Future<void> pasangJ26(
      WidgetTester tester,
      Size ukuran, {
      String lokasi = 'Ruang Diskusi B',
      ThemeMode mode = ThemeMode.light,
      double skala = 1,
    }) async {
      await _muatFontAplikasiJ(tester);
      aturLayarUji(tester, ukuran);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = skala;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: pasangDenganProvider(
            MaterialApp(
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: mode,
              scrollBehavior: const PerilakuGulirSirkel(),
              home: DenahScreen(argumen: DenahArgumen(lokasi: lokasi)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> bukaLantaiJ26(WidgetTester tester, int nomor) async {
      await tester.tap(find.text(SirkelStrings.lantai(nomor)));
      await tester.pumpAndSettle();
    }

    /// Ruang untuk denah: antara panel lantai & kartu info (potret), atau
    /// kolom kiri di bawah panel lantai (landscape).
    Rect ruangJ26(WidgetTester tester, Size ukuran) {
      final kolom = tester.getRect(find.byType(TabBarView));
      final kartu = tester.getRect(find.byKey(DenahScreen.kunciInfo));
      return Rect.fromLTRB(
        kolom.left,
        tester.getRect(find.byType(AppBar)).bottom,
        kolom.right,
        ukuran.width > ukuran.height ? kolom.bottom : kartu.top,
      );
    }

    /// true bila [dalam] seluruhnya berada di [luar] (toleransi pembulatan).
    bool didalamJ26(Rect luar, Rect dalam) {
      final batas = luar.inflate(0.01);
      return batas.expandToInclude(dalam) == batas;
    }

    testWidgets('9-J26: setiap lantai tepat di tengah ruangnya; tulisannya '
        'utuh di dalam ruangnya (4 ukuran × 2 tema × skala 1,0 & 1,3)', (
      tester,
    ) async {
      for (final ukuran in ukuranJ26) {
        for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
          // Ukuran huruf "Tata Usaha" per skala teks.
          final huruf = <double>[];
          for (final skala in const [1.0, _skalaFontBesarJ]) {
            await pasangJ26(tester, ukuran, mode: mode, skala: skala);
            for (final lantai in DenahData.lantai) {
              final alasan =
                  '$ukuran, ${mode.name}, skala $skala, Lt. ${lantai.nomor}';
              await bukaLantaiJ26(tester, lantai.nomor);
              final gambar = tester.getRect(gambarDenahJ26(lantai.nomor));
              final ruang = ruangJ26(tester, ukuran);
              final kartu = tester.getRect(find.byKey(DenahScreen.kunciInfo));
              expect(
                (gambar.center - ruang.center).distance,
                lessThan(1),
                reason: alasan,
              );
              expect(didalamJ26(ruang, gambar), isTrue, reason: alasan);
              expect(
                gambar.overlaps(tester.getRect(find.byType(TabBar))),
                isFalse,
                reason: alasan,
              );
              expect(gambar.overlaps(kartu), isFalse, reason: alasan);
              // Sebesar mungkin: memenuhi lebar atau tingginya, sesuai isinya.
              expect(
                math.min(
                  ruang.width - gambar.width,
                  ruang.height - gambar.height,
                ),
                closeTo(AppSizes.m * 2, 0.01),
                reason: alasan,
              );
              expect(
                gambar.width / gambar.height,
                closeTo(lantai.batas.width / lantai.batas.height, 0.001),
                reason: alasan,
              );

              final pelukis = pelukisDenahJ26(tester, lantai.nomor);
              final label = pelukis.label(gambar.size);
              final satuan = pelukis.skala(gambar.size);
              expect(
                {for (final l in label) l.nama: l.teks.replaceAll('\n', ' ')},
                {
                  for (final r in lantai.ruang)
                    if (r.teks.isNotEmpty) r.nama: r.teks,
                  if (lantai.berpintuMasuk)
                    SirkelStrings.kamuDiSini: SirkelStrings.kamuDiSini,
                },
                reason: alasan,
              );
              for (final l in label) {
                final sebab = '$alasan, ${l.nama}';
                final kotakRuang = pelukis.kotak(
                  lantai.cari(l.nama)?.kotak ?? DenahData.kotakPenanda,
                  gambar.size,
                );
                expect(didalamJ26(kotakRuang, l.kotak), isTrue, reason: sebab);
                expect(didalamJ26(l.area, l.kotak), isTrue, reason: sebab);
                // Tidak ada kata yang terpecah: barisnya hanya dari '\n'.
                final ukur = TextPainter(
                  text: TextSpan(text: l.teks, style: l.gaya),
                  textDirection: TextDirection.ltr,
                )..layout(maxWidth: l.kotak.width + 0.5);
                expect(
                  ukur.computeLineMetrics().length,
                  l.teks.split('\n').length,
                  reason: sebab,
                );
                ukur.dispose();
                expect(l.gaya.letterSpacing, 0, reason: sebab);
                // Di bawah 10 px hanya bila hurufnya memenuhi areanya.
                if (l.gaya.fontSize! < DenahPainter.hurufTerkecil) {
                  expect(
                    math.min(
                      l.area.width - l.kotak.width,
                      l.area.height - l.kotak.height,
                    ),
                    lessThan(satuan + 1),
                    reason: sebab,
                  );
                }
                if (l.nama == 'Tata Usaha') huruf.add(l.gaya.fontSize!);
              }
            }
            expect(tester.takeException(), isNull, reason: '$ukuran $skala');
          }
          expect(huruf, hasLength(2));
          expect(
            huruf.last / huruf.first,
            closeTo(_skalaFontBesarJ, 0.01),
            reason: '$ukuran',
          );
        }
      }
    });

    testWidgets('9-J26: denah diam: diseret & dicubit tidak mengubah letak, '
        'ukuran, atau lantainya', (tester) async {
      for (final ukuran in ukuranJ26) {
        await pasangJ26(tester, ukuran);
        for (final lantai in DenahData.lantai) {
          final alasan = '$ukuran, Lt. ${lantai.nomor}';
          await bukaLantaiJ26(tester, lantai.nomor);
          final gambar = gambarDenahJ26(lantai.nomor);
          final asli = tester.getRect(gambar);
          final tengah = asli.center;

          for (final geser in const [
            Offset(-150, 0),
            Offset(150, 0),
            Offset(20, 90),
          ]) {
            final jari = await tester.startGesture(tengah);
            for (var i = 0; i < 5; i++) {
              await jari.moveBy(geser / 5);
              await tester.pump(const Duration(milliseconds: 16));
              expect(tester.getRect(gambar), asli, reason: alasan);
            }
            await jari.up();
            await tester.pumpAndSettle();
            expect(tester.getRect(gambar), asli, reason: alasan);
          }

          final kiri = await tester.startGesture(
            tengah - const Offset(20, 0),
            pointer: 71,
          );
          final kanan = await tester.startGesture(
            tengah + const Offset(20, 0),
            pointer: 72,
          );
          for (var i = 0; i < 5; i++) {
            await kiri.moveBy(const Offset(-15, 0));
            await kanan.moveBy(const Offset(15, 0));
            await tester.pump(const Duration(milliseconds: 16));
            expect(tester.getRect(gambar), asli, reason: alasan);
          }
          await kiri.up();
          await kanan.up();
          await tester.pumpAndSettle();
          expect(tester.getRect(gambar), asli, reason: alasan);
        }
        expect(tester.takeException(), isNull, reason: '$ukuran');
      }
    });

    testWidgets('9-J26: rute kelima tujuan berujung di pintunya dan tidak '
        'melewati tulisan; anak tangga tidak mencoret "Tangga"', (
      tester,
    ) async {
      expect(DenahData.tujuan, hasLength(5));
      for (final ukuran in ukuranJ26) {
        for (final tujuan in DenahData.tujuan) {
          await pasangJ26(tester, ukuran, lokasi: tujuan.lokasi);
          for (final lantai in DenahData.lantai) {
            final alasan = '$ukuran, ${tujuan.lokasi}, Lt. ${lantai.nomor}';
            await bukaLantaiJ26(tester, lantai.nomor);
            final kanvas = tester.getSize(gambarDenahJ26(lantai.nomor));
            final pelukis = pelukisDenahJ26(tester, lantai.nomor);
            final rute = pelukis.rute;
            final label = pelukis.label(kanvas);

            if (lantai.nomor == tujuan.lantai) {
              final ruang = lantai.cari(tujuan.ruang)!;
              final pintu = ruang.pintu!;
              expect(
                rute.first,
                lantai.berpintuMasuk
                    ? DenahData.pintuMasuk
                    : DenahData.pintuTangga,
                reason: alasan,
              );
              if (tujuan.luar) {
                // Area luar: masuk sedikit, lurus melewati pintunya.
                expect(rute.last.dy, pintu.dy, reason: alasan);
                expect(ruang.kotak.contains(rute.last), isTrue, reason: alasan);
              } else {
                expect(rute.last, pintu, reason: alasan);
              }
            } else if (lantai.berpintuMasuk) {
              expect(rute.first, DenahData.pintuMasuk, reason: alasan);
              expect(rute.last, DenahData.pintuTangga, reason: alasan);
            } else {
              expect(rute, isEmpty, reason: alasan);
            }

            final jalur = [for (final o in rute) pelukis.titik(o, kanvas)];
            for (var i = 1; i < jalur.length; i++) {
              final ruas = Rect.fromPoints(jalur[i - 1], jalur[i]).inflate(1);
              for (final l in label) {
                expect(
                  ruas.overlaps(l.kotak),
                  isFalse,
                  reason: '$alasan, ${l.nama}',
                );
              }
            }

            final tangga = label.singleWhere((l) => l.nama == 'Tangga').kotak;
            final anak = pelukis.anakTangga(kanvas);
            expect(anak.where((y) => y < tangga.top), isNotEmpty);
            expect(anak.where((y) => y > tangga.bottom), isNotEmpty);
            expect(
              anak.where((y) => y >= tangga.top && y <= tangga.bottom),
              isEmpty,
              reason: alasan,
            );
          }
          expect(tester.takeException(), isNull, reason: tujuan.lokasi);
        }
      }
    });
  });
}

/// 9-J3: SirkelProvider uji tanpa sirkel mata kuliah KRS pengguna aktif,
/// untuk keadaan kosong chip "KRS saya" (data asli selalu punya sirkel KRS).
class _SirkelTanpaKrsJ93 extends SirkelProvider {
  @override
  List<Sirkel> mendatang([DateTime? sekarang]) => [
    for (final s in super.mendatang(sekarang))
      if (!DummyData.mataKuliahKrs.contains(s.mataKuliah)) s,
  ];
}

/// 9-J16: memanggil [saatDisusun] setiap kali anaknya disusun.
class _PenghitungSusunJ16 extends SingleChildRenderObjectWidget {
  const _PenghitungSusunJ16({required this.saatDisusun, required super.child});

  final VoidCallback saatDisusun;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPenghitungJ16(saatDisusun);
}

class _RenderPenghitungJ16 extends RenderProxyBox {
  _RenderPenghitungJ16(this.saatDisusun);

  final VoidCallback saatDisusun;

  @override
  void performLayout() {
    saatDisusun();
    super.performLayout();
  }
}

/// 9-J20: sumber acak dengan nilai yang ditentukan: [nilai] menerima batasnya.
class _AcakTetap implements math.Random {
  _AcakTetap(this.nilai);

  final int Function(int maks) nilai;

  @override
  int nextInt(int max) => nilai(max);

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}
