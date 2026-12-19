import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/models/akun.dart';
import '../../data/models/data_akademik.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/spinner_tombol.dart';
import '../../state/auth_provider.dart';
import 'auth_strings.dart';
import 'auth_validator.dart';
import 'ketentuan_screen.dart';
import 'widgets/auth_form_layout.dart';
import 'widgets/indikator_sandi.dart';

/// Halaman Daftar: nama, NIM, email, kata sandi, dan persetujuan.
/// Prodi, angkatan, dan KRS dibaca dari data akademik NIM (simulasi SIAKAD).
class DaftarScreen extends StatefulWidget {
  const DaftarScreen({super.key});

  @override
  State<DaftarScreen> createState() => _DaftarScreenState();
}

class _DaftarScreenState extends State<DaftarScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nimController = TextEditingController();
  final _emailController = TextEditingController();
  final _sandiController = TextEditingController();

  bool _setuju = false;
  AutovalidateMode _modeValidasi = AutovalidateMode.disabled;

  // 7-R1: pengenal ketukan untuk tautan "ketentuan penggunaan" di kalimat persetujuan.
  late final TapGestureRecognizer _ketukKetentuan;

  // Pesan dari hasil daftar (NIM/email sudah terdaftar); hilang saat kolomnya diubah.
  String? _errorNim;
  String? _errorEmail;

  @override
  void initState() {
    super.initState();
    _ketukKetentuan = TapGestureRecognizer()..onTap = _bukaKetentuan;
  }

  @override
  void dispose() {
    // Recognizer tidak dibuang otomatis oleh Text.rich, jadi wajib di-dispose.
    _ketukKetentuan.dispose();
    _namaController.dispose();
    _nimController.dispose();
    _emailController.dispose();
    _sandiController.dispose();
    super.dispose();
  }

  /// Membuka Ketentuan penggunaan; "Saya mengerti" sekaligus mencentang persetujuan.
  Future<void> _bukaKetentuan() async {
    final mengerti = await bukaKetentuanDariDaftar(context);
    if (!mounted || !mengerti) return;
    setState(() => _setuju = true);
  }

  Future<void> _buatAkun() async {
    setState(() => _modeValidasi = AutovalidateMode.onUserInteraction);
    if (!_formKey.currentState!.validate()) return;

    // Akun baru menjadi pengguna aktif dan selalu mulai sebagai peserta;
    // pengajuan mentor dilakukan dari Profil (butuh pemeriksaan nilai).
    final nim = _nimController.text.trim();
    final hasil = await context.read<AuthProvider>().daftar(
      nama: _namaController.text.trim(),
      nim: nim,
      email: _emailController.text.trim(),
      kataSandi: _sandiController.text,
    );
    if (!mounted) return;
    switch (hasil) {
      case HasilDaftar.berhasil:
        break;
      case HasilDaftar.nimTidakValid:
        setState(() => _errorNim = DummyData.alasanNimDitolak(nim));
        return;
      case HasilDaftar.nimTerdaftar:
        setState(() => _errorNim = AuthStrings.nimTerdaftar);
        return;
      case HasilDaftar.emailTidakValid:
        setState(() => _errorEmail = AuthStrings.emailTidakValid);
        return;
      case HasilDaftar.emailTerdaftar:
        setState(() => _errorEmail = AuthStrings.emailTerdaftar);
        return;
    }

    // Messenger diambil sebelum pindah halaman; SnackBar tetap tampil di MainShell.
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text(AuthStrings.akunDibuat)));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final memproses = context.select<AuthProvider, bool>((a) => a.memproses);

    return Scaffold(
      body: AuthFormLayout(
        isi: AbsorbPointer(
          absorbing: memproses,
          child: Form(
            key: _formKey,
            autovalidateMode: _modeValidasi,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Tombol kembali ada di dalam form (bukan AppBar) supaya ikut
                // berada di panel kanan saat tampilan dua panel di layar lebar.
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    tooltip: AuthStrings.kembali,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
                const SizedBox(height: AppSizes.s),
                // 8-R3: judul halaman headlineMedium ExtraBold (dari tema).
                Text(AuthStrings.daftarJudul, style: text.headlineMedium),
                const SizedBox(height: AppSizes.s),
                Text(
                  AuthStrings.daftarSubjudul,
                  style: text.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSizes.xl),
                AppTextField(
                  label: AuthStrings.labelNama,
                  icon: Icons.person_outline,
                  controller: _namaController,
                  keyboardType: TextInputType.name,
                  validator: AuthValidator.nama,
                ),
                const SizedBox(height: AppSizes.m),
                // NIM: keyboard angka, hanya digit, maksimal 9 (penghitung n/9).
                AppTextField(
                  label: AuthStrings.labelNim,
                  icon: Icons.badge_outlined,
                  controller: _nimController,
                  helperText: AuthStrings.helperNim,
                  keyboardType: TextInputType.number,
                  maxLength: AuthValidator.panjangNim,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: AuthValidator.nim,
                  errorText: _errorNim,
                  onChanged: (_) {
                    if (_errorNim != null) setState(() => _errorNim = null);
                  },
                ),
                // Ringkasan akademik muncul begitu NIM dikenali data akademik.
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _nimController,
                  builder: (context, nilai, _) =>
                      _RingkasAkademik(nim: nilai.text),
                ),
                const SizedBox(height: AppSizes.m),
                AppTextField(
                  label: AuthStrings.labelEmail,
                  icon: Icons.mail_outline,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  // Email baru: wajib .ac.id dan belum dipakai akun lain.
                  validator: AuthValidator.emailBaru,
                  errorText: _errorEmail,
                  onChanged: (_) {
                    if (_errorEmail != null) setState(() => _errorEmail = null);
                  },
                ),
                const SizedBox(height: AppSizes.m),
                AppTextField(
                  label: AuthStrings.labelSandi,
                  icon: Icons.lock_outline,
                  controller: _sandiController,
                  obscure: true,
                  validator: AuthValidator.kataSandi,
                ),
                // Indikator kekuatan sandi ikut berubah setiap kali sandi diketik.
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _sandiController,
                  builder: (context, nilai, _) =>
                      IndikatorSandi(sandi: nilai.text),
                ),
                const SizedBox(height: AppSizes.s),
                // 8-R4: baris centang (bukan kartu) → tanpa KetukMengecil.
                InkWell(
                  onTap: () => setState(() => _setuju = !_setuju),
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppSizes.radiusS),
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _setuju,
                        onChanged: (nilai) =>
                            setState(() => _setuju = nilai ?? false),
                      ),
                      // Ketukan di tautan ditangkap recognizer span (lebih dalam
                      // di pohon), sisanya diteruskan ke InkWell untuk mencentang.
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: AuthStrings.setujuAwal,
                            children: [
                              TextSpan(
                                text: AuthStrings.tautanKetentuan,
                                style: TextStyle(
                                  color: scheme.primary,
                                  decoration: TextDecoration.underline,
                                  decorationColor: scheme.primary,
                                ),
                                recognizer: _ketukKetentuan,
                              ),
                            ],
                          ),
                          style: text.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // onPressed null = tombol nonaktif sampai checkbox persetujuan dicentang.
        bawah: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: _setuju && !memproses ? _buatAkun : null,
              child: memproses
                  ? const SpinnerTombol()
                  : const Text(AuthStrings.buatAkun),
            ),
            const SizedBox(height: AppSizes.s),
            Text(
              AuthStrings.infoMentor,
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu kecil "Prodi · Angkatan X · Semester S · N mata kuliah KRS"; kosong bila NIM
/// belum dikenali.
class _RingkasAkademik extends StatelessWidget {
  const _RingkasAkademik({required this.nim});

  final String nim;

  @override
  Widget build(BuildContext context) {
    final akademik = AuthValidator.nim(nim) == null
        ? DummyData.cariDataAkademik(nim)
        : null;

    // Umpan balik: kartu muncul (tinggi membesar + fade) saat NIM dikenali dan
    // hilang halus saat NIM diubah menjadi tidak valid.
    return AnimatedSize(
      duration: AppMotion.durasi(context, AppMotion.sedang),
      curve: AppMotion.kurva,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: AppMotion.durasi(context, AppMotion.sedang),
        child: akademik == null
            ? const SizedBox(key: ValueKey('kosong'), width: double.infinity)
            : KeyedSubtree(
                key: ValueKey(akademik.nim),
                child: _kartu(context, akademik),
              ),
      ),
    );
  }

  Widget _kartu(BuildContext context, DataAkademik akademik) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.s),
      child: Card.filled(
        margin: EdgeInsets.zero,
        color: scheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.sm),
          child: Row(
            children: [
              Icon(Icons.school, color: scheme.onSecondaryContainer),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Text(
                  AuthStrings.ringkasAkademik(
                    akademik.prodi,
                    akademik.angkatan,
                    akademik.semester,
                    akademik.krs.length,
                  ),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSecondaryContainer),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
