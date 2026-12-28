part of 'cek_service_tab.dart';

// ignore_for_file: invalid_use_of_protected_member

extension TrackingTahapan on _TrackingDetailScreenState {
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

  Widget _buildCostConfirmationCard(dynamic biaya, Map<String, dynamic> data) {
    final String statusKonfirmasi =
        (data['statusKonfirmasi'] ??
                data['persetujuanPelanggan'] ??
                data['statusPersetujuan'] ??
                '')
            .toString()
            .toLowerCase();
    final bool sudahDibatalkan =
        data['isDibatalkan'] == true ||
        statusKonfirmasi == 'batal' ||
        statusKonfirmasi == 'dibatalkan' ||
        statusKonfirmasi == 'ditolak';
    final bool bisaPilihPengambilan = sudahDibatalkan && !_isUpdatingAction;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.price_check_rounded,
                color: Color(0xFFD97706),
                size: 21,
              ),
              SizedBox(width: 8),
              Text(
                'Konfirmasi Estimasi Biaya',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                  color: Color(0xFF92400E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Total biaya perbaikan sebesar ${_formatRupiah(biaya)}. Lihat foto bukti & rincian pengecekan sebelum menyetujui.',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF78350F),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  RuteSamping(
                    builder: (_) => DetailHasilPengecekanPage(
                      data: data,
                      formatRupiah: _formatRupiah,
                      onSetuju: () async {
                        setState(() => _isUpdatingAction = true);
                        try {
                          await denganProses(
                            context,
                            () => FirestoreService().responPersetujuanPelanggan(
                              widget.docId,
                              true,
                            ),
                            pesan: 'Mengirim...',
                            tampilGagal: true,
                          );
                          if (!mounted) return;
                          _showTopToast(
                            title: 'Perbaikan Disetujui',
                            message: 'Terima kasih! Teknisi mulai mengerjakan HP Anda.',
                            icon: Icons.check_circle_rounded,
                            accentColor: const Color(0xFF059669),
                            bgTint: const Color(0xFFECFDF5),
                          );
                        } finally {
                          if (mounted) {
                            setState(() => _isUpdatingAction = false);
                          }
                        }
                      },
                      onBatalkan: () async {
                        setState(() => _isUpdatingAction = true);
                        try {
                          await denganProses(
                            context,
                            () => FirestoreService().responPersetujuanPelanggan(
                              widget.docId,
                              false,
                            ),
                            pesan: 'Mengirim...',
                            tampilGagal: true,
                          );
                          if (!mounted) return;
                          _showTopToast(
                            title: 'Perbaikan Dibatalkan',
                            message: 'Unit siap diambil kembali atau diantar ke alamat Anda.',
                            icon: Icons.cancel_rounded,
                            accentColor: const Color(0xFFDC2626),
                            bgTint: const Color(0xFFFEF2F2),
                          );
                        } finally {
                          if (mounted) {
                            setState(() => _isUpdatingAction = false);
                          }
                        }
                      },
                    ),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF0A66E8),
                side: const BorderSide(color: Color(0xFF0A66E8), width: 1.3),
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.visibility_rounded, size: 18),
              label: const Text(
                'Lihat Detail Hasil Pengecekan',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: !bisaPilihPengambilan
                      ? null
                      : () => FirestoreService().pilihMetodePengambilan(
                          widget.docId,
                          'diambil',
                        ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0A66E8),
                    side: BorderSide(
                      color: bisaPilihPengambilan
                          ? const Color(0xFF0A66E8)
                          : const Color(0xFFCBD5E1),
                      width: 1.3,
                    ),
                    disabledForegroundColor: const Color(0xFF94A3B8),
                    backgroundColor: bisaPilihPengambilan
                        ? Colors.white
                        : const Color(0xFFF1F5F9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.storefront_rounded, size: 17),
                  label: const Text('Diambil'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: !bisaPilihPengambilan
                      ? null
                      : () => FirestoreService().pilihMetodePengambilan(
                          widget.docId,
                          'diantar',
                        ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0A66E8),
                    disabledBackgroundColor: const Color(0xFFE2E8F0),
                    disabledForegroundColor: const Color(0xFF94A3B8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.delivery_dining_rounded, size: 17),
                  label: const Text('Diantar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBuktiSelesaiButtonCard(Map<String, dynamic> data) {
    final String statusPembayaran = (data['statusPembayaran'] ?? '')
        .toString()
        .toLowerCase();
    final bool isDitolak =
        statusPembayaran == 'tidak_valid' ||
        statusPembayaran.contains('ditolak') ||
        statusPembayaran.contains('tolak') ||
        statusPembayaran.contains('gagal') ||
        statusPembayaran.contains('ulang');

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF6EE7B7), width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_rounded,
                color: Color(0xFF059669),
                size: 21,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Perangkat Selesai Diperbaiki!',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: Color(0xFF065F46),
                  ),
                ),
              ),
              if (isDitolak)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFDC2626),
                      width: 1.2,
                    ),
                  ),
                  child: const Text(
                    'Tolak',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Teknisi telah mengunggah foto bukti & catatan hasil perbaikan akhir.',
            style: TextStyle(fontSize: 12, color: Color(0xFF047857)),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  RuteSamping(
                    builder: (_) => DetailBuktiSelesaiPage(
                      data: data,
                      docId: widget.docId,
                      collectionName: widget.collectionName,
                    ),
                  ),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF059669),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.photo_camera_back_rounded, size: 18),
              label: const Text(
                'Lihat Bukti Kondisi Selesai',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPengambilanCard(Map<String, dynamic> data) {
    final metodePengambilan = (data['metodePengambilan'] ?? '')
        .toString()
        .toLowerCase();
    final statusPengambilan = (data['statusPengambilan'] ?? '')
        .toString()
        .toLowerCase();
    final pesanAdmin = (data['pesanAdminPengambilan'] ?? '').toString().trim();

    if (statusPengambilan == 'selesai') {
      return const SizedBox.shrink();
    }

    Future<void> pilihMetode(String metode) async {
      try {
        await denganProses(
          context,
          () => FirebaseFirestore.instance
              .collection(widget.collectionName)
              .doc(widget.docId)
              .update({
                'metodePengambilan': metode,
                'statusPengambilan': 'menunggu_admin',
                'pesanAdminPengambilan': '',
                'updatedAt': FieldValue.serverTimestamp(),
              }),
          pesan: 'Menyimpan...',
        );
        if (!mounted) return;
        _showTopToast(
          title: 'Permintaan Terkirim',
          message: metode == 'diambil'
              ? 'Permintaan Ambil di Konter dikirim ke Admin!'
              : 'Permintaan Diantar dikirim ke Admin!',
          icon: Icons.check_circle_rounded,
          accentColor: const Color(0xFF059669),
          bgTint: const Color(0xFFECFDF5),
        );
      } catch (e) {
        if (!mounted) return;
        _showTopToast(
          title: 'Gagal Mengirim Pilihan',
          message: '$e',
          icon: Icons.error_outline_rounded,
          accentColor: const Color(0xFFDC2626),
          bgTint: const Color(0xFFFEF2F2),
        );
      }
    }

    if (metodePengambilan.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFF93C5FD), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0A4DA2).withValues(alpha: 0.10),
              blurRadius: 16,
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
                  Icons.local_shipping_rounded,
                  color: Color(0xFF0A66E8),
                  size: 22,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pilih Pengambilan Perangkat',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0A2540),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Perangkat Anda sudah siap! Silakan pilih apakah ingin diambil di konter atau diantar ke alamat Anda.',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF475569),
                height: 1.35,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => pilihMetode('diambil'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0A66E8),
                      side: const BorderSide(
                        color: Color(0xFF0A66E8),
                        width: 1.4,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.storefront_rounded, size: 18),
                    label: const Text(
                      'Diambil',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => pilihMetode('diantar'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF0A66E8),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.delivery_dining_rounded, size: 18),
                    label: const Text(
                      'Diantar',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    if (statusPengambilan == 'menunggu_admin' || pesanAdmin.isEmpty) {
      final labelMetode = metodePengambilan == 'diambil'
          ? 'Ambil di Konter'
          : 'Diantar';
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFBFDBFE), width: 1.4),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.hourglass_top_rounded,
              color: Color(0xFF1D4ED8),
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Permintaan "$labelMetode" telah dikirim. Menunggu konfirmasi & jadwal dari admin...',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E3A8A),
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final isDiambil = metodePengambilan == 'diambil';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF6EE7B7), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF059669).withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: const BoxDecoration(
                  color: Color(0xFF059669),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isDiambil
                      ? Icons.storefront_rounded
                      : Icons.delivery_dining_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isDiambil
                      ? 'Info Pengambilan di Konter'
                      : 'Info Pengantaran Perangkat',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF065F46),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFA7F3D0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pesan dari Admin (iFixTracker):',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  pesanAdmin,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0A2540),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: FilledButton.icon(
              onPressed: _isUpdatingAction
                  ? null
                  : () => _updateAksiPelanggan({
                      'statusPengambilan': 'selesai',
                      'updatedAt': FieldValue.serverTimestamp(),
                    }, 'Terima kasih! Proses servis Anda telah selesai.'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF059669),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.check_circle_rounded, size: 18),
              label: const Text(
                'Mengerti',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(dynamic biaya, String statusPembayaran) {
    final bool sudahKonfirmasi =
        statusPembayaran.toLowerCase().contains('menunggu verifikasi') ||
        statusPembayaran.toLowerCase().contains('lunas') ||
        statusPembayaran.toLowerCase().contains('dibayar');

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.payments_rounded, color: Color(0xFF1D4ED8), size: 21),
              SizedBox(width: 8),
              Text(
                'Pembayaran Servis',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                  color: Color(0xFF1E3A8A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            sudahKonfirmasi
                ? 'Status pembayaran: $statusPembayaran'
                : 'Total tagihan sebesar ${_formatRupiah(biaya)}. Silakan lakukan pembayaran lalu konfirmasi di bawah.',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF1E40AF),
              height: 1.35,
            ),
          ),
          if (!sudahKonfirmasi) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isUpdatingAction
                    ? null
                    : () => _updateAksiPelanggan(
                        {
                          'statusPembayaran': 'Menunggu Verifikasi Admin',
                          'updatedAt': FieldValue.serverTimestamp(),
                        },
                        'Konfirmasi pembayaran terkirim! Menunggu verifikasi admin.',
                      ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1D4ED8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.check_circle_rounded, size: 18),
                label: const Text(
                  'Saya Sudah Membayar',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimelineCard(
    int activeStep,
    bool isPengambilanSelesai, {
    bool isSelesaiDiRumah = false,
    Map<String, dynamic>? data,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E3A8A).withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _CardSoftWavePainter()),
            ),
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 12, 14, 6),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                          ),
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(20),
                            bottomRight: Radius.circular(20),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.show_chart_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Pelacakan Status Servis',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      const Row(
                        children: [
                          Icon(
                            Icons.sync_rounded,
                            size: 13,
                            color: Color(0xFF2563EB),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Real-Time',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E3A8A),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: Column(
                    children: List.generate(AppConstants.tahapanStatus.length, (
                      index,
                    ) {
                      final bool isLast =
                          index == AppConstants.tahapanStatus.length - 1;
                      final bool isDone =
                          index < activeStep ||
                          (isLast && isPengambilanSelesai);
                      final bool isActive =
                          index == activeStep && !isPengambilanSelesai;

                      final bool canReviewBefore =
                          index == 1 &&
                          isDone &&
                          data != null &&
                          !isSelesaiDiRumah;
                      final bool canReviewAfter =
                          index == 4 &&
                          isDone &&
                          data != null &&
                          !isSelesaiDiRumah;

                      return MunculBerurutan(
                        urutan: index,
                        child: _buildTimelineItem(
                          urutan: index,
                          title: (isLast && isSelesaiDiRumah)
                              ? 'Servis Selesai di Rumah'
                              : AppConstants.tahapanStatus[index],
                          isDone: isDone,
                          isActive: isActive,
                          isLast: isLast,
                          subtitle: isDone
                              ? 'Tahap selesai'
                              : isActive
                              ? 'Sedang diproses...'
                              : null,
                          onTap: canReviewBefore
                              ? () => Navigator.push(
                                  context,
                                  RuteSamping(
                                    builder: (_) => ReviewHasilServisPage(
                                      data: data,
                                      tipe: 'before',
                                    ),
                                  ),
                                )
                              : canReviewAfter
                              ? () => Navigator.push(
                                  context,
                                  RuteSamping(
                                    builder: (_) => ReviewHasilServisPage(
                                      data: data,
                                      tipe: 'after',
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem({
    required String title,
    required bool isDone,
    required bool isActive,
    required bool isLast,
    required int urutan,
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 34,
            child: Column(
              children: [
                if (isActive)
                  Denyut(
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFBFDBFE),
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF2563EB)
                                .withValues(alpha: 0.40),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.settings_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  )
                else if (isDone)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Color(0xFF10B981),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  )
                else
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFCBD5E1),
                        width: 2,
                      ),
                    ),
                  ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2.2,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      child: GarisTahap(selesai: isDone, urutan: urutan),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                margin: EdgeInsets.only(bottom: isLast ? 0 : 10),
                padding: (isDone || isActive)
                    ? EdgeInsets.fromLTRB(12, 10, 12, onTap != null ? 8 : 10)
                    : const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: isActive
                    ? BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFDBEAFE), Color(0xFFEFF6FF)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF93C5FD)),
                      )
                    : isDone
                    ? BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      )
                    : null,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: (isActive || isDone)
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: isActive
                                      ? const Color(0xFF1E3A8A)
                                      : isDone
                                      ? const Color(0xFF065F46)
                                      : const Color(0xFF64748B),
                                ),
                              ),
                              if (subtitle != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  subtitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isActive
                                        ? const Color(0xFF3B82F6)
                                        : const Color(0xFF059669),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (isDone)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD1FAE5),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text(
                              'Selesai',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF047857),
                              ),
                            ),
                          )
                        else if (isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text(
                              'Sedang Diproses',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (onTap != null) ...[
                      const SizedBox(height: 8),
                      Divider(
                        height: 1,
                        thickness: 0.9,
                        color: const Color(0xFFBBF7D0),
                      ),
                      const SizedBox(height: 7),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Lihat detail pengecekan',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0284C7), // biru halus
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: Color(0xFF0284C7), // biru halus
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
