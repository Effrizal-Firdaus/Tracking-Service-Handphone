import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:tracker_service_handphone/widgets/top_toast.dart';
import 'package:tracker_service_handphone/widgets/cek_koneksi.dart';
import 'package:tracker_service_handphone/widgets/ruang_keyboard.dart';
import 'package:tracker_service_handphone/widgets/lipat_keyboard.dart';
import 'package:tracker_service_handphone/widgets/tombol_salin.dart';
import 'package:tracker_service_handphone/widgets/proses.dart';

part 'go_service_widgets.dart';

class GoServiceTab extends StatefulWidget {
  const GoServiceTab({super.key});

  @override
  State<GoServiceTab> createState() => _GoServiceTabState();
}

class _GoServiceTabState extends State<GoServiceTab> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _waController = TextEditingController();
  final _alamatController = TextEditingController();
  final _merkHpController = TextEditingController();
  final _keluhanController = TextEditingController();

  bool _isSubmitting = false;
  Timer? _validationTimer;

  OverlayEntry? _topNotificationEntry;

  void _showModernNotification({
  required String title,
  required String message,
  required IconData icon,
  required Color accentColor,
  required Color bgTint,
}) {
  TopToast.show(context, title: title, message: message,
      icon: icon, accentColor: accentColor, bgTint: bgTint);
}

  static const List<String> _namaBulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  void dispose() {
    _validationTimer?.cancel();
    _topNotificationEntry?.remove();
    _namaController.dispose();
    _emailController.dispose();
    _waController.dispose();
    _alamatController.dispose();
    _merkHpController.dispose();
    _keluhanController.dispose();
    super.dispose();
  }

  void _tampilkanErrorMerah3Detik() {
    _validationTimer?.cancel();

    _showModernNotification(
      title: 'Formulir Belum Lengkap',
      message: 'Mohon lengkapi semua kolom yang bertanda merah.',
      icon: Icons.error_outline_rounded,
      accentColor: const Color(0xFFDC2626),
      bgTint: const Color(0xFFFEF2F2),
    );

    // Setelah 3 detik, otomatis hilangkan border & pesan error merah
    _validationTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      _formKey.currentState?.validate();
      final nama = _namaController.text;
      final email = _emailController.text;
      final wa = _waController.text;
      final alamat = _alamatController.text;
      final merk = _merkHpController.text;
      final keluhan = _keluhanController.text;

      _formKey.currentState?.reset();

      _namaController.text = nama;
      _emailController.text = email;
      _waController.text = wa;
      _alamatController.text = alamat;
      _merkHpController.text = merk;
      _keluhanController.text = keluhan;
      setState(() {});
    });
  }

  Future<void> _kirimPesananGoService() async {
    if (!_formKey.currentState!.validate()) {
      _tampilkanErrorMerah3Detik();
      return;
    }

    _validationTimer?.cancel();
    setState(() => _isSubmitting = true);

    try {
      if (!await adaKoneksi(context)) return; // BARU
      final now = DateTime.now();
      final kodeBooking =
          'GS-${now.millisecondsSinceEpoch.toString().substring(7)}';
      final tanggalHariIni =
          '${now.day} ${_namaBulan[now.month - 1]} ${now.year}';
      final emailPelanggan = _emailController.text.trim();
      final namaPelanggan = _namaController.text.trim();
      final merkHp = _merkHpController.text.trim();

      // 1. Simpan pesanan Go Service ke Firestore (status awal: menunggu)
      final docRef =
          await denganProses(
            context,
            () => FirebaseFirestore.instance.collection('go_services').add({
          'kodeBooking': kodeBooking,
          'namaPelanggan': namaPelanggan,
          'email': emailPelanggan,
          'noWhatsapp': _waController.text.trim(),
          'alamat': _alamatController.text.trim(),
          'merkTipeHp': merkHp,
          'keluhan': _keluhanController.text.trim(),
          'jadwalKunjungan': '$tanggalHariIni (Hari Ini)',
          'status': 'menunggu',
          'statusLabel': 'Menunggu Konfirmasi',
          'alasanPenolakan': '',
          'createdAt': FieldValue.serverTimestamp(),
        }),
            pesan: 'Mengirim...',
          );

      // 2. Picu notifikasi ke Admin
      await denganProses(
        context,
        () => FirebaseFirestore.instance.collection('admin_notifications').add({
          'type': 'go_service_baru',
          'goServiceId': docRef.id,
          'kodeBooking': kodeBooking,
          'title': 'Panggilan Go Service Baru!',
          'message': '$namaPelanggan memesan servis untuk $merkHp.',
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        }),
        pesan: 'Mengirim...',
      );

      if (!mounted) return;
      _formKey.currentState!.reset();
      _namaController.clear();
      _emailController.clear();
      _waController.clear();
      _alamatController.clear();
      _merkHpController.clear();
      _keluhanController.clear();

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF059669),
                size: 28,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Pesanan Terkirim!',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0A192F),
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Permintaan Go Service untuk hari ini telah masuk ke Admin. Setelah dikonfirmasi, Kode Unik pelacakan akan dikirim ke email $emailPelanggan. (Silakan cek Kotak Masuk / folder Spam jika belum muncul).',
                style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Column(
                  children: [
                    const Text(
                      'NOMOR ANTREAN GO SERVICE',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1D4ED8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            kodeBooking,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0A192F),
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        TombolSalin(kodeBooking),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Bukan Kode Unik untuk Cek Service',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1545A8),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text(
                  'Mengerti',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _showModernNotification(
        title: 'Gagal Mengirim Pesanan',
        message: 'Terjadi kesalahan: $e',
        icon: Icons.error_outline_rounded,
        accentColor: const Color(0xFFDC2626),
        bgTint: const Color(0xFFFEF2F2),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, // latar & footer tetap diam
      backgroundColor: const Color(0xFFDCE8F8),
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 290,
            child: CustomPaint(painter: _GoTopWavePainter()),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 185,
            child: CustomPaint(painter: _GoBottomWavePainter()),
          ),
          SafeArea(
            bottom: false,
            child: LipatKeyboard(
              jarak: 300,
              induk: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
              builder: (_, kendali) => Column(
                children: [
                  GestureDetector(
                    onVerticalDragUpdate: kendali.geser,
                    child: _buildStickyHeader(),
                  ),
                  Expanded(
                    child: RuangKeyboard(
                      child: SingleChildScrollView(
                        physics: kendali.fisika,
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 130),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Lipat(
                              lipat: kendali.lipat,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildGoServiceHeroBanner(),
                                  const SizedBox(height: 18),
                                  _buildGoServiceSteps(),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                            _buildSectionTitle('Formulir Panggilan Teknisi'),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: const Color(0xFFBFDBFE),
                                  width: 1.3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF0F295C)
                                        .withValues(alpha: 0.10),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildInputLabel('Nama Lengkap'),
                                    const SizedBox(height: 6),
                                    _buildSingleLineField(
                                      controller: _namaController,
                                      hint: 'Contoh: Budi Santoso',
                                      icon: Icons.person_outline_rounded,
                                      validator: (v) =>
                                          (v == null || v.trim().isEmpty)
                                              ? 'Nama wajib diisi'
                                              : null,
                                    ),
                                    const SizedBox(height: 14),
                                    _buildInputLabel('Email Aktif'),
                                    const SizedBox(height: 6),
                                    _buildSingleLineField(
                                      controller: _emailController,
                                      hint: 'Contoh: budi@gmail.com',
                                      icon: Icons.email_outlined,
                                      keyboardType: TextInputType.emailAddress,
                                      validator: (v) {
                                        final val = v?.trim() ?? '';
                                        if (val.isEmpty) {
                                          return 'Email wajib diisi untuk menerima Kode Unik';
                                        }
                                        if (!val.contains('@') ||
                                            !val.contains('.')) {
                                          return 'Masukkan alamat email yang valid';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 14),
                                    _buildInputLabel('Nomor WhatsApp Aktif'),
                                    const SizedBox(height: 6),
                                    _buildSingleLineField(
                                      controller: _waController,
                                      hint: 'Contoh: 081234567890',
                                      icon: Icons.phone_android_rounded,
                                      keyboardType: TextInputType.phone,
                                      validator: (v) =>
                                          (v == null || v.trim().length < 9)
                                              ? 'Masukkan nomor WhatsApp yang valid'
                                              : null,
                                    ),
                                    const SizedBox(height: 14),
                                    _buildInputLabel('Merk & Tipe Handphone'),
                                    const SizedBox(height: 6),
                                    _buildSingleLineField(
                                      controller: _merkHpController,
                                      hint: 'Contoh: iPhone 13 / Samsung A54',
                                      icon: Icons.smartphone_rounded,
                                      validator: (v) =>
                                          (v == null || v.trim().isEmpty)
                                              ? 'Merk & tipe HP wajib diisi'
                                              : null,
                                    ),
                                    const SizedBox(height: 14),
                                    _buildInputLabel('Alamat Lengkap Lokasi Anda'),
                                    const SizedBox(height: 6),
                                    _buildTopAlignedMultiLineField(
                                      controller: _alamatController,
                                      hint:
                                          'Nama jalan, nomor rumah, patokan lokasi...',
                                      icon: Icons.location_on_outlined,
                                      maxLines: 3,
                                      validator: (v) =>
                                          (v == null || v.trim().isEmpty)
                                              ? 'Alamat kunjungan wajib diisi'
                                              : null,
                                    ),
                                    const SizedBox(height: 14),
                                    _buildInputLabel('Keluhan / Kerusakan HP'),
                                    const SizedBox(height: 6),
                                    _buildTopAlignedMultiLineField(
                                      controller: _keluhanController,
                                      hint:
                                          'Contoh: LCD retak, baterai cepat habis, mati total...',
                                      icon: Icons.build_circle_outlined,
                                      maxLines: 3,
                                      validator: (v) =>
                                          (v == null || v.trim().isEmpty)
                                              ? 'Jelaskan kerusakan HP Anda'
                                              : null,
                                    ),
                                    const SizedBox(height: 16),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFF6FF),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: const Color(0xFFBFDBFE),
                                        ),
                                      ),
                                      child: const Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            Icons.info_outline_rounded,
                                            color: Color(0xFF1D4ED8),
                                            size: 19,
                                          ),
                                          SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              'Panggilan Go Service berlaku khusus untuk hari ini. Setelah Admin menyetujui pesanan, Kode Unik pelacakan akan dikirimkan ke email Anda.',
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: Color(0xFF1E3A8A),
                                                fontWeight: FontWeight.w600,
                                                height: 1.35,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    _GoGlowingActionButton(
                                      label: 'Panggil Teknisi Sekarang',
                                      loadingLabel: 'Mengirim Pesanan...',
                                      icon: Icons.send_rounded,
                                      isLoading: _isSubmitting,
                                      onPressed: _kirimPesananGoService,
                                      navyColor: const Color(0xFF1A1464),
                                      blueColor: const Color(0xFF4F46E5),
                                      lightBlueColor: const Color(0xFF818CF8),
                                      accentColor: const Color(0xFFC4B5FD),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyHeader() {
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
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF4338CA), Color(0xFF1E3A8A)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1E3A8A).withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.5),
                  child: Image.asset(
                    'assets/images/tech_3d.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.home_repair_service_rounded,
                      color: Colors.white,
                      size: 23,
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
                      'Go Service',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0A192F),
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      'Panggil Teknisi Profesional ke Rumah',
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

  Widget _buildGoServiceHeroBanner() {
    return Container(
      width: double.infinity,
      height: 175,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A1464),
            Color(0xFF2E27A6),
            Color(0xFF4F46E5),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3730A3).withValues(alpha: 0.32),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _GoBannerDecorPainter()),
            ),
            Positioned(
              right: -10,
              bottom: -15,
              child: Container(
                width: 155,
                height: 155,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF818CF8).withValues(alpha: 0.55),
                      const Color(0xFF4F46E5).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 130, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFA5B4FC).withValues(alpha: 0.6),
                        width: 1,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.bolt_rounded,
                          color: Color(0xFFFDE047),
                          size: 13,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'SERVIS DI LOKASI ANDA',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Praktis Tanpa Keluar\nRumah & Bergaransi',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Isi data di bawah, teknisi kami meluncur ke alamat Anda.',
                    style: TextStyle(
                      color: Color(0xFFE0E7FF),
                      fontSize: 11,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 6,
              bottom: 0,
              child: Image.asset(
                'assets/images/tech_3d.png',
                height: 158,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.engineering_rounded,
                  size: 90,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoServiceSteps() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGlowingStepCircle(
            stepNumber: '1',
            icon: Icons.edit_document,
            title: 'Isi Form',
            subtitle: 'Data & keluhan',
            colors: const [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
            glowColor: const Color(0xFF3B82F6),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 22),
            child: Icon(
              Icons.double_arrow_rounded,
              color: Color(0xFF93C5FD),
              size: 20,
            ),
          ),
          _buildGlowingStepCircle(
            stepNumber: '2',
            icon: Icons.verified_user_rounded,
            title: 'Konfirmasi',
            subtitle: 'Admin & Email',
            colors: const [Color(0xFF8B5CF6), Color(0xFF5B21B6)],
            glowColor: const Color(0xFF8B5CF6),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 22),
            child: Icon(
              Icons.double_arrow_rounded,
              color: Color(0xFFC4B5FD),
              size: 20,
            ),
          ),
          _buildGlowingStepCircle(
            stepNumber: '3',
            icon: Icons.two_wheeler_rounded,
            title: 'Meluncur',
            subtitle: 'Teknisi ke lokasi',
            colors: const [Color(0xFF06B6D4), Color(0xFF0369A1)],
            glowColor: const Color(0xFF06B6D4),
          ),
        ],
      ),
    );
  }

  Widget _buildGlowingStepCircle({
    required String stepNumber,
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Color> colors,
    required Color glowColor,
  }) {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.88),
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: glowColor.withValues(alpha: 0.42),
                    blurRadius: 16,
                    spreadRadius: 1,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: glowColor.withValues(alpha: 0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  stepNumber,
                  style: TextStyle(
                    color: colors.last,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0A2540),
          ),
        ),
        const SizedBox(height: 1),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: Color(0xFF64748B),
          ),
        ),
      ],
    );
  }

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
              colors: [Color(0xFF4338CA), Color(0xFF1E3A8A)],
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

  Widget _buildInputLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: Color(0xFF1E293B),
      ),
    );
  }

  Widget _buildSingleLineField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
      validator: validator,
      style: const TextStyle(fontSize: 13.5, color: Color(0xFF0F172A)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
        prefixIcon: Icon(icon, color: const Color(0xFF2563EB), size: 20),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.6),
        ),
      ),
    );
  }

  Widget _buildTopAlignedMultiLineField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 3,
    String? Function(String?)? validator,
  }) {
    return FormField<String>(
      validator: (_) => validator?.call(controller.text),
      builder: (fieldState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: fieldState.hasError
                      ? Colors.red.shade700
                      : const Color(0xFFCBD5E1),
                  width: fieldState.hasError ? 1.4 : 1.0,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(icon, color: const Color(0xFF2563EB), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      maxLines: maxLines,
                      onChanged: (val) => fieldState.didChange(val),
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF0F172A),
                        height: 1.35,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                        hintText: hint,
                        hintStyle: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF94A3B8),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (fieldState.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 6),
                child: Text(
                  fieldState.errorText!,
                  style: TextStyle(fontSize: 11.5, color: Colors.red.shade700),
                ),
              ),
          ],
        );
      },
    );
  }
}
