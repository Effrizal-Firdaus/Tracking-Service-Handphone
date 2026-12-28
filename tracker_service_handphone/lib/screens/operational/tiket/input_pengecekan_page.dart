part of '../dashboard/unified_dashboard.dart';

class InputPengecekanPage extends StatefulWidget {
  final ServiceTicketModel tiket;
  final FirestoreService firestoreService;

  const InputPengecekanPage({
    super.key,
    required this.tiket,
    required this.firestoreService,
  });

  @override
  State<InputPengecekanPage> createState() => _InputPengecekanPageState();
}

class _InputPengecekanPageState extends State<InputPengecekanPage> {
  final _kerusakanCtrl = TextEditingController();
  final _komponenCtrl = TextEditingController();
  final _biayaCtrl = TextEditingController();
  final _estimasiCtrl = TextEditingController();

  Uint8List? _fotoBuktiBytes;
  bool _isSubmitting = false;

  bool _errFoto = false;
  bool _errKerusakan = false;
  bool _errKomponen = false;
  bool _errBiaya = false;
  bool _errEstimasi = false;
  Timer? _errorTimer;

  @override
  void dispose() {
    _kerusakanCtrl.dispose();
    _komponenCtrl.dispose();
    _biayaCtrl.dispose();
    _estimasiCtrl.dispose();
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

  Future<void> _ambilFotoRealTime() async {
    final Uint8List? hasilFoto = await ambilFotoKamera(context);
    if (hasilFoto != null && mounted) {
      setState(() {
        _fotoBuktiBytes = hasilFoto;
        _errFoto = false;
      });
    }
  }

  Future<void> _kirimHasilPengecekan() async {
    setState(() {
      _errFoto = _fotoBuktiBytes == null;
      _errKerusakan = _kerusakanCtrl.text.trim().isEmpty;
      _errKomponen = _komponenCtrl.text.trim().isEmpty;
      _errBiaya = _biayaCtrl.text.trim().isEmpty;
      _errEstimasi = _estimasiCtrl.text.trim().isEmpty;
    });

    if (_errFoto || _errKerusakan || _errKomponen || _errBiaya || _errEstimasi) {
      _errorTimer?.cancel();
      _errorTimer = Timer(const Duration(seconds: 3), () {
        if (!mounted) return;
        setState(() {
          _errFoto = false;
          _errKerusakan = false;
          _errKomponen = false;
          _errBiaya = false;
          _errEstimasi = false;
        });
      });

      _showTopToast(
        title: 'Data Belum Lengkap',
        message: 'Harap lengkapi kolom yang ditandai warna merah.',
        icon: Icons.warning_amber_rounded,
        accentColor: const Color(0xFFDC2626),
        bgTint: const Color(0xFFFEF2F2),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final int biaya =
          int.tryParse(_biayaCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      final int estimasi = int.tryParse(_estimasiCtrl.text.trim()) ?? 1;
      final List<String> komponenList = _komponenCtrl.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final String? fotoBase64 = _fotoBuktiBytes != null
          ? base64Encode(_fotoBuktiBytes!)
          : null;

      await denganProses(
        context,
        () => widget.firestoreService.simpanHasilPengecekan(
          kodeUnik: widget.tiket.kodeUnik,
          detailKerusakan: _kerusakanCtrl.text.trim(),
          komponenDiganti: komponenList,
          rincianBiaya: biaya,
          estimasiHari: estimasi,
          fotoBuktiPengecekan: fotoBase64,
        ),
        pesan: 'Menyimpan...',
      );

      if (!mounted) return;
      _showTopToast(
        title: 'Berhasil Dikirim',
        message: 'Hasil pengecekan berhasil dikirim ke pelanggan.',
        icon: Icons.check_circle_rounded,
        accentColor: const Color(0xFF059669),
        bgTint: const Color(0xFFECFDF5),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      _showTopToast(
        title: 'Gagal Menyimpan Data',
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
      _fotoBuktiBytes != null ||
      _kerusakanCtrl.text.trim().isNotEmpty ||
      _komponenCtrl.text.trim().isNotEmpty ||
      _biayaCtrl.text.trim().isNotEmpty ||
      _estimasiCtrl.text.trim().isNotEmpty;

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
            // Motif Gelombang Atas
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
                  Icons.build_circle_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
  
            // Motif Gelombang Bawah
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
                                    'Hasil Pengecekan',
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
    
                    // Area Form Scrollable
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
                                              color: warnaPeran(const Color(0xFFE3F2FD)),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              'Dalam Pengecekan',
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700,
                                                color: warnaPeran(const Color(0xFF0A66E8)),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
      
                                    const SizedBox(height: 16),
      
                                    // 2. KARTU FOTO BUKTI REAL-TIME (KAMERA)
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(16),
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
                                                Icons.camera_alt_rounded,
                                                color: warnaPeran(const Color(0xFF0A66E8)),
                                                size: 20,
                                              ),
                                              SizedBox(width: 8),
                                              Text(
                                                'Foto Bukti Pengecekan (Real-Time)',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w800,
                                                  color: warnaPeran(const Color(0xFF0A2540)),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          if (_fotoBuktiBytes == null)
                                            InkWell(
                                              onTap: _ambilFotoRealTime,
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
                                                    width: _errFoto ? 1.6 : 1.5,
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
                                                      'Ambil foto kondisi perangkat sebagai bukti valid',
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
                                                FotoBisaZoom(foto: MemoryImage(_fotoBuktiBytes!)),
                                                const SizedBox(height: 10),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: OutlinedButton.icon(
                                                        onPressed: _ambilFotoRealTime,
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
                                                        () => _fotoBuktiBytes = null,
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
                              // 3. KARTU FORM DETAIL PENGECEKAN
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
                                  children: [
                                    _modernTextField(
                                      controller: _kerusakanCtrl,
                                      label: 'Detail Kerusakan',
                                      hint: 'Contoh: LCD pecah & touchscreen error',
                                      icon: Icons.report_problem_rounded,
                                      maxLines: 2,
                                      isError: _errKerusakan,
                                      onChanged: (_) {
                                        if (_errKerusakan) {
                                          setState(() => _errKerusakan = false);
                                        }
                                      },
                                    ),
                                    const SizedBox(height: 14),
                                    _modernTextField(
                                      controller: _komponenCtrl,
                                      label: 'Komponen Diganti',
                                      hint: 'Pisahkan dengan koma (mis: LCD, Lem)',
                                      icon: Icons.memory_rounded,
                                      isError: _errKomponen,
                                      onChanged: (_) {
                                        if (_errKomponen) {
                                          setState(() => _errKomponen = false);
                                        }
                                      },
                                    ),
                                    const SizedBox(height: 14),
                                    _modernTextField(
                                      controller: _biayaCtrl,
                                      label: 'Total Biaya (Rp)',
                                      hint: 'Contoh: 350.000',
                                      icon: Icons.payments_rounded,
                                      keyboardType: TextInputType.number,
                                      isError: _errBiaya,
                                      onChanged: (_) {
                                        if (_errBiaya) {
                                          setState(() => _errBiaya = false);
                                        }
                                      },
                                    ),
                                    const SizedBox(height: 14),
                                    _modernTextField(
                                      controller: _estimasiCtrl,
                                      label: 'Estimasi Hari Pengerjaan',
                                      hint: 'Contoh: 2',
                                      icon: Icons.calendar_today_rounded,
                                      keyboardType: TextInputType.number,
                                      isError: _errEstimasi,
                                      onChanged: (_) {
                                        if (_errEstimasi) {
                                          setState(() => _errEstimasi = false);
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
      
                              const SizedBox(height: 20),
      
                              // Tombol Kirim ke Pelanggan (Gradien Pil Modern)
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
                                        : _kirimHasilPengecekan,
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
                                                  Icons.send_rounded,
                                                  color: Colors.white,
                                                  size: 20,
                                                ),
                                                SizedBox(width: 10),
                                                Text(
                                                  'Kirim ke Pelanggan',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 16,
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
      
                              // Tombol Batal (Seukuran dengan Kirim ke Pelanggan)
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

  Widget _modernTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool isError = false,
    ValueChanged<String>? onChanged,
  }) {
    final bool isMultiLine = maxLines > 1;
    final Color borderColor = isError
        ? const Color(0xFFDC2626)
        : const Color(0xFFCBD5E1);
    final Color focusColor = isError
        ? const Color(0xFFDC2626)
        : warnaPeran(const Color(0xFF0A66E8));

    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters:
          controller == _biayaCtrl ? [FormatRibuan()] : null,
      textInputAction: isMultiLine
          ? TextInputAction.newline
          : controller == _estimasiCtrl
              ? TextInputAction.done
              : TextInputAction.next,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        alignLabelWithHint: isMultiLine,
        labelStyle: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: isError ? const Color(0xFFDC2626) : const Color(0xFF475569),
        ),
        floatingLabelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: focusColor,
        ),
        hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
        prefixIcon: Padding(
          padding: EdgeInsets.only(
            left: 10,
            right: 8,
            top: isMultiLine ? 12 : 0,
            bottom: isMultiLine ? 22 : 0,
          ),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isError
                  ? const Color(0xFFFEE2E2)
                  : warnaPeran(const Color(0xFFEAF3FF)),
            ),
            child: Icon(
              icon,
              color: isError
                  ? const Color(0xFFDC2626)
                  : warnaPeran(const Color(0xFF0A66E8)),
              size: 19,
            ),
          ),
        ),
        filled: true,
        fillColor: warnaPeran(const Color(0xFFF8FAFC)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderColor, width: isError ? 1.6 : 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderColor, width: isError ? 1.6 : 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: focusColor, width: 1.8),
        ),
      ),
    );
  }
}
