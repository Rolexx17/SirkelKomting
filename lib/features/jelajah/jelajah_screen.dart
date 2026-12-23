import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import '../../core/utils/responsive.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/dummy/kurikulum_data.dart';
import '../../data/models/app_user.dart';
import '../../data/models/sirkel.dart';
import '../../data/util/waktu_data.dart';
import '../../shared/widgets/alas_kaca.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/judul_besar.dart';
import '../../shared/widgets/kaca_buram.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/kendali_maskot.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/lingkup_pintasan.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/pegas_terpilih.dart';
import '../../shared/widgets/reaksi_gulir.dart';
import '../../shared/widgets/reaksi_maskot.dart';
import '../../shared/widgets/sirkel_card.dart';
import '../../shared/widgets/sliver_daftar_kartu.dart';
import '../../shared/widgets/tarik_segarkan.dart';
import '../../shared/widgets/ukuran_halus.dart';
import '../../state/auth_provider.dart';
import '../../state/notifikasi_provider.dart';
import '../../state/sirkel_provider.dart';
import '../buat_sirkel/buka_buat_sirkel.dart';
import '../maskot/jalankan_pintasan.dart';
import '../maskot/pintasan_maskot.dart';
import '../shell/main_shell.dart';
import '../sirkel/detail_sirkel_screen.dart';
import '../sirkel/sirkel_layout.dart';
import '../sirkel/sirkel_strings.dart';
import '../tur/tur_kunci.dart';
import 'aksi_mata_kuliah.dart';
import 'filter_sheet.dart';
import 'jelajah_strings.dart';
import 'menu_pilihan.dart';

/// 9-J1: kode mata kuliah per nama (huruf kecil), dari kurikulum semua prodi.
/// Nama yang sama di beberapa prodi punya beberapa kode (misalnya Basis Data).
final Map<String, List<String>> _kodePerNama = () {
  final hasil = <String, List<String>>{};
  for (final mk in KurikulumData.semua) {
    (hasil[mk.nama] ??= []).add(mk.kode.toLowerCase());
  }
  return hasil;
}();

/// 9-J1: true bila [kunci] (huruf kecil, tidak kosong) cocok dengan mata
/// kuliah, judul, nama mentor, atau kode mata kuliah sirkel [s].
bool _cocokKataKunci(Sirkel s, String kunci) =>
    s.mataKuliah.toLowerCase().contains(kunci) ||
    s.judul.toLowerCase().contains(kunci) ||
    s.mentor.nama.toLowerCase().contains(kunci) ||
    (_kodePerNama[s.mataKuliah] ?? const <String>[]).any(
      (kode) => kode.contains(kunci),
    );

/// Menyaring daftar sirkel untuk Jelajah. Dipisah dari widget agar mudah diuji.
///
/// - [sumber]: biasanya `SirkelProvider.mendatang()` (sirkel selesai tidak ikut).
/// - [kataKunci]: dicocokkan ke mata kuliah, judul, nama mentor, atau kode mata
///   kuliah (9-J1), tidak peka huruf besar/kecil.
/// - [filter]: pilihan dari chip cepat dan bottom sheet Filter. 9-J5: termasuk
///   waktu "Hari ini"/"Minggu ini" (`filter.waktu`).
/// - [hariIni]: tanggal acuan waktu cepat; bisa diisi tanggal tetap saat pengujian.
/// - `filter.urutan`: urutan hasil (jadwal terdekat, kursi terbanyak, rating mentor).
///   Bila "Paling sesuai" dan waktu cepat aktif, hasil diurutkan dari sesi terdekat.
List<Sirkel> saringSirkel(
  List<Sirkel> sumber, {
  String kataKunci = '',
  FilterSirkel filter = const FilterSirkel(),
  DateTime? hariIni,
}) {
  final kunci = kataKunci.trim().toLowerCase();
  final acuan = hariIni ?? DateTime.now();

  final hasil = sumber.where((s) {
    if (kunci.isNotEmpty && !_cocokKataKunci(s, kunci)) return false;
    return filter.cocok(s, hariIni: acuan);
  }).toList();

  // Menit dari acuan ke waktu mulai sesi: makin kecil, makin dekat.
  int menitKeSesi(Sirkel s) => s.waktuMulai.difference(acuan).inMinutes;

  // Nilai pengurut tiap sirkel: makin kecil, makin atas. null = urutan data apa adanya.
  final int Function(Sirkel)? nilaiUrut = switch (filter.urutan) {
    UrutanSirkel.relevan => filter.waktu != null ? menitKeSesi : null,
    UrutanSirkel.terdekat => menitKeSesi,
    // Dinegatifkan agar yang terbesar (kursi/rating) berada di atas.
    UrutanSirkel.kursiTerbanyak => (Sirkel s) => -s.sisaKursi,
    // Rating = rata-rata ulasan (DummyData.ratingMentor), sama dengan angka di
    // Detail Sirkel. Dikali 100 agar selisih dua desimal (4,67 vs 4,5) tetap terbaca.
    UrutanSirkel.ratingMentor => (
      Sirkel s,
    ) => -((DummyData.ratingMentor(s.mentor.id) ?? 0) * 100).round(),
  };
  if (nilaiUrut == null) return hasil;

  // Indeks asal dipakai sebagai penentu terakhir supaya sirkel dengan nilai sama
  // selalu tampil dengan urutan yang sama (List.sort tidak dijamin stabil).
  final urut =
      [
        for (var i = 0; i < hasil.length; i++)
          (sirkel: hasil[i], nilai: nilaiUrut(hasil[i]), asal: i),
      ]..sort(
        (a, b) => a.nilai != b.nilai
            ? a.nilai.compareTo(b.nilai)
            : a.asal.compareTo(b.asal),
      );
  return [for (final u in urut) u.sirkel];
}

/// Batas jumlah kata kunci yang disimpan di riwayat pencarian.
const maksRiwayatPencarian = 5;

/// Memperbarui riwayat pencarian dengan [kata] baru:
/// - spasi di awal/akhir dibuang, dan kata kosong diabaikan;
/// - kata yang sama (tidak peka huruf besar/kecil) tidak dobel, tetapi dipindah
///   ke paling atas memakai penulisan terbaru;
/// - hanya [maks] kata terbaru yang disimpan.
List<String> perbaruiRiwayat(
  List<String> lama,
  String kata, {
  int maks = maksRiwayatPencarian,
}) {
  final bersih = kata.trim();
  if (bersih.isEmpty) return List.of(lama);
  final lain = lama.where((k) => k.toLowerCase() != bersih.toLowerCase());
  return [bersih, ...lain].take(maks).toList();
}

/// Tab Jelajah: pencarian, chip filter cepat, filter lengkap, dan daftar/grid
/// sirkel yang belum selesai (dibaca dari SirkelProvider).
///
/// 9-J7: judul besar ala iOS; kolom cari dan baris chip menempel di bawah bar
/// ringkas saat digulir, sehingga pencarian & saringan selalu terjangkau.
/// Tarik ke bawah untuk menyegarkan.
class JelajahScreen extends StatefulWidget {
  const JelajahScreen({
    super.key,
    this.kataKunciAwal = '',
    this.mataKuliahAwal,
    this.krsAwal = false,
    this.hariIni,
  });

  /// Isi awal SearchBar (`MainShellState.bukaJelajah(kataKunci: ...)`).
  final String kataKunciAwal;

  /// Filter mata kuliah awal, misalnya saat kartu "Mata kuliahmu" di Beranda
  /// diketuk (7-J2). Tampil sebagai InputChip; kolom cari tetap kosong.
  final String? mataKuliahAwal;

  /// 9-E14: true = chip "KRS saya" menyala sejak awal.
  final bool krsAwal;

  /// Tanggal acuan waktu "Hari ini" & "Minggu ini". null = hari ini; diisi
  /// tanggal tetap saat test.
  final DateTime? hariIni;

  @override
  State<JelajahScreen> createState() => _JelajahScreenState();
}

class _JelajahScreenState extends State<JelajahScreen> {
  final _cari = TextEditingController();

  /// 9-J7: selama kolom cari difokuskan, tombol "Batal" tampil di sampingnya.
  final _fokusCari = FocusNode();
  FilterSirkel _filter = const FilterSirkel();

  /// 9-J5: true = FAB berteks "Buat sirkel" (daftar di posisi paling atas);
  /// false = FAB bulat "+". ValueNotifier agar hanya FAB yang dibangun ulang.
  final _fabBerteks = ValueNotifier(true);

  /// 9-J9: berapa kali tombol urutan diketuk (ikonnya berputar 180° setiap
  /// kali).
  int _putaranUrutan = 0;

  /// Jarak gulir yang masih dianggap "di puncak".
  static const _batasPuncak = AppSizes.s;

  /// Daftar digulir (vertikal) → FAB mengecil; kembali ke puncak → berteks lagi.
  /// ScrollMetricsNotification ikut dipantau: saat hasil saringan menjadi
  /// pendek, posisi kembali ke puncak tanpa ScrollNotification.
  bool _pantauGulir(Notification n) {
    final ukuran = switch (n) {
      ScrollNotification(:final metrics) => metrics,
      ScrollMetricsNotification(:final metrics) => metrics,
      _ => null,
    };
    if (ukuran != null && ukuran.axis == Axis.vertical) {
      _fabBerteks.value = ukuran.pixels <= _batasPuncak;
    }
    return false;
  }

  /// Naik setiap kali pengguna mengubah kata kunci, chip, filter, atau urutan.
  /// Dipakai sebagai key kartu agar hasil baru masuk dengan fade; 0 = belum
  /// ada perubahan, jadi saat Jelajah dibuka kartu tampil tanpa animasi.
  int _versiHasil = 0;

  /// setState untuk perubahan pilihan pengguna yang mengubah daftar hasil.
  void _ubahHasil(VoidCallback ubah) => setState(() {
    ubah();
    _versiHasil++;
  });

  @override
  void initState() {
    super.initState();
    _cari.text = widget.kataKunciAwal;
    _fokusCari.addListener(_saatFokusBerubah);
    final mataKuliah = widget.mataKuliahAwal;
    if (mataKuliah != null) {
      _filter = FilterSirkel(mataKuliah: {mataKuliah});
    }
    if (widget.krsAwal) _filter = _filter.denganKrs(true, _krs);
  }

  @override
  void dispose() {
    _cari.dispose();
    _fokusCari.dispose();
    _fabBerteks.dispose();
    super.dispose();
  }

  void _saatFokusBerubah() {
    if (mounted) setState(() {});
  }

  /// "Batal": kata kunci dikosongkan dan keyboard ditutup (pola iOS).
  void _batalCari() {
    if (_cari.text.isNotEmpty) _ubahHasil(_cari.clear);
    _fokusCari.unfocus();
  }

  /// 9-J7: tarik-untuk-segarkan → data sirkel & notifikasi dibaca ulang.
  void _segarkan() {
    context.read<SirkelProvider>().segarkan();
    context.read<NotifikasiProvider>().segarkan();
  }

  // Sumber untuk sheet Filter: sudah tersaring kata kunci, sehingga angka
  // "Tampilkan N sirkel" sama dengan hasil yang nanti tampil. Waktu tidak
  // disaring di sini karena bisa diganti di sheet (9-J5).
  List<Sirkel> get _sumberFilter => saringSirkel(
    context.read<SirkelProvider>().mendatang(),
    kataKunci: _cari.text,
  );

  Future<void> _bukaFilter() async {
    final hasil = await showFilterSheet(
      context,
      awal: _filter,
      sumber: _sumberFilter,
      hariIni: widget.hariIni,
    );
    // null = sheet ditutup tanpa menekan "Tampilkan", filter tidak berubah.
    if (hasil != null && mounted) _ubahHasil(() => _filter = hasil);
  }

  /// FAB Buat Sirkel: form hanya terbuka untuk mentor (diperiksa bukaBuatSirkel).
  /// Sirkel baru langsung terlihat karena daftar membaca SirkelProvider.
  /// 9-J9: halamannya membesar dari kotak FAB ([tombol] = context FAB).
  Future<void> _bukaBuatSirkel(BuildContext tombol) =>
      bukaBuatSirkel(context, asal: tombol, pratinjau: const _GambarFab());

  /// × pada InputChip mata kuliah: hanya mata kuliah itu yang dilepas.
  void _hapusMataKuliah(String mataKuliah) => _ubahHasil(
    () => _filter = _filter.denganMataKuliah(
      {..._filter.mataKuliah}..remove(mataKuliah),
    ),
  );

  /// "Lihat semua sirkel" / "Atur ulang filter": semua filter, chip, dan kata
  /// kunci dikosongkan (urutan tetap).
  void _aturUlangSemua() => _ubahHasil(() {
    _cari.clear();
    _filter = FilterSirkel(urutan: _filter.urutan);
  });

  /// "Lihat semua tanggal": waktu kembali ke "Kapan saja".
  void _lihatSemuaTanggal() =>
      _ubahHasil(() => _filter = _filter.denganWaktu(null));

  /// Menyimpan kata kunci saat ini ke riwayat (dipanggil saat Enter ditekan
  /// atau saat kartu hasil pencarian dibuka).
  void _catatPencarian() {
    final sirkel = context.read<SirkelProvider>();
    sirkel.aturRiwayatPencarian(
      perbaruiRiwayat(sirkel.riwayatPencarian, _cari.text),
    );
  }

  /// Mengetuk chip riwayat: kata kunci dipakai lagi dan naik ke paling atas.
  void _pakaiRiwayat(String kata) {
    _ubahHasil(() {
      _cari.text = kata;
      _catatPencarian();
    });
  }

  void _hapusRiwayat(String kata) {
    final sirkel = context.read<SirkelProvider>();
    sirkel.aturRiwayatPencarian(
      sirkel.riwayatPencarian.where((k) => k != kata).toList(),
    );
  }

  /// 9-J5: pilihan menu chip Mode & Waktu, sejajar dengan label menunya.
  /// Indeks 0 = nilai bawaan (tidak menyaring).
  static const _pilihanMode = <ModeBelajar?>[
    null,
    ModeBelajar.online,
    ModeBelajar.offline,
  ];
  static const _pilihanWaktu = <WaktuCepat?>[
    null,
    WaktuCepat.hariIni,
    WaktuCepat.mingguIni,
  ];

  void _pilihMode(int indeks) =>
      _ubahHasil(() => _filter = _filter.denganMode(_pilihanMode[indeks]));

  /// Indeks setelah [_pilihanWaktu] = tanggal dari sheet Filter, yang memang
  /// sedang aktif, jadi memilihnya tidak mengubah apa pun.
  void _pilihWaktu(int indeks) {
    if (indeks >= _pilihanWaktu.length) return;
    _ubahHasil(() => _filter = _filter.denganWaktu(_pilihanWaktu[indeks]));
  }

  void _pilihUrutan(int indeks) => _ubahHasil(
    () => _filter = _filter.denganUrutan(UrutanSirkel.values[indeks]),
  );

  /// 9-J3: chip "KRS saya" — KRS dibaca saat diketuk, jadi selalu milik
  /// pengguna yang sedang masuk.
  void _pilihKrs(bool aktif) {
    final krs = _krs;
    _ubahHasil(() => _filter = _filter.denganKrs(aktif, krs));
  }

  Set<String> get _krs => context.read<AuthProvider>().akademik.krs.toSet();

  /// 9-E14: false = daftarnya kosong; "Atur ulang filter" sudah ada di sana.
  bool _adaHasil = false;

  /// 9-E14: yang dikatakan maskot saat diketuk di Jelajah.
  PintasanMaskot _pintasan() {
    final sirkel = context.read<SirkelProvider>();
    final sekarang = DateTime.now();
    return pintasanJelajah(
      muat: hitungSirkelMuat(
        sirkel.mendatang(sekarang),
        krs: _krs,
        sekarang: sekarang,
        diikuti: sirkel.sudahGabung,
        bentrok: sirkel.cariBentrok,
      ),
      sudahDitampilkan: _filter.hanyaKrs && _filter.hanyaAdaKursi,
      bisaAturUlang:
          _adaHasil && (_filter.aktif || _cari.text.trim().isNotEmpty),
      sirkelTersimpan: sirkel.tersimpan.length,
    );
  }

  void _jalankanPintasan(TujuanPintasan tujuan) {
    switch (tujuan.jenis) {
      case JenisTujuan.tampilkanMuat:
        final krs = _krs;
        _ubahHasil(() {
          _cari.clear();
          _filter = FilterSirkel(
            hanyaAdaKursi: true,
            hanyaKrs: true,
            krs: krs,
            urutan: _filter.urutan,
          );
        });
      case JenisTujuan.aturUlangFilter:
        _aturUlangSemua();
      case _:
        jalankanTujuan(context, tujuan);
    }
  }

  @override
  Widget build(BuildContext context) => LingkupPintasan(
    hitung: _pintasan,
    jalankan: _jalankanPintasan,
    sesiTerlihat: MainShell.maybeOf(context)?.sesiDiInfo,
    daftarKartu: true,
    child: _halaman(context),
  );

  Widget _halaman(BuildContext context) {
    final sirkelProvider = context.watch<SirkelProvider>();
    // Sirkel yang sudah selesai tidak tampil di Jelajah.
    final mendatang = sirkelProvider.mendatang();
    final hasil = saringSirkel(
      mendatang,
      kataKunci: _cari.text,
      filter: _filter,
      hariIni: widget.hariIni,
    );
    _adaHasil = hasil.isNotEmpty;

    // Bila waktu cepat sendiri sudah membuat hasil kosong (misalnya malam hari
    // atau hari Minggu), tampilkan pesan khusus, bukan pesan pencarian biasa.
    final kosongKarenaWaktu =
        _filter.waktu != null &&
        saringSirkel(
          mendatang,
          filter: FilterSirkel(waktu: _filter.waktu),
          hariIni: widget.hariIni,
        ).isEmpty;

    // FAB Buat sirkel hanya untuk mentor yang sudah disetujui.
    final mentor = context.select<AuthProvider, bool>(
      (a) => a.statusMentor == StatusMentor.mentor,
    );

    // P7: jumlah kolom grid 1 (< 600), 2 (600–839), 3 (≥ 840).
    final kolom = Responsive.columns(
      context,
      compact: 1,
      medium: 2,
      expanded: 3,
    );
    final compactCard = kolom > 1;

    // P7: tinggi sel grid (≥ 2 kolom) dihitung dari tinggi sampul + isi kartu,
    // dikali skala teks pengguna, agar kartu tidak terpotong saat ukuran huruf
    // diperbesar. 9-J5: di 1 kolom tinggi kartu mengikuti isinya.
    final skalaTeks =
        MediaQuery.textScalerOf(context).scale(AppSizes.m) / AppSizes.m;
    final tinggiKartu =
        (compactCard ? AppSizes.coverCardCompact : AppSizes.coverCard) +
        AppSizes.sirkelCardBody * skalaTeks;

    // 8.2b: ruang bawah untuk FAB (mentor). Body memakai SafeArea
    // bottom: false, sedangkan FAB diletakkan Scaffold di atas padding sistem
    // bawah (nav bar), jadi padding itu ikut ditambahkan. 9-C6: di dalam
    // MainShell padding ini = tinggi bar navigasi kaca, karena isi tab
    // tergulir di belakangnya.
    final paddingBawah = MediaQuery.paddingOf(context).bottom;
    final ruangFab = AppSizes.fabSpace + paddingBawah;
    final ruangBawah = mentor ? ruangFab : AppSizes.pagePadding + paddingBawah;

    // 9-C6: Scaffold menaruh FAB di atas viewPadding sistem, tetapi tidak tahu
    // tinggi bar kaca milik Scaffold MainShell. Selisihnya ditambahkan agar
    // FAB tetap di atas bar (0 bila Jelajah dibuka tanpa MainShell).
    final angkatFab = math.max(
      0.0,
      paddingBawah - MediaQuery.viewPaddingOf(context).bottom,
    );

    // 9-J7: HP landscape terlalu pendek untuk bar tiga baris, jadi hanya kolom
    // cari yang menempel; bar ringkas ditiadakan dan chip ikut tergulir.
    final chipMenempel = !landscapeHp(context);
    final tinggiChip = _tinggiChip(context);
    const tinggiCari = AppSizes.s + AppSizes.searchBarHeight + AppSizes.s;

    return Scaffold(
      // 7-J1: FAB Buat sirkel melayang di kanan bawah Jelajah pada semua ukuran
      // (ponsel, landscape, tablet, desktop), hanya untuk mentor. NavigationRail
      // tidak lagi punya tombol Buat sirkel.
      floatingActionButton: mentor
          ? Padding(
              padding: EdgeInsets.only(bottom: angkatFab),
              child: ValueListenableBuilder<bool>(
                valueListenable: _fabBerteks,
                builder: (context, berteks, _) => _FabBuatSirkel(
                  berteks: berteks,
                  onPressed: _bukaBuatSirkel,
                ),
              ),
            )
          : null,
      body: SafeArea(
        // Tepi atas diurus SliverJudulBesar, tepi bawah oleh ruangBawah.
        top: false,
        bottom: false,
        // P6: CustomScrollView agar judul, chip, dan grid ikut tergulir bersama
        // (aman di landscape 800×360).
        child: NotificationListener<Notification>(
          onNotification: _pantauGulir,
          child: CustomScrollView(
            // Menggulir hasil menutup keyboard, seperti di iOS.
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverJudulBesar(
                judul: JelajahStrings.judul,
                subjudul: JelajahStrings.subjudul,
                halamanTab: true,
                bisaDisegarkan: true,
                tinggiBar: chipMenempel ? kToolbarHeight : 0,
                lebarIsi: double.infinity,
                bawah: PreferredSize(
                  preferredSize: Size.fromHeight(
                    tinggiCari + (chipMenempel ? tinggiChip : 0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: tinggiCari,
                        child: Padding(
                          padding: const EdgeInsets.only(top: AppSizes.s),
                          child: _barisCari(context),
                        ),
                      ),
                      if (chipMenempel)
                        SizedBox(
                          height: tinggiChip,
                          child: _buildChips(context),
                        ),
                    ],
                  ),
                ),
              ),
              SliverTarikSegarkan(onSegarkan: _segarkan),
              // 8-J2: isi pertama tampil bertahap (chip → jumlah → kartu awal).
              if (!chipMenempel)
                SliverToBoxAdapter(
                  child: ItemMasukBertahap(
                    indeks: 0,
                    child: SizedBox(
                      height: tinggiChip,
                      child: _buildChips(context),
                    ),
                  ),
                ),
              // Riwayat hanya tampil saat kolom pencarian kosong.
              if (_cari.text.trim().isEmpty &&
                  sirkelProvider.riwayatPencarian.isNotEmpty)
                SliverToBoxAdapter(child: _buildRiwayat(context)),
              SliverToBoxAdapter(
                child: ItemMasukBertahap(
                  indeks: 2,
                  child: _buildJumlah(context, hasil.length),
                ),
              ),
              if (hasil.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    // 7-J4: untuk mentor, ruang bawah selebar FAB agar aksi
                    // EmptyState tidak tertutup FAB saat digulir ke akhir.
                    padding: EdgeInsets.fromLTRB(
                      AppSizes.pagePadding,
                      AppSizes.pagePadding,
                      AppSizes.pagePadding,
                      ruangBawah,
                    ),
                    child: _kosong(
                      mendatang,
                      kosongKarenaWaktu,
                      // 9-J3: KRS saya sendiri sudah tanpa hasil.
                      kosongKarenaKrs:
                          _filter.hanyaKrs &&
                          saringSirkel(
                            mendatang,
                            filter: const FilterSirkel().denganKrs(
                              true,
                              _filter.krs,
                            ),
                          ).isEmpty,
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    AppSizes.pagePadding,
                    0,
                    AppSizes.pagePadding,
                    // Ruang untuk FAB & bar kaca agar kartu terakhir tidak
                    // tertutup.
                    ruangBawah,
                  ),
                  sliver: SliverDaftarKartu(
                    kolom: kolom,
                    tinggiSel: tinggiKartu,
                    jumlah: hasil.length,
                    bangun: (context, i) {
                      final Widget kartu = MasukHalus(
                        // Key berganti setiap hasil berubah → kartu masuk ulang.
                        key: ValueKey((_versiHasil, hasil[i].id)),
                        aktif: _versiHasil > 0,
                        urutan: i,
                        child: SirkelCard(
                          sirkel: hasil[i],
                          compact: compactCard,
                          menuKonteks: true,
                          parallax: true,
                          // 9-J8: kartu membesar menjadi Detail sirkel (id
                          // dikirim sebagai argumen route).
                          onBuka: (kartu) {
                            // Kata kunci yang berhasil menemukan sirkel ikut dicatat.
                            _catatPencarian();
                            bukaDetailSirkel(kartu);
                          },
                        ),
                      );
                      // 8-J2: saat Jelajah baru dibuka, kartu-kartu awal ikut
                      // masuk bertahap setelah header (kartu berikutnya langsung).
                      // 9-J9: kartu bereaksi saat digulir (tepi layar).
                      final masuk = ReaksiGulir(
                        child: _versiHasil == 0 && i < AppMotion.maksBertahap
                            ? ItemMasukBertahap(indeks: i + 3, child: kartu)
                            : kartu,
                      );
                      // Kartu pertama disorot tur pengenalan (langkah "Gabung sirkel").
                      return i == 0
                          ? KeyedSubtree(
                              key: TurKunci.kartuSirkel,
                              child: masuk,
                            )
                          : masuk;
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Tinggi baris chip = target sentuh 48, atau lebih bila huruf pengguna
  /// besar (label 20 × skala + padding chip 8 + 8). Dihitung karena tinggi bar
  /// yang menempel harus diketahui sebelum layout.
  double _tinggiChip(BuildContext context) => math.max(
    AppSizes.buttonHeight,
    MediaQuery.textScalerOf(context).scale(_tinggiLabelChip) + AppSizes.s * 2,
  );

  static const _tinggiLabelChip = 20.0;

  /// Kolom cari, tombol "Batal" (hanya saat mencari), dan tombol filter.
  Widget _barisCari(BuildContext context) {
    final bahan = context.kacaIsi;
    // GlobalKey kolom cari & tombol filter dipakai tur pengenalan.
    final cari = SearchBar(
      key: TurKunci.cariJelajah,
      controller: _cari,
      focusNode: _fokusCari,
      hintText: JelajahStrings.cariHint,
      // 9-J5 (V3): sedikit lebih rapat dari tema agar hint utuh di 360.
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSizes.sm),
      ),
      leading: const Icon(Icons.search),
      // Pencarian langsung: setiap ketikan membangun ulang daftar.
      onChanged: (_) {
        _ubahHasil(() {});
        // 9-R16: maskot melirik ke kolomnya.
        KendaliMaskot.bersama.reaksi(
          ReaksiMaskot.cari,
          sasaran: KendaliMaskot.titikTengah(
            TurKunci.cariJelajah.currentContext,
          ),
        );
      },
      onSubmitted: (_) => setState(_catatPencarian),
    );
    // 8-J2: tombol filter bulat tonal di samping kolom cari, dengan Badge
    // jumlah filter aktif (dibaca dari FilterSirkel.jumlahAktif).
    final jumlahFilter = _filter.jumlahAktif;
    final filter = Badge.count(
      count: jumlahFilter,
      isLabelVisible: jumlahFilter > 0,
      child: KetukMengecil(
        child: IconButton.filledTonal(
          key: TurKunci.filterJelajah,
          tooltip: JelajahStrings.tooltipFilter,
          icon: const Icon(Icons.tune),
          style: IconButton.styleFrom(
            fixedSize: const Size.square(AppSizes.searchBarHeight),
            // 9-J15: kaca isi, sama dengan kolom cari di sampingnya.
            backgroundColor: bahan.isian,
            shape: bahan.kapsul,
          ).copyWith(backgroundBuilder: bahan.solid ? null : AlasTombol.ikon),
          onPressed: _bukaFilter,
        ),
      ),
    );
    // 9-J7: "Batal" bergeser masuk dan mempersempit kolom cari (pola iOS).
    // Tingginya tetap, jadi hanya lebarnya yang beranimasi.
    final batal = UkuranHalus(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        height: AppSizes.buttonHeight,
        child: _fokusCari.hasFocus
            ? KetukMengecil(
                child: TextButton(
                  onPressed: _batalCari,
                  child: const Text(JelajahStrings.batalCari, maxLines: 1),
                ),
              )
            : null,
      ),
    );

    return Align(
      alignment: Alignment.topLeft,
      // P7: di layar lebar kolom cari tidak melebar penuh.
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppSizes.maxContentWidth + AppSizes.pagePadding * 2,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
          child: Row(
            children: [
              // 9-E16: SearchBar tidak punya tempat untuk alas, jadi alasnya di
              // belakang.
              Expanded(
                child: AlasBelakang(
                  sasaran: SasaranAlas.utuh,
                  bentuk: bahan.kapsul,
                  child: cari,
                ),
              ),
              batal,
              const SizedBox(width: AppSizes.s),
              filter,
            ],
          ),
        ),
      ),
    );
  }

  /// Deretan InputChip riwayat pencarian: ketuk untuk mencari lagi, × untuk menghapus.
  Widget _buildRiwayat(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.pagePadding,
        AppSizes.s,
        AppSizes.pagePadding,
        AppSizes.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            JelajahStrings.riwayatJudul,
            style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSizes.s),
          Wrap(
            spacing: AppSizes.s,
            runSpacing: AppSizes.s,
            children: [
              for (final kata
                  in context.watch<SirkelProvider>().riwayatPencarian)
                KetukMengecil(
                  child: InputChip(
                    label: Text(kata),
                    onPressed: () => _pakaiRiwayat(kata),
                    onDeleted: () => _hapusRiwayat(kata),
                    deleteButtonTooltipMessage: JelajahStrings.hapusRiwayat,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Jumlah hasil di bawah chip + tombol urutan. Umpan balik: angka berganti
  /// dengan fade setiap pilihan pengguna mengubah hasil. 9-J5 (V3): Wrap,
  /// sehingga di huruf besar tombol urutan turun baris, bukan terpotong.
  Widget _buildJumlah(BuildContext context, int jumlah) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.pagePadding,
        AppSizes.xs,
        AppSizes.s,
        AppSizes.xs,
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          AnimatedSwitcher(
            duration: AppMotion.durasi(context, AppMotion.pendek),
            layoutBuilder: (anak, sebelumnya) => Stack(
              alignment: Alignment.centerLeft,
              children: [...sebelumnya, ?anak],
            ),
            child: Text(
              JelajahStrings.jumlahHasil(jumlah),
              key: ValueKey(jumlah),
              style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          // 9-J5: menu urutan langsung (dulu membuka sheet Filter). Bagian
          // Urutkan di sheet tetap ada dan nilainya sama. 8.2b: disembunyikan
          // bila hasil kosong (tidak ada yang diurutkan).
          if (jumlah > 0)
            MenuPilihan(
              pilihan: [
                for (final u in UrutanSirkel.values)
                  JelajahStrings.labelUrutan(u),
              ],
              terpilih: _filter.urutan.index,
              onPilih: _pilihUrutan,
              pembuka: (context, ketuk) => KetukMengecil(
                child: TextButton.icon(
                  onPressed: () {
                    setState(() => _putaranUrutan++);
                    ketuk();
                  },
                  // 9-J9: ikon berputar setengah lingkaran setiap diketuk.
                  icon: AnimatedRotation(
                    turns: _putaranUrutan / 2,
                    duration: AppMotion.durasi(context, AppMotion.lamaMembal),
                    curve: AppMotion.kurvaMembal,
                    child: const Icon(Icons.swap_vert),
                  ),
                  label: Text(
                    JelajahStrings.labelUrutan(_filter.urutan),
                    semanticsLabel: JelajahStrings.urutanAktif(
                      JelajahStrings.labelUrutan(_filter.urutan),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// 7-J2: EmptyState sesuai penyebab kosong, selalu dengan aksi lanjutan
  /// (aksi utama OutlinedButton, aksi tambahan TextButton):
  /// a. tepat satu filter mata kuliah yang belum punya sirkel mendatang;
  /// b. waktu Hari ini/Minggu ini yang membuat kosong;
  /// c. 9-J3: chip KRS saya yang membuat kosong;
  /// d. kata kunci atau filter lain.
  Widget _kosong(
    List<Sirkel> mendatang,
    bool kosongKarenaWaktu, {
    bool kosongKarenaKrs = false,
  }) {
    final mataKuliah = _filter.mataKuliah.length == 1
        ? _filter.mataKuliah.first
        : null;
    if (mataKuliah != null &&
        !mendatang.any((s) => s.mataKuliah == mataKuliah)) {
      return EmptyState(
        ikon: Icons.menu_book,
        title: JelajahStrings.kosongMataKuliahJudul(mataKuliah),
        message: JelajahStrings.kosongMataKuliahPesan,
        action: _aksiKosong(
          JelajahStrings.lihatSemuaSirkel,
          _aturUlangSemua,
          tambahan: _aksiMataKuliah(mataKuliah),
        ),
      );
    }
    if (kosongKarenaKrs) {
      return EmptyState(
        ikon: Icons.school_outlined,
        title: JelajahStrings.kosongKrsJudul,
        message: JelajahStrings.kosongKrsPesan,
        action: _aksiKosong(JelajahStrings.lihatSemuaSirkel, _aturUlangSemua),
      );
    }
    if (kosongKarenaWaktu) {
      final hariIni = _filter.waktu == WaktuCepat.hariIni;
      return EmptyState(
        ikon: Icons.event_busy,
        title: hariIni
            ? JelajahStrings.kosongHariIniJudul
            : JelajahStrings.kosongMingguIniJudul,
        message: hariIni
            ? JelajahStrings.kosongHariIniPesan
            : JelajahStrings.kosongMingguIniPesan,
        action: _aksiKosong(
          JelajahStrings.lihatSemuaTanggal,
          _lihatSemuaTanggal,
        ),
      );
    }
    return EmptyState(
      ikon: Icons.search_off,
      title: JelajahStrings.kosongJudul,
      message: JelajahStrings.kosongPesan,
      action: _aksiKosong(JelajahStrings.aturUlangFilter, _aturUlangSemua),
    );
  }

  /// Aksi tambahan EmptyState mata kuliah (helper bersama [aksiMataKuliah]):
  /// "Buat sirkel" bila mentor terverifikasi mata kuliah itu, "Tambah mata
  /// kuliah" bila mentor yang lolos syarat tetapi belum terverifikasi (7-R3),
  /// "Jadi mentor" bila peserta yang lolos syaratnya; selain itu null.
  Widget? _aksiMataKuliah(String mataKuliah) {
    final aksi = aksiMataKuliah(context.read<AuthProvider>(), mataKuliah);
    if (aksi == null) return null;
    return KetukMengecil(
      child: TextButton(
        onPressed: () => jalankanAksiMataKuliah(context, aksi, mataKuliah),
        child: Text(labelAksiMataKuliah(aksi)),
      ),
    );
  }

  /// Susunan aksi EmptyState: aksi utama OutlinedButton, lalu aksi tambahan.
  Widget _aksiKosong(String label, VoidCallback onPressed, {Widget? tambahan}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        KetukMengecil(
          child: OutlinedButton(onPressed: onPressed, child: Text(label)),
        ),
        if (tambahan != null) ...[
          const SizedBox(height: AppSizes.xs),
          tambahan,
        ],
      ],
    );
  }

  /// 7-J2: InputChip mata kuliah (dari sheet Filter atau Beranda) lalu chip
  /// cepat dalam SATU baris yang bisa digeser horizontal (pola chip
  /// Notifikasi), sehingga tidak terlipat dua baris di 360 px.
  Widget _buildChips(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tanggal = _filter.tanggal;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
      child: Row(
        spacing: AppSizes.s,
        children: [
          for (final mk in urutAbjad(_filter.mataKuliah))
            // 8-J2: filter mata kuliah aktif berlatar primary agar jelas
            // sedang menyaring.
            KetukMengecil(
              child: InputChip(
                avatar: Icon(Icons.menu_book, color: scheme.onPrimary),
                label: Text(mk),
                labelStyle: TextStyle(color: scheme.onPrimary),
                backgroundColor: context.kacaIsi.utama,
                deleteIconColor: scheme.onPrimary,
                side: BorderSide.none,
                onDeleted: () => _hapusMataKuliah(mk),
                deleteButtonTooltipMessage:
                    JelajahStrings.hapusFilterMataKuliah,
              ),
            ),
          // 9-J3: KRS saya sebelum Online/Offline, sama seperti Ruang materi.
          // Dasar: otonomi (SDT) — saringan yang paling sering dipakai cukup
          // satu ketukan.
          PegasTerpilih(
            terpilih: _filter.hanyaKrs,
            child: FilterChip(
              avatar: Icon(
                Icons.school_outlined,
                color: _filter.hanyaKrs ? scheme.onPrimary : null,
              ),
              label: const Text(JelajahStrings.chipKrs),
              selected: _filter.hanyaKrs,
              onSelected: _pilihKrs,
            ),
          ),
          // 9-J5: Mode dan Waktu masing-masing satu nilai (menu bertombol
          // radio); nilainya sama dengan sheet Filter.
          ChipMenu(
            nama: JelajahStrings.chipMode,
            ikon: switch (_filter.mode) {
              ModeBelajar.online => Icons.videocam,
              ModeBelajar.offline => Icons.place,
              null => Icons.devices_outlined,
            },
            pilihan: const [
              JelajahStrings.modeSemua,
              SirkelStrings.online,
              SirkelStrings.offline,
            ],
            terpilih: _pilihanMode.indexOf(_filter.mode),
            onPilih: _pilihMode,
          ),
          ChipMenu(
            nama: JelajahStrings.chipWaktu,
            ikon: Icons.event_outlined,
            pilihan: [
              JelajahStrings.kapanSaja,
              JelajahStrings.waktuHariIni,
              JelajahStrings.waktuMingguIni,
              // Tanggal yang dipilih di sheet Filter.
              if (tanggal != null) formatTanggalSingkat(tanggal),
            ],
            terpilih: tanggal != null
                ? _pilihanWaktu.length
                : _pilihanWaktu.indexOf(_filter.waktu),
            onPilih: _pilihWaktu,
          ),
        ],
      ),
    );
  }
}

/// 9-J5: FAB "Buat sirkel" untuk mentor. Berteks saat daftar di puncak, lalu
/// mengecil halus menjadi bulat berisi "+" saat digulir agar tidak menutupi
/// kartu. Lebarnya mengikuti label yang beranimasi (0 ms bila animasi mati),
/// jadi tidak memakai `isExtended` yang berganti seketika.
///
/// 9-J8: berbahan kaca. 9-J13: kaca cair tanpa warna primary, agar kartu di
/// belakangnya terlihat dan tertekuk di tepinya; ikon & teksnya onSurface
/// (kontras ≥ 4,5:1, diuji) dan hurufnya tebal.
/// 9-J9: membal saat diketuk; [onPressed] menerima context tombol ini agar
/// halaman Buat sirkel membesar dari kotaknya.
class _FabBuatSirkel extends StatelessWidget {
  const _FabBuatSirkel({required this.berteks, required this.onPressed});

  final bool berteks;
  final ValueChanged<BuildContext> onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tombol = FloatingActionButton.extended(
      onPressed: () => onPressed(context),
      tooltip: JelajahStrings.buatSirkel,
      // Alfa 0: latar sebenarnya digambar KacaBuram.
      backgroundColor: scheme.surfaceContainer.withValues(alpha: 0),
      foregroundColor: scheme.onSurface,
      // Tanpa label: ikon 24 + padding 16 + 16 = 56 → lingkaran.
      extendedPadding: const EdgeInsets.symmetric(horizontal: AppSizes.m),
      extendedIconLabelSpacing: 0,
      icon: Icon(
        Icons.add,
        // Saat bulat, namanya tetap terbaca pembaca layar.
        semanticLabel: berteks ? null : JelajahStrings.buatSirkel,
      ),
      label: UkuranHalus(
        alignment: Alignment.centerLeft,
        child: berteks
            ? const Padding(
                padding: EdgeInsets.only(left: AppSizes.s, right: AppSizes.xs),
                child: Text(JelajahStrings.buatSirkel, maxLines: 1),
              )
            : const SizedBox.shrink(),
      ),
    );
    return KetukMengecil(
      ukuran: UkuranKetuk.tombol,
      child: KacaBuram.tipis(
        warna: scheme.surfaceContainer,
        cair: true,
        sorotSentuh: true,
        child: tombol,
      ),
    );
  }
}

/// 9-J9: gambar FAB di awal gerak zoom ke halaman Buat sirkel.
class _GambarFab extends StatelessWidget {
  const _GambarFab();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerHigh,
      child: Center(child: Icon(Icons.add, color: scheme.onSurface)),
    );
  }
}
