import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../core/constants/app_sizes.dart';
import '../../shared/widgets/logo_sirkel.dart';
import '../../shared/widgets/rumah_maskot.dart';
import '../maskot/pintasan_maskot.dart';

/// 9-C28: tempat logo di rail sebagai rumah maskot untuk keempat tab. Setinggi
/// logonya beserta jarak di atasnya ([tinggi]), jadi susunan rail tidak berubah;
/// seluruh ruang itu menjadi area ketuknya.
///
/// Selama tur (maskotnya di kartu tur) tempatnya diisi [LogoSirkel].
///
/// Dasar: Apple HIG — kontinuitas ruang: rail tidak ikut tergulir atau berganti
/// bersama tabnya, jadi maskotnya selalu ada di tempat yang sama.
class RumahRail extends StatelessWidget {
  const RumahRail({super.key, required this.sumber});

  /// Pintasan tab yang sedang tampil.
  final SumberPintasan? Function() sumber;

  static const ukuran = 40.0;
  static const jarakAtas = AppSizes.s;
  static const tinggi = jarakAtas + ukuran;

  /// Dari tepi atas maskot ke ikon menu (24 px, di tengah tombol 48),
  /// dikurangi sela 2 px.
  static const _ruangTanda = jarakAtas + (48 - 24) / 2 - 2;

  @override
  Widget build(BuildContext context) => _RuangKetuk(
    child: SizedBox.square(
      dimension: tinggi,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: RumahMaskot(
          ukuran: ukuran,
          ruangTanda: _ruangTanda,
          sumber: sumber,
          pengganti: const LogoSirkel(ukuran: ukuran),
        ),
      ),
    ),
  );
}

/// Sentuhan di mana pun di ruangnya diteruskan ke titik tengah maskot (cara yang
/// sama dengan area ketuk 48 px tombol Material).
class _RuangKetuk extends SingleChildRenderObjectWidget {
  const _RuangKetuk({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRuangKetuk();
}

class _RenderRuangKetuk extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    final tengah = Offset(size.width / 2, size.height - RumahRail.ukuran / 2);
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(tengah),
      position: tengah,
      hitTest: (hasil, _) => super.hitTest(hasil, position: tengah),
    );
  }
}
