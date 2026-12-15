import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sirkel_mobile/core/constants/app_assets.dart';
import 'package:sirkel_mobile/core/constants/app_motion.dart';
import 'package:sirkel_mobile/core/theme/app_theme.dart';
import 'package:sirkel_mobile/data/dummy/dummy_data.dart';
import 'package:sirkel_mobile/data/models/sirkel.dart';
import 'package:sirkel_mobile/features/jelajah/filter_sheet.dart';
import 'package:sirkel_mobile/features/jelajah/jelajah_screen.dart';
import 'package:sirkel_mobile/features/jelajah/jelajah_strings.dart';
import 'package:sirkel_mobile/features/sirkel/detail_sirkel_screen.dart';
import 'package:sirkel_mobile/features/sirkel/gabung_dialog.dart';
import 'package:sirkel_mobile/features/sirkel/sirkel_strings.dart';
import 'package:sirkel_mobile/features/sirkel/sirkel_waktu.dart';
import 'package:sirkel_mobile/routes/app_routes.dart';
import 'package:sirkel_mobile/shared/widgets/cover_image.dart';
import 'package:sirkel_mobile/shared/widgets/ikon_simpan.dart';
import 'package:sirkel_mobile/shared/widgets/mode_badge.dart';
import 'package:sirkel_mobile/shared/widgets/sirkel_card.dart';

/// Ukuran layar uji (logical pixel).
const hpPortrait = Size(360, 800);
const hpLandscape = Size(932, 430);
const desktop = Size(1280, 800);

/// Memasang [layar] dengan tema aplikasi pada [ukuran] (bawaan: HP portrait 360×800).
Future<void> pasang(
  WidgetTester tester,
  Widget layar, {
  Size ukuran = hpPortrait,
}) async {
  tester.view.physicalSize = ukuran;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: layar));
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

/// Ilustrasi di dalam dialog Gabung (satu-satunya Image di Dialog).
Finder get ilustrasiDialog => find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(Image),
    );

/// Membuat sirkel multi-hari lewat fungsi Buat Sirkel milik DummyData; Nadia jadi mentornya.
/// Sejak Iterasi 5 hanya mentor terverifikasi yang bisa membuat sirkel, jadi Nadia
/// dijadikan mentor Kalkulus I lebih dulu.
String buatSirkelSeninRabu() {
  DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
  return DummyData.tambahSirkel(
    mataKuliah: 'Kalkulus I',
    judul: 'Latihan Integral',
    deskripsi: 'Latihan soal integral tak tentu bersama-sama.',
    mode: ModeBelajar.online,
    lokasi: 'Google Meet',
    hari: 'Senin & Rabu',
    jam: '16.00',
    kuota: 6,
    cover: AppAssets.coverKalkulus,
  );
}

void main() {
  // Data DummyData statis; dikembalikan ke kondisi awal sebelum setiap test.
  setUp(DummyData.resetUntukTes);

  group('saringSirkel (unit test)', () {
    final semua = DummyData.semuaSirkel;
    List<String> idDari(List<Sirkel> daftar) => daftar.map((s) => s.id).toList();

    test('tanpa kata kunci dan filter mengembalikan semua sirkel', () {
      expect(saringSirkel(semua).length, semua.length);
    });

    test('pencarian mata kuliah tidak peka huruf besar/kecil', () {
      expect(idDari(saringSirkel(semua, kataKunci: 'KALKULUS')), ['s1']);
    });

    test('pencarian juga mencocokkan judul', () {
      expect(idDari(saringSirkel(semua, kataKunci: 'turunan')), ['s1']);
    });

    test('filter mode Online hanya menyisakan sirkel online', () {
      final hasil = saringSirkel(
        semua,
        filter: const FilterSirkel(mode: ModeBelajar.online),
      );
      expect(hasil, isNotEmpty);
      expect(hasil.every((s) => s.mode == ModeBelajar.online), isTrue);
    });

    test('kata kunci dan mode Offline bisa dikombinasikan', () {
      final hasil = saringSirkel(
        semua,
        kataKunci: 'data',
        filter: const FilterSirkel(mode: ModeBelajar.offline),
      );
      expect(idDari(hasil), unorderedEquals(['s2', 's3']));
    });

    test('filter hari Kamis', () {
      final hasil = saringSirkel(semua, filter: const FilterSirkel(hari: {'Kam'}));
      expect(idDari(hasil), unorderedEquals(['s1', 's7']));
    });

    test('"Minggu ini" dari hari Kamis menyisakan Kamis, Jumat, Sabtu', () {
      final hasil = saringSirkel(
        semua,
        mingguIni: true,
        hariIni: DateTime(2026, 10, 29), // Kamis
      );
      expect(idDari(hasil), unorderedEquals(['s1', 's7', 's2', 's4']));
    });

    test('"Hanya yang masih ada kursi" membuang sirkel penuh', () {
      final hasil = saringSirkel(
        semua,
        filter: const FilterSirkel(hanyaAdaKursi: true),
      );
      expect(hasil.every((s) => !s.penuh), isTrue);
    });
  });

  group('JelajahScreen (widget test)', () {
    Future<void> pasangLayar(WidgetTester tester) =>
        pasang(tester, const JelajahScreen());

    testWidgets('mengetik "kalkulus" hanya menyisakan satu SirkelCard',
        (tester) async {
      await pasangLayar(tester);
      expect(find.byType(SirkelCard), findsWidgets);

      await tester.enterText(find.byType(SearchBar), 'kalkulus');
      await tester.pump();

      expect(find.byType(SirkelCard), findsOneWidget);
      expect(find.text('Limit & Turunan'), findsOneWidget);
    });

    testWidgets('kata kunci tanpa hasil menampilkan EmptyState', (tester) async {
      await pasangLayar(tester);

      await tester.enterText(find.byType(SearchBar), 'zzz');
      await tester.pump();

      expect(find.byType(SirkelCard), findsNothing);
      expect(find.text(JelajahStrings.kosongJudul), findsOneWidget);
    });

    testWidgets('kataKunciAwal "Kalkulus" langsung menampilkan satu SirkelCard',
        (tester) async {
      await pasang(tester, const JelajahScreen(kataKunciAwal: 'Kalkulus'));

      expect(find.byType(SirkelCard), findsOneWidget);
    });

    testWidgets('"Minggu ini" di hari Minggu menampilkan pesan khusus',
        (tester) async {
      await pasang(tester, JelajahScreen(hariIni: DateTime(2026, 11, 1)));

      // Chip ada di baris yang bisa digeser; pastikan terlihat sebelum diketuk.
      final chip = find.text(JelajahStrings.chipMingguIni);
      await tester.ensureVisible(chip);
      await tester.pump();
      await tester.tap(chip);
      await tester.pump();

      expect(find.byType(SirkelCard), findsNothing);
      expect(find.text(JelajahStrings.kosongMingguIniJudul), findsOneWidget);
      expect(find.text(JelajahStrings.kosongJudul), findsNothing);
    });
  });

  group('Iterasi 2: hari majemuk & Minggu ini (unit test)', () {
    test('sirkel "Senin & Rabu" lolos filter hari Rab', () {
      final id = buatSirkelSeninRabu();
      final hasil = saringSirkel(
        DummyData.semuaSirkel,
        filter: const FilterSirkel(hari: {'Rab'}),
      );
      expect(hasil.map((s) => s.id), contains(id));
    });

    test('sirkel "Senin & Rabu" ikut "Minggu ini" pada hari Selasa', () {
      final id = buatSirkelSeninRabu();
      final hasil = saringSirkel(
        DummyData.semuaSirkel,
        mingguIni: true,
        hariIni: DateTime(2026, 10, 27), // Selasa
      );
      expect(hasil.map((s) => s.id), contains(id));
    });

    test('"Minggu ini" pada hari Minggu menghasilkan list kosong', () {
      final hasil = saringSirkel(
        DummyData.semuaSirkel,
        mingguIni: true,
        hariIni: DateTime(2026, 11, 1), // Minggu
      );
      expect(hasil, isEmpty);
    });

    test('"Minggu ini" diurutkan dari sesi terdekat', () {
      final hasil = saringSirkel(
        DummyData.semuaSirkel,
        mingguIni: true,
        hariIni: DateTime(2026, 10, 29), // Kamis
      );
      // Kamis 19.00 (s1) → Kamis 19.30 (s7) → Jumat (s4) → Sabtu (s2).
      expect(hasil.map((s) => s.id).toList(), ['s1', 's7', 's4', 's2']);
    });
  });

  group('DetailSirkelScreen (widget test)', () {
    testWidgets('mengetuk "Lihat" menampilkan Raka Pratama di bottom sheet',
        (tester) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));

      final lihat = find.text(SirkelStrings.lihat);
      await tester.ensureVisible(lihat);
      await tester.pumpAndSettle();
      await tester.tap(lihat);
      await tester.pumpAndSettle();

      final diSheet = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Raka Pratama'),
      );
      expect(diSheet, findsOneWidget);
    });

    testWidgets('mengetuk bookmark mengubah ikon menjadi Icons.bookmark',
        (tester) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
      expect(find.byIcon(Icons.bookmark), findsNothing);

      await tester.tap(find.byIcon(Icons.bookmark_border));
      await tester.pump();

      expect(find.byIcon(Icons.bookmark), findsOneWidget);
      expect(DummyData.sirkelDisimpan('s1'), isTrue);
    });

    testWidgets('sirkel buatan sendiri menampilkan "Kamu mentor sirkel ini"',
        (tester) async {
      final id = buatSirkelSeninRabu();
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
      expect(tester.getSize(find.byType(CoverImage)).height, 220);
    });

    testWidgets('header Detail 140 px di HP landscape 932×430', (tester) async {
      await pasang(
        tester,
        const DetailSirkelScreen(sirkelId: 's1'),
        ukuran: hpLandscape,
      );
      expect(tester.getSize(find.byType(CoverImage)).height, 140);
    });

    testWidgets('dialog Gabung menampilkan ilustrasi di desktop 1280×800',
        (tester) async {
      await bukaDialogGabung(tester, desktop);
      expect(ilustrasiDialog, findsOneWidget);
    });

    testWidgets('dialog Gabung di HP landscape: ilustrasi tampil di samping teks',
        (tester) async {
      await bukaDialogGabung(tester, hpLandscape);

      expect(ilustrasiDialog, findsOneWidget);
      // Iterasi 5: berdampingan, jadi tepi kanan ilustrasi di kiri judul.
      final kananIlustrasi = tester.getTopRight(ilustrasiDialog).dx;
      final kiriJudul =
          tester.getTopLeft(find.text(SirkelStrings.gabungJudul)).dx;
      expect(kananIlustrasi, lessThan(kiriJudul));
      // Tinggi ilustrasi tidak lebih dari 40% tinggi layar.
      expect(
        tester.getSize(ilustrasiDialog).height,
        lessThanOrEqualTo(hpLandscape.height * 0.4),
      );
    });

    testWidgets('dialog Gabung di HP potret: ilustrasi di atas judul',
        (tester) async {
      await bukaDialogGabung(tester, hpPortrait);

      final bawahIlustrasi = tester.getBottomLeft(ilustrasiDialog).dy;
      final atasJudul =
          tester.getTopLeft(find.text(SirkelStrings.gabungJudul)).dy;
      expect(bawahIlustrasi, lessThan(atasJudul));
    });
  });

  group('Iterasi 3: keluar sirkel & penanda simpan (widget test)', () {
    testWidgets('keluar sirkel s1: konfirmasi → tombol "Gabung sirkel" kembali',
        (tester) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
      expect(find.text(SirkelStrings.kamuAnggota), findsOneWidget);

      await tester.tap(find.text(SirkelStrings.keluarSirkel));
      await tester.pumpAndSettle();
      expect(find.text(SirkelStrings.keluarJudul('Limit & Turunan')),
          findsOneWidget);

      await tester.tap(find.text(SirkelStrings.keluar));
      await tester.pumpAndSettle();

      expect(find.text(SirkelStrings.gabung), findsOneWidget);
      expect(find.text(SirkelStrings.keluarBerhasil), findsOneWidget);
      expect(DummyData.sirkelDiikuti.map((s) => s.id), isNot(contains('s1')));
      expect(DummyData.jadwalSesi.any((sesi) => sesi.sirkelId == 's1'), isFalse);
    });

    testWidgets('"Batal" di dialog keluar tidak mengubah apa pun',
        (tester) async {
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

    testWidgets('sirkel buatan sendiri tidak menampilkan "Keluar sirkel"',
        (tester) async {
      final id = buatSirkelSeninRabu();
      await pasang(tester, DetailSirkelScreen(sirkelId: id));

      expect(find.text(SirkelStrings.keluarSirkel), findsNothing);
      expect(find.text(SirkelStrings.lihatJadwal), findsOneWidget);
    });

    testWidgets('SirkelCard menampilkan Icons.bookmark setelah disimpan',
        (tester) async {
      Widget kartu() => Scaffold(
            body: SirkelCard(sirkel: DummyData.cariSirkel('s1')!),
          );

      await pasang(tester, kartu());
      expect(find.byIcon(Icons.bookmark), findsNothing);

      DummyData.toggleSimpanSirkel('s1');
      await pasang(tester, kartu());
      expect(find.byIcon(Icons.bookmark), findsOneWidget);
    });
  });

  group('Iterasi 4: urutan hasil Jelajah (unit test)', () {
    final kamis = DateTime(2026, 10, 29);

    test('Jadwal terdekat dari Kamis berputar ke minggu depan', () {
      final hasil = saringSirkel(
        DummyData.semuaSirkel,
        filter: const FilterSirkel(urutan: UrutanSirkel.terdekat),
        hariIni: kamis,
      );
      // Kamis 19.00 → Kamis 19.30 → Jumat → Sabtu → Senin → Selasa → Rabu.
      expect(
        hasil.map((s) => s.id).toList(),
        ['s1', 's7', 's4', 's2', 's6', 's5', 's3'],
      );
    });

    test('Kursi terbanyak: sisa kursi tidak pernah naik', () {
      final hasil = saringSirkel(
        DummyData.semuaSirkel,
        filter: const FilterSirkel(urutan: UrutanSirkel.kursiTerbanyak),
      );
      for (var i = 1; i < hasil.length; i++) {
        expect(hasil[i].sisaKursi, lessThanOrEqualTo(hasil[i - 1].sisaKursi));
      }
    });

    test('Rating mentor: rating (rata-rata ulasan) tidak pernah naik', () {
      final hasil = saringSirkel(
        DummyData.semuaSirkel,
        filter: const FilterSirkel(urutan: UrutanSirkel.ratingMentor),
      );
      // Iterasi 5: sumbernya DummyData.ratingMentor, sama dengan Detail Sirkel.
      double rating(Sirkel s) => DummyData.ratingMentor(s.mentor.id) ?? 0;
      for (var i = 1; i < hasil.length; i++) {
        expect(rating(hasil[i]), lessThanOrEqualTo(rating(hasil[i - 1])));
      }
    });

    test('urutan tidak mengubah isi hasil, hanya posisinya', () {
      final biasa = saringSirkel(DummyData.semuaSirkel, kataKunci: 'data');
      final urut = saringSirkel(
        DummyData.semuaSirkel,
        kataKunci: 'data',
        filter: const FilterSirkel(urutan: UrutanSirkel.kursiTerbanyak),
      );
      expect(
        urut.map((s) => s.id),
        unorderedEquals(biasa.map((s) => s.id)),
      );
    });
  });

  group('Iterasi 4: jadwal bentrok (unit test)', () {
    Sirkel sirkel(String id) => DummyData.cariSirkel(id)!;

    test('State Management (Kamis 19.30) bentrok dengan Kalkulus I (Kamis 19.00)',
        () {
      expect(cariBentrok(sirkel('s7'), DummyData.sirkelDiikuti)?.id, 's1');
    });

    test('Statistika (Jumat 20.00) tidak bentrok dengan sirkel yang diikuti', () {
      expect(cariBentrok(sirkel('s4'), DummyData.sirkelDiikuti), isNull);
    });

    test('sesi berurutan pas (mulai 20.30, saat Kalkulus selesai) tidak bentrok',
        () {
      final berurutan = sirkel('s7').copyWith(jam: '20.30');
      expect(cariBentrok(berurutan, DummyData.sirkelDiikuti), isNull);
    });

    test('sirkel multi-hari "Senin & Kamis" 19.00 ikut terdeteksi bentrok', () {
      final multiHari = sirkel('s6').copyWith(hari: 'Senin & Kamis', jam: '19.00');
      expect(cariBentrok(multiHari, DummyData.sirkelDiikuti)?.id, 's1');
    });
  });

  group('Iterasi 4: gabung dengan jadwal bentrok (widget test)', () {
    Future<void> ketukGabung(WidgetTester tester) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's7'));
      await tester.tap(find.text(SirkelStrings.gabung));
      await tester.pumpAndSettle();
    }

    testWidgets('gabung s7 menampilkan peringatan; Batal tidak bergabung',
        (tester) async {
      await ketukGabung(tester);
      expect(find.text(SirkelStrings.bentrokJudul), findsOneWidget);

      await tester.tap(find.text(SirkelStrings.batal));
      await tester.pumpAndSettle();

      expect(DummyData.sudahGabung('s7'), isFalse);
      expect(find.text(SirkelStrings.gabung), findsOneWidget);
    });

    testWidgets('"Tetap gabung" bergabung dan membuka dialog berhasil',
        (tester) async {
      await ketukGabung(tester);

      await tester.tap(find.text(SirkelStrings.tetapGabung));
      await tester.pumpAndSettle();

      expect(DummyData.sudahGabung('s7'), isTrue);
      expect(find.text(SirkelStrings.gabungJudul), findsOneWidget);
    });

    testWidgets('gabung sirkel tanpa bentrok langsung membuka dialog berhasil',
        (tester) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's4'));
      await tester.tap(find.text(SirkelStrings.gabung));
      await tester.pumpAndSettle();

      expect(find.text(SirkelStrings.bentrokJudul), findsNothing);
      expect(find.text(SirkelStrings.gabungJudul), findsOneWidget);
    });
  });

  group('Iterasi 4: riwayat pencarian', () {
    test('kata dirapikan, kata kosong diabaikan', () {
      expect(perbaruiRiwayat([], '  Kalkulus '), ['Kalkulus']);
      expect(perbaruiRiwayat(['data'], '   '), ['data']);
    });

    test('kata yang sama tidak dobel dan naik ke paling atas', () {
      expect(perbaruiRiwayat(['data', 'Kalkulus'], 'kalkulus'), ['kalkulus', 'data']);
    });

    test('hanya 5 kata terbaru yang disimpan', () {
      var riwayat = <String>[];
      for (final kata in ['a', 'b', 'c', 'd', 'e', 'f']) {
        riwayat = perbaruiRiwayat(riwayat, kata);
      }
      expect(riwayat, ['f', 'e', 'd', 'c', 'b']);
    });

    testWidgets('Enter mencatat riwayat; chip riwayat memakai kata itu lagi',
        (tester) async {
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
    }) =>
        pasang(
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

    testWidgets('baris mentor: nama lengkap tanpa kata "Mentor"', (tester) async {
      await pasangKartu(tester, DummyData.cariSirkel('s1')!);

      expect(find.text('Raka Pratama'), findsOneWidget);
      expect(find.textContaining('Mentor'), findsNothing);
    });

    testWidgets('anggota lebih dari 3 ditulis "+N"', (tester) async {
      // s2 punya 6 anggota → 3 foto + "+3".
      await pasangKartu(tester, DummyData.cariSirkel('s2')!);
      expect(find.text('+3'), findsOneWidget);
    });

    testWidgets('kuota ditulis "Sisa N kursi", atau "Penuh" bila habis',
        (tester) async {
      final s1 = DummyData.cariSirkel('s1')!; // 5 dari 8
      await pasangKartu(tester, s1);
      expect(find.text(SirkelStrings.sisaKursi(3)), findsOneWidget);

      await pasangKartu(tester, s1.copyWith(kuota: s1.anggota.length));
      expect(find.text(SirkelStrings.penuh), findsOneWidget);
    });

    testWidgets('kartu tidak overflow di layar 320 px dan kartu selebar 200 px',
        (tester) async {
      // s4: 7 anggota (+4) dan sisa 1 kursi, isi baris bawah paling panjang.
      final s4 = DummyData.cariSirkel('s4')!;
      await pasangKartu(tester, s4, ukuran: const Size(320, 800));
      await pasangKartu(tester, s4, lebarKartu: 200);
      // Overflow akan menggagalkan test secara otomatis.
      expect(find.text(SirkelStrings.sisaKursi(1)), findsOneWidget);
    });

    test('urutAbjad mengurutkan salinan, daftar asli tetap', () {
      expect(urutAbjad(DummyData.daftarMataKuliah), [
        'B. Inggris Akademik',
        'Basis Data',
        'Kalkulus I',
        'Pemrograman Mobile',
        'Statistika',
        'Struktur Data',
      ]);
      expect(DummyData.daftarMataKuliah.first, 'Kalkulus I');
    });

    testWidgets('sheet Filter: chip mata kuliah tampil urut abjad', (tester) async {
      await pasang(tester, const JelajahScreen());
      await tester.tap(find.byTooltip(JelajahStrings.tooltipFilter));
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
      expect(label, urutAbjad(DummyData.daftarMataKuliah));
    });

    testWidgets('chip cepat tanpa "Semua", tidak terpotong, filter tetap bekerja',
        (tester) async {
      await pasang(tester, const JelajahScreen());

      final chip = find.byType(FilterChip);
      expect(chip, findsNWidgets(3));
      expect(find.widgetWithText(FilterChip, 'Semua'), findsNothing);
      // Semua chip berada utuh di dalam lebar layar 360 px.
      for (var i = 0; i < 3; i++) {
        expect(
          tester.getRect(chip.at(i)).right,
          lessThanOrEqualTo(hpPortrait.width),
        );
      }

      expect(find.text('Tree & Graph'), findsOneWidget); // s2 offline
      await tester.tap(find.widgetWithText(FilterChip, SirkelStrings.online));
      await tester.pump();
      expect(find.text('Tree & Graph'), findsNothing);
    });
  });
  group('Iterasi 5 (5-J4, 5-J5): Detail Sirkel tepercaya & laporkan', () {
    testWidgets('label mode/level statis, mentor terverifikasi, rating ulasan',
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
      expect(find.text(SirkelStrings.sisaKursi(s1.sisaKursi)), findsOneWidget);
    });

    testWidgets('ketuk kartu mentor membuka profil mentor berisi ulasan',
        (tester) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));

      final kartu = find.text(SirkelStrings.terverifikasi('A', 'Kalkulus I'));
      await tester.ensureVisible(kartu);
      await tester.pumpAndSettle();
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
      final ulasan = DummyData.ulasanMentor('u2').first;
      expect(
        find.descendant(of: sheet, matching: find.text(ulasan.komentar)),
        findsOneWidget,
      );
    });

    testWidgets('mentor tanpa ulasan: "Belum ada ulasan"', (tester) async {
      final id = buatSirkelSeninRabu();
      await pasang(tester, DetailSirkelScreen(sirkelId: id));

      final nama = find.text(DummyData.penggunaAktif.nama);
      await tester.ensureVisible(nama.first);
      await tester.pumpAndSettle();
      await tester.tap(nama.first);
      await tester.pumpAndSettle();

      expect(find.text(SirkelStrings.belumAdaUlasan), findsOneWidget);
    });

    testWidgets('sirkel offline: lokasi diberi keterangan "Di area kampus"',
        (tester) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's2'));
      expect(find.text(SirkelStrings.areaKampus), findsOneWidget);
    });

    testWidgets('Laporkan sirkel: pilih alasan → SnackBar & notifikasi baru',
        (tester) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
      final jumlahNotifikasi = DummyData.notifikasi.length;

      await tester.tap(find.byTooltip(SirkelStrings.lainnya));
      await tester.pumpAndSettle();
      await tester.tap(find.text(SirkelStrings.laporkan));
      await tester.pumpAndSettle();

      final kirim = find.widgetWithText(FilledButton, SirkelStrings.kirimLaporan);
      expect(tester.widget<FilledButton>(kirim).onPressed, isNull);

      await tester.tap(find.text('Lokasi tidak aman'));
      await tester.pump();
      await tester.ensureVisible(kirim);
      await tester.tap(kirim);
      await tester.pumpAndSettle();

      expect(find.text(SirkelStrings.laporanTerkirim), findsOneWidget);
      expect(DummyData.laporanTerkirim.single.alasan, 'Lokasi tidak aman');
      expect(DummyData.notifikasi.length, jumlahNotifikasi + 1);
    });
  });
  group('Iterasi 5 (5-J6): pola gerak & detail interaksi', () {
    testWidgets('AppMotion.durasi nol saat animasi dimatikan', (tester) async {
      late Duration normal;
      late Duration mati;
      await tester.pumpWidget(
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
      );

      expect(normal, AppMotion.sedang);
      expect(mati, Duration.zero);
    });

    testWidgets('Hero sampul: SirkelCard Jelajah → header Detail (tag sama)',
        (tester) async {
      tester.view.physicalSize = hpPortrait;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          routes: {
            AppRoutes.detailSirkel: (_) => const DetailSirkelScreen(),
          },
          home: const JelajahScreen(),
        ),
      );

      final kartu = find.byType(SirkelCard).first;
      final heroKartu = tester.widget<Hero>(
        find.descendant(of: kartu, matching: find.byType(Hero)),
      );
      final id = tester.widget<SirkelCard>(kartu).sirkel.id;
      expect(heroKartu.tag, SirkelCard.tagSampul('jelajah', id));

      await tester.tap(kartu);
      await tester.pumpAndSettle();

      final heroDetail = tester.widget<Hero>(
        find.descendant(
          of: find.byType(DetailSirkelScreen),
          matching: find.byType(Hero),
        ),
      );
      expect(heroDetail.tag, heroKartu.tag);
    });

    testWidgets('gabung: sisa kursi berkurang, tombol berganti, avatar muncul',
        (tester) async {
      // Sirkel yang belum diikuti, sisa kursi ≥ 2 (setelah gabung masih
      // "Sisa N kursi", bukan "Penuh"), dan jadwalnya tidak bentrok.
      final sirkel = DummyData.semuaSirkel.firstWhere(
        (s) =>
            !DummyData.sudahGabung(s.id) &&
            !DummyData.adalahMentorSirkel(s.id) &&
            s.sisaKursi >= 2 &&
            cariBentrok(s, DummyData.sirkelDiikuti) == null,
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
      // Avatar pengguna (nama depan) ada di baris anggota.
      expect(find.text(DummyData.penggunaAktif.nama.split(' ').first),
          findsOneWidget);
    });

    testWidgets('gabung ke s4 (sisa 1 kursi) menampilkan "Penuh"',
        (tester) async {
      expect(DummyData.cariSirkel('s4')!.sisaKursi, 1);
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's4'));
      expect(find.text(SirkelStrings.sisaKursi(1)), findsOneWidget);

      await tester.tap(find.text(SirkelStrings.gabung));
      await tester.pumpAndSettle();

      // Hitung turun berakhir di 0 → "Penuh" (aturan 5-J1), bukan "Sisa 0 kursi".
      expect(find.text(SirkelStrings.penuh), findsOneWidget);
      expect(find.text(SirkelStrings.sisaKursi(0)), findsNothing);
      expect(find.text(SirkelStrings.keluarSirkel), findsOneWidget);
    });

    testWidgets('bookmark Detail memakai IkonSimpan dan berganti ikon',
        (tester) async {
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

    testWidgets('baris "Online · Pemula" memakai ModeBadge polos (rata judul)',
        (tester) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
      expect(tester.widget<ModeBadge>(find.byType(ModeBadge)).polos, isTrue);
    });

    testWidgets('chip Online: jumlah hasil berganti dan kartu masuk dengan fade',
        (tester) async {
      await pasang(tester, const JelajahScreen());
      final semua = DummyData.semuaSirkel.length;
      expect(find.text(JelajahStrings.jumlahHasil(semua)), findsOneWidget);

      await tester.tap(find.widgetWithText(FilterChip, SirkelStrings.online));
      await tester.pumpAndSettle();

      final online = DummyData.semuaSirkel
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
    });

    testWidgets('dialog Gabung: ilustrasi tampil penuh setelah animasi',
        (tester) async {
      await bukaDialogGabung(tester, hpPortrait);

      final skala = find.ancestor(
        of: ilustrasiDialog,
        matching: find.byType(TweenAnimationBuilder<double>),
      );
      expect(skala, findsOneWidget);
      final opacity = tester.widget<Opacity>(
        find
            .ancestor(of: ilustrasiDialog, matching: find.byType(Opacity))
            .first,
      );
      expect(opacity.opacity, 1);
    });
  });
  group('Iterasi 5 (5.5): tindak lanjut gerak & ikon simpan', () {
    testWidgets('keluar sirkel: avatar pengguna dilepas dari baris setelah animasi',
        (tester) async {
      final awal = DummyData.cariSirkel('s1')!.sisaKursi;
      final namaDepan = DummyData.penggunaAktif.nama.split(' ').first;
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
      expect(find.text(namaDepan), findsOneWidget);

      await tester.tap(find.text(SirkelStrings.keluarSirkel));
      await tester.pumpAndSettle();
      await tester.tap(find.text(SirkelStrings.keluar));
      await tester.pumpAndSettle();

      // Data langsung berubah; avatar yang ditahan selama animasi sudah lepas.
      expect(DummyData.sudahGabung('s1'), isFalse);
      expect(find.text(namaDepan), findsNothing);
      expect(
        find.byKey(ValueKey('keluar-${DummyData.penggunaAktif.id}')),
        findsNothing,
      );
      expect(find.text(SirkelStrings.sisaKursi(awal + 1)), findsOneWidget);
    });

    testWidgets('penanda simpan di SirkelCard memakai IkonSimpan', (tester) async {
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
}
