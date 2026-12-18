import 'package:flutter/material.dart';

import '../../data/dummy/dummy_data.dart';
import '../../data/models/app_user.dart';
import '../../state/auth_provider.dart';
import '../buat_sirkel/buka_buat_sirkel.dart';
import '../profil/pengajuan_mentor_screen.dart';
import 'jelajah_strings.dart';

/// Aksi lanjutan untuk mata kuliah yang belum punya sirkel, sesuai peran.
enum AksiMataKuliah {
  /// Mentor terverifikasi mata kuliah itu.
  buatSirkel,

  /// Mentor yang lolos syarat mata kuliah itu, tetapi belum terverifikasi
  /// (7-R3): membuka Kelola mata kuliah dengan mata kuliah itu tercentang.
  tambahMataKuliah,

  /// Peserta yang lolos syarat mata kuliah itu.
  jadiMentor,
}

/// Aksi tambahan untuk [mataKuliah] bagi pengguna [auth]; null bila tidak ada
/// (misalnya peserta yang belum menempuhnya, atau pengajuan masih ditinjau).
/// Dipakai EmptyState Jelajah (7-J2/7-R3) dan sheet "Mata kuliahmu" di
/// Beranda (7-C1), sehingga keduanya selalu menawarkan aksi yang sama.
AksiMataKuliah? aksiMataKuliah(AuthProvider auth, String mataKuliah) {
  switch (auth.statusMentor) {
    case StatusMentor.mentor:
      if (auth.mataKuliahTerverifikasi.contains(mataKuliah)) {
        return AksiMataKuliah.buatSirkel;
      }
      final menunggu =
          auth.statusMataKuliah(mataKuliah) == StatusMataKuliahMentor.menunggu;
      return !menunggu && DummyData.cekSyaratMentor(mataKuliah).lolos
          ? AksiMataKuliah.tambahMataKuliah
          : null;
    case StatusMentor.peserta:
      return DummyData.cekSyaratMentor(mataKuliah).lolos
          ? AksiMataKuliah.jadiMentor
          : null;
    case StatusMentor.menunggu:
      return null;
  }
}

/// Label tombol tiap aksi.
String labelAksiMataKuliah(AksiMataKuliah aksi) => switch (aksi) {
  AksiMataKuliah.buatSirkel => JelajahStrings.buatSirkel,
  AksiMataKuliah.tambahMataKuliah => JelajahStrings.tambahMataKuliah,
  AksiMataKuliah.jadiMentor => JelajahStrings.jadiMentor,
};

/// Menjalankan [aksi] untuk [mataKuliah] dari [context].
Future<void> jalankanAksiMataKuliah(
  BuildContext context,
  AksiMataKuliah aksi,
  String mataKuliah,
) async {
  switch (aksi) {
    case AksiMataKuliah.buatSirkel:
      await bukaBuatSirkel(context);
    case AksiMataKuliah.tambahMataKuliah:
      await bukaKelolaMataKuliah(context, mataKuliah: mataKuliah);
    case AksiMataKuliah.jadiMentor:
      await bukaPengajuanMentor(context);
  }
}
