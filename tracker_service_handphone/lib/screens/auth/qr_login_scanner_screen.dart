import 'package:tracker_service_handphone/widgets/top_toast.dart';
import 'package:tracker_service_handphone/widgets/cek_koneksi.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tracker_service_handphone/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

part 'widgets/qr_login_widgets.dart';

class QrLoginScannerScreen extends StatefulWidget {
  const QrLoginScannerScreen({super.key});

  @override
  State<QrLoginScannerScreen> createState() => _QrLoginScannerScreenState();
}

class _QrLoginScannerScreenState extends State<QrLoginScannerScreen>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back, 
  );

  late AnimationController _laserController;
  bool _isProcessing = false;
  bool _isTorchOn = false;
  OverlayEntry? _topToastEntry;

  @override
  void initState() {
    super.initState();
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _topToastEntry?.remove(); 
    _topToastEntry = null;
    _laserController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final rawValue = capture.barcodes.firstOrNull?.rawValue?.trim();
    if (rawValue == null || rawValue.isEmpty) return;

    if (!rawValue.startsWith('IFIX-STAFF:')) {
      _showError('QR Code tidak valid.');
      return;
    }

    final token = rawValue.replaceFirst('IFIX-STAFF:', '').trim();
    if (token.isEmpty) return;

    setState(() => _isProcessing = true);
    await _scannerController.stop();

    try {
      if (!await adaKoneksi(context)) { // BARU
        if (!mounted) return;
        setState(() => _isProcessing = false);
        _scannerController.start();
        return;
      }
      // Cari staf berdasarkan qrToken rahasia di Firestore
      final query = await FirebaseFirestore.instance
          .collection('users')
          .where('qrToken', isEqualTo: token)
          .limit(1)
          .get();

      if (!mounted) return;

      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        final data = doc.data();
        final email = (data['email'] ?? data['email '] ?? '').toString().trim();
        final password = (data['qrPassword'] ?? '').toString();

        // Login ke FirebaseAuth agar kolom "Signed In" di Firebase tercatat
        if (email.isNotEmpty && password.isNotEmpty) {
          await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: email,
            password: password,
          );
        } else {
          _showError('Data akun staf belum lengkap. Hubungi admin.');
          setState(() => _isProcessing = false);
          _scannerController.start();
          return;
        }

        final user = UserModel(
          uid: doc.id,
          nama: (data['nama'] ?? data['nama '] ?? 'Staff iFixTracker').toString().trim(),
          email: email,
          role: data['role'] ?? 'teknisi',
        );
        if (!mounted) return;
        Navigator.pop(context, user);
      } else {
        _showError('QR Code tidak terdaftar atau sudah dinonaktifkan.');
        setState(() => _isProcessing = false);
        _scannerController.start();
      }
    } catch (e) {
      if (!mounted) return;
      _showError('Gagal memverifikasi QR: $e');
      setState(() => _isProcessing = false);
      _scannerController.start();
    }
  }

  void _showError(String msg, {String title = 'Verifikasi QR Gagal'}) {
    TopToast.gagal(context, msg, judul: title);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scanBoxSize = size.width * 0.68;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Kamera Scanner
          MobileScanner(
            controller: _scannerController,
            onDetect: _onDetect,
          ),

          // 2. Overlay Gelap di Luar Kotak Scan
          ColorFiltered(
            colorFilter: ColorFilter.mode(
              Colors.black.withValues(alpha: 0.58),
              BlendMode.srcOut,
            ),
            child: Stack(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    backgroundBlendMode: BlendMode.dstOut,
                  ),
                ),
                Center(
                  child: Container(
                    width: scanBoxSize,
                    height: scanBoxSize,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 3. Bingkai Sudut Bercahaya + Garis Laser Animasi
          Center(
            child: SizedBox(
              width: scanBoxSize,
              height: scanBoxSize,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _ScannerCornerPainter()),
                  ),
                  AnimatedBuilder(
                    animation: _laserController,
                    builder: (_, __) {
                      return Positioned(
                        top: 16 +
                            (_laserController.value * (scanBoxSize - 36)),
                        left: 14,
                        right: 14,
                        child: Container(
                          height: 3,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            gradient: const LinearGradient(
                              colors: [
                                Colors.transparent,
                                Color(0xFF38BDF8),
                                Color(0xFF67E8F9),
                                Color(0xFF38BDF8),
                                Colors.transparent,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF38BDF8)
                                    .withValues(alpha: 0.8),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  if (_isProcessing)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF38BDF8),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // 4. Header Atas (Back, Judul, Flash)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Scan QR Login Staff',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      _scannerController.toggleTorch();
                      setState(() => _isTorchOn = !_isTorchOn);
                    },
                    icon: Icon(
                      _isTorchOn
                          ? Icons.flash_on_rounded
                          : Icons.flash_off_rounded,
                      color: _isTorchOn
                          ? const Color(0xFFFDE047)
                          : Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      _scannerController.switchCamera();
                    },
                    icon: const Icon(
                      Icons.cameraswitch_rounded,
                      color: Colors.white,
                    ),
                    tooltip: 'Ganti Kamera',
                  ),
                ],
              ),
            ),
          ),

          // 5. Petunjuk Bawah (Tanpa tombol contoh QR demi keamanan)
          const Positioned(
            bottom: 48,
            left: 24,
            right: 24,
            child: Text(
              'Arahkan kamera ke Kartu QR Admin / Teknisi\nuntuk masuk otomatis ke dashboard',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
