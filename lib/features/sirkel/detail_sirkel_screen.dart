import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/rute_zoom.dart';
import '../../core/theme/warna_sirkel.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/suara.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/dummy/kurikulum_data.dart';
import '../../data/models/sirkel.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/bar_aksi_bawah.dart';
import '../../shared/widgets/bar_mengambang.dart';
import '../../shared/widgets/cover_image.dart';
import '../../shared/widgets/dialog_sirkel.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/ikon_simpan.dart';
import '../../shared/widgets/jalur_status.dart';
import '../../shared/widgets/judul_besar.dart';
import '../../shared/widgets/kaca_buram.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/label_status.dart';
import '../../shared/widgets/lingkup_pintasan.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/menu_kaca.dart';
import '../../shared/widgets/mode_badge.dart';
import '../../shared/widgets/pil_kaca.dart';
import '../../shared/widgets/rumah_maskot.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/sesi_card.dart';
import '../../shared/widgets/sirkel_card.dart';
import '../../shared/widgets/tombol_kaca.dart';
import '../../shared/widgets/tombol_proses.dart';
import '../../shared/widgets/user_avatar.dart';
import '../../state/auth_provider.dart';
import '../../state/materi_provider.dart';
import '../../state/notifikasi_provider.dart';
import '../../state/sirkel_provider.dart';
import '../buat_sirkel/buka_buat_sirkel.dart';
import '../maskot/jalankan_pintasan.dart';
import '../maskot/maskot_strings.dart';
import '../maskot/pintasan_maskot.dart';
import '../shell/main_shell.dart';
import '../sirkel_saya/widgets/sesi_sheet.dart';
import 'ajak_teman.dart';
import 'anggota_sheet.dart';
import 'denah_screen.dart';
import 'gabung_dialog.dart';
import 'laporan_sheet.dart';
import 'profil_mentor_sheet.dart';
import 'simpan_sirkel.dart';
import 'sirkel_layout.dart';
import 'sirkel_strings.dart';
import 'sirkel_waktu.dart';
import 'widgets/lingkaran_kursi.dart';

/// 8-J2: tinggi tepi lembar isi yang menumpuk di atas sampul (sudut atas 24),
/// sehingga isi Detail tampak seperti lembar yang ditarik ke atas sampul.
const _tumpukLembar = AppSizes.xl;

/// 9-J8: membuka Detail sirkel dari [kartu] (context sebuah [SirkelCard]):
/// kartunya membesar menjadi halaman, dan mengecil kembali saat ditutup.
/// Dipakai Jelajah, Beranda, Simpanan, dan Sirkel saya lewat
/// [SirkelCard.onBuka].
Future<void> bukaDetailSirkel(BuildContext kartu) {
  final asal = kartu.widget as SirkelCard;
  return bukaDetailSirkelDari(
    kartu,
    id: asal.sirkel.id,
    pratinjau: asal.gambar,
  );
}

/// 9-C25: sama dengan [bukaDetailSirkel], untuk kartu selain [SirkelCard]
/// (kartu sesi Beranda). [kartu] = context kartunya, [pratinjau] = gambarnya
/// tanpa aksi, dan [radius] = sudutnya.
Future<void> bukaDetailSirkelDari(
  BuildContext kartu, {
  required String id,
  required Widget pratinjau,
  double radius = AppSizes.radiusM,
}) => bukaDenganZoom(
  kartu,
  asal: kartu,
  nama: AppRoutes.detailSirkel,
  argumen: id,
  pratinjau: pratinjau,
  radius: radius,
);

/// Layar Detail Sirkel. Id sirkel dikirim lewat argumen route `/detail-sirkel`
/// (String), atau lewat [sirkelId], lalu datanya dibaca dari SirkelProvider
/// (ikut berubah saat gabung/keluar).
class DetailSirkelScreen extends StatefulWidget {
  const DetailSirkelScreen({super.key, this.sirkelId});

  /// Opsional; bila null, id dibaca dari `ModalRoute.settings.arguments`.
  final String? sirkelId;

  @override
  State<DetailSirkelScreen> createState() => _DetailSirkelScreenState();
}

class _DetailSirkelScreenState extends State<DetailSirkelScreen> {
  String? get _id =>
      widget.sirkelId ??
      switch (ModalRoute.of(context)?.settings.arguments) {
        final String id => id,
        _ => null,
      };

  /// 9-J19: bentrok disampaikan sekali untuk setiap pembukaan halaman ini, bukan
  /// sekali untuk setiap sirkel (pola yang sama dengan Buat Sirkel).
  ///
  /// Dasar: pencegahan galat (heuristik Nielsen 5) — peringatannya datang saat
  /// keputusannya dibuat, yaitu setiap kali sirkelnya dibuka.
  static int _jumlahPembukaan = 0;
  final _pembukaan = '${++_jumlahPembukaan}';

  /// true sesaat setelah pengguna bergabung di layar ini; kursinya di
  /// LingkaranKursi lalu "mendarat" berbingkai aksen (8-J2). Saat keluar,
  /// kursi itu berganti kembali menjadi kursi kosong dengan animasi skala.
  bool _baruGabung = false;

  /// 9-J9: true sejak "Gabung sirkel" ditekan sampai centangnya tergambar;
  /// selama itu tombolnya tetap TombolProses walau pengguna sudah tercatat.
  bool _prosesGabung = false;

  /// true selama indikator proses tampil (sebelum hasil gabung diketahui).
  bool _memprosesGabung = false;
  final _tombolGabung = GlobalKey<TombolProsesState>();

  /// Gulir halaman; dipakai untuk tahu kapan header sampul sudah diciutkan.
  final _gulir = ScrollController();

  /// Tinggi header sampul saat terbuka penuh (220, atau 140 di HP landscape).
  double _tinggiHeader = AppSizes.detailHeader;

  /// true bila header sudah diciutkan: judul sirkel tampil di kapsulnya, dan isi
  /// halaman lewat di balik tombol.
  bool _ciut = false;

  /// 9-C18: header harus terbuka lagi sejauh ini sebelum kapsulnya hilang, jadi
  /// guliran yang berhenti tepat di batasnya tidak membuatnya berkedip.
  static const _jarakTerbuka = AppSizes.m;

  @override
  void initState() {
    super.initState();
    _gulir.addListener(_cekCiut);
  }

  @override
  void dispose() {
    _gulir.dispose();
    super.dispose();
  }

  /// setState hanya saat status ciut berubah, bukan setiap piksel gulir.
  /// Tinggi AppBar saat diciutkan = toolbar + tepi lembar ([_tumpukLembar]).
  void _cekCiut() {
    final batas = _tinggiHeader - kToolbarHeight - _tumpukLembar;
    final ciut = _gulir.offset >= batas - (_ciut ? _jarakTerbuka : 0);
    if (ciut != _ciut) setState(() => _ciut = ciut);
  }

  void _snack(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _gabung(Sirkel sirkel) async {
    if (_prosesGabung) return;
    final sirkelProvider = context.read<SirkelProvider>();
    // Gabung ditolak bila waktunya tumpang tindih dengan sirkel yang sudah diikuti.
    final bentrok = sirkelProvider.cariBentrok(sirkel);
    if (bentrok != null) {
      // 9-J1: bentrok bisa dengan sesi yang ia ikuti ATAU yang ia pandu.
      await _infoBentrok(
        context,
        sirkel,
        bentrok,
        dipandu: sirkelProvider.adalahMentor(bentrok.id),
      );
      return;
    }
    // 9-J9: tombol berubah bentuk: menyusut → indikator (simulasi singkat) →
    // centang, semuanya ≤ 500 ms, lalu dialog. Penolakan langsung tampil
    // tanpa animasi sukses.
    final jeda = AppMotion.durasi(context, AppMotion.prosesSingkat);
    if (jeda > Duration.zero) {
      setState(() => _prosesGabung = _memprosesGabung = true);
      await Future<void>.delayed(jeda);
      if (!mounted) return;
    }
    // 9-R2: kabar lencana yang didapat karena gabung (mis. Sirkel Pertama)
    // ditahan selama dialog gabung terbuka, lalu tampil sebagai banner
    // setelah dialog ditutup — banner tidak menimpa dialog.
    final notifikasi = context.read<NotifikasiProvider>()..tahanKabar();
    try {
      // Gabung lewat provider: pengguna masuk anggota & jadwal, kursi
      // berkurang, dan semua layar yang memakai SirkelProvider ikut diperbarui.
      final hasil = sirkelProvider.gabung(sirkel.id);
      switch (hasil) {
        case HasilGabung.berhasil:
          setState(() => _memprosesGabung = false);
          await _tombolGabung.currentState?.sukses();
          if (!mounted) return;
          setState(() {
            _baruGabung = true;
            _prosesGabung = false;
          });
          await showGabungDialog(
            context,
            sirkelProvider.cari(sirkel.id) ?? sirkel,
          );
        case HasilGabung.penuh:
          _snack(SirkelStrings.gabungPenuh);
        case HasilGabung.sudahLewat:
          _snack(SirkelStrings.gabungLewat);
        case HasilGabung.bentrok:
        case HasilGabung.sudahGabung:
        case HasilGabung.tidakDitemukan:
        // 9-J3: bar bawah sirkel dibatalkan tidak menampilkan Gabung.
        case HasilGabung.dibatalkan:
          break;
      }
    } finally {
      // Ditolak: tombol melebar lagi.
      if (mounted && _prosesGabung) {
        setState(() => _prosesGabung = _memprosesGabung = false);
      }
      notifikasi.lepasKabar();
    }
  }

  // Keluar sirkel lewat konfirmasi lebih dulu, karena jadwalnya ikut terhapus.
  Future<void> _keluar(Sirkel sirkel) async {
    final yakin = await _konfirmasiKeluar(context, sirkel);
    if (yakin != true || !mounted) return;
    // Pengguna dihapus dari anggota & sirkel diikuti → sesinya hilang dari
    // jadwal. Kursinya di LingkaranKursi berganti menjadi kursi kosong
    // (animasi skala, 0 ms bila animasi dimatikan).
    final hasil = context.read<SirkelProvider>().keluar(sirkel.id);
    // 9-J1: keluar ditolak bila sesi sudah dimulai (penjaga 9-E1).
    if (hasil == HasilKeluar.sudahDimulai) {
      _snack(SirkelStrings.keluarDitolakDimulai);
      return;
    }
    if (hasil != HasilKeluar.berhasil) return;
    setState(() => _baruGabung = false);
    _snack(SirkelStrings.keluarBerhasil);
  }

  /// 9-J3: konfirmasi lalu batalkan sirkel (mentor). Berhasil → kembali ke
  /// layar sebelumnya (atau tab Jelajah bila Detail adalah halaman pertama)
  /// + SnackBar. Sirkel ditandai dibatalkan, anggota dikabari (9-E3).
  Future<void> _batalkan(Sirkel sirkel) async {
    final yakin = await _konfirmasiBatal(context, sirkel);
    if (yakin != true || !mounted) return;
    final hasil = context.read<SirkelProvider>().batalkanSirkel(sirkel.id);
    if (hasil != HasilBatal.berhasil) {
      _snack(SirkelStrings.batalkanGagal);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      MainShell.kembaliKeShell(
        context,
        (shell) => shell.pindahTab(MainShell.tabJelajah),
        tabCadangan: MainShell.tabJelajah,
      );
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(SirkelStrings.sirkelDibatalkanSnack)),
      );
  }

  /// 9-J3: dari sirkel dibatalkan ke Jelajah ber-filter mata kuliahnya (tanpa
  /// jalan buntu; EmptyState Jelajah tetap punya aksi bila kosong).
  void _cariSirkelLain(Sirkel sirkel) => MainShell.kembaliKeShell(
    context,
    (shell) => shell.bukaJelajah(mataKuliah: sirkel.mataKuliah),
    tabCadangan: MainShell.tabJelajah,
  );

  /// 9-E14: yang dikatakan maskot saat diketuk di sini; bentrok disampaikan
  /// sendiri setiap halamannya dibuka (9-J14, 9-J19), sebelum "Gabung sirkel"
  /// ditekan.
  PintasanMaskot _pintasan() {
    final provider = context.read<SirkelProvider>();
    final id = _id;
    final sirkel = id == null ? null : provider.cari(id);
    if (sirkel == null) return const PintasanMaskot(MaskotStrings.sirkelLain);
    final materi = context.read<MateriProvider>();
    return pintasanDetailSirkel(
      sirkel,
      pembukaan: _pembukaan,
      sekarang: DateTime.now(),
      // Termasuk sirkel yang ia pandu sendiri.
      diikuti: provider.sudahGabung(sirkel.id),
      dipandu: provider.adalahMentor(sirkel.id),
      bentrok: provider.cariBentrok(sirkel),
      materiId: materiUntuk(
        sirkel.mataKuliah,
        materi.semua,
        selesai: materi.selesaiDibaca,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LingkupPintasan(
    hitung: _pintasan,
    jalankan: (tujuan) => jalankanTujuan(context, tujuan),
    sesiTerlihat: (id) => id == _id,
    child: _halaman(context),
  );

  Widget _halaman(BuildContext context) {
    // 7-J3: build utama tidak lagi memakai context.watch<SirkelProvider>().
    // Data yang tetap selama halaman terbuka (judul, mentor, jadwal) dibaca
    // tanpa mendengarkan; bagian yang berubah saat gabung/keluar memakai
    // Selector di [_PantauAnggota], dan status simpan memakai context.select.
    final sirkelProvider = Provider.of<SirkelProvider>(context, listen: false);
    final id = _id;
    // P10: context.select — halaman dibangun ulang hanya saat status simpan
    // sirkel ini berubah (ikon Simpan di AppBar). Dipanggil sebelum cabang
    // "tidak ditemukan" agar selalu terdaftar di setiap build.
    final disimpan = context.select<SirkelProvider, bool>(
      (p) => id != null && p.disimpan(id),
    );
    // 9-J3: data yang bisa diubah mentor (mode ubah 9-E3) atau status
    // dibatalkan ikut membangun ulang halaman. Record dibandingkan per isi,
    // jadi gabung/keluar (anggota saja) tetap hanya membangun _PantauAnggota.
    context.select<SirkelProvider, Object?>((p) {
      final s = id == null ? null : p.cari(id);
      return s == null
          ? null
          : (
              s.judul,
              s.deskripsi,
              s.cover,
              s.waktuMulai,
              s.durasi,
              s.mode,
              s.lokasi,
              s.kuota,
              s.dibatalkan,
            );
    });
    final sirkel = id == null ? null : sirkelProvider.cari(id);
    if (sirkel == null) return const _TidakDitemukan();

    final mentorSendiri = sirkelProvider.adalahMentor(sirkel.id);
    final sekarang = DateTime.now();
    // 9-J3: menu mentor Ubah/Batalkan hanya sebelum sesi dimulai dan selama
    // sirkel belum dibatalkan.
    final bisaDiurus =
        mentorSendiri &&
        !sirkel.dibatalkan &&
        sirkel.waktuMulai.isAfter(sekarang);
    // Ajak teman hanya untuk sirkel yang masih bisa diikuti.
    final bisaDiajak = !sirkel.dibatalkan && !sirkel.sudahSelesai(sekarang);

    // P7: hanya di HP landscape header dipendekkan agar tidak memakan lebih
    // dari setengah layar. Desktop & tablet landscape tetap 220 px.
    _tinggiHeader = landscapeHp(context)
        ? AppSizes.detailHeaderLandscape
        : AppSizes.detailHeader;

    final halaman = Scaffold(
      // 9-J7: isi tergulir di belakang bar aksi kaca (BarAksiBawah).
      extendBody: true,
      // P9 (6-J5): SliverAppBar ber-pin. Saat terbuka berisi sampul
      // (parallax); saat diciutkan tersisa tombol & kapsul judul sirkel.
      body: CustomScrollView(
        controller: _gulir,
        // 9-J8: tetap bisa ditarik ke bawah (menutup halaman) walau isinya
        // muat satu layar.
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          _AppBarSampul(
            sirkel: sirkel,
            tinggi: _tinggiHeader,
            ciut: _ciut,
            disimpan: disimpan,
            // Status simpan disimpan di SirkelProvider, jadi tetap sama saat
            // Detail dibuka lagi.
            onSimpan: () => toggleSimpanSirkel(context, sirkel.id),
            onAjakTeman: bisaDiajak
                ? () => salinTautanSirkel(context, sirkel.id)
                : null,
            // Peserta: Laporkan sirkel. Mentor: Ubah/Batalkan (sebelum
            // mulai); setelah itu menu tidak ditampilkan.
            onLaporkan: mentorSendiri
                ? null
                : () => showLaporanSheet(context, sirkel.id),
            onUbah: bisaDiurus
                ? () => bukaUbahSirkel(context, sirkel.id)
                : null,
            onBatalkan: bisaDiurus ? () => _batalkan(sirkel) : null,
          ),
          // P7: di layar lebar konten dibatasi 560 px dan ditengahkan,
          // sedangkan header di atas tetap selebar layar. SliverSafeArea
          // memberi ruang bawah setinggi bar aksi.
          SliverSafeArea(
            top: false,
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.maxContentWidth,
                  ),
                  child: Padding(
                    // Atas lebih rapat: tepi lembar (24) di bawah sampul sudah
                    // memberi jarak.
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.pagePadding,
                      AppSizes.xs,
                      AppSizes.pagePadding,
                      AppSizes.pagePadding,
                    ),
                    child: _Konten(
                      sirkel: sirkel,
                      ciut: _ciut,
                      mentorSendiri: mentorSendiri,
                      baruGabung: _baruGabung,
                      // Data anggota terbaru dibaca saat sheet dibuka.
                      onLihatAnggota: () => showAnggotaSheet(
                        context,
                        sirkelProvider.cari(sirkel.id) ?? sirkel,
                      ),
                      onLihatMentor: () =>
                          showProfilMentorSheet(context, sirkel.mentor),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _PantauAnggota(
        sirkelId: sirkel.id,
        builder: (context, terbaru, diikuti) => _BarBawah(
          sirkel: terbaru,
          sudahGabung: diikuti,
          mentorSendiri: mentorSendiri,
          onGabung: () => _gabung(terbaru),
          onKeluar: () => _keluar(terbaru),
          onCariLain: () => _cariSirkelLain(terbaru),
          kunciGabung: _tombolGabung,
          prosesGabung: _prosesGabung,
          memprosesGabung: _memprosesGabung,
        ),
      ),
    );
    // 9-J8: tombol kaca, kapsul judul, dan bar aksi berbagi satu pemburaman.
    return GrupKaca(child: halaman);
  }
}

/// 7-J3: membaca jumlah anggota, sisa kursi, dan status gabung sirkel
/// [sirkelId] lewat Selector, lalu membangun [builder] dengan objek sirkel
/// terbaru dan status ikut ([diikuti]).
class _PantauAnggota extends StatelessWidget {
  const _PantauAnggota({required this.sirkelId, required this.builder});

  final String sirkelId;
  final Widget Function(BuildContext context, Sirkel sirkel, bool diikuti)
  builder;

  @override
  Widget build(BuildContext context) {
    // P10: Selector — hanya bagian ini (judul Anggota, avatar, sisa kursi,
    // tombol Gabung/Keluar) yang dibangun ulang saat gabung/keluar; bagian
    // lain Detail tidak ikut dibangun ulang. Nilai record dibandingkan per isi.
    // 9-J3: status dibatalkan ikut dipantau agar bar bawah berganti.
    return Selector<
      SirkelProvider,
      (int anggota, int sisa, bool diikuti, bool dibatalkan)
    >(
      selector: (_, p) {
        final s = p.cari(sirkelId);
        return (
          s?.anggota.length ?? 0,
          s?.sisaKursi ?? 0,
          p.sudahGabung(sirkelId),
          s?.dibatalkan ?? false,
        );
      },
      builder: (context, status, _) {
        final sirkel = Provider.of<SirkelProvider>(
          context,
          listen: false,
        ).cari(sirkelId);
        if (sirkel == null) return const SizedBox.shrink();
        return builder(context, sirkel, status.$3);
      },
    );
  }
}

/// Dialog jadwal bentrok: gabung ditolak karena waktunya tumpang tindih dengan
/// sirkel yang sudah diikuti, atau 9-J1: dengan sesi yang ia pandu ([dipandu]).
Future<void> _infoBentrok(
  BuildContext context,
  Sirkel sirkel,
  Sirkel bentrok, {
  required bool dipandu,
}) {
  final pesan = dipandu
      ? SirkelStrings.bentrokPesanDipandu
      : SirkelStrings.bentrokPesan;
  Suara.putar(NadaSuara.peringatan);
  return tampilkanDialog<void>(
    context,
    builder: (context) => AlertDialog(
      scrollable: true,
      icon: const Icon(Icons.event_busy),
      title: const Text(SirkelStrings.bentrokJudul),
      content: Text(
        pesan(
          judul: sirkel.judul,
          jadwal: jadwalRingkas(sirkel),
          judulBentrok: '${bentrok.mataKuliah} · ${bentrok.judul}',
          jadwalBentrok: jadwalRingkas(bentrok),
        ),
      ),
      actions: [
        KetukMengecil(
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(SirkelStrings.mengerti),
          ),
        ),
      ],
    ),
  );
}

/// 9-J3: konfirmasi membatalkan sirkel. true bila "Batalkan sirkel" ditekan.
Future<bool?> _konfirmasiBatal(BuildContext context, Sirkel sirkel) {
  return tampilkanDialog<bool>(
    context,
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      return AlertDialog(
        scrollable: true,
        icon: Icon(Icons.event_busy, color: scheme.error),
        title: Text(SirkelStrings.batalkanJudul(sirkel.judul)),
        content: const Text(SirkelStrings.batalkanPesan),
        actions: [
          KetukMengecil(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(SirkelStrings.kembali),
            ),
          ),
          // Aksi yang tidak bisa diurungkan berwarna error (sama dengan Keluar).
          KetukMengecil(
            child: TextButton(
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(SirkelStrings.batalkanSirkel),
            ),
          ),
        ],
      );
    },
  );
}

/// Dialog konfirmasi keluar. Mengembalikan true bila "Keluar" ditekan,
/// false untuk "Batal", dan null bila dialog ditutup dengan mengetuk di luar.
Future<bool?> _konfirmasiKeluar(BuildContext context, Sirkel sirkel) {
  return tampilkanDialog<bool>(
    context,
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      return AlertDialog(
        scrollable: true,
        title: Text(SirkelStrings.keluarJudul(sirkel.judul)),
        content: const Text(SirkelStrings.keluarPesan),
        actions: [
          KetukMengecil(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(SirkelStrings.batal),
            ),
          ),
          // Aksi yang menghapus data diberi warna error sebagai peringatan (M3).
          KetukMengecil(
            child: TextButton(
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(SirkelStrings.keluar),
            ),
          ),
        ],
      );
    },
  );
}

/// SliverAppBar Detail Sirkel: [tinggi] saat terbuka (sampul di
/// FlexibleSpaceBar), lalu menciut.
/// 9-J7: sampul melar saat ditarik melewati atas. 9-C18: setelah menciut barnya
/// tidak berlatar: isi lewat di balik tombol, kapsul judul, dan [JalurStatus].
/// 9-J8: aksinya berupa [TombolKaca] yang melayang. 9-J13: di HP sampulnya
/// memenuhi header sampai ke balik status bar (lihat [_SampulDetail]).
/// Judul sirkel membal keluar di [KapsulJudul] hanya saat [ciut]. Aksi: kembali
/// (bawaan), Ajak teman (9-J3), Simpan, dan menu Lainnya (peserta: Laporkan
/// sirkel; mentor sebelum mulai: Ubah/Batalkan sirkel), semuanya bertooltip.
class _AppBarSampul extends StatelessWidget {
  const _AppBarSampul({
    required this.sirkel,
    required this.tinggi,
    required this.ciut,
    required this.disimpan,
    required this.onSimpan,
    this.onAjakTeman,
    this.onLaporkan,
    this.onUbah,
    this.onBatalkan,
  });

  final Sirkel sirkel;
  final double tinggi;
  final bool ciut;
  final bool disimpan;
  final VoidCallback onSimpan;

  /// null = tombol Ajak teman tidak tampil (sirkel dibatalkan/selesai).
  final VoidCallback? onAjakTeman;

  /// null = item menu tidak tampil. Menu disembunyikan bila semuanya null.
  final VoidCallback? onLaporkan;
  final VoidCallback? onUbah;
  final VoidCallback? onBatalkan;

  /// Ikon status bar gelap di atas sampul (semua sampul berwarna muda), juga di
  /// tema gelap.
  static const _ikonDiSampul = SystemUiOverlayStyle(
    statusBarBrightness: Brightness.light,
    statusBarIconBrightness: Brightness.dark,
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bisaKembali = ModalRoute.of(context)?.canPop ?? false;
    final laporkan = onLaporkan;
    final ubah = onUbah;
    final batalkan = onBatalkan;
    final adaMenu = laporkan != null || ubah != null || batalkan != null;
    final ajak = onAjakTeman;

    return SliverAppBar(
      pinned: true,
      stretch: true,
      systemOverlayStyle: context.isCompact && !ciut ? _ikonDiSampul : null,
      // Alfa 0: tanpa latar, tetapi ikon status bar mengikuti surface.
      backgroundColor: scheme.surface.withValues(alpha: 0),
      centerTitle: true,
      titleSpacing: AppSizes.s,
      clipBehavior: Clip.none,
      expandedHeight: tinggi,
      // Tombol kembali bawaan (BackButton) berlatar kaca agar terbaca di atas
      // sampul; null bila Detail adalah halaman pertama.
      leading: bisaKembali ? const TombolKaca(child: BackButton()) : null,
      title: KapsulJudul(
        tampil: ciut,
        // 9-C16: maskot pindah ke sini dari baris judulnya.
        awalan: context.maskotNyala
            ? RumahMaskot(ukuran: RumahMaskot.kecil, tampil: ciut)
            : null,
        child: Text(
          sirkel.judul,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      actions: [
        if (ajak != null) ...[
          TombolKaca(
            child: IconButton(
              tooltip: SirkelStrings.ajakTeman,
              onPressed: ajak,
              icon: Icon(Icons.share_outlined, color: scheme.onSurface),
            ),
          ),
          const SizedBox(width: AppSizes.xs),
        ],
        TombolKaca(
          child: IconButton(
            tooltip: disimpan
                ? SirkelStrings.hapusSimpanan
                : SirkelStrings.simpan,
            onPressed: onSimpan,
            // Pola gerak ikon simpan bersama (IkonSimpan), sama dengan Detail
            // Materi.
            icon: IkonSimpan(
              disimpan: disimpan,
              ukuran: TombolKaca.ukuranIkon,
              // 9-J13: di atas kaca cair hanya onSurface; tersimpan terbaca
              // dari ikonnya yang terisi.
              warna: scheme.onSurface,
            ),
          ),
        ),
        if (adaMenu) ...[
          const SizedBox(width: AppSizes.xs),
          TombolKaca(
            // 9-J12: PopupMenuButton dengan bahan kaca yang sama dengan menu
            // Jelajah (IsiMenuKaca); latar bawaannya tembus pandang.
            child: PopupMenuButton<void>(
              tooltip: SirkelStrings.lainnya,
              iconSize: TombolKaca.ukuranIkon,
              padding: EdgeInsets.zero,
              icon: Icon(Icons.more_vert, color: scheme.onSurface),
              color: Colors.transparent,
              shape: AppTheme.bentukMenu,
              clipBehavior: Clip.antiAlias,
              menuPadding: EdgeInsets.zero,
              popUpAnimationStyle: AnimationStyle.noAnimation,
              itemBuilder: (_) => [
                IsiMenuKaca(
                  children: [
                    if (ubah != null)
                      PopupMenuItem<void>(
                        onTap: ubah,
                        padding: PanelMenuKaca.jarakBaris,
                        child: const ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.edit_outlined),
                          title: Text(SirkelStrings.ubahSirkel),
                        ),
                      ),
                    if (batalkan != null)
                      PopupMenuItem<void>(
                        onTap: batalkan,
                        padding: PanelMenuKaca.jarakBaris,
                        // 9-J16: aksi merusak berwarna error & berhuruf tebal,
                        // sama dengan dialog konfirmasinya.
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          iconColor: scheme.error,
                          textColor: scheme.error,
                          leading: const Icon(Icons.event_busy_outlined),
                          title: const Text(
                            SirkelStrings.batalkanSirkel,
                            style: PanelMenuKaca.tebal,
                          ),
                        ),
                      ),
                    if (laporkan != null)
                      PopupMenuItem<void>(
                        onTap: laporkan,
                        padding: PanelMenuKaca.jarakBaris,
                        child: const ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.flag_outlined),
                          title: Text(SirkelStrings.laporkan),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(width: AppSizes.s),
      ],
      // 8-J2: tepi atas lembar isi menumpuk 24 px di atas sampul. 9-E15:
      // lembarnya LatarHalaman sendiri, jadi sampulnya yang dipotong
      // ([_PotongLembar]) dan di sini cukup ruangnya.
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(_tumpukLembar),
        child: SizedBox(height: _tumpukLembar),
      ),
      flexibleSpace: Stack(
        fit: StackFit.expand,
        children: [
          // Di belakang sampul, yang masih pekat selama header terbuka.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: JalurStatus(
              tampil: ciut,
              penuh: JalurStatus.penuhBar,
              pudar: JalurStatus.pudarBar,
            ),
          ),
          ClipPath(
            clipper: const _PotongLembar(),
            child: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: _SampulDetail(path: sirkel.cover),
            ),
          ),
        ],
      ),
    );
  }
}

/// Memotong sampul header di tepi bawahnya: pita setinggi [_tumpukLembar] bersudut
/// atas membulat dibiarkan kosong, sehingga isi Detail tampak seperti lembar yang
/// ditarik ke atas sampul. Karena sampulnya yang dipotong (bukan ditutup warna),
/// lembar itu menyatu dengan LatarHalaman.
class _PotongLembar extends CustomClipper<Path> {
  const _PotongLembar();

  @override
  Path getClip(Size size) {
    const sudut = Radius.circular(_tumpukLembar);
    final atas = size.height - _tumpukLembar;
    return Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..arcToPoint(
        Offset(size.width - _tumpukLembar, atas),
        radius: sudut,
        clockwise: false,
      )
      ..lineTo(_tumpukLembar, atas)
      ..arcToPoint(Offset(0, size.height), radius: sudut, clockwise: false)
      ..close();
  }

  @override
  bool shouldReclip(_PotongLembar oldClipper) => false;
}

/// Isi header Detail. 9-J13: di HP sampulnya penuh dari tepi ke tepi sampai ke
/// balik status bar, seperti sampul di kartu yang membesar menjadi halaman ini.
///
/// 9-J8: di layar lebar (≥ 600 px) sampulnya berupa kartu bersudut 24 (maks 560
/// px). 9-E15: langsung di atas LatarHalaman, yang gambarnya sampul yang sama.
///
/// Dasar: Apple HIG — gambar utama memenuhi lebar layar HP; bingkai di dalam
/// bingkai membuatnya terlihat lebih kecil daripada di kartunya.
class _SampulDetail extends StatelessWidget {
  const _SampulDetail({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    if (context.isCompact) {
      return CoverImage(
        path: path,
        width: double.infinity,
        height: double.infinity,
        radius: 0,
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSizes.pagePadding,
        MediaQuery.paddingOf(context).top + AppSizes.xs,
        AppSizes.pagePadding,
        _tumpukLembar + AppSizes.sm,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: CoverImage(
            path: path,
            width: double.infinity,
            height: double.infinity,
            radius: AppSizes.radiusM,
          ),
        ),
      ),
    );
  }
}

class _Konten extends StatelessWidget {
  const _Konten({
    required this.sirkel,
    required this.ciut,
    required this.mentorSendiri,
    required this.baruGabung,
    required this.onLihatAnggota,
    required this.onLihatMentor,
  });

  final Sirkel sirkel;

  /// true = judulnya sudah tampil di bar, jadi maskotnya juga di sana.
  final bool ciut;
  final bool mentorSendiri;
  final bool baruGabung;
  final VoidCallback onLihatAnggota;
  final VoidCallback onLihatMentor;

  /// Diameter maksimum LingkaranKursi di Detail.
  static const _ukuranLingkaran = 220.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final online = sirkel.mode == ModeBelajar.online;
    final sekarang = DateTime.now();
    // Eyebrow "MATA KULIAH · SEMESTER N" (semester dari kurikulum; bila mata
    // kuliah tidak ada di kurikulum cukup nama mata kuliah).
    final semester = KurikulumData.cari(sirkel.mataKuliah)?.semester;
    final eyebrow = semester == null
        ? sirkel.mataKuliah
        : SirkelStrings.mataKuliahSemester(
            sirkel.mataKuliah,
            AppStrings.labelSemester(semester),
          );

    final jadwal = _UbinInfo(
      icon: Icons.calendar_today_outlined,
      label: SirkelStrings.jadwal,
      value: jadwalPanjang(sirkel),
      // Keterangan relatif: "3 hari lagi", "Hari ini", "Sedang berlangsung",
      // "Sudah selesai".
      subtitle: keteranganWaktu(sirkel, sekarang),
      warnaSubtitle: warnaTahap(scheme, tahapSesi(sirkel, sekarang)),
    );
    // Keterangan tautan online berubah saat gabung/keluar.
    final lokasi = _PantauAnggota(
      sirkelId: sirkel.id,
      builder: (context, _, diikuti) => _UbinInfo(
        icon: online ? Icons.videocam : Icons.place,
        label: SirkelStrings.lokasi,
        value: sirkel.lokasi,
        subtitle: _keteranganLokasi(online, diikuti),
        // Sirkel offline: buka denah gedung dengan ruang tujuan (6-J4).
        aksi: online
            ? null
            : KetukMengecil(
                child: TextButton.icon(
                  onPressed: () => bukaDenah(context, sirkel),
                  icon: const Icon(Icons.map_outlined),
                  label: const Text(SirkelStrings.lihatDenah),
                ),
              ),
      ),
    );

    // Isi tampil bertahap saat halaman dibuka (8-J2).
    return MasukBertahap(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 9-C16: rumah maskot di kanan judul sirkel.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        eyebrow.toUpperCase(),
                        // 9-E15: onSurfaceVariant, karena primary kurang kontras
                        // langsung di atas gambar latar.
                        style: text.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSizes.xs),
                      Text(
                        sirkel.judul,
                        style: text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                if (context.maskotNyala) ...[
                  const SizedBox(width: AppSizes.sm),
                  RumahMaskot(tampil: !ciut),
                ],
              ],
            ),
            const SizedBox(height: AppSizes.sm),
            // Label statis (bukan Chip yang tampak seperti tombol): ModeBadge +
            // level.
            Row(
              children: [
                // Versi polos agar rata kiri dengan judul.
                ModeBadge(mode: sirkel.mode, polos: true),
                const SizedBox(width: AppSizes.sm),
                Icon(
                  Icons.signal_cellular_alt,
                  size: AppSizes.iconS,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSizes.xs),
                Text(
                  sirkel.level,
                  style: text.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            // 9-J3: sirkel dibatalkan diberi label status error di header.
            if (sirkel.dibatalkan) ...[
              const SizedBox(height: AppSizes.sm),
              PilKaca(
                child: LabelStatus(
                  JenisStatus.dibatalkan,
                  gaya: text.titleSmall,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSizes.xl),
        _PantauAnggota(
          sirkelId: sirkel.id,
          builder: (context, terbaru, diikuti) =>
              _bagianAnggota(context, terbaru, diikuti),
        ),
        const SizedBox(height: AppSizes.xl),
        _KartuMentor(sirkel: sirkel, onTap: onLihatMentor),
        const SizedBox(height: AppSizes.m),
        // Jadwal & lokasi sebagai dua ubin bersebelahan dengan tinggi sama.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: jadwal),
              const SizedBox(width: AppSizes.sm),
              Expanded(child: lokasi),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.xl),
        // 9-E16: teks panjang tidak langsung di atas cincin latar.
        KartuKaca(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(SirkelStrings.tentang, style: text.titleMedium),
                const SizedBox(height: AppSizes.s),
                Text(
                  sirkel.deskripsi,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Judul "Anggota (n/kuota)", LingkaranKursi dari data [sirkel] terbaru, dan
  /// keterangan kursi kosong (dibangun ulang lewat Selector saat gabung/keluar).
  Widget _bagianAnggota(BuildContext context, Sirkel sirkel, bool diikuti) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final idPengguna = context.watch<AuthProvider>().pengguna?.id;
    final indeksPengguna = sirkel.anggota.indexWhere((a) => a.id == idPengguna);
    // Ajakan hanya untuk yang masih bisa gabung (bukan mentor, belum ikut,
    // masih ada kursi, sesi belum selesai).
    final bisaGabung =
        !mentorSendiri &&
        !diikuti &&
        !sirkel.penuh &&
        !sirkel.sudahSelesai(DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: SirkelStrings.anggota(sirkel.anggota.length, sirkel.kuota),
          actionLabel: SirkelStrings.lihat,
          onAction: onLihatAnggota,
        ),
        const SizedBox(height: AppSizes.sm),
        // 9-J8: lingkaran kursi di atas panel kaca; warna di baliknya sampul
        // sirkel ini (9-E15: dari LatarHalaman, tidak diburamkan dua kali).
        KartuKaca(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.m),
            child: Center(
              child: LayoutBuilder(
                builder: (context, constraints) => LingkaranKursi(
                  kuota: sirkel.kuota,
                  anggota: sirkel.anggota,
                  ukuran: constraints.maxWidth < _ukuranLingkaran
                      ? constraints.maxWidth
                      : _ukuranLingkaran,
                  // Kursi pengguna yang baru gabung di layar ini "mendarat".
                  sorotIndeks: baruGabung && indeksPengguna >= 0
                      ? indeksPengguna
                      : null,
                  // Ketuk lingkaran = "Lihat" (daftar anggota).
                  onTap: onLihatAnggota,
                ),
              ),
            ),
          ),
        ),
        if (sirkel.sisaKursi > 0) ...[
          const SizedBox(height: AppSizes.sm),
          Text(
            SirkelStrings.kursiKosong(sirkel.sisaKursi),
            textAlign: TextAlign.center,
            style: text.titleSmall,
          ),
        ],
        if (bisaGabung) ...[
          const SizedBox(height: AppSizes.xs),
          // Dasar: show, don't tell — kursi kosong yang digambar putus-putus
          // menunjukkan tempat pengguna di sirkel ini.
          Text(
            sirkel.kuota > LingkaranKursi.maksKursi
                ? SirkelStrings.ajakanKursiBanyak
                : SirkelStrings.ajakanKursi,
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }

  // Offline: cukup "Di area kampus". Online: keterangan tautan sesuai peran.
  String? _keteranganLokasi(bool online, bool sudahGabung) {
    if (!online) return SirkelStrings.areaKampus;
    if (mentorSendiri) return SirkelStrings.tautanUntukMentor;
    return sudahGabung
        ? SirkelStrings.tautanDariMentor
        : SirkelStrings.tautanSetelahGabung;
  }
}

/// Ubin info Detail (8-J2): ikon dalam lingkaran tonal, label kecil, nilai,
/// keterangan opsional, dan aksi opsional di bawahnya (mis. "Lihat denah").
class _UbinInfo extends StatelessWidget {
  const _UbinInfo({
    required this.icon,
    required this.label,
    required this.value,
    this.subtitle,
    this.warnaSubtitle,
    this.aksi,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? subtitle;
  final Color? warnaSubtitle;
  final Widget? aksi;

  static const _ukuranIkon = 36.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final keterangan = subtitle;
    final tombol = aksi;

    return KartuKaca(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: _ukuranIkon,
              height: _ukuranIkon,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: AppSizes.iconS + AppSizes.xs,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppSizes.s),
            Text(
              label,
              style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            Text(
              value,
              style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (keterangan != null)
              Text(
                keterangan,
                style: text.bodySmall?.copyWith(
                  color: warnaSubtitle ?? scheme.onSurfaceVariant,
                ),
              ),
            if (tombol != null) ...[
              const Spacer(),
              const SizedBox(height: AppSizes.xs),
              tombol,
            ],
          ],
        ),
      ),
    );
  }
}

/// Kartu mentor tonal: identitas, label Terverifikasi (pil aksenContainer)
/// + nilai, dan rating dari ulasan. Ketuk untuk membuka profil mentor.
class _KartuMentor extends StatelessWidget {
  const _KartuMentor({required this.sirkel, required this.onTap});

  final Sirkel sirkel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warna = context.warna;
    final text = Theme.of(context).textTheme;
    final mentor = sirkel.mentor;
    // Rating = rata-rata ulasan, sama dengan urutan "Rating mentor" di Jelajah.
    final rating = DummyData.ratingMentor(mentor.id);
    final terverifikasi = DummyData.mataKuliahTerverifikasi(mentor.id)
        .contains(sirkel.mataKuliah);
    final nilai = DummyData.nilaiMataKuliah(mentor.id, sirkel.mataKuliah);
    final kecil = text.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    return KetukMengecil(
      child: KartuKaca(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.m),
            child: Row(
              children: [
                UserAvatar(
                  imagePath: mentor.avatar,
                  nama: mentor.nama,
                  size: AppSizes.avatarM,
                ),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mentor.nama,
                        style: text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        SirkelStrings.prodiAngkatan(
                          mentor.prodi,
                          mentor.angkatan,
                        ),
                        style: kecil,
                      ),
                      if (terverifikasi && nilai != null) ...[
                        const SizedBox(height: AppSizes.s),
                        // Label Terverifikasi berlatar aksenContainer (warna
                        // dari logo) agar kepercayaan pada mentor menonjol.
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.s,
                            vertical: AppSizes.xs,
                          ),
                          decoration: ShapeDecoration(
                            color: warna.aksenContainer,
                            shape: const StadiumBorder(),
                          ),
                          child: _BarisIkon(
                            ikon: Icons.verified,
                            warnaIkon: warna.onAksenContainer,
                            teks: SirkelStrings.terverifikasi(
                              nilai,
                              sirkel.mataKuliah,
                            ),
                            gaya: text.labelMedium?.copyWith(
                              color: warna.onAksenContainer,
                              fontWeight: FontWeight.w700,
                            ),
                            ringkas: true,
                          ),
                        ),
                      ],
                      if (rating != null) ...[
                        const SizedBox(height: AppSizes.xs),
                        _BarisIkon(
                          ikon: Icons.star_rounded,
                          warnaIkon: scheme.tertiary,
                          teks: SirkelStrings.ratingUlasan(
                            SirkelStrings.angkaRating(rating),
                            DummyData.jumlahUlasan(mentor.id),
                          ),
                          gaya: kecil,
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  semanticLabel: SirkelStrings.lihatProfilMentor,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ikon kecil + teks satu baris (dipakai baris kepercayaan kartu mentor).
class _BarisIkon extends StatelessWidget {
  const _BarisIkon({
    required this.ikon,
    required this.warnaIkon,
    required this.teks,
    this.gaya,
    this.ringkas = false,
  });

  final IconData ikon;
  final Color warnaIkon;
  final String teks;
  final TextStyle? gaya;

  /// true = selebar isinya (di dalam pil), bukan selebar induk.
  final bool ringkas;

  @override
  Widget build(BuildContext context) {
    final tulisan = Text(
      teks,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: gaya,
    );
    return Row(
      mainAxisSize: ringkas ? MainAxisSize.min : MainAxisSize.max,
      children: [
        Icon(ikon, size: AppSizes.iconS, color: warnaIkon),
        const SizedBox(width: AppSizes.xs),
        if (ringkas) Flexible(child: tulisan) else Expanded(child: tulisan),
      ],
    );
  }
}

/// Bar bawah tetap ([BarAksiBawah]), isinya mengikuti status (9-J1 lengkap):
/// - Kamu mentor: "Lihat jadwal"; saat berlangsung aksi masuk sesi/denah.
/// - Sudah selesai: tombol nonaktif.
/// - Sedang berlangsung + anggota: "Masuk sesi" (online) / "Lihat denah"
///   (offline), TANPA Keluar sirkel.
/// - Sedang berlangsung + bukan anggota: tombol nonaktif "Sedang berlangsung"
///   dengan label status berlangsung di kiri.
/// - Mendatang: Kamu anggota ("Keluar sirkel", warna error), Penuh (Gabung
///   nonaktif, label status Penuh), atau "Gabung sirkel".
class _BarBawah extends StatelessWidget {
  const _BarBawah({
    required this.sirkel,
    required this.sudahGabung,
    required this.mentorSendiri,
    required this.onGabung,
    required this.onKeluar,
    required this.onCariLain,
    required this.kunciGabung,
    required this.prosesGabung,
    required this.memprosesGabung,
  });

  final Sirkel sirkel;
  final bool sudahGabung;
  final bool mentorSendiri;
  final VoidCallback onGabung;
  final VoidCallback onKeluar;

  /// 9-J3: "Cari sirkel lain" untuk sirkel dibatalkan.
  final VoidCallback onCariLain;

  /// 9-C18: jarak keterangan di kiri dari tepi kapsul (di luar jarak isinya) &
  /// dari tombolnya, dan lebar paling sempitnya. Label tombol yang lebih panjang
  /// dari sisanya terlipat dua baris.
  static const _jarakKeterangan = AppSizes.s;
  static const _jarakTombol = AppSizes.sm;
  static const _lebarKeterangan = 56.0;

  /// 9-J9: tombol Gabung yang berubah bentuk (lihat _gabung).
  final GlobalKey<TombolProsesState> kunciGabung;
  final bool prosesGabung;
  final bool memprosesGabung;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    // 9-J3: sirkel dibatalkan → tombol nonaktif "Sirkel dibatalkan" + "Cari
    // sirkel lain" (tanpa Gabung/Keluar/Masuk sesi; tidak ada jalan buntu).
    if (sirkel.dibatalkan) {
      Widget teksTombol(String teks) => Text(
        teks,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
      );
      return BarAksiBawah(
        child: Row(
          children: [
            Expanded(
              child: KetukMengecil(
                key: const ValueKey('dibatalkan'),
                child: FilledButton(
                  onPressed: null,
                  child: teksTombol(SirkelStrings.sirkelDibatalkan),
                ),
              ),
            ),
            const SizedBox(width: AppSizes.sm),
            Expanded(
              child: KetukMengecil(
                child: OutlinedButton(
                  onPressed: onCariLain,
                  child: teksTombol(SirkelStrings.cariSirkelLain),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Gabung hanya aktif bila masih ada kursi; sirkel yang sudah selesai tidak
    // bisa digabung lagi.
    final bisaGabung = !sirkel.penuh;
    final sekarang = DateTime.now();
    final selesai = sirkel.sudahSelesai(sekarang);
    final berlangsung = sirkel.sedangBerlangsung(sekarang);
    // 9-J1: bukan anggota tidak bisa bergabung ke sesi yang sudah dimulai.
    final berlangsungBukanAnggota =
        berlangsung && !sudahGabung && !mentorSendiri;
    // Aksi masuk sesi (sama dengan Sirkel saya): online → sheet sesi,
    // offline → denah.
    Widget aksiSesi(String kunci) => TombolAksiSesi(
      key: ValueKey(kunci),
      sirkel: sirkel,
      sesi: sirkel.sesi,
      sekarang: sekarang,
      // 9-J2: tanpa "Lihat detail sirkel" agar Detail tidak bertumpuk.
      onBukaSesi: () => showSesiSheet(
        context,
        sirkel: sirkel,
        sesi: sirkel.sesi,
        tampilkanLihatDetail: false,
      ),
    );
    final label = mentorSendiri
        ? SirkelStrings.kamuMentor
        : sudahGabung
        ? SirkelStrings.kamuAnggota
        // 8-J2: sirkel gratis ditulis jelas di samping sisa kursi.
        : SirkelStrings.gratis;

    // 6-J5: susunan & padding bar mengikuti BarAksiBawah (acuan bersama).
    return BarAksiBawah(
      // P7: LayoutBuilder — tombolnya memakai sisa lebar setelah keterangan.
      child: LayoutBuilder(
        builder: (context, batas) => Row(
          children: [
            const SizedBox(width: _jarakKeterangan),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  // 9-J1: bukan anggota saat sesi berlangsung → label status
                  // berlangsung (pengganti sisa kursi).
                  if (berlangsungBukanAnggota)
                    LabelStatus(JenisStatus.berlangsung, gaya: text.titleMedium)
                  else
                    // Umpan balik: sisa kursi berhitung turun saat bergabung
                    // (dan naik saat keluar). Tween awal begin = end, jadi tidak
                    // beranimasi saat halaman dibuka.
                    TweenAnimationBuilder<int>(
                      tween: IntTween(
                        begin: sirkel.sisaKursi,
                        end: sirkel.sisaKursi,
                      ),
                      duration: AppMotion.durasi(context, AppMotion.panjang),
                      curve: AppMotion.kurva,
                      // "Penuh" memakai label status bersama (error + ikon).
                      builder: (context, sisa, _) => sisa <= 0
                          ? LabelStatus(
                              JenisStatus.penuh,
                              gaya: text.titleMedium,
                            )
                          : Text(
                              SirkelStrings.sisaKursi(sisa),
                              style: text.titleMedium,
                            ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: _jarakTombol),
            // Umpan balik: tombol Gabung ↔ Keluar sirkel berganti dengan fade.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth:
                    batas.maxWidth -
                    _jarakKeterangan -
                    _jarakTombol -
                    _lebarKeterangan,
              ),
              child: AnimatedSwitcher(
                duration: AppMotion.durasi(context, AppMotion.sedang),
                // Mentor tidak bisa bergabung/keluar dari sirkelnya sendiri.
                child: mentorSendiri
                    ? berlangsung
                          ? aksiSesi('mentor-berlangsung')
                          : KetukMengecil(
                              key: const ValueKey('mentor'),
                              child: OutlinedButton(
                                onPressed: () =>
                                    Navigator.of(context)
                                        .pushNamed(AppRoutes.sirkelSaya),
                                child: const Text(SirkelStrings.lihatJadwal),
                              ),
                            )
                    : selesai
                    ? const KetukMengecil(
                        key: ValueKey('selesai'),
                        child: FilledButton(
                          onPressed: null,
                          child: Text(SirkelStrings.sudahSelesai),
                        ),
                      )
                    : berlangsung && sudahGabung
                    ? aksiSesi('anggota-berlangsung')
                    : berlangsung
                    ? const KetukMengecil(
                        key: ValueKey('berlangsung'),
                        child: FilledButton(
                          onPressed: null,
                          child: Text(SirkelStrings.sedangBerlangsung),
                        ),
                      )
                    // 9-J9: selama centang tergambar tombol Gabung belum diganti.
                    : sudahGabung && !prosesGabung
                    // Aksi merusak (menghapus jadwal) berwarna error, sama dengan
                    // tombol Keluar di dialog konfirmasinya.
                    ? KetukMengecil(
                        key: const ValueKey('anggota'),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: scheme.error,
                            side: BorderSide(color: scheme.error),
                          ),
                          onPressed: onKeluar,
                          child: const Text(SirkelStrings.keluarSirkel),
                        ),
                      )
                    : KeyedSubtree(
                        key: const ValueKey('gabung'),
                        child: TombolProses(
                          key: kunciGabung,
                          label: SirkelStrings.gabung,
                          memproses: memprosesGabung,
                          onPressed: bisaGabung ? onGabung : null,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ditampilkan bila id sirkel kosong atau tidak ada di data.
class _TidakDitemukan extends StatelessWidget {
  const _TidakDitemukan();

  @override
  Widget build(BuildContext context) {
    // 6-J5: tampilan kosong seragam lewat EmptyState. 7-J4: aksi "Kembali ke
    // Jelajah" menutup halaman di atas MainShell lalu membuka tab Jelajah
    // (filter yang sedang dipakai tetap); tanpa MainShell di bawahnya, kembali
    // satu halaman atau diganti MainShell di tab Jelajah.
    return HalamanJudulBesar(
      judul: SirkelStrings.judulDetail,
      child: EmptyState(
        title: SirkelStrings.tidakDitemukan,
        message: SirkelStrings.tidakDitemukanPesan,
        action: KetukMengecil(
          child: OutlinedButton(
            onPressed: () => MainShell.kembaliKeShell(
              context,
              (shell) => shell.pindahTab(MainShell.tabJelajah),
              tabCadangan: MainShell.tabJelajah,
            ),
            child: const Text(SirkelStrings.kembaliKeJelajah),
          ),
        ),
      ),
    );
  }
}
