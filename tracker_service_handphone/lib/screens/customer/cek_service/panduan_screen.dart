part of 'cek_service_tab.dart';

class GuideDetailScreen extends StatelessWidget {
  final String step;
  final String title;
  final String? heroSubtitle;
  final IconData heroIcon;
  final bool isLightHero;
  final List<GuideCardItem> items;
  final String? tipTitle;
  final String? tipBody;
  final String? actionLabel;
  final VoidCallback? onAction;

  const GuideDetailScreen({
    super.key,
    required this.step,
    required this.title,
    this.heroSubtitle,
    required this.heroIcon,
    this.isLightHero = false,
    required this.items,
    this.tipTitle,
    this.tipBody,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDBEAFE),
      body: Stack(
        children: [
          // Background Wave Atas (Lebih Matang & Mencolok)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 240,
            child: CustomPaint(painter: _GuideTopWavePainter()),
          ),
          // Background Wave Bawah (Lebih Ramai & Kontras)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 200,
            child: CustomPaint(painter: _GuideBottomWavePainter()),
          ),
          // Ornamen Gear kanan atas (Lebih Jelas & Berdimensi)
          Positioned(
            top: 56,
            right: -12,
            child: Transform.rotate(
              angle: 0.25,
              child: Icon(
                Icons.settings_rounded,
                size: 88,
                color: const Color(0xFF60A5FA).withValues(alpha: 0.78),
                shadows: [
                  Shadow(
                    color: const Color(0xFF0A2472).withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(-2, 6),
                  ),
                ],
              ),
            ),
          ),
          // Ornamen Gear kecil pendamping di kiri atas area tengah
          Positioned(
            top: 225,
            left: -20,
            child: Icon(
              Icons.settings_rounded,
              size: 62,
              color: const Color(0xFF93C5FD).withValues(alpha: 0.55),
            ),
          ),
          // Ornamen Gear besar kanan bawah (Lebih Matang & Tegas)
          Positioned(
            bottom: 18,
            right: -16,
            child: Transform.rotate(
              angle: -0.2,
              child: Icon(
                Icons.settings_rounded,
                size: 122,
                color: const Color(0xFF3B82F6).withValues(alpha: 0.65),
                shadows: [
                  Shadow(
                    color: const Color(0xFF1E3A8A).withValues(alpha: 0.28),
                    blurRadius: 18,
                    offset: const Offset(-2, -4),
                  ),
                ],
              ),
            ),
          ),
          // Watermark Branding iFixTracker di kiri bawah
          Positioned(
            left: 20,
            bottom: 22,
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2563EB), Color(0xFF1E3A8A)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1.4),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1D4ED8)
                              .withValues(alpha: 0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.verified_user_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'iFixTracker',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0A2472),
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Header Custom (Tombol Kembali Bulat + Judul)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: isLightHero
                                ? const LinearGradient(
                                    colors: [Colors.white, Color(0xFFEFF6FF)],
                                  )
                                : const LinearGradient(
                                    colors: [
                                      Color(0xFF38BDF8),
                                      Color(0xFF2563EB),
                                    ],
                                  ),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.20),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: isLightHero
                                ? const Color(0xFF0A192F)
                                : Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        'Panduan Langkah $step',
                        style: const TextStyle(
                          fontSize: 19.5,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: -0.2,
                          shadows: [
                            Shadow(
                              color: Color(0x40000000),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Konten Scrollable
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 95),
                    child: Column(
                      children: [
                        _buildHeroCard(),
                        const SizedBox(height: 18),
                        ...items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _buildModernInfoCard(item),
                          ),
                        ),
                        if (tipTitle != null && tipBody != null) ...[
                          const SizedBox(height: 4),
                          _buildTipCard(tipTitle!, tipBody!),
                        ],
                        if (actionLabel != null && onAction != null) ...[
                          const SizedBox(height: 10),
                          _buildGlowingPillButton(context),
                        ],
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

  Widget _buildHeroCard() {
    if (isLightHero) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFBAE6FD), Color(0xFFF0F9FF), Color(0xFFDBEAFE)],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white, width: 2.2),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1D4ED8).withValues(alpha: 0.22),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _GuideHeroDecorPainter(isLight: true),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 20,
                ),
                child: Row(
                  children: [
                    _build3DPodiumIcon(isLight: true),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4.5,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF93C5FD), Color(0xFF60A5FA)],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white,
                                width: 1.2,
                              ),
                            ),
                            child: Text(
                              'Langkah $step',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0A192F),
                              ),
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 20.5,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0A192F),
                              height: 1.15,
                            ),
                          ),
                          if (heroSubtitle != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              heroSubtitle!,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF1E3A8A),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Hero Biru Menyala (Langkah 02 & 03)
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0284C7), Color(0xFF1D4ED8), Color(0xFF0A2472)],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: const Color(0xFF7DD3FC).withValues(alpha: 0.9),
          width: 1.8,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withValues(alpha: 0.42),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _GuideHeroDecorPainter(isLight: false),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              child: Row(
                children: [
                  _build3DPodiumIcon(isLight: false),
                  const SizedBox(width: 14),
                  Container(
                    width: 1.5,
                    height: 68,
                    color: Colors.white.withValues(alpha: 0.45),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4.5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'LANGKAH $step',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0F295C),
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 19.5,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.15,
                            shadows: [
                              Shadow(
                                color: Color(0x45000000),
                                blurRadius: 6,
                                offset: Offset(0, 2),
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
          ],
        ),
      ),
    );
  }

  Widget _build3DPodiumIcon({required bool isLight}) {
    return SizedBox(
      width: 84,
      height: 84,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Podium Bawah Bercahaya
          Positioned(
            bottom: 4,
            child: Container(
              width: 80,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(40),
                gradient: LinearGradient(
                  colors: isLight
                      ? const [Color(0xFF38BDF8), Color(0xFF1D4ED8)]
                      : const [Color(0xFF67E8F9), Color(0xFF2563EB)],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.7),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0284C7).withValues(alpha: 0.55),
                    blurRadius: 16,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),
          // Kotak Ikon 3D
          Positioned(
            top: 4,
            child: Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isLight
                      ? const [Color(0xFF2563EB), Color(0xFF0A2472)]
                      : const [Color(0xFF38BDF8), Color(0xFF1D4ED8)],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.8),
                  width: 1.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0A192F).withValues(alpha: 0.30),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(heroIcon, color: Colors.white, size: 33),
            ),
          ),
          // Notifikasi Lonceng kecil untuk Langkah 01
          if (isLight)
            Positioned(
              right: 2,
              top: 0,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.5),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  size: 13,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildModernInfoCard(GuideCardItem item) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFEFF6FF)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.6),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          // Ikon Bulat Gradien 3D
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
              ),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.4),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2563EB).withValues(alpha: 0.32),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(item.icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 12),
          // Garis Pemisah Vertikal Biru
          Container(
            width: 1.8,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF93C5FD), Color(0xFF2563EB)],
              ),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          // Teks Judul & Deskripsi
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.heading,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0A192F),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.body,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF334155),
                    height: 1.38,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard(String title, String body) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFDBEAFE), Color(0xFF93C5FD), Color(0xFF60A5FA)],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFEF08A), Color(0xFFF59E0B)],
              ),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.45),
                  blurRadius: 12,
                ),
              ],
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 1.8,
            height: 44,
            color: const Color(0xFF0A2472).withValues(alpha: 0.35),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0A192F),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF0F172A),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlowingPillButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0EA5E9), Color(0xFF2563EB), Color(0xFF0A2472)],
        ),
        border: Border.all(color: const Color(0xFFBAE6FD), width: 1.8),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0EA5E9).withValues(alpha: 0.55),
            blurRadius: 18,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(30),
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () {
            Navigator.pop(context);
            onAction!();
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.auto_fix_high_rounded,
                color: Colors.white,
                size: 22,
              ),
              const SizedBox(width: 10),
              Text(
                actionLabel!,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                Icons.chevron_right_rounded,
                color: Colors.white,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GuideCardItem {
  final IconData icon;
  final String heading;
  final String body;
  final bool showArrow;

  const GuideCardItem({
    required this.icon,
    required this.heading,
    required this.body,
    this.showArrow = false,
  });
}
