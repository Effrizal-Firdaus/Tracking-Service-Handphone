part of '../dashboard/unified_dashboard.dart';

class _PanelPembayaranDitempat extends StatefulWidget {
  final ServiceTicketModel tiket;
  final FirestoreService firestoreService;
  final VoidCallback onSelesai;

  const _PanelPembayaranDitempat({
    required this.tiket,
    required this.firestoreService,
    required this.onSelesai,
  });

  @override
  State<_PanelPembayaranDitempat> createState() =>
      _PanelPembayaranDitempatState();
}

class _PanelPembayaranDitempatState extends State<_PanelPembayaranDitempat> {
  final _biayaCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();
  String _metode = 'cash';
  bool _isSaving = false;
  bool _biayaError = false;
  Timer? _errorTimer;

  @override
  void dispose() {
    _errorTimer?.cancel();
    _biayaCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  /// Notifikasi modern mengambang di bagian atas layar (otomatis hilang 3 detik)
  void _tampilkanNotifAtas(
    BuildContext context, {
    required String pesan,
    bool isError = false,
  }) {
    isError
        ? TopToast.gagal(context, pesan)
        : TopToast.sukses(context, pesan);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: warnaPeran(const Color(0xFFBFDBFE))),
        boxShadow: [
          BoxShadow(
            color: warnaPeran(const Color(0xFF0A4DA2)).withValues(alpha: 0.08),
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
              Icon(Icons.payments_rounded, color: warnaPeran(const Color(0xFF0A66E8))),
              SizedBox(width: 8),
              Text(
                'Pembayaran di Rumah',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: warnaPeran(const Color(0xFF0A2540)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _biayaCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [FormatRibuan()],
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              // Hilangkan tanda merah begitu user mulai mengetik
              if (_biayaError) setState(() => _biayaError = false);
            },
            decoration: InputDecoration(
              labelText: 'Total Biaya (Rp) *',
              labelStyle: TextStyle(
                color: _biayaError ? const Color(0xFFDC2626) : null,
              ),
              hintText: 'Contoh: 150.000',
              errorText: _biayaError ? 'Total biaya wajib diisi!' : null,
              prefixIcon: Icon(
                Icons.money_rounded,
                color: _biayaError ? const Color(0xFFDC2626) : null,
              ),
              filled: true,
              fillColor: _biayaError
                  ? const Color(0xFFFEF2F2)
                  : warnaPeran(const Color(0xFFF8FAFC)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: _biayaError
                      ? const Color(0xFFDC2626)
                      : const Color(0xFFCBD5E1),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: _biayaError
                      ? const Color(0xFFDC2626)
                      : warnaPeran(const Color(0xFF0A66E8)),
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _catatanCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Catatan Perbaikan (Opsional)',
              hintText: 'Contoh: Ganti baterai & bersihkan port',
              filled: true,
              fillColor: warnaPeran(const Color(0xFFF8FAFC)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Metode Pembayaran:',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Cash (Tunai)')),
                  selected: _metode == 'cash',
                  onSelected: (_) => setState(() => _metode = 'cash'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('QRIS')),
                  selected: _metode == 'qris',
                  onSelected: (_) => setState(() => _metode = 'qris'),
                ),
              ),
            ],
          ),
          if (_metode == 'qris') ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: warnaPeran(const Color(0xFFF8FAFC)),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: Column(
                children: [
                  const Text(
                    'Scan QRIS di bawah ini:',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/qris_toko.png',
                      height: 220,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Gambar QR belum ada di assets/images/qris_toko.png',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: Colors.red),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _isSaving
                  ? null
                  : () async {
                      final rawBiaya = _biayaCtrl.text.replaceAll(
                        RegExp(r'[^0-9]'),
                        '',
                      );
                      final totalBiaya = int.tryParse(rawBiaya) ?? 0;

                      if (totalBiaya <= 0) {
                        setState(() => _biayaError = true);
                        _errorTimer?.cancel();
                        _errorTimer = Timer(const Duration(seconds: 3), () {
                          if (mounted) setState(() => _biayaError = false);
                        });
                        _tampilkanNotifAtas(
                          context,
                          pesan: 'Masukkan nominal biaya yang valid.',
                          isError: true,
                        );
                        return;
                      }

                      setState(() => _isSaving = true);
                      try {
                        await denganProses(
                          context,
                          () => widget.firestoreService
                              .lunasiPembayaranGoServiceDitempat(
                                kodeUnik: widget.tiket.kodeUnik,
                                goServiceDocId: widget.tiket.goServiceDocId,
                                totalBiaya: totalBiaya,
                                metodePembayaran: _metode,
                                catatanPerbaikan: _catatanCtrl.text.trim(),
                              ),
                          pesan: 'Menyimpan...',
                          tampilGagal: true,
                        );
                        if (!mounted) return;
                        _tampilkanNotifAtas(
                          context,
                          pesan:
                              'Lunas (${_metode.toUpperCase()})! Tiket selesai di Tahap 7.',
                          isError: false,
                        );
                        widget.onSelesai();
                      } finally {
                        if (mounted) setState(() => _isSaving = false);
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF059669),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.verified_rounded),
              label: Text(
                'Konfirmasi Lunas (${_metode.toUpperCase()})',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PanelKonfirmasiPengambilan extends StatefulWidget {
  final String kodeUnik;
  final FirestoreService firestoreService;

  const _PanelKonfirmasiPengambilan({
    required this.kodeUnik,
    required this.firestoreService,
  });

  @override
  State<_PanelKonfirmasiPengambilan> createState() =>
      _PanelKonfirmasiPengambilanState();
}

class _PanelKonfirmasiPengambilanState
    extends State<_PanelKonfirmasiPengambilan> {
  final _pesanCtrl = TextEditingController();
  bool _isSending = false;
  bool _pesanError = false;

  @override
  void dispose() {
    _pesanCtrl.dispose();
    super.dispose();
  }

  void _showTopToast(
    BuildContext context, {
    required String pesan,
    bool isError = false,
  }) {
    isError
        ? TopToast.gagal(context, pesan)
        : TopToast.sukses(context, pesan);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('services')
          .doc(widget.kodeUnik)
          .snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data();
        if (data == null) return const SizedBox.shrink();

        final metode = (data['metodePengambilan'] ?? '')
            .toString()
            .toLowerCase();
        final statusPengambilan = (data['statusPengambilan'] ?? '')
            .toString()
            .toLowerCase();
        final pesanTerkirim = (data['pesanAdminPengambilan'] ?? '')
            .toString()
            .trim();

        // 1. Customer belum memilih Diambil / Diantar
        if (metode.isEmpty) {
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: warnaPeran(const Color(0xFFEFF6FF)),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: warnaPeran(const Color(0xFFBFDBFE))),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.hourglass_top_rounded,
                  color: warnaPeran(const Color(0xFF1D4ED8)),
                  size: 20,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Menunggu customer memilih pengambilan (Diambil di Konter / Diantar).',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: warnaPeran(const Color(0xFF1E3A8A)),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final isDiambil = metode == 'diambil';
        final labelMetode = isDiambil ? 'Ambil di Konter' : 'Diantar ke Alamat';

        final bool isArchived = data['isArchived'] == true;

        // 2. Pesan sudah dikirim / customer sudah klik "Mengerti" (tampilkan riwayat 1 arah)
        if ((statusPengambilan == 'terkirim' ||
                statusPengambilan == 'selesai') &&
            pesanTerkirim.isNotEmpty) {
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF6EE7B7), width: 1.4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isDiambil
                          ? Icons.storefront_rounded
                          : Icons.delivery_dining_rounded,
                      color: const Color(0xFF059669),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isArchived
                            ? 'Diarsipkan ($labelMetode)'
                            : 'Pesan Terkirim ($labelMetode)',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF065F46),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  pesanTerkirim,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: warnaPeran(const Color(0xFF0A2540)),
                    height: 1.35,
                  ),
                ),
                if (!isArchived && statusPengambilan == 'selesai') ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: FilledButton.icon(
                      onPressed: _isSending
                          ? null
                          : () async {
                              setState(() => _isSending = true);
                              try {
                                await denganProses(
                                  context,
                                  () => FirebaseFirestore.instance
                                      .collection('services')
                                      .doc(widget.kodeUnik)
                                      .update({
                                        'isArchived': true,
                                        'archivedAt':
                                            FieldValue.serverTimestamp(),
                                      }),
                                  pesan: 'Menyimpan...',
                                );
                                if (!mounted) return;
                                _showTopToast(
                                  context,
                                  pesan:
                                      'Pesanan berhasil dipindahkan ke Arsip!',
                                );
                                Navigator.pop(context);
                              } catch (e) {
                                if (!mounted) return;
                                _showTopToast(
                                  context,
                                  pesan: 'Gagal mengarsipkan: $e',
                                  isError: true,
                                );
                              } finally {
                                if (mounted) setState(() => _isSending = false);
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: warnaPeran(const Color(0xFF1565C0)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.inventory_2_rounded, size: 18),
                      label: const Text(
                        'Arsipkan (Sudah Diterima Customer)',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        }

        // 3. Menunggu Admin menulis pesan wajib 1 arah
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F3FF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFC4B5FD), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isDiambil
                        ? Icons.storefront_rounded
                        : Icons.delivery_dining_rounded,
                    color: const Color(0xFF6D28D9),
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Customer Memilih: $labelMetode',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF4C1D95),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Tulis pesan/jadwal untuk customer (wajib diisi sebagai info 1 arah):',
                style: TextStyle(fontSize: 12, color: Color(0xFF5B21B6)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _pesanCtrl,
                maxLines: 3,
                onChanged: (_) {
                  if (_pesanError) setState(() => _pesanError = false);
                },
                decoration: InputDecoration(
                  hintText: isDiambil
                      ? 'Contoh: Baik, silakan diambil hari ini sampai jam 20.00 WIB.'
                      : 'Contoh: Baik, akan kami antar hari ini sekitar jam 16.00 WIB.',
                  hintStyle: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8),
                  ),
                  errorText: _pesanError
                      ? 'Pesan untuk customer wajib diisi!'
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: _pesanError
                          ? const Color(0xFFDC2626)
                          : const Color(0xFFDDD6FE),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: _isSending
                      ? null
                      : () async {
                          final pesan = _pesanCtrl.text.trim();
                          if (pesan.isEmpty) {
                            setState(() => _pesanError = true);
                            _showTopToast(
                              context,
                              pesan:
                                  'Isi pesan terlebih dahulu sebelum mengirim!',
                              isError: true,
                            );
                            return;
                          }

                          setState(() => _isSending = true);
                          try {
                            await denganProses(
                              context,
                              () => widget.firestoreService
                                  .kirimPesanAdminPengambilan(
                                    kodeUnik: widget.kodeUnik,
                                    pesan: pesan,
                                  ),
                              pesan: 'Mengirim...',
                            );
                            if (!mounted) return;
                            _showTopToast(
                              context,
                              pesan: 'Pesan berhasil dikirim ke customer!',
                            );
                          } catch (e) {
                            if (!mounted) return;
                            _showTopToast(
                              context,
                              pesan: 'Gagal mengirim pesan: $e',
                              isError: true,
                            );
                          } finally {
                            if (mounted) setState(() => _isSending = false);
                          }
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF6D28D9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: _isSending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 18),
                  label: const Text(
                    'Kirim Pesan ke Customer',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
