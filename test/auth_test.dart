import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sirkel_mobile/core/theme/app_theme.dart';
import 'package:sirkel_mobile/data/dummy/akun_data.dart';
import 'package:sirkel_mobile/data/dummy/dummy_data.dart';
import 'package:sirkel_mobile/data/models/app_user.dart';
import 'package:sirkel_mobile/data/util/waktu_data.dart';
import 'package:sirkel_mobile/features/auth/auth_strings.dart';
import 'package:sirkel_mobile/features/auth/auth_validator.dart';
import 'package:sirkel_mobile/features/auth/daftar_screen.dart';
import 'package:sirkel_mobile/features/auth/masuk_screen.dart';
import 'package:sirkel_mobile/features/auth/widgets/auth_brand_panel.dart';
import 'package:sirkel_mobile/features/auth/widgets/indikator_sandi.dart';
import 'package:sirkel_mobile/features/onboarding/onboarding_screen.dart';
import 'package:sirkel_mobile/features/onboarding/onboarding_strings.dart';
import 'package:sirkel_mobile/features/profil/lencana_progres.dart';
import 'package:sirkel_mobile/features/profil/profil_screen.dart';
import 'package:sirkel_mobile/features/profil/profil_strings.dart';
import 'package:sirkel_mobile/features/profil/simpanan_screen.dart';
import 'package:sirkel_mobile/features/profil/widgets/lencana_item.dart';
import 'package:sirkel_mobile/routes/app_routes.dart';
import 'package:sirkel_mobile/shared/widgets/app_logo.dart';
import 'package:sirkel_mobile/shared/widgets/page_indicator.dart';
import 'package:sirkel_mobile/shared/widgets/spinner_tombol.dart';
import 'package:sirkel_mobile/state/auth_provider.dart';
import 'package:sirkel_mobile/state/provider_aplikasi.dart';

/// Penanda halaman tujuan setelah Masuk/Daftar berhasil (pengganti MainShell khusus di test ini).
const _tandaBeranda = 'Halaman Beranda (uji)';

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

  /// Menggulir sampai [target] terlihat, lalu mengetuknya.
  Future<void> ketuk(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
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
      await isiDanMasuk(tester, AkunData.nadia.email, 'salah123');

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
    testWidgets('tombol Buat akun nonaktif sebelum checkbox dicentang', (
      tester,
    ) async {
      await pasang(tester, const DaftarScreen());

      FilledButton tombol() => tester.widget<FilledButton>(tombolBuatAkun());
      expect(tombol().onPressed, isNull);

      await ketuk(tester, find.byType(Checkbox));
      expect(tombol().onPressed, isNotNull);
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
      expect(find.byType(AppLogo), findsOneWidget);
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

    testWidgets('Nadia (semester 1): sheet "Belum memenuhi syarat"', (
      tester,
    ) async {
      await pasangProfil(tester);

      await ketuk(tester, find.text(ProfilStrings.jadiMentor));

      // Transkrip Nadia masih kosong dan baru semester 1.
      expect(find.text(ProfilStrings.belumMemenuhiJudul), findsOneWidget);
      expect(find.text(ProfilStrings.minimalSemester(3)), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, ProfilStrings.ajukan),
        findsNothing,
      );
      expect(DummyData.statusMentor, StatusMentor.peserta);
    });

    testWidgets('kakak tingkat: Basis Data (B) nonaktif, Kalkulus I diajukan', (
      tester,
    ) async {
      masukSebagaiKakakTingkat();
      await pasangProfil(tester);

      await ketuk(tester, find.text(ProfilStrings.jadiMentor));

      CheckboxListTile tile(String mk) => tester.widget<CheckboxListTile>(
        find.widgetWithText(CheckboxListTile, mk),
      );
      expect(tile('Basis Data').onChanged, isNull);
      expect(
        find.descendant(
          of: find.widgetWithText(CheckboxListTile, 'Basis Data'),
          matching: find.text('Nilai B (minimal A-)'),
        ),
        findsOneWidget,
      );
      // Tombol Ajukan nonaktif sebelum ada mata kuliah dipilih.
      final belumPilih = find.widgetWithText(
        FilledButton,
        ProfilStrings.ajukan,
      );
      expect(tester.widget<FilledButton>(belumPilih).onPressed, isNull);

      await ketuk(tester, find.widgetWithText(CheckboxListTile, 'Kalkulus I'));
      // Iterasi 5.4: label tombol menyebut jumlah mata kuliah terpilih.
      final ajukan = find.widgetWithText(
        FilledButton,
        ProfilStrings.ajukanJumlah(1),
      );
      expect(ajukan, findsOneWidget);
      await ketuk(tester, ajukan);

      expect(DummyData.statusMentor, StatusMentor.menunggu);
      expect(find.text(ProfilStrings.pengajuanDikirim), findsOneWidget);
      // Status tampil sekali di kepala; tombol Jadi mentor hilang.
      expect(find.text(ProfilStrings.peranMenunggu), findsOneWidget);
      expect(find.text(ProfilStrings.sedangDiverifikasi), findsOneWidget);
      expect(find.text(ProfilStrings.jadiMentor), findsNothing);
      // Kartu manfaat hanya untuk mentor.
      expect(find.text(ProfilStrings.manfaatMentor), findsNothing);
      // Persetujuan otomatis 30 detik: Kalkulus I terverifikasi sesuai pilihan.
      final nanti = DateTime.now().add(const Duration(seconds: 31));
      expect(DummyData.statusMentorSejak(nanti), StatusMentor.mentor);
      expect(DummyData.mataKuliahMentorSejak(nanti), ['Kalkulus I']);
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
      expect(find.text(ProfilStrings.peranMentor), findsOneWidget);
      expect(find.text(ProfilStrings.jadiMentor), findsNothing);
      await tester.ensureVisible(find.text(ProfilStrings.manfaatMentor));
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

      expect(find.text('Rangkuman Limit Fungsi'), findsOneWidget);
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
        ProfilStrings.lencanaSesiPertama,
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
      final krs = DummyData.cariDataAkademik('261200123')!.krs.length;
      expect(
        find.text(AuthStrings.ringkasAkademik('Sistem Informasi', 2026, krs)),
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
        final krs = DummyData.cariDataAkademik('261200123')!.krs.length;
        final ringkas = find.text(
          AuthStrings.ringkasAkademik('Sistem Informasi', 2026, krs),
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
    Color warnaLabel(WidgetTester tester, String teks) => tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(ProfilScreen.kunciLabelPeran),
            matching: find.text(teks),
          ),
        )
        .style!
        .color!;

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

    testWidgets(
      'menunggu: "Menunggu tinjauan" tertiary + "Sedang diverifikasi"',
      (tester) async {
        masukSebagaiKakakTingkat();
        AuthProvider().ajukanMentor(['Kalkulus I']);
        await pasang(tester, const ProfilScreen());

        expect(find.byType(Chip), findsNothing);
        expect(
          warnaLabel(tester, ProfilStrings.peranMenunggu),
          skema(tester).tertiary,
        );
        expect(find.text(ProfilStrings.sedangDiverifikasi), findsOneWidget);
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
}
