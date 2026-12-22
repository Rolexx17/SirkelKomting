import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/warna_sirkel.dart';
import '../../../data/models/app_user.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../sirkel_strings.dart';

/// Lingkaran kursi sirkel (8-J2): kursi disusun di keliling lingkaran, kursi
/// terisi berisi wajah anggota, kursi kosong digambar putus-putus, dan di
/// tengah tertulis "n/kuota kursi terisi".
///
/// Dasar: show, don't tell + Self-Determination Theory (terhubung) — sisa
/// tempat dan teman yang sudah ada langsung terlihat sebagai kursi, bukan
/// angka saja. Bentuk lingkaran mengikuti cincin logo Sirkel.
///
/// 9-E13: kuota di atas [maksKursi] memakai tampilan besar: satu cincin wajah
/// anggota terbaru (paling banyak [maksWajah]) dan satu cincin luar berupa
/// titik untuk semua kursi lainnya: terisi = primary, kosong = garis tepi.
///
/// Gerak: saat pertama tampil kursi muncul "pop" berurutan
/// ([AppMotion.kurvaPegas]); kursi [sorotIndeks] (pengguna yang baru gabung)
/// "mendarat" dari atas (skala 1,6 → 1) berbingkai aksen. Saat isi kursi
/// berubah (gabung/keluar) kursi itu berganti dengan skala. Semua berhenti
/// sendiri dan 0 ms bila animasi dimatikan.
class LingkaranKursi extends StatefulWidget {
  const LingkaranKursi({
    super.key,
    required this.kuota,
    required this.anggota,
    this.ukuran = 200,
    this.sorotIndeks,
    this.tampilLabel = true,
    this.onTap,
  });

  /// Jumlah kursi.
  final int kuota;

  /// Anggota yang menempati kursi, urut searah jarum jam dari atas.
  final List<AppUser> anggota;

  /// Diameter luar lingkaran.
  final double ukuran;

  /// Indeks kursi yang disorot (pengguna yang baru gabung); null = tanpa sorot.
  final int? sorotIndeks;

  /// true = teks "kursi terisi" di bawah angka tengah.
  final bool tampilLabel;

  /// Ketuk lingkaran (mis. membuka daftar anggota); null = tidak bisa diketuk.
  final VoidCallback? onTap;

  /// Kursi paling banyak yang digambar satu per satu; kuota lebih besar memakai
  /// tampilan besar (9-E13).
  static const maksKursi = 10;

  /// Wajah paling banyak di tampilan besar.
  static const maksWajah = 8;

  /// Tampilan besar: lebar pita titik di tepi luar & diameter wajah, terhadap
  /// diameter lingkaran.
  static const _porsiPita = 0.05;
  static const _porsiWajah = 0.17;

  /// Porsi jarak antar-titik yang dipakai diameternya (sisanya celah).
  static const _rapatTitik = 0.65;

  /// Diameter satu titik bila ada [jumlah] titik pada lingkaran [ukuran].
  static double ukuranTitik(int jumlah, double ukuran) {
    final pita = ukuran * _porsiPita;
    if (jumlah < 2) return pita;
    final jarak = (ukuran - pita) * math.sin(math.pi / jumlah);
    return math.min(pita, jarak * _rapatTitik);
  }

  /// Pusat titik ke-[indeks] dari [jumlah] titik (mulai jam 12, searah jarum
  /// jam), relatif terhadap pojok kiri atas lingkaran [ukuran].
  static Offset pusatTitik(int indeks, int jumlah, double ukuran) =>
      _diKeliling(indeks, jumlah, ukuran, (ukuran - ukuran * _porsiPita) / 2);

  static Offset _diKeliling(
    int indeks,
    int jumlah,
    double ukuran,
    double jari,
  ) {
    final sudut = -math.pi / 2 + 2 * math.pi * indeks / jumlah;
    return Offset(
      ukuran / 2 + jari * math.cos(sudut),
      ukuran / 2 + jari * math.sin(sudut),
    );
  }

  /// 9-E12: jarak terkecil teks tengah dari tepi lingkarannya.
  static const jarakTeks = 6.0;

  /// Diameter satu kursi untuk [jumlah] kursi pada lingkaran [ukuran]: sebesar
  /// mungkin tanpa saling menempel (jarak antar-pusat = 2R·sin(π/n)), paling
  /// besar 24% diameter.
  static double ukuranKursi(int jumlah, double ukuran) {
    final batas = ukuran * _porsiKursiMaks;
    if (jumlah < 2) return batas;
    final s = math.sin(math.pi / jumlah);
    final d = _rapat * ukuran * s / (1 + _rapat * s);
    return math.min(d, batas);
  }

  /// Pusat kursi ke-[indeks] dari [jumlah] kursi (mulai jam 12, searah jarum
  /// jam), relatif terhadap pojok kiri atas lingkaran [ukuran].
  static Offset pusatKursi(int indeks, int jumlah, double ukuran) {
    final d = ukuranKursi(jumlah, ukuran);
    return _diKeliling(indeks, jumlah, ukuran, (ukuran - d) / 2);
  }

  static const _porsiKursiMaks = 0.24;

  /// Porsi jarak antar-pusat yang dipakai diameter kursi (sisanya celah).
  static const _rapat = 0.85;

  @override
  State<LingkaranKursi> createState() => _LingkaranKursiState();
}

class _LingkaranKursiState extends State<LingkaranKursi>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(vsync: this);
  bool _dimulai = false;

  bool get _besar => widget.kuota > LingkaranKursi.maksKursi;

  int get _terisi => math.min(widget.anggota.length, widget.kuota);

  /// Kursi yang muncul berurutan: semuanya, atau hanya yang terisi di tampilan
  /// besar.
  int get _jumlahMuncul => _besar ? _terisi : widget.kuota;

  /// Jeda antarkursi: [AppMotion.jedaBertahap], lebih rapat bila kursinya
  /// banyak agar semuanya selesai dalam [AppMotion.kursiMuncul].
  late Duration _jeda;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Sekali saja saat pertama tampil (rebuild karena gabung/keluar tidak
    // mengulang pop berurutan).
    if (_dimulai) return;
    _dimulai = true;
    final durasi = AppMotion.durasi(context, AppMotion.panjang);
    final antara = math.max(_jumlahMuncul - 1, 0);
    _jeda = AppMotion.jedaBertahap;
    if (durasi == Duration.zero || _jumlahMuncul == 0) {
      _pop.value = 1;
      return;
    }
    if (_besar && _jeda * antara > AppMotion.kursiMuncul - durasi) {
      _jeda = (AppMotion.kursiMuncul - durasi) ~/ antara;
    }
    _pop.duration = durasi + _jeda * antara;
    _pop.forward();
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  /// Animasi pop kursi ke-[i]: berjeda [_jeda] per kursi.
  Animation<double> _animasiPop(int i) {
    final total = _pop.duration;
    if (total == null || total == Duration.zero) {
      return const AlwaysStoppedAnimation(1);
    }
    final mulai = _jeda * i;
    final awal = mulai.inMicroseconds / total.inMicroseconds;
    final akhir =
        (mulai + AppMotion.panjang).inMicroseconds / total.inMicroseconds;
    return _pop.drive(
      CurveTween(
        curve: Interval(
          awal.clamp(0.0, 1.0),
          akhir.clamp(0.0, 1.0),
          curve: AppMotion.kurvaPegas,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final u = widget.ukuran;
    final n = _besar ? 0 : widget.kuota;
    final terisi = _terisi;
    final d = n == 0
        ? u * LingkaranKursi._porsiWajah
        : LingkaranKursi.ukuranKursi(n, u);
    // Lebar cincin di sekeliling lingkaran tengah (tampilan besar: pita titik +
    // celah + wajah).
    final cincin = _besar ? u * LingkaranKursi._porsiPita + AppSizes.xs + d : d;
    final tengah = math.max(u - cincin * 2 - AppSizes.s * 2, 0.0);

    // 9-E12: teksnya diperbesar sampai mengisi bidang 4 : 3 yang keempat
    // sudutnya tepat [LingkaranKursi.jarakTeks] dari tepi lingkaran.
    final bidang = math.max(0.0, tengah - LingkaranKursi.jarakTeks * 2);
    final lingkaranTengah = Container(
      width: tengah,
      height: tengah,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: SizedBox(
        width: bidang * 0.8,
        height: bidang * 0.6,
        child: FittedBox(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                SirkelStrings.kursiTerisiAngka(terisi, widget.kuota),
                style: text.headlineSmall?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (widget.tampilLabel)
                Text(
                  SirkelStrings.kursiTerisi,
                  style: text.labelSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    final isi = SizedBox.square(
      dimension: u,
      child: Stack(
        alignment: Alignment.center,
        children: [
          lingkaranTengah,
          for (var i = 0; i < n; i++)
            Positioned(
              left: LingkaranKursi.pusatKursi(i, n, u).dx - d / 2,
              top: LingkaranKursi.pusatKursi(i, n, u).dy - d / 2,
              width: d,
              height: d,
              child: _tempat(i, d, muncul: i),
            ),
          if (_besar) ..._kursiBesar(u, d),
        ],
      ),
    );

    final ketuk = widget.onTap;
    // Semantics satu kalimat untuk seluruh lingkaran; isi visual (avatar,
    // kursi putus-putus) tidak dibacakan satu per satu.
    return Semantics(
      container: true,
      button: ketuk != null,
      onTap: ketuk,
      label: SirkelStrings.semantikKeterisian(terisi, widget.kuota),
      child: ExcludeSemantics(
        // 8-J4: lingkaran yang membuka sheet anggota diberi efek tekan seperti
        // kartu (KetukMengecil memakai Listener, onTap InkWell tetap jalan).
        child: ketuk == null
            ? isi
            : KetukMengecil(
                child: Material(
                  type: MaterialType.transparency,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(onTap: ketuk, child: isi),
                ),
              ),
      ),
    );
  }

  /// Isi satu tempat duduk: kursi [i], muncul pada urutan ke-[muncul]. Tipe
  /// widget di setiap posisi selalu sama (ScaleTransition → AnimatedSwitcher),
  /// sehingga state kursi tetap saat gabung/keluar.
  Widget _tempat(int i, double d, {required int muncul}) => ScaleTransition(
    scale: i == widget.sorotIndeks
        ? const AlwaysStoppedAnimation(1)
        : _animasiPop(muncul),
    child: AnimatedSwitcher(
      duration: AppMotion.durasi(context, AppMotion.panjang),
      transitionBuilder: (child, animasi) => child.key is _KunciSorot
          // Kursi sorot punya gerak mendarat sendiri; di sini cukup memudar
          // agar tidak dobel skala.
          ? FadeTransition(opacity: animasi, child: child)
          : ScaleTransition(
              scale: animasi.drive(CurveTween(curve: AppMotion.kurvaPegas)),
              child: child,
            ),
      child: _kursi(i, d),
    ),
  );

  /// 9-E13: tampilan besar: titik di tepi luar, lalu wajah anggota terbaru.
  List<Widget> _kursiBesar(double u, double d) {
    final scheme = Theme.of(context).colorScheme;
    final wajah = math.min(_terisi, LingkaranKursi.maksWajah);
    final awal = _terisi - wajah;
    final jari = (u - d) / 2 - u * LingkaranKursi._porsiPita - AppSizes.xs;
    return [
      Positioned.fill(
        child: CustomPaint(
          painter: PelukisTitikKursi(
            jumlah: widget.kuota - wajah,
            terisi: awal,
            warnaTerisi: scheme.primary,
            warnaKosong: scheme.outline,
            // Titik terisi muncul setelah wajahnya, dengan jeda yang sama.
            muncul: [for (var i = 0; i < awal; i++) _animasiPop(wajah + i)],
            pemicu: _pop,
          ),
        ),
      ),
      for (var i = awal; i < _terisi; i++)
        // Tempatnya tetap per orang: satu yang baru menggantikan yang paling
        // lama, yang lain tidak bergeser.
        AnimatedPositioned(
          key: ValueKey('wajah-${i % LingkaranKursi.maksWajah}'),
          duration: AppMotion.durasi(context, AppMotion.panjang),
          curve: AppMotion.kurva,
          left: _pusatWajah(i, wajah, u, jari).dx - d / 2,
          top: _pusatWajah(i, wajah, u, jari).dy - d / 2,
          width: d,
          height: d,
          child: _tempat(i, d, muncul: i - awal),
        ),
    ];
  }

  Offset _pusatWajah(int i, int jumlah, double u, double jari) =>
      LingkaranKursi._diKeliling(i % LingkaranKursi.maksWajah, jumlah, u, jari);

  Widget _kursi(int i, double d) {
    final scheme = Theme.of(context).colorScheme;
    if (i >= widget.anggota.length) {
      return CustomPaint(
        key: ValueKey('kursi-kosong-$i'),
        size: Size.square(d),
        painter: PelukisKursiKosong(warna: scheme.outline),
      );
    }
    final a = widget.anggota[i];
    if (i == widget.sorotIndeks) {
      return _KursiMendarat(key: _KunciSorot(a.id), ukuran: d, anggota: a);
    }
    return UserAvatar(
      key: ValueKey('kursi-${a.id}'),
      imagePath: a.avatar,
      nama: a.nama,
      size: d,
      withRing: true,
    );
  }
}

/// Key kursi sorot (dibedakan dari kursi biasa di transitionBuilder).
class _KunciSorot extends ValueKey<String> {
  const _KunciSorot(super.value);
}

/// Kursi pengguna yang baru gabung: mendarat dari atas (skala 1,6 → 1, kurva
/// pegas) sekali saat pertama tampil, berbingkai warna aksen.
class _KursiMendarat extends StatefulWidget {
  const _KursiMendarat({
    super.key,
    required this.ukuran,
    required this.anggota,
  });

  final double ukuran;
  final AppUser anggota;

  static const skalaAwal = 1.6;
  static const tebalBingkai = 3.0;

  @override
  State<_KursiMendarat> createState() => _KursiMendaratState();
}

class _KursiMendaratState extends State<_KursiMendarat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _kontrol = AnimationController(vsync: this);
  late final Animation<double> _pegas = _kontrol.drive(
    CurveTween(curve: AppMotion.kurvaPegas),
  );
  bool _dimulai = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dimulai) return;
    _dimulai = true;
    final durasi = AppMotion.durasi(context, AppMotion.panjang);
    if (durasi == Duration.zero) {
      _kontrol.value = 1;
      return;
    }
    _kontrol.duration = durasi;
    _kontrol.forward();
  }

  @override
  void dispose() {
    _kontrol.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.ukuran;
    final kursi = Container(
      width: d,
      height: d,
      padding: const EdgeInsets.all(_KursiMendarat.tebalBingkai),
      decoration: BoxDecoration(
        color: context.warna.aksen,
        shape: BoxShape.circle,
      ),
      child: UserAvatar(
        imagePath: widget.anggota.avatar,
        nama: widget.anggota.nama,
        size: d - _KursiMendarat.tebalBingkai * 2,
        withRing: true,
      ),
    );
    return AnimatedBuilder(
      animation: _pegas,
      builder: (context, child) {
        final t = _pegas.value;
        return Transform.translate(
          offset: Offset(0, -d * (1 - t)),
          child: Transform.scale(
            scale:
                _KursiMendarat.skalaAwal - (_KursiMendarat.skalaAwal - 1) * t,
            child: child,
          ),
        );
      },
      child: kursi,
    );
  }
}

/// Kursi kosong: lingkaran putus-putus. Publik untuk test.
class PelukisKursiKosong extends CustomPainter {
  PelukisKursiKosong({required this.warna});

  final Color warna;

  static const _jumlahPutus = 10;
  static const _tebal = 2.0;

  /// Porsi tiap ruas yang tergambar (sisanya celah).
  static const _porsiGaris = 0.55;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (size.shortestSide - _tebal) / 2;
    if (r <= 0) return;
    final kotak = Rect.fromCircle(center: size.center(Offset.zero), radius: r);
    final kuas = Paint()
      ..color = warna
      ..style = PaintingStyle.stroke
      ..strokeWidth = _tebal
      ..strokeCap = StrokeCap.round;
    const langkah = 2 * math.pi / _jumlahPutus;
    for (var i = 0; i < _jumlahPutus; i++) {
      canvas.drawArc(
        kotak,
        -math.pi / 2 + langkah * i,
        langkah * _porsiGaris,
        false,
        kuas,
      );
    }
  }

  @override
  bool shouldRepaint(PelukisKursiKosong oldDelegate) =>
      oldDelegate.warna != warna;
}

/// 9-E13: titik-titik kursi di tepi luar tampilan besar [LingkaranKursi]: [terisi]
/// titik pertama penuh, sisanya hanya garis tepi. Publik untuk test.
class PelukisTitikKursi extends CustomPainter {
  PelukisTitikKursi({
    required this.jumlah,
    required this.terisi,
    required this.warnaTerisi,
    required this.warnaKosong,
    this.muncul = const [],
    Listenable? pemicu,
  }) : super(repaint: pemicu);

  final int jumlah;
  final int terisi;
  final Color warnaTerisi;
  final Color warnaKosong;

  /// Skala kemunculan setiap titik terisi.
  final List<Animation<double>> muncul;

  static const _tebal = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    if (jumlah <= 0) return;
    final u = size.shortestSide;
    final jari = LingkaranKursi.ukuranTitik(jumlah, u) / 2;
    final penuh = Paint()..color = warnaTerisi;
    final garis = Paint()
      ..color = warnaKosong
      ..style = PaintingStyle.stroke
      ..strokeWidth = _tebal;
    for (var i = 0; i < jumlah; i++) {
      final pusat = LingkaranKursi.pusatTitik(i, jumlah, u);
      final skala = i >= terisi
          ? 0.0
          : i < muncul.length
          ? muncul[i].value
          : 1.0;
      // Titik yang belum muncul tampak kosong dulu.
      if (skala < 1) canvas.drawCircle(pusat, jari - _tebal / 2, garis);
      if (skala > 0) canvas.drawCircle(pusat, jari * skala, penuh);
    }
  }

  @override
  bool shouldRepaint(PelukisTitikKursi lama) =>
      lama.jumlah != jumlah ||
      lama.terisi != terisi ||
      lama.warnaTerisi != warnaTerisi ||
      lama.warnaKosong != warnaKosong;
}
