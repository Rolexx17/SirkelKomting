import 'dart:math' as math;

import 'package:flutter/physics.dart'
    show Simulation, SpringSimulation, Tolerance;
import 'package:flutter/widgets.dart';

/// Pola gerak bersama (design system): semua animasi umpan balik di aplikasi
/// mengambil durasi dan kurva dari sini agar terasa seragam.
///
/// Animasi hanya menyertai aksi pengguna (memilih, menyimpan, bergabung,
/// mengetik, menekan kartu) atau kemunculan isi layar (masuk bertahap, cincin
/// progres terisi, konfeti sekali). Semuanya selalu berhenti sendiri dan
/// menjadi 0 ms bila pengguna mematikan animasi (lihat [durasi]). Satu-satunya
/// gerak yang berulang adalah widget GerakDiam (9-J9), dengan syarat berhenti
/// yang ketat.
class AppMotion {
  AppMotion._();

  /// Perubahan kecil: ikon, angka, label.
  static const pendek = Duration(milliseconds: 150);

  /// Perubahan isi: daftar berganti, kartu muncul, bar progres.
  static const sedang = Duration(milliseconds: 250);

  /// Perpindahan besar: pil tanggal, slide minggu, ilustrasi dialog.
  static const panjang = Duration(milliseconds: 350);

  /// Kurva Material 3 untuk elemen yang masuk/berubah.
  static const kurva = Curves.easeOutCubic;

  // ---- 8-J1: pola gerak clean-playful ----

  /// Jeda antar-item saat isi layar masuk bertahap (MasukBertahap).
  static const jedaBertahap = Duration(milliseconds: 40);

  /// Item ke-[maksBertahap] dan seterusnya tampil tanpa jeda tambahan, agar
  /// daftar panjang tidak terasa lambat.
  static const maksBertahap = 6;

  /// Skala kartu saat ditekan (KetukMengecil).
  static const skalaTekan = 0.97;

  /// Cincin progres terisi dari 0 ke nilainya (CincinProgres).
  static const cincin = Duration(milliseconds: 900);

  /// Konfeti sekali meledak (gabung berhasil, materi tuntas).
  static const konfeti = Duration(milliseconds: 700);

  /// Kurva pegas: ikon simpan, kursi mendarat, centang.
  static const kurvaPegas = Curves.easeOutBack;

  // ---- 9-J6: rasa Apple ----
  // Dasar: Apple HIG Motion — gerak menjawab sentuhan & guliran, bisa disela,
  // berbasis fisika (pegas), lalu diam.

  /// Melambat halus sampai diam, untuk elemen yang masuk (sheet, dialog, isi
  /// tab). Nilainya mendekati kurva sheet iOS.
  static const kurvaMelambat = Cubic(0.32, 0.72, 0, 1);

  /// Pegas perpindahan tanpa pantul (rasio redam ±1): bisa disela dan
  /// meneruskan kecepatan gerak sebelumnya (bar Pembaca menyingkir/kembali).
  static const pegasHalus = SpringDescription(
    mass: 1,
    stiffness: 300,
    damping: 35,
  );

  /// Bottom sheet: masuk melambat, keluar lebih cepat.
  static const sheetMasuk = Duration(milliseconds: 400);
  static const sheetKeluar = Duration(milliseconds: 250);

  /// Dialog: membesar dari [skalaDialog], melewati 1 sampai ±1,02, lalu diam
  /// (9-R10). Saat ditutup hanya memudar, selesai di ±150 ms pertama.
  /// [dialogLugas] untuk konfirmasi yang harus cepat (Keluar): tanpa pantulan.
  static const dialog = Duration(milliseconds: 420);
  static const dialogLugas = Duration(milliseconds: 200);
  static const skalaDialog = 0.9;
  static const kurvaDialog = KurvaMembal(0.2);
  static const kurvaDialogKeluar = Interval(0.64, 1);

  /// Isi tab yang baru tampil membesar dari skala ini ke 1 (fade-through).
  static const skalaTab = 0.98;

  /// Angka statistik berhitung ke nilainya (AngkaBerjalan).
  static const angka = Duration(milliseconds: 600);

  /// Kolom yang salah bergoyang singkat ([ayunanGoyang] ayunan lalu diam).
  static const goyang = Duration(milliseconds: 300);
  static const ayunanGoyang = 3;

  // ---- 9-J7: rasa Apple di semua layar ----

  /// Tarik-untuk-segarkan: jeda simulasi sebelum indikator menutup lagi.
  static const segarkan = Duration(milliseconds: 700);

  /// Isi layar yang baru berganti (hasil saringan, tab, tahap form) bergeser
  /// masuk sejauh ini (px) sambil memudar.
  static const geserIsi = 16.0;

  /// Pin denah jatuh dari ketinggian ini (satuan denah) lalu memantul sekali.
  static const tinggiJatuhPin = 14.0;

  /// Pegas pin denah: rasio redam ±0,45, pantulannya terlihat jelas sekali.
  static const pegasJatuh = SpringDescription(
    mass: 1,
    stiffness: 180,
    damping: 12,
  );

  /// Pegas halus sebagai kurva (melewati tujuan ±3% lalu kembali), untuk
  /// penanda yang berpindah tempat: pil tanggal Sirkel saya.
  static const kurvaPegasHalus = Cubic(0.3, 1.15, 0.5, 1);

  /// Momen sukses singkat (centang tergambar, bintang memantul). Paling lama
  /// 600 ms agar tidak menahan pengguna.
  static const sukses = Duration(milliseconds: 600);

  // ---- 9-J8: bahan kaca & gerak khas ----

  /// Sorot cahaya di titik sentuh kaca: muncul lalu memudar sekali.
  static const sorot = Duration(milliseconds: 300);

  /// Kartu membesar menjadi halaman detail (RuteZoom), dan mengecil kembali.
  static const zoom = Duration(milliseconds: 480);
  static const zoomTutup = Duration(milliseconds: 380);

  /// Pil penanda meluncur sambil melebar ke arah tujuan, lalu menyusut pas
  /// (tab bawah, rail, tanggal, titik Onboarding).
  static const meleleh = Duration(milliseconds: 450);

  // ---- 9-J25: gerak maskot ----
  // SATU pengali untuk semua geraknya: pesan yang membuka, menutup, dan berganti
  // isi, kartunya, pantulan mendarat, serta peralihan raut & liriknya. Angka di
  // bawah ini, dan tahap di TahapPesan, ditulis pada kecepatan dasar (pengali 1).
  //
  // Tidak ikut: yang mengikuti jari, kedip, tidur, lama pesan tampil, jeda sapaan
  // & fakta, dan urutan Splash.

  /// Satu milidetik pada kecepatan dasar, dalam mikrodetik.
  static const _msMaskot = 1250;
  static const pengaliMaskot = _msMaskot / 1000;

  /// 9-C16: maskot melompat dari rumahnya dan pesannya memekar di atas
  /// (tahapannya di TahapPesan); pulangnya lebih cepat ([pulauTutup]).
  /// 9-C21: isinya berganti selama [gantiPesan].
  static const pulau = Duration(microseconds: 900 * _msMaskot);
  static const pulauTutup = Duration(microseconds: 460 * _msMaskot);
  static const gantiPesan = Duration(microseconds: 480 * _msMaskot);

  /// Digeser atau dilempar ke atas: pulangnya 1,25× lebih cepat.
  static const pulauLempar = Duration(microseconds: 368 * _msMaskot);

  /// 9-J24: hal yang sama bila pesannya tumbuh dari kapsul judul.
  static const pulauKapsul = Duration(microseconds: 720 * _msMaskot);
  static const pulauKapsulTutup = Duration(microseconds: 480 * _msMaskot);
  static const pulauKapsulLempar = Duration(microseconds: 384 * _msMaskot);

  /// Raut & lirikan yang berpindah, dan cincinnya yang ikut berputar sekali.
  static const rautMaskot = Duration(microseconds: 250 * _msMaskot);
  static const lirikMaskot = Duration(microseconds: 150 * _msMaskot);
  static const cincinMaskot = Duration(microseconds: 600 * _msMaskot);

  /// Selisih [gerak] dengan kecepatan dasarnya. Ditambahkan ke lama tampil pesan,
  /// jadi waktu untuk membacanya tidak ikut berkurang.
  static Duration selisihMaskot(Duration gerak) =>
      gerak * (1 - 1 / pengaliMaskot);

  /// 9-C21: pegas pesan maskot di bawah jari: ditekan (rasio redam 0,62), ditarik
  /// ke bawah (0,55), digeser ke samping (0,5); dan mekar menjadi kartu (0,74),
  /// yang mengikuti [pengaliMaskot].
  static const pegasTekan = SpringDescription(
    mass: 1,
    stiffness: 420,
    damping: 25.4,
  );
  static const pegasTarik = SpringDescription(
    mass: 1,
    stiffness: 300,
    damping: 19.05,
  );
  static const pegasSamping = SpringDescription(
    mass: 1,
    stiffness: 300,
    damping: 17.3,
  );
  static const pegasKartu = SpringDescription(
    mass: 1,
    stiffness: 230 / (pengaliMaskot * pengaliMaskot),
    damping: 22.45 / pengaliMaskot,
  );

  /// 9-C30: halaman tab menggulir ke puncak, paling lama selama ini; dari yang
  /// dekat lebih singkat.
  static const keAtas = Duration(milliseconds: 520);

  /// Kapsul navigasi mengecil/membesar saat isi digulir.
  static const kapsul = Duration(milliseconds: 280);

  /// Isi yang masuk bertahap di atas kaca membesar dari skala ini ke 1.
  /// 9-J9: 0,98 → 0,94 agar terlihat.
  static const skalaMasuk = 0.94;

  /// Lencana yang baru didapat: cincinnya berputar terisi sekali.
  static const lencanaBaru = Duration(milliseconds: 900);

  // ---- 9-J9: hidup & membal ----
  // Dasar: pantulan dirancang dari PUNCAK yang ingin terlihat, bukan dari
  // konstanta pegas saja: jarak 0,92 → 1 dengan redaman biasa hanya melewati
  // tujuan ±1%, jadi tidak terasa. [membal] mencari kecepatan awal yang
  // membuat puncaknya tepat, lalu diam. Yang memantul hanya skala, posisi, dan
  // bentuk; opasitas & paragraf memakai [kurva].

  /// Pegas dasar [membal]: rasio redam 0,6 dan ω 22/detik. Satu lonjakan
  /// terlihat (ayunan baliknya < 10% lonjakan) dan diam dalam ±0,4 detik.
  static const pegasMembal = SpringDescription(
    mass: 1,
    stiffness: _omega * _omega,
    damping: 2 * _redam * _omega,
  );
  static const _omega = 22.0;
  static const _redam = 0.6;

  /// Mengecil saat jari menekan; pegas baru berjalan saat dilepas.
  static const tekan = Duration(milliseconds: 90);

  /// Skala tekan & puncak pantulan per jenis elemen (kartu: [skalaTekan]).
  static const skalaTekanTombol = 0.94;
  static const skalaTekanIkon = 0.88;
  static const puncakKartu = 1.015;
  static const puncakTombol = 1.04;
  static const puncakIkon = 1.05;

  /// Pil penanda & lencana: elemen kecil, pantulannya paling jelas.
  static const puncakPil = 1.07;

  /// Pantulan sebagai kurva, untuk gerak yang memakai Interval/durasi: melewati
  /// tujuan 18% dari jaraknya sekali, lalu diam. Pakai durasi [lamaMembal].
  static const kurvaMembal = KurvaMembal(0.18);

  /// Pantulan tipis (7%) untuk perpindahan jauh: pil meleleh, kartu tur, bar
  /// progres.
  static const kurvaMembalTipis = KurvaMembal(0.07);
  static const lamaMembal = Duration(milliseconds: 520);

  /// Konfirmasi singkat (PulauAksi) bertahan sebelum menyusut.
  static const pulauAksi = Duration(milliseconds: 2000);

  /// 9-J14: sapaan otomatis maskot bertahan selama ini, setelah halamannya
  /// tenang selama [jedaSapaan].
  static const sapaan = Duration(milliseconds: 2500);
  static const jedaSapaan = Duration(milliseconds: 1200);

  /// 9-C21: waktu tampil pesan dihitung per langkah ini agar bisa berhenti selama
  /// ditekan; setelah dilepas tersisa paling sedikit [sisaPesan].
  static const langkahWaktu = Duration(milliseconds: 100);
  static const sisaPesan = Duration(milliseconds: 1200);

  /// TombolProses: tombol menyusut menjadi lingkaran, lalu centangnya
  /// tergambar. Proses simulasi gabung = [prosesSingkat]; bersama centangnya
  /// tidak lebih dari 500 ms.
  static const prosesSingkat = Duration(milliseconds: 240);
  static const centangTombol = Duration(milliseconds: 260);

  /// ReaksiGulir: kartu di tepi layar mengecil sampai nilai ini, dalam zona
  /// sejauh [zonaTepi]; sampulnya bergeser paling jauh [geserParallax].
  static const skalaTepi = 0.94;
  static const zonaTepi = 80.0;
  static const geserParallax = 10.0;

  /// GerakDiam: satu putaran setiap ragam, waktu kembali ke posisi diam, dan
  /// lama tanpa sentuhan sebelum berhenti.
  static const hanyut = Duration(seconds: 16);
  static const apung = Duration(seconds: 5);
  static const napas = Duration(milliseconds: 3600);
  static const batasDiam = Duration(seconds: 20);

  /// 9-R21: maskot tidur setelah selama ini tanpa sentuhan; dan satu putaran "z"
  /// selama tidurnya (GerakDiam ragam mendengkur).
  static const tidurMaskot = Duration(seconds: 12);
  static const mendengkur = Duration(seconds: 3);

  /// Lingkaran tema baru membesar dari titik sentuh (Pengaturan).
  static const gantiTema = Duration(milliseconds: 460);

  // ---- 9.12: Splash & maskot ----

  /// Splash tampil selama ini; ceritanya (logo → maskot → tiga teman duduk)
  /// selesai pada [splashCerita], sisanya diam. [splashSingkat] saat gerak
  /// dikurangi: keadaan akhirnya langsung tampil.
  static const splash = Duration(milliseconds: 3600);
  static const splashCerita = Duration(milliseconds: 2800);
  static const splashSingkat = Duration(milliseconds: 1500);

  /// Logo Splash terbang ke rumah maskot di Onboarding.
  static const terbang = Duration(milliseconds: 640);

  /// Maskot berkedip sekali selama [kedip], lalu menunggu salah satu
  /// [jedaKedip] bergiliran agar tidak terasa seperti jam.
  static const kedip = Duration(milliseconds: 160);
  static const jedaKedip = [
    Duration(seconds: 4),
    Duration(seconds: 6),
    Duration(seconds: 5),
  ];

  // ---- 9.13 ----

  /// LingkaranKursi berkursi banyak: semua kursi terisi selesai muncul dalam
  /// waktu ini, berapa pun banyaknya.
  static const kursiMuncul = Duration(milliseconds: 700);

  /// Jam pasir "Sedang ditinjau": satu putaran = pasir habis mengalir, lalu
  /// jamnya berbalik dan memantul (porsi terakhir [jamPasirBalik]).
  static const jamPasir = Duration(milliseconds: 2700);
  static const jamPasirBalik = 0.26;

  // ---- 9.14 ----

  /// Latar halaman muncul dari warna polos setelah gambarnya matang. 9-J17:
  /// juga pergantian alas kaca kartu dengan cadangannya.
  static const latarMuncul = Duration(milliseconds: 200);

  // ---- 9.16 ----

  /// Tepi kaca cair membening & menekuk setelah kacanya berhenti (Pengental).
  static const mengental = Duration(milliseconds: 280);

  // ---- 9.17 ----

  /// 9-R16: tanda kecil di sekitar kepala maskot (hati, percikan, …), sekali
  /// jalan. 9-R21: diulang setelah [jedaEfek] selama rautnya masih tampil, paling
  /// banyak [maksEfek] kali. Dua kali jalan tepat selama satu [reaksi], dan
  /// selesai sebelum pesan [pulauAksi] menutup, jadi tidak pernah terputus di
  /// tengah.
  static const efekMaskot = Duration(milliseconds: 560);
  static const jedaEfek = Duration(milliseconds: 80);
  static const maksEfek = 2;

  /// 9-J20: maskot menyampaikan satu fakta selama [fakta] setelah layarnya
  /// didiamkan selama [diamFakta].
  static const fakta = Duration(seconds: 5);
  static const diamFakta = Duration(seconds: 8);

  /// 9-J20: jarak antarfakta: sejak masuk, sejak fakta sebelumnya pergi (acak,
  /// paling sedikit & paling banyak), dan setelah digeser ke atas.
  static const jedaFaktaPertama = Duration(seconds: 20);
  static const jedaFakta = (Duration(seconds: 60), Duration(seconds: 150));
  static const jedaFaktaDigeser = Duration(minutes: 5);

  /// 9-R16: satu reaksi maskot di rumahnya, sekaligus jarak terpendek ke reaksi
  /// berikutnya; paling lama ditahan selama rumahnya tertutup, diperiksa setiap
  /// [langkahTahan]; dan lama diam setelah menggulir daftar sebelum ia penasaran.
  static const reaksi = Duration(milliseconds: 1200);
  static const tahanReaksi = Duration(seconds: 3);
  static const langkahTahan = Duration(milliseconds: 250);
  static const jedaBingung = Duration(seconds: 3);

  /// 9-R16: maskot di pesannya geli (raut, lalu cincinnya berputar sekali) saat
  /// wajahnya diketuk tiga kali, masing-masing paling lama [ketukBeruntun].
  static const geli = Duration(microseconds: 1200 * _msMaskot);
  static const ketukBeruntun = Duration(milliseconds: 450);

  /// Simulasi pegas dari [awal] ke [akhir] yang melewatinya tepat sampai
  /// [puncak] satu kali, lalu berhenti persis di [akhir] (≤ 600 ms).
  ///
  /// [awal] boleh sama dengan [akhir]: ketukan yang sangat cepat tetap
  /// memantul. Bila lonjakan alami pegas dari [awal] sudah lebih besar daripada
  /// [puncak], redamannya dinaikkan sehingga puncaknya tetap tepat.
  static SpringSimulation membal({
    required double awal,
    double akhir = 1,
    required double puncak,
  }) {
    final arah = puncak >= akhir ? 1.0 : -1.0;
    final jarak = (akhir - awal) * arah;
    final lonjakan = (puncak - akhir) * arah;
    final skala = math.max(jarak.abs(), lonjakan);
    final toleransi = Tolerance(
      distance: math.max(skala, 0.001) * 0.01,
      velocity: math.max(skala, 0.001) * 0.3,
    );
    if (jarak > 0 && jarak * _lonjakanAlami(_redam) > lonjakan) {
      return SpringSimulation(
        SpringDescription(
          mass: 1,
          stiffness: _omega * _omega,
          damping: 2 * redamUntuk(lonjakan / jarak) * _omega,
        ),
        awal,
        akhir,
        0,
        snapToEnd: true,
        tolerance: toleransi,
      );
    }
    // Puncak naik seiring kecepatan awal, jadi cukup dibagi dua.
    var bawah = 0.0;
    var atas = _omega * (jarak.abs() + lonjakan) * 8;
    for (var i = 0; i < 32; i++) {
      final tengah = (bawah + atas) / 2;
      if (_puncakDari(jarak, tengah) < lonjakan) {
        bawah = tengah;
      } else {
        atas = tengah;
      }
    }
    return SpringSimulation(
      pegasMembal,
      awal,
      akhir,
      atas * arah,
      snapToEnd: true,
      tolerance: toleransi,
    );
  }

  /// 9-J25: [membal] dengan bentuk yang sama, tetapi mengikuti [pengaliMaskot].
  static Simulation membalMaskot({
    required double awal,
    double akhir = 1,
    required double puncak,
  }) => _SimulasiLambat(
    membal(awal: awal, akhir: akhir, puncak: puncak),
    pengaliMaskot,
  );

  /// Lonjakan pegas yang dilepas diam dari jarak 1, untuk rasio redam [redam].
  static double _lonjakanAlami(double redam) =>
      math.exp(-redam * math.pi / math.sqrt(1 - redam * redam));

  /// Rasio redam yang lonjakan alaminya [porsi] dari jarak (0–1).
  static double redamUntuk(double porsi) {
    if (porsi <= 0.0001) return 1;
    final l = math.log(1 / porsi);
    return l / math.sqrt(math.pi * math.pi + l * l);
  }

  /// Titik tertinggi di atas tujuan bila [pegasMembal] berangkat dari [jarak]
  /// di bawahnya dengan kecepatan [laju] (> 0) ke arah tujuan.
  static double _puncakDari(double jarak, double laju) {
    final omegaD = _omega * math.sqrt(1 - _redam * _redam);
    final a = -jarak;
    final b = (laju + _redam * _omega * a) / omegaD;
    final fase = math.atan2(laju, _redam * _omega * b + omegaD * a);
    return math.exp(-_redam * _omega * fase / omegaD) *
        (a * math.cos(fase) + b * math.sin(fase));
  }

  /// Gaya animasi bottom sheet; tanpa animasi bila pengguna mematikannya.
  static AnimationStyle gayaSheet(BuildContext context) =>
      durasi(context, sheetMasuk) == Duration.zero
      ? AnimationStyle.noAnimation
      : const AnimationStyle(
          duration: sheetMasuk,
          reverseDuration: sheetKeluar,
          curve: kurvaMelambat,
          reverseCurve: kurva,
        );

  /// [durasi] apa adanya, atau [Duration.zero] bila pengguna mengaktifkan
  /// "kurangi gerak" (MediaQuery.disableAnimations) — aksesibilitas.
  static Duration durasi(BuildContext context, Duration durasi) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false
      ? Duration.zero
      : durasi;
}

/// 9-J25: [dasar] yang berjalan [pengali] kali lebih lama, dengan bentuk yang
/// sama.
class _SimulasiLambat extends Simulation {
  _SimulasiLambat(this.dasar, this.pengali);

  final Simulation dasar;
  final double pengali;

  @override
  double x(double time) => dasar.x(time / pengali);

  @override
  double dx(double time) => dasar.dx(time / pengali) / pengali;

  @override
  bool isDone(double time) => dasar.isDone(time / pengali);
}

/// 9-J9: pegas sebagai [Curve]: melewati tujuan sejauh [lonjakan] (porsi dari
/// jaraknya) tepat satu kali yang terlihat, lalu diam. Untuk skala & posisi
/// saja; jangan dipakai untuk opasitas (nilainya melewati 1).
class KurvaMembal extends Curve {
  const KurvaMembal(this.lonjakan) : assert(lonjakan > 0 && lonjakan < 1);

  final double lonjakan;

  /// 9-R25: porsi durasinya (0–1) saat pertama kali mencapai tujuannya, tepat
  /// sebelum lonjakannya: saat sesuatu yang datang menyentuh tempatnya.
  double get sampai {
    final redam = AppMotion.redamUntuk(lonjakan);
    final akar = math.sqrt(1 - redam * redam);
    return (math.pi - math.atan(akar / redam)) / (_omega(redam) * akar);
  }

  /// Sisa ayunan di akhir durasi ±0,3% dari jarak.
  static double _omega(double redam) => 5.8 / redam;

  @override
  double transformInternal(double t) {
    final redam = AppMotion.redamUntuk(lonjakan);
    final omega = _omega(redam);
    final akar = math.sqrt(1 - redam * redam);
    final fase = omega * akar * t;
    return 1 -
        math.exp(-redam * omega * t) *
            (math.cos(fase) + redam / akar * math.sin(fase));
  }

  @override
  bool operator ==(Object other) =>
      other is KurvaMembal && other.lonjakan == lonjakan;

  @override
  int get hashCode => lonjakan.hashCode;
}
