import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sirkel_mobile/core/constants/app_assets.dart';
import 'package:sirkel_mobile/core/constants/app_motion.dart';
import 'package:sirkel_mobile/core/theme/app_theme.dart';
import 'package:sirkel_mobile/data/dummy/dummy_data.dart';
import 'package:sirkel_mobile/data/dummy/sirkel_data.dart';
import 'package:sirkel_mobile/data/models/sesi.dart';
import 'package:sirkel_mobile/data/models/sirkel.dart';
import 'package:sirkel_mobile/features/jelajah/filter_sheet.dart';
import 'package:sirkel_mobile/features/jelajah/jelajah_screen.dart';
import 'package:sirkel_mobile/features/jelajah/jelajah_strings.dart';
import 'package:sirkel_mobile/features/sirkel/detail_sirkel_screen.dart';
import 'package:sirkel_mobile/features/sirkel/gabung_dialog.dart';
import 'package:sirkel_mobile/features/sirkel/sirkel_strings.dart';
import 'package:sirkel_mobile/routes/app_routes.dart';
import 'package:sirkel_mobile/shared/widgets/cover_image.dart';
import 'package:sirkel_mobile/shared/widgets/ikon_simpan.dart';
import 'package:sirkel_mobile/shared/widgets/ketuk_tutup_keyboard.dart';
import 'package:sirkel_mobile/shared/widgets/mode_badge.dart';
import 'package:sirkel_mobile/shared/widgets/sirkel_card.dart';
import 'package:sirkel_mobile/state/provider_aplikasi.dart';
import 'package:sirkel_mobile/state/sirkel_provider.dart';

/// Membungkus [widget] dengan semua provider aplikasi. Bawaan: Nadia sudah masuk.
Widget pasangDenganProvider(Widget widget, {bool sudahMasuk = true}) =>
    ProviderAplikasi(sudahMasuk: sudahMasuk, child: widget);

/// SirkelProvider yang dipakai layar saat ini.
SirkelProvider sirkelDari(WidgetTester tester) =>
    tester.element(find.byType(Navigator).first).read<SirkelProvider>();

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

/// Ilustrasi di dalam dialog Gabung (satu-satunya Image di Dialog).
Finder get ilustrasiDialog =>
    find.descendant(of: find.byType(Dialog), matching: find.byType(Image));

/// Waktu sesi sirkel buatan test: besok pukul 16.00.
DateTime besokJam16() {
  final s = DateTime.now();
  return DateTime(s.year, s.month, s.day + 1, 16);
}

/// Membuat sirkel baru (besok 16.00) lewat fungsi Buat Sirkel; Nadia jadi
/// mentornya. Hanya mentor terverifikasi yang bisa membuat sirkel, jadi Nadia
/// dijadikan mentor Kalkulus I lebih dulu.
String buatSirkelBesok() {
  DummyData.jadikanMentorUntukTes(mataKuliah: ['Kalkulus I']);
  return DummyData.tambahSirkel(
    mataKuliah: 'Kalkulus I',
    judul: 'Latihan Integral',
    deskripsi: 'Latihan soal integral tak tentu bersama-sama.',
    mode: ModeBelajar.online,
    lokasi: 'Google Meet',
    waktuMulai: besokJam16(),
    kuota: 6,
    cover: AppAssets.coverKalkulus,
  );
}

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

    test('filter hari Kamis = sirkel yang tanggal sesinya hari Kamis', () {
      final hasil = saringSirkel(
        semua(),
        filter: const FilterSirkel(hari: {'Kam'}),
      );
      expect(
        idDari(hasil),
        unorderedEquals(
          idDari(
            semua()
                .where((s) => s.waktuMulai.weekday == DateTime.thursday)
                .toList(),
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
        final hasil = saringSirkel(semua(), mingguIni: true, hariIni: hariIni);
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
      expect(saringSirkel(semua(), mingguIni: true, hariIni: nanti), isEmpty);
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

  group('Iterasi 6 (6-J1): sirkel per tanggal di Jelajah', () {
    test(
      'sirkel baru besok 16.00 lolos filter harinya dan ikut sumber Jelajah',
      () {
        final id = buatSirkelBesok();
        final besok = besokJam16();
        const kode = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
        final hasil = saringSirkel(
          DummyData.sirkelMendatang(),
          filter: FilterSirkel(hari: {kode[besok.weekday - 1]}),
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
        expect(find.text(SirkelStrings.penuh), findsWidgets);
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
    testWidgets('mengetuk "Lihat" menampilkan Raka Pratama di bottom sheet', (
      tester,
    ) async {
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

    testWidgets('mengetuk bookmark mengubah ikon menjadi Icons.bookmark', (
      tester,
    ) async {
      await pasang(tester, const DetailSirkelScreen(sirkelId: 's1'));
      expect(find.byIcon(Icons.bookmark), findsNothing);

      await tester.tap(find.byIcon(Icons.bookmark_border));
      await tester.pump();

      expect(find.byIcon(Icons.bookmark), findsOneWidget);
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
      expect(find.text(SirkelStrings.penuh), findsOneWidget);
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
      'chip cepat tanpa "Semua", tidak terpotong, filter tetap bekerja',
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

        // Dipersempit dulu agar kartu s2 (offline) pasti terbangun di layar.
        await tester.enterText(find.byType(SearchBar), 'graph');
        await tester.pump();
        expect(find.text('Tree & Graph'), findsOneWidget); // s2 offline
        await tester.tap(find.widgetWithText(FilterChip, SirkelStrings.online));
        await tester.pump();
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
        await tester.ensureVisible(kartu);
        await tester.pumpAndSettle();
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

        await tester.ensureVisible(lainnya);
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
      await tester.ensureVisible(nama.first);
      await tester.pumpAndSettle();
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

    testWidgets('Laporkan sirkel: pilih alasan → SnackBar & notifikasi baru', (
      tester,
    ) async {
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

    testWidgets('Hero sampul: SirkelCard Jelajah → header Detail (tag sama)', (
      tester,
    ) async {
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
        // Avatar pengguna (nama depan) ada di baris anggota.
        expect(
          find.text(DummyData.penggunaAktif.nama.split(' ').first),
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
      expect(find.text(SirkelStrings.penuh), findsOneWidget);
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

        await tester.tap(find.widgetWithText(FilterChip, SirkelStrings.online));
        await tester.pumpAndSettle();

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

    testWidgets('dialog Gabung: ilustrasi tampil penuh setelah animasi', (
      tester,
    ) async {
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
    testWidgets(
      'keluar sirkel: avatar pengguna dilepas dari baris setelah animasi',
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
      },
    );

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
      'Laporkan di 932×430 + keyboard: kolom keterangan di atas keyboard',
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

        // Keyboard tiruan setinggi 250 px logis.
        tester.view.viewInsets = FakeViewPadding(
          bottom: 250 * tester.view.devicePixelRatio,
        );
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpAndSettle();
        // Sheet padat: kalimat penjelasan disembunyikan.
        expect(find.text(SirkelStrings.laporkanPesan), findsNothing);

        final kolom = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(TextField),
        );
        await tester.ensureVisible(kolom);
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
        expect(kotak.center.dy, lessThanOrEqualTo(hpLandscape.height - 250));
        // Tombol Kirim laporan tetap bisa dicapai dengan menggulir.
        final kirim = find.widgetWithText(
          FilledButton,
          SirkelStrings.kirimLaporan,
        );
        await tester.ensureVisible(kirim);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(kirim).bottom,
          lessThanOrEqualTo(hpLandscape.height - 250),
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
}
