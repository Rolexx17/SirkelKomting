import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_haptik.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/akun.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/spinner_tombol.dart';
import '../../shared/widgets/teks_galat.dart';
import '../../state/auth_provider.dart';
import 'auth_strings.dart';
import 'auth_validator.dart';
import 'widgets/auth_brand_panel.dart';
import 'widgets/auth_form_layout.dart';
import 'widgets/lupa_sandi_sheet.dart';

/// Halaman Masuk: form email kampus + kata sandi. Hanya akun terdaftar yang bisa
/// masuk (AuthProvider); pesan "Email belum terdaftar"/"Kata sandi salah" tampil
/// di kolomnya masing-masing. Berhasil → MainShell.
class MasukScreen extends StatefulWidget {
  const MasukScreen({super.key});

  @override
  State<MasukScreen> createState() => _MasukScreenState();
}

class _MasukScreenState extends State<MasukScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _sandiController = TextEditingController();

  // 9-R7: kolom yang ditolak bergoyang singkat (lihat [KolomBergoyang]).
  final _goyangEmail = GlobalKey<KolomBergoyangState>();
  final _goyangSandi = GlobalKey<KolomBergoyangState>();

  // Pengenal ketukan khusus untuk kata "Daftar" di RichText.
  late final TapGestureRecognizer _ketukDaftar;

  // Sebelum tombol Masuk ditekan, error tidak ditampilkan; sesudahnya diperbarui saat mengetik.
  AutovalidateMode _modeValidasi = AutovalidateMode.disabled;

  // Pesan dari hasil masuk (bukan dari validator); hilang saat kolomnya diubah.
  String? _errorEmail;
  String? _errorSandi;

  @override
  void initState() {
    super.initState();
    _ketukDaftar = TapGestureRecognizer()..onTap = _keDaftar;
  }

  @override
  void dispose() {
    // Recognizer tidak dibuang otomatis oleh RichText, jadi wajib di-dispose di sini.
    _ketukDaftar.dispose();
    _emailController.dispose();
    _sandiController.dispose();
    super.dispose();
  }

  void _keDaftar() => Navigator.of(context).pushNamed(AppRoutes.daftar);

  Future<void> _masuk() async {
    // validate() menjalankan validator setiap kolom dan menampilkan pesannya.
    if (!_formKey.currentState!.validate()) {
      setState(() => _modeValidasi = AutovalidateMode.onUserInteraction);
      gulirKeGalatPertama(context);
      return;
    }
    final hasil = await context.read<AuthProvider>().masuk(
      _emailController.text.trim(),
      _sandiController.text,
    );
    if (!mounted) return;
    switch (hasil) {
      case HasilMasuk.berhasil:
        // Riwayat dihapus agar tombol kembali di Beranda tidak membuka Masuk lagi.
        Navigator.of(context)
            .pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
      case HasilMasuk.emailTidakTerdaftar:
        setState(() => _errorEmail = AuthStrings.emailBelumTerdaftar);
        _tolak(_goyangEmail);
      case HasilMasuk.sandiSalah:
        setState(() => _errorSandi = AuthStrings.sandiSalah);
        _tolak(_goyangSandi);
    }
  }

  /// 9-R7: masuk ditolak: gulir ke pesannya, goyangkan [kolom] terkait, dan
  /// getar ringan sekali.
  void _tolak(GlobalKey<KolomBergoyangState> kolom) {
    gulirKeGalatPertama(context);
    kolom.currentState?.goyang();
    AppHaptik.ringan();
  }

  Future<void> _lupaSandi() async {
    // Email yang sudah diketik di form ikut diisikan ke sheet.
    final email = await showLupaSandiSheet(
      context,
      emailAwal: _emailController.text.trim(),
    );
    if (email == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AuthStrings.tautanTerkirim(email))),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final memproses = context.select<AuthProvider, bool>((a) => a.memproses);

    return Scaffold(
      body: AuthFormLayout(
        // Selama proses masuk, form tidak bisa disentuh.
        isi: AbsorbPointer(
          absorbing: memproses,
          child: Form(
            key: _formKey,
            autovalidateMode: _modeValidasi,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSizes.l),
                // P7: di layar ≥ 840 logo sudah tampil di panel brand (kiri),
                // jadi logo di atas form disembunyikan agar tidak muncul dua kali.
                // 8-R3: LogoSirkel + wordmark (dulu logo PNG).
                if (!context.isExpanded) ...const [
                  Align(alignment: Alignment.centerLeft, child: MerekSirkel()),
                  SizedBox(height: AppSizes.xxl),
                ],
                Text(AuthStrings.masukJudul, style: text.headlineMedium),
                const SizedBox(height: AppSizes.s),
                Text(
                  AuthStrings.masukSubjudul,
                  style: text.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSizes.xxl),
                KolomBergoyang(
                  key: _goyangEmail,
                  child: AppTextField(
                    label: AuthStrings.labelEmail,
                    icon: Icons.mail_outline,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: AuthValidator.email,
                    errorText: _errorEmail,
                    onChanged: (_) {
                      if (_errorEmail != null) {
                        setState(() => _errorEmail = null);
                      }
                    },
                  ),
                ),
                const SizedBox(height: AppSizes.m),
                KolomBergoyang(
                  key: _goyangSandi,
                  child: AppTextField(
                    label: AuthStrings.labelSandi,
                    icon: Icons.lock_outline,
                    controller: _sandiController,
                    obscure: true,
                    validator: AuthValidator.kataSandi,
                    errorText: _errorSandi,
                    onChanged: (_) {
                      if (_errorSandi != null) {
                        setState(() => _errorSandi = null);
                      }
                    },
                  ),
                ),
                const SizedBox(height: AppSizes.s),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _lupaSandi,
                    child: const Text(AuthStrings.lupaSandi),
                  ),
                ),
                const SizedBox(height: AppSizes.m),
                FilledButton(
                  onPressed: memproses ? null : _masuk,
                  child: IsiTombolProses(
                    memproses: memproses,
                    label: AuthStrings.masuk,
                  ),
                ),
              ],
            ),
          ),
        ),
        bawah: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.s),
            // P3: RichText = satu paragraf dengan beberapa TextSpan bergaya berbeda.
            // Berbeda dengan Text.rich, RichText tidak mewarisi DefaultTextStyle dan
            // skala teks, jadi gaya dasar dan textScaler diisi manual dari tema.
            child: RichText(
              textAlign: TextAlign.center,
              textScaler: MediaQuery.textScalerOf(context),
              text: TextSpan(
                style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                children: [
                  const TextSpan(text: AuthStrings.belumPunyaAkun),
                  // Hanya span ini yang punya recognizer, jadi hanya "Daftar" yang bisa diketuk.
                  TextSpan(
                    text: AuthStrings.daftar,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                    recognizer: _ketukDaftar,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 9-R7: membuat [child] bergoyang mendatar singkat ([AppMotion.ayunanGoyang]
/// ayunan yang mengecil) saat [KolomBergoyangState.goyang] dipanggil, lalu
/// kembali tepat ke posisinya. Tanpa goyang bila animasi dimatikan.
///
/// Dasar: Apple HIG — isyarat "ditolak" yang langsung dikenali (seperti sandi
/// salah di layar kunci), melengkapi pesan galat, bukan menggantikannya.
class KolomBergoyang extends StatefulWidget {
  const KolomBergoyang({super.key, required this.child});

  final Widget child;

  @override
  State<KolomBergoyang> createState() => KolomBergoyangState();
}

class KolomBergoyangState extends State<KolomBergoyang>
    with SingleTickerProviderStateMixin {
  late final AnimationController _kontrol = AnimationController(vsync: this);

  /// Simpangan terjauh ke kiri/kanan (piksel).
  static const _simpangan = 10.0;

  void goyang() {
    final lama = AppMotion.durasi(context, AppMotion.goyang);
    if (lama == Duration.zero) return;
    _kontrol
      ..duration = lama
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _kontrol.dispose();
    super.dispose();
  }

  /// Gelombang sinus yang meluruh; 0 di awal dan di akhir.
  static double _geser(double t) => t == 0 || t == 1
      ? 0
      : _simpangan *
            (1 - t) *
            math.sin(2 * math.pi * AppMotion.ayunanGoyang * t);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _kontrol,
      builder: (context, child) => Transform.translate(
        offset: Offset(_geser(_kontrol.value), 0),
        child: child,
      ),
      child: widget.child,
    );
  }
}
