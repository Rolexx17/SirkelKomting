import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/models/sirkel.dart';
import '../../data/util/waktu_data.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/sheet_form.dart';
import '../../shared/widgets/ukuran_halus.dart';
import '../sirkel/sirkel_strings.dart';
import 'jelajah_strings.dart';

/// Salinan [daftar] mata kuliah yang diurutkan abjad (tanpa membedakan huruf besar/kecil).
/// Daftar aslinya tidak diubah karena urutannya dipakai untuk memilih sampul.
List<String> urutAbjad(Iterable<String> daftar) =>
    [...daftar]..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

/// Pilihan urutan hasil Jelajah. [relevan] = urutan bawaan sumber (sirkel
/// mendatang, sesi terdekat di atas); waktu "Hari ini"/"Minggu ini" juga
/// mengurutkan dari sesi terdekat.
enum UrutanSirkel { relevan, terdekat, kursiTerbanyak, ratingMentor }

/// 9-J5: pilihan waktu cepat (chip "Waktu" dan sheet Filter). Tanggal tertentu
/// disimpan di [FilterSirkel.tanggal]; keduanya saling meniadakan.
enum WaktuCepat { hariIni, mingguIni }

/// Pilihan filter sirkel. Kosong/null berarti "tidak menyaring" untuk bagian itu.
class FilterSirkel {
  const FilterSirkel({
    this.mataKuliah = const {},
    this.mode,
    this.waktu,
    this.tanggal,
    this.jamDari = jamMinimum,
    this.jamSampai = jamMaksimum,
    this.hanyaAdaKursi = false,
    this.urutan = UrutanSirkel.relevan,
    this.hanyaKrs = false,
    this.krs = const <String>{},
  }) : assert(
         waktu == null || tanggal == null,
         'waktu cepat dan tanggal saling meniadakan',
       );

  /// Batas RangeSlider "Jam mulai": 07.00–21.00.
  static const jamMinimum = 7;
  static const jamMaksimum = 21;

  final Set<String> mataKuliah;
  final ModeBelajar? mode;

  /// 9-J5: "Hari ini" atau "Minggu ini"; null bila kapan saja atau [tanggal]
  /// dipilih. Satu sumber waktu: tidak pernah terisi bersama [tanggal].
  final WaktuCepat? waktu;

  /// Tanggal sesi yang dicari (jam diabaikan); null = kapan saja.
  final DateTime? tanggal;

  /// Rentang jam mulai sesi (jam bulat, inklusif), misalnya 18–21.
  final int jamDari;
  final int jamSampai;
  final bool hanyaAdaKursi;

  /// Urutan hasil; bukan penyaring, jadi tidak dihitung di [aktif].
  final UrutanSirkel urutan;

  /// 9-J3: chip "KRS saya" aktif — hanya sirkel mata kuliah di [krs].
  /// Boleh aktif bersama filter mata kuliah: hasilnya IRISAN keduanya (mata
  /// kuliah tunggal lebih spesifik, jadi tidak saling menggantikan seperti
  /// di Ruang materi yang hanya punya satu filter).
  final bool hanyaKrs;

  /// Mata kuliah KRS pengguna saat chip diaktifkan (dibaca dari akademik
  /// pengguna yang sedang masuk); dipakai hanya bila [hanyaKrs].
  final Set<String> krs;

  bool get rentangJamAktif => jamDari > jamMinimum || jamSampai < jamMaksimum;

  /// 9-J5: true bila disaring menurut waktu (Hari ini, Minggu ini, atau tanggal).
  bool get waktuAktif => waktu != null || tanggal != null;

  bool get aktif =>
      mataKuliah.isNotEmpty ||
      mode != null ||
      waktuAktif ||
      rentangJamAktif ||
      hanyaAdaKursi ||
      hanyaKrs;

  /// 8-J2: jumlah filter aktif untuk Badge tombol filter Jelajah (getter
  /// turunan, hanya-baca): setiap mata kuliah terpilih dihitung satu, lalu
  /// mode, waktu (9-J5: Hari ini, Minggu ini, atau tanggal), rentang jam, dan
  /// "hanya yang masih ada kursi" masing-masing satu. Urutan tidak dihitung karena bukan penyaring.
  int get jumlahAktif =>
      mataKuliah.length +
      (mode != null ? 1 : 0) +
      (waktuAktif ? 1 : 0) +
      (rentangJamAktif ? 1 : 0) +
      (hanyaAdaKursi ? 1 : 0) +
      (hanyaKrs ? 1 : 0);

  /// Salinan dengan mode baru (null = semua mode). Dipakai chip Mode di Jelajah.
  FilterSirkel denganMode(ModeBelajar? modeBaru) => FilterSirkel(
    mataKuliah: mataKuliah,
    mode: modeBaru,
    waktu: waktu,
    tanggal: tanggal,
    jamDari: jamDari,
    jamSampai: jamSampai,
    hanyaAdaKursi: hanyaAdaKursi,
    urutan: urutan,
    hanyaKrs: hanyaKrs,
    krs: krs,
  );

  /// 9-J5: salinan dengan waktu cepat baru (null = kapan saja); tanggal dari
  /// sheet selalu dikosongkan karena waktu hanya punya satu nilai.
  FilterSirkel denganWaktu(WaktuCepat? waktuBaru) => FilterSirkel(
    mataKuliah: mataKuliah,
    mode: mode,
    waktu: waktuBaru,
    jamDari: jamDari,
    jamSampai: jamSampai,
    hanyaAdaKursi: hanyaAdaKursi,
    urutan: urutan,
    hanyaKrs: hanyaKrs,
    krs: krs,
  );

  /// 9-J5: salinan dengan urutan baru. Dipakai menu urutan di Jelajah.
  FilterSirkel denganUrutan(UrutanSirkel urutanBaru) => FilterSirkel(
    mataKuliah: mataKuliah,
    mode: mode,
    waktu: waktu,
    tanggal: tanggal,
    jamDari: jamDari,
    jamSampai: jamSampai,
    hanyaAdaKursi: hanyaAdaKursi,
    urutan: urutanBaru,
    hanyaKrs: hanyaKrs,
    krs: krs,
  );

  /// 9-J3: salinan dengan chip "KRS saya" [aktif] untuk mata kuliah [krsBaru].
  FilterSirkel denganKrs(bool aktif, Set<String> krsBaru) => FilterSirkel(
    mataKuliah: mataKuliah,
    mode: mode,
    waktu: waktu,
    tanggal: tanggal,
    jamDari: jamDari,
    jamSampai: jamSampai,
    hanyaAdaKursi: hanyaAdaKursi,
    urutan: urutan,
    hanyaKrs: aktif,
    krs: aktif ? krsBaru : const <String>{},
  );

  /// Salinan dengan mata kuliah baru (kosong = semua). Dipakai InputChip mata
  /// kuliah di Jelajah (7-J2).
  FilterSirkel denganMataKuliah(Set<String> mataKuliahBaru) => FilterSirkel(
    mataKuliah: mataKuliahBaru,
    mode: mode,
    waktu: waktu,
    tanggal: tanggal,
    jamDari: jamDari,
    jamSampai: jamSampai,
    hanyaAdaKursi: hanyaAdaKursi,
    urutan: urutan,
    hanyaKrs: hanyaKrs,
    krs: krs,
  );

  /// true bila [s] lolos semua syarat filter. Syarat yang kosong dilewati.
  /// [hariIni] = tanggal acuan "Hari ini"/"Minggu ini" (null = sekarang; diisi
  /// tanggal tetap saat pengujian).
  bool cocok(Sirkel s, {DateTime? hariIni}) {
    if (mataKuliah.isNotEmpty && !mataKuliah.contains(s.mataKuliah)) {
      return false;
    }
    if (hanyaKrs && !krs.contains(s.mataKuliah)) return false;
    if (mode != null && s.mode != mode) return false;
    if (!_cocokWaktu(s, hariIni ?? DateTime.now())) return false;
    final tgl = tanggal;
    if (tgl != null && !tanggalSama(s.waktuMulai, tgl)) return false;
    // Jam mulai dalam menit sejak tengah malam, dibandingkan dengan batas jam.
    final menit = s.waktuMulai.hour * 60 + s.waktuMulai.minute;
    if (menit < jamDari * 60 || menit > jamSampai * 60) return false;
    if (hanyaAdaKursi && s.penuh) return false;
    return true;
  }

  bool _cocokWaktu(Sirkel s, DateTime acuan) => switch (waktu) {
    null => true,
    WaktuCepat.hariIni => tanggalSama(s.waktuMulai, acuan),
    // Dari hari ini pukul 00.00 sampai sebelum Senin depan pukul 00.00.
    WaktuCepat.mingguIni =>
      !s.waktuMulai.isBefore(DateTime(acuan.year, acuan.month, acuan.day)) &&
          s.waktuMulai.isBefore(
            DateTime(
              acuan.year,
              acuan.month,
              acuan.day + DateTime.daysPerWeek + 1 - acuan.weekday,
            ),
          ),
  };
}

/// Membuka bottom sheet Filter. Mengembalikan filter baru bila "Tampilkan" ditekan,
/// atau null bila sheet ditutup (geser ke bawah / ketuk di luar) sehingga filter tidak berubah.
Future<FilterSirkel?> showFilterSheet(
  BuildContext context, {
  required FilterSirkel awal,
  required List<Sirkel> sumber,
  DateTime? hariIni,
}) {
  // 9-J7: isi mengatur gulirnya sendiri (tombol Tampilkan tetap di bawah).
  return showSheetIsi<FilterSirkel>(
    context,
    builder: (_) => _FilterSheet(awal: awal, sumber: sumber, hariIni: hariIni),
  );
}

/// Banyak chip mata kuliah di sheet Filter sebelum "+N lainnya" diketuk.
const maksChipMataKuliah = 8;

/// Key Badge jumlah filter aktif di judul sheet Filter (8-J3, dipakai test).
const kunciBadgeFilterSheet = ValueKey('badge-filter-sheet');

enum _PilihanMode { semua, online, offline }

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.awal,
    required this.sumber,
    required this.hariIni,
  });

  final FilterSirkel awal;

  /// Sirkel yang disaring (sudah sesuai kata kunci, belum tersaring filter).
  final List<Sirkel> sumber;

  /// Tanggal acuan "Hari ini"/"Minggu ini" (null = sekarang).
  final DateTime? hariIni;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late Set<String> _mataKuliah;

  /// true setelah "+N lainnya" diketuk: semua chip mata kuliah tampil.
  bool _semuaMataKuliah = false;
  late _PilihanMode _mode;

  /// 9-J5: waktu cepat dan tanggal saling meniadakan (lihat [_aturWaktu]).
  WaktuCepat? _waktu;
  DateTime? _tanggal;
  late RangeValues _jam;
  late bool _hanyaAdaKursi;

  /// 9.3b: chip "KRS saya" (diatur di baris chip Jelajah) ikut disimpan di
  /// sheet agar "Atur ulang" bisa mematikannya; badge lalu kembali 0.
  late bool _hanyaKrs;
  late UrutanSirkel _urutan;

  @override
  void initState() {
    super.initState();
    // Salin pilihan awal agar perubahan di sheet tidak langsung mengubah Jelajah.
    _mataKuliah = {...widget.awal.mataKuliah};
    _waktu = widget.awal.waktu;
    _tanggal = widget.awal.tanggal;
    _jam = RangeValues(
      widget.awal.jamDari.toDouble(),
      widget.awal.jamSampai.toDouble(),
    );
    _hanyaAdaKursi = widget.awal.hanyaAdaKursi;
    _hanyaKrs = widget.awal.hanyaKrs;
    _urutan = widget.awal.urutan;
    _mode = switch (widget.awal.mode) {
      ModeBelajar.online => _PilihanMode.online,
      ModeBelajar.offline => _PilihanMode.offline,
      null => _PilihanMode.semua,
    };
  }

  FilterSirkel get _filter => FilterSirkel(
    mataKuliah: _mataKuliah,
    mode: switch (_mode) {
      _PilihanMode.online => ModeBelajar.online,
      _PilihanMode.offline => ModeBelajar.offline,
      _PilihanMode.semua => null,
    },
    waktu: _waktu,
    tanggal: _tanggal,
    jamDari: _jam.start.round(),
    jamSampai: _jam.end.round(),
    hanyaAdaKursi: _hanyaAdaKursi,
    urutan: _urutan,
    // 9-J3/9.3b: chip "KRS saya" diatur di baris chip Jelajah; sheet hanya
    // bisa mematikannya lewat "Atur ulang". Daftar KRS tetap dibawa.
    hanyaKrs: _hanyaKrs,
    krs: widget.awal.krs,
  );

  static const _rentangPenuh = RangeValues(
    FilterSirkel.jamMinimum * 1.0,
    FilterSirkel.jamMaksimum * 1.0,
  );

  /// Batas tanggal yang bisa dipilih: hari ini s.d. 60 hari ke depan.
  static const _rentangHari = 60;

  void _reset() {
    setState(() {
      _mataKuliah = {};
      _mode = _PilihanMode.semua;
      _waktu = null;
      _tanggal = null;
      _jam = _rentangPenuh;
      _hanyaAdaKursi = false;
      _urutan = UrutanSirkel.relevan;
      _hanyaKrs = false;
    });
  }

  void _ubahSet(Set<String> set, String nilai, bool pilih) {
    setState(() {
      if (pilih) {
        set.add(nilai);
      } else {
        set.remove(nilai);
      }
    });
  }

  /// 9-J5: memilih waktu cepat mengosongkan tanggal, dan sebaliknya; keduanya
  /// null = "Kapan saja".
  void _aturWaktu({WaktuCepat? waktu, DateTime? tanggal}) => setState(() {
    _waktu = waktu;
    _tanggal = tanggal;
  });

  // P13: DatePicker. Tanggal terpilih tampil sebagai InputChip yang bisa dihapus.
  Future<void> _pilihTanggal() async {
    final s = DateTime.now();
    final hariIni = DateTime(s.year, s.month, s.day);
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? hariIni,
      firstDate: hariIni,
      lastDate: hariIni.add(const Duration(days: _rentangHari)),
      helpText: JelajahStrings.pilihTanggal,
    );
    if (hasil != null && mounted) _aturWaktu(tanggal: hasil);
  }

  /// Chip mata kuliah (hanya yang punya sirkel di hasil saat ini, plus yang
  /// sudah dipilih), urut abjad. Ringkas seperti profil mentor: 8 chip pertama
  /// + "+N lainnya"; mata kuliah terpilih di luar 8 pertama tetap ikut tampil.
  /// Umpan balik: tinggi bagian ini berubah halus saat dibuka/diringkas.
  Widget _chipMataKuliah() {
    const maks = maksChipMataKuliah;
    final semua = urutAbjad({
      for (final s in widget.sumber) s.mataKuliah,
      ..._mataKuliah,
    });
    final bisaDiringkas = semua.length > maks;
    final tampil = !bisaDiringkas || _semuaMataKuliah
        ? semua
        : [
            ...semua.take(maks),
            // Tetap urut abjad: yang terpilih di luar 8 pertama menyusul.
            ...semua.skip(maks).where(_mataKuliah.contains),
          ];
    final sisa = semua.length - tampil.length;

    return UkuranHalus(
      alignment: Alignment.topLeft,
      child: Wrap(
        spacing: AppSizes.s,
        runSpacing: AppSizes.s,
        children: [
          for (final mk in tampil)
            KetukMengecil(
              child: FilterChip(
                label: Text(mk),
                selected: _mataKuliah.contains(mk),
                onSelected: (v) => _ubahSet(_mataKuliah, mk, v),
              ),
            ),
          if (sisa > 0)
            KetukMengecil(
              child: ActionChip(
                label: Text(SirkelStrings.chipLainnya(sisa)),
                onPressed: () => setState(() => _semuaMataKuliah = true),
              ),
            )
          else if (bisaDiringkas)
            KetukMengecil(
              child: ActionChip(
                label: const Text(JelajahStrings.lebihSedikit),
                onPressed: () => setState(() => _semuaMataKuliah = false),
              ),
            ),
        ],
      ),
    );
  }

  /// Jam bulat RangeSlider → "07.00" (format jam bersama di waktu_data.dart).
  static String _labelJam(double jam) => formatJamMenitDari(jam.round(), 0);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // 8-J3: judul bagian titleMedium ExtraBold.
    final labelStyle = text.titleMedium?.copyWith(fontWeight: FontWeight.w800);
    final jumlahAktif = _filter.jumlahAktif;

    // N dihitung ulang setiap setState, jadi angka di tombol selalu terbaru.
    final filter = _filter;
    final jumlah = widget.sumber
        .where((s) => filter.cocok(s, hariIni: widget.hariIni))
        .length;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Flexible + scroll: isi sheet tetap bisa digulir di landscape,
          // sedangkan tombol di bawah selalu terlihat.
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.tepiPermukaan,
                0,
                AppSizes.tepiPermukaan,
                AppSizes.m,
              ),
              child: bertahapkan(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 8-J3: jumlah filter aktif di samping judul, dihitung
                    // dengan getter yang sama dengan Badge tombol filter
                    // Jelajah (FilterSirkel.jumlahAktif), jadi angkanya selalu
                    // konsisten.
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            JelajahStrings.filterJudul,
                            style: text.titleLarge,
                          ),
                        ),
                        const SizedBox(width: AppSizes.s),
                        Badge.count(
                          key: kunciBadgeFilterSheet,
                          count: jumlahAktif,
                          isLabelVisible: jumlahAktif > 0,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.l),
                    Text(JelajahStrings.urutkan, style: labelStyle),
                    const SizedBox(height: AppSizes.s),
                    // ChoiceChip: hanya satu urutan yang bisa dipilih.
                    Wrap(
                      spacing: AppSizes.s,
                      runSpacing: AppSizes.s,
                      children: [
                        for (final u in UrutanSirkel.values)
                          KetukMengecil(
                            child: ChoiceChip(
                              label: Text(JelajahStrings.labelUrutan(u)),
                              selected: _urutan == u,
                              onSelected: (_) => setState(() => _urutan = u),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.l),
                    Text(JelajahStrings.mataKuliah, style: labelStyle),
                    const SizedBox(height: AppSizes.s),
                    _chipMataKuliah(),
                    const SizedBox(height: AppSizes.l),
                    Text(JelajahStrings.modeBelajar, style: labelStyle),
                    const SizedBox(height: AppSizes.s),
                    KetukMengecil(
                      child: SegmentedButton<_PilihanMode>(
                        expandedInsets: EdgeInsets.zero,
                        // Labelnya di tengah; jarak kecil ini hanya batas
                        // terdekatnya, agar "Offline" bercentang muat di HP.
                        style: SegmentedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.xs,
                          ),
                        ),
                        segments: const [
                          ButtonSegment(
                            value: _PilihanMode.semua,
                            label: Text(JelajahStrings.modeSemua),
                          ),
                          ButtonSegment(
                            value: _PilihanMode.online,
                            label: Text(SirkelStrings.online),
                          ),
                          ButtonSegment(
                            value: _PilihanMode.offline,
                            label: Text(SirkelStrings.offline),
                          ),
                        ],
                        selected: {_mode},
                        onSelectionChanged: (pilihan) =>
                            setState(() => _mode = pilihan.first),
                      ),
                    ),
                    const SizedBox(height: AppSizes.l),
                    Text(JelajahStrings.tanggal, style: labelStyle),
                    const SizedBox(height: AppSizes.s),
                    Wrap(
                      spacing: AppSizes.s,
                      runSpacing: AppSizes.s,
                      children: [
                        KetukMengecil(
                          child: ChoiceChip(
                            label: const Text(JelajahStrings.kapanSaja),
                            selected: _waktu == null && _tanggal == null,
                            onSelected: (_) => _aturWaktu(),
                          ),
                        ),
                        // 9-J5: sama dengan pilihan chip Waktu di Jelajah.
                        KetukMengecil(
                          child: ChoiceChip(
                            label: const Text(JelajahStrings.waktuHariIni),
                            selected: _waktu == WaktuCepat.hariIni,
                            onSelected: (_) =>
                                _aturWaktu(waktu: WaktuCepat.hariIni),
                          ),
                        ),
                        KetukMengecil(
                          child: ChoiceChip(
                            label: const Text(JelajahStrings.waktuMingguIni),
                            selected: _waktu == WaktuCepat.mingguIni,
                            onSelected: (_) =>
                                _aturWaktu(waktu: WaktuCepat.mingguIni),
                          ),
                        ),
                        // Sebelum memilih: chip "Pilih tanggal". Sesudahnya: InputChip
                        // bertanggal (ketuk untuk mengganti, × untuk menghapus).
                        if (_tanggal case final tanggal?)
                          KetukMengecil(
                            child: InputChip(
                              avatar: Icon(
                                Icons.event,
                                color: scheme.onPrimary,
                              ),
                              label: Text(formatTanggalSingkat(tanggal)),
                              deleteIconColor: scheme.onPrimary,
                              selected: true,
                              showCheckmark: false,
                              onPressed: _pilihTanggal,
                              onDeleted: _aturWaktu,
                              deleteButtonTooltipMessage:
                                  JelajahStrings.hapusTanggal,
                            ),
                          )
                        else
                          KetukMengecil(
                            child: ChoiceChip(
                              avatar: const Icon(Icons.event),
                              label: const Text(JelajahStrings.pilihTanggal),
                              selected: false,
                              onSelected: (_) => _pilihTanggal(),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.l),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            JelajahStrings.jamMulai,
                            style: labelStyle,
                          ),
                        ),
                        Text(
                          JelajahStrings.rentangJam(
                            _labelJam(_jam.start),
                            _labelJam(_jam.end),
                          ),
                          style: text.labelLarge,
                        ),
                      ],
                    ),
                    // P11: RangeSlider jam mulai 07.00–21.00 per jam, dengan label nilai.
                    RangeSlider(
                      values: _jam,
                      min: FilterSirkel.jamMinimum.toDouble(),
                      max: FilterSirkel.jamMaksimum.toDouble(),
                      divisions:
                          FilterSirkel.jamMaksimum - FilterSirkel.jamMinimum,
                      labels: RangeLabels(
                        _labelJam(_jam.start),
                        _labelJam(_jam.end),
                      ),
                      onChanged: (nilai) => setState(() => _jam = nilai),
                    ),
                    const SizedBox(height: AppSizes.s),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                JelajahStrings.hanyaAdaKursi,
                                style: text.bodyLarge,
                              ),
                              Text(
                                JelajahStrings.hanyaAdaKursiSub,
                                style: text.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSizes.m),
                        KetukMengecil(
                          child: Switch(
                            value: _hanyaAdaKursi,
                            onChanged: (v) =>
                                setState(() => _hanyaAdaKursi = v),
                          ),
                        ),
                      ],
                    ),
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
            child: Row(
              children: [
                // 8-J3: Atur ulang = TextButton (aksi tambahan), Tampilkan =
                // FilledButton pil (aksi utama).
                KetukMengecil(
                  child: TextButton(
                    onPressed: _reset,
                    child: const Text(JelajahStrings.reset),
                  ),
                ),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: KetukMengecil(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.m,
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(_filter),
                      // Umpan balik: angka hasil berganti (geser naik + fade)
                      // setiap pilihan filter diubah.
                      child: AnimatedSwitcher(
                        duration: AppMotion.durasi(context, AppMotion.pendek),
                        transitionBuilder: (child, animasi) => FadeTransition(
                          opacity: animasi,
                          child: SlideTransition(
                            position: Tween(
                              begin: const Offset(0, 0.4),
                              end: Offset.zero,
                            ).animate(animasi),
                            child: child,
                          ),
                        ),
                        child: Text(
                          JelajahStrings.tampilkan(jumlah),
                          key: ValueKey(jumlah),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
