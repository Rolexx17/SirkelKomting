import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_haptik.dart';
import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/app_user.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../../../shared/widgets/masuk_bertahap.dart';
import '../../../shared/widgets/pegas_terpilih.dart';
import '../../../shared/widgets/pulau_aksi.dart';
import '../../../shared/widgets/sheet_form.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../../state/auth_provider.dart';
import '../profil_strings.dart';

/// 9-R24: membuka "Pilih avatar", lalu mengabarkan hasilnya. Satu pintu untuk
/// Profil, sheet Ubah profil, dan tawaran maskot untuk akun baru.
Future<void> ubahAvatar(BuildContext context) async {
  final auth = context.read<AuthProvider>();
  final pengguna = auth.pengguna;
  if (pengguna == null) return;
  final pulau = PulauAksi.dari(context);
  final baru = await showSheetIsi<String>(
    context,
    builder: (_) =>
        PilihAvatarSheet(pengguna: pengguna, fotoAsal: auth.fotoAsal),
  );
  if (baru == null) return;
  auth.ubahAvatar(baru);
  pulau.tampilkan(ProfilStrings.avatarDiperbarui);
}

/// Isi sheetnya: pratinjau besar, lalu kisi 4 kolom berisi 12 avatar, foto asal
/// akunnya (bila ada), dan inisial namanya. Ditutup dengan path yang dipilih
/// (kosong = inisial), atau null bila tidak ada yang diubah.
///
/// Dasar: WYSIWYG — yang dilihat di pratinjau adalah yang tampil di Profil dan di
/// kursi sirkel; belum ada yang berubah sebelum "Simpan".
class PilihAvatarSheet extends StatefulWidget {
  const PilihAvatarSheet({
    super.key,
    required this.pengguna,
    required this.fotoAsal,
  });

  final AppUser pengguna;

  /// Foto bawaan akunnya; kosong = tidak punya.
  final String fotoAsal;

  /// Pratinjau dan tanda pilihan (dipakai test).
  static const kunciPratinjau = ValueKey('pratinjau-avatar');
  static const kunciBingkai = ValueKey('bingkai-avatar-terpilih');

  @override
  State<PilihAvatarSheet> createState() => _PilihAvatarSheetState();
}

class _PilihAvatarSheetState extends State<PilihAvatarSheet> {
  static const _ukuranPratinjau = 120.0;
  static const _skalaAwal = 0.6;
  static const _kolom = 4;

  /// Kisinya tidak melebar lagi di layar lebar: satu ubin paling besar 88.
  static const _lebarKisi = 88.0 * _kolom + AppSizes.s * (_kolom - 1);

  late String _pilihan = widget.pengguna.avatar;

  late final _daftar = [
    ...AppAssets.avatarPilihan,
    if (widget.fotoAsal.isNotEmpty)
      (path: widget.fotoAsal, nama: ProfilStrings.fotoAsal),
    (path: '', nama: ProfilStrings.inisialNama),
  ];

  void _pilih(String path) {
    if (path == _pilihan) return;
    AppHaptik.ringan();
    setState(() => _pilihan = path);
  }

  @override
  Widget build(BuildContext context) {
    final berubah = _pilihan != widget.pengguna.avatar;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Isinya bisa digulir (HP landscape); tombolnya selalu terlihat.
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.tepiPermukaan,
                0,
                AppSizes.tepiPermukaan,
                AppSizes.s,
              ),
              child: bertahapkan(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      ProfilStrings.pilihAvatar,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSizes.m),
                    Center(child: _pratinjau()),
                    const SizedBox(height: AppSizes.l),
                    Center(child: _kisi()),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.tepiPermukaan,
              AppSizes.s,
              AppSizes.tepiPermukaan,
              AppSizes.tepiPermukaan,
            ),
            child: KetukMengecil(
              child: FilledButton(
                onPressed: () =>
                    Navigator.of(context).pop(berubah ? _pilihan : null),
                child: Text(
                  berubah ? ProfilStrings.simpan : ProfilStrings.tutup,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Berganti dengan satu pantulan. Pembaca layar mendengar pilihannya dari
  /// ubinnya, jadi di sini tidak diulang.
  Widget _pratinjau() => ExcludeSemantics(
    child: SizedBox.square(
      key: PilihAvatarSheet.kunciPratinjau,
      dimension: _ukuranPratinjau,
      child: AnimatedSwitcher(
        duration: AppMotion.durasi(context, AppMotion.panjang),
        switchInCurve: AppMotion.kurvaPegas,
        switchOutCurve: AppMotion.kurva,
        transitionBuilder: (child, animasi) => FadeTransition(
          opacity: animasi,
          child: ScaleTransition(
            scale: Tween(begin: _skalaAwal, end: 1.0).animate(animasi),
            child: child,
          ),
        ),
        child: UserAvatar(
          key: ValueKey(_pilihan),
          imagePath: _pilihan,
          nama: widget.pengguna.nama,
          size: _ukuranPratinjau,
        ),
      ),
    ),
  );

  Widget _kisi() => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: _lebarKisi),
    child: GridView.count(
      crossAxisCount: _kolom,
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSizes.s,
      crossAxisSpacing: AppSizes.s,
      children: [
        for (final (:path, :nama) in _daftar)
          _Ubin(
            path: path,
            label: nama,
            namaPengguna: widget.pengguna.nama,
            terpilih: path == _pilihan,
            onTap: () => _pilih(path),
          ),
      ],
    ),
  );
}

/// Satu pilihan avatar; yang terpilih berbingkai dan bercentang, jadi tidak hanya
/// dibedakan dari warnanya.
class _Ubin extends StatelessWidget {
  const _Ubin({
    required this.path,
    required this.label,
    required this.namaPengguna,
    required this.terpilih,
    required this.onTap,
  });

  final String path;
  final String label;
  final String namaPengguna;
  final bool terpilih;
  final VoidCallback onTap;

  static const _tebalBingkai = 3.0;

  /// Jarak avatar dari tepi ubin: bingkai dan celahnya.
  static const _sela = _tebalBingkai + 2;
  static const _ukuranCentang = 22.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: terpilih,
        inMutuallyExclusiveGroup: true,
        label: label,
        child: PegasTerpilih(
          terpilih: terpilih,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: ExcludeSemantics(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(_sela),
                    child: LayoutBuilder(
                      builder: (context, batas) => UserAvatar(
                        imagePath: path,
                        nama: namaPengguna,
                        size: batas.maxWidth,
                      ),
                    ),
                  ),
                  if (terpilih) ...[
                    DecoratedBox(
                      key: PilihAvatarSheet.kunciBingkai,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: scheme.primary,
                          width: _tebalBingkai,
                        ),
                      ),
                    ),
                    const Align(
                      alignment: Alignment.bottomRight,
                      child: _Lencana(
                        ikon: Icons.check,
                        ukuran: _ukuranCentang,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 9-R24: tanda bahwa avatarnya bisa diganti, di sudut avatar Profil.
class LencanaPensil extends StatelessWidget {
  const LencanaPensil({super.key});

  static const ukuran = 28.0;

  @override
  Widget build(BuildContext context) =>
      const _Lencana(ikon: Icons.edit_outlined, ukuran: ukuran);
}

/// Lingkaran primary kecil berikon, berbingkai warna permukaan.
class _Lencana extends StatelessWidget {
  const _Lencana({required this.ikon, required this.ukuran});

  final IconData ikon;
  final double ukuran;

  static const _tebalBingkai = 2.0;
  static const _porsiIkon = 0.58;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: scheme.primary,
        shape: BoxShape.circle,
        border: Border.all(color: scheme.surface, width: _tebalBingkai),
      ),
      child: Icon(ikon, size: ukuran * _porsiIkon, color: scheme.onPrimary),
    );
  }
}
