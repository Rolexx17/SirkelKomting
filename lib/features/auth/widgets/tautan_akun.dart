import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../core/constants/app_sizes.dart';

/// 9-R22: tautan ke layar pasangannya, tepat di bawah tombol utama di dalam kartu
/// form: "Belum punya akun? Daftar" di Masuk, "Sudah punya akun? Masuk" di Daftar.
///
/// Dasar: hukum kedekatan (Gestalt) & jalur baca — setelah melihat tombol Masuk,
/// orang yang belum punya akun langsung menemukan jalannya di bawah tombol itu.
class TautanAkun extends StatefulWidget {
  const TautanAkun({
    super.key,
    required this.tanya,
    required this.tautan,
    required this.onKetuk,
  });

  /// Bagian kalimat yang tidak bisa diketuk.
  final String tanya;
  final String tautan;
  final VoidCallback onKetuk;

  @override
  State<TautanAkun> createState() => _TautanAkunState();
}

class _TautanAkunState extends State<TautanAkun> {
  /// Pengenal ketukan khusus untuk [TautanAkun.tautan].
  late final TapGestureRecognizer _ketuk;

  @override
  void initState() {
    super.initState();
    _ketuk = TapGestureRecognizer()..onTap = () => widget.onKetuk();
  }

  @override
  void dispose() {
    // Recognizer tidak dibuang otomatis oleh RichText, jadi wajib di-dispose di
    // sini.
    _ketuk.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return _RuangKetukTeks(
      // P3: RichText = satu paragraf dengan beberapa TextSpan bergaya berbeda.
      // Berbeda dengan Text.rich, RichText tidak mewarisi DefaultTextStyle dan
      // skala teks, jadi gaya dasar dan textScaler diisi manual dari tema.
      child: RichText(
        textAlign: TextAlign.center,
        textScaler: MediaQuery.textScalerOf(context),
        text: TextSpan(
          style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
          children: [
            TextSpan(text: widget.tanya),
            // Hanya span ini yang punya recognizer, jadi hanya kata ini yang bisa
            // diketuk.
            TextSpan(
              text: widget.tautan,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: scheme.primary,
              ),
              recognizer: _ketuk,
            ),
          ],
        ),
      ),
    );
  }
}

/// Teks di tengah ruang setinggi paling sedikit 48. Sentuhan di atas, di bawah,
/// atau sedikit di samping teksnya diteruskan ke bagian teks terdekat (cara yang
/// sama dengan area ketuk 48 px tombol Material), jadi area ketuk sebuah TextSpan
/// tidak hanya setinggi hurufnya.
class _RuangKetukTeks extends SingleChildRenderObjectWidget {
  const _RuangKetukTeks({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRuangKetukTeks();
}

class _RenderRuangKetukTeks extends RenderPositionedBox {
  static const _tinggi = kMinInteractiveDimension;
  static const _samping = AppSizes.m;

  _RenderRuangKetukTeks() : super(heightFactor: 1);

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      super.computeDryLayout(_lapang(constraints));

  @override
  void performLayout() {
    final anak = child!..layout(constraints.loosen(), parentUsesSize: true);
    size = _lapang(constraints).constrain(
      Size(
        constraints.hasBoundedWidth ? constraints.maxWidth : anak.size.width,
        anak.size.height,
      ),
    );
    alignChild();
  }

  static BoxConstraints _lapang(BoxConstraints batas) => batas.copyWith(
    minHeight: _tinggi.clamp(batas.minHeight, batas.maxHeight),
  );

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final anak = child;
    if (anak == null || !size.contains(position)) return false;
    final kotak = (anak.parentData! as BoxParentData).offset & anak.size;
    // Jauh di samping teksnya bukan ketukan pada tautan.
    if (kotak.isEmpty ||
        position.dx < kotak.left - _samping ||
        position.dx > kotak.right + _samping) {
      return false;
    }
    // RenderParagraph hanya menerima sentuhan di dalam kotak huruf, yang lebih
    // pendek daripada barisnya: pada bodyLarge 16/24 kotak itu 3,16–23,32 dari
    // atas baris, jadi titik di tepi baris tidak mengenai apa pun. Seperempat
    // tinggi teks ke dalam selalu di dalam hurufnya, di skala teks berapa pun.
    final sisip = kotak.height / 4;
    final dekat = Offset(
      position.dx.clamp(kotak.left + 1, kotak.right - 1),
      position.dy.clamp(kotak.top + sisip, kotak.bottom - sisip),
    );
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(dekat),
      position: dekat,
      hitTest: (hasil, _) => super.hitTest(hasil, position: dekat),
    );
  }
}
