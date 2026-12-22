import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_haptik.dart';
import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/sesi.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../../../shared/widgets/pegas_terpilih.dart';
import '../../../shared/widgets/pulau_aksi.dart';
import '../../../shared/widgets/sheet_form.dart';
import '../../../shared/widgets/teks_galat.dart';
import '../../../state/sirkel_provider.dart';
import '../sirkel_saya_strings.dart';

/// Membuka sheet penilaian mentor untuk [sesi] yang sudah selesai:
/// 5 bintang (wajib) dan komentar opsional. Mengembalikan true bila terkirim.
///
/// 9-C2: [bintangAwal] 1–5 = bintang yang sudah diketuk di kartu ajakan
/// Beranda (langsung terisi); 0 = belum memilih.
Future<bool?> showPenilaianSheet(
  BuildContext context, {
  required Sesi sesi,
  int bintangAwal = 0,
}) {
  // Aman keyboard: kolom komentar & tombol Kirim tetap terjangkau (6-C5).
  return showSheetForm<bool>(
    context,
    builder: (_) => _PenilaianSheet(sesi: sesi, bintangAwal: bintangAwal),
  );
}

class _PenilaianSheet extends StatefulWidget {
  const _PenilaianSheet({required this.sesi, required this.bintangAwal});

  final Sesi sesi;
  final int bintangAwal;

  @override
  State<_PenilaianSheet> createState() => _PenilaianSheetState();
}

class _PenilaianSheetState extends State<_PenilaianSheet> {
  final _komentar = TextEditingController();

  /// 0 = belum memilih bintang (Kirim menampilkan galat, V1).
  int _bintang = 0;

  /// 9-C5 (V1): true setelah "Kirim" ditekan tanpa bintang.
  bool _sudahKirim = false;

  /// Bintang yang baru diketuk; membesar sesaat lalu kembali (null = tidak ada).
  int? _denyut;

  /// 9-C7: penilaian sudah terkirim; sheet ditutup setelah bintang terpilih
  /// memantul sekali. Mencegah Kirim ditekan dua kali.
  bool _terkirim = false;

  /// true sesaat setelah terkirim: semua bintang terpilih membesar.
  bool _memantul = false;

  /// 8-C3: bintang membesar sekilas lalu kembali dengan kurva pegas.
  static const _skalaDenyut = 1.25;

  static const _jumlahBintang = 5;
  static const _maksKomentar = 200;
  static const _ukuranBintang = 40.0;

  @override
  void initState() {
    super.initState();
    final awal = widget.bintangAwal;
    _bintang = awal < 0 || awal > _jumlahBintang ? 0 : awal;
  }

  @override
  void dispose() {
    _komentar.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (_terkirim) return;
    if (_bintang == 0) {
      setState(() => _sudahKirim = true);
      gulirKeGalatPertama(context);
      return;
    }
    context.read<SirkelProvider>().beriPenilaian(
      sesi: widget.sesi,
      bintang: _bintang,
      komentar: _komentar.text,
    );
    // 9-C2: penilaian terkirim = momen puncak kecil → getar sekali.
    AppHaptik.berhasil();
    final pulau = PulauAksi.dari(context);
    final navigator = Navigator.of(context);
    _terkirim = true;
    // 9-C7: bintang terpilih memantul sekali sebelum sheet turun (dilewati
    // bila gerak dikurangi). Dasar: peak–end rule.
    final jeda = AppMotion.durasi(context, AppMotion.pendek);
    if (jeda > Duration.zero) {
      setState(() => _memantul = true);
      await Future<void>.delayed(jeda);
      if (mounted) setState(() => _memantul = false);
      await Future<void>.delayed(jeda);
    }
    // Sheet bisa saja sudah ditutup pengguna selama jeda.
    if (mounted) navigator.pop(true);
    pulau.tampilkan(SirkelSayaStrings.terimaKasihPenilaian);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final sirkel = context.watch<SirkelProvider>().cari(widget.sesi.sirkelId);

    return SheetFormBody(
      builder: (context, padat) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(SirkelSayaStrings.beriNilaiJudul, style: text.titleLarge),
          if (sirkel != null)
            Text(
              '${sirkel.mataKuliah} · ${sirkel.mentor.nama}',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          // Saat sempit (landscape + keyboard) jarak dirapatkan.
          SizedBox(height: padat ? AppSizes.xs : AppSizes.m),
          // Bintang 1–5: semua bintang sampai yang diketuk ikut terisi.
          // Umpan balik: jumlah bintang terisi dianimasikan dari nilai lama ke
          // nilai baru, sehingga bintang terisi (atau kosong) berurutan.
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: _bintang.toDouble()),
            // 8-C4: durasi dari AppMotion (±70 ms per bintang untuk 5 bintang).
            duration: AppMotion.durasi(context, AppMotion.panjang),
            builder: (context, terisi, _) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= _jumlahBintang; i++)
                  // 9-C9: setiap bintang membal saat gilirannya terisi.
                  PegasTerpilih(
                    terpilih: i <= terisi.round(),
                    ukuran: UkuranKetuk.ikon,
                    child: IconButton(
                      iconSize: _ukuranBintang,
                      tooltip: SirkelSayaStrings.labelBintang(i),
                      onPressed: () {
                        // 9-C2: pilihan kecil → getar ringan.
                        AppHaptik.ringan();
                        setState(() {
                          _bintang = i;
                          _denyut = i;
                        });
                      },
                      // Umpan balik: bintang yang diketuk membesar sesaat
                      // (kurva pegas, 8-C3).
                      icon: AnimatedScale(
                        scale: _denyut == i || (_memantul && i <= _bintang)
                            ? _skalaDenyut
                            : 1,
                        duration: AppMotion.durasi(context, AppMotion.panjang),
                        curve: AppMotion.kurvaPegas,
                        onEnd: () {
                          if (_denyut == i && mounted) {
                            setState(() => _denyut = null);
                          }
                        },
                        child: Icon(
                          i <= terisi.round()
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: i <= terisi.round()
                              ? scheme.tertiary
                              : scheme.outline,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // 8-C3: label nilai di bawah bintang; slot tetap ada agar tinggi
          // sheet tidak melompat saat bintang pertama dipilih. 9-C2 (U3):
          // label berisi makna ("Membantu"), bukan "4 bintang".
          AnimatedSwitcher(
            duration: AppMotion.durasi(context, AppMotion.pendek),
            // 9-C5 (V1): slot yang sama menampilkan galat bila Kirim ditekan
            // sebelum memilih bintang.
            child: _bintang == 0 && _sudahKirim
                ? const TeksGalat(
                    SirkelSayaStrings.bintangWajib,
                    key: ValueKey('galat-bintang'),
                    rata: TextAlign.center,
                  )
                : Text(
                    _bintang == 0
                        ? ''
                        : SirkelSayaStrings.maknaBintang(_bintang),
                    key: ValueKey(_bintang),
                    textAlign: TextAlign.center,
                    style: text.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          const SizedBox(height: AppSizes.m),
          // 6-C6: kolom isian seragam (AppTextField: ikon awalan, label,
          // penghitung karakter).
          AppTextField(
            label: SirkelSayaStrings.komentarOpsional,
            icon: Icons.chat_bubble_outline,
            controller: _komentar,
            maxLength: _maksKomentar,
            minLines: 2,
            maxLines: 4,
          ),
          const SizedBox(height: AppSizes.m),
          KetukMengecil(
            child: FilledButton(
              onPressed: _kirim,
              child: const Text(SirkelSayaStrings.kirim),
            ),
          ),
        ],
      ),
    );
  }
}
