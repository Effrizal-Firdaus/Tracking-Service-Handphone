import 'package:flutter/material.dart';

class NotchDockNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const NotchDockNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    (icon: Icons.home_rounded, label: 'Home'),
    (icon: Icons.build_rounded, label: 'Go Service'),
    (icon: Icons.qr_code_2_rounded, label: 'Cek Service'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        0,
        18,
        bottomPadding > 0 ? bottomPadding : 12,
      ),
      child: SizedBox(
        height: 78, // Lebih rendah & proporsional
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: currentIndex.toDouble()),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          builder: (context, animatedIndex, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final barWidth = constraints.maxWidth;
                final itemWidth = barWidth / _items.length;
                final activeCenterX = itemWidth * (animatedIndex + 0.5);

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // 1. Background Bar dengan Cekungan (Notch) Lebih Rapi
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 58,
                      child: CustomPaint(
                        painter: _NotchBarPainter(
                          notchCenterX: activeCenterX,
                          notchRadius: 28,
                        ),
                      ),
                    ),

                    // 2. Lingkaran Bulat Lebih Menyatu dengan Cekungan
                    Positioned(
                      left: activeCenterX - 24,
                      top: 4,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF3B82F6),
                              Color(0xFF1D4ED8),
                            ],
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 1.4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2563EB)
                                  .withValues(alpha: 0.45),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          _items[currentIndex].icon,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),

                    // 3. Area Klik + Ikon (non-aktif) + Tulisan (aktif naik & menonjol)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 58,
                      child: Row(
                        children: List.generate(_items.length, (index) {
                          final item = _items[index];
                          final isActive = index == currentIndex;

                          return Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => onTap(index),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  AnimatedOpacity(
                                    duration: const Duration(milliseconds: 160),
                                    opacity: isActive ? 0.0 : 1.0,
                                    child: Icon(
                                      item.icon,
                                      size: 20,
                                      color: const Color(0xFFCBD5E1),
                                    ),
                                  ),
                                  // Teks aktif naik sedikit (offset Y negatif = naik)
                                  AnimatedSlide(
                                    duration: const Duration(milliseconds: 220),
                                    curve: Curves.easeOutCubic,
                                    offset: isActive
                                        ? const Offset(0, -0.35)
                                        : Offset.zero,
                                    child: AnimatedDefaultTextStyle(
                                      duration: const Duration(milliseconds: 200),
                                      style: TextStyle(
                                        fontSize: isActive ? 11.5 : 10,
                                        fontWeight: isActive
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                        color: isActive
                                            ? Colors.white
                                            : const Color(0xFF94A3B8),
                                      ),
                                      child: Text(
                                        item.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _NotchBarPainter extends CustomPainter {
  final double notchCenterX;
  final double notchRadius;

  _NotchBarPainter({
    required this.notchCenterX,
    required this.notchRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double r = 29; // Radius ujung kiri & kanan pas setengah tinggi bar
    const double notchDepth = 24;
    final double leftNotch =
        (notchCenterX - notchRadius - 12).clamp(r, size.width - r);
    final double rightNotch =
        (notchCenterX + notchRadius + 12).clamp(r, size.width - r);

    final path = Path()
      ..moveTo(r, 0)
      ..lineTo(leftNotch, 0)
      ..cubicTo(
        leftNotch + 14,
        0,
        notchCenterX - notchRadius,
        notchDepth,
        notchCenterX,
        notchDepth,
      )
      ..cubicTo(
        notchCenterX + notchRadius,
        notchDepth,
        rightNotch - 14,
        0,
        rightNotch,
        0,
      )
      ..lineTo(size.width - r, 0)
      ..arcToPoint(Offset(size.width, r), radius: const Radius.circular(r))
      ..lineTo(size.width, size.height - r)
      ..arcToPoint(
        Offset(size.width - r, size.height),
        radius: const Radius.circular(r),
      )
      ..lineTo(r, size.height)
      ..arcToPoint(
        Offset(0, size.height - r),
        radius: const Radius.circular(r),
      )
      ..lineTo(0, r)
      ..arcToPoint(const Offset(r, 0), radius: const Radius.circular(r))
      ..close();

    canvas.drawShadow(path, const Color(0xFF0A192F), 12, true);

    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0B1F47),
          Color(0xFF0F2C66),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(path, bgPaint);

    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _NotchBarPainter oldDelegate) =>
      oldDelegate.notchCenterX != notchCenterX;
}