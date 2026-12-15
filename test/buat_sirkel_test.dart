import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sirkel_mobile/core/theme/app_theme.dart';
import 'package:sirkel_mobile/core/utils/responsive.dart';
import 'package:sirkel_mobile/data/dummy/dummy_data.dart';
import 'package:sirkel_mobile/data/models/app_user.dart';
import 'package:sirkel_mobile/data/models/notifikasi.dart';
import 'package:sirkel_mobile/data/models/sesi.dart';
import 'package:sirkel_mobile/data/models/sirkel.dart';
import 'package:sirkel_mobile/data/util/waktu_data.dart';
import 'package:sirkel_mobile/features/buat_sirkel/buat_sirkel_screen.dart';
import 'package:sirkel_mobile/features/buat_sirkel/buat_sirkel_strings.dart';
import 'package:sirkel_mobile/features/buat_sirkel/buka_buat_sirkel.dart';
import 'package:sirkel_mobile/features/materi/detail_materi_screen.dart';
import 'package:sirkel_mobile/features/materi/materi_strings.dart';
import 'package:sirkel_mobile/features/materi/pembaca_materi_screen.dart';
import 'package:sirkel_mobile/features/profil/profil_strings.dart';
import 'package:sirkel_mobile/features/sirkel/detail_sirkel_screen.dart';
import 'package:sirkel_mobile/features/sirkel/sirkel_strings.dart';
import 'package:sirkel_mobile/routes/app_routes.dart';
import 'package:sirkel_mobile/shared/widgets/cover_image.dart';
import 'package:sirkel_mobile/shared/widgets/ikon_simpan.dart';
import 'package:sirkel_mobile/shared/widgets/materi_card.dart';
import 'package:sirkel_mobile/shared/widgets/mode_badge.dart';
import 'package:sirkel_mobile/shared/widgets/sirkel_card.dart';

/// NIM kakak tingkat (angkatan 2023, Teknik Informatika) yang tidak ada di data
/// contoh, sehingga data akademiknya dibentuk dari NIM: Kalkulus I A,
/// B. Inggris Akademik A-, Basis Data B.
const nimKakakTingkat = '231100001';

/// NIM mahasiswa baru angkatan 2026 (Sistem Informasi).
const nimMahasiswaBaru = '261200123';

/// Acuan waktu tetap untuk test syarat semester: Senin, 7 Desember 2026.
final desember2026 = DateTime(2026, 12, 7, 9);

/// Masuk sebagai akun baru kakak tingkat yang memenuhi syarat mentor.
void masukSebagaiKakakTingkat() => DummyData.daftarAkun(
      nama: 'Budi Santoso',
      nim: nimKakakTingkat,
      email: 'budi@kampus.ac.id',
      kataSandi: 'rahasia1',
    );

/// Sirkel Kalkulus I baru dengan pengguna aktif sebagai mentor terverifikasi.
String buatSirkelKalkulus({String judul = 'Latihan Integral'}) {
  DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
  return DummyData.tambahSirkel(
    mataKuliah: 'Kalkulus I',
    judul: judul,
    deskripsi: 'Latihan soal integral tak tentu bersama-sama.',
    mode: ModeBelajar.online,
    lokasi: 'Zoom',
    hari: 'Senin & Rabu',
    jam: '16.00',
    kuota: 6,
    cover: DummyData.cariSirkel('s1')!.cover,
  );
}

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

  group('Data iterasi 2 (unit test)', () {
    Sirkel denganHari(String hari) =>
        DummyData.cariSirkel('s1')!.copyWith(hari: hari);

    test('daftarNomorHari: "Senin & Rabu" → [1, 3]', () {
      expect(denganHari('Senin & Rabu').daftarNomorHari, [1, 3]);
    });

    test('daftarNomorHari: satu hari dan tiga hari', () {
      expect(denganHari('Kamis').daftarNomorHari, [4]);
      expect(denganHari('Senin, Rabu & Jumat').daftarNomorHari, [1, 3, 5]);
    });

    test('setelah tambahSirkel, jadwalSesi memuat sesi sirkel baru', () {
      final id = buatSirkelKalkulus();

      expect(DummyData.jadwalSesi.any((s) => s.sirkelId == id), isTrue);
      expect(DummyData.adalahMentorSirkel(id), isTrue);
    });

    test('setelah gabung("s4"), jadwalSesi memuat sesi s4', () {
      expect(DummyData.jadwalSesi.any((s) => s.sirkelId == 's4'), isFalse);

      DummyData.gabung('s4');

      expect(DummyData.jadwalSesi.any((s) => s.sirkelId == 's4'), isTrue);
    });

    test('semua sesi belum selesai dan tidak lebih dari 14 hari ke depan', () {
      final sebelum = DateTime.now();
      final jadwal = DummyData.jadwalSesi;
      final sesudah = DateTime.now();

      expect(jadwal, isNotEmpty);
      for (final s in jadwal) {
        // Sesi yang sedang berlangsung boleh ada, asalkan belum selesai.
        expect(s.waktu.add(Sesi.durasi).isAfter(sebelum), isTrue);
        expect(
          s.waktu.isAfter(sesudah.add(const Duration(days: 14))),
          isFalse,
        );
      }
    });

    test('pukul 19.30, sesi s1 19.00 hari itu (sedang berlangsung) masih ada', () {
      // Kamis 5 Nov 2026 pukul 19.30; sesi s1 Kamis 19.00 baru selesai 20.30.
      final jadwal = DummyData.jadwalSesiSejak(DateTime(2026, 11, 5, 19, 30));
      final s1 = jadwal.where((s) => s.sirkelId == 's1').toList();

      expect(s1.first.waktu, DateTime(2026, 11, 5, 19));
      expect(jadwal.first.waktu, DateTime(2026, 11, 5, 19));
    });

    test('pukul 20.31, sesi s1 hari itu sudah selesai dan tidak dihitung', () {
      // Kamis 5 Nov 2026 pukul 20.31: sesi 19.00–20.30 sudah selesai.
      final jadwal = DummyData.jadwalSesiSejak(DateTime(2026, 11, 5, 20, 31));
      final s1 = jadwal.where((s) => s.sirkelId == 's1').toList();

      expect(s1.first.waktu, DateTime(2026, 11, 12, 19));
      // Terurut dari yang paling awal.
      for (var i = 1; i < jadwal.length; i++) {
        expect(jadwal[i].waktu.isBefore(jadwal[i - 1].waktu), isFalse);
      }
    });

    test('tandaiSemuaNotifikasiDibaca membuat adaNotifikasiBaru false', () {
      expect(DummyData.adaNotifikasiBaru, isTrue);

      DummyData.tandaiSemuaNotifikasiDibaca();

      expect(DummyData.adaNotifikasiBaru, isFalse);
    });

    test('toggleSimpanMateri dua kali mengembalikan status awal', () {
      final awal = DummyData.materiDisimpan('m1');

      DummyData.toggleSimpanMateri('m1');
      expect(DummyData.materiDisimpan('m1'), !awal);

      DummyData.toggleSimpanMateri('m1');
      expect(DummyData.materiDisimpan('m1'), awal);
    });

    test('ubahProfil mengganti nama di pengguna aktif dan anggota sirkel', () {
      DummyData.ubahProfil(nama: 'Budi Santoso');

      expect(DummyData.penggunaAktif.nama, 'Budi Santoso');
      // Prodi dari data akademik, tidak ikut berubah.
      expect(DummyData.penggunaAktif.prodi, 'Sistem Informasi');
      final anggotaS1 = DummyData.cariSirkel('s1')!.anggota;
      expect(anggotaS1.any((a) => a.nama == 'Budi Santoso'), isTrue);
      expect(anggotaS1.any((a) => a.nama == 'Nadia Putri'), isFalse);
    });
  });

  group('Data iterasi 3 (unit test)', () {
    // Kamis 5 Nov 2026 pukul 20.31: sesi Kalkulus I (Kamis 19.00–20.30) hari itu sudah selesai.
    final kamisMalam = DateTime(2026, 11, 5, 20, 31);

    String buatSirkelBaru() => buatSirkelKalkulus();

    test('pengingat sesi merujuk sirkel dari sesi pertama jadwal', () {
      final sesiPertama = DummyData.jadwalSesiSejak(kamisMalam).first;
      final pengingat = DummyData.notifikasiSejak(kamisMalam).first;

      expect(pengingat.id, DummyData.idPengingatSesi);
      expect(pengingat.jenis, JenisNotifikasi.sesi);
      expect(pengingat.sirkelId, sesiPertama.sirkelId);
      // Sesi pertama setelah Kamis malam: Struktur Data, Sabtu 7 Nov 10.00.
      expect(pengingat.teks, contains('Struktur Data'));
      expect(pengingat.teks, contains('Sabtu, 7 Nov'));
    });

    test('label pengingat memakai "Hari ini" dan "Besok"', () {
      // Rabu 4 Nov 08.00 → Basis Data hari ini pukul 16.00.
      expect(
        DummyData.notifikasiSejak(DateTime(2026, 11, 4, 8)).first.teks,
        contains('Hari ini pukul 16.00'),
      );
      // Rabu 4 Nov 17.31 (Basis Data 16.00–17.30 sudah selesai) → Kalkulus I besok pukul 19.00.
      expect(
        DummyData.notifikasiSejak(DateTime(2026, 11, 4, 17, 31)).first.teks,
        contains('Besok pukul 19.00'),
      );
    });

    test('notifikasi statis "dimulai 1 jam lagi" sudah tidak ada', () {
      final daftar = DummyData.notifikasi;
      expect(daftar.any((n) => n.teks.contains('dimulai 1 jam lagi')), isFalse);
      expect(daftar.any((n) => n.id == 'n1'), isFalse);
    });

    test('gabung("s4") menambah notifikasi diterima yang belum dibaca', () {
      DummyData.gabung('s4');

      final baru = DummyData.notifikasi
          .where((n) => n.jenis == JenisNotifikasi.diterima && n.sirkelId == 's4')
          .toList();
      expect(baru, hasLength(1));
      expect(baru.single.belumDibaca, isTrue);
      expect(baru.single.teks, contains('Statistika · Uji Hipotesis'));
    });

    test('keluarSirkel("s1") menghapus s1 dari sirkelDiikuti dan jadwalSesi', () {
      final anggotaAwal = DummyData.cariSirkel('s1')!.anggota.length;

      DummyData.keluarSirkel('s1');

      expect(DummyData.sirkelDiikuti.any((s) => s.id == 's1'), isFalse);
      expect(DummyData.jadwalSesi.any((s) => s.sirkelId == 's1'), isFalse);
      expect(DummyData.cariSirkel('s1')!.anggota.length, anggotaAwal - 1);
    });

    test('keluarSirkel diabaikan untuk sirkel yang mentornya pengguna aktif', () {
      final id = buatSirkelBaru();

      DummyData.keluarSirkel(id);

      expect(DummyData.sudahGabung(id), isTrue);
      expect(DummyData.jadwalSesi.any((s) => s.sirkelId == id), isTrue);
    });

    test('ajukanMentor: status menjadi menunggu dan ada notifikasi mentor', () {
      masukSebagaiKakakTingkat();
      expect(DummyData.statusMentor, StatusMentor.peserta);

      DummyData.ajukanMentor(mataKuliah: ['Kalkulus I']);

      expect(DummyData.statusMentor, StatusMentor.menunggu);
      expect(
        DummyData.notifikasi
            .any((n) => n.jenis == JenisNotifikasi.mentor && n.gambar == null),
        isTrue,
      );
    });

    test('tambahSirkel ditolak bila mata kuliah belum terverifikasi', () {
      final jumlahAwal = DummyData.semuaSirkel.length;
      String coba() => DummyData.tambahSirkel(
            mataKuliah: 'Statistika',
            judul: 'Latihan Uji-t',
            deskripsi: 'Latihan soal uji-t dari awal sampai kesimpulan.',
            mode: ModeBelajar.offline,
            lokasi: 'Ruang Diskusi A',
            hari: 'Selasa',
            jam: '10.00',
            kuota: 6,
            cover: DummyData.cariSirkel('s4')!.cover,
          );

      // Peserta biasa: ditolak.
      expect(coba(), isEmpty);
      // Mentor Kalkulus I membuat sirkel Statistika: tetap ditolak.
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      expect(coba(), isEmpty);
      expect(DummyData.semuaSirkel.length, jumlahAwal);
    });

    test('tambahSirkel oleh mentor: peran tetap dan ada notifikasi terbit', () {
      final id = buatSirkelBaru();

      expect(id, isNotEmpty);
      // Menerbitkan sirkel tidak mengubah status peran.
      expect(DummyData.statusMentor, StatusMentor.mentor);
      expect(
        DummyData.notifikasi
            .any((n) => n.sirkelId == id && n.teks.contains('Latihan Integral')),
        isTrue,
      );
    });

    test('pengajuan mentor disetujui otomatis setelah lamaPeninjauanMentor', () {
      masukSebagaiKakakTingkat();
      final diajukan = DateTime(2026, 11, 4, 10);
      DummyData.ajukanMentor(mataKuliah: ['Kalkulus I'], sekarang: diajukan);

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
      // Kabar "disetujui" tampil paling atas dan belum dibaca.
      final kabar = DummyData.notifikasiSejak(setelah).first;
      expect(kabar.id, DummyData.idMentorDisetujui);
      expect(kabar.belumDibaca, isTrue);
    });

    test('sirkelTersimpan dan materiTersimpan: terakhir disimpan paling atas', () {
      DummyData.toggleSimpanSirkel('s2');
      DummyData.toggleSimpanSirkel('s5');
      DummyData.toggleSimpanMateri('m1');
      DummyData.toggleSimpanMateri('m3');

      expect(DummyData.sirkelTersimpan.map((s) => s.id).toList(), ['s5', 's2']);
      expect(DummyData.materiTersimpan.map((m) => m.id).toList(), ['m3', 'm1']);
    });

    test('daftarAkun: akun baru tanpa foto, Nadia tetap di sirkelnya', () {
      masukSebagaiKakakTingkat();

      expect(DummyData.penggunaAktif.avatar, isEmpty);
      expect(DummyData.penggunaAktif.id, isNot('u1'));
      // Nadia adalah orang lain sekarang; datanya di sirkel tidak berubah.
      final diS1 =
          DummyData.cariSirkel('s1')!.anggota.firstWhere((a) => a.id == 'u1');
      expect(diS1.nama, 'Nadia Putri');
      expect(diS1.avatar, isNotEmpty);
    });

    test('pengingat yang sudah dibaca tampil belum dibaca lagi bila sesinya berganti',
        () {
      DummyData.tandaiSemuaNotifikasiDibaca();
      expect(DummyData.adaNotifikasiBaru, isFalse);
      final sirkelLama = DummyData.notifikasi.first.sirkelId!;

      DummyData.keluarSirkel(sirkelLama);

      final pengingat = DummyData.notifikasi.first;
      expect(pengingat.id, DummyData.idPengingatSesi);
      expect(pengingat.sirkelId, isNot(sirkelLama));
      expect(pengingat.belumDibaca, isTrue);
    });

    test('rentangHalaman membagi halaman materi rata ke setiap bagian', () {
      final m1 = DummyData.cariMateri('m1')!; // 12 hlm, 4 bagian
      expect(m1.rentangHalaman(0), (awal: 1, akhir: 3));
      expect(m1.rentangHalaman(3), (awal: 10, akhir: 12));

      final m2 = DummyData.cariMateri('m2')!; // 1 hlm, 3 bagian
      expect(m2.rentangHalaman(2), (awal: 1, akhir: 1));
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
        MaterialApp(theme: AppTheme.light(), home: const BuatSirkelScreen()),
      );
    }

    Finder tombolTerbitkan() =>
        find.widgetWithText(FilledButton, BuatSirkelStrings.terbitkan);

    Future<void> tekanTerbitkan(WidgetTester tester) async {
      await tester.ensureVisible(tombolTerbitkan());
      await tester.tap(tombolTerbitkan());
      await tester.pump();
    }

    testWidgets('judul kosong menampilkan pesan validasi dan sirkel tidak bertambah',
        (tester) async {
      await pasangLayar(tester);
      final jumlahAwal = DummyData.semuaSirkel.length;

      await tekanTerbitkan(tester);

      expect(find.text(BuatSirkelStrings.judulWajib), findsOneWidget);
      expect(find.text(BuatSirkelStrings.hariWajib), findsOneWidget);
      expect(DummyData.semuaSirkel.length, jumlahAwal);
    });

    testWidgets('setelah judul diisi, pesan validasi judul hilang',
        (tester) async {
      await pasangLayar(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, BuatSirkelStrings.judulSirkel),
        'Belajar Kalkulus',
      );
      await tekanTerbitkan(tester);

      expect(find.text(BuatSirkelStrings.judulWajib), findsNothing);
      // Hari masih kosong, jadi validasi hari tetap muncul.
      expect(find.text(BuatSirkelStrings.hariWajib), findsOneWidget);
    });

    testWidgets('stepper kuota tidak bisa turun di bawah 2', (tester) async {
      await pasangLayar(tester);
      final kurangi = find.byTooltip(BuatSirkelStrings.kurangiKuota);
      await tester.ensureVisible(kurangi);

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
      await tester.ensureVisible(kolomJam);

      // Ketukan diterima GestureDetector di luar AbsorbPointer, bukan oleh teksnya.
      await tester.tap(kolomJam, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.byType(TimePickerDialog), findsOneWidget);
    });

    testWidgets('Pembaca materi: "Bagian 1 dari 4", lalu Berikutnya ke bagian 2',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      final m1 = DummyData.cariMateri('m1')!;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: PembacaMateriScreen(materi: m1),
        ),
      );

      expect(find.textContaining('Bagian 1 dari 4'), findsOneWidget);
      expect(find.text(m1.catatan.first), findsOneWidget);

      await tester.tap(find.text(MateriStrings.berikutnya));
      await tester.pumpAndSettle();

      expect(find.textContaining('Bagian 2 dari 4'), findsOneWidget);
    });
  });

  group('bukaBuatSirkel: hanya mentor yang bisa membuat sirkel (widget test)', () {
    /// Memasang satu tombol yang memanggil bukaBuatSirkel, plus route Buat Sirkel.
    Future<void> pasangTombol(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          routes: {AppRoutes.buatSirkel: (_) => const BuatSirkelScreen()},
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
      );
      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();
    }

    testWidgets('peserta semester 1: Ajukan membuka form, "Belum memenuhi syarat"',
        (tester) async {
      await pasangTombol(tester);

      expect(find.text(BuatSirkelStrings.khususMentorJudul), findsOneWidget);
      await tester.tap(find.text(BuatSirkelStrings.ajukanMentor));
      await tester.pumpAndSettle();

      // Iterasi 5: tombol membuka form pengajuan, bukan langsung mengajukan.
      expect(find.text(ProfilStrings.ajukanJudul), findsOneWidget);
      expect(find.text(ProfilStrings.belumMemenuhiJudul), findsOneWidget);
      expect(find.text('Minimal semester 3'), findsOneWidget);
      expect(DummyData.statusMentor, StatusMentor.peserta);
    });

    testWidgets('peserta kakak tingkat: dialog "Khusus mentor", Ajukan → status menunggu',
        (tester) async {
      masukSebagaiKakakTingkat();
      await pasangTombol(tester);

      expect(find.text(BuatSirkelStrings.khususMentorJudul), findsOneWidget);
      expect(find.byType(BuatSirkelScreen), findsNothing);

      await tester.tap(find.text(BuatSirkelStrings.ajukanMentor));
      await tester.pumpAndSettle();

      // Form pengajuan: pilih Kalkulus I (nilai A) lalu Ajukan.
      await tester.tap(find.widgetWithText(CheckboxListTile, 'Kalkulus I'));
      await tester.pumpAndSettle();
      final ajukan =
          find.widgetWithText(FilledButton, ProfilStrings.ajukanJumlah(1));
      await tester.ensureVisible(ajukan);
      await tester.tap(ajukan);
      await tester.pumpAndSettle();

      expect(DummyData.statusMentor, StatusMentor.menunggu);
      expect(find.text(ProfilStrings.pengajuanDikirim), findsOneWidget);
    });

    testWidgets('sedang ditinjau: dialog status, form tidak terbuka',
        (tester) async {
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
  group('Iterasi 5: data akademik (unit test)', () {
    test('cariDataAkademik: data contoh Nadia (mahasiswa baru) dari SIAKAD', () {
      final nadia = DummyData.cariDataAkademik('261200017')!;

      expect(nadia.prodi, 'Sistem Informasi');
      expect(nadia.angkatan, 2026);
      expect(semesterSaatIni(nadia.angkatan, desember2026), 1);
      expect(nadia.krs, hasLength(4));
      expect(nadia.transkrip, isEmpty);
    });

    test('cariDataAkademik: NIM baru dibentuk dari angkatan dan kode prodi', () {
      final lama =
          DummyData.cariDataAkademik(nimKakakTingkat, sekarang: desember2026)!;
      expect(lama.prodi, 'Teknik Informatika');
      expect(lama.angkatan, 2023);
      expect(lama.transkrip['Kalkulus I'], 'A');
      expect(lama.transkrip.values, contains('B'));

      final baru =
          DummyData.cariDataAkademik(nimMahasiswaBaru, sekarang: desember2026)!;
      expect(baru.prodi, 'Sistem Informasi');
      expect(baru.angkatan, 2026);
      expect(baru.krs, ['Kalkulus I', 'B. Inggris Akademik', 'Basis Data']);
      expect(baru.transkrip, isEmpty);
    });

    test('cariDataAkademik: NIM tidak valid → null', () {
      expect(DummyData.cariDataAkademik('12345'), isNull); // bukan 9 digit
      expect(DummyData.cariDataAkademik('239900001'), isNull); // kode prodi 99
      // Angkatan 2027 belum ada pada Desember 2026.
      expect(
        DummyData.cariDataAkademik('271100001', sekarang: desember2026),
        isNull,
      );
    });

    test('semesterSaatIni dan labelTahunAkademik', () {
      expect(semesterSaatIni(2026, desember2026), 1);
      expect(semesterSaatIni(2025, desember2026), 3);
      expect(semesterSaatIni(2024, DateTime(2027, 3, 1)), 6);
      expect(semesterSaatIni(2027, desember2026), 0);
      expect(labelTahunAkademik(desember2026), '2026/2027 Ganjil');
      expect(labelTahunAkademik(DateTime(2027, 3, 1)), '2026/2027 Genap');
    });

    test('mataKuliahKrs Nadia mengikuti KRS dengan urutan daftarMataKuliah', () {
      expect(
        DummyData.mataKuliahKrs,
        ['Kalkulus I', 'Struktur Data', 'Basis Data', 'Statistika'],
      );
    });
  });

  group('Iterasi 5: syarat & pengajuan mentor (unit test)', () {
    test('cekSyaratMentor: lolos, nilai kurang, dan belum menempuh', () {
      masukSebagaiKakakTingkat();

      final kalkulus =
          DummyData.cekSyaratMentor('Kalkulus I', sekarang: desember2026);
      expect(kalkulus.lolos, isTrue);
      expect(kalkulus.alasan, 'Nilai A');

      final basisData =
          DummyData.cekSyaratMentor('Basis Data', sekarang: desember2026);
      expect(basisData.lolos, isFalse);
      expect(basisData.alasan, 'Nilai B (minimal A-)');

      final statistika =
          DummyData.cekSyaratMentor('Statistika', sekarang: desember2026);
      expect(statistika.lolos, isFalse);
      expect(statistika.alasan, 'Belum menempuh mata kuliah ini');
    });

    test('cekSyaratMentor: mahasiswa semester 1 → "Minimal semester 3"', () {
      DummyData.daftarAkun(
        nama: 'Citra Lestari',
        nim: nimMahasiswaBaru,
        email: 'citra@kampus.ac.id',
        kataSandi: 'rahasia1',
      );

      final hasil =
          DummyData.cekSyaratMentor('Kalkulus I', sekarang: desember2026);
      expect(hasil.lolos, isFalse);
      expect(hasil.alasan, 'Minimal semester 3');
    });

    test('Nadia (semester 1) tidak punya mata kuliah yang bisa diajukan', () {
      expect(
        DummyData.cekSyaratMentor('Kalkulus I', sekarang: desember2026).alasan,
        'Minimal semester 3',
      );
      expect(DummyData.mataKuliahBisaDiajukan, isEmpty);

      DummyData.ajukanMentor(mataKuliah: ['Kalkulus I']);

      expect(DummyData.statusMentor, StatusMentor.peserta);
      expect(
        DummyData.notifikasi.any((n) => n.jenis == JenisNotifikasi.mentor),
        isFalse,
      );
    });

    test('mataKuliahBisaDiajukan kakak tingkat: hanya nilai A/A-', () {
      masukSebagaiKakakTingkat();
      expect(
        DummyData.mataKuliahBisaDiajukan,
        ['Kalkulus I', 'B. Inggris Akademik'],
      );
    });

    test('ajukanMentor per mata kuliah: yang tidak lolos dibuang, disetujui 30 detik',
        () {
      masukSebagaiKakakTingkat();
      final diajukan = DateTime(2026, 12, 7, 10);

      DummyData.ajukanMentor(
        mataKuliah: ['Kalkulus I', 'Basis Data', 'Statistika'],
        sekarang: diajukan,
      );

      expect(DummyData.statusMentorSejak(diajukan), StatusMentor.menunggu);
      expect(DummyData.mataKuliahMentorSejak(diajukan), isEmpty);
      expect(
        DummyData.notifikasiSejak(diajukan).any(
          (n) => n.teks.contains('untuk 1 mata kuliah sedang diverifikasi'),
        ),
        isTrue,
      );

      final setelah = diajukan.add(DummyData.lamaPeninjauanMentor);
      expect(DummyData.mataKuliahMentorSejak(setelah), ['Kalkulus I']);
      expect(
        DummyData.notifikasiSejak(setelah).first.teks,
        contains('Kalkulus I'),
      );
    });

    test('mataKuliahMentorAktif kosong untuk peserta, terisi untuk mentor', () {
      expect(DummyData.mataKuliahMentorAktif, isEmpty);

      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);

      expect(DummyData.mataKuliahMentorAktif, ['Kalkulus I']);
    });

    test('mentor contoh: mata kuliah terverifikasi beserta nilainya', () {
      expect(
        DummyData.mataKuliahTerverifikasi('u2'),
        ['Kalkulus I', 'B. Inggris Akademik'],
      );
      expect(DummyData.nilaiMataKuliah('u2', 'Kalkulus I'), 'A');
      expect(DummyData.nilaiMataKuliah('u6', 'Basis Data'), 'A');
      expect(DummyData.nilaiMataKuliah('u1', 'Kalkulus I'), isNull);
    });

    test('manfaat mentor: sesi dipandu, jam membimbing, sertifikat', () {
      expect(DummyData.sesiDipandu('u2'), 24);
      expect(DummyData.jamMembimbing('u2'), 36);
      expect(DummyData.sertifikatTersedia('u2'), isTrue);
      // 6 sesi = 9 jam, belum mencapai 10 jam.
      expect(DummyData.jamMembimbing('u6'), 9);
      expect(DummyData.sertifikatTersedia('u6'), isFalse);
      // Mentor baru belum memandu sesi apa pun.
      buatSirkelKalkulus();
      expect(DummyData.sesiDipandu(DummyData.penggunaAktif.id), 0);
    });
  });

  group('Iterasi 5: ulasan, laporan, akun (unit test)', () {
    // Kamis 5 Nov 2026 20.31: sesi s1 (Kamis 19.00–20.30) baru saja selesai.
    final kamisMalam = DateTime(2026, 11, 5, 20, 31);

    test('ratingMentor = rata-rata ulasan, jumlahUlasan sesuai data', () {
      expect(DummyData.jumlahUlasan('u3'), 3);
      expect(DummyData.ratingMentor('u3'), closeTo((5 + 4 + 5) / 3, 0.001));
      expect(DummyData.ratingMentor('u2'), 5.0);
    });

    test('sesiPerluDinilaiSejak: sesi selesai 7 hari terakhir, terbaru di atas', () {
      final daftar = DummyData.sesiPerluDinilaiSejak(kamisMalam);

      // Kamis 5 Nov (s1), Rabu 4 Nov (s3), Sabtu 31 Okt (s2).
      expect(daftar.map((s) => s.sirkelId).toList(), ['s1', 's3', 's2']);
      expect(daftar.first.waktu, DateTime(2026, 11, 5, 19));
    });

    test('beriPenilaian menambah ulasan dan sesi tidak perlu dinilai lagi', () {
      final sesi = DummyData.sesiPerluDinilaiSejak(kamisMalam).first;
      final jumlahAwal = DummyData.jumlahUlasan('u2');

      DummyData.beriPenilaian(sesi: sesi, bintang: 4, komentar: 'Jelas sekali.');

      expect(DummyData.jumlahUlasan('u2'), jumlahAwal + 1);
      final terbaru = DummyData.ulasanMentor('u2').first;
      expect(terbaru.namaPenulis, 'Nadia Putri');
      expect(terbaru.bintang, 4);
      expect(
        DummyData.sesiPerluDinilaiSejak(kamisMalam).any(
          (s) => s.sirkelId == sesi.sirkelId && s.waktu == sesi.waktu,
        ),
        isFalse,
      );
    });

    test('laporkanSirkel menyimpan laporan dan menambah notifikasi', () {
      DummyData.laporkanSirkel(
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

    test('tambahSirkel menyimpan deskripsi dan lokasi yang diisi', () {
      final id = buatSirkelKalkulus();
      final sirkel = DummyData.cariSirkel(id)!;

      expect(sirkel.deskripsi, 'Latihan soal integral tak tentu bersama-sama.');
      expect(sirkel.lokasi, 'Zoom');
    });

    test('sirkel offline contoh memakai ruang kampus, online memakai platform', () {
      for (final s in DummyData.semuaSirkel) {
        final daftar = s.mode == ModeBelajar.offline
            ? DummyData.ruangKampus
            : DummyData.platformOnline;
        expect(daftar, contains(s.lokasi));
      }
    });

    test('daftarAkun: data dari NIM, peserta, tanpa sirkel, jam belajar 0', () {
      final berhasil = DummyData.daftarAkun(
        nama: 'Budi Santoso',
        nim: nimKakakTingkat,
        email: 'budi@kampus.ac.id',
        kataSandi: 'rahasia1',
      );

      expect(berhasil, isTrue);
      final budi = DummyData.penggunaAktif;
      expect(budi.prodi, 'Teknik Informatika');
      expect(budi.angkatan, '2023');
      expect(budi.nim, nimKakakTingkat);
      expect(DummyData.statusMentor, StatusMentor.peserta);
      expect(DummyData.sirkelDiikuti, isEmpty);
      expect(DummyData.jumlahJamBelajar, 0);
      // Notifikasi milik akun demo Nadia tidak ikut tampil.
      expect(
        DummyData.notifikasi.any((n) => n.teks.contains('Rajin Hadir')),
        isFalse,
      );
    });

    test('daftarAkun dengan NIM tidak dikenal gagal tanpa mengubah data', () {
      final berhasil = DummyData.daftarAkun(
        nama: 'Budi Santoso',
        nim: '239900001',
        email: 'budi@kampus.ac.id',
        kataSandi: 'rahasia1',
      );

      expect(berhasil, isFalse);
      expect(DummyData.penggunaAktif.nama, 'Nadia Putri');
    });

    test('ubahKataSandi: gagal bila sandi lama salah atau sama, berhasil bila benar',
        () {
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
      expect(DummyData.cocokKataSandi('Baru1234!'), isTrue);
      expect(DummyData.cocokKataSandi(DummyData.kataSandiContoh), isFalse);
    });

    test('jumlahJamBelajar: Nadia 24 jam + 1,5 jam per sesi yang selesai', () {
      expect(DummyData.jumlahJamBelajar, 24);
      expect(formatJam(DummyData.jumlahJamBelajar), '24');

      // 8 hari kemudian: setiap sirkel mingguan (s1, s2, s3) pasti sudah bersesi.
      final nanti = DateTime.now().add(const Duration(days: 8));
      final jam = DummyData.jumlahJamBelajarSejak(nanti);
      expect(jam, greaterThanOrEqualTo(24 + 3 * DummyData.jamPerSesi));
      expect((jam - 24) % DummyData.jamPerSesi, 0);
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
      await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: layar));
    }

    testWidgets('MateriCard: mata kuliah sebagai overline, tanpa "PDF ·"',
        (tester) async {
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

      expect(find.text('KALKULUS I'), findsOneWidget);
      expect(find.text('Rangkuman Limit Fungsi'), findsOneWidget);
      expect(find.text('Raka Pratama'), findsOneWidget);
      expect(find.textContaining('PDF ·'), findsNothing);
      // Overline berada di atas judul.
      expect(
        tester.getTopLeft(find.text('KALKULUS I')).dy,
        lessThan(tester.getTopLeft(find.text('Rangkuman Limit Fungsi')).dy),
      );
    });

    testWidgets('Detail Materi: judul AppBar dan baris info teks biasa',
        (tester) async {
      await pasangHp(tester, const DetailMateriScreen(materiId: 'm1'));

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text(MateriStrings.judulDetail),
        ),
        findsOneWidget,
      );
      expect(
        find.text(MateriStrings.infoMateri('PDF', 12, '2 hari lalu')),
        findsOneWidget,
      );
      // Info tidak lagi berupa chip yang tampak seperti tombol.
      expect(find.byType(Chip), findsNothing);
      // Hierarki: mata kuliah → judul → info. Judul juga tertulis kecil di
      // "kertas" pratinjau, jadi diambil yang terakhir (bagian info).
      double y(String teks) => tester.getTopLeft(find.text(teks).last).dy;
      expect(y('KALKULUS I'), lessThan(y('Rangkuman Limit Fungsi')));
      expect(
        y('Rangkuman Limit Fungsi'),
        lessThan(y(MateriStrings.infoMateri('PDF', 12, '2 hari lalu'))),
      );
    });
  });
  group('Iterasi 5 (5-E3): form Buat Sirkel lengkap (widget test)', () {
    Future<void> pasangForm(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          routes: {AppRoutes.detailSirkel: (_) => const DetailSirkelScreen()},
          home: const BuatSirkelScreen(),
        ),
      );
    }

    Future<void> ketukPilihan(WidgetTester tester, Finder f) async {
      await tester.ensureVisible(f);
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Finder kolomDeskripsi() =>
        find.widgetWithText(TextFormField, BuatSirkelStrings.deskripsi);

    Future<void> terbitkan(WidgetTester tester) async {
      final tombol = find.widgetWithText(FilledButton, BuatSirkelStrings.terbitkan);
      await tester.ensureVisible(tombol);
      await tester.tap(tombol);
      await tester.pumpAndSettle();
    }

    testWidgets('bantuan mata kuliah dan chip Sabtu tampil', (tester) async {
      await pasangForm(tester);

      expect(find.text(BuatSirkelStrings.mataKuliahBantuan), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'Sab'), findsOneWidget);
    });

    testWidgets('deskripsi & lokasi wajib; deskripsi pendek ditolak', (tester) async {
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

    testWidgets('mode Offline: pilihan lokasi hanya ruang kampus', (tester) async {
      await pasangForm(tester);

      await ketukPilihan(tester, find.text(BuatSirkelStrings.offline));
      await ketukPilihan(tester, find.byType(DropdownMenu<String>).last);

      expect(
        find.widgetWithText(MenuItemButton, 'Ruang Diskusi A'),
        findsWidgets,
      );
      expect(find.widgetWithText(MenuItemButton, 'Zoom'), findsNothing);
    });

    testWidgets('form lengkap menyimpan deskripsi, lokasi, dan hari Sabtu',
        (tester) async {
      await pasangForm(tester);
      const deskripsi = 'Latihan soal limit dan turunan, bawa catatan kuliah.';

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
      await ketukPilihan(tester, find.widgetWithText(MenuItemButton, 'Zoom').last);
      await ketukPilihan(tester, find.widgetWithText(FilterChip, 'Sab'));

      // Jam lewat time picker: langsung OK memakai jam bawaan.
      final kolomJam = find.text(BuatSirkelStrings.jam);
      await tester.ensureVisible(kolomJam);
      await tester.tap(kolomJam, warnIfMissed: false);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      final jumlahAwal = DummyData.semuaSirkel.length;
      await terbitkan(tester);

      expect(DummyData.semuaSirkel.length, jumlahAwal + 1);
      final baru = DummyData.semuaSirkel.first;
      expect(baru.deskripsi, deskripsi);
      expect(baru.lokasi, 'Zoom');
      expect(baru.hari, 'Sabtu');
      expect(baru.daftarNomorHari, [6]);
      // Detail Sirkel yang terbuka menampilkan deskripsi & lokasi isian form.
      expect(find.byType(DetailSirkelScreen), findsOneWidget);
      expect(find.text(deskripsi), findsOneWidget);
      expect(find.text('Zoom'), findsOneWidget);
    });
  });
  group('Iterasi 5 (5-E4): pratinjau Buat Sirkel & detail materi', () {
    Future<void> pasangForm(WidgetTester tester, {Size ukuran = const Size(360, 800)}) async {
      tester.view.physicalSize = ukuran * 3.0;
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light(), home: const BuatSirkelScreen()),
      );
    }

    Finder diPratinjau(Finder f) =>
        find.descendant(of: find.byType(SirkelCard), matching: f);

    testWidgets('pratinjau mengikuti judul, mata kuliah, dan mode', (tester) async {
      await pasangForm(tester);
      expect(find.byType(SirkelCard), findsOneWidget);
      expect(diPratinjau(find.text(BuatSirkelStrings.judulPratinjau)),
          findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, BuatSirkelStrings.judulSirkel),
        'Kupas Limit',
      );
      await tester.pumpAndSettle();
      expect(diPratinjau(find.text('Kupas Limit')), findsOneWidget);

      final dropdownMk = find.byType(DropdownMenu<String>).first;
      await tester.ensureVisible(dropdownMk);
      await tester.tap(dropdownMk);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, 'Kalkulus I').last);
      await tester.pumpAndSettle();
      expect(diPratinjau(find.text('KALKULUS I')), findsOneWidget);

      final offline = find.text(BuatSirkelStrings.offline).first;
      await tester.ensureVisible(offline);
      await tester.tap(offline);
      await tester.pumpAndSettle();
      final badge = tester.widget<ModeBadge>(diPratinjau(find.byType(ModeBadge)));
      expect(badge.mode, ModeBelajar.offline);
    });

    testWidgets('kolom lokasi berganti lewat AnimatedSwitcher saat mode diganti',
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
      await tester.ensureVisible(offline);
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
    });

    testWidgets('stepper kuota naik/turun dan pratinjau ikut berubah',
        (tester) async {
      await pasangForm(tester);
      final tambah = find.byTooltip(BuatSirkelStrings.tambahKuota);
      await tester.ensureVisible(tambah);
      await tester.tap(tambah);
      await tester.pumpAndSettle();
      expect(find.text('7'), findsOneWidget);
      expect(diPratinjau(find.text(SirkelStrings.sisaKursi(7))), findsOneWidget);

      await tester.tap(find.byTooltip(BuatSirkelStrings.kurangiKuota));
      await tester.tap(find.byTooltip(BuatSirkelStrings.kurangiKuota));
      await tester.pumpAndSettle();
      expect(find.text('5'), findsOneWidget);
      expect(diPratinjau(find.text(SirkelStrings.sisaKursi(5))), findsOneWidget);
    });

    testWidgets('layar lebar: form di kiri, pratinjau di kanan', (tester) async {
      await pasangForm(tester, ukuran: const Size(1280, 800));
      final kartu = tester.getTopLeft(find.byType(SirkelCard));
      final judul = tester.getTopLeft(
        find.widgetWithText(TextFormField, BuatSirkelStrings.judulSirkel),
      );
      expect(kartu.dx, greaterThan(judul.dx));
    });

    testWidgets('Hero sampul ada di MateriCard dan pratinjau Detail Materi',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      final materi = DummyData.cariMateri('m1')!;
      final tag = MateriCard.tagSampul('ruang', materi.id);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          routes: {
            AppRoutes.detailMateri: (_) => const DetailMateriScreen(),
          },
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

    testWidgets('Pembaca Materi: bilah progres terisi sesuai bagian',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      final materi = DummyData.cariMateri('m1')!;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: PembacaMateriScreen(materi: materi),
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
    testWidgets('sebelum memilih: sampul netral, bukan sampul Kalkulus',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light(), home: const BuatSirkelScreen()),
      );

      Finder diPratinjau(Finder f) =>
          find.descendant(of: find.byType(SirkelCard), matching: f);
      expect(diPratinjau(find.byType(CoverImage)), findsNothing);
      expect(diPratinjau(find.text(BuatSirkelStrings.pilihSampul)),
          findsOneWidget);

      // Setelah mata kuliah dipilih, sampul bawaan mata kuliah itu dipakai.
      final dropdownMk = find.byType(DropdownMenu<String>).first;
      await tester.ensureVisible(dropdownMk);
      await tester.tap(dropdownMk);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, 'Kalkulus I').last);
      await tester.pumpAndSettle();

      expect(diPratinjau(find.byType(CoverImage)), findsOneWidget);
      expect(diPratinjau(find.text(BuatSirkelStrings.pilihSampul)),
          findsNothing);
    });
  });
}
