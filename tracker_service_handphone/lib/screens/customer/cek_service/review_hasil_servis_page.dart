part of 'cek_service_tab.dart';

class ReviewHasilServisPage extends StatelessWidget {
  final Map<String, dynamic> data;
  final String tipe; // 'before' (pengecekan) atau 'after' (kondisi selesai)

  const ReviewHasilServisPage({
    super.key,
    required this.data,
    required this.tipe,
  });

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

  Widget _buildFoto(String base64Str) {
    if (base64Str.isEmpty) {
      return Container(
        width: double.infinity,
        height: 180,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFCBD5E1)),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_not_supported_rounded,
                size: 42, color: Color(0xFF94A3B8)),
            SizedBox(height: 8),
            Text(
              'Foto belum tersedia',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    try {
      final bytes = base64Decode(base64Str);
      return FotoBisaZoom(foto: MemoryImage(bytes));
    } catch (_) {
      return Container(
        width: double.infinity,
        height: 180,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Text(
          'Gagal memuat foto',
          style: TextStyle(color: Color(0xFFDC2626)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isBefore = tipe == 'before';
    final String kodeUnik = (data['kodeUnik'] ?? '-').toString();
    final String modelHp =
        (data['modelHp'] ?? data['merkTipeHp'] ?? data['perangkat'] ?? '-')
            .toString();
    final String nama =
        (data['namaPelanggan'] ?? data['namaLengkap'] ?? '-').toString();

    final String fotoBase64 = isBefore
        ? (data['fotoBuktiPengecekan'] ?? '').toString()
        : (data['fotoBuktiSelesai'] ?? '').toString();

    final String detailText = isBefore
        ? (data['detailKerusakan'] ?? '-').toString()
        : (data['catatanSelesai'] ??
                data['catatanPerbaikan'] ??
                data['detailKerusakan'] ??
                'Perbaikan telah selesai dilakukan dengan baik.')
            .toString();

    final List<String> komponen = (data['komponenDiganti'] is List)
        ? List<String>.from(
            (data['komponenDiganti'] as List).map((e) => e.toString()),
          )
        : [];

    final dynamic biaya =
        data['rincianBiaya'] ?? data['estimasiBiaya'] ?? data['biaya'] ?? 0;

    final Color accent =
        isBefore ? const Color(0xFF0A66E8) : const Color(0xFF059669);
    final Color accentSoft =
        isBefore ? const Color(0xFFDBEAFE) : const Color(0xFFD1FAE5);

    return Scaffold(
      backgroundColor: const Color(0xFFEAF2FC),
      body: Stack(
        children: [
          // Header Wave Biru
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 245,
            child: CustomPaint(painter: _TrackingHeaderPainter()),
          ),
          // Hiasan Kunci Pas & Gear
          Positioned(
            top: 12,
            right: 12,
            child: Transform.rotate(
              angle: 0.45,
              child: Icon(
                Icons.build_rounded,
                size: 82,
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
          Positioned(
            top: 320,
            left: -24,
            child: Icon(
              Icons.settings_rounded,
              size: 72,
              color: const Color(0xFF60A5FA).withValues(alpha: 0.18),
            ),
          ),
          // Wave Footer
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
                // Header Kustom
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
                              color: Colors.white.withValues(alpha: 0.5),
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
                            Text(
                              isBefore
                                  ? 'Review Pengecekan'
                                  : 'Review Kondisi Selesai',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                kodeUnik,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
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
                          color: Colors.white.withValues(alpha: 0.2),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Icon(
                          isBefore
                              ? Icons.troubleshoot_rounded
                              : Icons.verified_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),

                // Konten Scrollable
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                    child: Column(
                      children: [
                        // Badge Status Before / After
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isBefore
                                  ? const [
                                      Color(0xFF1D4ED8),
                                      Color(0xFF0EA5E9),
                                    ]
                                  : const [
                                      Color(0xFF059669),
                                      Color(0xFF10B981),
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: accent.withValues(alpha: 0.28),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.22),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isBefore
                                      ? Icons.history_edu_rounded
                                      : Icons.task_alt_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isBefore
                                          ? 'KONDISI AWAL'
                                          : 'KONDISI AKHIR',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                    Text(
                                      '$modelHp • $nama',
                                      style: TextStyle(
                                        color: Colors.white
                                            .withValues(alpha: 0.9),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Kartu Foto Bukti
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.white, width: 1.8),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF1E3A8A)
                                    .withValues(alpha: 0.10),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.camera_alt_rounded,
                                    color: accent,
                                    size: 19,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    isBefore
                                        ? 'Foto Bukti Pengecekan'
                                        : 'Foto Bukti Kondisi Selesai',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0A2540),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _buildFoto(fotoBase64),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Kartu Rincian
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: accentSoft,
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: accent.withValues(alpha: 0.08),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.description_rounded,
                                    color: accent,
                                    size: 19,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    isBefore
                                        ? 'Detail Kerusakan'
                                        : 'Catatan Hasil Perbaikan',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0A2540),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Text(
                                  detailText,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF334155),
                                    height: 1.4,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (isBefore && komponen.isNotEmpty) ...[
                                const SizedBox(height: 14),
                                const Text(
                                  'Komponen Diganti',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0A2540),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: komponen
                                      .map(
                                        (k) => Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: accentSoft,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            k,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: accent,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                              if (isBefore) ...[
                                const SizedBox(height: 14),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFECFDF5),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: const Color(0xFF6EE7B7),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Total Biaya',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF065F46),
                                        ),
                                      ),
                                      Text(
                                        _formatRupiah(biaya),
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF047857),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Footer Brand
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
}