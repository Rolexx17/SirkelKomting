import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sirkel_mobile/core/utils/suara.dart';
import 'package:sirkel_mobile/shared/widgets/alas_kaca.dart';
import 'package:sirkel_mobile/shared/widgets/gerak_diam.dart';
import 'package:sirkel_mobile/shared/widgets/kendali_maskot.dart';
import 'package:sirkel_mobile/shared/widgets/ketuk_mengecil.dart';

// 9-J9: bantuan bersama test gerak, dipakai keempat file test. File ini tidak
// berisi test (namanya tidak berakhiran _test.dart).

/// Pengecualian bernama: tombol di dalam widget bawaan Flutter yang isinya
/// tidak bisa dibungkus dari luar.
bool _bawaanFlutter(Widget w) =>
    w is DropdownMenu ||
    w is MenuItemButton ||
    w is SnackBar ||
    w is DatePickerDialog ||
    w is TimePickerDialog;

/// Penjaga runtime: setiap tombol, tombol ikon, chip, dan FAB AKTIF yang tampil
/// di [layar] harus punya leluhur [KetukMengecil], sehingga semuanya membal.
void periksaTombolMembal(String layar) {
  final tombol = find.byWidgetPredicate(
    (w) => switch (w) {
      ButtonStyleButton() => w.enabled,
      IconButton() => w.onPressed != null,
      FloatingActionButton() => w.onPressed != null,
      RawChip() =>
        w.isEnabled &&
            (w.onPressed != null ||
                w.onSelected != null ||
                w.onDeleted != null),
      _ => false,
    },
  );
  final langgar = <String>[];
  var jumlah = 0;
  for (final elemen in tombol.evaluate()) {
    var aman = false;
    elemen.visitAncestorElements((leluhur) {
      aman = leluhur.widget is KetukMengecil || _bawaanFlutter(leluhur.widget);
      return !aman;
    });
    jumlah++;
    if (!aman) langgar.add('${elemen.widget}');
  }
  expect(jumlah, greaterThan(0), reason: '$layar: tidak ada tombol');
  expect(langgar, isEmpty, reason: '$layar: ${langgar.join('\n')}');
}

/// Menyalakan [GerakDiam] seperti di main.dart, lalu mematikannya lagi setelah
/// test. Selama menyala jangan memakai pumpAndSettle (geraknya berulang).
void nyalakanGerakDiam() {
  GerakDiam.diizinkan = true;
  addTearDown(() => GerakDiam.diizinkan = false);
}

/// 9-R16: menyalakan reaksi maskot seperti di main.dart, pada jam [jam] (bawaan
/// siang hari), lalu mematikannya lagi setelah test. Kosongkan pohon widgetnya di
/// akhir test, agar Timer reaksinya ikut berakhir.
void nyalakanReaksi({DateTime? jam}) {
  final waktu = jam ?? DateTime(2026, 12, 23, 12);
  KendaliMaskot.reaksiDiizinkan = true;
  KendaliMaskot.jam = () => waktu;
  addTearDown(() {
    KendaliMaskot.reaksiDiizinkan = false;
    KendaliMaskot.jam = DateTime.now;
  });
}

/// 9-J22: satu panggilan ke pemutar di sisi Android: berkasnya dan saatnya.
typedef PanggilanSuara = (String berkas, DateTime saat);

/// 9-J22: menyalakan suara seperti di main.dart, pada jam test, dan mencatat
/// setiap panggilan ke sisi Android. Dimatikan lagi setelah test.
///
/// Penerimanya hanya mencatat, tanpa `expect` dan tanpa apa pun yang bisa
/// melempar. Suara yang dipicu Timer dari badan test sampai di sini selagi
/// `tester.pump` berjalan, dan `expect` di saat itu melempar "Guarded function
/// conflict"; galatnya kembali sebagai PlatformException, yang memang ditelan
/// [Suara], sehingga suaranya hilang tanpa jejak. Metode selain "putar" dicatat
/// sebagai `metode <nama>`, jadi tetap menggagalkan test lewat daftarnya.
List<PanggilanSuara> nyalakanSuara(WidgetTester tester) {
  final dicatat = <PanggilanSuara>[];
  DateTime jam() => tester.binding.clock.now();
  final pengirim = tester.binding.defaultBinaryMessenger
    ..setMockMethodCallHandler(Suara.kanal, (panggilan) async {
      final metode = panggilan.method;
      final nama = metode == 'putar'
          ? '${panggilan.arguments}'
          : 'metode $metode';
      dicatat.add((nama, jam()));
      return null;
    });
  Suara.diizinkan = true;
  Suara.nyala = true;
  Suara.jam = jam;
  Suara.lupakan();
  addTearDown(() {
    Suara.diizinkan = false;
    Suara.nyala = true;
    Suara.jam = DateTime.now;
    Suara.lupakan();
    pengirim.setMockMethodCallHandler(Suara.kanal, null);
  });
  return dicatat;
}

/// 9-J22: nama berkas yang tercatat sejak terakhir ditanya; catatannya lalu
/// dikosongkan.
List<String> ambilSuara(List<PanggilanSuara> dicatat) {
  final nama = [for (final (berkas, _) in dicatat) berkas];
  dicatat.clear();
  return nama;
}

/// 9-J17: semua alas kaca yang terpasang, urut dari atas pohon widget, masing-
/// masing satu kali.
List<RenderAlasKaca> semuaAlasKaca(WidgetTester tester) => [
  for (final elemen in tester.allElements)
    if (elemen is RenderObjectElement)
      if (elemen.renderObject case final RenderAlasKaca alas) alas,
];
