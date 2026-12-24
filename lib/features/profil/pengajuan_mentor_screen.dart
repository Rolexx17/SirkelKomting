import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_haptik.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/bahan_isi.dart';
import '../../core/theme/warna_sirkel.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/models/app_user.dart';
import '../../data/models/data_akademik.dart';
import '../../data/models/pengajuan_mentor.dart';
import '../../data/models/syarat_mentor.dart';
import '../../data/util/waktu_data.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/bar_aksi_bawah.dart';
import '../../shared/widgets/centang_wajib.dart';
import '../../shared/widgets/dialog_proses.dart';
import '../../shared/widgets/dialog_sirkel.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/judul_besar.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/label_status.dart';
import '../../shared/widgets/lingkup_pintasan.dart';
import '../../shared/widgets/teks_galat.dart';
import '../../shared/widgets/tombol_proses.dart';
import '../../state/auth_provider.dart';
import '../maskot/jalankan_pintasan.dart';
import '../maskot/maskot_strings.dart';
import '../maskot/pintasan_maskot.dart';
import '../shell/main_shell.dart';
import 'profil_strings.dart';

/// Membuka halaman pengajuan mentor (route [AppRoutes.pengajuanMentor]).
/// Dipakai tombol "Jadi mentor" di Profil dan dialog "Khusus mentor" di Buat
/// Sirkel. Mengembalikan true bila pengajuan mata kuliah dikirim.
///
/// Route dari tabel `routes` MaterialApp selalu `MaterialPageRoute<dynamic>`,
/// jadi pushNamed dipanggil tanpa parameter tipe (`pushNamed<bool>` gagal cast)
/// dan hasilnya diperiksa di sini.
Future<bool?> bukaPengajuanMentor(BuildContext context) async {
  final hasil = await Navigator.of(context)
      .pushNamed(AppRoutes.pengajuanMentor);
  return hasil is bool ? hasil : null;
}

/// 7-R3: argumen route pengajuan mentor. [kelola] true = mode "Kelola mata
/// kuliah" untuk mentor (tanpa tahap 1); [mataKuliah] langsung tercentang bila
/// memenuhi syarat (misalnya dari EmptyState Jelajah).
class PengajuanMentorArgumen {
  const PengajuanMentorArgumen({this.kelola = false, this.mataKuliah});

  final bool kelola;
  final String? mataKuliah;
}

/// 7-R3: membuka halaman pengajuan dalam mode kelola (tombol "Kelola mata
/// kuliah" di Profil, "Tambah mata kuliah" di Jelajah). Mengembalikan true bila
/// mata kuliah tambahan diajukan. pushNamed tanpa parameter tipe (lihat
/// [bukaPengajuanMentor]).
Future<bool?> bukaKelolaMataKuliah(
  BuildContext context, {
  String? mataKuliah,
}) async {
  final hasil = await Navigator.of(context).pushNamed(
    AppRoutes.pengajuanMentor,
    arguments: PengajuanMentorArgumen(kelola: true, mataKuliah: mataKuliah),
  );
  return hasil is bool ? hasil : null;
}

/// Tahap halaman pengajuan mentor.
enum _Tahap { data, tidakMemenuhi, pilih }

/// Pengajuan mentor 2 tahap (simulasi tanpa backend).
///
/// 9-R23: semua syarat (semester ≥ 3, IPK ≥ 3,00, dan paling sedikit satu nilai
/// A- ke atas) diperiksa saat halaman dibuka, dari pintu mana pun. Bila ada yang
/// kurang, langsung tampil hasil "Belum memenuhi syarat" tanpa formulir.
///
/// Tahap 1 "Data pengajuan mentor": ringkasan akademik (hanya-baca),
/// ketersediaan hari & jam, mode, alasan, unggah transkrip, dan persetujuan →
/// "Kirim data" → dialog verifikasi ±3 detik → tahap 2.
/// Tahap 2 "Pilih mata kuliah": mata kuliah bernilai minimal A-, syarat &
/// ketentuan (wajib disetujui), dan benefit mentor → "Ajukan N mata kuliah".
///
/// 9-R6 (V1): "Kirim data" dan "Ajukan" selalu aktif; saat ditekan dengan
/// isian kurang, semua galat tampil di tempatnya dan layar digulir ke galat
/// pertama.
///
/// Mode kelola (7-R3, argumen [PengajuanMentorArgumen.kelola]): khusus mentor,
/// tanpa tahap 1 dan tanpa verifikasi ulang. Berisi mata kuliah yang dibimbing
/// (Terverifikasi + tombol Lepas, atau Sedang ditinjau) dan mata kuliah yang
/// bisa ditambahkan → "Ajukan N mata kuliah".
class PengajuanMentorScreen extends StatefulWidget {
  const PengajuanMentorScreen({
    super.key,
    this.lamaUnggah = const Duration(seconds: 2),
    this.lamaVerifikasi = const Duration(seconds: 3),
    this.argumen,
  });

  /// Argumen langsung (misalnya di test); null = dibaca dari argumen route.
  final PengajuanMentorArgumen? argumen;

  /// Lama simulasi unggah transkrip.
  final Duration lamaUnggah;

  /// Lama simulasi verifikasi data oleh tim akademik.
  final Duration lamaVerifikasi;

  static const panjangMinAlasan = 30;
  static const panjangMaksAlasan = 300;

  /// Key indikator tahap "1 / 2" (8-R3, dipakai test).
  static const kunciIndikatorTahap = ValueKey('indikator-tahap-pengajuan');

  /// 9-R23: isi halaman "Belum memenuhi syarat". Setiap baris menulis nilai
  /// pengguna saat ini dan batasnya; yang belum terpenuhi paling atas, dengan
  /// urutan sesamanya tetap. `penutup` = kapan syarat itu bisa terpenuhi.
  ///
  /// Dasar: visibilitas status (Nielsen 1) — jarak ke syaratnya terbaca dari dua
  /// angka di satu baris, tanpa mencari datanya di tempat lain.
  static List<({bool terpenuhi, String teks, String penutup})> daftarSyarat(
    DataAkademik akademik,
  ) {
    const semesterMinimal = DummyData.semesterMinimalMentor;
    const nilaiMinimal = DummyData.nilaiMinimalMentor;
    final ipkMinimal = ProfilStrings.angkaIpk(AuthProvider.ipkMinimalMentor);
    final (:semester, :ipk, :nilai) = AuthProvider.periksaSyaratMentor(
      akademik,
    );
    final syarat = [
      (
        terpenuhi: semester,
        teks: ProfilStrings.syaratSemester(
          AppStrings.labelSemester(akademik.semester),
          semesterMinimal,
        ),
        penutup: ProfilStrings.bisaMulaiSemester(semesterMinimal),
      ),
      (
        terpenuhi: ipk,
        teks: akademik.transkrip.isEmpty
            ? ProfilStrings.syaratIpkKosong(ipkMinimal)
            : ProfilStrings.syaratIpk(
                ProfilStrings.angkaIpk(akademik.ipk),
                ipkMinimal,
              ),
        penutup: ProfilStrings.bisaSetelahIpk(ipkMinimal),
      ),
      (
        terpenuhi: nilai,
        teks: ProfilStrings.syaratJumlahNilai(
          DummyData.jumlahNilaiMentor(akademik),
          nilaiMinimal,
        ),
        penutup: ProfilStrings.bisaSetelahNilai(nilaiMinimal),
      ),
    ];
    return [
      ...syarat.where((s) => !s.terpenuhi),
      ...syarat.where((s) => s.terpenuhi),
    ];
  }

  @override
  State<PengajuanMentorScreen> createState() => _PengajuanMentorScreenState();
}

class _PengajuanMentorScreenState extends State<PengajuanMentorScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _alasan = TextEditingController();
  final _gulir = ScrollController();

  /// 9-R8: true setelah pengajuan terkirim, selama momen sukses tampil.
  bool _terkirim = false;

  /// 9-R10: true selama data diperiksa (dialog proses terbuka).
  bool _memeriksa = false;
  final _tombol = GlobalKey<TombolProsesState>();

  // ---- Tahap 1 (state lokal: setState) ----
  final Set<int> _hari = {};
  TimeOfDay _mulai = const TimeOfDay(hour: 13, minute: 0);
  TimeOfDay _selesai = const TimeOfDay(hour: 16, minute: 0);
  ModeMengajar _mode = ModeMengajar.keduanya;
  bool _setujuData = false;
  bool _terunggah = false;

  /// 9-R6 (V1): true setelah "Kirim data" pernah ditekan (galat bagian tampil).
  bool _sudahKirimData = false;

  /// P12: progres unggah transkrip (LinearProgressIndicator determinate).
  late final AnimationController _unggah = AnimationController(
    vsync: this,
    duration: widget.lamaUnggah,
  );

  // ---- Tahap 2 ----
  _Tahap _tahap = _Tahap.data;
  final Set<String> _dipilih = {};
  bool _setujuSk = false;

  /// 9-R6 (V1): true setelah "Ajukan" pernah ditekan (tahap 2 & mode kelola).
  bool _sudahAjukan = false;

  /// 9-R6: kartu S&K terbuka sejak awal. Bila pengguna menutupnya lalu menekan
  /// Ajukan tanpa mencentang, kartu dibuat ulang (key berversi) dalam keadaan
  /// terbuka agar galat centangnya terlihat.
  bool _skTerbuka = true;
  int _versiSk = 0;

  // ---- Mode kelola (7-R3) ----
  bool _kelola = false;
  bool _argumenDibaca = false;

  /// 9-E14: letak setiap isian, untuk digulir dari pintasan maskot.
  final _kunciIsian = {for (final i in IsianPengajuan.values) i: GlobalKey()};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argumenDibaca) return;
    _argumenDibaca = true;
    // P9: argumen route dibaca sekali dari RouteSettings.
    final argumen =
        widget.argumen ?? ModalRoute.of(context)?.settings.arguments;
    if (argumen is! PengajuanMentorArgumen || !argumen.kelola) {
      // 9-R23: syaratnya diperiksa sebelum ada yang diisi. Dasar: pencegahan
      // galat (Nielsen 5) — formulir yang pasti ditolak tidak pernah tampil.
      if (!context.read<AuthProvider>().memenuhiSyaratMentor()) {
        _tahap = _Tahap.tidakMemenuhi;
      }
      return;
    }
    _kelola = true;
    final mk = argumen.mataKuliah;
    // Mata kuliah dari Jelajah langsung tercentang bila memang bisa ditambahkan.
    if (mk != null && _bisaDitambah(mk)) _dipilih.add(mk);
  }

  /// true bila [mk] lolos syarat nilai dan belum terverifikasi/menunggu.
  static bool _bisaDitambah(String mk) {
    final status = DummyData.statusMataKuliahMentor(mk);
    return status != StatusMataKuliahMentor.terverifikasi &&
        status != StatusMataKuliahMentor.menunggu &&
        DummyData.cekSyaratMentor(mk).lolos;
  }

  @override
  void dispose() {
    _unggah.dispose();
    _alasan.dispose();
    _gulir.dispose();
    super.dispose();
  }

  static int _menit(TimeOfDay t) => t.hour * 60 + t.minute;

  /// Jam TimeOfDay → "16.00" (format jam bersama di waktu_data.dart).
  static String _formatJam(TimeOfDay t) => formatJamMenitDari(t.hour, t.minute);

  bool get _jamValid => _menit(_selesai) > _menit(_mulai);

  String? _validasiAlasan(String? nilai) {
    final teks = nilai?.trim() ?? '';
    if (teks.isEmpty) return ProfilStrings.alasanWajib;
    if (teks.length < PengajuanMentorScreen.panjangMinAlasan) {
      return ProfilStrings.alasanMinimal(
        PengajuanMentorScreen.panjangMinAlasan,
      );
    }
    return null;
  }

  /// 9-R8: isi tiga kartu mode, urut tampil.
  static const _pilihanMode = [
    (
      ModeMengajar.online,
      Icons.videocam_outlined,
      ProfilStrings.modeOnline,
      ProfilStrings.modeOnlineSub,
    ),
    (
      ModeMengajar.offline,
      Icons.place_outlined,
      ProfilStrings.modeOffline,
      ProfilStrings.modeOfflineSub,
    ),
    (
      ModeMengajar.keduanya,
      Icons.sync_alt,
      ProfilStrings.modeKeduanya,
      ProfilStrings.modeKeduanyaSub,
    ),
  ];

  /// true bila semua isian tahap 1 valid.
  bool get _dataLengkap =>
      _hari.isNotEmpty &&
      _jamValid &&
      _validasiAlasan(_alasan.text) == null &&
      _terunggah &&
      _setujuData;

  /// 9-E14: yang dikatakan maskot saat diketuk: isian tahap ini yang belum.
  PintasanMaskot _pintasan() {
    if (_kelola) return const PintasanMaskot(MaskotStrings.kelolaMataKuliah);
    return switch (_tahap) {
      _Tahap.data => pintasanPengajuan({
        if (_hari.isEmpty || !_jamValid) IsianPengajuan.hari,
        if (_validasiAlasan(_alasan.text) != null) IsianPengajuan.alasan,
        if (!_terunggah) IsianPengajuan.transkrip,
        if (!_setujuData) IsianPengajuan.setujuData,
      }),
      _Tahap.tidakMemenuhi => const PintasanMaskot(MaskotStrings.belumMemenuhi),
      _Tahap.pilih => pintasanPengajuan({
        if (_dipilih.isEmpty) IsianPengajuan.mataKuliah,
        if (!_setujuSk) IsianPengajuan.setujuSk,
      }),
    };
  }

  void _jalankanPintasan(TujuanPintasan tujuan) {
    if (tujuan.jenis != JenisTujuan.isian) {
      jalankanTujuan(context, tujuan);
      return;
    }
    final isian = IsianPengajuan.values.asNameMap()[tujuan.id];
    // Centangnya di dalam kartu S&K, yang bisa saja sedang ditutup.
    if (isian == IsianPengajuan.setujuSk && !_skTerbuka) {
      setState(() {
        _skTerbuka = true;
        _versiSk++;
      });
    }
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        final letak = _kunciIsian[isian]?.currentContext;
        if (letak != null && letak.mounted) gulirKeBagian(letak);
      })
      ..ensureVisualUpdate();
  }

  Future<void> _pilihJam({required bool mulai}) async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: mulai ? _mulai : _selesai,
      // Format 24 jam (13.00), sesuai kebiasaan jadwal kuliah.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (hasil == null || !mounted) return;
    setState(() {
      if (mulai) {
        _mulai = hasil;
      } else {
        _selesai = hasil;
      }
    });
  }

  /// Simulasi unggah: bilah progres berjalan [PengajuanMentorScreen.lamaUnggah].
  Future<void> _unggahTranskrip() async {
    if (_unggah.isAnimating) return;
    setState(() => _terunggah = false);
    await _unggah.forward(from: 0);
    if (!mounted) return;
    setState(() => _terunggah = true);
  }

  /// 9-R6 (V1): galat unggahan transkrip; null bila sudah terunggah atau
  /// "Kirim data" belum pernah ditekan.
  String? get _galatTranskrip => !_sudahKirimData || _terunggah
      ? null
      : _unggah.isAnimating
      ? ProfilStrings.transkripDiproses
      : ProfilStrings.transkripWajib;

  Future<void> _kirimData() async {
    // V1: kolom alasan divalidasi Form, bagian lain lewat _sudahKirimData.
    _formKey.currentState?.validate();
    setState(() => _sudahKirimData = true);
    if (!_dataLengkap) {
      gulirKeGalatPertama(context);
      return;
    }
    final auth = context.read<AuthProvider>();
    final nim = auth.akademik.nim;
    // Data tahap 1 dikirim (disimpan di AuthProvider), lalu diverifikasi.
    auth.simpanDataPengajuan(
      PengajuanMentor(
        hari: Set.of(_hari),
        menitMulai: _menit(_mulai),
        menitSelesai: _menit(_selesai),
        mode: _mode,
        alasan: _alasan.text.trim(),
        namaTranskrip: ProfilStrings.namaTranskrip(nim),
      ),
    );
    setState(() => _memeriksa = true);
    final lolos = await tampilkanDialog<bool>(
      context,
      barrierDismissible: false,
      builder: (_) => _DialogVerifikasi(
        lama: widget.lamaVerifikasi,
        hasil: auth.memenuhiSyaratMentor,
      ),
    );
    if (!mounted) return;
    setState(() {
      _memeriksa = false;
      if (lolos != null) {
        _tahap = lolos ? _Tahap.pilih : _Tahap.tidakMemenuhi;
      }
    });
    if (lolos == null) return;
    // 9-R8: tahap baru dibaca dari atas (judul besar terbuka lagi).
    if (_gulir.hasClients) _gulir.jumpTo(0);
  }

  /// 9-R6 (V1): tombol "Ajukan" tahap 2 & mode kelola. Belum memilih mata
  /// kuliah atau (tahap 2) belum menyetujui S&K → galat di tempatnya.
  void _cobaAjukan(List<String> urutan) {
    if (_terkirim) return;
    final perluSk = !_kelola && !_setujuSk;
    if (_dipilih.isEmpty || perluSk) {
      setState(() {
        _sudahAjukan = true;
        if (perluSk && !_skTerbuka) {
          _skTerbuka = true;
          _versiSk++;
        }
      });
      gulirKeGalatPertama(context);
      return;
    }
    _kelola ? _ajukanTambahan(urutan) : _ajukan(urutan);
  }

  /// 7-R3: mengajukan mata kuliah tambahan (mode kelola), lalu kembali.
  Future<void> _ajukanTambahan(List<String> urutan) {
    final mataKuliah = [
      for (final mk in urutan)
        if (_dipilih.contains(mk)) mk,
    ];
    return _tutupSetelahAjukan(
      context.read<AuthProvider>().ajukanTambahanMentor(mataKuliah),
      ProfilStrings.tambahanDikirim,
    );
  }

  /// 9-R8: pengajuan terkirim → centang di tombolnya (9-R10) + getar berhasil
  /// (dilewati bila gerak dikurangi), lalu halaman ditutup dan SnackBar tampil
  /// di layar asal. Messenger diambil sebelum halaman ditutup.
  Future<void> _tutupSetelahAjukan(bool berhasil, String pesan) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    if (berhasil) {
      _terkirim = true;
      AppHaptik.berhasil();
      await _tombol.currentState?.sukses();
      if (!mounted) return;
    }
    navigator.pop(berhasil);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  /// 7-R3: melepas mata kuliah terverifikasi. Bila masih memandu sirkel
  /// mendatang mata kuliah itu, cukup dialog penjelasan tanpa melepas.
  Future<void> _lepas(String mk) async {
    final auth = context.read<AuthProvider>();
    if (auth.masihMemandu(mk)) {
      await _infoTidakBisaLepas(mk);
      return;
    }
    final scheme = Theme.of(context).colorScheme;
    // P14: AlertDialog konfirmasi; aksi yang menghapus berwarna error.
    final ya = await tampilkanDialog<bool>(
      context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(ProfilStrings.lepasJudul(mk)),
        content: const Text(ProfilStrings.lepasIsi),
        actions: [
          KetukMengecil(
            child: TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(ProfilStrings.batal),
            ),
          ),
          KetukMengecil(
            child: TextButton(
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(ProfilStrings.lepas),
            ),
          ),
        ],
      ),
    );
    if (ya != true || !mounted) return;
    final hasil = auth.lepasMataKuliahMentor(mk);
    if (hasil == HasilLepasMataKuliah.masihMemandu) {
      await _infoTidakBisaLepas(mk);
      return;
    }
    if (hasil != HasilLepasMataKuliah.berhasil || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(ProfilStrings.dilepas(mk))));
  }

  Future<void> _infoTidakBisaLepas(String mk) => tampilkanDialog<void>(
    context,
    builder: (dialogContext) => AlertDialog(
      scrollable: true,
      icon: const Icon(Icons.info_outline),
      title: Text(ProfilStrings.tidakBisaLepasJudul(mk)),
      content: const Text(ProfilStrings.tidakBisaLepasIsi),
      actions: [
        KetukMengecil(
          child: TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(ProfilStrings.mengerti),
          ),
        ),
      ],
    ),
  );

  Future<void> _ajukan(List<String> urutan) {
    // Urutan pengajuan mengikuti urutan transkrip, bukan urutan centang.
    final mataKuliah = [
      for (final mk in urutan)
        if (_dipilih.contains(mk)) mk,
    ];
    return _tutupSetelahAjukan(
      context.read<AuthProvider>().ajukanMentor(mataKuliah),
      ProfilStrings.pengajuanDikirim,
    );
  }

  @override
  Widget build(BuildContext context) => LingkupPintasan(
    hitung: _pintasan,
    jalankan: _jalankanPintasan,
    child: _halaman(context),
  );

  Widget _halaman(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final akademik = auth.akademik;

    // Semua mata kuliah di transkrip diperiksa dengan aturan yang sama di
    // DummyData, jadi alasan di layar selalu sama dengan keputusan pengajuan.
    final terverifikasi = auth.mataKuliahTerverifikasi;
    // 7-R3: di mode kelola, yang menunggu tinjauan juga tidak bisa dipilih lagi.
    final menunggu = _kelola ? auth.mataKuliahMenunggu : const <String>[];
    final syarat = {
      for (final mk in akademik.transkrip.keys)
        if (!terverifikasi.contains(mk) && !menunggu.contains(mk))
          mk: DummyData.cekSyaratMentor(mk),
    };
    final lolos = [
      for (final e in syarat.entries)
        if (e.value.lolos) e.key,
    ];

    final (judul, isi, tombol) = switch (_tahap) {
      // 7-R3: mode kelola mentor (tanpa tahap 1 & verifikasi ulang).
      _ when _kelola => (
        ProfilStrings.kelolaMataKuliah,
        _tahapKelola(context, terverifikasi, menunggu, syarat),
        // Nonaktif hanya bila tidak ada mata kuliah yang bisa ditambahkan.
        _tombolAjukan(context, lolos),
      ),
      _Tahap.data => (
        ProfilStrings.pengajuanJudul,
        _tahapData(context, akademik),
        TombolProses(
          key: _tombol,
          label: ProfilStrings.kirimData,
          memproses: _memeriksa,
          onPressed: _kirimData,
        ),
      ),
      _Tahap.tidakMemenuhi => (
        ProfilStrings.hasilJudul,
        _tahapTidakMemenuhi(context, akademik),
        _aksiTidakMemenuhi(context),
      ),
      _Tahap.pilih => (
        ProfilStrings.pilihJudul,
        _tahapPilih(context, terverifikasi, syarat),
        // Nonaktif hanya bila tidak ada mata kuliah yang bisa dipilih.
        _tombolAjukan(context, lolos),
      ),
    };

    return Scaffold(
      // 9-R8: judul besar ala iOS; isi tergulir di belakang bar aksi kaca.
      extendBody: true,
      body: CustomScrollView(
        controller: _gulir,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverJudulBesar(judul: judul),
          SliverSafeArea(
            top: false,
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  // P7: konten dibatasi 560 px dan ditengahkan di layar lebar.
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.maxContentWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.pagePadding,
                      AppSizes.s,
                      AppSizes.pagePadding,
                      AppSizes.pagePadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 8-R3: indikator tahap pil "1 / 2" (mode kelola tanpa
                        // tahap). 9-R23: halaman hasil bukan sebuah tahap.
                        if (!_kelola && _tahap != _Tahap.tidakMemenuhi) ...[
                          _IndikatorTahap(ke: _tahap == _Tahap.pilih ? 2 : 1),
                          const SizedBox(height: AppSizes.m),
                        ],
                        _transisiTahap(context, isi),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      // 6-R6: bar aksi bawah bersama (susunan & padding sama dengan Detail).
      bottomNavigationBar: BarAksiBawah(child: tombol),
    );
  }

  /// 9-R8: pindah tahap dengan sumbu mendatar bersama: tahap berikutnya masuk
  /// dari kanan sambil memudar, tahap lama keluar ke kiri.
  /// Dasar: Apple HIG — kontinuitas ruang: maju selalu datang dari kanan.
  Widget _transisiTahap(BuildContext context, Widget isi) => AnimatedSwitcher(
    duration: AppMotion.durasi(context, AppMotion.panjang),
    switchInCurve: AppMotion.kurvaMelambat,
    switchOutCurve: AppMotion.kurva,
    layoutBuilder: (sekarang, sebelumnya) => Stack(
      alignment: Alignment.topCenter,
      children: [...sebelumnya, ?sekarang],
    ),
    transitionBuilder: (child, animasi) {
      final masuk = child.key == ValueKey(_tahap);
      return FadeTransition(
        opacity: animasi,
        child: SlideTransition(
          position: Tween(
            begin: Offset(masuk ? _porsiGeserTahap : -_porsiGeserTahap, 0),
            end: Offset.zero,
          ).animate(animasi),
          child: child,
        ),
      );
    },
    child: KeyedSubtree(key: ValueKey(_tahap), child: isi),
  );

  /// Jarak geser tahap terhadap lebar isinya.
  static const _porsiGeserTahap = 0.3;

  String get _teksAjukan => _dipilih.isEmpty
      ? ProfilStrings.ajukan
      : ProfilStrings.ajukanJumlah(_dipilih.length);

  /// 9-R10: "Ajukan" menyusut lalu bercentang setelah terkirim.
  Widget _tombolAjukan(BuildContext context, List<String> lolos) =>
      TombolProses(
        key: _tombol,
        label: _teksAjukan,
        isi: _labelAjukan(context),
        onPressed: lolos.isEmpty ? null : () => _cobaAjukan(lolos),
      );

  /// Umpan balik: label "Ajukan N mata kuliah" berganti (geser + fade).
  Widget _labelAjukan(BuildContext context) {
    return AnimatedSwitcher(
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
      child: Text(_teksAjukan, key: ValueKey(_dipilih.length)),
    );
  }

  // ---------------- Tahap 1 ----------------

  Widget _tahapData(BuildContext context, DataAkademik akademik) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final adaNilai = akademik.transkrip.isNotEmpty;

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Ringkasan akademik otomatis dari SIAKAD (hanya-baca).
          // 8-R3: setiap bagian form dalam kartu bersudut 24.
          _KartuBagian(
            judul: ProfilStrings.bagianAkademik,
            ikon: Icons.school_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _BarisData(ProfilStrings.labelProdi, akademik.prodi),
                _BarisData(ProfilStrings.labelAngkatan, '${akademik.angkatan}'),
                // 7.5b: semester 9–14 → "Tingkat akhir".
                _BarisData(
                  ProfilStrings.labelSemester,
                  akademik.tingkatAkhir
                      ? AppStrings.tingkatAkhir
                      : '${akademik.semester}',
                ),
                _BarisData(
                  ProfilStrings.labelIpk,
                  adaNilai
                      ? ProfilStrings.angkaIpk(akademik.ipk)
                      : ProfilStrings.tandaKosong,
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  ProfilStrings.dataAkademik,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.m),

          // P11: FilterChip hari (pilih banyak) + dua TimePicker.
          _KartuBagian(
            key: _kunciIsian[IsianPengajuan.hari],
            judul: ProfilStrings.bagianKetersediaan,
            ikon: Icons.event_available_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSizes.s,
                  runSpacing: AppSizes.s,
                  children: [
                    for (final (i, label) in ProfilStrings.namaHari.indexed)
                      KetukMengecil(
                        child: FilterChip(
                          label: Text(label),
                          selected: _hari.contains(DateTime.monday + i),
                          onSelected: (pilih) => setState(() {
                            if (pilih) {
                              _hari.add(DateTime.monday + i);
                            } else {
                              _hari.remove(DateTime.monday + i);
                            }
                          }),
                        ),
                      ),
                  ],
                ),
                if (_hari.isEmpty && _sudahKirimData)
                  const TeksGalat(ProfilStrings.pilihHari)
                else if (_hari.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSizes.xs),
                    child: Text(
                      ProfilStrings.pilihHari,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSizes.m),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _KolomJam(
                        label: ProfilStrings.jamMulai,
                        nilai: _formatJam(_mulai),
                        onTap: () => _pilihJam(mulai: true),
                      ),
                    ),
                    const SizedBox(width: AppSizes.m),
                    Expanded(
                      child: _KolomJam(
                        label: ProfilStrings.jamSelesai,
                        nilai: _formatJam(_selesai),
                        errorText: _jamValid
                            ? null
                            : ProfilStrings.jamTidakValid,
                        onTap: () => _pilihJam(mulai: false),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.m),

          // P11: Radio mode (9-R8): satu dari tiga kartu, masing-masing dengan
          // keterangan singkat. Dasar: kesesuaian kontrol — pilihan tunggal
          // memakai tombol radio, bukan segmen bercentang ganda.
          _KartuBagian(
            judul: ProfilStrings.bagianMode,
            ikon: Icons.devices_outlined,
            child: RadioGroup<ModeMengajar>(
              groupValue: _mode,
              onChanged: (mode) {
                if (mode != null) setState(() => _mode = mode);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSizes.s,
                children: [
                  for (final (mode, ikon, judul, ket) in _pilihanMode)
                    _KartuMode(
                      mode: mode,
                      ikon: ikon,
                      judul: judul,
                      keterangan: ket,
                      terpilih: _mode == mode,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.m),

          // Kolom alasan sudah berlabel, jadi kartunya tanpa judul.
          _KartuBagian(
            child: AppTextField(
              key: _kunciIsian[IsianPengajuan.alasan],
              label: ProfilStrings.labelAlasan,
              icon: Icons.edit_note,
              controller: _alasan,
              minLines: 3,
              maxLines: 6,
              maxLength: PengajuanMentorScreen.panjangMaksAlasan,
              // 9-R6 (V2): aturan panjang terlihat sejak awal.
              helperText: ProfilStrings.alasanBantuan(
                PengajuanMentorScreen.panjangMinAlasan,
              ),
              validator: _validasiAlasan,
            ),
          ),
          const SizedBox(height: AppSizes.m),

          _KartuBagian(
            key: _kunciIsian[IsianPengajuan.transkrip],
            judul: ProfilStrings.bagianTranskrip,
            ikon: Icons.description_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _unggahan(context, akademik.nim),
                if (_galatTranskrip case final galat?) TeksGalat(galat),
                const SizedBox(height: AppSizes.s),
                // P11: Checkbox persetujuan.
                CentangWajib(
                  key: _kunciIsian[IsianPengajuan.setujuData],
                  nilai: _setujuData,
                  judul: const Text(ProfilStrings.setujuData),
                  galat: _sudahKirimData && !_setujuData
                      ? ProfilStrings.setujuDataWajib
                      : null,
                  onChanged: (v) => setState(() => _setujuData = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Tombol unggah → bilah progres → status "`transkrip_<nim>.pdf` terunggah".
  Widget _unggahan(BuildContext context, String nim) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return AnimatedBuilder(
      animation: _unggah,
      builder: (context, _) {
        if (_unggah.isAnimating) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(ProfilStrings.mengunggah, style: text.bodyMedium),
              const SizedBox(height: AppSizes.s),
              LinearProgressIndicator(value: _unggah.value),
            ],
          );
        }
        if (_terunggah) {
          return Row(
            children: [
              Icon(Icons.check_circle, color: scheme.primary),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Text(
                  ProfilStrings.transkripTerunggah(
                    ProfilStrings.namaTranskrip(nim),
                  ),
                  style: text.bodyMedium,
                ),
              ),
              KetukMengecil(
                child: TextButton(
                  onPressed: _unggahTranskrip,
                  child: const Text(ProfilStrings.ganti),
                ),
              ),
            ],
          );
        }
        return Align(
          alignment: Alignment.centerLeft,
          child: KetukMengecil(
            child: OutlinedButton.icon(
              onPressed: _unggahTranskrip,
              icon: const Icon(Icons.upload_file),
              label: const Text(ProfilStrings.unggahTranskrip),
            ),
          ),
        );
      },
    );
  }

  // ---------------- Hasil: tidak memenuhi ----------------

  Widget _tahapTidakMemenuhi(BuildContext context, DataAkademik akademik) {
    final text = Theme.of(context).textTheme;
    final syarat = PengajuanMentorScreen.daftarSyarat(akademik);

    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.m),
      child: EmptyState(
        ikon: Icons.school_outlined,
        title: ProfilStrings.belumMemenuhiJudul,
        action: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSizes.m,
          children: [
            _KartuBagian(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final s in syarat)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSizes.xs,
                      ),
                      child: Row(
                        children: [
                          CentangBulat(terpenuhi: s.terpenuhi),
                          const SizedBox(width: AppSizes.sm),
                          Expanded(child: Text(s.teks, style: text.bodyMedium)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            // Penutup satu kalimat: kapan pengguna bisa mencoba lagi.
            Text(
              syarat.first.penutup,
              textAlign: TextAlign.center,
              style: text.titleSmall,
            ),
          ],
        ),
      ),
    );
  }

  /// 9-R23: jalan keluar dari halaman hasil: kembali, atau mencari sirkel untuk
  /// diikuti dulu.
  Widget _aksiTidakMemenuhi(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSizes.xs,
    children: [
      KetukMengecil(
        child: FilledButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(ProfilStrings.kembali),
        ),
      ),
      KetukMengecil(
        child: TextButton(
          onPressed: () => MainShell.kembaliKeShell(
            context,
            (shell) => shell.bukaJelajah(),
            tabCadangan: MainShell.tabJelajah,
          ),
          child: const Text(AppStrings.cariSirkel),
        ),
      ),
    ],
  );

  // ---------------- Tahap 2 ----------------

  Widget _tahapPilih(
    BuildContext context,
    List<String> terverifikasi,
    Map<String, SyaratMentor> syarat,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final lolos = {
      for (final e in syarat.entries)
        if (e.value.lolos) e.key: e.value,
    };
    final gagal = {
      for (final e in syarat.entries)
        if (!e.value.lolos) e.key: e.value,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 8-R3: daftar mata kuliah dalam satu kartu; centang berbentuk bulat.
        _KartuBagian(
          key: _kunciIsian[IsianPengajuan.mataKuliah],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                lolos.isEmpty && terverifikasi.isEmpty
                    ? ProfilStrings.tanpaNilaiCukup
                    : ProfilStrings.syaratNilai,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (_galatPilihan case final galat?) TeksGalat(galat),
              const SizedBox(height: AppSizes.s),
              // Sudah terverifikasi: tercentang dan tidak bisa dipilih lagi.
              for (final mk in terverifikasi)
                KetukMengecil(
                  child: CheckboxListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.s,
                    ),
                    checkboxShape: const CircleBorder(),
                    value: true,
                    onChanged: null,
                    title: Text(mk),
                    // Label status bersama: Terverifikasi (ikon verified).
                    subtitle: const Align(
                      alignment: Alignment.centerLeft,
                      child: LabelStatus(JenisStatus.terverifikasi),
                    ),
                  ),
                ),
              // P11: CheckboxListTile untuk mata kuliah yang lolos (A/A-).
              for (final MapEntry(key: mk, value: s) in lolos.entries)
                _barisPilihan(context, mk, s),
            ],
          ),
        ),
        // Yang belum lolos dikumpulkan dalam satu bagian tertutup.
        if (gagal.isNotEmpty) ...[
          const SizedBox(height: AppSizes.sm),
          _bagianBelumMemenuhi(gagal),
        ],
        const SizedBox(height: AppSizes.m),

        // 9-R6: centang persetujuan berada di dalam kartu S&K.
        _kartuSk(context, denganCentang: true),
        const SizedBox(height: AppSizes.m),

        // 8-R3: manfaat mentor sebagai baris berikon dalam lingkaran
        // aksenContainer. Dasar: Self-Determination Theory (kompeten) —
        // manfaat nyata ditulis singkat, pilihan tetap di pengguna.
        const _KartuBagian(
          judul: ProfilStrings.manfaatMentor,
          ikon: Icons.volunteer_activism_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Manfaat(
                ikon: Icons.workspace_premium_outlined,
                teks: ProfilStrings.manfaatSertifikat,
              ),
              _Manfaat(ikon: Icons.schedule, teks: ProfilStrings.manfaatJam),
              _Manfaat(
                ikon: Icons.star_outline,
                teks: ProfilStrings.manfaatRating,
              ),
              _Manfaat(
                ikon: Icons.event_available_outlined,
                teks: ProfilStrings.manfaatJadwal,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 9-R6 (V1): galat di atas daftar mata kuliah bila belum ada yang dipilih.
  String? get _galatPilihan => _sudahAjukan && _dipilih.isEmpty
      ? ProfilStrings.pilihMataKuliahWajib
      : null;

  /// Satu mata kuliah yang bisa dipilih (CheckboxListTile + latar lembut saat
  /// dicentang). Dipakai tahap 2 dan mode kelola.
  Widget _barisPilihan(BuildContext context, String mk, SyaratMentor s) {
    final scheme = Theme.of(context).colorScheme;
    // Umpan balik: baris yang dicentang diberi latar lembut.
    return AnimatedContainer(
      duration: AppMotion.durasi(context, AppMotion.sedang),
      curve: AppMotion.kurva,
      decoration: BoxDecoration(
        color: _dipilih.contains(mk)
            ? scheme.secondaryContainer
            : scheme.secondaryContainer.withValues(alpha: 0),
        borderRadius: BorderRadius.circular(AppSizes.radiusInput),
      ),
      // Material transparan agar efek ketuk tetap terlihat di atas latar.
      child: Material(
        type: MaterialType.transparency,
        child: KetukMengecil(
          child: CheckboxListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSizes.s),
            // 8-R3: centang bulat (sama dengan daftar syarat).
            checkboxShape: const CircleBorder(),
            value: _dipilih.contains(mk),
            title: Text(mk),
            subtitle: Text(s.alasan),
            onChanged: (pilih) => setState(() {
              if (pilih ?? false) {
                _dipilih.add(mk);
              } else {
                _dipilih.remove(mk);
              }
            }),
          ),
        ),
      ),
    );
  }

  /// 9-R6: opasitas garis tepi kartu "belum memenuhi syarat".
  static const _opasitasTepiGagal = 0.4;

  /// Mata kuliah yang belum memenuhi syarat, dalam ExpansionTile tertutup.
  /// 9-R6: beraksen merah lembut (ikon, judul, garis tepi tipis) agar terbedakan
  /// dari mata kuliah yang bisa dipilih.
  Widget _bagianBelumMemenuhi(Map<String, SyaratMentor> gagal) {
    final scheme = Theme.of(context).colorScheme;
    return KartuKaca(
      shape: context.kacaIsi.bentuk(
        AppSizes.radiusM,
        BorderSide(color: scheme.error.withValues(alpha: _opasitasTepiGagal)),
      ),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: scheme.error,
        collapsedIconColor: scheme.error,
        leading: Icon(Icons.block, color: scheme.error),
        title: Text(
          ProfilStrings.belumMemenuhiJumlah(gagal.length),
          style: TextStyle(color: scheme.error),
        ),
        children: [
          for (final MapEntry(key: mk, value: s) in gagal.entries)
            ListTile(dense: true, title: Text(mk), subtitle: Text(s.alasan)),
        ],
      ),
    );
  }

  /// Syarat & ketentuan mentor dalam ExpansionTile yang terbuka sejak awal.
  /// 9-R6: beraksen kuning lembut + label "Wajib dibaca". [denganCentang] =
  /// centang persetujuan di bawah poin-poin (tahap 2); mode kelola hanya dibaca.
  /// Dasar: Von Restorff — bagian yang mengikat dibedakan dari kartu lain.
  Widget _kartuSk(BuildContext context, {bool denganCentang = false}) {
    final warna = context.warna;
    final text = Theme.of(context).textTheme
        .apply(bodyColor: warna.onAksenContainer);
    return KartuKaca(
      ragam: RagamKaca.warna,
      color: context.kacaIsi.berwarna(warna.aksenContainer),
      child: ExpansionTile(
        key: ValueKey('sk-$_versiSk'),
        initiallyExpanded: true,
        onExpansionChanged: (terbuka) => _skTerbuka = terbuka,
        shape: const Border(),
        collapsedShape: const Border(),
        textColor: warna.onAksenContainer,
        collapsedTextColor: warna.onAksenContainer,
        iconColor: warna.onAksenContainer,
        collapsedIconColor: warna.onAksenContainer,
        leading: const Icon(Icons.rule),
        title: Wrap(
          spacing: AppSizes.s,
          runSpacing: AppSizes.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(ProfilStrings.skJudul),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.s,
                vertical: AppSizes.xs / 2,
              ),
              decoration: ShapeDecoration(
                color: warna.onAksenContainer,
                shape: const StadiumBorder(),
              ),
              child: Text(
                ProfilStrings.skWajibDibaca,
                style: text.labelMedium?.copyWith(color: warna.aksenContainer),
              ),
            ),
          ],
        ),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSizes.m,
          0,
          AppSizes.m,
          AppSizes.m,
        ),
        children: [
          for (final (i, poin) in ProfilStrings.syaratKetentuan.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: AppSizes.l,
                    child: Text('${i + 1}.', style: text.bodyMedium),
                  ),
                  Expanded(child: Text(poin, style: text.bodyMedium)),
                ],
              ),
            ),
          if (denganCentang)
            CentangWajib(
              key: _kunciIsian[IsianPengajuan.setujuSk],
              nilai: _setujuSk,
              judul: Text(ProfilStrings.setujuSk, style: text.bodyLarge),
              galat: _sudahAjukan && !_setujuSk
                  ? ProfilStrings.setujuSkWajib
                  : null,
              onChanged: (v) => setState(() => _setujuSk = v),
            ),
        ],
      ),
    );
  }

  // ---------------- Mode kelola (7-R3) ----------------

  /// a. mata kuliah yang dibimbing (Terverifikasi + Lepas / Sedang ditinjau),
  /// b. mata kuliah yang bisa ditambahkan (+ yang belum memenuhi, tertutup),
  /// c. syarat & ketentuan untuk dibaca (sudah disetujui saat pengajuan pertama).
  Widget _tahapKelola(
    BuildContext context,
    List<String> terverifikasi,
    List<String> menunggu,
    Map<String, SyaratMentor> syarat,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final lolos = {
      for (final e in syarat.entries)
        if (e.value.lolos) e.key: e.value,
    };
    final gagal = {
      for (final e in syarat.entries)
        if (!e.value.lolos) e.key: e.value,
    };
    const padding = EdgeInsets.symmetric(horizontal: AppSizes.s);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 8-R3: bagian mode kelola dalam kartu, sama dengan pengajuan.
        _KartuBagian(
          judul: ProfilStrings.bagianDibimbing,
          ikon: Icons.verified_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (terverifikasi.isEmpty && menunggu.isEmpty)
                Text(
                  ProfilStrings.belumAdaBimbingan,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              for (final mk in terverifikasi)
                ListTile(
                  contentPadding: padding,
                  title: Text(mk),
                  subtitle: const Align(
                    alignment: Alignment.centerLeft,
                    child: LabelStatus(JenisStatus.terverifikasi),
                  ),
                  trailing: KetukMengecil(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: scheme.error,
                      ),
                      onPressed: () => _lepas(mk),
                      child: const Text(ProfilStrings.lepas),
                    ),
                  ),
                ),
              for (final (i, mk) in menunggu.indexed)
                ListTile(
                  contentPadding: padding,
                  title: Text(mk),
                  subtitle: Align(
                    alignment: Alignment.centerLeft,
                    // 9-C15: hanya jam pasir pertama yang bergerak.
                    child: LabelStatus(JenisStatus.menunggu, diam: i > 0),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.m),

        _KartuBagian(
          judul: ProfilStrings.bagianBisaDitambah,
          ikon: Icons.add_circle_outline,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (lolos.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSizes.s),
                  child: EmptyState(
                    ringkas: true,
                    title: ProfilStrings.tidakAdaTambahanJudul,
                    message: ProfilStrings.tidakAdaTambahanPesan,
                  ),
                )
              else ...[
                Text(
                  ProfilStrings.syaratNilai,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (_galatPilihan case final galat?) TeksGalat(galat),
                const SizedBox(height: AppSizes.s),
                for (final MapEntry(key: mk, value: s) in lolos.entries)
                  _barisPilihan(context, mk, s),
              ],
            ],
          ),
        ),
        if (gagal.isNotEmpty) ...[
          const SizedBox(height: AppSizes.sm),
          _bagianBelumMemenuhi(gagal),
        ],
        const SizedBox(height: AppSizes.m),
        _kartuSk(context),
      ],
    );
  }
}

/// Dialog proses "Memeriksa data…" ([DialogProses], 9-C17).
/// Tidak bisa ditutup; setelah [lama] menutup dirinya dengan hasil [hasil].
class _DialogVerifikasi extends StatefulWidget {
  const _DialogVerifikasi({required this.lama, required this.hasil});

  final Duration lama;
  final bool Function() hasil;

  @override
  State<_DialogVerifikasi> createState() => _DialogVerifikasiState();
}

class _DialogVerifikasiState extends State<_DialogVerifikasi> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.lama, () {
      if (mounted) Navigator.of(context).pop(widget.hasil());
    });
  }

  @override
  Widget build(BuildContext context) {
    return const PopScope(
      canPop: false,
      child: DialogProses(teks: ProfilStrings.memeriksaData),
    );
  }
}

/// 8-R3: satu bagian form dalam kartu bersudut 24 (CardTheme): judul
/// titleMedium ExtraBold dengan ikon kecil (opsional), lalu isinya.
class _KartuBagian extends StatelessWidget {
  const _KartuBagian({super.key, this.judul, this.ikon, required this.child});

  final String? judul;
  final IconData? ikon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final judulBagian = judul;
    final ikonBagian = ikon;
    return KartuKaca(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (judulBagian != null) ...[
              Row(
                children: [
                  if (ikonBagian != null) ...[
                    Icon(ikonBagian, size: AppSizes.l, color: scheme.primary),
                    const SizedBox(width: AppSizes.s),
                  ],
                  Expanded(
                    child: Text(
                      judulBagian,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.sm),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

/// 8-R3: indikator tahap pengajuan — pil "1 / 2" dan dua ruas; ruas sampai
/// tahap aktif berwarna primary (Dasar: goal-gradient — sisa langkah terlihat).
class _IndikatorTahap extends StatelessWidget {
  const _IndikatorTahap({required this.ke});

  final int ke;

  static const _total = 2;
  static const _tinggiRuas = 6.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Semantics(
      label: ProfilStrings.tahapSemantik(ke, _total),
      excludeSemantics: true,
      child: Row(
        key: PengajuanMentorScreen.kunciIndikatorTahap,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.sm,
              vertical: AppSizes.xs,
            ),
            decoration: ShapeDecoration(
              color: scheme.primary,
              shape: const StadiumBorder(),
            ),
            child: Text(
              ProfilStrings.tahapKe(ke, _total),
              style: text.labelLarge?.copyWith(
                color: scheme.onPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          for (var i = 1; i <= _total; i++) ...[
            if (i > 1) const SizedBox(width: AppSizes.xs),
            Expanded(
              // Umpan balik: ruas tahap yang baru dicapai mengisi dari kiri
              // (9-R10); ruas sebelumnya sudah penuh.
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: i < ke ? 1 : 0, end: i <= ke ? 1 : 0),
                duration: AppMotion.durasi(context, AppMotion.lamaMembal),
                curve: AppMotion.kurva,
                builder: (context, isi, terisi) => Container(
                  height: _tinggiRuas,
                  alignment: Alignment.centerLeft,
                  decoration: ShapeDecoration(
                    color: scheme.surfaceContainerHighest,
                    shape: const StadiumBorder(),
                  ),
                  child: FractionallySizedBox(
                    widthFactor: isi,
                    heightFactor: 1,
                    child: terisi,
                  ),
                ),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: scheme.primary,
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 8-R3: centang bulat untuk daftar syarat — terpenuhi = lingkaran primary
/// berisi centang, belum = lingkaran bergaris outline.
class CentangBulat extends StatelessWidget {
  const CentangBulat({super.key, required this.terpenuhi});

  final bool terpenuhi;

  static const _ukuran = 24.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: terpenuhi
          ? ProfilStrings.syaratTerpenuhi
          : ProfilStrings.syaratBelumTerpenuhi,
      child: Container(
        width: _ukuran,
        height: _ukuran,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: terpenuhi ? scheme.primary : scheme.errorContainer,
        ),
        child: Icon(
          terpenuhi ? Icons.check : Icons.close,
          size: AppSizes.iconS,
          color: terpenuhi ? scheme.onPrimary : scheme.onErrorContainer,
        ),
      ),
    );
  }
}

/// 9-R8: satu pilihan mode sebagai kartu bertombol radio: ikon, nama, dan
/// keterangan singkat. Terpilih = latar secondaryContainer + garis primary.
/// Kelompok & semantics radio dari RadioGroup di atasnya.
class _KartuMode extends StatelessWidget {
  const _KartuMode({
    required this.mode,
    required this.ikon,
    required this.judul,
    required this.keterangan,
    required this.terpilih,
  });

  final ModeMengajar mode;
  final IconData ikon;
  final String judul;
  final String keterangan;
  final bool terpilih;

  static const _tebalGaris = 1.5;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sudut = BorderRadius.circular(AppSizes.radiusInput);
    return KetukMengecil(
      child: AnimatedContainer(
        duration: AppMotion.durasi(context, AppMotion.pendek),
        curve: AppMotion.kurva,
        decoration: BoxDecoration(
          color: terpilih
              ? scheme.secondaryContainer
              : scheme.secondaryContainer.withValues(alpha: 0),
          borderRadius: sudut,
          border: Border.all(
            color: terpilih ? scheme.primary : scheme.outlineVariant,
            width: _tebalGaris,
          ),
        ),
        // Material transparan agar lapisan tekan terlihat di atas latar.
        child: Material(
          type: MaterialType.transparency,
          child: RadioListTile<ModeMengajar>(
            value: mode,
            shape: RoundedRectangleBorder(borderRadius: sudut),
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSizes.sm),
            controlAffinity: ListTileControlAffinity.trailing,
            secondary: Icon(ikon),
            title: Text(judul),
            subtitle: Text(keterangan),
          ),
        ),
      ),
    );
  }
}

/// Satu baris data hanya-baca: label di kolom kiri selebar [_lebarLabel],
/// nilai di kolom kanan. 9-R8: semua nilai rata kiri di kolom yang sama, jadi
/// nilai panjang ("Teknik Informatika") terlipat sejajar dengan yang pendek.
class _BarisData extends StatelessWidget {
  const _BarisData(this.label, this.nilai);

  final String label;
  final String nilai;

  /// Lebar kolom label pada skala teks 1,0 (label terpanjang: "Program
  /// studi"); ikut skala teks pengguna.
  static const _lebarLabel = 112.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: MediaQuery.textScalerOf(context).scale(_lebarLabel),
            child: Text(
              label,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: AppSizes.m),
          Expanded(child: Text(nilai, style: text.titleSmall)),
        ],
      ),
    );
  }
}

/// Kolom jam bergaya input outlined (ikon jam di depan); ketuk membuka TimePicker.
class _KolomJam extends StatelessWidget {
  const _KolomJam({
    required this.label,
    required this.nilai,
    required this.onTap,
    this.errorText,
  });

  final String label;
  final String nilai;
  final VoidCallback onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    // 9-R8: kolom yang membuka dialog → mengecil sekilas saat ditekan.
    return KetukMengecil(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusInput),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: const Icon(Icons.schedule),
            errorText: errorText,
            errorMaxLines: 2,
          ),
          child: Text(nilai, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ),
    );
  }
}

/// Satu poin benefit: ikon dalam lingkaran + teks pendek.
class _Manfaat extends StatelessWidget {
  const _Manfaat({required this.ikon, required this.teks});

  final IconData ikon;
  final String teks;

  static const _ukuranLingkaran = 36.0;

  @override
  Widget build(BuildContext context) {
    final warna = context.warna;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
      child: Row(
        children: [
          // 8-R3: ikon dalam lingkaran aksenContainer (kuning lembut logo).
          Container(
            width: _ukuranLingkaran,
            height: _ukuranLingkaran,
            decoration: BoxDecoration(
              color: warna.aksenContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(ikon, size: AppSizes.l, color: warna.onAksenContainer),
          ),
          const SizedBox(width: AppSizes.sm),
          Expanded(
            child: Text(teks, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
