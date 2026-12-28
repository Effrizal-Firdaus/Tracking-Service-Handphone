part of 'cek_service_tab.dart';

// Painter Hiasan Pita Wave Halus di Dalam Kartu Putih
class _CardSoftWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF93C5FD).withValues(alpha: 0.16);
    final path = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.96,
        size.width,
        size.height * 0.56,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Painter Header Biru Atas
class _TrackingHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF122C6F), Color(0xFF1D4ED8), Color(0xFF3B82F6)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - 45)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height + 15,
        0,
        size.height - 35,
      )
      ..close();

    canvas.drawPath(path, bgPaint);

    final circlePaint = Paint()..color = Colors.white.withValues(alpha: 0.08);
    canvas.drawCircle(Offset(size.width - 28, 36), 46, circlePaint);
    canvas.drawCircle(const Offset(24, 150), 30, circlePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Painter Wave Halus & Berlapis di Bawah
class _TrackingFooterWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()
      ..color = const Color(0xFF2563EB).withValues(alpha: 0.14);
    final path1 = Path()
      ..moveTo(0, size.height * 0.50)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.22,
        size.width * 0.72,
        size.height * 0.62,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.80,
        size.width,
        size.height * 0.44,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path1, paint1);

    final paint2 = Paint()
      ..color = const Color(0xFF1D4ED8).withValues(alpha: 0.20);
    final path2 = Path()
      ..moveTo(0, size.height * 0.75)
      ..quadraticBezierTo(
        size.width * 0.42,
        size.height * 0.48,
        size.width,
        size.height * 0.70,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GlowingActionButton extends StatefulWidget {
  final String label;
  final String loadingLabel;
  final IconData icon;
  final bool isLoading;
  final VoidCallback onPressed;
  final Color navyColor;
  final Color blueColor;
  final Color lightBlueColor;
  final Color cyanColor;

  const _GlowingActionButton({
    required this.label,
    required this.loadingLabel,
    required this.icon,
    required this.isLoading,
    required this.onPressed,
    required this.navyColor,
    required this.blueColor,
    required this.lightBlueColor,
    required this.cyanColor,
  });

  @override
  State<_GlowingActionButton> createState() => _GlowingActionButtonState();
}

class _GlowingActionButtonState extends State<_GlowingActionButton>
    with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didUpdateWidget(covariant _GlowingActionButton oldWidget) {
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
                  alpha: 0.14 + (glow * 0.18),
                ),
                blurRadius: 12 + (glow * 8),
                spreadRadius: 0.5 + (glow * 1.0),
              ),
              BoxShadow(
                color: widget.navyColor.withValues(alpha: 0.22),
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
              splashColor: widget.cyanColor.withValues(alpha: 0.25),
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
                    color: Colors.white.withValues(alpha: 0.28 + (glow * 0.20)),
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
                          color: widget.cyanColor,
                        ),
                      )
                    else
                      Icon(
                        widget.icon,
                        color: Color.lerp(
                          Colors.white,
                          widget.cyanColor,
                          glow * 0.7,
                        ),
                        size: 21,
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
                              color: widget.cyanColor.withValues(
                                alpha: widget.isLoading
                                    ? 0.45 + (wave * 0.45)
                                    : 0.25,
                              ),
                              blurRadius: widget.isLoading ? 8 + (wave * 5) : 4,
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

class _CekBannerDecorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color = const Color(0xFF7DD3FC).withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final center = Offset(size.width * 0.80, size.height * 0.52);
    canvas.drawCircle(center, 40, ringPaint);
    canvas.drawCircle(center, 64, ringPaint);
    canvas.drawCircle(center, 88, ringPaint);

    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.18);
    for (double x = size.width * 0.48; x < size.width * 0.64; x += 11) {
      for (double y = 16; y < 58; y += 11) {
        canvas.drawCircle(Offset(x, y), 1.5, dotPaint);
      }
    }

    final bracketPaint = Paint()
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(16, size.height - 20),
      Offset(16, size.height - 38),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(16, size.height - 20),
      Offset(34, size.height - 20),
      bracketPaint,
    );

    final bottomWave = Paint()
      ..color = const Color(0xFF7DD3FC).withValues(alpha: 0.22);
    final path = Path()
      ..moveTo(0, size.height * 0.84)
      ..quadraticBezierTo(
        size.width * 0.50,
        size.height * 0.64,
        size.width,
        size.height * 0.80,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, bottomWave);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CekTopWavePainter extends CustomPainter {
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

class _CekBottomWavePainter extends CustomPainter {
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

class _GuideHeroDecorPainter extends CustomPainter {
  final bool isLight;
  _GuideHeroDecorPainter({required this.isLight});

  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color = (isLight ? const Color(0xFF3B82F6) : Colors.white).withValues(
        alpha: isLight ? 0.14 : 0.16,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final center = Offset(size.width * 0.16, size.height * 0.50);
    canvas.drawCircle(center, 46, ringPaint);
    canvas.drawCircle(center, 72, ringPaint);

    final dotPaint = Paint()
      ..color = (isLight ? const Color(0xFF2563EB) : Colors.white).withValues(
        alpha: isLight ? 0.16 : 0.20,
      );
    for (double x = size.width * 0.72; x < size.width - 14; x += 12) {
      for (double y = 14; y < 56; y += 12) {
        canvas.drawCircle(Offset(x, y), 1.6, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GuideTopWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF061B54), Color(0xFF1D4ED8), Color(0xFF0EA5E9)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.58)
      ..quadraticBezierTo(
        size.width * 0.70,
        size.height * 0.84,
        size.width * 0.38,
        size.height * 0.62,
      )
      ..quadraticBezierTo(
        size.width * 0.14,
        size.height * 0.46,
        0,
        size.height * 0.74,
      )
      ..close();
    canvas.drawPath(path, bgPaint);

    final waveHighlight = Paint()..color = Colors.white.withValues(alpha: 0.26);
    final highlightPath = Path()
      ..moveTo(size.width * 0.30, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.46)
      ..quadraticBezierTo(
        size.width * 0.66,
        size.height * 0.70,
        size.width * 0.30,
        size.height * 0.36,
      )
      ..close();
    canvas.drawPath(highlightPath, waveHighlight);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GuideBottomWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF60A5FA), Color(0xFF1D4ED8), Color(0xFF0A2472)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path()
      ..moveTo(0, size.height * 0.44)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.18,
        size.width * 0.58,
        size.height * 0.50,
      )
      ..quadraticBezierTo(
        size.width * 0.84,
        size.height * 0.76,
        size.width,
        size.height * 0.36,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);

    final lightWave = Paint()..color = Colors.white.withValues(alpha: 0.32);
    final path2 = Path()
      ..moveTo(0, size.height * 0.62)
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.38,
        size.width * 0.66,
        size.height * 0.68,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.84,
        size.width,
        size.height * 0.54,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path2, lightWave);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
