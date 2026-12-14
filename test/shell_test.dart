import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sirkel_mobile/app.dart';
import 'package:sirkel_mobile/core/theme/app_theme.dart';
import 'package:sirkel_mobile/data/dummy/dummy_data.dart';
import 'package:sirkel_mobile/data/models/notifikasi.dart';
import 'package:sirkel_mobile/data/models/sesi.dart';
import 'package:sirkel_mobile/features/beranda/beranda_screen.dart';
import 'package:sirkel_mobile/features/beranda/beranda_strings.dart';
import 'package:sirkel_mobile/features/beranda/widgets/hari_ini_card.dart';
import 'package:sirkel_mobile/features/notifikasi/notifikasi_screen.dart';
import 'package:sirkel_mobile/features/notifikasi/notifikasi_strings.dart';
import 'package:sirkel_mobile/features/shell/main_shell.dart';
import 'package:sirkel_mobile/features/shell/shell_strings.dart';
import 'package:sirkel_mobile/features/sirkel_saya/jadwal_util.dart';
import 'package:sirkel_mobile/features/sirkel_saya/sirkel_saya_screen.dart';
import 'package:sirkel_mobile/features/sirkel_saya/sirkel_saya_strings.dart';
import 'package:sirkel_mobile/features/sirkel_saya/widgets/sesi_sheet.dart';
import 'package:sirkel_mobile/routes/app_routes.dart';
import 'package:sirkel_mobile/shared/widgets/sesi_card.dart';
import 'package:sirkel_mobile/shared/widgets/user_avatar.dart';

/// Judul tab Jelajah (Bagian 10 brief); tampil hanya bila tab Jelajah aktif.
const _judulJelajah = 'Jelajah sirkel';

/// Masuk sebagai akun baru kakak tingkat (angkatan 2023, Kalkulus I bernilai A)
/// yang memenuhi syarat mentor; Nadia (semester 1, transkrip kosong) tidak memenuhinya.
void masukSebagaiKakakTingkat() => DummyData.daftarAkun(
      nama: 'Budi Santoso',
      nim: '231100001',
      email: 'budi@kampus.ac.id',
      kataSandi: 'rahasia1',
    );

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
      MaterialApp(
        theme: AppTheme.light(),
        home: const MainShell(),
        routes: {AppRoutes.notifikasi: (_) => const NotifikasiScreen()},
      ),
    );
    await tester.pumpAndSettle();
  }

  bool badgeTampil(WidgetTester tester) =>
      tester.widget<Badge>(find.byType(Badge)).isLabelVisible;

  group('MainShell', () {
    testWidgets('menekan tab Jelajah menampilkan teks "Jelajah sirkel"',
        (tester) async {
      await pasangShell(tester, const Size(360, 800));

      // Jelajah sudah dibangun di IndexedStack, tetapi belum tampil (offstage).
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text(_judulJelajah), findsNothing);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(ShellStrings.jelajah),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(_judulJelajah), findsOneWidget);
    });

    testWidgets('di ukuran 1000×800 yang tampil adalah NavigationRail',
        (tester) async {
      await pasangShell(tester, const Size(1000, 800));

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('"Lihat semua" di Beranda memindahkan tab ke Jelajah',
        (tester) async {
      await pasangShell(tester, const Size(360, 800));

      final lihatSemua = find.text(BerandaStrings.lihatSemua);
      await tester.ensureVisible(lihatSemua);
      await tester.pumpAndSettle();
      await tester.tap(lihatSemua);
      await tester.pumpAndSettle();

      expect(find.text(_judulJelajah), findsOneWidget);
    });
  });

  group('Iterasi 2', () {
    testWidgets('setelah "Tandai semua dibaca" lalu kembali, titik Badge di Beranda hilang',
        (tester) async {
      await pasangShell(tester, const Size(360, 800));
      expect(badgeTampil(tester), isTrue);

      await tester.tap(find.byIcon(Icons.notifications_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(NotifikasiStrings.tandaiSemuaDibaca));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(DummyData.adaNotifikasiBaru, isFalse);
      expect(badgeTampil(tester), isFalse);
    });

    testWidgets('mengetuk "Kalkulus I" di carousel membuka Jelajah dengan kata kunci itu',
        (tester) async {
      await pasangShell(tester, const Size(360, 800));
      const mataKuliah = 'Kalkulus I';

      final item = find.descendant(
        of: find.byType(CarouselView),
        matching: find.text(mataKuliah),
      );
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();
      // Ketukan diterima lapisan InkWell milik CarouselView yang menutupi item,
      // jadi peringatan "tidak mengenai Text" dimatikan.
      await tester.tap(item, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text(_judulJelajah), findsOneWidget);
      final searchBar = tester.widget<SearchBar>(find.byType(SearchBar));
      expect(searchBar.controller?.text, mataKuliah);
    });

    testWidgets('di Sirkel Saya, mengetuk tanggal tanpa sesi menampilkan pesan kosong',
        (tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light(), home: const SirkelSayaScreen()),
      );
      await tester.pumpAndSettle();

      // Data awal: sirkel yang diikuti bertemu Rabu, Kamis, dan Sabtu, jadi
      // hari Jumat pada minggu mana pun tidak punya sesi.
      await tester.tap(find.text(SirkelSayaStrings.namaHariSingkat[4]));
      await tester.pumpAndSettle();

      expect(find.text(SirkelSayaStrings.tidakAdaSesiJudul), findsOneWidget);
      // Iterasi 5: tidak ada lagi "Tampilkan semua"; diganti tombol sesi berikutnya.
      expect(find.text('Tampilkan semua'), findsNothing);
      expect(find.textContaining('Sesi berikutnya:'), findsOneWidget);
    });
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

    testWidgets('regresi tab basi: nama baru langsung tampil setelah pindah tab',
        (tester) async {
      await pasangShell(tester, const Size(360, 800));
      expect(find.text('Budi'), findsNothing);

      DummyData.ubahProfil(nama: 'Budi Santoso');
      await pulangKeBeranda(tester);

      expect(find.text('Budi'), findsOneWidget);
    });

    testWidgets('setelah semua notifikasi dibaca dan Beranda di-build ulang, Badge hilang',
        (tester) async {
      await pasangShell(tester, const Size(360, 800));
      expect(badgeTampil(tester), isTrue);

      DummyData.tandaiSemuaNotifikasiDibaca();
      await pulangKeBeranda(tester);

      expect(badgeTampil(tester), isFalse);
    });

    testWidgets('notifikasi mentor bisa diketuk dan membuka tab Profil',
        (tester) async {
      // Nadia belum memenuhi syarat mentor, jadi dipakai akun kakak tingkat.
      masukSebagaiKakakTingkat();
      DummyData.ajukanMentor(mataKuliah: ['Kalkulus I']);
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
        MaterialApp(theme: AppTheme.light(), home: Scaffold(body: avatar)),
      );
    }

    testWidgets('tanpa foto dengan nama menampilkan inisial "BS"', (tester) async {
      await pasangAvatar(
        tester,
        const UserAvatar(imagePath: '', nama: 'Budi Santoso'),
      );
      expect(find.text('BS'), findsOneWidget);
    });

    testWidgets('tanpa foto dan tanpa nama menampilkan ikon person', (tester) async {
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
      expect(teksMulai(DateTime(2026, 11, 5, 19), sekarang), 'Mulai 3 hari lagi');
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
        SirkelSayaStrings.sedangBerlangsung,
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
    testWidgets('chevron kanan mengganti daftar ke sesi minggu berikutnya',
        (tester) async {
      aturUkuran(tester, const Size(360, 800));
      final sekarang = DateTime.now();
      final mingguDepan = mingguDari(
        DateTime(sekarang.year, sekarang.month, sekarang.day + 7),
      );
      final jadwal = DummyData.jadwalSesi;
      // Iterasi 5: tanggal terpilih ikut pindah ke hari yang sama di minggu depan
      // (atau tanggal bersesi pertama bila hari itu kosong).
      final awal = tanggalAwalTerpilih(mingguDari(sekarang), jadwal, sekarang);
      final tujuan = tanggalSetelahPindahMinggu(mingguDepan, jadwal, awal.weekday);
      final judulTujuan = tanggalPanjang(tujuan);

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light(), home: const SirkelSayaScreen()),
      );
      await tester.pumpAndSettle();
      // Minggu ini: tanggal minggu depan belum boleh tampil sebagai judul.
      expect(find.text(judulTujuan), findsNothing);

      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();

      final rentang = SirkelSayaStrings.rentangMinggu(
        tanggalSingkat(mingguDepan.first),
        tanggalSingkat(mingguDepan.last),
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
      final sesi = Sesi(sirkelId: sirkelId, waktu: DateTime.now().add(jarakKeSesi));
      await tester.pumpWidget(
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
      );
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();
    }

    FilledButton tombolMasuk(WidgetTester tester) => tester.widget<FilledButton>(
          find.ancestor(
            of: find.text(SirkelSayaStrings.masukSesi),
            matching: find.byWidgetPredicate((w) => w is FilledButton),
          ),
        );

    testWidgets('sheet: "Masuk sesi" nonaktif untuk sesi lebih dari 15 menit lagi',
        (tester) async {
      await bukaSheet(tester, const Duration(days: 2));

      expect(tombolMasuk(tester).onPressed, isNull);
      expect(
        find.text(SirkelSayaStrings.bantuanMasuk(batasMasukAwal.inMinutes)),
        findsOneWidget,
      );
    });

    testWidgets('sheet: "Masuk sesi" aktif 10 menit sebelum sesi', (tester) async {
      await bukaSheet(tester, const Duration(minutes: 10));
      expect(tombolMasuk(tester).onPressed, isNotNull);
    });

    testWidgets('sheet: "Salin tautan" berubah menjadi "Tautan disalin"',
        (tester) async {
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

    testWidgets('sheet sirkel offline memakai "Lihat lokasi" dengan ikon place',
        (tester) async {
      // s2 (Struktur Data) bertemu offline di Perpustakaan Lt. 2.
      await bukaSheet(tester, const Duration(minutes: 10), sirkelId: 's2');

      expect(find.text(SirkelSayaStrings.lihatLokasi), findsOneWidget);
      expect(find.text(SirkelSayaStrings.masukSesi), findsNothing);
      expect(
        find.descendant(
          of: find.byWidgetPredicate((w) => w is FilledButton),
          matching: find.byIcon(Icons.place),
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
      DummyData.ajukanMentor(mataKuliah: ['Kalkulus I']);
      final akun = saringNotifikasi(DummyData.notifikasi, KategoriNotifikasi.akun);

      expect(akun, isNotEmpty);
      expect(
        akun.every((n) =>
            n.jenis == JenisNotifikasi.lencana ||
            n.jenis == JenisNotifikasi.mentor),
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
        MaterialApp(theme: AppTheme.light(), home: const NotifikasiScreen()),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('chip "Sirkel" menyembunyikan notifikasi lencana', (tester) async {
      await pasangNotifikasi(tester);
      expect(find.textContaining('Rajin Hadir'), findsOneWidget);

      final labelSirkel = NotifikasiStrings.labelKategori(KategoriNotifikasi.sirkel);
      // Deretan chip bisa digulir ke samping; pastikan chip terlihat dulu.
      final chipSirkel = find.widgetWithText(ChoiceChip, labelSirkel);
      await tester.ensureVisible(chipSirkel);
      await tester.pumpAndSettle();
      await tester.tap(chipSirkel);
      await tester.pumpAndSettle();

      expect(find.textContaining('Rajin Hadir'), findsNothing);
      expect(find.textContaining('Cheat Sheet'), findsOneWidget);
    });

    testWidgets('geser notifikasi ke kanan menandainya sudah dibaca',
        (tester) async {
      await pasangNotifikasi(tester);
      bool belumDibaca() =>
          DummyData.notifikasi.firstWhere((n) => n.id == 'n2').belumDibaca;
      expect(belumDibaca(), isTrue);

      await tester.drag(find.textContaining('Cheat Sheet'), const Offset(500, 0));
      await tester.pumpAndSettle();

      expect(belumDibaca(), isFalse);
      // Item tidak hilang, hanya status bacanya yang berubah.
      expect(find.textContaining('Cheat Sheet'), findsOneWidget);
    });
  });
  group('Iterasi 5: bahasa Indonesia untuk widget bawaan', () {
    testWidgets('tooltip tombol kembali bawaan berbunyi "Kembali"',
        (tester) async {
      aturUkuran(tester, const Size(360, 800));
      // Lokalisasi sama dengan SirkelApp (locale id + delegate GlobalMaterial…).
      await tester.pumpWidget(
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
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(body: SingleChildScrollView(child: isi)),
        ),
      );
    }

    testWidgets('HariIniCard: label → mata kuliah → judul → mentor → jam',
        (tester) async {
      final s3 = DummyData.cariSirkel('s3')!;
      await pasangWidget(
        tester,
        HariIniCard(
          sirkel: s3,
          sesi: Sesi(sirkelId: 's3', waktu: rabu),
          label: BerandaStrings.hariIni,
          bisaMasuk: false,
          onBukaSesi: () {},
        ),
      );

      double y(String teks) => tester.getTopLeft(find.text(teks)).dy;
      final jam = BerandaStrings.jamMode('16.00', BerandaStrings.offline);
      expect(y(BerandaStrings.hariIni), lessThan(y('BASIS DATA')));
      expect(y('BASIS DATA'), lessThan(y('Normalisasi 1NF–3NF')));
      expect(y('Normalisasi 1NF–3NF'), lessThan(y('Kevin Halim')));
      expect(y('Kevin Halim'), lessThan(y(jam)));
      // Nama mentor tanpa "·" atau kata Mentor; anggota ditulis jelas.
      expect(find.text('Normalisasi 1NF–3NF · Kevin'), findsNothing);
      expect(find.text(BerandaStrings.jumlahAnggota(3)), findsOneWidget);
    });

    testWidgets('SesiCard: mata kuliah, judul, mentor, rentang jam, dan lokasi',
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
      expect(find.text('Ruang Diskusi B'), findsOneWidget);
    });

    testWidgets('SesiCard tampilkanTanggal + aksi: tanggal, status, "Lihat lokasi"',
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
      expect(find.text(SirkelSayaStrings.lihatLokasi), findsOneWidget);
    });

    Future<void> pasangSirkelSaya(WidgetTester tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light(), home: const SirkelSayaScreen()),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('jadwal dibuka dengan satu tanggal terpilih dan sesinya saja',
        (tester) async {
      final sekarang = DateTime.now();
      final jadwal = DummyData.jadwalSesi;
      final terpilih =
          tanggalAwalTerpilih(mingguDari(sekarang), jadwal, sekarang);
      final sesiTanggalItu =
          jadwal.where((s) => hariSama(s.waktu, terpilih)).toList();

      await pasangSirkelSaya(tester);

      expect(find.text(tanggalPanjang(terpilih)), findsOneWidget);
      expect(find.byType(SesiCard), findsNWidgets(sesiTanggalItu.length));
      expect(find.text('Tampilkan semua'), findsNothing);
    });

    testWidgets('jam tidak lagi berada di luar kartu sesi', (tester) async {
      final sekarang = DateTime.now();
      final jadwal = DummyData.jadwalSesi;
      final terpilih =
          tanggalAwalTerpilih(mingguDari(sekarang), jadwal, sekarang);
      final sesi = jadwal.where((s) => hariSama(s.waktu, terpilih)).toList();

      await pasangSirkelSaya(tester);

      if (sesi.isEmpty) return; // minggu tanpa sesi: tidak ada kartu untuk dicek
      final mulai = jamDari(sesi.first.waktu);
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

    testWidgets('tombol "Sesi berikutnya" memilih tanggal sesi itu',
        (tester) async {
      // Jumat minggu ini tidak punya sesi (lihat data awal).
      final jumat = mingguDari(DateTime.now())[4];
      final berikutnya = sesiBerikutnyaSetelah(DummyData.jadwalSesi, jumat)!;

      await pasangSirkelSaya(tester);
      await tester.tap(find.text(SirkelSayaStrings.namaHariSingkat[4]));
      await tester.pumpAndSettle();

      final tombol = find.textContaining('Sesi berikutnya:');
      await tester.ensureVisible(tombol);
      await tester.tap(tombol);
      await tester.pumpAndSettle();

      expect(find.text(SirkelSayaStrings.tidakAdaSesiJudul), findsNothing);
      expect(find.text(tanggalPanjang(berikutnya.waktu)), findsOneWidget);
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
      expect(tanggalSetelahPindahMinggu(minggu, daftar, 3), DateTime(2026, 11, 11));
      expect(tanggalSetelahPindahMinggu(minggu, daftar, 5), DateTime(2026, 11, 11));
    });
  });
  group('Iterasi 5 (5-C4, 5-C5): KRS, notifikasi, sesi offline, penilaian', () {
    // Lebar satu item carousel "Mata kuliahmu" (itemExtent di Beranda).
    const geserItemCarousel = 140.0;

    testWidgets('carousel berisi mata kuliah KRS + keterangan "KRS …"',
        (tester) async {
      await pasangShell(tester, const Size(360, 800));
      final carousel = find.byType(CarouselView);
      await tester.ensureVisible(carousel);
      await tester.pumpAndSettle();

      // CarouselView membangun item secara lazy: di 360 px hanya ±3 item yang
      // ada di pohon widget. Carousel digeser selebar satu item per langkah
      // sampai ujung, dan setiap mata kuliah yang pernah terbangun dicatat.
      final terlihat = <String>{};
      void catat() {
        for (final mk in DummyData.daftarMataKuliah) {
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
      // B. Inggris Akademik tidak ada di KRS Nadia, jadi tidak pernah tampil.
      expect(terlihat, isNot(contains('B. Inggris Akademik')));
      expect(find.textContaining('KRS '), findsOneWidget);
    });

    testWidgets('sheet Atur hanya menampilkan mata kuliah KRS', (tester) async {
      await pasangShell(tester, const Size(360, 800));

      await tester.ensureVisible(find.text(BerandaStrings.atur));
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

    testWidgets('chip notifikasi memakai Badge angka belum dibaca',
        (tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light(), home: const NotifikasiScreen()),
      );
      await tester.pumpAndSettle();
      final total =
          jumlahBelumDibaca(DummyData.notifikasi, KategoriNotifikasi.semua);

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
      );
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();
    }

    testWidgets('sheet offline: "Lihat lokasi" aktif walau sesi masih 2 hari lagi',
        (tester) async {
      // s2 offline di Perpustakaan Lt. 2.
      await bukaSheetSesi(tester, 's2');

      final tombol = tester.widget<FilledButton>(
        find.ancestor(
          of: find.text(SirkelSayaStrings.lihatLokasi),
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
    });

    testWidgets('kartu penilaian: beri 4 bintang → ulasan tersimpan, kartu hilang',
        (tester) async {
      final sesi = DummyData.sesiPerluDinilaiSejak(DateTime.now()).first;
      final sirkel = DummyData.cariSirkel(sesi.sirkelId)!;
      final jumlahAwal = DummyData.jumlahUlasan(sirkel.mentor.id);

      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light(), home: const SirkelSayaScreen()),
      );
      await tester.pumpAndSettle();

      final pertanyaan = find.textContaining(
        'Bagaimana sesi ${sirkel.mataKuliah}',
      );
      expect(pertanyaan, findsOneWidget);
      await tester.tap(find.text(SirkelSayaStrings.beriNilai));
      await tester.pumpAndSettle();

      // Kirim nonaktif sebelum bintang dipilih.
      final kirim = find.widgetWithText(FilledButton, SirkelSayaStrings.kirim);
      expect(tester.widget<FilledButton>(kirim).onPressed, isNull);

      await tester.tap(find.byTooltip(SirkelSayaStrings.labelBintang(4)));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'Penjelasannya runtut.');
      await tester.tap(kirim);
      await tester.pumpAndSettle();

      expect(find.text(SirkelSayaStrings.terimaKasihPenilaian), findsOneWidget);
      expect(pertanyaan, findsNothing);
      expect(DummyData.jumlahUlasan(sirkel.mentor.id), jumlahAwal + 1);
      final terbaru = DummyData.ulasanMentor(sirkel.mentor.id).first;
      expect(terbaru.bintang, 4);
      expect(terbaru.komentar, 'Penjelasannya runtut.');
    });
  });
  group('Iterasi 5 (5-C7): detail interaksi jadwal, penilaian, notifikasi', () {
    Future<void> pasangJadwal(WidgetTester tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light(), home: const SirkelSayaScreen()),
      );
      await tester.pumpAndSettle();
    }

    Alignment posisiPil(WidgetTester tester) => tester
        .widget<AnimatedAlign>(find.byKey(SirkelSayaScreen.kunciPilTanggal))
        .alignment as Alignment;

    testWidgets('memilih Kamis: pil bergeser ke Kamis dan daftar berisi sesinya',
        (tester) async {
      final kamis = mingguDari(DateTime.now())[3];
      final sesiKamis =
          DummyData.jadwalSesi.where((s) => hariSama(s.waktu, kamis)).toList();

      await pasangJadwal(tester);
      await tester.tap(find.text(SirkelSayaStrings.namaHariSingkat[3]));
      await tester.pumpAndSettle();

      // Indeks 3 dari 7 sel → Alignment.x = −1 + 2 × 3/6 = 0.
      expect(posisiPil(tester).x, closeTo(0, 1e-9));
      expect(find.text(tanggalPanjang(kamis)), findsOneWidget);
      expect(find.byType(SesiCard), findsNWidgets(sesiKamis.length));

      await tester.tap(find.text(SirkelSayaStrings.namaHariSingkat[0]));
      await tester.pumpAndSettle();
      expect(posisiPil(tester).x, closeTo(-1, 1e-9));
    });

    testWidgets('panah minggu berikutnya: strip berganti ke minggu depan',
        (tester) async {
      final depan = mingguDari(DateTime.now().add(const Duration(days: 7)));

      await pasangJadwal(tester);
      await tester.tap(find.byTooltip(SirkelSayaStrings.mingguBerikutnya));
      await tester.pumpAndSettle();

      expect(
        find.text(
          SirkelSayaStrings.rentangMinggu(
            tanggalSingkat(depan.first),
            tanggalSingkat(depan.last),
          ),
        ),
        findsOneWidget,
      );
      // Setelah animasi geser selesai hanya satu strip (satu pil) tersisa.
      expect(find.byKey(SirkelSayaScreen.kunciPilTanggal), findsOneWidget);
    });

    testWidgets('bintang terisi berurutan sampai bintang yang diketuk',
        (tester) async {
      await pasangJadwal(tester);
      await tester.tap(find.text(SirkelSayaStrings.beriNilai));
      await tester.pumpAndSettle();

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

    testWidgets('tandai semua dibaca: titik & latar belum-dibaca memudar',
        (tester) async {
      aturUkuran(tester, const Size(360, 800));
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light(), home: const NotifikasiScreen()),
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
}
