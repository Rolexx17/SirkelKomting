import 'dart:async';

import 'package:flutter/gestures.dart' show kPressTimeout, kTouchSlop;
import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/theme/bahan_isi.dart';
import 'alas_kaca.dart';
import 'kaca_buram.dart';
import 'kaca_isi.dart';

/// 9-J9: seberapa dalam elemen ditekan dan setinggi apa pantulannya. Makin
/// kecil elemennya, makin besar geraknya, agar sama-sama terlihat.
enum UkuranKetuk {
  kartu(AppMotion.skalaTekan, AppMotion.puncakKartu),
  tombol(AppMotion.skalaTekanTombol, AppMotion.puncakTombol),
  ikon(AppMotion.skalaTekanIkon, AppMotion.puncakIkon);

  const UkuranKetuk(this.tekan, this.puncak);

  /// Skala saat jari menahan.
  final double tekan;

  /// Skala tertinggi setelah dilepas, sebelum diam di 1.
  final double puncak;
}

/// Efek tekan untuk semua yang bisa diketuk (8-J1). 9-J9: [child] mengecil saat
/// ditekan, lalu MEMBAL sekali ([AppMotion.membal]) saat dilepas. Ketukan yang
/// sangat cepat tetap memantul. Bila jari bergeser (menggulir), ukurannya
/// kembali tanpa pantulan, karena itu bukan ketukan.
///
/// Memakai [Listener] (bukan GestureDetector), sehingga tidak ikut berebut
/// gesture: onTap/onPressed di dalam [child] tetap berjalan saat itu juga,
/// tidak menunggu geraknya. Hanya transform: tetangganya tidak bergeser.
///
/// Bila bertumpuk (tombol di dalam kartu), hanya yang paling dalam yang
/// bergerak. Diam bila gerak dikurangi.
///
/// Dasar: Apple HIG — setiap sentuhan dijawab seketika, dengan fisika benda
/// nyata; aesthetic–usability.
class KetukMengecil extends StatefulWidget {
  const KetukMengecil({
    super.key,
    this.ukuran,
    this.enabled = true,
    this.lepasSaatDitahan = false,
    required this.child,
  });

  /// null = dibaca dari jenis [child]: tombol ikon → ikon; tombol, chip, dan
  /// sakelar → tombol; selain itu → kartu.
  final UkuranKetuk? ukuran;

  /// false = tanpa efek. Tombol & chip yang nonaktif (onPressed null) dikenali
  /// sendiri, jadi tidak perlu diisi.
  final bool enabled;

  /// true untuk kartu di dalam MenuKonteks: saat ditahan, menu konteks
  /// menampilkan salinan kartu yang membesar. Skala tekan dilepas tepat
  /// sebelum itu agar tidak ada dua skala yang bertabrakan.
  final bool lepasSaatDitahan;
  final Widget child;

  @override
  State<KetukMengecil> createState() => KetukMengecilState();

  static UkuranKetuk _ukuranUntuk(Widget child) => switch (child) {
    IconButton() ||
    BackButton() ||
    CloseButton() ||
    PopupMenuButton() ||
    Checkbox() => UkuranKetuk.ikon,
    ButtonStyleButton() ||
    RawChip() ||
    FilterChip() ||
    ChoiceChip() ||
    InputChip() ||
    ActionChip() ||
    FloatingActionButton() ||
    Switch() => UkuranKetuk.tombol,
    _ => UkuranKetuk.kartu,
  };

  static bool _chip(Widget child) => switch (child) {
    RawChip() ||
    FilterChip() ||
    ChoiceChip() ||
    InputChip() ||
    ActionChip() => true,
    _ => false,
  };

  /// false bila [child] adalah kontrol yang sedang nonaktif.
  static bool _aktif(Widget child) => switch (child) {
    ButtonStyleButton() => child.enabled,
    IconButton() => child.onPressed != null,
    FloatingActionButton() => child.onPressed != null,
    FilterChip() => child.onSelected != null,
    ChoiceChip() => child.onSelected != null,
    ActionChip() => child.onPressed != null,
    Switch() => child.onChanged != null,
    Checkbox() => child.onChanged != null,
    SwitchListTile() => child.onChanged != null,
    CheckboxListTile() => child.onChanged != null,
    ListTile() => child.onTap != null && child.enabled,
    _ => true,
  };
}

/// Publik agar pembungkusnya (PegasTerpilih) bisa meminta pantulan tanpa
/// ketukan lewat [membal].
class KetukMengecilState extends State<KetukMengecil>
    with SingleTickerProviderStateMixin {
  // unbounded: pegas melewati 1 sebentar.
  late final AnimationController _skala = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );

  /// Sentuhan terakhir yang sudah dijawab KetukMengecil terdalam. Listener
  /// terdalam menerima kejadian lebih dulu, jadi yang di luarnya mengalah.
  static PointerEvent? _dijawab;

  int? _jari;
  Offset _awal = Offset.zero;
  Timer? _tahan;

  UkuranKetuk get _ukuran =>
      widget.ukuran ?? KetukMengecil._ukuranUntuk(widget.child);

  bool get _bergerak =>
      AppMotion.durasi(context, AppMotion.tekan) != Duration.zero;

  /// Skala saat ini (dipakai test).
  double get skala => _skala.value;

  void _turun(PointerDownEvent e) {
    if (!widget.enabled || !KetukMengecil._aktif(widget.child)) return;
    final asli = e.original ?? e;
    if (identical(asli, _dijawab)) return;
    _dijawab = asli;
    if (_jari != null || !_bergerak) return;
    _jari = e.pointer;
    _awal = e.position;
    _skala.animateTo(
      _ukuran.tekan,
      duration: AppMotion.tekan,
      curve: AppMotion.kurva,
    );
    if (widget.lepasSaatDitahan) _tahan = Timer(kPressTimeout, _batal);
  }

  void _geser(PointerMoveEvent e) {
    if (e.pointer != _jari) return;
    if ((e.position - _awal).distance > kTouchSlop) _batal();
  }

  void _lepas(PointerUpEvent e) {
    if (e.pointer != _jari) return;
    _selesai();
    _pantul();
  }

  void _dibatalkan(PointerCancelEvent e) {
    if (e.pointer == _jari) _batal();
  }

  void _selesai() {
    _tahan?.cancel();
    _tahan = null;
    _jari = null;
  }

  /// Bukan ketukan (menggulir, ditahan, dibatalkan): kembali tanpa pantulan.
  void _batal() {
    _selesai();
    _skala.animateTo(1, duration: AppMotion.pendek, curve: AppMotion.kurva);
  }

  void _pantul() => _skala.animateWith(
    AppMotion.membal(awal: _skala.value, puncak: _ukuran.puncak),
  );

  /// Memantul sekali tanpa ketukan, misalnya chip yang nilainya berganti dari
  /// menu. Diabaikan bila elemen ini sedang bergerak karena ketukan, sehingga
  /// satu aksi hanya menghasilkan satu pantulan.
  void membal() {
    if (!_bergerak || _skala.isAnimating || _jari != null) return;
    _skala.value = _ukuran.tekan;
    _pantul();
  }

  @override
  void didUpdateWidget(KetukMengecil oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Menjadi nonaktif saat ditekan: kembali ke ukuran normal.
    if (_jari != null &&
        (!widget.enabled || !KetukMengecil._aktif(widget.child))) {
      _batal();
    }
  }

  @override
  void dispose() {
    _tahan?.cancel();
    _skala.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Susunannya selalu sama (aktif atau tidak), jadi state & GlobalKey di
    // dalam [child] tidak pernah berpindah induk.
    return Listener(
      onPointerDown: _turun,
      onPointerMove: _geser,
      onPointerUp: _lepas,
      onPointerCancel: _dibatalkan,
      child: ScaleTransition(scale: _skala, child: _berkaca(context)),
    );
  }

  /// 9-J17: kartu & tombol di dalamnya membelok lebih kuat selama ditekan.
  /// 9-E16: semua chip dibungkus widget ini, jadi alas kacanya dipasang di
  /// sini, di satu tempat.
  Widget _berkaca(BuildContext context) {
    // 9-J18: semua tombol juga dibungkus widget ini, jadi bayangannya di sini.
    final isi = switch (widget.child) {
      final ButtonStyleButton tombol => BayanganTombol(
        aktif: tombol.enabled,
        child: tombol,
      ),
      final lain => lain,
    };
    if (!KacaIsi.diizinkan) return isi;
    return LingkupKetuk(
      skala: _skala,
      ditekan: _ukuran.tekan,
      child: KetukMengecil._chip(widget.child)
          ? AlasBelakang(
              sasaran: SasaranAlas.badanChip,
              bentuk: context.kacaIsi.kapsul,
              child: isi,
            )
          : isi,
    );
  }
}
