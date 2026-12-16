import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/responsive.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/dummy/kurikulum_data.dart';
import '../../data/models/sirkel.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/sirkel_card.dart';
import '../../state/auth_provider.dart';
import '../../state/sirkel_provider.dart';
import 'buat_sirkel_strings.dart';
import 'sampul_picker_sheet.dart';

/// Formulir mentor untuk menerbitkan sirkel baru.
class BuatSirkelScreen extends StatefulWidget {
  const BuatSirkelScreen({super.key});

  @override
  State<BuatSirkelScreen> createState() => _BuatSirkelScreenState();
}

class _BuatSirkelScreenState extends State<BuatSirkelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judul = TextEditingController();
  final _deskripsi = TextEditingController();
  final _jam = TextEditingController();

  String? _sampul;
  String? _mataKuliah;
  ModeBelajar _mode = ModeBelajar.online;

  /// Platform (online) atau ruang kampus (offline); dikosongkan saat mode berganti.
  String? _lokasi;

  /// Kode hari terpilih, misalnya {'Rab'}.
  final Set<String> _hari = {};
  int _kuota = 6;

  /// true setelah "Terbitkan sirkel" pernah ditekan (untuk menyegarkan pesan validasi).
  bool _sudahKirim = false;

  static const _jamBawaan = TimeOfDay(hour: 16, minute: 0);

  static const _deskripsiMin = 20;
  static const _deskripsiMaks = 200;
  static const _barisDeskripsiMin = 3;
  static const _barisDeskripsiMaks = 5;

  static const _kuotaMin = 2;
  static const _kuotaMaks = 12;
  static const _lebarKuota = 136.0;

  /// Arah perubahan kuota terakhir: 1 = tambah (angka masuk dari bawah), −1 = kurang.
  int _arahKuota = 1;

  // Validasi jam "HH.MM": jam 00–23, titik, menit 00–59.
  static final _polaJam = RegExp(r'^([01]\d|2[0-3])\.[0-5]\d$');

  @override
  void initState() {
    super.initState();
    // Pratinjau ikut berubah seketika saat judul diketik.
    _judul.addListener(_segarkanPratinjau);
  }

  void _segarkanPratinjau() => setState(() {});

  @override
  void dispose() {
    _judul.removeListener(_segarkanPratinjau);
    _judul.dispose();
    _deskripsi.dispose();
    _jam.dispose();
    super.dispose();
  }

  Future<void> _pilihSampul() async {
    final hasil = await showSampulPickerSheet(context, terpilih: _sampul);
    // Cek mounted: layar bisa saja sudah ditutup saat sheet selesai.
    if (hasil != null && mounted) setState(() => _sampul = hasil);
  }

  /// Membuka time picker Material 3 (format 24 jam) dan menulis hasilnya sebagai "HH.MM".
  Future<void> _pilihJam() async {
    final awal = _jamDariTeks(_jam.text) ?? _jamBawaan;
    final hasil = await showTimePicker(
      context: context,
      initialTime: awal,
      helpText: BuatSirkelStrings.pilihJam,
      // Paksa tampilan 24 jam walaupun pengaturan perangkat memakai AM/PM.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (hasil == null || !mounted) return;

    final jj = hasil.hour.toString().padLeft(2, '0');
    final mm = hasil.minute.toString().padLeft(2, '0');
    setState(() => _jam.text = '$jj.$mm');
    // Bila tombol Terbitkan sudah pernah ditekan, segarkan pesan validasi.
    if (_sudahKirim) _formKey.currentState?.validate();
  }

  /// Teks "HH.MM" di kolom Jam menjadi TimeOfDay; null bila kosong atau formatnya salah.
  TimeOfDay? _jamDariTeks(String teks) {
    if (!_polaJam.hasMatch(teks.trim())) return null;
    final bagian = teks.trim().split('.');
    return TimeOfDay(hour: int.parse(bagian[0]), minute: int.parse(bagian[1]));
  }

  /// Sampul bawaan mata kuliah, dari rumpunnya di kurikulum.
  String _sampulBawaan(String mataKuliah) => KurikulumData.sampul(mataKuliah);

  /// Tanggal & jam sesi: hari terpilih terdekat (mulai hari ini) pada jam di
  /// kolom Jam. Sementara sampai pemilih tanggal di Prompt 6.3; satu sirkel =
  /// satu sesi, jadi bila beberapa hari dipilih dipakai yang paling dekat.
  /// null bila hari atau jam belum valid.
  DateTime? _waktuMulai() {
    final jam = _jamDariTeks(_jam.text);
    if (_hari.isEmpty || jam == null) return null;
    final sekarang = DateTime.now();
    for (var i = 0; i <= DateTime.daysPerWeek; i++) {
      final calon = DateTime(
        sekarang.year,
        sekarang.month,
        sekarang.day + i,
        jam.hour,
        jam.minute,
      );
      final indeks = calon.weekday - 1;
      if (indeks < BuatSirkelStrings.kodeHari.length &&
          _hari.contains(BuatSirkelStrings.kodeHari[indeks]) &&
          calon.isAfter(sekarang)) {
        return calon;
      }
    }
    return null;
  }

  /// Sirkel sementara dari isian form, untuk pratinjau kartu. Bagian yang belum
  /// diisi memakai teks penanda.
  Sirkel _sirkelPratinjau() {
    final judul = _judul.text.trim();
    final pengguna =
        Provider.of<AuthProvider>(context, listen: false).pengguna ??
        DummyData.penggunaAktif;
    return Sirkel(
      id: kunciPratinjau,
      mataKuliah: _mataKuliah ?? BuatSirkelStrings.mataKuliah,
      judul: judul.isEmpty ? BuatSirkelStrings.judulPratinjau : judul,
      deskripsi: _deskripsi.text.trim(),
      // Sebelum sampul & mata kuliah dipilih: sampul netral (cover kosong),
      // bukan sampul Kalkulus, agar tidak terkesan sudah memilih.
      cover:
          _sampul ?? (_mataKuliah == null ? '' : _sampulBawaan(_mataKuliah!)),
      waktuMulai: _waktuMulai() ?? DateTime.now(),
      lokasi: _lokasi ?? '',
      level: DummyData.levelBawaan,
      mentor: pengguna,
      anggota: const [],
      mode: _mode,
      kuota: _kuota,
    );
  }

  /// Id sirkel pratinjau (bukan sirkel sungguhan, tidak pernah disimpan).
  static const kunciPratinjau = 'pratinjau';

  /// Teks jadwal di pratinjau sebelum hari & jam valid, misalnya "Hari, --.--".
  String? _jadwalPratinjau() => _waktuMulai() != null
      ? null
      : BuatSirkelStrings.jadwalPratinjau(
          _hari.isEmpty ? BuatSirkelStrings.hari : _hariTeks(),
          _jam.text.isEmpty ? BuatSirkelStrings.jamKosong : _jam.text,
        );

  /// Gabungan nama hari terpilih sesuai urutan minggu, misalnya "Senin & Rabu".
  String _hariTeks() {
    final nama = [
      for (var i = 0; i < BuatSirkelStrings.kodeHari.length; i++)
        if (_hari.contains(BuatSirkelStrings.kodeHari[i]))
          BuatSirkelStrings.namaHari[i],
    ];
    if (nama.length == 1) return nama.first;
    return '${nama.sublist(0, nama.length - 1).join(', ')} & ${nama.last}';
  }

  void _terbitkan() {
    _sudahKirim = true;
    // validate() menjalankan semua validator: mata kuliah, judul, deskripsi,
    // lokasi, hari, dan jam.
    if (!_formKey.currentState!.validate()) return;

    final mataKuliah = _mataKuliah!;
    // Bila sampul belum dipilih, pakai sampul bawaan mata kuliah tersebut.
    final sampul = _sampul ?? _sampulBawaan(mataKuliah);

    final waktu = _waktuMulai();
    if (waktu == null) return;

    final id = context.read<SirkelProvider>().tambahSirkel(
      mataKuliah: mataKuliah,
      judul: _judul.text.trim(),
      deskripsi: _deskripsi.text.trim(),
      mode: _mode,
      lokasi: _lokasi!,
      waktuMulai: waktu,
      kuota: _kuota,
      cover: sampul,
    );

    // ScaffoldMessenger diambil sebelum pindah layar karena context ini akan dibuang.
    final messenger = ScaffoldMessenger.of(context);
    // Ganti layar Buat Sirkel dengan Detail sirkel baru, sehingga tombol kembali
    // tidak membuka formulir lagi. Id dikirim sebagai argumen route.
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.detailSirkel,
      arguments: id,
    );
    messenger.showSnackBar(
      const SnackBar(content: Text(BuatSirkelStrings.berhasil)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // P7: ≥ 840 px form di kiri dan pratinjau di kanan; selain itu satu kolom
    // dengan pratinjau di atas form.
    final lebar = context.isExpanded;

    final form = Form(
      key: _formKey,
      child: lebar
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildIsiForm()),
                const SizedBox(width: AppSizes.xl),
                Expanded(child: _buildPratinjau()),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildPratinjau(),
                const SizedBox(height: AppSizes.l),
                _buildIsiForm(),
              ],
            ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text(BuatSirkelStrings.judulHalaman)),
      body: SafeArea(
        top: false,
        // P6/P7: scroll agar form tetap bisa diisi di landscape 800×360.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pagePadding),
          child: Center(
            // P7: satu kolom dibatasi 560 px; dua kolom diberi ruang 2 × 560.
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: lebar
                    ? AppSizes.maxContentWidth * 2
                    : AppSizes.maxContentWidth,
              ),
              child: form,
            ),
          ),
        ),
      ),
    );
  }

  /// Pratinjau kartu langsung: setiap pilihan di form (sampul, mata kuliah,
  /// judul, mode, hari, jam, kuota) langsung terlihat hasilnya di kartu.
  /// Mengetuk kartu membuka pemilih sampul (pengganti kotak "Pilih sampul").
  Widget _buildPratinjau() {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(BuatSirkelStrings.pratinjau, style: text.titleSmall),
            const SizedBox(width: AppSizes.s),
            Expanded(
              child: Text(
                BuatSirkelStrings.gantiSampul,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.s),
        // Sampul cross-fade dan ModeBadge berganti sudah ditangani SirkelCard.
        Tooltip(
          message: BuatSirkelStrings.gantiSampul,
          child: SirkelCard(
            key: const ValueKey(kunciPratinjau),
            sirkel: _sirkelPratinjau(),
            labelJadwal: _jadwalPratinjau(),
            penandaSampul: BuatSirkelStrings.pilihSampul,
            onTap: _pilihSampul,
          ),
        ),
      ],
    );
  }

  Widget _buildIsiForm() {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // DropdownMenu bukan FormField, jadi dibungkus FormField agar ikut divalidasi Form.
        FormField<String>(
          validator: (_) =>
              _mataKuliah == null ? BuatSirkelStrings.mataKuliahWajib : null,
          builder: (field) => DropdownMenu<String>(
            expandedInsets: EdgeInsets.zero,
            requestFocusOnTap: false,
            label: const Text(BuatSirkelStrings.mataKuliah),
            leadingIcon: const Icon(Icons.menu_book),
            helperText: BuatSirkelStrings.mataKuliahBantuan,
            errorText: field.errorText,
            initialSelection: _mataKuliah,
            dropdownMenuEntries: [
              // Hanya mata kuliah yang sudah diverifikasi untuk mentor ini.
              for (final mk in Provider.of<AuthProvider>(
                context,
                listen: false,
              ).mataKuliahTerverifikasi)
                DropdownMenuEntry(value: mk, label: mk),
            ],
            onSelected: (mk) {
              setState(() => _mataKuliah = mk);
              field.didChange(mk);
            },
          ),
        ),
        const SizedBox(height: AppSizes.m),
        AppTextField(
          label: BuatSirkelStrings.judulSirkel,
          icon: Icons.edit,
          controller: _judul,
          validator: (v) => (v == null || v.trim().isEmpty)
              ? BuatSirkelStrings.judulWajib
              : null,
        ),
        const SizedBox(height: AppSizes.m),
        // Deskripsi multiline 3–5 baris; maxLength memunculkan penghitung "0/200".
        TextFormField(
          controller: _deskripsi,
          minLines: _barisDeskripsiMin,
          maxLines: _barisDeskripsiMaks,
          maxLength: _deskripsiMaks,
          keyboardType: TextInputType.multiline,
          decoration: const InputDecoration(
            labelText: BuatSirkelStrings.deskripsi,
            hintText: BuatSirkelStrings.deskripsiPetunjuk,
            alignLabelWithHint: true,
          ),
          // Validasi panjang: wajib, minimal 20 karakter (maksimal dijaga maxLength).
          validator: (v) {
            final isi = v?.trim() ?? '';
            if (isi.isEmpty) return BuatSirkelStrings.deskripsiWajib;
            if (isi.length < _deskripsiMin) {
              return BuatSirkelStrings.deskripsiMinimal(_deskripsiMin);
            }
            return null;
          },
        ),
        const SizedBox(height: AppSizes.m),
        Text(BuatSirkelStrings.modeBelajar, style: text.titleSmall),
        const SizedBox(height: AppSizes.s),
        SegmentedButton<ModeBelajar>(
          expandedInsets: EdgeInsets.zero,
          segments: const [
            ButtonSegment(
              value: ModeBelajar.online,
              label: Text(BuatSirkelStrings.online),
            ),
            ButtonSegment(
              value: ModeBelajar.offline,
              label: Text(BuatSirkelStrings.offline),
            ),
          ],
          selected: {_mode},
          // Daftar lokasi berbeda per mode, jadi pilihan lokasi lama dikosongkan.
          onSelectionChanged: (pilihan) => setState(() {
            _mode = pilihan.first;
            _lokasi = null;
          }),
        ),
        const SizedBox(height: AppSizes.m),
        // Umpan balik: kolom lokasi berganti (platform ↔ ruang kampus) dengan
        // fade, dan tingginya menyesuaikan halus, saat mode diganti.
        AnimatedSize(
          duration: AppMotion.durasi(context, AppMotion.sedang),
          curve: AppMotion.kurva,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: AppMotion.durasi(context, AppMotion.sedang),
            layoutBuilder: (sekarang, sebelumnya) => Stack(
              alignment: Alignment.topCenter,
              children: [...sebelumnya, ?sekarang],
            ),
            child: _buildLokasi(),
          ),
        ),
        const SizedBox(height: AppSizes.l),
        Text(BuatSirkelStrings.hari, style: text.titleSmall),
        const SizedBox(height: AppSizes.s),
        // Hari dibungkus FormField agar aturan "minimal satu hari" ikut validate().
        FormField<Set<String>>(
          validator: (_) => _hari.isEmpty ? BuatSirkelStrings.hariWajib : null,
          builder: (field) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // P6: Wrap memindahkan chip ke baris berikutnya bila tidak muat.
              Wrap(
                spacing: AppSizes.s,
                runSpacing: AppSizes.s,
                children: [
                  for (final kode in BuatSirkelStrings.kodeHari)
                    FilterChip(
                      label: Text(kode),
                      selected: _hari.contains(kode),
                      onSelected: (pilih) {
                        setState(() {
                          if (pilih) {
                            _hari.add(kode);
                          } else {
                            _hari.remove(kode);
                          }
                        });
                        field.didChange(_hari);
                      },
                    ),
                ],
              ),
              if (field.hasError)
                Padding(
                  padding: const EdgeInsets.only(
                    top: AppSizes.xs,
                    left: AppSizes.m,
                  ),
                  child: Text(
                    field.errorText!,
                    style: text.bodySmall?.copyWith(color: scheme.error),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.l),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              // AppTextField (milik Richie) tidak diubah: dibungkus dari luar.
              // AbsorbPointer menahan ketukan agar keyboard tidak muncul, lalu
              // GestureDetector di luarnya membuka time picker.
              child: GestureDetector(
                onTap: _pilihJam,
                child: AbsorbPointer(
                  child: AppTextField(
                    label: BuatSirkelStrings.jam,
                    icon: Icons.schedule,
                    controller: _jam,
                    validator: (v) {
                      final isi = v?.trim() ?? '';
                      if (isi.isEmpty) return BuatSirkelStrings.jamWajib;
                      if (!_polaJam.hasMatch(isi)) {
                        return BuatSirkelStrings.jamFormat;
                      }
                      return null;
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSizes.sm),
            SizedBox(width: _lebarKuota, child: _buildKuota()),
          ],
        ),
        const SizedBox(height: AppSizes.xl),
        FilledButton(
          onPressed: _terbitkan,
          child: const Text(BuatSirkelStrings.terbitkan),
        ),
      ],
    );
  }

  /// Lokasi wajib: online → platform rapat, offline → hanya ruang di area kampus.
  /// Key mengikuti mode agar DropdownMenu dan pesan errornya mulai dari kosong.
  Widget _buildLokasi() {
    final online = _mode == ModeBelajar.online;
    final pilihan = online ? DummyData.platformOnline : DummyData.ruangKampus;

    return FormField<String>(
      key: ValueKey(_mode),
      validator: (_) => _lokasi == null ? BuatSirkelStrings.lokasiWajib : null,
      builder: (field) => DropdownMenu<String>(
        expandedInsets: EdgeInsets.zero,
        requestFocusOnTap: false,
        label: const Text(BuatSirkelStrings.lokasi),
        leadingIcon: Icon(online ? Icons.videocam : Icons.place),
        errorText: field.errorText,
        initialSelection: _lokasi,
        dropdownMenuEntries: [
          for (final l in pilihan) DropdownMenuEntry(value: l, label: l),
        ],
        onSelected: (l) {
          setState(() => _lokasi = l);
          field.didChange(l);
        },
      ),
    );
  }

  /// Stepper kuota (− angka +). Tombol dinonaktifkan (onPressed null) di batas 2 dan 12.
  Widget _buildKuota() {
    return InputDecorator(
      decoration: const InputDecoration(
        labelText: BuatSirkelStrings.kuota,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSizes.xs,
          vertical: AppSizes.s,
        ),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: BuatSirkelStrings.kurangiKuota,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.remove),
            onPressed: _kuota > _kuotaMin
                ? () => setState(() {
                    _arahKuota = -1;
                    _kuota--;
                  })
                : null,
          ),
          Expanded(
            // Umpan balik: angka kuota bergeser vertikal sesuai arah
            // (tambah → masuk dari bawah, kurang → masuk dari atas).
            child: ClipRect(
              child: AnimatedSwitcher(
                duration: AppMotion.durasi(context, AppMotion.pendek),
                transitionBuilder: (child, animasi) {
                  final masuk = child.key == ValueKey(_kuota);
                  final dari = Offset(
                    0,
                    (masuk ? _arahKuota : -_arahKuota) * 0.8,
                  );
                  return SlideTransition(
                    position: Tween(
                      begin: dari,
                      end: Offset.zero,
                    ).animate(animasi),
                    child: FadeTransition(opacity: animasi, child: child),
                  );
                },
                child: Text(
                  '$_kuota',
                  key: ValueKey(_kuota),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: BuatSirkelStrings.tambahKuota,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.add),
            onPressed: _kuota < _kuotaMaks
                ? () => setState(() {
                    _arahKuota = 1;
                    _kuota++;
                  })
                : null,
          ),
        ],
      ),
    );
  }
}
