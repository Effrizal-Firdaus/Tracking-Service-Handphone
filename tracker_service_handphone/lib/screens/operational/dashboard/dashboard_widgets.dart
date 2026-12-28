part of 'unified_dashboard.dart';

// PAINTER MOTIF GELOMBANG ATAS
class _TopWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [warnaPeran(const Color(0xFF05338D)), warnaPeran(const Color(0xFF0A66E8)), warnaPeran(const Color(0xFF38BDF8))],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final mainPath = Path()
      ..lineTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.96,
        size.width * 0.52,
        size.height * 0.80,
      )
      ..quadraticBezierTo(
        size.width * 0.80,
        size.height * 0.62,
        size.width,
        size.height * 0.82,
      )
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(mainPath, bgPaint);

    // Lapisan gelombang halus semi-transparan
    final overlayPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..style = PaintingStyle.fill;

    final wavePath = Path()
      ..moveTo(0, size.height * 0.52)
      ..quadraticBezierTo(
        size.width * 0.30,
        size.height * 0.76,
        size.width * 0.62,
        size.height * 0.54,
      )
      ..quadraticBezierTo(
        size.width * 0.84,
        size.height * 0.40,
        size.width,
        size.height * 0.60,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(wavePath, overlayPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// PAINTER MOTIF GELOMBANG BAWAH
class _BottomWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backWave = Paint()
      ..color = warnaPeran(const Color(0xFF93C5FD)).withValues(alpha: 0.35);

    final path1 = Path()
      ..moveTo(0, size.height * 0.45)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.05,
        size.width * 0.58,
        size.height * 0.42,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 0.70,
        size.width,
        size.height * 0.30,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path1, backWave);

    final frontWave = Paint()
      ..color = warnaPeran(const Color(0xFF60A5FA)).withValues(alpha: 0.28);

    final path2 = Path()
      ..moveTo(0, size.height * 0.62)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.92,
        size.width * 0.70,
        size.height * 0.52,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.34,
        size.width,
        size.height * 0.56,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path2, frontWave);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Painter Motif Titik-Titik (Dot Grid) di Header Biru
class _HeaderDotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;
    for (double x = 0; x < size.width; x += 12) {
      for (double y = 0; y < size.height; y += 12) {
        canvas.drawCircle(Offset(x, y), 1.8, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Painter Motif Gelombang Kecil di Dalam 3 Kartu Statistik
class _StatCardWavePainter extends CustomPainter {
  final Color color;
  _StatCardWavePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, size.height * 0.45)
      ..quadraticBezierTo(
        size.width * 0.30,
        size.height * 0.05,
        size.width * 0.62,
        size.height * 0.50,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.80,
        size.width,
        size.height * 0.35,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Painter Fallback Siluet Kota + Lingkaran HP di Kanan Banner Footer
class _FooterCityFallbackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cityPaint = Paint()
      ..color = warnaPeran(const Color(0xFF90CAF9)).withValues(alpha: 0.45);
    final rects = [
      Rect.fromLTWH(size.width * 0.10, size.height * 0.40, 18, size.height),
      Rect.fromLTWH(size.width * 0.28, size.height * 0.22, 24, size.height),
      Rect.fromLTWH(size.width * 0.50, size.height * 0.35, 20, size.height),
      Rect.fromLTWH(size.width * 0.72, size.height * 0.18, 28, size.height),
    ];
    for (final r in rects) {
      canvas.drawRect(r, cityPaint);
    }

    final basePaint = Paint()
      ..color = warnaPeran(const Color(0xFF1565C0)).withValues(alpha: 0.85);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.62, size.height * 0.86),
        width: 58,
        height: 18,
      ),
      basePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Painter Gelombang Biru Berlapis di Bagian Paling Bawah Layar
class _DashboardBottomWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backPaint = Paint()
      ..color = warnaPeran(const Color(0xFF64B5F6)).withValues(alpha: 0.35);
    final backPath = Path()
      ..moveTo(0, 52)
      ..quadraticBezierTo(size.width * 0.28, 12, size.width * 0.58, 42)
      ..quadraticBezierTo(size.width * 0.82, 68, size.width, 25)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(backPath, backPaint);

    final frontPaint = Paint()
      ..shader = LinearGradient(
        colors: [warnaPeran(const Color(0xFF1976D2)), warnaPeran(const Color(0xFF0D47A1))],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, 35, size.width, size.height - 35));

    final frontPath = Path()
      ..moveTo(0, 68)
      ..quadraticBezierTo(size.width * 0.25, 34, size.width * 0.55, 62)
      ..quadraticBezierTo(size.width * 0.82, 88, size.width, 48)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(frontPath, frontPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
