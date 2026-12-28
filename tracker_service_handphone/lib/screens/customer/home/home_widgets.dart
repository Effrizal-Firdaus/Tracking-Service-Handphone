part of 'home_tab.dart';

// ==================== JAM OPERASIONAL ====================
/// Senin–Sabtu 09.00–20.00 WIB, Minggu tutup.
class _StatusToko {
  final bool buka;
  final String keterangan;
  final int hariIni; // 1 = Senin ... 7 = Minggu

  const _StatusToko(this.buka, this.keterangan, this.hariIni);

  factory _StatusToko.sekarang() {
    // Selalu dihitung dalam WIB (UTC+7), apa pun zona waktu HP
    final wib = WaktuServer.sekarangUtc().add(const Duration(hours: 7));
    final hari = wib.weekday;
    final kerja = hari != DateTime.sunday;

    if (kerja && wib.hour >= 9 && wib.hour < 20) {
      return _StatusToko(true, 'Tutup jam 20.00 WIB', hari);
    }
    if (kerja && wib.hour < 9) {
      return _StatusToko(false, 'Buka hari ini jam 09.00 WIB', hari);
    }
    final senin = hari == DateTime.saturday;
    return _StatusToko(
      false,
      'Buka ${senin ? 'hari Senin' : 'besok'} jam 09.00 WIB',
      hari,
    );
  }

  Color get warna => buka ? const Color(0xFF059669) : const Color(0xFFDC2626);
}

/// Label BUKA / TUTUP yang berubah sendiri.
class _LabelBuka extends StatefulWidget {
  const _LabelBuka();

  @override
  State<_LabelBuka> createState() => _LabelBukaState();
}

class _LabelBukaState extends State<_LabelBuka> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Cocokkan jam dengan server, lalu gambar ulang label
    WaktuServer.sinkronkan().then((_) {
      if (mounted) setState(() {});
    });
    _timer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = _StatusToko.sekarang();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: status.warna,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status.buka ? 'BUKA' : 'TUTUP',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 8.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Isi panel yang muncul dari bawah.
class _PanelJam extends StatelessWidget {
  const _PanelJam();

  @override
  Widget build(BuildContext context) {
    final status = _StatusToko.sekarang();
    final minggu = status.hariIni == DateTime.sunday;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Jam Operasional',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0A192F),
              ),
            ),
            const SizedBox(height: 14),
            // Status saat ini
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: status.warna.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(
                    status.buka
                        ? Icons.check_circle_rounded
                        : Icons.nightlight_round,
                    color: status.warna,
                    size: 30,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          status.buka ? 'Lagi Buka' : 'Sedang Tutup',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: status.warna,
                          ),
                        ),
                        Text(
                          status.keterangan,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _BarisJam(
              hari: 'Senin – Sabtu',
              jam: '09.00 – 20.00 WIB',
              hariIni: !minggu,
            ),
            const SizedBox(height: 6),
            _BarisJam(
              hari: 'Minggu',
              jam: 'Tutup',
              isClosed: true,
              hariIni: minggu,
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D4ED8),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Tutup',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarisJam extends StatelessWidget {
  final String hari;
  final String jam;
  final bool isClosed;
  final bool hariIni;

  const _BarisJam({
    required this.hari,
    required this.jam,
    this.isClosed = false,
    this.hariIni = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: hariIni ? const Color(0xFFEBF3FF) : Colors.transparent,
        border: Border.all(
          color: hariIni ? const Color(0xFF1D4ED8) : const Color(0xFFE2E8F0),
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              hariIni ? '$hari  •  Hari ini' : hari,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155),
              ),
            ),
          ),
          Text(
            jam,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isClosed
                  ? const Color(0xFFDC2626)
                  : const Color(0xFF059669),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== ORNAMEN 1: HERO BANNER ====================
class _HeroCardDecorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final glowPaint = Paint()
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.14);
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.48),
      72,
      glowPaint,
    );

    final wavePaint = Paint()
      ..color = const Color(0xFF60A5FA).withValues(alpha: 0.16);
    final wavePath = Path()
      ..moveTo(size.width * 0.25, size.height)
      ..quadraticBezierTo(
        size.width * 0.55,
        size.height * 0.65,
        size.width,
        size.height * 0.78,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(wavePath, wavePaint);

    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.14);
    for (int row = 0; row < 5; row++) {
      for (int col = 0; col < 5; col++) {
        canvas.drawCircle(
          Offset(size.width * 0.52 + (col * 8.0), 18.0 + (row * 8.0)),
          1.4,
          dotPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==================== ORNAMEN 2: GO SERVICE ====================
class _GoServiceDecorPainter extends CustomPainter {
  void _drawGear(
      Canvas canvas, Offset center, double radius, int teeth, Paint paint) {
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
    final gearPaint = Paint()..color = Colors.white.withValues(alpha: 0.09);

    _drawGear(canvas, Offset(size.width * 0.28, size.height * 0.26), 28, 8,
        gearPaint);
    _drawGear(canvas, Offset(size.width * 0.08, size.height * 0.42), 16, 7,
        gearPaint);

    final bottomWave = Paint()
      ..color = const Color(0xFF818CF8).withValues(alpha: 0.22);
    final path = Path()
      ..moveTo(0, size.height * 0.80)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.66,
        size.width,
        size.height * 0.86,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, bottomWave);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==================== ORNAMEN 3: CEK SERVICE ====================
class _CekServiceDecorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(
      Offset(size.width * 0.24, size.height * 0.50),
      44,
      ringPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.24, size.height * 0.50),
      60,
      ringPaint,
    );

    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.16);
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 4; c++) {
        canvas.drawCircle(
          Offset(size.width - 36.0 + (c * 7.0), 14.0 + (r * 7.0)),
          1.3,
          dotPaint,
        );
      }
    }

    final bottomWave = Paint()
      ..color = const Color(0xFF7DD3FC).withValues(alpha: 0.22);
    final path = Path()
      ..moveTo(0, size.height * 0.86)
      ..quadraticBezierTo(
        size.width * 0.52,
        size.height * 0.68,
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

// ==================== ORNAMEN 4: KARTU TOKO MINI ====================
class _ShopCardDecorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final glowPaint = Paint()
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.16);
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.45),
      34,
      glowPaint,
    );

    final wavePaint = Paint()..color = Colors.white.withValues(alpha: 0.10);
    final path = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.65,
        size.width,
        size.height * 0.82,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, wavePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==================== PAINTER PITA GELOMBANG ATAS ====================
class _TopWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final blueWavePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF93C5FD),
          Color(0xFFBFDBFE),
        ],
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

// ==================== PAINTER PITA GELOMBANG BAWAH ====================
class _BottomWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bottomBluePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF93C5FD),
          Color(0xFF60A5FA),
        ],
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
