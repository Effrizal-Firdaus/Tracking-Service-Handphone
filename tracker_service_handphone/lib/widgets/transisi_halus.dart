import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:tracker_service_handphone/widgets/animasi_halus.dart';

/// 1. FADE THROUGH: antar 3 menu. Isi tiap tab tetap tersimpan.
class TabHalus extends StatefulWidget {
  final int index;
  final List<Widget> children;

  const TabHalus({super.key, required this.index, required this.children});

  @override
  State<TabHalus> createState() => _TabHalusState();
}

class _TabHalusState extends State<TabHalus>
    with SingleTickerProviderStateMixin {
  late int _tampil = widget.index;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    reverseDuration: const Duration(milliseconds: 100),
    value: 1,
  );

  @override
  void didUpdateWidget(TabHalus oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) _ganti();
  }

  Future<void> _ganti() async {
    await _controller.reverse(); // menu lama memudar
    if (!mounted) return;
    setState(() => _tampil = widget.index);
    _controller.forward(); // menu baru muncul
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final halus =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: halus,
      child: ScaleTransition(
        scale: Tween(begin: 0.95, end: 1.0).animate(halus),
        child: IndexedStack(
          index: _tampil,
          children: [
            for (var i = 0; i < widget.children.length; i++)
              TabAktif(aktif: i == _tampil, child: widget.children[i]),
          ],
        ),
      ),
    );
  }
}

/// 2. CONTAINER TRANSFORM: kartu membesar menjadi halaman.
class KartuMekar extends StatelessWidget {
  final WidgetBuilder halaman;
  final Widget Function(VoidCallback buka) kartu;
  final Color warna;
  final double radius;

  const KartuMekar({
    super.key,
    required this.halaman,
    required this.kartu,
    this.warna = Colors.white,
    this.radius = 20,
  });

  @override
  Widget build(BuildContext context) {
    return OpenContainer<Object?>(
      transitionDuration: const Duration(milliseconds: 450),
      transitionType: ContainerTransitionType.fadeThrough,
      tappable: false,
      clipBehavior: Clip.none,
      closedElevation: 0,
      openElevation: 0,
      closedColor: warna,
      middleColor: warna,
      openColor: const Color(0xFFDCE8F8),
      closedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
      closedBuilder: (context, buka) => kartu(buka),
      openBuilder: (context, _) => halaman(context),
    );
  }
}

/// Dasar untuk dua animasi halaman di bawah.
class _RuteGeser<T> extends PageRouteBuilder<T> {
  _RuteGeser({required WidgetBuilder builder, required Offset mulai})
      : super(
          transitionDuration: const Duration(milliseconds: 380),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final masuk = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            // Halaman lama ikut bergeser sedikit saat tertimpa
            final tertimpa = CurvedAnimation(
              parent: secondaryAnimation,
              curve: Curves.easeOutCubic,
            );
            return SlideTransition(
              position: Tween(begin: Offset.zero, end: const Offset(-0.06, 0))
                  .animate(tertimpa),
              child: FadeTransition(
                opacity: masuk,
                child: SlideTransition(
                  position:
                      Tween(begin: mulai, end: Offset.zero).animate(masuk),
                  child: child,
                ),
              ),
            );
          },
        );
}

/// 3. GESER NAIK DAN PUDAR: cek kode ke tracking.
class RuteHalus<T> extends _RuteGeser<T> {
  RuteHalus({required super.builder}) : super(mulai: const Offset(0, 0.12));
}

/// 4. GESER MENYAMPING: tracking ke detail atau pembayaran.
class RuteSamping<T> extends _RuteGeser<T> {
  RuteSamping({required super.builder}) : super(mulai: const Offset(0.18, 0));
}
