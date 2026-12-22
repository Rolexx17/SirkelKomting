import 'package:flutter/widgets.dart';

/// Pola gerak bersama (design system): semua animasi umpan balik di aplikasi
/// mengambil durasi dan kurva dari sini agar terasa seragam.
///
/// Animasi hanya menyertai aksi pengguna (memilih, menyimpan, bergabung,
/// mengetik, menekan kartu) atau kemunculan isi layar (masuk bertahap, cincin
/// progres terisi, konfeti sekali). Semuanya selalu berhenti sendiri (tidak ada
/// animasi berulang tanpa henti) dan menjadi 0 ms bila pengguna mematikan
/// animasi (lihat [durasi]).
class AppMotion {
  AppMotion._();

  /// Perubahan kecil: ikon, angka, label.
  static const pendek = Duration(milliseconds: 150);

  /// Perubahan isi: daftar berganti, kartu muncul, bar progres.
  static const sedang = Duration(milliseconds: 250);

  /// Perpindahan besar: pil tanggal, slide minggu, ilustrasi dialog.
  static const panjang = Duration(milliseconds: 350);

  /// Kurva Material 3 untuk elemen yang masuk/berubah.
  static const kurva = Curves.easeOutCubic;

  // ---- 8-J1: pola gerak clean-playful ----

  /// Jeda antar-item saat isi layar masuk bertahap (MasukBertahap).
  static const jedaBertahap = Duration(milliseconds: 40);

  /// Item ke-[maksBertahap] dan seterusnya tampil tanpa jeda tambahan, agar
  /// daftar panjang tidak terasa lambat.
  static const maksBertahap = 6;

  /// Skala kartu saat ditekan (KetukMengecil).
  static const skalaTekan = 0.97;

  /// Cincin progres terisi dari 0 ke nilainya (CincinProgres).
  static const cincin = Duration(milliseconds: 900);

  /// Konfeti sekali meledak (gabung berhasil, materi tuntas).
  static const konfeti = Duration(milliseconds: 700);

  /// Kurva pegas: ikon simpan, kursi mendarat, centang.
  static const kurvaPegas = Curves.easeOutBack;

  // ---- 9-J6: rasa Apple ----
  // Dasar: Apple HIG Motion — gerak menjawab sentuhan & guliran, bisa disela,
  // berbasis fisika (pegas), lalu diam. Tidak ada gerak hias yang berulang.

  /// Melambat halus sampai diam, untuk elemen yang masuk (sheet, dialog, isi
  /// tab). Nilainya mendekati kurva sheet iOS.
  static const kurvaMelambat = Cubic(0.32, 0.72, 0, 1);

  /// Pegas umpan balik tekan/pilih: rasio redam ±0,56, jadi memantul sekali
  /// tipis lalu diam (ikon tab terpilih).
  static const pegasTekan = SpringDescription(
    mass: 1,
    stiffness: 380,
    damping: 22,
  );

  /// Pegas perpindahan tanpa pantul (rasio redam ±1): bisa disela dan
  /// meneruskan kecepatan gerak sebelumnya (bar Pembaca menyingkir/kembali).
  static const pegasHalus = SpringDescription(
    mass: 1,
    stiffness: 300,
    damping: 35,
  );

  /// Bottom sheet: masuk melambat, keluar lebih cepat.
  static const sheetMasuk = Duration(milliseconds: 400);
  static const sheetKeluar = Duration(milliseconds: 250);

  /// Dialog: mengecil dari [skalaDialog] ke 1 sambil memudar masuk (ala alert
  /// iOS). Saat ditutup hanya memudar, selesai di 60% pertama durasinya.
  /// 9-R9: 1,06 → 1,08, kurvanya pegas halus.
  static const dialog = Duration(milliseconds: 250);
  static const skalaDialog = 1.08;
  static const kurvaDialogKeluar = Interval(0.4, 1);

  /// Isi tab yang baru tampil membesar dari skala ini ke 1 (fade-through).
  static const skalaTab = 0.98;

  /// Angka statistik berhitung ke nilainya (AngkaBerjalan).
  static const angka = Duration(milliseconds: 600);

  /// Kolom yang salah bergoyang singkat ([ayunanGoyang] ayunan lalu diam).
  static const goyang = Duration(milliseconds: 300);
  static const ayunanGoyang = 3;

  // ---- 9-J7: rasa Apple di semua layar ----

  /// Tarik-untuk-segarkan: jeda simulasi sebelum indikator menutup lagi.
  static const segarkan = Duration(milliseconds: 700);

  /// Isi layar yang baru berganti (hasil saringan, tab, tahap form) bergeser
  /// masuk sejauh ini (px) sambil memudar.
  static const geserIsi = 16.0;

  /// Pin denah jatuh dari ketinggian ini (satuan denah) lalu memantul sekali.
  static const tinggiJatuhPin = 14.0;

  /// Pegas pin denah: rasio redam ±0,45, pantulannya terlihat jelas sekali.
  static const pegasJatuh = SpringDescription(
    mass: 1,
    stiffness: 180,
    damping: 12,
  );

  /// Pegas halus sebagai kurva (melewati tujuan ±3% lalu kembali), untuk
  /// penanda yang berpindah tempat: pil tanggal Sirkel saya.
  static const kurvaPegasHalus = Cubic(0.3, 1.15, 0.5, 1);

  /// Momen sukses singkat (centang tergambar, bintang memantul). Paling lama
  /// 600 ms agar tidak menahan pengguna.
  static const sukses = Duration(milliseconds: 600);

  // ---- 9-J8: bahan kaca & gerak khas ----

  /// Sorot cahaya di titik sentuh kaca: muncul lalu memudar sekali.
  static const sorot = Duration(milliseconds: 300);

  /// Kartu membesar menjadi halaman detail (RuteZoom), dan mengecil kembali.
  static const zoom = Duration(milliseconds: 480);
  static const zoomTutup = Duration(milliseconds: 380);

  /// Pil penanda meluncur sambil melebar ke arah tujuan, lalu menyusut pas
  /// (tab bawah, rail, tanggal, titik Onboarding).
  static const meleleh = Duration(milliseconds: 450);

  /// Banner kabar: kapsul memekar menjadi kartu, dan menyusut kembali.
  static const pulau = Duration(milliseconds: 500);

  /// Kapsul navigasi mengecil/membesar saat isi digulir.
  static const kapsul = Duration(milliseconds: 280);

  /// Isi yang masuk bertahap di atas kaca membesar dari skala ini ke 1.
  static const skalaMasuk = 0.98;

  /// Lencana yang baru didapat: cincinnya berputar terisi sekali.
  static const lencanaBaru = Duration(milliseconds: 900);

  /// Gaya animasi bottom sheet; tanpa animasi bila pengguna mematikannya.
  static AnimationStyle gayaSheet(BuildContext context) =>
      durasi(context, sheetMasuk) == Duration.zero
      ? AnimationStyle.noAnimation
      : const AnimationStyle(
          duration: sheetMasuk,
          reverseDuration: sheetKeluar,
          curve: kurvaMelambat,
          reverseCurve: kurva,
        );

  /// [durasi] apa adanya, atau [Duration.zero] bila pengguna mengaktifkan
  /// "kurangi gerak" (MediaQuery.disableAnimations) — aksesibilitas.
  static Duration durasi(BuildContext context, Duration durasi) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false
      ? Duration.zero
      : durasi;
}
