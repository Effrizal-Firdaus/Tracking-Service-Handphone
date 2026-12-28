import 'dart:async';
import 'package:tracker_service_handphone/widgets/transisi_halus.dart';
import 'package:tracker_service_handphone/widgets/top_toast.dart';
import 'package:tracker_service_handphone/widgets/cek_koneksi.dart';
import 'package:flutter/material.dart';
import 'package:tracker_service_handphone/core/services/auth_service.dart';
import 'package:tracker_service_handphone/screens/operational/dashboard/unified_dashboard.dart';
import 'package:tracker_service_handphone/screens/auth/qr_login_scanner_screen.dart';
import 'package:tracker_service_handphone/widgets/ruang_keyboard.dart';
import 'package:tracker_service_handphone/widgets/proses.dart';

part 'widgets/staff_login_widgets.dart';

class StaffLoginScreen extends StatefulWidget {
  const StaffLoginScreen({super.key});

  @override
  State<StaffLoginScreen> createState() => _StaffLoginScreenState();
}

class _StaffLoginScreenState extends State<StaffLoginScreen>
    with SingleTickerProviderStateMixin {
  // ===== TAMPILAN: lipatan header (0 = penuh, 1 = ringkas) =====
  static const double _tinggiPenuh = 195;
  static const double _tinggiRingkas = 68;
  late final AnimationController _lipat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );
  late final ScrollPhysics _fisikaKartu = _FisikaLipat(
    lipat: _lipat,
    jarak: _tinggiPenuh - _tinggiRingkas,
    aktif: () => _keyboardMuncul, // terkunci saat keyboard tertutup
    parent: const BouncingScrollPhysics(),
  );
  final _scrollKartu = ScrollController();
  bool _keyboardMuncul = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final muncul = MediaQuery.viewInsetsOf(context).bottom > 0;
    if (muncul == _keyboardMuncul) return;
    _keyboardMuncul = muncul;
    _lipat.animateTo(muncul ? 1 : 0, curve: Curves.easeOutCubic);
    if (!muncul && _scrollKartu.hasClients) {
      _scrollKartu.animateTo(
        0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  // Tambahan untuk garis merah sementara (3 detik) & Top Toast
  Timer? _errorTimer;
  bool _emailError = false;
  bool _passwordError = false;
  OverlayEntry? _topToastEntry;

  void _triggerFieldError({bool email = false, bool password = false}) {
    _errorTimer?.cancel();
    setState(() {
      _emailError = email;
      _passwordError = password;
    });

    _errorTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _emailError = false;
          _passwordError = false;
        });
      }
    });
  }

  void _showTopToast({
    required String title,
    required String message,
  }) {
    TopToast.gagal(context, message, judul: title);
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // 1. Cek jika kosong
    if (email.isEmpty || password.isEmpty) {
      _triggerFieldError(
        email: email.isEmpty,
        password: password.isEmpty,
      );
      _showTopToast(
        title: 'Data Belum Lengkap',
        message: email.isEmpty && password.isEmpty
            ? 'Email dan kata sandi wajib diisi.'
            : email.isEmpty
                ? 'Email wajib diisi.'
                : 'Kata sandi wajib diisi.',
      );
      return;
    }

    // 2. Cek format email (misal email.com.gamil langsung terdeteksi salah)
    final emailRegex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(email)) {
      _triggerFieldError(email: true);
      _showTopToast(
        title: 'Format Email Salah',
        message: 'Periksa kembali penulisan email Anda.',
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (!await adaKoneksi(context)) return; // BARU
      final user = await denganProses(
        context,
        () => _authService.loginStaff(email, password),
        pesan: 'Memeriksa akun...',
      );

      if (!mounted) return;
      if (user != null) {
        Navigator.pushReplacement(
          context,
          RuteHalus(
            builder: (_) => UnifiedDashboard(currentUser: user),
          ),
        );
      } else {
        _triggerFieldError(email: true, password: true);
        _showTopToast(
          title: 'Login Gagal',
          message: 'Email atau kata sandi Anda salah.',
        );
      }
    } catch (e) {
      if (!mounted) return;
      _triggerFieldError(email: true, password: true);
      _showTopToast(
        title: 'Login Gagal',
        message: 'Email atau kata sandi Anda salah.',
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _errorTimer?.cancel();
    _topToastEntry?.remove();
    _topToastEntry = null;
    _emailController.dispose();
    _passwordController.dispose();
    _lipat.dispose();
    _scrollKartu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      resizeToAvoidBottomInset: false, // latar & footer tetap diam
      backgroundColor: const Color(0xFFEAF3FF),
      body: Stack(
        children: [
          // Latar Belakang Gradasi Biru Muda
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFF3F8FF),
                  Color(0xFFE4F0FF),
                  Color(0xFFD6E8FF),
                ],
              ),
            ),
          ),

          // Lingkaran halus dekorasi di belakang maskot
          Positioned(
            top: -40,
            right: -60,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF9AC5FF).withOpacity(0.35),
              ),
            ),
          ),

          // Struktur Utama: Header FIXED, Form Tengah SCROLL, Footer FIXED
          SafeArea(
            bottom: false,
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // =========================================================
                  // 1. BAGIAN ATAS (FIXED - TIDAK IKUT SCROLL)
                  // =========================================================
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Color(0xFF0D2B5C),
                        size: 20,
                      ),
                      onPressed: () => Navigator.maybePop(context),
                    ),
                  ),

                  // Header terlipat mengikuti geseran jari
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onVerticalDragUpdate: (d) {
                      if (!_keyboardMuncul) return; // header terkunci
                      _lipat.value -=
                          d.delta.dy / (_tinggiPenuh - _tinggiRingkas);
                    },
                    child: AnimatedBuilder(
                      animation: _lipat,
                      builder: (_, __) => SizedBox(
                        height: _tinggiPenuh -
                            (_tinggiPenuh - _tinggiRingkas) * _lipat.value,
                        width: double.infinity,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            // Sisi Kiri: Logo & Teks Sambutan
                            Positioned(
                              left: 24,
                              top: 2,
                              right: 155,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _Lipat(
                                    lipat: _lipat,
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(
                                              color: const Color(0xFF1565C0),
                                              width: 2,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.settings_rounded,
                                            color: Color(0xFF1565C0),
                                            size: 18,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            RichText(
                                              text: const TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text: 'iFix',
                                                    style: TextStyle(
                                                      color: Color(0xFF0A2540),
                                                      fontSize: 17,
                                                      fontWeight: FontWeight.w800,
                                                    ),
                                                  ),
                                                  TextSpan(
                                                    text: 'Tracker',
                                                    style: TextStyle(
                                                      color: Color(0xFF1976D2),
                                                      fontSize: 17,
                                                      fontWeight: FontWeight.w800,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const Text(
                                              'Service Management System',
                                              style: TextStyle(
                                                color: Color(0xFF4A607A),
                                                fontSize: 8.5,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 14 * (1 - _lipat.value)),
                                  const Text(
                                    'Selamat Datang',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0A2540),
                                      height: 1.15,
                                    ),
                                  ),
                                  const Text(
                                    'Tim Operasional',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF1565C0),
                                      height: 1.15,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  _Lipat(
                                    lipat: _lipat,
                                    child: Text(
                                      'Masuk untuk mengakses panel admin dan operasional',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: Color(0xFF4A607A),
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: 42,
                                    height: 3.5,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1565C0),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ],
                              ),
                            ),
    
                            // Sisi Kanan: Gambar Maskot Teknisi
                            Positioned(
                              right: 6,
                              top: -16 * (1 - _lipat.value),
                              child: Opacity(
                                opacity: 1 - _lipat.value,
                                child: Image.asset(
                                'assets/images/maskot_teknisi.png',
                                height: 205 - 141 * _lipat.value,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 140,
                                    height: 180,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1565C0)
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Icon(
                                      Icons.engineering_rounded,
                                      size: 90,
                                      color: Color(0xFF1565C0),
                                    ),
                                  );
                                },
                              ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // =========================================================
                  // 2. BAGIAN TENGAH: KARTU LOGIN (HANYA INI YANG BISA SCROLL)
                  // =========================================================
                  Expanded(
                    child: RuangKeyboard(
                      tertutup: 82, // tinggi footer
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.topCenter,
                        children: [
                          // Container Kartu Putih yang Isinya Bisa Di-scroll
                          AnimatedBuilder(
                            animation: _lipat,
                            builder: (_, __) => Container(
                              width: double.infinity,
                              margin: EdgeInsets.fromLTRB(
                                20,
                                22 - 18 * _lipat.value,
                                20,
                                8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF0D47A1)
                                        .withOpacity(0.10),
                                    blurRadius: 24,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(28),
                                child: SingleChildScrollView(
                                  controller: _scrollKartu,
                                  physics: _fisikaKartu,
                                  padding: EdgeInsets.fromLTRB(
                                    22,
                                    42 - 24 * _lipat.value,
                                    22,
                                    24 - 8 * _lipat.value,
                                  ),
                                  child: Column(
                                    children: [
                                      // Ikon & judul kartu ikut terlipat
                                      _Lipat(
                                        lipat: _lipat,
                                        alignment: Alignment.topCenter,
                                        child: Column(
                                          children: [
                                            // Ikon Grup Admin & Gear di dalam kartu
                                            SizedBox(
                                              height: 74,
                                              width: 110,
                                              child: Stack(
                                                alignment: Alignment.center,
                                                children: [
                                                  Positioned(
                                                    left: 10,
                                                    top: 4,
                                                    child: Icon(
                                                      Icons.person_rounded,
                                                      size: 60,
                                                      color: const Color(0xFF1565C0)
                                                          .withOpacity(0.9),
                                                    ),
                                                  ),
                                                  Positioned(
                                                    right: 12,
                                                    bottom: 4,
                                                    child: Container(
                                                      padding: const EdgeInsets.all(6),
                                                      decoration: const BoxDecoration(
                                                        color: Color(0xFF0D47A1),
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: const Icon(
                                                        Icons.settings_rounded,
                                                        size: 22,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            const Text(
                                              'Akses Panel Operasional',
                                              style: TextStyle(
                                                fontSize: 19,
                                                fontWeight: FontWeight.w800,
                                                color: Color(0xFF0A2540),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            const Text(
                                              'Masukkan kredensial Anda untuk melanjutkan',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                color: Color(0xFF5A6B82),
                                              ),
                                            ),
                                            const SizedBox(height: 22),
                                          ],
                                        ),
                                      ),
    
                                      // Input Email atau Username
                                      TextFormField(
                                        controller: _emailController,
                                        keyboardType: TextInputType.emailAddress,
                                        textInputAction: TextInputAction.next,
                                        decoration: InputDecoration(
                                          hintText: 'Email atau Username',
                                          hintStyle: const TextStyle(
                                            color: Color(0xFF7B8CA1),
                                            fontSize: 14,
                                          ),
                                          prefixIcon: const Icon(
                                            Icons.person_rounded,
                                            color: Color(0xFF1E3A5F),
                                            size: 22,
                                          ),
                                          suffixIcon: const Icon(
                                            Icons.email_rounded,
                                            color: Color(0xFFA0B3C9),
                                            size: 20,
                                          ),
                                          filled: true,
                                          fillColor: const Color(0xFFF7FAFF),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                vertical: 15,
                                                horizontal: 16,
                                              ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(14),
                                            borderSide: BorderSide(
                                              color: _emailError
                                                  ? const Color(0xFFDC2626)
                                                  : const Color(0xFFD3DFEF),
                                              width: _emailError ? 1.5 : 1.0,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(14),
                                            borderSide: BorderSide(
                                              color: _emailError
                                                  ? const Color(0xFFDC2626)
                                                  : const Color(0xFF1565C0),
                                              width: 1.5,
                                            ),
                                          ),
                                          errorBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(14),
                                            borderSide: const BorderSide(
                                              color: Colors.redAccent,
                                            ),
                                          ),
                                          focusedErrorBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(14),
                                            borderSide: const BorderSide(
                                              color: Colors.redAccent,
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
    
                                      // Input Kata Sandi
                                      TextFormField(
                                        controller: _passwordController,
                                        obscureText: _obscurePassword,
                                        textInputAction: TextInputAction.done,
                                        decoration: InputDecoration(
                                          hintText: 'Kata Sandi',
                                          hintStyle: const TextStyle(
                                            color: Color(0xFF7B8CA1),
                                            fontSize: 14,
                                          ),
                                          prefixIcon: const Icon(
                                            Icons.lock_rounded,
                                            color: Color(0xFF1E3A5F),
                                            size: 21,
                                          ),
                                          suffixIcon: IconButton(
                                            icon: Icon(
                                              _obscurePassword
                                                  ? Icons.visibility_off_rounded
                                                  : Icons.visibility_rounded,
                                              color: const Color(0xFF6B819C),
                                              size: 20,
                                            ),
                                            onPressed: () {
                                              setState(() {
                                                _obscurePassword =
                                                    !_obscurePassword;
                                              });
                                            },
                                          ),
                                          filled: true,
                                          fillColor: const Color(0xFFF7FAFF),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                vertical: 15,
                                                horizontal: 16,
                                              ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(14),
                                            borderSide: BorderSide(
                                              color: _passwordError
                                                  ? const Color(0xFFDC2626)
                                                  : const Color(0xFFD3DFEF),
                                              width: _passwordError ? 1.5 : 1.0,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(14),
                                            borderSide: BorderSide(
                                              color: _passwordError
                                                  ? const Color(0xFFDC2626)
                                                  : const Color(0xFF1565C0),
                                              width: 1.5,
                                            ),
                                          ),
                                          errorBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(14),
                                            borderSide: const BorderSide(
                                              color: Colors.redAccent,
                                            ),
                                          ),
                                          focusedErrorBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(14),
                                            borderSide: const BorderSide(
                                              color: Colors.redAccent,
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 22),
    
                                      // Tombol Masuk (Gradasi Biru + Loading State)
                                      Container(
                                        width: double.infinity,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFF1E88E5),
                                              Color(0xFF0D47A1),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(25),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF1565C0)
                                                  .withOpacity(0.35),
                                              blurRadius: 12,
                                              offset: const Offset(0, 6),
                                            ),
                                          ],
                                        ),
                                        child: ElevatedButton(
                                          onPressed: _isLoading
                                              ? null
                                              : _handleLogin,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.transparent,
                                            disabledBackgroundColor:
                                                Colors.transparent,
                                            shadowColor: Colors.transparent,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(
                                                25,
                                              ),
                                            ),
                                          ),
                                          child: _isLoading
                                              ? const SizedBox(
                                                  height: 22,
                                                  width: 22,
                                                  child: CircularProgressIndicator(
                                                    color: Colors.white,
                                                    strokeWidth: 2.5,
                                                  ),
                                                )
                                              : Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    const Text(
                                                      'Masuk',
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight: FontWeight.w700,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Container(
                                                      padding: const EdgeInsets.all(
                                                        2,
                                                      ),
                                                      decoration:
                                                          const BoxDecoration(
                                                            color: Colors.white,
                                                            shape: BoxShape.circle,
                                                          ),
                                                      child: const Icon(
                                                        Icons.arrow_forward_rounded,
                                                        size: 16,
                                                        color: Color(0xFF0D47A1),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
    
                                      // Pembatas "atau"
                                      const Row(
                                        children: [
                                          Expanded(
                                            child: Divider(
                                              color: Color(0xFFE0E8F2),
                                              thickness: 1,
                                            ),
                                          ),
                                          Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 12,
                                            ),
                                            child: Text(
                                              'atau',
                                              style: TextStyle(
                                                color: Color(0xFF7B8CA1),
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Divider(
                                              color: Color(0xFFE0E8F2),
                                              thickness: 1,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 14),
    
                                      // Tombol Outlined "Scan QR Code"
                                      SizedBox(
                                        width: double.infinity,
                                        height: 48,
                                        child: OutlinedButton.icon(
                                          onPressed: () async {
                                            final user = await Navigator.push(
                                              context,
                                              RuteHalus(
                                                builder: (_) =>
                                                    const QrLoginScannerScreen(),
                                              ),
                                            );
    
                                            if (!mounted) return;
                                            if (user != null) {
                                              Navigator.pushReplacement(
                                                context,
                                                RuteHalus(
                                                  builder: (_) => UnifiedDashboard(
                                                    currentUser: user,
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                          icon: const Icon(
                                            Icons.qr_code_scanner_rounded,
                                            color: Color(0xFF1565C0),
                                            size: 22,
                                          ),
                                          label: const Text(
                                            'Scan QR Code',
                                            style: TextStyle(
                                              color: Color(0xFF1E3A5F),
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            side: const BorderSide(
                                              color: Color(0xFF1976D2),
                                              width: 1.2,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(
                                                14,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
  
                          // Floating Pill "Login Staff" FIXED di atas kartu putih
                          IgnorePointer(
                            child: FadeTransition(
                              opacity: ReverseAnimation(_lipat),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                                  ),
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF0D47A1)
                                          .withOpacity(0.35),
                                      blurRadius: 12,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.shield_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Login Staff',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // =========================================================
                  // 3. BAGIAN BAWAH: WAVE + FOOTER (FIXED - TIDAK IKUT SCROLL)
                  // =========================================================
                  SizedBox(
                    height: 82,
                    width: double.infinity,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            size: Size(size.width, 82),
                            painter: _BottomWavePainter(),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(bottom: 18),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.verified_user_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'iFixTracker • Secure & Reliable',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Melipat isi secara perlahan sambil memudarkannya.
class _Lipat extends StatelessWidget {
  const _Lipat({
    required this.lipat,
    required this.child,
    this.alignment = Alignment.topLeft,
  });

  final Alignment alignment;

  final Animation<double> lipat;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: lipat,
      child: child,
      builder: (context, isi) => ClipRect(
        clipBehavior: lipat.value == 0 ? Clip.none : Clip.hardEdge,
        child: Align(
          alignment: alignment,
          heightFactor: 1 - lipat.value,
          child: Opacity(opacity: 1 - lipat.value, child: isi),
        ),
      ),
    );
  }
}

/// Geser ke atas: header dilipat dulu, baru isi kartu di-scroll.
/// Geser ke bawah: isi kartu kembali dulu, baru header dibuka.
class _FisikaLipat extends ScrollPhysics {
  const _FisikaLipat({
    required this.lipat,
    required this.jarak,
    required this.aktif,
    super.parent,
  });

  final AnimationController lipat;
  final double jarak;
  final bool Function() aktif;

  @override
  _FisikaLipat applyTo(ScrollPhysics? ancestor) => _FisikaLipat(
        lipat: lipat,
        jarak: jarak,
        aktif: aktif,
        parent: buildParent(ancestor),
      );

  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) =>
      aktif() || super.shouldAcceptUserOffset(position);

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    // Keyboard tertutup: header tidak ikut bergerak
    if (!aktif()) return super.applyPhysicsToUserOffset(position, offset);

    var sisa = offset;
    if (sisa < 0 && lipat.value < 1) {
      final sisaLipat = (1 - lipat.value) * jarak;
      final pakai = -sisa < sisaLipat ? -sisa : sisaLipat;
      lipat.value += pakai / jarak;
      sisa += pakai;
    } else if (sisa > 0 && position.pixels <= 0 && lipat.value > 0) {
      final sisaBuka = lipat.value * jarak;
      final pakai = sisa < sisaBuka ? sisa : sisaBuka;
      lipat.value -= pakai / jarak;
      sisa -= pakai;
    }
    if (sisa == 0) return 0;
    return super.applyPhysicsToUserOffset(position, sisa);
  }
}
