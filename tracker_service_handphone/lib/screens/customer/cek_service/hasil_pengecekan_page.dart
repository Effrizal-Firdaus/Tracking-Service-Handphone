part of 'cek_service_tab.dart';

class DetailHasilPengecekanPage extends StatelessWidget {
  final Map<String, dynamic> data;
  final String Function(dynamic) formatRupiah;
  final VoidCallback onSetuju;
  final VoidCallback onBatalkan;

  const DetailHasilPengecekanPage({
    super.key,
    required this.data,
    required this.formatRupiah,
    required this.onSetuju,
    required this.onBatalkan,
  });

  Widget _buildFotoBukti(String? fotoData) {
    Widget content;

    if (fotoData == null || fotoData.trim().isEmpty) {
      content = Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 34),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE0F2FE), Color(0xFFF0F9FF)],
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0284C7).withValues(alpha: 0.16),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: const Icon(
                Icons.image_not_supported_outlined,
                size: 36,
                color: Color(0xFF0284C7),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Foto bukti belum tersedia',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0A2540),
              ),
            ),
          ],
        ),
      );
    } else if (fotoData.startsWith('http')) {
      content = FotoBisaZoom(
        foto: NetworkImage(fotoData),
        gagal: _errorFotoBox(),
      );
    } else {
      try {
        content = FotoBisaZoom(
          foto: MemoryImage(base64Decode(fotoData)),
          gagal: _errorFotoBox(),
        );
      } catch (_) {
        content = _errorFotoBox();
      }
    }

    return Stack(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF38BDF8), Color(0xFF2563EB), Color(0xFF1E3A8A)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2563EB).withValues(alpha: 0.28),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: content,
          ),
        ),
        if (fotoData != null && fotoData.trim().isNotEmpty)
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF059669)],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.22),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified_rounded, color: Colors.white, size: 13),
                  SizedBox(width: 4),
                  Text(
                    'Bukti Real-Time',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _errorFotoBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Center(
        child: Text(
          'Gagal memuat foto bukti pengecekan',
          style: TextStyle(
            color: Color(0xFFDC2626),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String kodeUnik = (data['kodeUnik'] ?? '-').toString();
    final String detailKerusakan =
        (data['detail Kerusakan'] ??
                data['detailKerusakan'] ??
                data['kerusakan'] ??
                '-')
            .toString();
    final List<String> komponen = (data['komponenDiganti'] is List)
        ? List<String>.from(data['komponenDiganti'])
        : [];
    final dynamic biaya =
        data['Biaya'] ??
        data['rincianBiaya'] ??
        data['estimasiBiaya'] ??
        data['biaya'] ??
        0;
    final String estimasi =
        (data['EstimasiHari'] ??
                data['estimasiHari'] ??
                data['estimasiPengerjaan'] ??
                '-')
            .toString();
    final String? fotoBukti =
        (data['fotoBuktiPengecekan'] ??
                data['fotoBukti'] ??
                data['fotoPengecekan'] ??
                data['buktiFoto'])
            ?.toString();

    return Scaffold(
      backgroundColor: const Color(0xFFDBEAFE),
      body: Stack(
        children: [
          // 1. Header Gelombang Biru Menyala
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 245,
            child: CustomPaint(
              painter: _TrackingHeaderPainter(),
              child: const SizedBox.expand(),
            ),
          ),

          // Ornamen Kunci Pas & Gear Kanan Atas
          Positioned(
            top: 10,
            right: 14,
            child: Transform.rotate(
              angle: 0.45,
              child: Icon(
                Icons.build_rounded,
                size: 76,
                color: const Color(0xFF93C5FD).withValues(alpha: 0.28),
              ),
            ),
          ),
          Positioned(
            top: 86,
            right: -18,
            child: Icon(
              Icons.settings_rounded,
              size: 98,
              color: const Color(0xFF60A5FA).withValues(alpha: 0.24),
            ),
          ),

          // Ornamen Gear Kecil Tengah Kiri
          Positioned(
            top: 290,
            left: -24,
            child: Icon(
              Icons.settings_rounded,
              size: 72,
              color: const Color(0xFF60A5FA).withValues(alpha: 0.22),
            ),
          ),

          // 2. Gelombang Bawah Berlapis
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 150,
            child: CustomPaint(
              painter: _TrackingFooterWavePainter(),
              child: const SizedBox.expand(),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // APP BAR KUSTOM
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0.30),
                                Colors.white.withValues(alpha: 0.14),
                              ],
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.65),
                              width: 1.4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            const Text(
                              'Hasil Pengecekan',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                kodeUnik,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.18),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.45),
                          ),
                        ),
                        child: const Icon(
                          Icons.fact_check_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),

                // KONTEN SCROLLABLE
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: Column(
                      children: [
                        // KARTU 1: FOTO BUKTI PENGECEKAN
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF1E3A8A)
                                    .withValues(alpha: 0.16),
                                blurRadius: 22,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF2563EB),
                                          Color(0xFF0EA5E9),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Text(
                                    'Foto Bukti Pengecekan',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0A2540),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _buildFotoBukti(fotoBukti),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // KARTU 2: DETAIL KERUSAKAN & KOMPONEN
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: const Color(0xFFBFDBFE),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF1D4ED8)
                                    .withValues(alpha: 0.12),
                                blurRadius: 20,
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
                                    painter: _CardSoftWavePainter(),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(18),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _infoRow(
                                        icon: Icons.report_problem_rounded,
                                        label: 'Detail Kerusakan',
                                        value: detailKerusakan,
                                        accentColor: const Color(0xFFEA580C),
                                        bgColor: const Color(0xFFFFEDD5),
                                      ),
                                      const Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                        child: Divider(
                                          height: 1,
                                          color: Color(0xFFE2E8F0),
                                        ),
                                      ),
                                      const Row(
                                        children: [
                                          Icon(
                                            Icons.memory_rounded,
                                            color: Color(0xFF1D4ED8),
                                            size: 20,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Komponen Diganti',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF475569),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      if (komponen.isEmpty)
                                        const Text(
                                          '-',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF0A2540),
                                          ),
                                        )
                                      else
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: komponen
                                              .map(
                                                (k) => Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 13,
                                                        vertical: 7,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    gradient:
                                                        const LinearGradient(
                                                          colors: [
                                                            Color(0xFFDBEAFE),
                                                            Color(0xFFEFF6FF),
                                                          ],
                                                        ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                    border: Border.all(
                                                      color: const Color(
                                                        0xFF60A5FA,
                                                      ),
                                                      width: 1.2,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      const Icon(
                                                        Icons
                                                            .check_circle_rounded,
                                                        size: 14,
                                                        color: Color(
                                                          0xFF1D4ED8,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 6),
                                                      Text(
                                                        k,
                                                        style: const TextStyle(
                                                          fontSize: 12.5,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          color: Color(
                                                            0xFF1E3A8A,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // KARTU 3: TOTAL BIAYA & ESTIMASI WAKTU (GLOWING)
                        Row(
                          children: [
                            Expanded(
                              child: _highlightBox(
                                icon: Icons.payments_rounded,
                                label: 'Total Biaya',
                                value: formatRupiah(biaya),
                                gradientColors: const [
                                  Color(0xFF10B981),
                                  Color(0xFF047857),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _highlightBox(
                                icon: Icons.schedule_rounded,
                                label: 'Estimasi Waktu',
                                value: estimasi.contains('Hari')
                                    ? estimasi
                                    : '$estimasi Hari',
                                gradientColors: const [
                                  Color(0xFF0EA5E9),
                                  Color(0xFF1D4ED8),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 22),

                        // TOMBOL AKSI: BATALKAN & SETUJU LANJUT
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 54,
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    onBatalkan();
                                  },
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: const Color(0xFFDC2626),
                                    side: const BorderSide(
                                      color: Color(0xFFDC2626),
                                      width: 1.6,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    elevation: 2,
                                    shadowColor: const Color(0xFFDC2626)
                                        .withValues(alpha: 0.25),
                                  ),
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 20,
                                  ),
                                  label: const Text(
                                    'Batalkan',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                height: 54,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF10B981),
                                      Color(0xFF059669),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF059669)
                                          .withValues(alpha: 0.42),
                                      blurRadius: 14,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(30),
                                    onTap: () {
                                      Navigator.pop(context);
                                      onSetuju();
                                    },
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.check_circle_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Setuju Lanjut',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // FOOTER BRAND iFixTracker
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white, width: 1.4),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1D4ED8)
                              .withValues(alpha: 0.14),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.settings_suggest_rounded,
                          color: Color(0xFF1D4ED8),
                          size: 18,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'iFixTracker',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF1E3A8A),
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

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color accentColor,
    required Color bgColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: bgColor,
            border: Border.all(
              color: accentColor.withValues(alpha: 0.3),
              width: 1.4,
            ),
          ),
          child: Icon(icon, color: accentColor, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0A2540),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _highlightBox({
    required IconData icon,
    required String label,
    required String value,
    required List<Color> gradientColors,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.45),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors.last.withValues(alpha: 0.34),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.90),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
