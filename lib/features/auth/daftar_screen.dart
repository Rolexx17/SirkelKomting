import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import '../../core/utils/responsive.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/models/akun.dart';
import '../../data/models/data_akademik.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/centang_wajib.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/rumah_maskot.dart';
import '../../shared/widgets/teks_galat.dart';
import '../../shared/widgets/tombol_proses.dart';
import '../../shared/widgets/ukuran_halus.dart';
import '../../state/auth_provider.dart';
import 'auth_strings.dart';
import 'auth_validator.dart';
import 'ketentuan_screen.dart';
import 'widgets/auth_form_layout.dart';
import 'widgets/indikator_sandi.dart';
import 'widgets/tautan_akun.dart';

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

  final _tombol = GlobalKey<TombolProsesState>();
  bool _setuju = false;

  /// 9-R6 (V1): true setelah "Buat akun" pernah ditekan; galat centang tampil
  /// selama persetujuan belum dicentang.
  bool _sudahKirim = false;
  AutovalidateMode _modeValidasi = AutovalidateMode.disabled;

  /// 9-R17: true sejak isian lolos validasi dan dikirim. Isiannya tidak
  /// divalidasi lagi, karena akun yang baru saja dibuat form ini akan terbaca
  /// "sudah terdaftar". Kembali false hanya bila pendaftarannya ditolak.
  bool _mengirim = false;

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

  /// 9-R22: Daftar dibuka dari Masuk, jadi cukup kembali ke sana.
  void _keMasuk() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(AppRoutes.masuk);
    }
  }

  /// Membuka Ketentuan penggunaan; "Saya mengerti" sekaligus mencentang persetujuan.
  Future<void> _bukaKetentuan() async {
    final mengerti = await bukaKetentuanDariDaftar(context);
    if (!mounted || !mengerti) return;
    setState(() => _setuju = true);
  }

  Future<void> _buatAkun() async {
    setState(() {
      _modeValidasi = AutovalidateMode.onUserInteraction;
      _sudahKirim = true;
    });
    // 9-R6 (V1): semua galat (kolom + centang) tampil sekaligus, lalu layar
    // digulir ke galat pertama.
    final kolomValid = _formKey.currentState!.validate();
    if (!kolomValid || !_setuju) {
      gulirKeGalatPertama(context);
      return;
    }

    setState(() => _mengirim = true);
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
    if (hasil != HasilDaftar.berhasil) setState(() => _mengirim = false);
    switch (hasil) {
      case HasilDaftar.berhasil:
        break;
      case HasilDaftar.nimTidakValid:
        setState(() => _errorNim = DummyData.alasanNimDitolak(nim));
        gulirKeGalatPertama(context);
        return;
      case HasilDaftar.nimTerdaftar:
        setState(() => _errorNim = AuthStrings.nimTerdaftar);
        gulirKeGalatPertama(context);
        return;
      case HasilDaftar.emailTidakValid:
        setState(() => _errorEmail = AuthStrings.emailTidakValid);
        gulirKeGalatPertama(context);
        return;
      case HasilDaftar.emailTerdaftar:
        setState(() => _errorEmail = AuthStrings.emailTerdaftar);
        gulirKeGalatPertama(context);
        return;
    }

    // 9-R10: centang di tombol, lalu pindah.
    await _tombol.currentState?.sukses();
    if (!mounted) return;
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
        // Tombol kembali ada di layout (bukan AppBar) supaya ikut berada di
        // panel kanan saat tampilan dua panel di layar lebar.
        kembali: AbsorbPointer(
          absorbing: memproses,
          child: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: AuthStrings.kembali,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        isi: AbsorbPointer(
          absorbing: memproses,
          child: Form(
            key: _formKey,
            autovalidateMode: _mengirim
                ? AutovalidateMode.disabled
                : _modeValidasi,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 8-R3: judul halaman headlineMedium ExtraBold (dari tema).
                // 9-C16: tanpa logo di layar ini, jadi maskot di kanan judulnya;
                // di layar ≥ 840 ia di panel brand.
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AuthStrings.daftarJudul,
                        style: text.headlineMedium,
                      ),
                    ),
                    if (context.maskotNyala && !context.isExpanded) ...const [
                      SizedBox(width: AppSizes.sm),
                      RumahMaskot(),
                    ],
                  ],
                ),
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
                  validator: (nilai) =>
                      AuthValidator.nim(nilai, periksaTerdaftar: !_mengirim),
                  errorText: _errorNim,
                  onChanged: (_) {
                    if (_errorNim != null) setState(() => _errorNim = null);
                  },
                ),
                // Ringkasan akademik muncul begitu NIM dikenali data akademik.
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _nimController,
                  builder: (context, nilai, _) =>
                      _RingkasAkademik(nim: nilai.text, mengirim: _mengirim),
                ),
                const SizedBox(height: AppSizes.m),
                AppTextField(
                  label: AuthStrings.labelEmail,
                  icon: Icons.mail_outline,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  // Email baru: wajib .ac.id dan belum dipakai akun lain.
                  validator: (nilai) => AuthValidator.emailBaru(
                    nilai,
                    periksaTerdaftar: !_mengirim,
                  ),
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
                // 9-R6: baris centang bersama (CentangWajib) dengan galat.
                CentangWajib(
                  nilai: _setuju,
                  onChanged: (nilai) => setState(() => _setuju = nilai),
                  galat: _sudahKirim && !_setuju
                      ? AuthStrings.ketentuanWajib
                      : null,
                  // CheckboxListTile menggabungkan semantics judulnya, jadi
                  // tautan juga disediakan sebagai aksi khusus pembaca layar.
                  judul: Semantics(
                    customSemanticsActions: {
                      const CustomSemanticsAction(
                        label: AuthStrings.bukaKetentuan,
                      ): _bukaKetentuan,
                    },
                    // Ketukan di tautan ditangkap recognizer span (lebih dalam
                    // di pohon), sisanya mencentang.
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
                ),
                const SizedBox(height: AppSizes.l),
                // 9-R6 (V1): tombol hanya nonaktif saat memproses, bukan karena
                // isian atau persetujuan belum lengkap.
                TombolProses(
                  key: _tombol,
                  label: AuthStrings.buatAkun,
                  memproses: memproses,
                  onPressed: _buatAkun,
                ),
                // 9-R22: di dalam kartunya, tepat di bawah tombolnya. Ruang ketuk
                // tautannya sendiri 12 di atas teksnya, jadi jaraknya
                // AppSizes.m.
                const SizedBox(height: AppSizes.xs),
                TautanAkun(
                  tanya: AuthStrings.sudahPunyaAkun,
                  tautan: AuthStrings.masuk,
                  onKetuk: _keMasuk,
                ),
                Text(
                  AuthStrings.infoMentor,
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu kecil "Prodi · Angkatan X · Semester S · N mata kuliah KRS"; kosong bila NIM
/// belum dikenali.
class _RingkasAkademik extends StatelessWidget {
  const _RingkasAkademik({required this.nim, required this.mengirim});

  final String nim;

  /// 9-R17: true = kartunya tetap tampil walau NIM ini baru saja terdaftar.
  final bool mengirim;

  @override
  Widget build(BuildContext context) {
    final akademik = AuthValidator.nim(nim, periksaTerdaftar: !mengirim) == null
        ? DummyData.cariDataAkademik(nim)
        : null;

    // Umpan balik: kartu muncul (tinggi membesar + fade) saat NIM dikenali dan
    // hilang halus saat NIM diubah menjadi tidak valid.
    return UkuranHalus(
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
      child: KartuKaca(
        margin: EdgeInsets.zero,
        ragam: RagamKaca.warna,
        color: context.kacaIsi.berwarna(scheme.secondaryContainer),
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
