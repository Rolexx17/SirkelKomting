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

  /// Kursi paling banyak yang digambar; kuota lebih besar hanya menampilkan
  /// lingkaran tengah + angka.
  static const maksKursi = 12;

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
    final r = (ukuran - d) / 2;
    final sudut = -math.pi / 2 + 2 * math.pi * indeks / jumlah;
    return Offset(
      ukuran / 2 + r * math.cos(sudut),
      ukuran / 2 + r * math.sin(sudut),
    );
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

  int get _jumlahKursi =>
      widget.kuota > LingkaranKursi.maksKursi ? 0 : widget.kuota;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Sekali saja saat pertama tampil (rebuild karena gabung/keluar tidak
    // mengulang pop berurutan).
    if (_dimulai) return;
    _dimulai = true;
    final durasi = AppMotion.durasi(context, AppMotion.panjang);
    if (durasi == Duration.zero || _jumlahKursi == 0) {
      _pop.value = 1;
      return;
    }
    final jeda = AppMotion.jedaBertahap * math.max(_jumlahKursi - 1, 0);
    _pop.duration = durasi + jeda;
    _pop.forward();
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  /// Animasi pop kursi ke-[i]: berjeda [AppMotion.jedaBertahap] per kursi.
  Animation<double> _animasiPop(int i) {
    final total = _pop.duration;
    if (total == null || total == Duration.zero) {
      return const AlwaysStoppedAnimation(1);
    }
    final mulai = AppMotion.jedaBertahap * i;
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
    final n = _jumlahKursi;
    final terisi = math.min(widget.anggota.length, widget.kuota);
    final d = n == 0 ? 0.0 : LingkaranKursi.ukuranKursi(n, u);
    final tengah = n == 0 ? u * 0.6 : math.max(u - d * 2 - AppSizes.s * 2, 0.0);
    final durasiGanti = AppMotion.durasi(context, AppMotion.panjang);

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
              // Tipe widget di setiap posisi selalu sama (ScaleTransition →
              // AnimatedSwitcher), sehingga state kursi tetap saat gabung/keluar.
              child: ScaleTransition(
                scale: i == widget.sorotIndeks
                    ? const AlwaysStoppedAnimation(1)
                    : _animasiPop(i),
                child: AnimatedSwitcher(
                  duration: durasiGanti,
                  transitionBuilder: (child, animasi) =>
                      child.key is _KunciSorot
                      // Kursi sorot punya gerak mendarat sendiri; di sini cukup
                      // memudar agar tidak dobel skala.
                      ? FadeTransition(opacity: animasi, child: child)
                      : ScaleTransition(
                          scale: animasi.drive(
                            CurveTween(curve: AppMotion.kurvaPegas),
                          ),
                          child: child,
                        ),
                  child: _kursi(i, d),
                ),
              ),
            ),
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
