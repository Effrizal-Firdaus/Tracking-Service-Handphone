import 'package:flutter/material.dart';

/// Penanda apakah sebuah tab sedang terlihat.
class TabAktif extends InheritedWidget {
  final bool aktif;

  const TabAktif({super.key, required this.aktif, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TabAktif>()?.aktif ?? true;

  @override
  bool updateShouldNotify(TabAktif oldWidget) => oldWidget.aktif != aktif;
}

/// 1. MUNCUL BERURUTAN: isi muncul satu per satu dari bawah (sekali saja).
class MunculBerurutan extends StatefulWidget {
  final int urutan;
  final Widget child;

  const MunculBerurutan({super.key, required this.urutan, required this.child});

  @override
  State<MunculBerurutan> createState() => _MunculBerurutanState();
}

class _MunculBerurutanState extends State<MunculBerurutan>
    with SingleTickerProviderStateMixin {
  late final int _jeda = 90 * widget.urutan;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 450 + _jeda),
  );

  late final Animation<double> _animasi = CurvedAnimation(
    parent: _controller,
    curve: Interval(_jeda / (450 + _jeda), 1, curve: Curves.easeOutCubic),
  );

  bool _sudahMulai = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_sudahMulai && TabAktif.of(context)) {
      _sudahMulai = true;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animasi,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.15), end: Offset.zero)
            .animate(_animasi),
        child: widget.child,
      ),
    );
  }
}

/// 2. EFEK TEKAN: mengecil sedikit saat disentuh. Fungsi tombol tidak berubah.
class EfekTekan extends StatefulWidget {
  final Widget child;

  const EfekTekan({super.key, required this.child});

  @override
  State<EfekTekan> createState() => _EfekTekanState();
}

class _EfekTekanState extends State<EfekTekan> {
  bool _ditekan = false;
  Offset _awal = Offset.zero;

  void _atur(bool nilai) {
    if (mounted && _ditekan != nilai) setState(() => _ditekan = nilai);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (e) {
        _awal = e.position;
        _atur(true);
      },
      onPointerMove: (e) {
        if ((e.position - _awal).distance > 10) _atur(false); // sedang scroll
      },
      onPointerUp: (_) => _atur(false),
      onPointerCancel: (_) => _atur(false),
      child: AnimatedScale(
        scale: _ditekan ? 0.96 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// 3a. TIMELINE HIDUP: garis terisi pelan dari atas.
class GarisTahap extends StatelessWidget {
  final bool selesai;
  final int urutan;

  const GarisTahap({super.key, required this.selesai, required this.urutan});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: selesai ? 1 : 0),
      duration: Duration(milliseconds: 500 + 180 * urutan),
      curve: Interval(
        180 * urutan / (500 + 180 * urutan),
        1,
        curve: Curves.easeInOut,
      ),
      builder: (context, isi, _) => CustomPaint(painter: _PelukisGaris(isi)),
    );
  }
}

class _PelukisGaris extends CustomPainter {
  final double isi;

  _PelukisGaris(this.isi);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFCBD5E1),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * isi),
      Paint()..color = const Color(0xFF10B981),
    );
  }

  @override
  bool shouldRepaint(_PelukisGaris oldDelegate) => oldDelegate.isi != isi;
}

/// 3b. TIMELINE HIDUP: tahap yang sedang berjalan berdenyut halus.
class Denyut extends StatefulWidget {
  final Widget child;

  const Denyut({super.key, required this.child});

  @override
  State<Denyut> createState() => _DenyutState();
}

class _DenyutState extends State<Denyut> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = Curves.easeOut.transform(_controller.value);
        return DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2563EB)
                    .withValues(alpha: 0.35 * (1 - t)),
                spreadRadius: 9 * t,
              ),
            ],
          ),
          child: child,
        );
      },
    );
  }
}

/// 4. MASUK HALUS: isi tab memudar dan membesar setiap kali tab diganti.
class MasukHalus extends StatefulWidget {
  final int kunci;
  final Widget child;

  const MasukHalus({super.key, required this.kunci, required this.child});

  @override
  State<MasukHalus> createState() => _MasukHalusState();
}

class _MasukHalusState extends State<MasukHalus>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );

  @override
  void didUpdateWidget(MasukHalus oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kunci != widget.kunci) _controller.forward(from: 0);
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
        alignment: Alignment.topCenter,
        child: widget.child,
      ),
    );
  }
}
