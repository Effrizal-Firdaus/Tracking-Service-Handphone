part of '../dashboard/unified_dashboard.dart';

class InputBuktiSelesaiPage extends StatefulWidget {
  final ServiceTicketModel tiket;

  const InputBuktiSelesaiPage({super.key, required this.tiket});

  @override
  State<InputBuktiSelesaiPage> createState() => _InputBuktiSelesaiPageState();
}

class _InputBuktiSelesaiPageState extends State<InputBuktiSelesaiPage> {
  final _catatanCtrl = TextEditingController();
  Uint8List? _fotoSelesaiBytes;
  bool _isSubmitting = false;

  bool _errFoto = false;
  bool _errCatatan = false;
  Timer? _errorTimer;

  final List<String> _opsiQc = const [
    'Layar & Touchscreen Normal',
    'Baterai & Pengisian Normal',
    'Kamera & Speaker Normal',
    'Sinyal & Wi-Fi Normal',
  ];
  final Set<String> _qcTerpilih = {};

  @override
  void dispose() {
    _errorTimer?.cancel();
    _catatanCtrl.dispose();
    super.dispose();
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

  Future<void> _ambilFotoSelesai() async {
    final Uint8List? hasilFoto = await ambilFotoKamera(context);
    if (hasilFoto != null && mounted) {
      setState(() {
        _fotoSelesaiBytes = hasilFoto;
        _errFoto = false;
      });
    }
  }

  Future<void> _simpanDanLanjutPembayaran() async {
    setState(() {
      _errFoto = _fotoSelesaiBytes == null;
      _errCatatan = _catatanCtrl.text.trim().isEmpty;
    });

    if (_errFoto || _errCatatan) {
      _errorTimer?.cancel();
      _errorTimer = Timer(const Duration(seconds: 3), () {
        if (!mounted) return;
        setState(() {
          _errFoto = false;
          _errCatatan = false;
        });
      });

      _showTopToast(
        title: 'Data Belum Lengkap',
        message: _errFoto
            ? 'Ambil foto bukti kondisi selesai terlebih dahulu.'
            : 'Isi catatan akhir teknisi terlebih dahulu.',
        icon: Icons.warning_amber_rounded,
        accentColor: const Color(0xFFDC2626),
        bgTint: const Color(0xFFFEF2F2),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final fotoBase64 = base64Encode(_fotoSelesaiBytes!);
      final catatan = _catatanCtrl.text.trim();

      final collectionsToCheck = ['service_tickets', 'tickets', 'services'];
      DocumentReference? docRef;

      for (final colName in collectionsToCheck) {
        final col = FirebaseFirestore.instance.collection(colName);

        // 1. Cek langsung berdasarkan Document ID
        final directDoc = await col.doc(widget.tiket.kodeUnik).get();
        if (directDoc.exists) {
          docRef = directDoc.reference;
          break;
        }

        // 2. Cek berdasarkan field 'kodeUnik'
        final query = await col
            .where('kodeUnik', isEqualTo: widget.tiket.kodeUnik)
            .limit(1)
            .get();
        if (query.docs.isNotEmpty) {
          docRef = query.docs.first.reference;
          break;
        }
      }

      if (docRef == null) {
        throw Exception(
          'Dokumen tiket (${widget.tiket.kodeUnik}) tidak ditemukan di Firestore.',
        );
      }

      await denganProses(
        context,
        () => docRef!.update({
          'fotoBuktiSelesai': fotoBase64,
          'catatanSelesai': catatan,
          'checklistQc': _qcTerpilih.toList(),
          'statusStep': 6,
          'statusLabel': 'Pembayaran',
          'status': 'Pembayaran',
          'updatedAt': FieldValue.serverTimestamp(),
        }),
        pesan: 'Menyimpan...',
      );

      if (!mounted) return;
      _showTopToast(
        title: 'Bukti Selesai Tersimpan',
        message: 'Lanjut ke Tahap Pembayaran.',
        icon: Icons.check_circle_rounded,
        accentColor: const Color(0xFF059669),
        bgTint: const Color(0xFFECFDF5),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      _showTopToast(
        title: 'Gagal Menyimpan',
        message: '$e',
        icon: Icons.error_outline_rounded,
        accentColor: const Color(0xFFDC2626),
        bgTint: const Color(0xFFFEF2F2),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  bool get _adaIsian =>
      _fotoSelesaiBytes != null ||
      _catatanCtrl.text.trim().isNotEmpty ||
      _qcTerpilih.isNotEmpty;

  /// Tanya dulu sebelum keluar kalau sudah ada foto atau isian.
  Future<void> _cobaKeluar() async {
    if (!_isSubmitting && _adaIsian) {
      final ya = await tanyaKonfirmasi(
        context,
        judul: 'Keluar dari form?',
        pesan: 'Foto dan isian yang belum dikirim akan hilang.',
        tombolYa: 'Ya, keluar',
      );
      if (!ya || !mounted) return;
    }
    Navigator.pop(context, false);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (sudahKeluar, _) {
        if (!sudahKeluar) _cobaKeluar();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false, // latar & footer tetap diam
        backgroundColor: warnaPeran(const Color(0xFFEFF6FF)),
        body: Stack(
          children: [
            // 1. Motif Gelombang Biru Atas
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 220,
              child: CustomPaint(
                painter: _TopWavePainter(),
                child: const SizedBox.expand(),
              ),
            ),
  
            // Aksen Ikon Kanan Atas
            Positioned(
              right: 22,
              top: 54,
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                ),
                child: const Icon(
                  Icons.verified_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
  
            // 2. Motif Gelombang Biru Bawah
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 100,
              child: CustomPaint(
                painter: _BottomWavePainter(),
                child: const SizedBox.expand(),
              ),
            ),
  
            // 3. Konten Utama
            SafeArea(
              child: LipatKeyboard(
                jarak: 320,
                builder: (_, kendali) => Column(
                  children: [
                    // App Bar Kustom
                    GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onVerticalDragUpdate: kendali.geser,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: _cobaKeluar,
                              borderRadius: BorderRadius.circular(30),
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.22),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.45),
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
                                    'Bukti Selesai',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    widget.tiket.kodeUnik,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 42),
                          ],
                        ),
                      ),
                    ),
    
                    // Area Scrollable
                    Expanded(
                      child: RuangKeyboard(
                        tertutup: 40, // tinggi footer
                        child: SingleChildScrollView(
                          physics: kendali.fisika,
                          padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
                          child: Column(
                            children: [
                              Lipat(
                                lipat: kendali.lipat,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // 1. Kartu Info Ringkas Perangkat
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 14,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(22),
                                        boxShadow: [
                                          BoxShadow(
                                            color: warnaPeran(const Color(0xFF0A4DA2))
                                                .withValues(alpha: 0.10),
                                            blurRadius: 20,
                                            offset: const Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 48,
                                            height: 48,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  warnaPeran(const Color(0xFF0A66E8)),
                                                  warnaPeran(const Color(0xFF38BDF8)),
                                                ],
                                              ),
                                              borderRadius: BorderRadius.circular(14),
                                            ),
                                            child: const Icon(
                                              Icons.smartphone_rounded,
                                              color: Colors.white,
                                              size: 26,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  widget.tiket.modelHp,
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w800,
                                                    color: warnaPeran(const Color(0xFF0A2540)),
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  'Pemilik: ${widget.tiket.namaPelanggan}',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Color(0xFF64748B),
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFDCFCE7),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: const Text(
                                              'Kondisi Selesai',
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF15803D),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
      
                                    const SizedBox(height: 16),
      
                                    // 2. Kartu Foto Bukti Real-Time
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(24),
                                        border: _errFoto
                                            ? Border.all(
                                                color: const Color(0xFFDC2626),
                                                width: 1.5,
                                              )
                                            : null,
                                        boxShadow: [
                                          BoxShadow(
                                            color: warnaPeran(const Color(0xFF0A4DA2))
                                                .withValues(alpha: 0.08),
                                            blurRadius: 20,
                                            offset: const Offset(0, 8),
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
                                                color: warnaPeran(const Color(0xFF0A66E8)),
                                                size: 20,
                                              ),
                                              SizedBox(width: 8),
                                              Text(
                                                'Foto Bukti Selesai (Real-Time) *',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w800,
                                                  color: warnaPeran(const Color(0xFF0A2540)),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          if (_fotoSelesaiBytes == null)
                                            InkWell(
                                              onTap: _ambilFotoSelesai,
                                              borderRadius: BorderRadius.circular(18),
                                              child: Container(
                                                width: double.infinity,
                                                padding: const EdgeInsets.symmetric(
                                                  vertical: 26,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: _errFoto
                                                      ? const Color(0xFFFEF2F2)
                                                      : warnaPeran(const Color(0xFFF0F7FF)),
                                                  borderRadius: BorderRadius.circular(18),
                                                  border: Border.all(
                                                    color: _errFoto
                                                        ? const Color(0xFFDC2626)
                                                        : warnaPeran(const Color(0xFF93C5FD)),
                                                    width: 1.5,
                                                  ),
                                                ),
                                                child: Column(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets.all(14),
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        gradient: LinearGradient(
                                                          colors: [
                                                            warnaPeran(const Color(0xFF005BEA)),
                                                            warnaPeran(const Color(0xFF00A8FF)),
                                                          ],
                                                        ),
                                                      ),
                                                      child: const Icon(
                                                        Icons.add_a_photo_rounded,
                                                        color: Colors.white,
                                                        size: 28,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 10),
                                                    Text(
                                                      'Ketuk untuk Buka Kamera',
                                                      style: TextStyle(
                                                        fontSize: 13.5,
                                                        fontWeight: FontWeight.w800,
                                                        color: warnaPeran(const Color(0xFF0A4DA2)),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 3),
                                                    const Text(
                                                      'Ambil foto perangkat setelah selesai diperbaiki',
                                                      style: TextStyle(
                                                        fontSize: 11.5,
                                                        color: Color(0xFF64748B),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            )
                                          else
                                            Column(
                                              children: [
                                                FotoBisaZoom(foto: MemoryImage(_fotoSelesaiBytes!)),
                                                const SizedBox(height: 10),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: OutlinedButton.icon(
                                                        onPressed: _ambilFotoSelesai,
                                                        style: OutlinedButton.styleFrom(
                                                          foregroundColor: const Color(
                                                            0xFF0A66E8,
                                                          ),
                                                          side: BorderSide(
                                                            color: warnaPeran(const Color(0xFF0A66E8)),
                                                          ),
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(12),
                                                          ),
                                                        ),
                                                        icon: const Icon(
                                                          Icons.refresh_rounded,
                                                          size: 18,
                                                        ),
                                                        label: const Text('Ambil Ulang'),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: OutlinedButton.icon(
                                                        onPressed: () => setState(
                                                        () => _fotoSelesaiBytes = null,
                                                      ),
                                                        style: OutlinedButton.styleFrom(
                                                          foregroundColor: const Color(
                                                            0xFFDC2626,
                                                          ),
                                                          side: const BorderSide(
                                                            color: Color(0xFFDC2626),
                                                          ),
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(12),
                                                          ),
                                                        ),
                                                        icon: const Icon(
                                                          Icons.delete_outline_rounded,
                                                          size: 18,
                                                        ),
                                                        label: const Text('Hapus'),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                        ],
                                      ),
                                    ),
      
                                    const SizedBox(height: 16),
                                  ],
                                ),
                              ),
                              // 3. Kartu Catatan Akhir Teknisi (TERPISAH)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: warnaPeran(const Color(0xFF0A4DA2))
                                          .withValues(alpha: 0.08),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.note_alt_rounded,
                                          color: warnaPeran(const Color(0xFF0A66E8)),
                                          size: 20,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Catatan Akhir Teknisi *',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: warnaPeran(const Color(0xFF0A2540)),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    TextField(
                                      controller: _catatanCtrl,
                                      maxLines: 3,
                                      onChanged: (_) {
                                        if (_errCatatan) {
                                          setState(() => _errCatatan = false);
                                        }
                                      },
                                      decoration: InputDecoration(
                                        hintText: 'Contoh: Baterai baru sudah terpasang, suhu normal & sudah dites pengisian.',
                                        hintStyle: const TextStyle(
                                          fontSize: 12.5,
                                          color: Color(0xFF94A3B8),
                                        ),
                                        filled: true,
                                        fillColor: _errCatatan
                                            ? const Color(0xFFFEF2F2)
                                            : warnaPeran(const Color(0xFFF8FAFC)),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(16),
                                          borderSide: BorderSide(
                                            color: _errCatatan
                                                ? const Color(0xFFDC2626)
                                                : const Color(0xFFCBD5E1),
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(16),
                                          borderSide: BorderSide(
                                            color: _errCatatan
                                                ? const Color(0xFFDC2626)
                                                : const Color(0xFFCBD5E1),
                                            width: _errCatatan ? 1.6 : 1,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(16),
                                          borderSide: BorderSide(
                                            color: _errCatatan
                                                ? const Color(0xFFDC2626)
                                                : warnaPeran(const Color(0xFF0A66E8)),
                                            width: 1.8,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
      
                              const SizedBox(height: 16),
      
                              // 4. Checklist Quality Control (TERPISAH - 4 TOMBOL GRID 2x2)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 4,
                                      bottom: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.fact_check_rounded,
                                          color: warnaPeran(const Color(0xFF0A66E8)),
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Checklist Quality Control (Opsional)',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: warnaPeran(const Color(0xFF0A2540)),
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _qcTerpilih.isEmpty
                                                ? warnaPeran(const Color(0xFFE2E8F0))
                                                : const Color(0xFFDCFCE7),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            '${_qcTerpilih.length}/4 OK',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: _qcTerpilih.isEmpty
                                                  ? const Color(0xFF475569)
                                                  : const Color(0xFF15803D),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  GridView.count(
                                    crossAxisCount: 2,
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: 1.55,
                                    children: _opsiQc.map((item) {
                                      final dipilih = _qcTerpilih.contains(item);
                                      final IconData qcIcon = item.contains('Layar')
                                          ? Icons.touch_app_rounded
                                          : item.contains('Baterai')
                                          ? Icons.battery_charging_full_rounded
                                          : item.contains('Kamera')
                                          ? Icons.camera_alt_rounded
                                          : Icons.wifi_rounded;
      
                                      return InkWell(
                                        onTap: () {
                                          setState(() {
                                            if (dipilih) {
                                              _qcTerpilih.remove(item);
                                            } else {
                                              _qcTerpilih.add(item);
                                            }
                                          });
                                        },
                                        borderRadius: BorderRadius.circular(20),
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 180),
                                          padding: const EdgeInsets.all(14),
                                          decoration: BoxDecoration(
                                            gradient: dipilih
                                                ? const LinearGradient(
                                                    begin: Alignment.topLeft,
                                                    end: Alignment.bottomRight,
                                                    colors: [
                                                      Color(0xFF059669),
                                                      Color(0xFF10B981),
                                                    ],
                                                  )
                                                : null,
                                            color: dipilih ? null : Colors.white,
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(
                                              color: dipilih
                                                  ? const Color(0xFF059669)
                                                  : warnaPeran(const Color(0xFFDBEAFE)),
                                              width: 1.4,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: dipilih
                                                    ? const Color(0xFF059669)
                                                          .withValues(alpha: 0.25)
                                                    : warnaPeran(const Color(0xFF0A4DA2))
                                                          .withValues(alpha: 0.07),
                                                blurRadius: 14,
                                                offset: const Offset(0, 5),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets.all(7),
                                                    decoration: BoxDecoration(
                                                      color: dipilih
                                                          ? Colors.white.withValues(
                                                              alpha: 0.22,
                                                            )
                                                          : warnaPeran(const Color(0xFFEFF6FF)),
                                                      borderRadius:
                                                          BorderRadius.circular(12),
                                                    ),
                                                    child: Icon(
                                                      qcIcon,
                                                      size: 18,
                                                      color: dipilih
                                                          ? Colors.white
                                                          : warnaPeran(const Color(0xFF0A66E8)),
                                                    ),
                                                  ),
                                                  Icon(
                                                    dipilih
                                                        ? Icons.check_circle_rounded
                                                        : Icons.circle_outlined,
                                                    size: 20,
                                                    color: dipilih
                                                        ? Colors.white
                                                        : const Color(0xFFCBD5E1),
                                                  ),
                                                ],
                                              ),
                                              Text(
                                                item,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w800,
                                                  height: 1.25,
                                                  color: dipilih
                                                      ? Colors.white
                                                      : warnaPeran(const Color(0xFF0A2540)),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
      
                              const SizedBox(height: 10),
      
                              // 4. Tombol Simpan & Lanjut Pembayaran (Gradien Pil)
                              Container(
                                width: double.infinity,
                                height: 54,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [warnaPeran(const Color(0xFF005BEA)), warnaPeran(const Color(0xFF00A8FF))],
                                  ),
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [
                                    BoxShadow(
                                      color: warnaPeran(const Color(0xFF0072FF))
                                          .withValues(alpha: 0.35),
                                      blurRadius: 14,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(30),
                                    onTap: _isSubmitting
                                        ? null
                                        : _simpanDanLanjutPembayaran,
                                    child: Center(
                                      child: _isSubmitting
                                          ? const SizedBox(
                                              width: 24,
                                              height: 24,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2.5,
                                              ),
                                            )
                                          : const Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.payments_rounded,
                                                  color: Colors.white,
                                                  size: 21,
                                                ),
                                                SizedBox(width: 10),
                                                Text(
                                                  'Bukti Selesai & Bayar',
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
      
                              const SizedBox(height: 10),
      
                              // Tombol Batal
                              SizedBox(
                                width: double.infinity,
                                height: 54,
                                child: OutlinedButton(
                                  onPressed: _cobaKeluar,
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.white.withValues(
                                      alpha: 0.92,
                                    ),
                                    foregroundColor: const Color(0xFF475569),
                                    side: const BorderSide(
                                      color: Color(0xFFCBD5E1),
                                      width: 1.5,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  child: const Text(
                                    'Batal',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
    
                    // Footer iFixTracker menempel di paling bawah
                    Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: warnaPeran(const Color(0xFF0A66E8)),
                            ),
                            child: const Icon(
                              Icons.settings_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'iFixTracker',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: warnaPeran(const Color(0xFF0A2540)),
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
    );
  }
}
