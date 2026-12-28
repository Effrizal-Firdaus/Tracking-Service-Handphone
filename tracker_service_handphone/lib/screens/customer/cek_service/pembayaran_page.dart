part of 'cek_service_tab.dart';

class PembayaranCustomerPage extends StatefulWidget {
  final String docId;
  final String collectionName;
  final Map<String, dynamic> data;

  const PembayaranCustomerPage({
    super.key,
    required this.docId,
    required this.collectionName,
    required this.data,
  });

  @override
  State<PembayaranCustomerPage> createState() => _PembayaranCustomerPageState();
}

class _PembayaranCustomerPageState extends State<PembayaranCustomerPage> {
  String _metode = 'qris'; // 'qris' atau 'cash'
  bool _isSaving = false;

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

  void _showTopToast({
    required String title,
    required String message,
    required IconData icon,
    required Color accentColor,
    required Color bgTint,
  }) {
    TopToast.show(
      context,
      title: title,
      message: message,
      icon: icon,
      accentColor: accentColor,
      bgTint: bgTint,
    );
  }
  
  Future<void> _konfirmasiPembayaran() async {
    setState(() => _isSaving = true);
    try {
      if (!await adaKoneksi(context)) return; // BARU
      final isCash = _metode == 'cash';

      await denganProses(
        context,
        () => FirebaseFirestore.instance
            .collection(widget.collectionName)
            .doc(widget.docId)
            .update({
              'metodePembayaran': _metode,
              'statusPembayaran': isCash
                  ? 'bayar_di_akhir'
                  : 'menunggu_verifikasi',
              if (isCash) ...{
                'statusStep': 7,
                'statusLabel': 'Selesai / Siap Diambil',
                'status': 'Selesai / Siap Diambil',
              },
              'updatedAt': FieldValue.serverTimestamp(),
            }),
        pesan: 'Menyimpan...',
      );

      if (!mounted) return;
      _showTopToast(
        title: isCash ? 'Metode Cash Dipilih' : 'Konfirmasi QRIS Terkirim',
        message: isCash
            ? 'Lanjut ke tahap pengambilan atau pengantaran.'
            : 'Menunggu verifikasi dari admin.',
        icon: Icons.check_circle_rounded,
        accentColor: const Color(0xFF059669),
        bgTint: const Color(0xFFECFDF5),
      );
      Navigator.pop(context); 
      Navigator.pop(context); 
    } catch (e) {
      if (!mounted) return;
      TopToast.gagal(context, 'Gagal mengirim konfirmasi: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final kodeUnik = (widget.data['kodeUnik'] ?? '-').toString();
    final modelHp =
        (widget.data['modelHp'] ??
                widget.data['merkTipeHp'] ??
                widget.data['perangkat'] ??
                '-')
            .toString();
    final nama =
        (widget.data['namaPelanggan'] ?? widget.data['namaLengkap'] ?? '-')
            .toString();
    final biaya =
        widget.data['rincianBiaya'] ??
        widget.data['estimasiBiaya'] ??
        widget.data['biaya'] ??
        0;

    return Scaffold(
      backgroundColor: const Color(0xFFEAF2FC),
      body: Stack(
        children: [
          // Header Gelombang Biru
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 240,
            child: CustomPaint(painter: _TrackingHeaderPainter()),
          ),
          // Ornamen Kunci Pas & Gear Kanan Atas
          Positioned(
            top: 12,
            right: 12,
            child: Transform.rotate(
              angle: 0.45,
              child: Icon(
                Icons.build_rounded,
                size: 80,
                color: const Color(0xFF93C5FD).withValues(alpha: 0.30),
              ),
            ),
          ),
          Positioned(
            top: 78,
            right: -18,
            child: Icon(
              Icons.settings_rounded,
              size: 94,
              color: const Color(0xFF60A5FA).withValues(alpha: 0.25),
            ),
          ),
          // Ornamen Gear Kecil Tengah Kiri
          Positioned(
            top: 300,
            left: -24,
            child: Icon(
              Icons.settings_rounded,
              size: 72,
              color: const Color(0xFF60A5FA).withValues(alpha: 0.20),
            ),
          ),
          // Gelombang Footer Berlapis
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 150,
            child: CustomPaint(painter: _TrackingFooterWavePainter()),
          ),

          SafeArea(
            child: Column(
              children: [
                // 1. HEADER KUSTOM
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
                            color: Colors.white.withValues(alpha: 0.22),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.55),
                              width: 1.4,
                            ),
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
                              'Pembayaran Servis',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19.5,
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
                          Icons.payments_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. KONTEN SCROLLABLE
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                    child: Column(
                      children: [
                        // KARTU 1: RINGKASAN TAGIHAN (GLOWING HIJAU-BIRU)
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF1E3A8A)
                                    .withValues(alpha: 0.14),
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
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 52,
                                            height: 52,
                                            decoration: BoxDecoration(
                                              gradient: const LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: [
                                                  Color(0xFF2563EB),
                                                  Color(0xFF0EA5E9),
                                                ],
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: const Color(0xFF2563EB)
                                                      .withValues(alpha: 0.30),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                            child: const Icon(
                                              Icons.phone_iphone_rounded,
                                              color: Colors.white,
                                              size: 28,
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  modelHp,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w900,
                                                    color: Color(0xFF0A2540),
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  'Pemilik: $nama',
                                                  style: const TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: Color(0xFF64748B),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      // Box Total Biaya
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 14,
                                        ),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Color(0xFF10B981),
                                              Color(0xFF047857),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF059669)
                                                  .withValues(alpha: 0.32),
                                              blurRadius: 14,
                                              offset: const Offset(0, 6),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Total Biaya Perbaikan',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white
                                                        .withValues(
                                                          alpha: 0.90,
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  _formatRupiah(biaya),
                                                  style: const TextStyle(
                                                    fontSize: 24,
                                                    fontWeight: FontWeight.w900,
                                                    color: Colors.white,
                                                    letterSpacing: 0.3,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Container(
                                              padding: const EdgeInsets.all(10),
                                              decoration: BoxDecoration(
                                                color: Colors.white.withValues(
                                                  alpha: 0.22,
                                                ),
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons.receipt_long_rounded,
                                                color: Colors.white,
                                                size: 26,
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

                        const SizedBox(height: 16),

                        // KARTU 2: PILIHAN METODE PEMBAYARAN (MODERN)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: const Color(0xFFBFDBFE),
                              width: 1.4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF1D4ED8)
                                    .withValues(alpha: 0.10),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.account_balance_wallet_rounded,
                                    color: Color(0xFF1D4ED8),
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Pilih Metode Pembayaran',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0A2540),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildMethodCard(
                                      value: 'qris',
                                      title: 'QRIS',
                                      subtitle: 'Scan & Bayar',
                                      icon: Icons.qr_code_2_rounded,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildMethodCard(
                                      value: 'cash',
                                      title: 'Cash (Tunai)',
                                      subtitle: 'Bayar di Akhir',
                                      icon: Icons.payments_rounded,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Konten sesuai metode
                              if (_metode == 'qris') ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFFF0F9FF),
                                        Color(0xFFE0F2FE),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: const Color(0xFF7DD3FC),
                                      width: 1.4,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.qr_code_scanner_rounded,
                                            size: 18,
                                            color: Color(0xFF0284C7),
                                          ),
                                          SizedBox(width: 6),
                                          Text(
                                            'Scan QRIS di bawah ini',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF0A2540),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF0284C7)
                                                  .withValues(alpha: 0.14),
                                              blurRadius: 12,
                                            ),
                                          ],
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          child: Image.asset(
                                            'assets/images/qris_toko.png',
                                            height: 210,
                                            fit: BoxFit.contain,
                                            errorBuilder: (_, __, ___) =>
                                                const Padding(
                                                  padding: EdgeInsets.all(18),
                                                  child: Text(
                                                    'Gambar QRIS belum ada di assets/images/qris_toko.png',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ] else ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFECFDF5),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: const Color(0xFF6EE7B7),
                                      width: 1.3,
                                    ),
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(
                                        Icons.info_outline_rounded,
                                        color: Color(0xFF059669),
                                        size: 22,
                                      ),
                                      SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'Pembayaran tunai dilakukan pada saat serah terima perangkat. Pilihan pengambilan dapat diatur pada tahap berikutnya.',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF065F46),
                                            height: 1.35,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              const SizedBox(height: 20),

                              // TOMBOL KONFIRMASI
                              Container(
                                width: double.infinity,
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
                                          .withValues(alpha: 0.38),
                                      blurRadius: 14,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(30),
                                    onTap: _isSaving
                                        ? null
                                        : _konfirmasiPembayaran,
                                    child: Center(
                                      child: _isSaving
                                          ? const SizedBox(
                                              width: 22,
                                              height: 22,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.5,
                                                color: Colors.white,
                                              ),
                                            )
                                          : Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                const Icon(
                                                  Icons.verified_rounded,
                                                  color: Colors.white,
                                                  size: 20,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  _metode == 'qris'
                                                      ? 'Saya Sudah Membayar (QRIS)'
                                                      : 'Konfirmasi Bayar di Akhir (Cash)',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 14.5,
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
                        ),
                      ],
                    ),
                  ),
                ),

                // 3. FOOTER BRAND iFixTracker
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

  Widget _buildMethodCard({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final bool selected = _metode == value;
    return GestureDetector(
      onTap: () => setState(() => _metode = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                )
              : null,
          color: selected ? null : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? const Color(0xFF1D4ED8) : const Color(0xFFCBD5E1),
            width: 1.5,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: const Color(0xFF2563EB).withValues(alpha: 0.30),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ]
              : [],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.22)
                    : const Color(0xFFDBEAFE),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: selected ? Colors.white : const Color(0xFF1D4ED8),
                size: 22,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : const Color(0xFF0A2540),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected
                    ? Colors.white.withValues(alpha: 0.85)
                    : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
