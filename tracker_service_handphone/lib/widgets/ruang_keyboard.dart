import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Hanya area isi yang mengecil saat keyboard muncul.
/// Latar, footer, dan navbar tetap di tempatnya.
class RuangKeyboard extends StatelessWidget {
  const RuangKeyboard({super.key, required this.child, this.tertutup = 0});

  final Widget child;

  /// Tinggi elemen tetap di bawah area ini (mis. footer).
  final double tertutup;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: math.max(0, keyboard - tertutup)),
      child: child,
    );
  }
}
