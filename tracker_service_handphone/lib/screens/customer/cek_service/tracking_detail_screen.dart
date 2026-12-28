part of 'cek_service_tab.dart';

// ==================== HALAMAN TRACKING DETAIL (MODERN & STICKY FOOTER) ====================
class TrackingDetailScreen extends StatefulWidget {
  final String docId;
  final String collectionName;
  final Map<String, dynamic> initialData;

  const TrackingDetailScreen({
    super.key,
    required this.docId,
    required this.collectionName,
    required this.initialData,
  });

  @override
  State<TrackingDetailScreen> createState() => _TrackingDetailScreenState();
}

class _TrackingDetailScreenState extends State<TrackingDetailScreen> {
  bool _isUpdatingAction = false;

  String _formatRupiah(dynamic raw) {
    final numVal = raw is num
        ? raw.toInt()
        : int.tryParse(raw.toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final s = numVal.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp $buf';
  }

  String _formatEstimasiPengerjaan(int estimasiHari) {
    if (estimasiHari <= 0) return 'Menunggu Pengecekan';
    return '$estimasiHari Hari';
  }

  String _formatPerkiraanSelesai(int estimasiHari) {
    if (estimasiHari <= 0) return 'Menyesuaikan';

    const bulanIndo = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    final target = DateTime.now().add(Duration(days: estimasiHari));
    return '${target.day} ${bulanIndo[target.month]} ${target.year}';
  }

  Future<void> _updateAksiPelanggan(
    Map<String, dynamic> updates,
    String pesanSukses,
  ) async {
    setState(() => _isUpdatingAction = true);
    try {
      await denganProses(
        context,
        () => FirebaseFirestore.instance
            .collection(widget.collectionName)
            .doc(widget.docId)
            .update(updates),
        pesan: 'Menyimpan...',
      );

      if (!mounted) return;
      _showTopToast(
        title: 'Berhasil',
        message: pesanSukses,
        icon: Icons.check_circle_rounded,
        accentColor: const Color(0xFF059669),
        bgTint: const Color(0xFFECFDF5),
      );
    } catch (e) {
      if (!mounted) return;
      _showTopToast(
        title: 'Gagal Mengirim Konfirmasi',
        message: '$e',
        icon: Icons.error_outline_rounded,
        accentColor: const Color(0xFFDC2626),
        bgTint: const Color(0xFFFEF2F2),
      );
    } finally {
      if (mounted) setState(() => _isUpdatingAction = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF2FC),
      body: Stack(
        children: [
          // Background Header Biru + Dekorasi Kunci Pas & Gear
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 245,
            child: CustomPaint(painter: _TrackingHeaderPainter()),
          ),
          // Ornamen Kunci Pas Besar di Kanan Atas
          Positioned(
            top: 12,
            right: 12,
            child: Transform.rotate(
              angle: 0.45,
              child: Icon(
                Icons.build_rounded,
                size: 82,
                color: const Color(0xFF93C5FD).withValues(alpha: 0.32),
              ),
            ),
          ),
          // Ornamen Gear di Kanan Atas Bawah Kunci Pas
          Positioned(
            top: 76,
            right: -18,
            child: Icon(
              Icons.settings_rounded,
              size: 96,
              color: const Color(0xFF60A5FA).withValues(alpha: 0.28),
            ),
          ),
          // Background Wave Ramai di Bawah
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 155,
            child: CustomPaint(painter: _TrackingFooterWavePainter()),
          ),

          SafeArea(
            child: StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection(widget.collectionName)
                  .doc(widget.docId)
                  .snapshots(),
              builder: (context, snapshot) {
                final Map<String, dynamic> data =
                    (snapshot.data?.data() as Map<String, dynamic>?) ??
                    widget.initialData;
                final String kodeUnik = (data['kodeUnik'] ?? '-').toString();
                final String nama =
                    (data['namaPelanggan'] ?? data['namaLengkap'] ?? '-')
                        .toString();
                final String perangkat =
                    (data['merkTipeHp'] ??
                            data['modelHp'] ??
                            data['perangkat'] ??
                            '-')
                        .toString();
                final String keluhan =
                    (data['keluhan'] ??
                            data['kerusakan'] ??
                            data['keluhanAwal'] ??
                            '-')
                        .toString();
                final int statusStep = (data['statusStep'] is int)
                    ? data['statusStep']
                    : 0;
                final String statusSaatIni =
                    (data['statusLabel'] ?? data['status'] ?? 'Unit Diterima')
                        .toString();
                final dynamic biaya =
                    data['rincianBiaya'] ??
                    data['estimasiBiaya'] ??
                    data['biaya'] ??
                    0;
                final String statusPembayaran = (data['statusPembayaran'] ?? '')
                    .toString();
                final dynamic rawEstimasi =
                    data['estimasiHari'] ?? data['EstimasiHari'] ?? 0;
                final int estimasiHari = rawEstimasi is num
                    ? rawEstimasi.toInt()
                    : int.tryParse(rawEstimasi.toString()) ?? 0;

                final String estimasiPengerjaan = _formatEstimasiPengerjaan(
                  estimasiHari,
                );
                final String perkiraanSelesai = _formatPerkiraanSelesai(
                  estimasiHari,
                );

                int activeStep = statusStep > 0
                    ? (statusStep - 1).clamp(
                        0,
                        AppConstants.tahapanStatus.length - 1,
                      )
                    : AppConstants.tahapanStatus.indexWhere(
                        (s) => s.toLowerCase() == statusSaatIni.toLowerCase(),
                      );
                if (activeStep == -1) activeStep = 0;

                final bool needCostConfirmation =
                    activeStep == 2 || statusStep == 3;
                final bool needPayment = activeStep == 5 || statusStep == 6;
                final String statusPengambilan =
                    (data['statusPengambilan'] ?? '').toString().toLowerCase();
                final bool isSelesaiDiRumah =
                    (data['sumberLayanan'] ?? '').toString().toLowerCase() ==
                    'go_service_ditempat';
                final bool isPengambilanSelesai =
                    statusStep == 7 &&
                    (statusPengambilan == 'selesai' || isSelesaiDiRumah);

                return Column(
                  children: [
                    // 1. HEADER TETAP (STICKY ATAS)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 18, 10),
                      child: Row(
                        children: [
                          Material(
                            color: Colors.white.withValues(alpha: 0.20),
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => Navigator.maybePop(context),
                              child: const Padding(
                                padding: EdgeInsets.all(9),
                                child: Icon(
                                  Icons.arrow_back_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Proses Tracking Servis',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Pantau perkembangan servis perangkat Anda secara real-time',
                                  style: TextStyle(
                                    color: Color(0xFFDBEAFE),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 2. AREA TENGAH YANG BISA DI-SCROLL
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                        child: Column(
                          children: [
                            _buildHeroInfoCard(
                              kodeUnik: kodeUnik,
                              statusLabel: statusSaatIni,
                              namaPemilik: nama,
                              perangkat: perangkat,
                              keluhan: keluhan,
                              biayaText:
                                  isSelesaiDiRumah &&
                                      (data['rincianBiaya'] ?? 0) == 0
                                  ? 'Di tempat'
                                  : _formatRupiah(biaya),
                            ),
                            const SizedBox(height: 12),
                            _buildEstimateRowCard(
                              estimasiPengerjaan: estimasiPengerjaan,
                              perkiraanSelesai: perkiraanSelesai,
                            ),
                            if (needCostConfirmation) ...[
                              const SizedBox(height: 12),
                              _buildCostConfirmationCard(biaya, data),
                            ],
                            if (statusStep == 7 && !isSelesaiDiRumah) ...[
                              const SizedBox(height: 12),
                              _buildPengambilanCard(data),
                            ] else if (statusStep >= 5 &&
                                (data['fotoBuktiSelesai'] ?? '')
                                    .toString()
                                    .isNotEmpty) ...[
                              const SizedBox(height: 12),
                              _buildBuktiSelesaiButtonCard(data),
                            ] else if (needPayment && !isSelesaiDiRumah) ...[
                              const SizedBox(height: 12),
                              _buildPaymentCard(biaya, statusPembayaran),
                            ],

                            const SizedBox(height: 12),
                            _buildTimelineCard(
                              activeStep,
                              isPengambilanSelesai,
                              isSelesaiDiRumah: isSelesaiDiRumah,
                              data: data,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // 3. BANNER TERIMA KASIH & FOOTER iFixTracker (TETAP / TIDAK IKUT BERGERAK)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildThankYouBanner(),
                          const SizedBox(height: 10),
                          _buildBrandFooter(),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
