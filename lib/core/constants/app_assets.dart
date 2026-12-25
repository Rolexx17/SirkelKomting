/// Path semua gambar di folder `assets/`. Widget tidak boleh menulis path gambar langsung.
class AppAssets {
  AppAssets._();

  // 8-R4: logo kini digambar dari kode (LogoSirkel), jadi path logo PNG tidak
  // lagi dipakai widget. assets/images/logo.png tetap ada untuk README.

  static const onboarding1 = 'assets/illustrations/onboarding_1.png';
  static const onboarding2 = 'assets/illustrations/onboarding_2.png';
  static const onboarding3 = 'assets/illustrations/onboarding_3.png';

  static const avatarNadia = 'assets/avatars/nadia.png';
  static const avatarRaka = 'assets/avatars/raka.png';
  static const avatarSinta = 'assets/avatars/sinta.png';
  static const avatarDimas = 'assets/avatars/dimas.png';
  static const avatarLia = 'assets/avatars/lia.png';
  static const avatarKevin = 'assets/avatars/kevin.png';

  /// 9-R24: avatar yang bisa dipilih di sheet "Pilih avatar", urut abjad.
  /// `nama` dibacakan pembaca layar.
  static const avatarPilihan = <({String path, String nama})>[
    (path: 'assets/avatars/aksolotl.png', nama: 'Aksolotl'),
    (path: 'assets/avatars/anjing.png', nama: 'Anjing'),
    (path: 'assets/avatars/beruang.png', nama: 'Beruang'),
    (path: 'assets/avatars/burung_hantu.png', nama: 'Burung hantu'),
    (path: 'assets/avatars/harimau.png', nama: 'Harimau'),
    (path: 'assets/avatars/katak.png', nama: 'Katak'),
    (path: 'assets/avatars/kelinci.png', nama: 'Kelinci'),
    (path: 'assets/avatars/koala.png', nama: 'Koala'),
    (path: 'assets/avatars/kucing.png', nama: 'Kucing'),
    (path: 'assets/avatars/panda.png', nama: 'Panda'),
    (path: 'assets/avatars/pinguin.png', nama: 'Pinguin'),
    (path: 'assets/avatars/rubah.png', nama: 'Rubah'),
  ];

  static const coverKalkulus = 'assets/covers/kalkulus.png';
  static const coverStrukdat = 'assets/covers/strukdat.png';
  static const coverBasisData = 'assets/covers/basisdata.png';
  static const coverStatistika = 'assets/covers/statistika.png';
  static const coverMobile = 'assets/covers/mobile.png';
  static const coverInggris = 'assets/covers/inggris.png';

  /// Enam sampul berurutan, dipakai pemilih sampul di Buat Sirkel.
  static const covers = [
    coverKalkulus,
    coverStrukdat,
    coverBasisData,
    coverStatistika,
    coverMobile,
    coverInggris,
  ];
}
