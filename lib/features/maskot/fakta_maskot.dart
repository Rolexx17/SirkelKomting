import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../routes/app_routes.dart';

/// 9-E19: satu fakta singkat dari maskot: [ringkas] di kapsulnya (paling banyak
/// [maksRingkas] huruf, dua baris), [lengkap] di kartunya.
///
/// Dasar: rasa ingin tahu (information gap) — kalimat pendeknya memancing, dan
/// jawabannya hanya sejauh satu ketukan.
@immutable
class FaktaMaskot {
  const FaktaMaskot(this.ringkas, this.lengkap);

  final String ringkas;
  final String lengkap;

  static const maksRingkas = 45;

  /// 9-J20: halaman tempat fakta boleh disampaikan: keempat tab, dan Sirkel saya.
  static const layar = {AppRoutes.home, AppRoutes.sirkelSaya};

  static const semua = [
    FaktaMaskot(
      'Algoritma diambil dari nama orang',
      'Kata algoritma berasal dari nama Al-Khwarizmi, matematikawan abad ke-9 '
          'yang bekerja di Baghdad.',
    ),
    FaktaMaskot(
      'Bug pernah berupa ngengat sungguhan',
      'Tahun 1947, tim komputer Harvard Mark II menemukan ngengat di '
          'mesinnya, lalu menempelkannya di buku catatan.',
    ),
    FaktaMaskot(
      'Nama Python bukan dari ular',
      'Guido van Rossum mengambilnya dari acara komedi Inggris, Monty '
          "Python's Flying Circus.",
    ),
    FaktaMaskot(
      'Purwarupa JavaScript jadi dalam 10 hari',
      'Brendan Eich menulisnya di Netscape pada Mei 1995. Nama JavaScript '
          'sendiri baru dipakai pada Desember.',
    ),
    FaktaMaskot(
      'Mouse pertama terbuat dari kayu',
      'Douglas Engelbart dan Bill English membuat purwarupanya pada 1964, '
          'dengan badan dari balok kayu.',
    ),
    FaktaMaskot(
      'Flutter dulu bernama Sky',
      'Nama itu dipakai saat pertama kali diperkenalkan pada 2015. Flutter '
          '1.0 keluar pada Desember 2018.',
    ),
    FaktaMaskot(
      'SQL awalnya ditulis SEQUEL',
      'Namanya dipendekkan karena SEQUEL sudah menjadi merek dagang '
          'perusahaan lain.',
    ),
    FaktaMaskot(
      'QR Code dibuat untuk suku cadang mobil',
      'Denso Wave di Jepang membuatnya pada 1994, supaya komponen mobil bisa '
          'dilacak dengan cepat.',
    ),
    FaktaMaskot(
      'Situs web pertama masih bisa dibuka',
      'Tim Berners-Lee membuatnya di CERN pada 1990. Salinan tahun 1992-nya '
          'masih ada di info.cern.ch.',
    ),
    FaktaMaskot(
      'Git jadi dalam hitungan hari',
      'Linus Torvalds mulai menulisnya pada April 2005 untuk mengelola kode '
          'kernel Linux.',
    ),
    FaktaMaskot(
      'Tanda @ di email dipilih satu orang',
      'Ray Tomlinson memilihnya saat mengirim email pertama antarkomputer '
          'pada 1971.',
    ),
    FaktaMaskot(
      'Ada Lovelace menulis program tahun 1843',
      'Programnya untuk Mesin Analitik Babbage sering disebut yang pertama, '
          'padahal mesinnya tidak pernah selesai dibuat.',
    ),
    FaktaMaskot(
      'Java dulu bernama Oak',
      'James Gosling menamainya dari pohon ek di luar kantornya. Namanya '
          'diganti karena sudah dipakai merek lain.',
    ),
    FaktaMaskot(
      'Kata robot berasal dari naskah drama',
      'Karel Čapek memakainya pada 1920, dari kata Ceko robota yang berarti '
          'kerja paksa.',
    ),
    FaktaMaskot(
      'Wi-Fi bukan singkatan',
      'Namanya dibuat perusahaan merek supaya mudah diingat, bukan kependekan '
          'dari Wireless Fidelity.',
    ),
    FaktaMaskot(
      'Bit ternyata sebuah singkatan',
      'Asalnya dari binary digit. Delapan bit menjadi satu byte, cukup untuk '
          '256 nilai berbeda.',
    ),
    FaktaMaskot(
      'Cukup 23 orang untuk ulang tahun kembar',
      'Di ruangan berisi 23 orang, peluang ada dua yang berulang tahun sama '
          'sudah lebih dari 50 persen.',
    ),
    FaktaMaskot(
      'Tanda = dibuat karena capek menulis',
      'Robert Recorde memakainya pada 1557 supaya tidak terus mengulang kata '
          '"sama dengan".',
    ),
    FaktaMaskot(
      '0,999… sama persis dengan 1',
      'Sepertiga itu 0,333…, dan tiga kali sepertiga sama dengan 1. Jadi '
          '0,999… juga 1.',
    ),
    FaktaMaskot(
      'Menguji diri lebih awet dari baca ulang',
      'Mengingat lagi tanpa melihat catatan membuat materi bertahan lebih '
          'lama daripada membacanya berkali-kali.',
    ),
    FaktaMaskot(
      'Belajar dicicil lebih awet',
      'Belajar yang dibagi ke beberapa hari biasanya lebih lama diingat '
          'daripada sekaligus dalam semalam.',
    ),
    FaktaMaskot(
      'Menjelaskan ke teman bikin makin paham',
      'Saat menyiapkan penjelasan untuk orang lain, kamu ikut merapikan '
          'pemahamanmu sendiri.',
    ),
    FaktaMaskot(
      'Tidur juga bagian dari belajar',
      'Selama tidur otak memperkuat ingatan baru, jadi begadang semalam '
          'suntuk justru merugikan.',
    ),
    FaktaMaskot(
      'Pomodoro artinya tomat',
      'Francesco Cirillo menamainya dari timer dapur berbentuk tomat yang ia '
          'pakai saat kuliah.',
    ),
  ];
}

/// 9-E19: pemilih fakta acak tanpa pengulangan: semuanya tampil sekali sebelum
/// dikocok lagi, dan yang terakhir tidak langsung muncul lagi setelahnya.
class KocokanFakta {
  KocokanFakta(this._acak);

  final Random _acak;

  /// Yang belum tampil di putaran ini, diambil dari belakang.
  final _sisa = <FaktaMaskot>[];
  FaktaMaskot? _terakhir;

  FaktaMaskot ambil() {
    if (_sisa.isEmpty) {
      _sisa
        ..addAll(FaktaMaskot.semua)
        ..shuffle(_acak);
      if (_sisa.last == _terakhir) _sisa.insert(0, _sisa.removeLast());
    }
    return _terakhir = _sisa.removeLast();
  }
}
