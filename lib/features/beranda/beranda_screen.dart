import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_haptik.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import '../../core/theme/warna_sirkel.dart';
import '../../core/utils/responsive.dart';
import '../../data/dummy/kurikulum_data.dart';
import '../../data/models/sesi.dart';
import '../../data/models/sirkel.dart';
import '../../data/util/waktu_data.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/angka_berjalan.dart';
import '../../shared/widgets/bar_mengambang.dart';
import '../../shared/widgets/cover_image.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/judul_besar.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/lingkup_pintasan.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/potong_bayangan.dart';
import '../../shared/widgets/pulau_aksi.dart';
import '../../shared/widgets/reaksi_gulir.dart';
import '../../shared/widgets/rumah_maskot.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/sesi_card.dart';
import '../../shared/widgets/sirkel_card.dart';
import '../../shared/widgets/tarik_segarkan.dart';
import '../../shared/widgets/tombol_kaca.dart';
import '../../shared/widgets/ubin_stat.dart';
import '../../shared/widgets/user_avatar.dart';
import '../../state/auth_provider.dart';
import '../../state/materi_provider.dart';
import '../../state/notifikasi_provider.dart';
import '../../state/sirkel_provider.dart';
import '../jelajah/aksi_mata_kuliah.dart';
import '../maskot/jalankan_pintasan.dart';
import '../maskot/pintasan_maskot.dart';
import '../materi/pembaca_materi_screen.dart';
import '../notifikasi/notifikasi_screen.dart';
import '../profil/lencana_progres.dart';
import '../sirkel/detail_sirkel_screen.dart';
import '../shell/main_shell.dart';
import '../shell/shell_strings.dart';
import '../sirkel_saya/jadwal_util.dart';
import '../sirkel_saya/widgets/penilaian_sheet.dart';
import '../sirkel_saya/widgets/sesi_sheet.dart';
import '../tur/tur_kunci.dart';
import 'beranda_strings.dart';
import 'widgets/ajakan_penilaian_card.dart';
import 'widgets/ajakan_sesi_card.dart';
import 'widgets/atur_mata_kuliah_sheet.dart';
import 'widgets/hari_ini_card.dart';
import 'widgets/lanjut_baca_card.dart';
import 'widgets/mata_kuliah_sheet.dart';

/// Tab Beranda: sapaan, kartu sesi berikutnya, deretan mata kuliah, jadwal
/// terdekat (layar lebar), dan rekomendasi sirkel. Navigasi bawah dipegang MainShell.
/// Data dibaca dari Provider (Auth, Sirkel, Notifikasi), jadi Beranda ikut
/// berubah setelah gabung/keluar sirkel atau membaca notifikasi.
class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  /// Sapaan sesuai jam: pagi (04–10), siang (11–14), sore (15–17), malam (18–03).
  static String sapaan(int jam) {
    if (jam >= 4 && jam < 11) return BerandaStrings.pagi;
    if (jam >= 11 && jam < 15) return BerandaStrings.siang;
    if (jam >= 15 && jam < 18) return BerandaStrings.sore;
    return BerandaStrings.malam;
  }

  /// Label kartu sesi: "HARI INI" (hari yang sama), "BESOK" (selisih 1 hari),
  /// selebihnya nama hari + tanggal, misalnya "KAMIS, 5 NOV".
  static String labelSesi(DateTime waktu, DateTime sekarang) {
    final selisih = jumlahHariMenuju(waktu, sekarang);
    if (selisih == 0) return BerandaStrings.hariIni;
    if (selisih == 1) return BerandaStrings.besok;
    return BerandaStrings.labelTanggal(formatTanggal(waktu));
  }

  /// 8-C2: lencana terdekat yang belum didapat dari [progres] (hasil
  /// `progresLencanaSaatIni()` sudah diurutkan: didapat dulu, lalu yang belum
  /// didapat dari rasio terbesar). null = semua lencana sudah didapat.
  static ProgresLencana? lencanaBerikutnya(List<ProgresLencana> progres) {
    for (final p in progres) {
      if (!p.didapat) return p;
    }
    return null;
  }

  /// 9-C31: deretan kartu "Mata kuliahmu" (dipakai test).
  static const kunciMataKuliah = ValueKey('deretan-mata-kuliah');

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  static const _maksRekomendasi = 3;
  static const _maksJadwalTerdekat = 3;

  static const _ukuranTitikBadge = 6.0;

  /// 9-C5 (V3): lebar teks kartu mata kuliah pada skala 1,0. Nama
  /// terpanjang di kurikulum muat dua baris; ikut skala teks pengguna.
  static const _lebarTeksMk = 164.0;

  /// Kartu = teks + padding teks (12 + 12) → 188 pada skala 1,0, berjarak
  /// [_jarakKartuMk]. 9-E16: 8 → 12, karena tepi kartunya bening. 9-C31:
  /// jaraknya 12, sama dengan kartu lain (9-E17).
  static const _paddingItemMk = AppSizes.sm * 2;
  static const _jarakKartuMk = AppSizes.sm;

  /// 9-C31: ruang di atas & bawah kartunya.
  static const _ruangKartuMk = AppSizes.xs;
  static const _tinggiSampulMk = 84.0;

  /// 8-C2: sudut kartu mata kuliah (lebih kecil dari kartu 24 karena
  /// kartunya kecil).
  static const _radiusKartuMk = 20.0;

  /// 8-C2: avatar header berbingkai cincin progres lencana.
  static const _ukuranAvatarHeader = 48.0;
  static const _tebalCincinAvatar = 3.0;
  static const _jarakCincinAvatar = 2.0;

  /// 9-C7: avatar kecil di bar ringkas (hanya bila maskot dimatikan), dan baris
  /// maksimum ringkasan minggu.
  static const _ukuranAvatarRingkas = 28.0;
  static const _barisRingkasan = 2;

  /// Tinggi bar progres lencana di ubin bento.
  static const _tinggiBarLencana = 6.0;

  /// Opasitas jalur bar progres lencana di atas lembutContainer.
  static const _opasitasJalurBar = 0.24;

  /// Tinggi satu baris nama mata kuliah (bodyMedium 14/20) dan jumlah barisnya
  /// (9-C5: dua baris agar nama panjang tidak terpotong).
  static const _tinggiNamaMk = 20.0;
  static const _barisNamaMk = 2;

  /// 7-C1: tinggi satu baris ringkasan jumlah sirkel & materi (bodySmall 12/16).
  static const _tinggiRingkasanMk = 16.0;

  /// 9-C5: ikon kecil di depan "N sirkel" dan "N materi".
  static const _ukuranIkonRingkasan = 14.0;

  /// Mata kuliah yang tampil di deretannya: awalnya seluruh KRS pengguna aktif
  /// (data akademik), lalu bisa disaring lewat sheet "Atur".
  late List<String> _mataKuliah;

  @override
  void initState() {
    super.initState();
    _mataKuliah = context.read<AuthProvider>().akademik.krs;
  }

  void _buka(String route) => Navigator.of(context).pushNamed(route);

  Future<void> _bukaSesi(Sirkel sirkel, Sesi sesi) =>
      showSesiSheet(context, sirkel: sirkel, sesi: sesi);

  /// 9-C25: kartu sesinya membesar menjadi Detail sirkel.
  Future<void> _bukaDetailSesi(BuildContext kartu) {
    final asal = kartu.widget as HariIniCard;
    return bukaDetailSirkelDari(
      kartu,
      id: asal.sirkel.id,
      pratinjau: asal.gambar,
      radius: AppSizes.radiusSorotan,
    );
  }

  /// 9-C2 (U1): "Cari sirkel" di kartu ajakan → tab Jelajah, ber-filter mata
  /// kuliah KRS pertama yang punya sirkel mendatang (bila tidak ada, semua).
  void _cariSirkel() {
    final mendatang = context.read<SirkelProvider>().mendatang();
    final mk = context
        .read<AuthProvider>()
        .akademik
        .krs
        .where((m) => mendatang.any((s) => s.mataKuliah == m))
        .firstOrNull;
    MainShell.maybeOf(context)?.bukaJelajah(mataKuliah: mk);
  }

  /// 9-C2 (U2): bintang di kartu ajakan diketuk → sheet penilaian dengan
  /// bintang itu sudah terisi (9-C25: 0 = kartunya yang diketuk, belum terisi).
  /// Setelah terkirim, kartu hilang sendiri karena sesi tidak lagi "perlu
  /// dinilai".
  Future<void> _nilaiSesi(Sesi sesi, int bintang) async {
    AppHaptik.ringan();
    await showPenilaianSheet(context, sesi: sesi, bintangAwal: bintang);
  }

  Future<void> _bukaNotifikasi() async {
    final hasil = await Navigator.of(context).pushNamed(AppRoutes.notifikasi);
    if (!mounted) return;
    // Notifikasi lencana menutup layar dengan hasil "profil" → pindah ke tab Profil.
    if (hasil == NotifikasiScreen.hasilBukaProfil) {
      MainShell.maybeOf(context)?.pindahTab(MainShell.tabProfil);
    }
  }

  /// 7-C1: kartu "Mata kuliahmu" diketuk → sheet "Lihat sirkel (N)" / "Lihat
  /// materi", atau (bila keduanya kosong) "Jelajahi sirkel lain" + aksi sesuai
  /// peran. Pilihan dijalankan setelah sheet ditutup.
  Future<void> _bukaMataKuliah(String mk, int sirkel, int materi) async {
    final pilihan = await showMataKuliahSheet(
      context,
      mataKuliah: mk,
      jumlahSirkel: sirkel,
      jumlahMateri: materi,
    );
    if (pilihan == null || !mounted) return;
    final shell = MainShell.maybeOf(context);
    switch (pilihan) {
      case LihatSirkel():
        shell?.bukaJelajah(mataKuliah: mk);
      case LihatMateri():
        shell?.bukaMateri(mataKuliah: mk);
      case JelajahiSirkelLain():
        shell?.bukaJelajah();
      case AksiPeran(:final aksi):
        await jalankanAksiMataKuliah(context, aksi, mk);
    }
  }

  Future<void> _aturMataKuliah() async {
    final hasil = await showAturMataKuliahSheet(
      context,
      // Sheet hanya berisi mata kuliah KRS, tidak bisa menambah di luar KRS.
      semua: context.read<AuthProvider>().akademik.krs,
      terpilih: _mataKuliah,
    );
    if (hasil == null || !mounted) return;
    setState(() => _mataKuliah = hasil);
    PulauAksi.dari(context).tampilkan(BerandaStrings.aturTersimpan);
  }

  /// 9-E14: yang dikatakan maskot saat diketuk di Beranda.
  PintasanMaskot _pintasan() {
    final krs = context.read<AuthProvider>().akademik.krs;
    final sirkel = context.read<SirkelProvider>();
    return pintasanBeranda(
      belumDibaca: context.read<NotifikasiProvider>().jumlahBelumDibaca,
      adaSirkelKrs: sirkel.mendatang().any((s) => krs.contains(s.mataKuliah)),
      sirkelTersimpan: sirkel.tersimpan.length,
      materiTersimpan: context.read<MateriProvider>().tersimpan.length,
    );
  }

  @override
  Widget build(BuildContext context) => LingkupPintasan(
    hitung: _pintasan,
    jalankan: (tujuan) => jalankanTujuan(context, tujuan),
    // Kartu sesinya sudah di halaman ini.
    sesiTerlihat: (_) => true,
    child: _halaman(context),
  );

  Widget _halaman(BuildContext context) {
    // Jadwal dihitung sekali per build dari waktu sekarang (data milik Ethan).
    final sirkelProvider = context.watch<SirkelProvider>();
    final sekarang = DateTime.now();
    final daftarSesi = sirkelProvider.jadwal(sekarang);
    final sesi = sesiTerdekat(daftarSesi, sekarang);
    final sirkelSesi = sesi == null ? null : sirkelProvider.cari(sesi.sirkelId);
    final sesiBerikutnya = daftarSesi
        .where((s) => !identical(s, sesi))
        .take(_maksJadwalTerdekat)
        .toList();
    // 9-C2 (U2): maks satu ajakan penilaian, sesi selesai terbaru.
    final perluDinilai = sirkelProvider.perluDinilai(sekarang);
    final sesiDinilai = perluDinilai.isEmpty ? null : perluDinilai.first;

    return SafeArea(
      // Tepi atas diurus SliverJudulBesar, tepi bawah oleh padding isi.
      top: false,
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // P7: yang dibaca lebar area konten (constraints), bukan lebar layar,
          // karena di layar lebar sebagian lebar sudah dipakai NavigationRail.
          final ukuran = Responsive.fromWidth(constraints.maxWidth);

          final kartuSesi = sesi != null && sirkelSesi != null
              ? HariIniCard(
                  sirkel: sirkelSesi,
                  sesi: sesi,
                  label: BerandaScreen.labelSesi(sesi.waktu, sekarang),
                  sekarang: sekarang,
                  onBukaSesi: () => _bukaSesi(sirkelSesi, sesi),
                  onBuka: _bukaDetailSesi,
                )
              : null;

          final mataKuliah = _bagianMataKuliah(context);
          final kiri = <Widget>[
            // 7-C2: kartu sambutan kecil untuk akun baru setelah tur selesai.
            if (context.watch<AuthProvider>().tampilKartuPanduan) ...[
              _kartuPanduan(context),
              const SizedBox(height: AppSizes.l),
            ],
            // KeyedSubtree: posisi kartu sesi & mata kuliah dibaca tur pengenalan.
            // 9-C2 (U1): tanpa sesi mendatang, slot diisi kartu ajakan (tanpa
            // TurKunci; tur memakai Mata kuliahmu bila kartu sesi tidak ada).
            if (kartuSesi != null)
              KeyedSubtree(key: TurKunci.berandaSesi, child: kartuSesi)
            else
              AjakanSesiCard(onCariSirkel: _cariSirkel),
            const SizedBox(height: AppSizes.sm),
            // 8-C2: bento 2 ubin progres nyata pengguna.
            _bento(context),
            // 9-C2 (U2): slot tetap ada; kartu masuk/keluar beranimasi.
            // 9-C3: urutan sorotan → bento → penilaian (sesinya sudah lewat)
            // → lanjutkan bacaan → Mata kuliahmu → Rekomendasi.
            _ajakanPenilaian(context, sesiDinilai, sekarang),
            _lanjutBaca(context),
            const SizedBox(height: AppSizes.xl),
            mataKuliah,
            // P7: ≥ 840 kolom kiri diisi "Jadwal terdekat" agar tidak ada ruang kosong.
            if (ukuran == WindowSize.expanded && sesiBerikutnya.isNotEmpty) ...[
              const SizedBox(height: AppSizes.xl),
              _jadwalTerdekat(context, sesiBerikutnya, sekarang),
            ],
          ];

          // 9-C31: jarak tepi halaman milik setiap bagian, bukan daftarnya,
          // agar deretan mata kuliah bisa tergulir sampai ke tepi layar.
          final kiriBerjarak = [
            for (final bagian in kiri)
              identical(bagian, mataKuliah) ? bagian : _berjarak(bagian),
          ];
          // Lebar isi satu kolom di susunan dua kolom.
          final lebarKolom = math.max(
            0.0,
            (constraints.maxWidth - AppSizes.pagePadding * 2 - AppSizes.xl) / 2,
          );

          // 9-C7: sapaan + nama = judul besar ala iOS. Digulir, ia menyusut
          // menjadi bar kaca berisi maskot, "Beranda", dan lonceng.
          // 9-J15: latarnya LatarHalaman milik MainShell.
          return CustomScrollView(
            slivers: [
              _judulBesar(context),
              SliverTarikSegarkan(onSegarkan: _segarkan),
              SliverPadding(
                // 9-C6: ruang bawah + tinggi bar navigasi kaca (padding bawah
                // MediaQuery), agar isi terakhir bisa digulir ke atas bar.
                padding: EdgeInsets.only(
                  top: AppSizes.s,
                  bottom:
                      AppSizes.pagePadding +
                      MediaQuery.paddingOf(context).bottom,
                ),
                sliver: SliverToBoxAdapter(
                  // 8-C2: isi Beranda masuk bertahap saat pertama tampil,
                  // 9-C8: sambil membesar tipis.
                  child: MasukBertahap(
                    berskala: true,
                    children: [
                      // P7: ≥ 840 dua kolom (kiri: sesi, mata kuliah, jadwal;
                      // kanan: rekomendasi).
                      if (ukuran == WindowSize.expanded)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: lebarKolom + AppSizes.pagePadding * 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: kiriBerjarak,
                              ),
                            ),
                            const SizedBox(
                              width: AppSizes.xl - AppSizes.pagePadding,
                            ),
                            SizedBox(
                              width: lebarKolom,
                              child: _rekomendasi(context, kolom: 1),
                            ),
                          ],
                        )
                      else ...[
                        ...kiriBerjarak,
                        const SizedBox(height: AppSizes.xl),
                        // P7: 600–839 rekomendasi 2 kolom; < 600 satu kolom.
                        _berjarak(
                          _rekomendasi(
                            context,
                            kolom: ukuran == WindowSize.medium ? 2 : 1,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Jarak halaman di kiri & kanan satu bagian.
  static Widget _berjarak(Widget bagian) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
    child: bagian,
  );

  /// Bagian "Mata kuliahmu". 9-C31: deretannya selebar layar, sedangkan yang
  /// disorot tur tetap selebar isi halamannya.
  Widget _bagianMataKuliah(BuildContext context) => Stack(
    children: [
      Positioned(
        left: AppSizes.pagePadding,
        right: AppSizes.pagePadding,
        top: 0,
        bottom: 0,
        child: IgnorePointer(
          child: SizedBox.expand(key: TurKunci.berandaMataKuliah),
        ),
      ),
      _mataKuliahmu(context),
    ],
  );

  /// 9-C7: tarik-untuk-segarkan. Pengingat sesi (N menit sebelum mulai) dan
  /// kabar mentor dihitung ulang dari jam sekarang, jadi bisa muncul lewat
  /// tarikan tanpa membuka ulang aplikasi.
  void _segarkan() {
    context.read<SirkelProvider>().segarkan();
    context.read<NotifikasiProvider>().segarkan();
  }

  /// 9-C7: kepala Beranda sebagai [SliverJudulBesar] khusus: avatar bercincin,
  /// sapaan, nama, dan ringkasan minggu ini; bar ringkasnya maskot + "Beranda"
  /// (9-C16; tanpa maskot: avatar kecil). Ikon menu (ponsel) dan lonceng tetap di
  /// bar saat digulir.
  /// Dasar: Apple HIG — kontinuitas ruang: identitas pengguna ikut menyusut
  /// ke bar, bukan hilang.
  Widget _judulBesar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final pengguna = context.watch<AuthProvider>().pengguna;
    if (pengguna == null) {
      return const SliverJudulBesar(
        judul: ShellStrings.beranda,
        halamanTab: true,
        lebarIsi: double.infinity,
      );
    }
    final namaDepan = pengguna.nama.split(' ').first;
    final gayaKecil = text.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final gayaNama = text.headlineSmall?.copyWith(fontWeight: FontWeight.w800);
    final sapaan = BerandaScreen.sapaan(DateTime.now().hour);
    final (ringkasan, semantikRingkasan) = _ringkasanMinggu(context);
    // 8-C2: cincin aksen di avatar = progres lencana terdekat yang belum
    // didapat (semua didapat → cincin penuh).
    final berikut = BerandaScreen.lencanaBerikutnya(progresLencanaSaatIni());

    // Tinggi kepala harus diketahui sebelum layout: kolom teks di samping
    // avatar, diukur dengan gaya & skala teks yang sama.
    double tinggiTeks(double lebar) {
      final lebarKolom = math.max(
        0.0,
        lebar - _ukuranAvatarHeader - AppSizes.sm,
      );
      double ukur(String teks, TextStyle? gaya, int baris) =>
          SliverJudulBesar.ukurTeks(
            context,
            teks,
            gaya,
            lebarKolom,
            maksBaris: baris,
          );
      return ukur(sapaan, gayaKecil, 1) +
          ukur(namaDepan, gayaNama, 1) +
          ukur(ringkasan, gayaKecil, _barisRingkasan);
    }

    final kepala = Row(
      children: [
        // Akun baru tanpa foto → UserAvatar menampilkan inisial dari nama.
        // Dasar: goal-gradient — cincin menunjukkan seberapa dekat lencana
        // berikutnya.
        UserAvatar(
          imagePath: pengguna.avatar,
          size: _ukuranAvatarHeader,
          nama: pengguna.nama,
          cincin: CincinAvatar(
            nilai: berikut?.rasio ?? 1,
            tebal: _tebalCincinAvatar,
            jarak: _jarakCincinAvatar,
            warna: context.warna.aksen,
            semanticsLabel: berikut == null
                ? BerandaStrings.semuaLencana
                : BerandaStrings.semantikCincinLencana(
                    berikut.lencana.nama,
                    berikut.nilaiTampil,
                    berikut.target,
                  ),
          ),
        ),
        const SizedBox(width: AppSizes.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sapaan,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gayaKecil,
              ),
              Text(
                namaDepan,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gayaNama,
              ),
              Semantics(
                label: semantikRingkasan,
                excludeSemantics: true,
                child: Text(
                  ringkasan,
                  maxLines: _barisRingkasan,
                  overflow: TextOverflow.ellipsis,
                  style: gayaKecil,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return SliverJudulBesar(
      judul: ShellStrings.beranda,
      halamanTab: true,
      bisaDisegarkan: true,
      lebarIsi: double.infinity,
      // P9: ikon menu membuka Drawer MainShell. Di layar lebar Drawer dibuka
      // dari ikon menu di NavigationRail, jadi di sini hanya untuk ponsel.
      leading: context.isCompact
          ? Builder(
              builder: (context) => TombolBar(
                child: IconButton(
                  tooltip: ShellStrings.menu,
                  icon: const Icon(Icons.menu),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
            )
          : null,
      actions: [
        _lonceng(context),
        const SizedBox(width: AppSizes.s),
      ],
      // 9-C16: tempat avatar kecilnya ditinggali maskot; dua lingkaran
      // bersebelahan terlalu ramai. 9-C28: kecuali maskotnya di rail.
      judulRingkas: context.maskotDiJudul
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                UserAvatar(
                  imagePath: pengguna.avatar,
                  nama: pengguna.nama,
                  size: _ukuranAvatarRingkas,
                ),
                const SizedBox(width: AppSizes.s),
                Flexible(
                  child: Text(
                    ShellStrings.beranda,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium,
                  ),
                ),
              ],
            ),
      kepala: KepalaBesar(
        tinggi: (lebar) => math.max(_ukuranAvatarHeader, tinggiTeks(lebar)),
        isi: kepala,
      ),
    );
  }

  /// Lonceng ber-badge titik di bar atas (tetap terlihat saat digulir).
  /// 9-C18: selalu di lingkaran kacanya, juga di puncak halaman.
  Widget _lonceng(BuildContext context) {
    // P10: Selector — hanya lonceng yang dibangun ulang saat jumlah belum
    // dibaca berubah (bukan seluruh header/Beranda).
    return Selector<NotifikasiProvider, int>(
      selector: (_, n) => n.jumlahBelumDibaca,
      builder: (context, belumDibaca, _) => TombolKaca(
        child: IconButton(
          tooltip: BerandaStrings.tooltipNotifikasi,
          onPressed: _bukaNotifikasi,
          // P3: Badge titik tampil hanya bila masih ada notifikasi belum dibaca.
          // Umpan balik: titik mengecil sampai hilang setelah semua dibaca.
          icon: TweenAnimationBuilder<double>(
            tween: Tween(end: belumDibaca > 0 ? 1 : 0),
            duration: AppMotion.durasi(context, AppMotion.sedang),
            curve: AppMotion.kurva,
            builder: (context, t, ikon) => Badge(
              isLabelVisible: t > 0,
              smallSize: _ukuranTitikBadge * t,
              child: ikon,
            ),
            // 9-C8: berayun sekali saat ada kabar baru.
            child: LoncengBerayun(
              jumlah: belumDibaca,
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ),
      ),
    );
  }

  /// 8-C2: bento dua ubin di bawah kartu sorotan — "Materi tuntas" (ketuk →
  /// tab Materi) dan "Lencana berikutnya" (ketuk → tab Profil). Semua angka
  /// dari data yang sudah ada (MateriProvider, progres lencana).
  ///
  /// Dasar: Self-Determination Theory (rasa kompeten) + goal-gradient —
  /// progres nyata terlihat, dan lencana terdekat ditulis "Tinggal N lagi".
  /// Tanpa streak atau hitungan palsu (tanpa dark pattern).
  Widget _bento(BuildContext context) {
    final warna = context.warna;
    final text = Theme.of(context).textTheme;
    final materi = context.watch<MateriProvider>();
    final tuntas = materi.jumlahSelesaiDibaca;
    final dibuka = materi.jumlahPernahDibuka;
    final berikut = BerandaScreen.lencanaBerikutnya(progresLencanaSaatIni());
    final shell = MainShell.maybeOf(context);

    final ubinMateri = UbinStat(
      label: BerandaStrings.materiTuntas,
      // "3 / 5": angka tuntas besar, jumlah dibuka lebih kecil.
      nilai: dibuka == 0
          ? '0'
          // 9-C7: angka tuntas berhitung naik; jumlah dibuka diam di sampingnya.
          : Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                AngkaBerjalan(tuntas),
                Flexible(
                  child: Text(
                    BerandaStrings.materiDariDibuka(dibuka),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium?.copyWith(
                      color: warna.onAksenContainer,
                    ),
                  ),
                ),
              ],
            ),
      keterangan: dibuka == 0
          ? BerandaStrings.ajakMateriPertama
          : BerandaStrings.dariMateriDibuka,
      warnaLatar: warna.aksenContainer,
      warnaTeks: warna.onAksenContainer,
      onTap: () => shell?.pindahTab(MainShell.tabMateri),
    );

    final ubinLencana = UbinStat(
      label: BerandaStrings.lencanaBerikutnya,
      nilai: Text(
        berikut?.lencana.nama ?? BerandaStrings.semuaLencana,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: text.titleMedium?.copyWith(
          color: warna.onLembutContainer,
          fontWeight: FontWeight.w800,
        ),
      ),
      warnaLatar: warna.lembutContainer,
      warnaTeks: warna.onLembutContainer,
      onTap: () => shell?.pindahTab(MainShell.tabProfil),
      child: berikut == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(
                  value: berikut.rasio,
                  minHeight: _tinggiBarLencana,
                  borderRadius: BorderRadius.circular(_tinggiBarLencana / 2),
                  color: warna.lembut,
                  backgroundColor: warna.lembut.withValues(
                    alpha: _opasitasJalurBar,
                  ),
                  semanticsLabel: BerandaStrings.semantikCincinLencana(
                    berikut.lencana.nama,
                    berikut.nilaiTampil,
                    berikut.target,
                  ),
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  BerandaStrings.tinggalLagi(berikut.target - berikut.nilai),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelMedium?.copyWith(
                    color: warna.onLembutContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
    );

    // Dua ubin sejajar dengan tinggi sama di semua ukuran (kolom kiri di
    // layar lebar).
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: ubinMateri),
          const SizedBox(width: AppSizes.sm),
          Expanded(child: ubinLencana),
        ],
      ),
    );
  }

  /// 9-C3 (F3): satu baris "Minggu ini: N sesi · M jam belajar" di bawah nama
  /// (bukan kartu baru, Beranda tetap lapang) beserta label pembaca layarnya.
  /// Angka dari getter data (SirkelProvider.ringkasanMingguIni). Bila 0:
  /// kalimat netral tanpa nada menyalahkan. Dasar: progres terlihat per
  /// minggu, tanpa streak.
  (String teks, String semantik) _ringkasanMinggu(BuildContext context) {
    final ringkas = context.watch<SirkelProvider>().ringkasanMingguIni();
    if (ringkas.sesi == 0) {
      return (BerandaStrings.mingguIniKosong, BerandaStrings.mingguIniKosong);
    }
    final jam = formatJam(ringkas.jam);
    return (
      BerandaStrings.ringkasanMinggu(ringkas.sesi, jam),
      BerandaStrings.semantikRingkasanMinggu(ringkas.sesi, jam),
    );
  }

  /// 9-C3 (F4): kartu "Lanjut baca" untuk materi terakhir dibuka yang belum
  /// selesai, di bawah kartu penilaian. Masuk/keluar beranimasi seperti
  /// kartu penilaian; hilang sendiri setelah materi selesai.
  Widget _lanjutBaca(BuildContext context) {
    final materiProvider = context.watch<MateriProvider>();
    final materi = materiProvider.materiTerakhirDibaca;
    final Widget isi = materi == null
        ? const SizedBox(
            key: ValueKey('tanpa-lanjut-baca'),
            width: double.infinity,
          )
        : Padding(
            key: ValueKey('lanjut-baca-${materi.id}'),
            padding: const EdgeInsets.only(top: AppSizes.sm),
            child: LanjutBacaCard(
              materi: materi,
              rasio: materiProvider.rasioBaca(materi.id),
              // Pembaca dibuka di bagian terakhir (bagianAwal null); 9-E8:
              // kartunya membesar menjadi Pembaca.
              onBuka: (kartu) => bukaPembacaMateri(
                kartu,
                materi.id,
                pratinjau: (kartu.widget as LanjutBacaCard).gambar,
              ),
            ),
          );
    return AnimatedSwitcher(
      duration: AppMotion.durasi(context, AppMotion.sedang),
      switchInCurve: AppMotion.kurva,
      switchOutCurve: AppMotion.kurva,
      transitionBuilder: (child, animasi) =>
          MembukaHalus(animasi: animasi, child: child),
      child: isi,
    );
  }

  /// 9-C2 (U2): kartu ajakan penilaian di bawah bento untuk [sesi] (null =
  /// tidak ada yang perlu dinilai). Keluar dengan animasi singkat (menyusut +
  /// memudar, 0 ms bila animasi dimatikan) setelah sesi dinilai.
  Widget _ajakanPenilaian(BuildContext context, Sesi? sesi, DateTime sekarang) {
    final sirkel = sesi == null
        ? null
        : Provider.of<SirkelProvider>(
            context,
            listen: false,
          ).cari(sesi.sirkelId);
    final Widget isi;
    if (sesi == null || sirkel == null) {
      isi = const SizedBox(
        key: ValueKey('tanpa-penilaian'),
        width: double.infinity,
      );
    } else {
      final dinilai = sesi;
      isi = Padding(
        key: ValueKey('penilaian-${dinilai.sirkelId}'),
        padding: const EdgeInsets.only(top: AppSizes.sm),
        child: AjakanPenilaianCard(
          sirkel: sirkel,
          sesi: dinilai,
          sekarang: sekarang,
          onPilihBintang: (bintang) => _nilaiSesi(dinilai, bintang),
          onBuka: () => _nilaiSesi(dinilai, 0),
        ),
      );
    }
    return AnimatedSwitcher(
      duration: AppMotion.durasi(context, AppMotion.sedang),
      switchInCurve: AppMotion.kurva,
      switchOutCurve: AppMotion.kurva,
      transitionBuilder: (child, animasi) =>
          MembukaHalus(animasi: animasi, child: child),
      child: isi,
    );
  }

  Widget _mataKuliahmu(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    // P7: tinggi deretan ikut skala teks pengguna agar nama mata kuliah tidak terpotong.
    // Tinggi = sampul + nama 2 baris (9-C5) + jarak + ringkasan (7-C1) +
    // padding teks (atas-bawah) + ruang kartu (4 + 4).
    final skala = MediaQuery.textScalerOf(context);
    final tinggiNama = skala.scale(_tinggiNamaMk) * _barisNamaMk;
    final tinggiTeks =
        tinggiNama + AppSizes.xs + skala.scale(_tinggiRingkasanMk);
    final lebarKartu =
        _lebarTeksMk * skala.scale(AppSizes.m) / AppSizes.m + _paddingItemMk;
    final tinggiDeretan =
        _tinggiSampulMk +
        tinggiTeks +
        AppSizes.s +
        AppSizes.sm +
        _ruangKartuMk * 2;
    final krsKosong = context.watch<AuthProvider>().akademik.krs.isEmpty;

    // 7-C1: jumlah sirkel mendatang & materi per mata kuliah (ringkasan kartu
    // dan isi sheet). Didengarkan agar ikut berubah saat sirkel baru dibuat.
    final sirkelProvider = context.watch<SirkelProvider>();
    final materiProvider = context.watch<MateriProvider>();
    final mendatang = sirkelProvider.mendatang();
    int jumlahSirkel(String mk) =>
        mendatang.where((s) => s.mataKuliah == mk).length;
    int jumlahMateri(String mk) =>
        materiProvider.semua.where((m) => m.mataKuliah == mk).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Keterangan "KRS 2026/2027 Ganjil" menunjukkan data dari sistem akademik.
        _berjarak(
          SectionHeader(
            title: BerandaStrings.mataKuliahmu,
            subtitle: BerandaStrings.krs(labelTahunAkademik(DateTime.now())),
            actionLabel: krsKosong ? null : BerandaStrings.atur,
            onAction: _aturMataKuliah,
          ),
        ),
        const SizedBox(height: AppSizes.s),
        if (krsKosong)
          _berjarak(
            Text(
              BerandaStrings.krsKosong,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          )
        else
          SizedBox(
            height: tinggiDeretan,
            // 9-C31: P5: ListView mendatar. CarouselView tidak punya jarak awal di
            // deretannya, jadi kartunya terpotong di margin halaman; di sini
            // kartu pertama sejajar judulnya dan deretannya tergulir sampai ke
            // tepi layar beserta bayangannya.
            // 9-C5 (V3): kartunya tidak pernah menyempit; yang berikutnya
            // mengintip sebagai tanda bisa digeser.
            child: ClipRect(
              clipper: const PotongSamping(),
              child: ListView.builder(
                key: BerandaScreen.kunciMataKuliah,
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                // Jarak setelah kartu terakhir sudah termasuk di sini.
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.pagePadding,
                  _ruangKartuMk,
                  AppSizes.pagePadding - _jarakKartuMk,
                  _ruangKartuMk,
                ),
                itemExtent: lebarKartu + _jarakKartuMk,
                itemCount: _mataKuliah.length,
                itemBuilder: (context, i) {
                  final mk = _mataKuliah[i];
                  return Padding(
                    padding: const EdgeInsets.only(right: _jarakKartuMk),
                    child: _kartuMataKuliah(
                      mk,
                      sirkel: jumlahSirkel(mk),
                      materi: jumlahMateri(mk),
                      tinggiNama: tinggiNama,
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  /// 7-C1: diketuk, kartunya membuka sheet "Lihat sirkel / Lihat materi" (tanpa
  /// jalan buntu), bukan langsung Jelajah yang bisa kosong. 9-E15: kaca isi,
  /// sampulnya disisipkan di dalamnya.
  Widget _kartuMataKuliah(
    String mk, {
    required int sirkel,
    required int materi,
    required double tinggiNama,
  }) => KartuKaca(
    shape: context.kacaIsi.bentuk(_radiusKartuMk),
    child: InkWell(
      onTap: () => _bukaMataKuliah(mk, sirkel, materi),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SampulSisipan(
              radiusKartu: _radiusKartuMk,
              child: CoverImage(path: KurikulumData.sampul(mk), radius: 0),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.sm,
              AppSizes.s,
              AppSizes.sm,
              AppSizes.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tinggi tetap dua baris: ringkasan semua kartu sejajar walau
                // namanya hanya satu baris.
                SizedBox(
                  height: tinggiNama,
                  child: Text(
                    mk,
                    maxLines: _barisNamaMk,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: AppSizes.xs),
                _ringkasan(sirkel, materi),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  /// 9-C5: "N sirkel" dan "N materi" berikon (ringkas, tidak terpotong), atau
  /// "Belum ada sirkel" bila keduanya 0. Wrap: turun baris bila tidak muat.
  Widget _ringkasan(int sirkel, int materi) {
    final scheme = Theme.of(context).colorScheme;
    final gaya = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: scheme.onSurfaceVariant);
    if (sirkel == 0 && materi == 0) {
      return Text(BerandaStrings.belumAdaSirkel, style: gaya);
    }
    Widget jumlah(IconData ikon, String teks) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, size: _ukuranIkonRingkasan, color: scheme.onSurfaceVariant),
        const SizedBox(width: AppSizes.xs),
        Text(teks, style: gaya),
      ],
    );
    return Wrap(
      spacing: AppSizes.s,
      children: [
        jumlah(Icons.groups_outlined, BerandaStrings.jumlahSirkel(sirkel)),
        jumlah(Icons.menu_book_outlined, BerandaStrings.jumlahMateri(materi)),
      ],
    );
  }

  /// 7-C2: kartu kecil "Baru di Sirkel? Lihat panduan singkat" (tanpa
  /// ilustrasi). "Lihat panduan" membuka /panduan; × menutupnya. Keduanya
  /// menyembunyikan kartu untuk akun ini.
  Widget _kartuPanduan(BuildContext context) {
    final warna = context.warna;
    final text = Theme.of(context).textTheme;

    // 8-C2: latar aksenContainer (warna logo); bentuk kacanya dari tema kartu.
    return KartuKaca(
      margin: EdgeInsets.zero,
      ragam: RagamKaca.warna,
      color: context.kacaIsi.berwarna(warna.aksenContainer),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.m,
          AppSizes.xs,
          AppSizes.xs,
          AppSizes.xs,
        ),
        child: Row(
          children: [
            Icon(Icons.auto_stories_outlined, color: warna.onAksenContainer),
            const SizedBox(width: AppSizes.sm),
            Expanded(
              // 9-E16: bersama padding kartunya, teks berjarak 12 dari tepi.
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSizes.s),
                child: Text(
                  BerandaStrings.panduanSambutan,
                  style: text.bodyMedium?.copyWith(
                    color: warna.onAksenContainer,
                  ),
                ),
              ),
            ),
            KetukMengecil(
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: warna.onAksenContainer,
                ),
                onPressed: () {
                  context.read<AuthProvider>().tutupKartuPanduan();
                  _buka(AppRoutes.panduan);
                },
                child: const Text(BerandaStrings.lihatPanduan),
              ),
            ),
            KetukMengecil(
              child: IconButton(
                tooltip: BerandaStrings.tutupPanduan,
                color: warna.onAksenContainer,
                icon: const Icon(Icons.close),
                onPressed: () =>
                    context.read<AuthProvider>().tutupKartuPanduan(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Jadwal terdekat (layar ≥ 840) memakai SesiCard yang sama dengan Sirkel Saya,
  /// dengan tanggal di baris waktu ("Rabu, 4 Nov · 16.00–17.30").
  Widget _jadwalTerdekat(
    BuildContext context,
    List<Sesi> daftar,
    DateTime sekarang,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: BerandaStrings.jadwalTerdekat,
          actionLabel: BerandaStrings.lihatSemua,
          onAction: () => _buka(AppRoutes.sirkelSaya),
        ),
        const SizedBox(height: AppSizes.s),
        for (final sesi in daftar)
          if (Provider.of<SirkelProvider>(
                context,
                listen: false,
              ).cari(sesi.sirkelId)
              case final sirkel?)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.sm),
              child: SesiCard(
                sirkel: sirkel,
                sesi: sesi,
                sekarang: sekarang,
                tampilkanTanggal: true,
                onTap: () => _bukaSesi(sirkel, sesi),
              ),
            ),
      ],
    );
  }

  Widget _rekomendasi(BuildContext context, {required int kolom}) {
    // Rekomendasi (6-C4) = sirkel mendatang (per tanggal, sesi terdekat dulu)
    // di mata kuliah KRS pengguna yang belum diikuti dan belum penuh; maks 3.
    final sirkelProvider = context.watch<SirkelProvider>();
    final krs = context.watch<AuthProvider>().akademik.krs;
    var daftar = [
      for (final s in sirkelProvider.mendatang())
        if (krs.contains(s.mataKuliah) &&
            !sirkelProvider.sudahGabung(s.id) &&
            !s.penuh)
          s,
    ].take(_maksRekomendasi).toList();
    // Di grid 2 kolom jumlah kartu dibuat genap agar baris terakhir tidak bolong.
    if (kolom == 2 && daftar.length > 1 && daftar.length.isOdd) {
      daftar = daftar.take(daftar.length - 1).toList();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: BerandaStrings.rekomendasi,
          actionLabel: BerandaStrings.lihatSemua,
          // Pindah tab lewat state MainShell, bukan pushNamed, agar navigasi bawah tetap ada.
          onAction: () =>
              MainShell.maybeOf(context)?.pindahTab(MainShell.tabJelajah),
        ),
        const SizedBox(height: AppSizes.s),
        // 7-C1: rekomendasi kosong tetap memberi aksi lanjutan.
        if (daftar.isEmpty)
          EmptyState(
            ikon: Icons.groups_outlined,
            title: BerandaStrings.rekomendasiKosongJudul,
            message: BerandaStrings.rekomendasiKosongPesan,
            ringkas: true,
            // Paling banyak dua gerak diam di Beranda.
            mengapung: false,
            action: KetukMengecil(
              child: OutlinedButton(
                onPressed: () => MainShell.maybeOf(context)?.bukaJelajah(),
                child: const Text(BerandaStrings.lihatSemuaSirkel),
              ),
            ),
          ),
        // P6 + P7: kartu disusun per baris berisi [kolom] kartu (Row + Expanded),
        // sehingga tinggi baris mengikuti isi kartu dan tidak bisa overflow.
        for (var i = 0; i < daftar.length; i += kolom)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.m),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var j = i; j < i + kolom; j++) ...[
                  if (j > i) const SizedBox(width: AppSizes.m),
                  Expanded(
                    child: j < daftar.length
                        // 9-J9: kartu bereaksi di tepi layar.
                        ? ReaksiGulir(
                            child: SirkelCard(
                              sirkel: daftar[j],
                              compact: kolom > 1,
                              menuKonteks: true,
                              parallax: true,
                              // 9-J8: kartu membesar menjadi Detail sirkel.
                              onBuka: bukaDetailSirkel,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// 9-C8: ikon lonceng yang berayun sekali (dua ayunan yang mereda lalu diam)
/// setiap [jumlah] kabar belum dibaca bertambah. Diam saat jumlahnya berkurang
/// atau gerak dikurangi.
///
/// Dasar: Apple HIG Motion — gerak kecil yang menjawab kejadian nyata, sekali.
class LoncengBerayun extends StatefulWidget {
  const LoncengBerayun({super.key, required this.jumlah, required this.child});

  final int jumlah;
  final Widget child;

  @override
  State<LoncengBerayun> createState() => _LoncengBerayunState();
}

class _LoncengBerayunState extends State<LoncengBerayun>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ayun;

  /// Simpangan terbesar (putaran penuh = 1) dan banyaknya ayunan.
  static const _simpangan = 0.05;
  static const _ayunan = 2;

  @override
  void initState() {
    super.initState();
    _ayun = AnimationController(vsync: this, duration: AppMotion.sukses);
  }

  @override
  void didUpdateWidget(LoncengBerayun oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.jumlah <= oldWidget.jumlah) return;
    if (AppMotion.durasi(context, AppMotion.sukses) == Duration.zero) return;
    _ayun.forward(from: 0);
  }

  @override
  void dispose() {
    _ayun.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _ayun,
    // Berputar pada gantungannya (tepi atas), bukan pada pusat ikon.
    builder: (context, ikon) => Transform.rotate(
      angle:
          2 *
          math.pi *
          _simpangan *
          math.sin(_ayun.value * _ayunan * 2 * math.pi) *
          (1 - _ayun.value),
      alignment: Alignment.topCenter,
      child: ikon,
    ),
    child: widget.child,
  );
}
