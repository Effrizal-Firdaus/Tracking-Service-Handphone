import 'package:flutter/material.dart';

/// Admin memakai warna asli (biru). Teknisi: semua biru menjadi ungu tua.
class WarnaPeran {
  static bool teknisi = false;
}

Color warnaPeran(Color warna) {
  if (!WarnaPeran.teknisi) return warna;
  final hsl = HSLColor.fromColor(warna);
  return hsl.withHue(262).toColor();
}
