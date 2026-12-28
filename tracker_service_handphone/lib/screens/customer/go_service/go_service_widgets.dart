part of 'go_service_tab.dart';

class _GoGlowingActionButton extends StatefulWidget {
  final String label;
  final String loadingLabel;
  final IconData icon;
  final bool isLoading;
  final VoidCallback onPressed;
  final Color navyColor;
  final Color blueColor;
  final Color lightBlueColor;
  final Color accentColor;

  const _GoGlowingActionButton({
    required this.label,
    required this.loadingLabel,
    required this.icon,
    required this.isLoading,
    required this.onPressed,
    required this.navyColor,
    required this.blueColor,
    required this.lightBlueColor,
    required this.accentColor,
  });

  @override
  State<_GoGlowingActionButton> createState() => _GoGlowingActionButtonState();
}

class _GoGlowingActionButtonState extends State<_GoGlowingActionButton>
    with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didUpdateWidget(covariant _GoGlowingActionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading && !oldWidget.isLoading) {
      _waveController.repeat();
    } else if (!widget.isLoading && oldWidget.isLoading) {
      _waveController.reset();
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_glowController, _waveController]),
      builder: (context, child) {
        final glow = _glowController.value;
        final wave = math.sin(_waveController.value * 2 * math.pi).abs();

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: widget.lightBlueColor.withValues(
                  alpha: 0.20 + (glow * 0.25),
                ),
                blurRadius: 14 + (glow * 10),
                spreadRadius: 0.5 + (glow * 1.5),
              ),
              BoxShadow(
                color: widget.navyColor.withValues(alpha: 0.28),
                offset: const Offset(0, 5),
                blurRadius: 10,
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: widget.isLoading ? null : widget.onPressed,
              borderRadius: BorderRadius.circular(16),
              splashColor: widget.accentColor.withValues(alpha: 0.25),
              highlightColor: Colors.white.withValues(alpha: 0.08),
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(
                        widget.lightBlueColor,
                        widget.blueColor,
                        glow * 0.35,
                      )!,
                      widget.blueColor,
                      widget.navyColor,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(
                      alpha: 0.28 + (glow * 0.25),
                    ),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.isLoading)
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.3,
                          color: widget.accentColor,
                        ),
                      )
                    else
                      Icon(
                        widget.icon,
                        color: Color.lerp(
                          Colors.white,
                          widget.accentColor,
                          glow,
                        ),
                        size: 20,
                        shadows: [
                          Shadow(
                            color: widget.accentColor.withValues(alpha: 0.8),
                            blurRadius: 6 + (glow * 8),
                          ),
                        ],
                      ),
                    const SizedBox(width: 10),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      child: Text(
                        widget.isLoading ? widget.loadingLabel : widget.label,
                        key: ValueKey(widget.isLoading),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                          shadows: [
                            Shadow(
                              color: widget.accentColor.withValues(
                                alpha: widget.isLoading
                                    ? 0.45 + (wave * 0.45)
                                    : 0.30,
                              ),
                              blurRadius:
                                  widget.isLoading ? 8 + (wave * 5) : 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GoBannerDecorPainter extends CustomPainter {
  void _drawGear(
    Canvas canvas,
    Offset center,
    double radius,
    int teeth,
    Paint paint,
  ) {
    final path = Path();
    final innerRadius = radius * 0.76;
    final step = (2 * math.pi) / (teeth * 2);

    for (int i = 0; i < teeth * 2; i++) {
      final r = i.isEven ? radius : innerRadius;
      final angle = i * step;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final gearPaint = Paint()..color = Colors.white.withValues(alpha: 0.08);
    _drawGear(
      canvas,
      Offset(size.width * 0.63, size.height * 0.25),
      32,
      8,
      gearPaint,
    );
    _drawGear(
      canvas,
      Offset(size.width * 0.90, size.height * 0.20),
      20,
      7,
      gearPaint,
    );

    final routePaint = Paint()
      ..color = const Color(0xFFA5B4FC).withValues(alpha: 0.30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final routePath = Path()
      ..moveTo(size.width * 0.44, size.height * 0.14)
      ..cubicTo(
        size.width * 0.56,
        size.height * 0.48,
        size.width * 0.72,
        size.height * 0.08,
        size.width * 0.85,
        size.height * 0.36,
      );
    canvas.drawPath(routePath, routePaint);

    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.14);
    for (double x = size.width * 0.50; x < size.width * 0.66; x += 12) {
      for (double y = 18; y < 56; y += 12) {
        canvas.drawCircle(Offset(x, y), 1.6, dotPaint);
      }
    }

    final bottomWave = Paint()
      ..color = const Color(0xFF818CF8).withValues(alpha: 0.22);
    final path = Path()
      ..moveTo(0, size.height * 0.80)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.62,
        size.width,
        size.height * 0.84,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, bottomWave);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GoTopWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final blueWavePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF93C5FD), Color(0xFFBFDBFE)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final bluePath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.65,
        size.height * 0.95,
        size.width * 0.25,
        size.height * 0.52,
      )
      ..quadraticBezierTo(
        size.width * 0.08,
        size.height * 0.34,
        0,
        size.height * 0.38,
      )
      ..close();
    canvas.drawPath(bluePath, blueWavePaint);

    final whiteRibbonPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.78);
    final ribbonPath = Path()
      ..moveTo(0, size.height * 0.28)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.12,
        size.width * 0.72,
        size.height * 0.45,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.58,
        size.width,
        size.height * 0.52,
      )
      ..lineTo(size.width, size.height * 0.66)
      ..quadraticBezierTo(
        size.width * 0.84,
        size.height * 0.72,
        size.width * 0.64,
        size.height * 0.55,
      )
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.28,
        0,
        size.height * 0.42,
      )
      ..close();
    canvas.drawPath(ribbonPath, whiteRibbonPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GoBottomWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bottomBluePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF93C5FD), Color(0xFF60A5FA)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final bottomPath = Path()
      ..moveTo(0, size.height * 0.35)
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.05,
        size.width * 0.68,
        size.height * 0.42,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.62,
        size.width,
        size.height * 0.45,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(bottomPath, bottomBluePaint);

    final flagRibbonPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.82);
    final flagPath = Path()
      ..moveTo(0, size.height * 0.48)
      ..quadraticBezierTo(
        size.width * 0.30,
        size.height * 0.20,
        size.width * 0.66,
        size.height * 0.54,
      )
      ..quadraticBezierTo(
        size.width * 0.86,
        size.height * 0.72,
        size.width,
        size.height * 0.58,
      )
      ..lineTo(size.width, size.height * 0.76)
      ..quadraticBezierTo(
        size.width * 0.84,
        size.height * 0.88,
        size.width * 0.62,
        size.height * 0.68,
      )
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.36,
        0,
        size.height * 0.64,
      )
      ..close();
    canvas.drawPath(flagPath, flagRibbonPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
