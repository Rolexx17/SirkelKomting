import 'package:flutter/material.dart';

/// 9-J18: cahaya di tepi semua kaca (CahayaKaca): putih di kedua tema.
const warnaCahayaKaca = Color(0xFFFFFFFF);

/// Warna tambahan Sirkel di luar colorScheme (8-J1), dibaca lewat
/// `context.warna` atau `Theme.of(context).extension<WarnaSirkel>()!`.
///
/// Dasar: identitas dari logo — logo Sirkel adalah cincin 3 ruas indigo ·
/// kuning · ungu muda. Indigo sudah menjadi seed colorScheme; kuning menjadi
/// [aksen] dan ungu muda menjadi [lembut], sehingga warna aplikasi terasa satu
/// keluarga dengan logonya. Setiap pasangan on* memiliki kontras ≥ 4,5:1
/// terhadap latarnya (diuji di jelajah_test).
@immutable
class WarnaSirkel extends ThemeExtension<WarnaSirkel> {
  const WarnaSirkel({
    required this.aksen,
    required this.onAksen,
    required this.aksenContainer,
    required this.onAksenContainer,
    required this.lembut,
    required this.lembutContainer,
    required this.onLembutContainer,
    required this.sorotan,
    required this.onSorotan,
    required this.cincinKuning,
    required this.cincinIndigo,
    required this.cincinUngu,
  });

  /// Warna tema terang. [sorotan] mengikuti primary dari [scheme].
  factory WarnaSirkel.terang(ColorScheme scheme) => WarnaSirkel(
    aksen: const Color(0xFFF2B33D),
    onAksen: const Color(0xFF2B1D00),
    aksenContainer: const Color(0xFFFFE7B3),
    onAksenContainer: const Color(0xFF2B1D00),
    lembut: const Color(0xFF7B4E6E),
    lembutContainer: const Color(0xFFFBD9EE),
    onLembutContainer: const Color(0xFF3A1430),
    sorotan: scheme.primary,
    onSorotan: scheme.onPrimary,
    cincinKuning: const Color(0xFFFFC454),
    cincinIndigo: const Color(0xFF8492FF),
    cincinUngu: const Color(0xFFF092CE),
  );

  /// Warna tema gelap. [sorotan] mengikuti primaryContainer dari [scheme]
  /// agar kartu sorotan tidak menyilaukan di latar gelap.
  factory WarnaSirkel.gelap(ColorScheme scheme) => WarnaSirkel(
    aksen: const Color(0xFFF6C35A),
    onAksen: const Color(0xFF2B1D00),
    aksenContainer: const Color(0xFF4D3900),
    onAksenContainer: const Color(0xFFFFDEA6),
    lembut: const Color(0xFFE8B4D8),
    lembutContainer: const Color(0xFF57344F),
    onLembutContainer: const Color(0xFFFFD7F0),
    sorotan: scheme.primaryContainer,
    onSorotan: scheme.onPrimaryContainer,
    cincinKuning: const Color(0xFFFFCD6E),
    cincinIndigo: const Color(0xFF96A4FF),
    cincinUngu: const Color(0xFFF0A0D7),
  );

  /// Kuning logo: label waktu sesi, cincin hitung mundur, FAB Buat sirkel,
  /// tombol mentor (aksi jarang yang perlu menonjol).
  final Color aksen;
  final Color onAksen;

  /// Kuning lembut: ubin "Materi tuntas", label Terverifikasi, Selesai dibaca.
  final Color aksenContainer;
  final Color onAksenContainer;

  /// Ungu muda logo: progres lencana, cincin lencana belum didapat.
  final Color lembut;
  final Color lembutContainer;
  final Color onLembutContainer;

  /// Latar kartu sorotan (sesi berikutnya, ajakan mentor).
  final Color sorotan;
  final Color onSorotan;

  /// 9-J18: busur cincin logo di latar halaman (LatarHalaman). Warna logo yang
  /// lebih jernih: digambar sangat tembus pandang, indigo dan ungu aslinya
  /// menjadi keabu-abuan. Bukan untuk teks atau ikon.
  final Color cincinKuning;
  final Color cincinIndigo;
  final Color cincinUngu;

  @override
  WarnaSirkel copyWith({
    Color? aksen,
    Color? onAksen,
    Color? aksenContainer,
    Color? onAksenContainer,
    Color? lembut,
    Color? lembutContainer,
    Color? onLembutContainer,
    Color? sorotan,
    Color? onSorotan,
    Color? cincinKuning,
    Color? cincinIndigo,
    Color? cincinUngu,
  }) {
    return WarnaSirkel(
      aksen: aksen ?? this.aksen,
      onAksen: onAksen ?? this.onAksen,
      aksenContainer: aksenContainer ?? this.aksenContainer,
      onAksenContainer: onAksenContainer ?? this.onAksenContainer,
      lembut: lembut ?? this.lembut,
      lembutContainer: lembutContainer ?? this.lembutContainer,
      onLembutContainer: onLembutContainer ?? this.onLembutContainer,
      sorotan: sorotan ?? this.sorotan,
      onSorotan: onSorotan ?? this.onSorotan,
      cincinKuning: cincinKuning ?? this.cincinKuning,
      cincinIndigo: cincinIndigo ?? this.cincinIndigo,
      cincinUngu: cincinUngu ?? this.cincinUngu,
    );
  }

  /// Dipakai saat tema berganti terang ↔ gelap (AnimatedTheme) agar warna
  /// tambahan ikut berpindah halus seperti colorScheme.
  @override
  WarnaSirkel lerp(covariant ThemeExtension<WarnaSirkel>? other, double t) {
    if (other is! WarnaSirkel) return this;
    return WarnaSirkel(
      aksen: Color.lerp(aksen, other.aksen, t)!,
      onAksen: Color.lerp(onAksen, other.onAksen, t)!,
      aksenContainer: Color.lerp(aksenContainer, other.aksenContainer, t)!,
      onAksenContainer: Color.lerp(
        onAksenContainer,
        other.onAksenContainer,
        t,
      )!,
      lembut: Color.lerp(lembut, other.lembut, t)!,
      lembutContainer: Color.lerp(lembutContainer, other.lembutContainer, t)!,
      onLembutContainer: Color.lerp(
        onLembutContainer,
        other.onLembutContainer,
        t,
      )!,
      sorotan: Color.lerp(sorotan, other.sorotan, t)!,
      onSorotan: Color.lerp(onSorotan, other.onSorotan, t)!,
      cincinKuning: Color.lerp(cincinKuning, other.cincinKuning, t)!,
      cincinIndigo: Color.lerp(cincinIndigo, other.cincinIndigo, t)!,
      cincinUngu: Color.lerp(cincinUngu, other.cincinUngu, t)!,
    );
  }

  // 8.1c: ThemeData.== ikut membandingkan extensions. Tanpa == & hashCode ini
  // dua WarnaSirkel yang isinya sama dianggap berbeda, sehingga MaterialApp
  // menganggap tema berubah setiap kali dibangun ulang dan menjalankan
  // animasi tema (lerp 200 ms) tanpa perubahan apa pun.
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other.runtimeType == runtimeType &&
        other is WarnaSirkel &&
        other.aksen == aksen &&
        other.onAksen == onAksen &&
        other.aksenContainer == aksenContainer &&
        other.onAksenContainer == onAksenContainer &&
        other.lembut == lembut &&
        other.lembutContainer == lembutContainer &&
        other.onLembutContainer == onLembutContainer &&
        other.sorotan == sorotan &&
        other.onSorotan == onSorotan &&
        other.cincinKuning == cincinKuning &&
        other.cincinIndigo == cincinIndigo &&
        other.cincinUngu == cincinUngu;
  }

  @override
  int get hashCode => Object.hash(
    aksen,
    onAksen,
    aksenContainer,
    onAksenContainer,
    lembut,
    lembutContainer,
    onLembutContainer,
    sorotan,
    onSorotan,
    cincinKuning,
    cincinIndigo,
    cincinUngu,
  );
}

/// Akses singkat: `context.warna.aksen`.
extension WarnaSirkelContext on BuildContext {
  /// WarnaSirkel dari tema aktif. Tema aplikasi selalu mendaftarkannya
  /// (AppTheme), jadi aman di semua layar.
  WarnaSirkel get warna => Theme.of(this).extension<WarnaSirkel>()!;
}
