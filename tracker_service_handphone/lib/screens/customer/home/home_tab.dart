import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:tracker_service_handphone/widgets/animasi_halus.dart';
import 'package:tracker_service_handphone/widgets/top_toast.dart';
import 'package:flutter/material.dart';
import 'package:tracker_service_handphone/screens/auth/staff_login_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:tracker_service_handphone/core/services/waktu_server.dart';

part 'home_widgets.dart';

class HomeTab extends StatefulWidget {
  final Function(int) onNavigateTab;

  const HomeTab({super.key, required this.onNavigateTab});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  // Mulai di kelipatan 3 yang besar agar bisa terus maju ke kanan tanpa batas (infinite loop)
  static const int _initialBannerPage = 3000;
  late final PageController _bannerPageController;
  Timer? _autoSlideTimer;
  int _currentVirtualPage = _initialBannerPage;

  int get _currentBannerIndex => _currentVirtualPage % _bannerSlides.length;

  // ==================== HIDDEN LOGIN (KETUK 3X JUDUL iFixTracker) ====================
  int _titleTapCount = 0;
  Timer? _titleTapResetTimer;

  void _onTitleTap() {
    _titleTapResetTimer?.cancel();
    _titleTapCount++;

    if (_titleTapCount >= 3) {
      _titleTapCount = 0;
      Navigator.of(context).push(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 450),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          pageBuilder: (context, animation, secondaryAnimation) =>
              const StaffLoginScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
                child: child,
              ),
            );
          },
        ),
      );
      return;
    }

    // Jika lebih dari 1.5 detik tidak diketuk lagi, hitungan di-reset ke 0
    _titleTapResetTimer = Timer(const Duration(milliseconds: 1500), () {
      _titleTapCount = 0;
    });
  }

  // Data 3 Slide Banner Utama yang berputar otomatis tiap 3 detik
  final List<Map<String, dynamic>> _bannerSlides = [
    {
      'badge': 'SERVICE REAL-TIME & TRANSPARAN',
      'title': 'Perbaikan Gadget\nTanpa Rasa Khawatir',
      'subtitle':
          'Pantau progres dengan Kode Unik atau panggil teknisi langsung ke rumah Anda.',
      'image': 'assets/images/hero_phone_3d.png',
      'fallbackIcon': Icons.phone_iphone_rounded,
      'colors': [
        Color(0xFF061533),
        Color(0xFF0E2C6B),
        Color(0xFF1D4ED8),
      ],
    },
    {
      'badge': 'TEKNISI BERSERTIFIKAT KE RUMAH',
      'title': 'Layanan Go Service\nCepat & Bergaransi',
      'subtitle':
          'Tidak sempat ke konter? Teknisi profesional kami siap datang ke lokasi Anda.',
      'image': 'assets/images/tech_3d.png',
      'fallbackIcon': Icons.engineering_rounded,
      'colors': [
        Color(0xFF11184A),
        Color(0xFF1E3A8A),
        Color(0xFF3730A3),
      ],
    },
    {
      'badge': 'CEK STATUS 24 JAM NONSTOP',
      'title': 'Lacak Setiap Tahap\nSecara Transparan',
      'subtitle':
          'Cukup masukkan Kode Unik tiket servis untuk melihat estimasi selesai & biaya.',
      'image': 'assets/images/qr_phone_3d.png',
      'fallbackIcon': Icons.qr_code_scanner_rounded,
      'colors': [
        Color(0xFF071E42),
        Color(0xFF0F3B7A),
        Color(0xFF0284C7),
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _bannerPageController = PageController(initialPage: _initialBannerPage);
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || !_bannerPageController.hasClients) return;
      _bannerPageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _titleTapResetTimer?.cancel();
    _autoSlideTimer?.cancel();
    _bannerPageController.dispose();
    super.dispose();
  }

  Future<void> _bukaGoogleMaps() async {
    final Uri mapsUrl = Uri.parse('https://maps.app.goo.gl/G3XdW3S74fjQ88Qp9');
    try {
      final bool launched = await launchUrl(
        mapsUrl,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        TopToast.gagal(context, 'Tidak dapat membuka Google Maps di perangkat ini.');
      }
    } catch (e) {
      if (!mounted) return;
      TopToast.gagal(context, 'Gagal membuka peta: $e');
    }
  }

  void _tampilkanDetailJamOperasional(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true, // tampil di atas navbar bawah
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _PanelJam(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDCE8F8),
      body: Stack(
        children: [
          // 1. PITA GELOMBANG BIRU-PUTIH ATAS
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 290,
            child: CustomPaint(
              painter: _TopWavePainter(),
            ),
          ),

          // 2. PITA GELOMBANG BIRU-PUTIH BAWAH (SEPERTI BENDERA)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 185,
            child: CustomPaint(
              painter: _BottomWavePainter(),
            ),
          ),

          // 3. STRUKTUR UTAMA: HEADER DIAM DI ATAS + KONTEN BISA DI-SCROLL VERTIKAL
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // HEADER TETAP (TIDAK IKUT TERGULIR SAAT SCROLL)
                _buildStickyTopHeader(context),

                // KONTEN YANG BISA DI-SCROLL KE BAWAH (VERTICAL SCROLL)
                Expanded(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    // Padding bawah 130 agar kartu Jam Operasional tidak tertutup navbar melayang
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 130),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. HERO BANNER CAROUSEL (GESER OTOMATIS TIAP 3 DETIK & MANUAL)
                        MunculBerurutan(urutan: 0, child: _buildHeroBannerCarousel()),
                        const SizedBox(height: 16),

                        // 2. KARTU PENCARIAN KODE UNIK
                        MunculBerurutan(urutan: 1, child: _buildQuickTrackCard()),
                        const SizedBox(height: 24),

                        // JUDUL SEKSI 1
                        _buildSectionTitle('Pilih Layanan Terbaik Kami'),
                        const SizedBox(height: 12),

                        // 3. DUA KARTU LAYANAN
                        MunculBerurutan(
                          urutan: 2,
                          child: Row(
                          children: [
                            Expanded(child: EfekTekan(child: _buildGoServiceCard())),
                            const SizedBox(width: 12),
                            Expanded(child: EfekTekan(child: _buildCekServiceCard())),
                          ],
                        ),
                        ),
                        const SizedBox(height: 24),

                        // JUDUL SEKSI 2
                        _buildSectionTitle('Hubungi & Kunjungi Kami'),
                        const SizedBox(height: 12),

                        // 4. KARTU TOKO 3D + LOKASI + JAM OPERASIONAL
                        MunculBerurutan(urutan: 3, child: _buildCounterInfoSection(context)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== HEADER TETAP DI ATAS (PINNED) ====================
  Widget _buildStickyTopHeader(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
          decoration: BoxDecoration(
            color: const Color(0xFFDCE8F8).withValues(alpha: 0.72),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withValues(alpha: 0.6),
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2563EB), Color(0xFF1E40AF)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1E40AF).withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.5),
                  child: Image.asset(
                    'assets/images/hero_phone_3d.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.smartphone_rounded,
                      color: Colors.white,
                      size: 25,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: _onTitleTap,
                      behavior: HitTestBehavior.opaque,
                      child: const Text(
                        'iFixTracker',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0A192F),
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    const Text(
                      'Tracking Service HP • Bandung',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF334155),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== 1. HERO BANNER CAROUSEL (INFINITE RIGHT-SLIDE 3 DETIK) ====================
  Widget _buildHeroBannerCarousel() {
    return Container(
      width: double.infinity,
      height: 195,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F295C).withValues(alpha: 0.36),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            PageView.builder(
              controller: _bannerPageController,
              onPageChanged: (virtualIndex) {
                setState(() {
                  _currentVirtualPage = virtualIndex;
                });
                _startAutoSlide();
              },
              itemBuilder: (context, virtualIndex) {
                final slide =
                    _bannerSlides[virtualIndex % _bannerSlides.length];
                final List<Color> gradientColors =
                    slide['colors'] as List<Color>;

                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: gradientColors,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _HeroCardDecorPainter(),
                        ),
                      ),
                      Positioned(
                        right: slide['image'] == 'assets/images/tech_3d.png'
                            ? 2
                            : 6,
                        top: slide['image'] == 'assets/images/tech_3d.png'
                            ? 6
                            : 10,
                        bottom: slide['image'] == 'assets/images/tech_3d.png'
                            ? -4 // Menempel & masuk sedikit ke batas bawah kartu
                            : 10,
                        width: slide['image'] == 'assets/images/tech_3d.png'
                            ? 152
                            : 140,
                        child: Image.asset(
                          slide['image'] as String,
                          fit: BoxFit.contain,
                          alignment:
                              slide['image'] == 'assets/images/tech_3d.png'
                                  ? Alignment.bottomCenter
                                  : Alignment.center,
                          errorBuilder: (_, __, ___) => Center(
                            child: Icon(
                              slide['fallbackIcon'] as IconData,
                              size: 96,
                              color: const Color(0xFF93C5FD),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 16, 132, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0A1F47)
                                    .withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFF38BDF8),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.bolt_rounded,
                                      color: Color(0xFFFACC15), size: 13),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      slide['badge'] as String,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 8.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              slide['title'] as String,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              slide['subtitle'] as String,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFE2E8F0),
                                fontSize: 11,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            // Indikator 3 Garis Strip Interaktif di Pojok Kiri Bawah
            Positioned(
              left: 18,
              bottom: 14,
              child: Row(
                children: List.generate(_bannerSlides.length, (index) {
                  final bool isActive = _currentBannerIndex == index;
                  return GestureDetector(
                    onTap: () {
                      final diff =
                          (index - _currentBannerIndex + _bannerSlides.length) %
                              _bannerSlides.length;
                      if (diff == 0) return;
                      _bannerPageController.animateToPage(
                        _currentVirtualPage + diff,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOutCubic,
                      );
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.only(right: 5),
                      width: isActive ? 22 : 8,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: isActive
                            ? const Color(0xFF38BDF8)
                            : Colors.white.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== WIDGET QUICK TRACK BAR ====================
  Widget _buildQuickTrackCard() {
    return InkWell(
      onTap: () => widget.onNavigateTab(2),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFBFDBFE), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1E3A8A).withValues(alpha: 0.10),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 1.2,
              height: 28,
              color: const Color(0xFFCBD5E1),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Punya Kode Unik?',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0A192F),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Sentuh di sini untuk melacak status servis Anda',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF475569),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF1D4ED8),
              size: 26,
            ),
          ],
        ),
      ),
    );
  }

  // ==================== WIDGET JUDUL SEKSI ====================
  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4.5,
          height: 19,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF2563EB), Color(0xFF1E3A8A)],
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0A192F),
          ),
        ),
      ],
    );
  }

  // ==================== 2. KARTU GO SERVICE ====================
  Widget _buildGoServiceCard() {
    return InkWell(
      onTap: () => widget.onNavigateTab(1),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 168,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF151E54),
              Color(0xFF26338A),
              Color(0xFF4338CA),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF26338A).withValues(alpha: 0.34),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _GoServiceDecorPainter(),
                ),
              ),
              Positioned(
                left: -6,
                bottom: -6, 
                width: 98,
                height: 158,
                child: Image.asset(
                  'assets/images/tech_3d.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomLeft,
                  errorBuilder: (_, __, ___) => const Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: EdgeInsets.only(left: 8, bottom: 10),
                      child: Icon(
                        Icons.engineering_rounded,
                        size: 66,
                        color: Color(0xFFA5B4FC),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(58, 14, 8, 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.home_repair_service_rounded,
                      color: Color(0xFFA5B4FC),
                      size: 28,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Go Service',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Teknisi ke Rumah',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFE0E7FF),
                      ),
                    ),
                    const Spacer(),
                    _buildMiniActionPill(
                      'Mulai Sekarang',
                      pillColor: const Color(0xFFC7D2FE), 
                      textColor: const Color(0xFF1E1B4B),
                      arrowBgColor: const Color(0xFF4F46E5),
                      arrowColor: Colors.white,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== 3. KARTU CEK SERVICE ====================
  Widget _buildCekServiceCard() {
    return InkWell(
      onTap: () => widget.onNavigateTab(2),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 168,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF163D85),
              Color(0xFF2563EB),
              Color(0xFF3B82F6),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2563EB).withValues(alpha: 0.32),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _CekServiceDecorPainter(),
                ),
              ),
              Positioned(
                left: 4,
                top: 14,
                bottom: 14,
                width: 66,
                child: Image.asset(
                  'assets/images/qr_phone_3d.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(
                      Icons.qr_code_2_rounded,
                      size: 62,
                      color: Color(0xFFBAE6FD),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(60, 14, 8, 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.qr_code_scanner_rounded,
                      color: Color(0xFF7DD3FC),
                      size: 28,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Cek Service',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Pantau Real-Time',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFE0F2FE),
                      ),
                    ),
                    const Spacer(),
                    _buildMiniActionPill(
                      'Cek Sekarang',
                      pillColor: const Color(0xFFBAE6FD), 
                      textColor: const Color(0xFF0C4A6E),
                      arrowBgColor: const Color(0xFF0284C7),
                      arrowColor: Colors.white,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniActionPill(
    String label, {
    required Color pillColor,
    required Color textColor,
    required Color arrowBgColor,
    required Color arrowColor,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4.5, 4, 4.5),
      decoration: BoxDecoration(
        color: pillColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.20),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
                fontSize: 8.8,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Container(
            width: 15,
            height: 15,
            decoration: BoxDecoration(
              color: arrowBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_forward_rounded,
              size: 9.5,
              color: arrowColor,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 4. KARTU TOKO 3D + LOKASI + JAM OPERASIONAL ====================
  Widget _buildCounterInfoSection(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // KARTU TOKO 3D (SUDAH DIKEMBALIKAN KE KIRI)
          InkWell(
            onTap: _bukaGoogleMaps,
            borderRadius: BorderRadius.circular(22),
            child: Container(
              width: 96,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0A1F4D),
                    Color(0xFF1A439C),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F295C).withValues(alpha: 0.30),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _ShopCardDecorPainter(),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Center(
                        child: Image.asset(
                          'assets/images/shop_3d.png',
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.storefront_rounded,
                            size: 52,
                            color: Color(0xFF93C5FD),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              children: [
                // KARTU LOKASI -> LANGSUNG BUKA GOOGLE MAPS
                InkWell(
                  onTap: _bukaGoogleMaps,
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                          color: const Color(0xFFBFDBFE), width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF1E3A8A).withValues(alpha: 0.10),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Color(0xFFDBEAFE),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.location_on_rounded,
                            color: Color(0xFF1D4ED8),
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Konter Utama iFixTracker',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0A192F),
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Jl. PH.H. Mustofa No. 23, Bandung, Jawa Barat',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF475569),
                                  height: 1.3,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.open_in_new_rounded,
                          color: Color(0xFF1D4ED8),
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // KARTU JAM OPERASIONAL -> POP-UP DIALOG RINCIAN
                InkWell(
                  onTap: () => _tampilkanDetailJamOperasional(context),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                          color: const Color(0xFFBFDBFE), width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF1E3A8A).withValues(alpha: 0.10),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Color(0xFFD1FAE5),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.access_time_filled_rounded,
                            color: Color(0xFF059669),
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    'Jam Operasional',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0A192F),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const _LabelBuka(),
                                ],
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Senin – Sabtu, 09.00 – 20.00 WIB',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF475569),
                                  fontWeight: FontWeight.w500,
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
          ),
        ],
      ),
    );
  }
}
