import 'package:flutter/material.dart';

import '../../data/dummy/dummy_data.dart';
import '../../data/models/app_user.dart';
import '../shell/info_singkat.dart';
import '../shell/main_shell.dart';
import 'lencana_progres.dart';
import 'profil_strings.dart';
import 'widgets/semua_lencana_sheet.dart';

// 9-R12: kandidat info singkat dari Profil (pengajuan mentor dan lencana).
// Pemilihannya ada di pilihInfoSingkat (9-E11).

/// Lencana dianggap hampir didapat bila sisanya paling banyak sekian.
const _sisaLencanaMaks = 2;

/// Pengajuan mentor PERTAMA yang sedang ditinjau; [sisa] dari
/// `DummyData.sisaPeninjauanMentor` (null = tidak ada). Pengajuan mata kuliah
/// tambahan tidak termasuk. Cincinnya = bagian waktu tinjauan yang sudah lewat.
InfoSingkat? infoPengajuanMentor(Duration? sisa) {
  if (sisa == null) return null;
  final porsiSisa =
      sisa.inMicroseconds / DummyData.lamaPeninjauanMentor.inMicroseconds;
  return InfoSingkat(
    jenis: JenisInfo.pengajuan,
    id: 'mentor',
    judul: ProfilStrings.pengajuanMentor,
    keterangan: ProfilStrings.peranMenunggu,
    ikon: Icons.hourglass_top,
    nilai: (1 - porsiSisa).clamp(0.0, 1.0),
    // Profil sudah menampilkan status pengajuannya.
    tabLewat: const {MainShell.tabProfil},
  );
}

/// Lencana yang hampir didapat, urutannya mengikuti [daftar]
/// (`progresLencanaSaatIni`, dari yang paling dekat).
///
/// Harus sudah dimulai (nilai ≥ 1): tanpa syarat ini lencana bertarget 1 selalu
/// "Tinggal 1 lagi" untuk semua orang. Dasar: goal-gradient — dorongan terasa
/// justru setelah ada progres nyata.
List<InfoSingkat> infoLencana(
  List<ProgresLencana> daftar,
  StatusMentor status,
) => [
  for (final p in daftar)
    if (!p.didapat &&
        p.nilai >= 1 &&
        p.target - p.nilai <= _sisaLencanaMaks &&
        aksiLencana(p.id, status) != null)
      InfoSingkat(
        jenis: JenisInfo.lencana,
        id: p.id,
        judul: p.lencana.nama,
        keterangan: ProfilStrings.sisaMenujuLencana(p.target - p.nilai),
        ikon: p.lencana.ikon,
        nilai: p.rasio,
        tabLewat: {
          MainShell.tabBeranda,
          MainShell.tabProfil,
          // Ketukannya membuka tab ini: tidak ada gunanya di tab itu sendiri.
          ?tabAksiLencana(p.id),
        },
      ),
];
