import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:tracker_service_handphone/screens/customer/customer_main_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const warnaLatar = Color(0xFFFFFFFF);

  static LottieComposition? _latar; 
  static LottieComposition? _animasi; 

  static Future<void> muat() async {
    try {
      _latar = await AssetLottie('assets/animations/splash_latar.json').load();
      _animasi = await AssetLottie(
        'assets/animations/splash_maskot.json',
      ).load();
    } catch (e) {
      debugPrint('SPLASH GAGAL DIMUAT: $e');
    }
  }

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  late final AnimationController _pudar = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  bool _siapkanHome = false; 
  bool _selesai = false; 

  @override
  void initState() {
    super.initState();
    final animasi = SplashScreen._animasi;
    if (animasi == null || SplashScreen._latar == null) {
      _siapkanHome = true;
      _selesai = true;
      return;
    }
    _controller
      ..duration = animasi.duration
      ..addListener(_pantau)
      ..forward();
  }

  void _pantau() {
    final posisi = _controller.value;

    if (!_siapkanHome && posisi >= 0.45) {
      setState(() => _siapkanHome = true);
    }
 
    if (posisi >= 0.84 && _pudar.isDismissed) {
      _pudar.forward().whenComplete(() {
        if (mounted) setState(() => _selesai = true);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _pudar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _siapkanHome ? const CustomerMainScreen() : const SizedBox.shrink(),
        if (!_selesai)
          FadeTransition(
            opacity: ReverseAnimation(
              CurvedAnimation(parent: _pudar, curve: Curves.easeInOut),
            ),
            child: _buildSplash(context),
          ),
      ],
    );
  }

  Widget _buildSplash(BuildContext context) {
  
    final ukuran = MediaQuery.sizeOf(context);
    final lebar = ukuran.width > ukuran.height;
    return RepaintBoundary(
      child: ColoredBox(
        color: SplashScreen.warnaLatar,
        child: Stack(
          fit: StackFit.expand,
          children: [
  
            _lapisan(SplashScreen._latar!, lebar ? BoxFit.fill : BoxFit.cover),
  
            Transform.scale(
              scale: lebar ? 1.5 : 1,
              child: _lapisan(
                SplashScreen._animasi!,
                lebar ? BoxFit.contain : BoxFit.cover,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lapisan(LottieComposition komposisi, BoxFit fit) {
    return FittedBox(
      fit: fit,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: 888,
        height: 1920,
        child: Lottie(
          composition: komposisi,
          controller: _controller,
          frameRate: FrameRate.max,
        ),
      ),
    );
  }
}
