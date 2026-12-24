import 'dart:async' show unawaited;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_haptik.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import '../../core/theme/rute_zoom.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/suara.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/dummy/kurikulum_data.dart';
import '../../data/models/app_user.dart';
import '../../data/models/sesi.dart';
import '../../data/models/sirkel.dart';
import '../../data/util/waktu_data.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/bar_aksi_bawah.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/judul_besar.dart';
import '../../shared/widgets/kaca_buram.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/kendali_maskot.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/kolom_bergoyang.dart';
import '../../shared/widgets/latar_buram.dart';
import '../../shared/widgets/lingkup_pintasan.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/pegas_terpilih.dart';
import '../../shared/widgets/pulau_aksi.dart';
import '../../shared/widgets/reaksi_maskot.dart';
import '../../shared/widgets/sirkel_card.dart';
import '../../shared/widgets/teks_galat.dart';
import '../../shared/widgets/tombol_proses.dart';
import '../../shared/widgets/ukuran_halus.dart';
import '../../state/auth_provider.dart';
import '../../state/sirkel_provider.dart';
import '../maskot/jalankan_pintasan.dart';
import '../maskot/pintasan_maskot.dart';
import '../profil/pengajuan_mentor_screen.dart';
import 'buat_sirkel_strings.dart';
import 'sampul_picker_sheet.dart';

/// Formulir mentor untuk menerbitkan sirkel baru. 9-E3: juga MODE UBAH bila
/// diberi [sirkelId] (atau argumen route berupa id sirkel): form terisi data
/// sirkel itu, mata kuliah terkunci, dan tombolnya "Simpan perubahan".
class BuatSirkelScreen extends StatefulWidget {
  const BuatSirkelScreen({super.key, this.sirkelId});

  /// Id sirkel yang diubah; null = membuat sirkel baru (kecuali argumen route
  /// berisi id).
  final String? sirkelId;

  @override
  State<BuatSirkelScreen> createState() => _BuatSirkelScreenState();
}

class _BuatSirkelScreenState extends State<BuatSirkelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tombol = GlobalKey<TombolProsesState>();

  /// 9-E9: stepper kuota bergoyang kecil bila tombolnya ditekan di batas.
  final _goyangKuota = GlobalKey<KolomBergoyangState>();

  final _judul = TextEditingController();
  final _deskripsi = TextEditingController();

  /// Teks tampilan kolom Tanggal & Jam mulai (diisi dari picker, tidak diketik).
  final _tanggalTeks = TextEditingController();
  final _jamTeks = TextEditingController();

  String? _sampul;
  String? _mataKuliah;
  ModeBelajar _mode = ModeBelajar.online;

  /// Platform (online) atau ruang kampus (offline); dikosongkan saat mode berganti.
  String? _lokasi;

  /// Tanggal sesi (tanpa jam) dari DatePicker; null = belum dipilih.
  DateTime? _tanggal;

  /// Jam mulai dari TimePicker; null = belum dipilih.
  TimeOfDay? _jam;

  /// Lama sesi; pilihan 60 / 90 / 120 menit lewat SegmentedButton.
  Duration _durasi = Sesi.durasiBawaan;
  int _kuota = 6;

  /// true setelah tombol utama pernah ditekan: pesan validasi disegarkan setiap
  /// isian berubah, jadi galat hilang begitu diperbaiki (9-E5, V1).
  bool _sudahKirim = false;

  /// 9-E7: sirkel sudah terbit dan momen suksesnya sedang tampil; sesi baru itu
  /// tidak dihitung bentrok dengan isian form ini sendiri.
  bool _sudahTerbit = false;

  /// 9-E1: sesi bentrok yang dilaporkan penjaga data saat terbit ditolak.
  /// Ditampilkan di kolom jadwal sampai tanggal, jam, atau durasi diubah.
  Sirkel? _bentrokTerbit;

  static const _jamBawaan = TimeOfDay(hour: 16, minute: 0);

  /// Pilihan durasi sesi (menit).
  static const _pilihanDurasi = [60, 90, 120];

  /// Tanggal paling jauh yang bisa dipilih: 60 hari ke depan.
  static const _rentangHari = 60;

  static const _deskripsiMin = 20;
  static const _deskripsiMaks = 200;
  static const _barisDeskripsiMin = 3;
  static const _barisDeskripsiMaks = 5;

  static const _kuotaMin = 2;
  static const _kuotaMaks = 50;
  static const _lebarKuota = 136.0;

  /// 9-J12: jarak menu dropdown dari kolomnya.
  static const _jarakMenu = Offset(0, AppSizes.xs);

  /// Arah perubahan kuota terakhir: 1 = tambah (angka masuk dari bawah), −1 = kurang.
  int _arahKuota = 1;

  /// 9-E13: true selama slider kuota digeser; angkanya langsung berganti, tidak
  /// bergulir satu per satu.
  bool _menggeserKuota = false;

  /// 9-E3: id sirkel yang diubah (mode ubah); null = buat baru.
  String? _idUbah;

  /// 9-E3: data sirkel saat form mode ubah dibuka (null bila tidak ditemukan).
  Sirkel? _sirkelAwal;

  bool _sudahDisiapkan = false;

  /// 9-E14: letak setiap isian wajib, untuk digulir dari pintasan maskot.
  final _kunciIsian = {for (final i in IsianSirkel.values) i: GlobalKey()};

  /// 9-J14: maskot menyapa paling banyak sekali untuk setiap pembukaan form.
  static int _jumlahPembukaan = 0;
  final _pembukaan = '${++_jumlahPembukaan}';

  bool get _modeUbah => _idUbah != null;

  /// 9-E3: kuota tidak boleh di bawah jumlah anggota saat ini (mode ubah).
  int get _jumlahAnggota => _sirkelAwal?.anggota.length ?? 0;
  int get _kuotaMinimal => math.max(_kuotaMin, _jumlahAnggota);
  int get _kuotaMaksimal => math.max(_kuotaMaks, _sirkelAwal?.kuota ?? 0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sudahDisiapkan) return;
    _sudahDisiapkan = true;
    final argumen = ModalRoute.of(context)?.settings.arguments;
    _idUbah = widget.sirkelId ?? (argumen is String ? argumen : null);
    final id = _idUbah;
    if (id != null) {
      _isiDariSirkel(
        Provider.of<SirkelProvider>(context, listen: false).cari(id),
      );
    }
    // Pratinjau ikut berubah seketika saat judul diketik. Dipasang SETELAH
    // isian awal mode ubah agar pengisian itu tidak memanggil setState.
    _judul.addListener(_segarkanPratinjau);
  }

  /// 9-E3: mengisi form dari sirkel yang diubah (semua kolom, termasuk
  /// sampul, jadwal, durasi, dan kuota).
  void _isiDariSirkel(Sirkel? s) {
    _sirkelAwal = s;
    if (s == null) return;
    final mulai = s.waktuMulai;
    _judul.text = s.judul;
    _deskripsi.text = s.deskripsi;
    _sampul = s.cover;
    _mataKuliah = s.mataKuliah;
    _mode = s.mode;
    _lokasi = s.lokasi;
    _tanggal = DateTime(mulai.year, mulai.month, mulai.day);
    _jam = TimeOfDay(hour: mulai.hour, minute: mulai.minute);
    _tanggalTeks.text = formatTanggalSingkat(mulai);
    _jamTeks.text = _teksJam(_jam!);
    _durasi = s.durasi;
    _kuota = s.kuota;
  }

  void _segarkanPratinjau() => setState(() {});

  @override
  void dispose() {
    _judul.removeListener(_segarkanPratinjau);
    _judul.dispose();
    _deskripsi.dispose();
    _tanggalTeks.dispose();
    _jamTeks.dispose();
    super.dispose();
  }

  Future<void> _pilihSampul() async {
    final hasil = await showSampulPickerSheet(context, terpilih: _sampul);
    // Cek mounted: layar bisa saja sudah ditutup saat sheet selesai.
    if (hasil != null && mounted) setState(() => _sampul = hasil);
  }

  /// Besok pukul 00.00: sesi paling cepat dibuat untuk besok.
  DateTime get _besok {
    final s = DateTime.now();
    return DateTime(s.year, s.month, s.day + 1);
  }

  // P13: DatePicker. Rentang besok s.d. 60 hari ke depan; bahasa mengikuti
  // locale aplikasi (id), jadi nama hari & bulan tampil dalam Bahasa Indonesia.
  Future<void> _pilihTanggal() async {
    final besok = _besok;
    // 9-E3: di mode ubah, tanggal sesi lama (bisa hari ini) tetap boleh
    // dipilih agar initialDate selalu berada di dalam rentang.
    final awal = _sirkelAwal?.waktuMulai;
    final tanggalAwal = awal == null
        ? null
        : DateTime(awal.year, awal.month, awal.day);
    final pertama = tanggalAwal != null && tanggalAwal.isBefore(besok)
        ? tanggalAwal
        : besok;
    final batas = besok.add(const Duration(days: _rentangHari - 1));
    final terakhir = tanggalAwal != null && tanggalAwal.isAfter(batas)
        ? tanggalAwal
        : batas;
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? besok,
      firstDate: pertama,
      lastDate: terakhir,
      helpText: BuatSirkelStrings.pilihTanggal,
    );
    if (hasil == null || !mounted) return;
    setState(() {
      _tanggal = hasil;
      _tanggalTeks.text = formatTanggalSingkat(hasil);
      _bentrokTerbit = null;
    });
    // Bila tombol Terbitkan sudah pernah ditekan, segarkan pesan validasi.
    if (_sudahKirim) _formKey.currentState?.validate();
  }

  /// P13: TimePicker Material 3 (format 24 jam), hasilnya ditulis "HH.MM".
  Future<void> _pilihJam() async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: _jam ?? _jamBawaan,
      helpText: BuatSirkelStrings.pilihJam,
      // Paksa tampilan 24 jam walaupun pengaturan perangkat memakai AM/PM.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (hasil == null || !mounted) return;
    setState(() {
      _jam = hasil;
      _jamTeks.text = _teksJam(hasil);
      _bentrokTerbit = null;
    });
    if (_sudahKirim) _formKey.currentState?.validate();
  }

  /// "HH.MM" dari TimeOfDay, misalnya 16.00 (format jam bersama waktu_data).
  static String _teksJam(TimeOfDay jam) =>
      formatJamMenitDari(jam.hour, jam.minute);

  /// Sampul bawaan mata kuliah, dari rumpunnya di kurikulum.
  String _sampulBawaan(String mataKuliah) => KurikulumData.sampul(mataKuliah);

  /// Tanggal & jam mulai sesi dari kedua picker; null bila salah satu belum dipilih.
  DateTime? _waktuMulai() {
    final tanggal = _tanggal;
    final jam = _jam;
    if (tanggal == null || jam == null) return null;
    return DateTime(
      tanggal.year,
      tanggal.month,
      tanggal.day,
      jam.hour,
      jam.minute,
    );
  }

  /// Sesi lain milik pengguna (yang ia pandu atau ikuti) yang waktunya tumpang
  /// tindih dengan isian form; null bila aman atau waktu belum lengkap.
  /// 9-E1: memakai pemeriksa bentrok terpadu yang sama dengan penjaga
  /// tambahSirkel, ditambah bentrok yang dilaporkan saat terbit ditolak.
  Sirkel? _sesiBentrok() {
    final waktu = _waktuMulai();
    if (waktu == null || _sudahTerbit) return null;
    // Validator juga dijalankan Form saat build (setelah percobaan pertama),
    // jadi provider dibaca tanpa mendengarkan.
    final provider = Provider.of<SirkelProvider>(context, listen: false);
    // 9-E3: mode ubah melewati sirkel itu sendiri.
    return provider.cariBentrokJadwal(waktu, _durasi, kecualiId: _idUbah) ??
        _bentrokTerbit;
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
      durasi: _durasi,
      lokasi: _lokasi ?? '',
      level: DummyData.levelBawaan,
      mentor: pengguna,
      // 9-E3: mode ubah menampilkan kursi terisi sesuai anggota saat ini.
      anggota: _sirkelAwal?.anggota ?? const [],
      mode: _mode,
      kuota: _kuota,
    );
  }

  /// 9-E8: letak kartu pratinjau, asal gerak zoom ke Detail setelah terbit.
  final _kunciKartu = GlobalKey();

  /// Id sirkel pratinjau (bukan sirkel sungguhan, tidak pernah disimpan).
  static const kunciPratinjau = 'pratinjau';

  /// Teks jadwal di pratinjau sebelum tanggal & jam lengkap, misalnya
  /// "Tanggal · --.--" atau "Kam, 24 Des · --.--".
  String? _jadwalPratinjau() {
    if (_waktuMulai() != null) return null;
    final tanggal = _tanggal;
    final jam = _jam;
    return BuatSirkelStrings.jadwalPratinjau(
      tanggal == null
          ? BuatSirkelStrings.tanggal
          : formatTanggalSingkat(tanggal),
      jam == null ? BuatSirkelStrings.jamKosong : _teksJam(jam),
    );
  }

  /// 9-E14: isian wajib yang belum benar (aturannya sama dengan validatornya).
  Set<IsianSirkel> get _isianKurang => {
    if (_mataKuliah == null) IsianSirkel.mataKuliah,
    if (_judul.text.trim().isEmpty) IsianSirkel.judul,
    if (_deskripsi.text.trim().length < _deskripsiMin) IsianSirkel.deskripsi,
    if (_lokasi == null) IsianSirkel.lokasi,
    if (_tanggal == null) IsianSirkel.tanggal,
    if (_jam == null) IsianSirkel.jam,
  };

  void _jalankanPintasan(TujuanPintasan tujuan) {
    if (tujuan.jenis != JenisTujuan.isian) {
      jalankanTujuan(context, tujuan);
      return;
    }
    final isian = IsianSirkel.values.asNameMap()[tujuan.id];
    final letak = _kunciIsian[isian]?.currentContext;
    if (letak != null) gulirKeBagian(letak);
  }

  /// Tombol utama: terbitkan (buat baru) atau simpan perubahan (mode ubah).
  void _kirim() => _modeUbah ? _simpanPerubahan() : _terbitkan();

  /// 9-E3: menyimpan perubahan sirkel. Berhasil → kembali ke Detail (pop) +
  /// pulau aksi + getar; ditolak → tetap di form dengan pesan yang sesuai.
  void _simpanPerubahan() {
    if (!_periksaForm()) return;
    final id = _idUbah;
    final waktu = _waktuMulai();
    if (id == null || waktu == null) return;

    final hasil = context.read<SirkelProvider>().ubahSirkel(
      id,
      judul: _judul.text.trim(),
      deskripsi: _deskripsi.text.trim(),
      mode: _mode,
      lokasi: _lokasi,
      waktuMulai: waktu,
      durasi: _durasi,
      kuota: _kuota,
      cover: _sampul,
    );

    final messenger = ScaffoldMessenger.of(context);
    void pesan(String teks) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));

    switch (hasil.status) {
      case StatusUbah.berhasil:
        final pulau = PulauAksi.dari(context);
        AppHaptik.berhasil();
        Navigator.pop(context);
        pulau.tampilkan(BuatSirkelStrings.perubahanDisimpan);
      case StatusUbah.bentrok:
        setState(() => _bentrokTerbit = hasil.bentrok);
        _periksaForm();
      case StatusUbah.kuotaKurang:
        pesan(BuatSirkelStrings.kuotaMinimalAnggota(_jumlahAnggota));
      case StatusUbah.waktuLewat:
        // 9-E5 (V1): galat kolom jam sudah menjelaskan; SnackBar hanya bila
        // validator tidak menemukan galat (jam baru saja lewat).
        if (_periksaForm()) pesan(BuatSirkelStrings.jamLewat);
      case StatusUbah.tidakDitemukan:
      case StatusUbah.bukanMentor:
      case StatusUbah.dibatalkan:
      case StatusUbah.sudahDimulai:
        pesan(BuatSirkelStrings.gagalUbah);
    }
  }

  /// 9-E5 (V1): menjalankan semua validator (mata kuliah, judul, deskripsi,
  /// lokasi, tanggal, jam, jadwal bentrok). Bila ada yang gagal, semua galat
  /// tampil di tempatnya dan layar digulir ke galat pertama, tanpa SnackBar.
  bool _periksaForm() {
    setState(() => _sudahKirim = true);
    if (_formKey.currentState!.validate()) return true;
    gulirKeGalatPertama(context);
    return false;
  }

  Future<void> _terbitkan() async {
    if (!_periksaForm()) return;

    final mataKuliah = _mataKuliah!;
    // Bila sampul belum dipilih, pakai sampul bawaan mata kuliah tersebut.
    final sampul = _sampul ?? _sampulBawaan(mataKuliah);

    final waktu = _waktuMulai();
    if (waktu == null) return;

    final hasil = context.read<SirkelProvider>().tambahSirkel(
      mataKuliah: mataKuliah,
      judul: _judul.text.trim(),
      deskripsi: _deskripsi.text.trim(),
      mode: _mode,
      lokasi: _lokasi!,
      waktuMulai: waktu,
      durasi: _durasi,
      kuota: _kuota,
      cover: sampul,
    );

    // 9-E1: hanya hasil berhasil yang pindah ke Detail + SnackBar terbit.
    // Bila ditolak penjaga data, pengguna tetap di form dengan pesan yang sesuai.
    final id = hasil.id;
    if (id == null) {
      _tampilkanPenolakan(hasil);
      return;
    }

    _sudahTerbit = true;
    // 9-E2: sirkel terbit = momen puncak mentor → getar sekali. 9-E9: tombolnya
    // menyusut dan menggambar centang, lalu berpindah ke Detail (tanpa jeda
    // bila gerak dikurangi).
    AppHaptik.berhasil();
    Suara.putar(NadaSuara.berhasil);
    await _tombol.currentState?.sukses();
    if (!mounted) return;
    // ScaffoldMessenger diambil sebelum pindah layar karena context ini akan dibuang.
    final messenger = ScaffoldMessenger.of(context);
    // Ganti layar Buat Sirkel dengan Detail sirkel baru, sehingga tombol kembali
    // tidak membuka formulir lagi. Id dikirim sebagai argumen route.
    _bukaDetailBaru(id);
    // 9-R16: maskot di Detail sirkel yang baru ikut bangga.
    KendaliMaskot.bersama.reaksi(ReaksiMaskot.bangga);
    messenger.showSnackBar(
      const SnackBar(content: Text(BuatSirkelStrings.berhasil)),
    );
  }

  /// 9-E8: kartu pratinjau membesar menjadi Detail sirkel yang baru terbit.
  /// Tidak ditunggu: selesainya baru saat Detail ditutup.
  void _bukaDetailBaru(String id) => unawaited(
    bukaDenganZoom(
      context,
      asal: _kunciKartu.currentContext ?? context,
      nama: AppRoutes.detailSirkel,
      argumen: id,
      pratinjau: SirkelCard(sirkel: _sirkelPratinjau()),
      ganti: true,
    ),
  );

  /// 9-E1: pesan saat terbit ditolak. Bentrok → pesan bentrok di kolom jadwal
  /// (sama dengan validasi form); tidak berhak → SnackBar galat yang lugas.
  void _tampilkanPenolakan(HasilTerbit hasil) {
    switch (hasil.status) {
      case StatusTerbit.bentrok:
        setState(() => _bentrokTerbit = hasil.bentrok);
        _periksaForm();
      case StatusTerbit.tidakBerhak:
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text(BuatSirkelStrings.gagalTidakBerhak)),
          );
      case StatusTerbit.berhasil:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // 7.3b: dibaca dari provider (bukan initState), jadi setelah kembali dari
    // Kelola mata kuliah dan tambahan terverifikasi, form langsung tampil.
    final auth = context.watch<AuthProvider>();
    // 9-E3: mode ubah tidak bergantung pada mata kuliah terverifikasi (mata
    // kuliah sirkel terkunci); sirkel yang tidak ditemukan → EmptyState.
    if (_modeUbah && _sirkelAwal == null) return _ubahTidakDitemukan();
    if (!_modeUbah &&
        auth.statusMentor == StatusMentor.mentor &&
        auth.mataKuliahTerverifikasi.isEmpty) {
      return _tanpaMataKuliah();
    }

    // P7: ≥ 840 px form di kiri dan pratinjau di kanan; selain itu satu kolom
    // dengan pratinjau di atas form.
    final lebar = context.isExpanded;

    final form = Form(
      key: _formKey,
      autovalidateMode: _sudahKirim
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: lebar
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildIsiForm()),
                const SizedBox(width: AppSizes.xl),
                Expanded(
                  child: ItemMasukBertahap(indeks: 0, child: _buildPratinjau()),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ItemMasukBertahap(indeks: 0, child: _buildPratinjau()),
                const SizedBox(height: AppSizes.l),
                _buildIsiForm(),
              ],
            ),
    );

    final lebarMaks = lebar
        ? AppSizes.maxContentWidth * 2
        : AppSizes.maxContentWidth;

    final halaman = Scaffold(
      // 9-E7: form tergulir di belakang bar aksi kaca.
      extendBody: true,
      // P6/P7: scroll agar form tetap bisa diisi di landscape 800×360.
      body: CustomScrollView(
        slivers: [
          SliverJudulBesar(
            judul: _modeUbah
                ? BuatSirkelStrings.judulUbah
                : BuatSirkelStrings.judulHalaman,
            lebarIsi: lebarMaks,
          ),
          // Ruang bawah = tinggi bar aksi (padding MediaQuery body).
          SliverSafeArea(
            top: false,
            // Satu anak (bukan daftar lazy): semua kolom ikut divalidasi walau
            // di luar layar.
            sliver: SliverToBoxAdapter(
              child: Center(
                // P7: satu kolom dibatasi 560 px; dua kolom 2 × 560.
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: lebarMaks),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.pagePadding,
                      AppSizes.s,
                      AppSizes.pagePadding,
                      AppSizes.pagePadding,
                    ),
                    child: form,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      // 6-E5: tombol utama di bar aksi bawah bersama (sama dengan Detail
      // Sirkel, Detail Materi, Pengajuan mentor), lebarnya mengikuti form.
      bottomNavigationBar: BarAksiBawah(
        lebarMaks: lebarMaks,
        child: TombolProses(
          key: _tombol,
          label: _modeUbah
              ? BuatSirkelStrings.simpanPerubahan
              : BuatSirkelStrings.terbitkan,
          onPressed: _kirim,
        ),
      ),
    );
    return LingkupPintasan(
      hitung: () => pintasanBuatSirkel(_isianKurang, pembukaan: _pembukaan),
      jalankan: _jalankanPintasan,
      child: halaman,
    );
  }

  /// 9-E3: mode ubah untuk sirkel yang tidak ada lagi (tanpa jalan buntu).
  Widget _ubahTidakDitemukan() {
    return HalamanJudulBesar(
      judul: BuatSirkelStrings.judulUbah,
      child: EmptyState(
        ikon: Icons.event_busy_outlined,
        title: BuatSirkelStrings.ubahTidakDitemukanJudul,
        message: BuatSirkelStrings.ubahTidakDitemukanPesan,
        action: KetukMengecil(
          child: OutlinedButton(
            onPressed: () => Navigator.maybePop(context),
            child: const Text(BuatSirkelStrings.kembali),
          ),
        ),
      ),
    );
  }

  /// 7.3b: mentor yang sudah melepas semua mata kuliah bimbingannya (7-R3).
  /// Tanpa jalan buntu: EmptyState + "Kelola mata kuliah"; tanpa tombol
  /// Terbitkan karena tidak ada mata kuliah yang bisa dipilih.
  Widget _tanpaMataKuliah() {
    // Bisa digulir agar aman di HP landscape.
    return HalamanJudulBesar(
      judul: BuatSirkelStrings.judulHalaman,
      // 8-E3: teks santai + ikon mata kuliah; aksi tetap.
      child: EmptyState(
        ikon: Icons.menu_book_outlined,
        title: BuatSirkelStrings.tanpaMataKuliahJudul,
        message: BuatSirkelStrings.tanpaMataKuliahPesan,
        action: KetukMengecil(
          child: OutlinedButton(
            onPressed: () => bukaKelolaMataKuliah(context),
            child: const Text(BuatSirkelStrings.kelolaMataKuliah),
          ),
        ),
      ),
    );
  }

  /// Pratinjau kartu langsung: setiap pilihan di form (sampul, mata kuliah,
  /// judul, mode, tanggal, jam, kuota) langsung terlihat hasilnya di kartu.
  /// Mengetuk kartu membuka pemilih sampul (pengganti kotak "Pilih sampul").
  Widget _buildPratinjau() {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final sirkel = _sirkelPratinjau();
    // 9-E8: pratinjau berdiri di atas sampul terpilih yang diburamkan, seperti
    // nanti di Detail sirkel (sebelum ada sampul: kaca isi biasa).
    return PanelKacaGambar(
      path: sirkel.cover,
      warna: sirkel.cover.isEmpty ? context.kacaIsi.kartu : null,
      bentuk: KacaBuram.bentukLembar,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  BuatSirkelStrings.pratinjau,
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: AppSizes.s),
                Expanded(
                  child: Text(
                    BuatSirkelStrings.gantiSampul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.s),
            // 9-E6: teks, sampul, dan pil mode berganti dengan pudar silang
            // (ditangani SirkelCard), sehingga kartu terasa menjawab isian.
            KeyedSubtree(
              key: _kunciKartu,
              child: Tooltip(
                message: BuatSirkelStrings.gantiSampul,
                // 9-E9: kartu membal sekali saat sampul atau mode berganti.
                child: PegasTerpilih(
                  terpilih: (_mode, sirkel.cover),
                  ukuran: UkuranKetuk.kartu,
                  child: SirkelCard(
                    key: const ValueKey(kunciPratinjau),
                    sirkel: sirkel,
                    labelJadwal: _jadwalPratinjau(),
                    penandaSampul: BuatSirkelStrings.pilihSampul,
                    pudarIsi: true,
                    onTap: _pilihSampul,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIsiForm() {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    // 8-E3: isian dikelompokkan dalam kartu bersudut 24 (urutan kolom tetap
    // sama dengan sebelumnya): mata kuliah & judul, deskripsi, mode & tempat,
    // jadwal, kuota. Validasi & cek bentrok tidak berubah.
    // 9-E7: kartu-kartu bagian masuk bertahap sekali.
    return MasukBertahap(
      children: [
        _KartuBagianForm(
          judul: BuatSirkelStrings.bagianMataKuliah,
          ikon: Icons.menu_book_outlined,
          children: [
            // DropdownMenu bukan FormField, jadi dibungkus FormField agar ikut divalidasi Form.
            FormField<String>(
              key: _kunciIsian[IsianSirkel.mataKuliah],
              validator: (_) => _mataKuliah == null
                  ? BuatSirkelStrings.mataKuliahWajib
                  : null,
              builder: (field) => DropdownMenu<String>(
                alignmentOffset: _jarakMenu,
                expandedInsets: EdgeInsets.zero,
                requestFocusOnTap: false,
                // 9-E3: mode ubah → mata kuliah tampil tetapi terkunci.
                enabled: !_modeUbah,
                label: const Text(BuatSirkelStrings.mataKuliah),
                leadingIcon: const Icon(Icons.menu_book),
                helperText: _modeUbah
                    ? BuatSirkelStrings.mataKuliahTerkunci
                    : BuatSirkelStrings.mataKuliahBantuan,
                errorText: field.errorText,
                initialSelection: _mataKuliah,
                dropdownMenuEntries: [
                  if (_modeUbah && _mataKuliah != null)
                    DropdownMenuEntry(value: _mataKuliah!, label: _mataKuliah!)
                  else
                    // Hanya mata kuliah yang sudah diverifikasi untuk mentor
                    // ini.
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
              key: _kunciIsian[IsianSirkel.judul],
              label: BuatSirkelStrings.judulSirkel,
              icon: Icons.edit,
              controller: _judul,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? BuatSirkelStrings.judulWajib
                  : null,
            ),
          ],
        ),
        const SizedBox(height: AppSizes.m),
        _KartuBagianForm(
          judul: BuatSirkelStrings.bagianDeskripsi,
          ikon: Icons.notes,
          children: [
            // Deskripsi multiline 3–5 baris; maxLength memunculkan penghitung "0/200".
            // 9-E5: AppTextField (ikon sejajar baris pertama) + aturan panjang
            // sejak awal (V2).
            AppTextField(
              key: _kunciIsian[IsianSirkel.deskripsi],
              label: BuatSirkelStrings.deskripsi,
              icon: Icons.notes,
              controller: _deskripsi,
              hintText: BuatSirkelStrings.deskripsiPetunjuk,
              helperText: BuatSirkelStrings.deskripsiBantuan(_deskripsiMin),
              minLines: _barisDeskripsiMin,
              maxLines: _barisDeskripsiMaks,
              maxLength: _deskripsiMaks,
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
          ],
        ),
        const SizedBox(height: AppSizes.m),
        _KartuBagianForm(
          judul: BuatSirkelStrings.bagianModeTempat,
          ikon: Icons.place_outlined,
          children: [
            // SegmentedButton pil dari tema (8-J1).
            KetukMengecil(
              child: SegmentedButton<ModeBelajar>(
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
            ),
            const SizedBox(height: AppSizes.m),
            // Umpan balik: kolom lokasi berganti (platform ↔ ruang kampus)
            // dengan fade, dan tingginya menyesuaikan halus, saat mode diganti.
            UkuranHalus(
              key: _kunciIsian[IsianSirkel.lokasi],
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
          ],
        ),
        const SizedBox(height: AppSizes.m),
        _KartuBagianForm(
          judul: BuatSirkelStrings.bagianJadwal,
          ikon: Icons.event_outlined,
          children: [
            // P13: Tanggal (DatePicker) & Jam mulai (TimePicker) berdampingan.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _KolomPicker(
                    key: _kunciIsian[IsianSirkel.tanggal],
                    label: BuatSirkelStrings.tanggal,
                    icon: Icons.event,
                    controller: _tanggalTeks,
                    onTap: _pilihTanggal,
                    validator: (_) => _tanggal == null
                        ? BuatSirkelStrings.tanggalWajib
                        : null,
                  ),
                ),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: _KolomPicker(
                    key: _kunciIsian[IsianSirkel.jam],
                    label: BuatSirkelStrings.jam,
                    icon: Icons.schedule,
                    controller: _jamTeks,
                    onTap: _pilihJam,
                    validator: (_) {
                      if (_jam == null) return BuatSirkelStrings.jamWajib;
                      // 9-E3: mode ubah bisa memuat tanggal hari ini; jam
                      // yang sudah lewat ditolak (sama dengan penjaga data).
                      final waktu = _waktuMulai();
                      if (waktu != null && !waktu.isAfter(DateTime.now())) {
                        return BuatSirkelStrings.jamLewat;
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            // Jadwal tidak boleh bertabrakan dengan sesi lain yang ia ikuti
            // atau pandu (9-E1: pemeriksa bentrok terpadu).
            // Dibungkus FormField agar ikut validate(); pesannya selebar form.
            FormField<void>(
              validator: (_) {
                final bentrok = _sesiBentrok();
                if (bentrok == null) return null;
                return BuatSirkelStrings.bentrok(
                  '${bentrok.mataKuliah} · ${bentrok.judul}',
                  '${formatTanggalSingkat(bentrok.waktuMulai)} · '
                      '${formatRentangJam(bentrok.waktuMulai, bentrok.waktuSelesai)}',
                );
              },
              builder: (field) => switch (field.errorText) {
                final galat? => Padding(
                  padding: const EdgeInsets.only(left: AppSizes.m),
                  child: TeksGalat(galat),
                ),
                null => const SizedBox.shrink(),
              },
            ),
            const SizedBox(height: AppSizes.m),
            Text(BuatSirkelStrings.durasi, style: text.titleSmall),
            const SizedBox(height: AppSizes.s),
            // P12: SegmentedButton durasi 60 / 90 / 120 menit.
            KetukMengecil(
              child: SegmentedButton<int>(
                expandedInsets: EdgeInsets.zero,
                showSelectedIcon: false,
                segments: [
                  for (final menit in _pilihanDurasi)
                    ButtonSegment(value: menit, label: Text('$menit')),
                ],
                selected: {_durasi.inMinutes},
                onSelectionChanged: (pilihan) {
                  setState(() {
                    _durasi = Duration(minutes: pilihan.first);
                    _bentrokTerbit = null;
                  });
                  if (_sudahKirim) _formKey.currentState?.validate();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.m),
        _KartuBagianForm(
          judul: BuatSirkelStrings.bagianKuota,
          ikon: Icons.groups_outlined,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(width: _lebarKuota, child: _buildKuota()),
            ),
            _geserKuota(),
            // 9-E3: alasan batas bawah kuota di mode ubah.
            if (_modeUbah && _jumlahAnggota >= _kuotaMin) ...[
              const SizedBox(height: AppSizes.xs),
              Text(
                BuatSirkelStrings.kuotaMinimalAnggota(_jumlahAnggota),
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ],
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
        alignmentOffset: _jarakMenu,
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

  /// Tombol − atau +. Di batasnya nonaktif, dan menekannya membuat stepper
  /// bergoyang kecil: "tidak bisa lebih lagi".
  Widget _tombolKuota({
    required String tooltip,
    required IconData ikon,
    required int arah,
    required bool bisa,
  }) => Listener(
    behavior: HitTestBehavior.opaque,
    onPointerDown: bisa ? null : (_) => _goyangKuota.currentState?.goyang(),
    child: KetukMengecil(
      child: IconButton(
        tooltip: tooltip,
        visualDensity: VisualDensity.compact,
        icon: Icon(ikon),
        onPressed: bisa
            ? () => setState(() {
                _arahKuota = arah;
                _kuota += arah;
              })
            : null,
      ),
    ),
  );

  /// 9-E13: slider 2–50 selebar kolom untuk nilai kira-kira; stepper di atasnya
  /// untuk angka pasnya. Keduanya mengubah nilai yang sama.
  Widget _geserKuota() {
    // P11: Slider. Mode ubah: batas bawahnya jumlah anggota saat ini.
    final rentang = _kuotaMaksimal - _kuotaMinimal;
    return Slider(
      min: _kuotaMinimal.toDouble(),
      max: _kuotaMaksimal.toDouble(),
      divisions: rentang > 0 ? rentang : null,
      value: _kuota.clamp(_kuotaMinimal, _kuotaMaksimal).toDouble(),
      label: BuatSirkelStrings.bacaKuota(_kuota),
      semanticFormatterCallback: (n) => BuatSirkelStrings.bacaKuota(n.round()),
      onChangeStart: (_) => setState(() => _menggeserKuota = true),
      onChangeEnd: (_) => setState(() => _menggeserKuota = false),
      onChanged: rentang > 0
          ? (n) {
              final kuota = n.round();
              if (kuota == _kuota) return;
              setState(() {
                _arahKuota = kuota > _kuota ? 1 : -1;
                _kuota = kuota;
              });
            }
          : null,
    );
  }

  /// Stepper kuota (− angka +). Tombol dinonaktifkan (onPressed null) di batas
  /// 2 dan 50.
  Widget _buildKuota() => KolomBergoyang(
    key: _goyangKuota,
    simpangan: KolomBergoyang.simpanganKecil,
    child: _kolomKuota(),
  );

  Widget _kolomKuota() {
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
          _tombolKuota(
            tooltip: BuatSirkelStrings.kurangiKuota,
            ikon: Icons.remove,
            arah: -1,
            bisa: _kuota > _kuotaMinimal,
          ),
          Expanded(
            // Umpan balik: angka kuota bergeser vertikal sesuai arah
            // (tambah → masuk dari bawah, kurang → masuk dari atas).
            child: ClipRect(
              child: AnimatedSwitcher(
                duration: _menggeserKuota
                    ? Duration.zero
                    : AppMotion.durasi(context, AppMotion.panjang),
                transitionBuilder: (child, animasi) {
                  final masuk = child.key == ValueKey(_kuota);
                  final dari = Offset(
                    0,
                    (masuk ? _arahKuota : -_arahKuota) * 0.8,
                  );
                  return SlideTransition(
                    // 9-E9: angka yang masuk mendarat dengan satu pantulan.
                    position: animasi.drive(
                      Tween(begin: dari, end: Offset.zero).chain(
                        CurveTween(
                          curve: masuk
                              ? AppMotion.kurvaMembal
                              : AppMotion.kurva,
                        ),
                      ),
                    ),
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
          _tombolKuota(
            tooltip: BuatSirkelStrings.tambahKuota,
            ikon: Icons.add,
            arah: 1,
            bisa: _kuota < _kuotaMaksimal,
          ),
        ],
      ),
    );
  }
}

/// Kolom baca-saja yang membuka picker saat diketuk (Tanggal, Jam mulai).
/// AppTextField (milik Richie) tidak diubah: dibungkus dari luar. AbsorbPointer
/// menahan ketukan agar keyboard tidak muncul, lalu InkWell di luarnya membuka
/// picker. 9-E7: kolomnya bertanda tekan (mengecil + riak), karena berperilaku
/// seperti tombol.
class _KolomPicker extends StatelessWidget {
  const _KolomPicker({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    required this.onTap,
    required this.validator,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final VoidCallback onTap;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return KetukMengecil(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusInput),
        child: AbsorbPointer(
          child: AppTextField(
            label: label,
            icon: icon,
            controller: controller,
            validator: validator,
          ),
        ),
      ),
    );
  }
}

/// 8-E3: satu bagian form Buat Sirkel dalam kartu bersudut 24: judul
/// titleMedium ExtraBold berikon, lalu isinya. 9-E15: kaca isi dari tema kartu.
class _KartuBagianForm extends StatelessWidget {
  const _KartuBagianForm({
    required this.judul,
    required this.ikon,
    required this.children,
  });

  final String judul;
  final IconData ikon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return KartuKaca(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(ikon, size: AppSizes.l, color: scheme.primary),
                const SizedBox(width: AppSizes.s),
                Expanded(
                  child: Text(
                    judul,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.sm),
            ...children,
          ],
        ),
      ),
    );
  }
}
