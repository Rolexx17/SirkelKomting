import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/responsive.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/dummy/kurikulum_data.dart';
import '../../data/models/app_user.dart';
import '../../data/models/sirkel.dart';
import '../../data/util/waktu_data.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/sirkel_card.dart';
import '../../state/auth_provider.dart';
import '../../state/sirkel_provider.dart';
import '../buat_sirkel/buka_buat_sirkel.dart';
import '../sirkel/detail_sirkel_screen.dart';
import '../sirkel/sirkel_strings.dart';
import '../tur/tur_kunci.dart';
import 'aksi_mata_kuliah.dart';
import 'filter_sheet.dart';
import 'jelajah_strings.dart';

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
/// - [filter]: pilihan dari chip mode dan bottom sheet Filter.
/// - [mingguIni]: hanya sirkel yang tanggal sesinya dari hari ini sampai Minggu,
///   diurutkan dari sesi terdekat. [hariIni] bisa diisi tanggal tetap saat pengujian.
/// - [hariIniSaja]: hanya sirkel yang sesinya pada tanggal [hariIni].
/// - `filter.urutan`: urutan hasil (jadwal terdekat, kursi terbanyak, rating mentor).
///   Bila "Paling sesuai" dan chip waktu aktif, hasil diurutkan dari sesi terdekat.
List<Sirkel> saringSirkel(
  List<Sirkel> sumber, {
  String kataKunci = '',
  FilterSirkel filter = const FilterSirkel(),
  bool mingguIni = false,
  bool hariIniSaja = false,
  DateTime? hariIni,
}) {
  final kunci = kataKunci.trim().toLowerCase();
  final acuan = hariIni ?? DateTime.now();
  final awalHariIni = DateTime(acuan.year, acuan.month, acuan.day);
  // Senin depan pukul 00.00 = batas akhir "Minggu ini".
  final seninDepan = DateTime(
    acuan.year,
    acuan.month,
    acuan.day + DateTime.daysPerWeek + 1 - acuan.weekday,
  );

  final hasil = sumber.where((s) {
    if (kunci.isNotEmpty && !_cocokKataKunci(s, kunci)) return false;
    if (mingguIni &&
        (s.waktuMulai.isBefore(awalHariIni) ||
            !s.waktuMulai.isBefore(seninDepan))) {
      return false;
    }
    if (hariIniSaja && !tanggalSama(s.waktuMulai, acuan)) return false;
    return filter.cocok(s);
  }).toList();

  // Menit dari acuan ke waktu mulai sesi: makin kecil, makin dekat.
  int menitKeSesi(Sirkel s) => s.waktuMulai.difference(acuan).inMinutes;

  // Nilai pengurut tiap sirkel: makin kecil, makin atas. null = urutan data apa adanya.
  final int Function(Sirkel)? nilaiUrut = switch (filter.urutan) {
    UrutanSirkel.relevan => mingguIni || hariIniSaja ? menitKeSesi : null,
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
class JelajahScreen extends StatefulWidget {
  const JelajahScreen({
    super.key,
    this.kataKunciAwal = '',
    this.mataKuliahAwal,
    this.hariIni,
  });

  /// Isi awal SearchBar (`MainShellState.bukaJelajah(kataKunci: ...)`).
  final String kataKunciAwal;

  /// Filter mata kuliah awal, misalnya saat kartu "Mata kuliahmu" di Beranda
  /// diketuk (7-J2). Tampil sebagai InputChip; kolom cari tetap kosong.
  final String? mataKuliahAwal;

  /// Tanggal acuan chip "Hari ini" & "Minggu ini". null = hari ini; diisi
  /// tanggal tetap saat test.
  final DateTime? hariIni;

  @override
  State<JelajahScreen> createState() => _JelajahScreenState();
}

class _JelajahScreenState extends State<JelajahScreen> {
  final _cari = TextEditingController();
  FilterSirkel _filter = const FilterSirkel();

  /// Chip waktu cepat. Keduanya tidak bisa aktif bersamaan.
  bool _hariIni = false;
  bool _mingguIni = false;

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
    final mataKuliah = widget.mataKuliahAwal;
    if (mataKuliah != null) {
      _filter = FilterSirkel(mataKuliah: {mataKuliah});
    }
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  // Sumber untuk sheet Filter: sudah tersaring kata kunci & chip waktu,
  // sehingga angka "Tampilkan N sirkel" sama dengan hasil yang nanti tampil.
  List<Sirkel> get _sumberFilter => saringSirkel(
    context.read<SirkelProvider>().mendatang(),
    kataKunci: _cari.text,
    mingguIni: _mingguIni,
    hariIniSaja: _hariIni,
    hariIni: widget.hariIni,
  );

  Future<void> _bukaFilter() async {
    final hasil = await showFilterSheet(
      context,
      awal: _filter,
      sumber: _sumberFilter,
    );
    // null = sheet ditutup tanpa menekan "Tampilkan", filter tidak berubah.
    if (hasil != null && mounted) _ubahHasil(() => _filter = hasil);
  }

  // Perubahan data setelah kembali (gabung/keluar) sudah diterima lewat SirkelProvider.
  void _buka(String route, {Object? arguments}) {
    Navigator.of(context).pushNamed(route, arguments: arguments);
  }

  /// FAB Buat Sirkel: form hanya terbuka untuk mentor (diperiksa bukaBuatSirkel).
  /// Sirkel baru langsung terlihat karena daftar membaca SirkelProvider.
  Future<void> _bukaBuatSirkel() => bukaBuatSirkel(context);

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
    _hariIni = false;
    _mingguIni = false;
  });

  /// "Lihat semua tanggal": chip Hari ini & Minggu ini dimatikan.
  void _lihatSemuaTanggal() => _ubahHasil(() {
    _hariIni = false;
    _mingguIni = false;
  });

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

  void _pilihMode(ModeBelajar mode, bool pilih) =>
      _ubahHasil(() => _filter = _filter.denganMode(pilih ? mode : null));

  /// 9-J3: chip "KRS saya" — KRS dibaca saat diketuk, jadi selalu milik
  /// pengguna yang sedang masuk.
  void _pilihKrs(bool aktif) {
    final krs = context.read<AuthProvider>().akademik.krs.toSet();
    _ubahHasil(() => _filter = _filter.denganKrs(aktif, krs));
  }

  @override
  Widget build(BuildContext context) {
    final sirkelProvider = context.watch<SirkelProvider>();
    // Sirkel yang sudah selesai tidak tampil di Jelajah.
    final mendatang = sirkelProvider.mendatang();
    final hasil = saringSirkel(
      mendatang,
      kataKunci: _cari.text,
      filter: _filter,
      mingguIni: _mingguIni,
      hariIniSaja: _hariIni,
      hariIni: widget.hariIni,
    );

    // Bila chip waktu sendiri sudah membuat hasil kosong (misalnya malam hari
    // atau hari Minggu), tampilkan pesan khusus, bukan pesan pencarian biasa.
    final kosongKarenaChipWaktu =
        (_mingguIni || _hariIni) &&
        saringSirkel(
          mendatang,
          mingguIni: _mingguIni,
          hariIniSaja: _hariIni,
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

    // P7: tinggi sel grid dihitung dari tinggi sampul + isi kartu, dikali skala
    // teks pengguna, agar kartu tidak terpotong saat ukuran huruf diperbesar.
    final skalaTeks =
        MediaQuery.textScalerOf(context).scale(AppSizes.m) / AppSizes.m;
    final tinggiKartu =
        (compactCard ? AppSizes.coverCardCompact : AppSizes.coverCard) +
        AppSizes.sirkelCardBody * skalaTeks;

    // 8.2b: ruang bawah untuk FAB (mentor). Body memakai SafeArea
    // bottom: false, sedangkan FAB diletakkan Scaffold di atas padding sistem
    // bawah (nav bar), jadi padding itu ikut ditambahkan. Di dalam MainShell
    // padding ini 0 karena sudah dipakai NavigationBar.
    final ruangFab = AppSizes.fabSpace + MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      // 7-J1: FAB Buat sirkel melayang di kanan bawah Jelajah pada semua ukuran
      // (ponsel, landscape, tablet, desktop), hanya untuk mentor. NavigationRail
      // tidak lagi punya tombol Buat sirkel.
      floatingActionButton: mentor
          ? FloatingActionButton.extended(
              onPressed: _bukaBuatSirkel,
              icon: const Icon(Icons.add),
              label: const Text(JelajahStrings.buatSirkel),
            )
          : null,
      body: SafeArea(
        bottom: false,
        // P6: CustomScrollView agar header, chip, dan grid ikut tergulir bersama
        // (aman di landscape 800×360).
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.pagePadding,
                AppSizes.pagePadding,
                AppSizes.pagePadding,
                AppSizes.m,
              ),
              // 8-J2: isi pertama tampil bertahap (header → chip → jumlah →
              // kartu awal).
              sliver: SliverToBoxAdapter(
                child: ItemMasukBertahap(
                  indeks: 0,
                  child: _buildHeader(context),
                ),
              ),
            ),
            // Riwayat hanya tampil saat kolom pencarian kosong.
            if (_cari.text.trim().isEmpty &&
                sirkelProvider.riwayatPencarian.isNotEmpty)
              SliverToBoxAdapter(child: _buildRiwayat(context)),
            SliverToBoxAdapter(
              child: ItemMasukBertahap(indeks: 1, child: _buildChips(context)),
            ),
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
                    mentor ? ruangFab : AppSizes.pagePadding,
                  ),
                  child: _kosong(
                    mendatang,
                    kosongKarenaChipWaktu,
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
                  // Ruang untuk FAB agar kartu terakhir tidak tertutup.
                  mentor ? ruangFab : AppSizes.pagePadding,
                ),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: kolom,
                    mainAxisSpacing: AppSizes.m,
                    crossAxisSpacing: AppSizes.m,
                    mainAxisExtent: tinggiKartu,
                  ),
                  delegate: SliverChildBuilderDelegate((context, i) {
                    final tag = SirkelCard.tagSampul('jelajah', hasil[i].id);
                    final Widget kartu = _MasukHalus(
                      // Key berganti setiap hasil berubah → kartu masuk ulang.
                      key: ValueKey((_versiHasil, hasil[i].id)),
                      aktif: _versiHasil > 0,
                      child: SirkelCard(
                        sirkel: hasil[i],
                        compact: compactCard,
                        heroTag: tag,
                        // Id + tag Hero dikirim sebagai argumen route; Detail
                        // mengambil datanya sendiri.
                        onTap: () {
                          // Kata kunci yang berhasil menemukan sirkel ikut dicatat.
                          _catatPencarian();
                          _buka(
                            AppRoutes.detailSirkel,
                            arguments: DetailSirkelArgumen(
                              hasil[i].id,
                              heroTag: tag,
                            ),
                          );
                        },
                      ),
                    );
                    // 8-J2: saat Jelajah baru dibuka, kartu-kartu awal ikut
                    // masuk bertahap setelah header (kartu berikutnya langsung).
                    final masuk = _versiHasil == 0 && i < AppMotion.maksBertahap
                        ? ItemMasukBertahap(indeks: i + 3, child: kartu)
                        : kartu;
                    // Kartu pertama disorot tur pengenalan (langkah "Gabung sirkel").
                    return i == 0
                        ? KeyedSubtree(key: TurKunci.kartuSirkel, child: masuk)
                        : masuk;
                  }, childCount: hasil.length),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final judul = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          JelajahStrings.judul,
          style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(
          JelajahStrings.subjudul,
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
    // GlobalKey kolom cari & tombol filter dipakai tur pengenalan.
    final cari = SearchBar(
      key: TurKunci.cariJelajah,
      controller: _cari,
      hintText: JelajahStrings.cariHint,
      leading: const Icon(Icons.search),
      // Pencarian langsung: setiap ketikan membangun ulang daftar.
      onChanged: (_) => _ubahHasil(() {}),
      onSubmitted: (_) => setState(_catatPencarian),
    );
    // 8-J2: tombol filter bulat tonal di samping kolom cari, dengan Badge
    // jumlah filter aktif (dibaca dari FilterSirkel.jumlahAktif).
    final jumlahFilter = _filter.jumlahAktif;
    final filter = Badge.count(
      count: jumlahFilter,
      isLabelVisible: jumlahFilter > 0,
      child: IconButton.filledTonal(
        key: TurKunci.filterJelajah,
        tooltip: JelajahStrings.tooltipFilter,
        icon: const Icon(Icons.tune),
        style: IconButton.styleFrom(
          fixedSize: const Size.square(AppSizes.searchBarHeight),
        ),
        onPressed: _bukaFilter,
      ),
    );
    final barisCari = Row(
      children: [
        Expanded(child: cari),
        const SizedBox(width: AppSizes.s),
        filter,
      ],
    );

    // P7: di layar lebar judul dan baris cari sejajar (mockup 16_tablet).
    if (!context.isCompact) {
      return Row(
        children: [
          Expanded(child: judul),
          const SizedBox(width: AppSizes.l),
          Expanded(child: barisCari),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        judul,
        const SizedBox(height: AppSizes.m),
        barisCari,
      ],
    );
  }

  /// Deretan InputChip riwayat pencarian: ketuk untuk mencari lagi, × untuk menghapus.
  Widget _buildRiwayat(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.pagePadding,
        0,
        AppSizes.pagePadding,
        AppSizes.m,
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
                InputChip(
                  label: Text(kata),
                  onPressed: () => _pakaiRiwayat(kata),
                  onDeleted: () => _hapusRiwayat(kata),
                  deleteButtonTooltipMessage: JelajahStrings.hapusRiwayat,
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Chip cepat. Tanpa chip "Semua": bila tidak ada yang dipilih, berarti semua.
  /// Jumlah hasil di bawah chip. Umpan balik: angka berganti dengan fade
  /// setiap pilihan pengguna mengubah hasil.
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
      child: Row(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: AppMotion.durasi(context, AppMotion.pendek),
              layoutBuilder: (anak, sebelumnya) => Stack(
                alignment: Alignment.centerLeft,
                children: [...sebelumnya, ?anak],
              ),
              child: Text(
                JelajahStrings.jumlahHasil(jumlah),
                key: ValueKey(jumlah),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          // 8-J2: urutan yang sedang dipakai; ketuk membuka sheet Filter
          // (bagian Urutkan ada di sana). 8.2b: disembunyikan bila hasil
          // kosong (tidak ada yang diurutkan).
          if (jumlah > 0)
            Flexible(
              child: TextButton.icon(
                onPressed: _bukaFilter,
                icon: const Icon(Icons.swap_vert),
                label: Text(
                  JelajahStrings.urutanAktif(
                    JelajahStrings.labelUrutan(_filter.urutan),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
  /// b. chip Hari ini/Minggu ini yang membuat kosong;
  /// c. 9-J3: chip KRS saya yang membuat kosong;
  /// d. kata kunci atau filter lain.
  Widget _kosong(
    List<Sirkel> mendatang,
    bool kosongKarenaChipWaktu, {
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
    if (kosongKarenaChipWaktu) {
      return EmptyState(
        ikon: Icons.event_busy,
        title: _hariIni
            ? JelajahStrings.kosongHariIniJudul
            : JelajahStrings.kosongMingguIniJudul,
        message: _hariIni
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
    return TextButton(
      onPressed: () => jalankanAksiMataKuliah(context, aksi, mataKuliah),
      child: Text(labelAksiMataKuliah(aksi)),
    );
  }

  /// Susunan aksi EmptyState: aksi utama OutlinedButton, lalu aksi tambahan.
  Widget _aksiKosong(String label, VoidCallback onPressed, {Widget? tambahan}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton(onPressed: onPressed, child: Text(label)),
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
      child: Row(
        spacing: AppSizes.s,
        children: [
          for (final mk in urutAbjad(_filter.mataKuliah))
            // 8-J2: filter mata kuliah aktif berlatar primary agar jelas
            // sedang menyaring.
            InputChip(
              avatar: Icon(Icons.menu_book, color: scheme.onPrimary),
              label: Text(mk),
              labelStyle: TextStyle(color: scheme.onPrimary),
              backgroundColor: scheme.primary,
              deleteIconColor: scheme.onPrimary,
              side: BorderSide.none,
              onDeleted: () => _hapusMataKuliah(mk),
              deleteButtonTooltipMessage: JelajahStrings.hapusFilterMataKuliah,
            ),
          // 9-J3: KRS saya sebelum Online/Offline, sama seperti Ruang materi.
          // Dasar: otonomi (SDT) — saringan yang paling sering dipakai cukup
          // satu ketukan.
          FilterChip(
            avatar: const Icon(Icons.school_outlined),
            label: const Text(JelajahStrings.chipKrs),
            selected: _filter.hanyaKrs,
            onSelected: _pilihKrs,
          ),
          FilterChip(
            avatar: const Icon(Icons.videocam),
            label: const Text(SirkelStrings.online),
            selected: _filter.mode == ModeBelajar.online,
            onSelected: (v) => _pilihMode(ModeBelajar.online, v),
          ),
          FilterChip(
            avatar: const Icon(Icons.place),
            label: const Text(SirkelStrings.offline),
            selected: _filter.mode == ModeBelajar.offline,
            onSelected: (v) => _pilihMode(ModeBelajar.offline, v),
          ),
          FilterChip(
            avatar: const Icon(Icons.today),
            label: const Text(JelajahStrings.chipHariIni),
            selected: _hariIni,
            onSelected: (v) => _ubahHasil(() {
              _hariIni = v;
              if (v) _mingguIni = false;
            }),
          ),
          FilterChip(
            avatar: const Icon(Icons.date_range),
            label: const Text(JelajahStrings.chipMingguIni),
            selected: _mingguIni,
            onSelected: (v) => _ubahHasil(() {
              _mingguIni = v;
              if (v) _hariIni = false;
            }),
          ),
        ],
      ),
    );
  }
}

/// Kartu hasil masuk dengan fade singkat saat daftar berganti karena pilihan
/// pengguna. [aktif] false (Jelajah baru dibuka) = tampil langsung.
class _MasukHalus extends StatelessWidget {
  const _MasukHalus({super.key, required this.aktif, required this.child});

  final bool aktif;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!aktif) return child;
    // Umpan balik: hasil baru memudar masuk saat kata kunci/filter/urutan berubah.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.durasi(context, AppMotion.sedang),
      curve: AppMotion.kurva,
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: child,
    );
  }
}
