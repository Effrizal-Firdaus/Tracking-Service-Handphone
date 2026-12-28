import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:tracker_service_handphone/core/constants/app_constants.dart';
import 'package:tracker_service_handphone/core/services/firestore_service.dart';
import 'package:tracker_service_handphone/widgets/top_toast.dart';
import 'package:tracker_service_handphone/widgets/cek_koneksi.dart';
import 'package:tracker_service_handphone/widgets/animasi_halus.dart';
import 'package:tracker_service_handphone/widgets/transisi_halus.dart';
import 'package:tracker_service_handphone/widgets/ruang_keyboard.dart';
import 'package:tracker_service_handphone/widgets/lipat_keyboard.dart';
import 'package:tracker_service_handphone/widgets/tombol_salin.dart';
import 'package:tracker_service_handphone/widgets/foto.dart';
import 'package:tracker_service_handphone/widgets/proses.dart';

part 'cek_service_widgets.dart';
part 'tracking_detail_screen.dart';
part 'tracking_tahapan.dart';
part 'tracking_kartu_info.dart';
part 'panduan_screen.dart';
part 'hasil_pengecekan_page.dart';
part 'bukti_selesai_page.dart';
part 'pembayaran_page.dart';
part 'review_hasil_servis_page.dart';

class CekServiceTab extends StatefulWidget {
  const CekServiceTab({super.key});

  @override
  State<CekServiceTab> createState() => _CekServiceTabState();
}

class _CekServiceTabState extends State<CekServiceTab> {
  final _kodeController = TextEditingController();
  bool _isSearching = false;
  bool _hasSearched = false;
  bool _showEmptyError = false;
  Timer? _errorTimer;
  Timer? _notFoundTimer;
  String? _errorMessage;
  OverlayEntry? _topNotificationEntry;

  @override
  void dispose() {
    _errorTimer?.cancel();
    _topNotificationEntry?.remove();
    _kodeController.dispose();
    super.dispose();
  }

  void _triggerEmptyError() {
    _errorTimer?.cancel();
    setState(() => _showEmptyError = true);

    _showModernNotification(
      title: 'Kode Unik Wajib Diisi',
      message:
          'Masukkan Kode Unik servis Anda (contoh: SRV-8821) terlebih dahulu.',
      icon: Icons.error_outline_rounded,
      accentColor: const Color(0xFFDC2626),
      bgTint: const Color(0xFFFEF2F2),
    );

    _errorTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _showEmptyError = false);
      }
    });
  }

  Future<void> _cariTiketServis() async {
    final kode = _kodeController.text.trim().toUpperCase();
    if (kode.isEmpty) {
      _triggerEmptyError();
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSearching = true;
      _hasSearched = true;
      _showEmptyError = false;
      _errorMessage = null;
    });

    try {
      if (!await adaKoneksi(context)) {
        // BARU
        if (mounted) {
          setState(() {
            _isSearching = false;
            _hasSearched = false;
          });
        }
        return;
      }
      String? foundDocId;
      String? foundCollection;
      Map<String, dynamic>? foundData;

      final collectionsToCheck = ['service_tickets', 'tickets', 'services'];
      for (final col in collectionsToCheck) {
        final query = await FirebaseFirestore.instance
            .collection(col)
            .where('kodeUnik', isEqualTo: kode)
            .limit(1)
            .get()
            .timeout(const Duration(seconds: 6));

        if (query.docs.isNotEmpty) {
          foundDocId = query.docs.first.id;
          foundCollection = col;
          foundData = query.docs.first.data();
          break;
        }
      }

      if (!mounted) return;

      if (foundDocId != null && foundCollection != null && foundData != null) {
        _notFoundTimer?.cancel();
        await Navigator.push(
          context,
          RuteHalus(
            builder: (_) => TrackingDetailScreen(
              docId: foundDocId!,
              collectionName: foundCollection!,
              initialData: foundData!,
            ),
          ),
        );
      } else {
        setState(() {
          _errorMessage =
              'Kode Unik "$kode" tidak ditemukan. Pastikan huruf dan angka sudah sesuai.';
        });
        _notFoundTimer?.cancel();
        _notFoundTimer = Timer(const Duration(seconds: 5), () {
          if (mounted) {
            setState(() {
              _errorMessage = null;
              _hasSearched = false;
            });
          }
        });
      }
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Koneksi ke server terlalu lama. Periksa jaringan internet Anda dan coba lagi.';
      });
      _notFoundTimer?.cancel();
      _notFoundTimer = Timer(const Duration(seconds: 5), () {
        if (mounted) {
          setState(() {
            _errorMessage = null;
            _hasSearched = false;
          });
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Terjadi kesalahan saat memuat data: $e';
      });
      _notFoundTimer?.cancel();
      _notFoundTimer = Timer(const Duration(seconds: 5), () {
        if (mounted) {
          setState(() {
            _errorMessage = null;
            _hasSearched = false;
          });
        }
      });
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  void _showModernNotification({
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
            child: CustomPaint(painter: _CekTopWavePainter()),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 185,
            child: CustomPaint(painter: _CekBottomWavePainter()),
          ),
          SafeArea(
            bottom: false,
            child: LipatKeyboard(
              jarak: 195,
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
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 120),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Lipat(
                              lipat: kendali.lipat,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildCekServiceHeroBanner(),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                            _buildSectionTitle('Lacak Progres Perbaikan'),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: _showEmptyError
                                      ? const Color(0xFFDC2626)
                                      : const Color(0xFFBFDBFE),
                                  width: _showEmptyError ? 1.6 : 1.3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _showEmptyError
                                        ? const Color(0xFFDC2626)
                                              .withValues(alpha: 0.14)
                                        : const Color(0xFF0F295C)
                                              .withValues(alpha: 0.10),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Masukkan Kode Unik Servis',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0A192F),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _kodeController,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    onSubmitted: (_) => _cariTiketServis(),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.2,
                                      color: Color(0xFF0A192F),
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Contoh: SRV-8821',
                                      hintStyle: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        letterSpacing: 0,
                                        color: Color(0xFF94A3B8),
                                      ),
                                      prefixIcon: Icon(
                                        Icons.qr_code_rounded,
                                        color: _showEmptyError
                                            ? const Color(0xFFDC2626)
                                            : const Color(0xFF2563EB),
                                      ),
                                      suffixIcon: _kodeController.text.isNotEmpty
                                          ? IconButton(
                                              icon: const Icon(
                                                Icons.close_rounded,
                                                size: 18,
                                              ),
                                              onPressed: () {
                                                _kodeController.clear();
                                                setState(() {});
                                              },
                                            )
                                          : null,
                                      filled: true,
                                      fillColor: _showEmptyError
                                          ? const Color(0xFFFEF2F2)
                                          : const Color(0xFFF8FAFC),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: _showEmptyError
                                              ? const Color(0xFFDC2626)
                                              : const Color(0xFFCBD5E1),
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: _showEmptyError
                                              ? const Color(0xFFDC2626)
                                              : const Color(0xFFCBD5E1),
                                          width: _showEmptyError ? 1.6 : 1.0,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: _showEmptyError
                                              ? const Color(0xFFDC2626)
                                              : const Color(0xFF2563EB),
                                          width: 1.6,
                                        ),
                                      ),
                                    ),
                                    onChanged: (_) {
                                      if (_showEmptyError) {
                                        _errorTimer?.cancel();
                                        setState(() => _showEmptyError = false);
                                      } else {
                                        setState(() {});
                                      }
                                    },
                                  ),
                                  if (_showEmptyError) ...[
                                    const SizedBox(height: 6),
                                    const Row(
                                      children: [
                                        Icon(
                                          Icons.error_outline_rounded,
                                          size: 14,
                                          color: Color(0xFFDC2626),
                                        ),
                                        SizedBox(width: 5),
                                        Text(
                                          'Kode Unik wajib diisi terlebih dahulu.',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFFDC2626),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  const SizedBox(height: 14),
                                  _GlowingActionButton(
                                    label: 'Lacak Status Sekarang',
                                    loadingLabel: 'Mencari Status...',
                                    icon: Icons.search_rounded,
                                    isLoading: _isSearching,
                                    onPressed: _cariTiketServis,
                                    navyColor: const Color(0xFF0F295C),
                                    blueColor: const Color(0xFF1265D8),
                                    lightBlueColor: const Color(0xFF38BDF8),
                                    cyanColor: const Color(0xFF67E8F9),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            if (_hasSearched &&
                                !_isSearching &&
                                _errorMessage != null) ...[
                              _buildNotFoundCard(),
                              const SizedBox(height: 20),
                            ],
                            _buildInitialGuideCard(),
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

  Widget _buildInitialGuideCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFDBEAFE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xFF1D4ED8),
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Cara Mudah Melacak Servis',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0A192F),
                ),
              ),
            ],
          ),
        ),
        _buildStepButtonCard(
          step: '01',
          icon: Icons.mark_email_read_rounded,
          title: 'Cek Nota atau Email',
          desc: 'Temukan Kode Unik (misal SRV-8821) yang dikirim oleh admin.',
          gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
          bgColor: const Color(0xFFEFF6FF),
          borderColor: const Color(0xFFBFDBFE),
          halaman: (_) => const GuideDetailScreen(
            step: '01',
            title: 'Cek Nota atau\nEmail',
            heroSubtitle: 'Pastikan email Anda sudah terdaftar dan aktif.',
            heroIcon: Icons.mark_email_read_rounded,
            isLightHero: true,
            items: [
              GuideCardItem(
                icon: Icons.storefront_rounded,
                heading: 'Pelanggan Datang ke Konter',
                body: 'Kode Unik (SRV-XXXXXX) langsung ditampilkan di konter untuk difoto, dan salinannya tetap dikirim ke email Anda.',
                showArrow: false,
              ),
              GuideCardItem(
                icon: Icons.email_rounded,
                heading: 'Pelanggan Go Service',
                body: 'Setelah Admin mengonfirmasi pesanan, Kode Unik dikirim otomatis ke email. Cek Kotak Masuk & folder Spam.',
                showArrow: false,
              ),
              GuideCardItem(
                icon: Icons.verified_user_rounded,
                heading: 'Perbedaan GS- vs SRV-',
                body: 'GS-XXXXXX adalah Nomor Antrean Go Service yang juga bisa dimasukkan di Cek Service untuk memantau perbaikan handphone. Dan SRV-XXXXXX adalah Kode Unik yang dimasukkan di Cek Service untuk memantau perbaikan handphone.',
                showArrow: false,
              ),
            ],
            tipTitle: 'Jaga Kerahasiaan Kode!',
            tipBody: 'Simpan Kode Unik Anda dengan baik dan jangan dibagikan ke orang lain agar status serta riwayat servis tetap aman.',
          ),
        ),
        const SizedBox(height: 10),
        _buildStepButtonCard(
          step: '02',
          icon: Icons.qr_code_scanner_rounded,
          title: 'Masukkan & Lacak',
          desc: 'Ketik kode di kolom atas lalu tekan Lacak Status Sekarang.',
          gradientColors: const [Color(0xFF06B6D4), Color(0xFF0284C7)],
          bgColor: const Color(0xFFECFEFF),
          borderColor: const Color(0xFFA5F3FC),
          halaman: (_) => GuideDetailScreen(
            step: '02',
            title: 'Masukkan & Lacak',
            heroIcon: Icons.handyman_rounded,
            isLightHero: false,
            items: const [
              GuideCardItem(
                icon: Icons.create_new_folder_rounded,
                heading: 'Format Kode yang Benar',
                body: 'Ketik lengkap Kode Unik (contoh: SRV-8821) beserta tanda stripnya. Huruf besar/kecil otomatis disesuaikan.',
                showArrow: false,
              ),
              GuideCardItem(
                icon: Icons.mark_email_read_rounded,
                heading: 'Pantau Real-Time 24/7',
                body: 'Setelah kode ditemukan, Anda langsung diarahkan ke halaman Tracking Detail dengan 7 tahap pengerjaan.',
                showArrow: false,
              ),
            ],
            actionLabel: 'Isi Awalan SRV- Otomatis',
            onAction: () {
              _kodeController.text = 'SRV-';
              _kodeController.selection = TextSelection.fromPosition(
                TextPosition(offset: _kodeController.text.length),
              );
              setState(() => _showEmptyError = false);
            },
          ),
        ),
        const SizedBox(height: 10),
        _buildStepButtonCard(
          step: '03',
          icon: Icons.verified_rounded,
          title: 'Konfirmasi Biaya & Bayar',
          desc: 'Setujui estimasi biaya & konfirmasi pembayaran langsung di sini.',
          gradientColors: const [Color(0xFF10B981), Color(0xFF059669)],
          bgColor: const Color(0xFFECFDF5),
          borderColor: const Color(0xFFA7F3D0),
          halaman: (_) => const GuideDetailScreen(
            step: '03',
            title: 'Konfirmasi Biaya\n& Bayar',
            heroIcon: Icons.receipt_long_rounded,
            isLightHero: false,
            items: [
              GuideCardItem(
                icon: Icons.account_balance_wallet_rounded,
                heading: 'Tahap 1: Konfirmasi Biaya',
                body: 'Cek kembali informasi biaya yang tertera pada layar, termasuk rincian layanan dan total yang harus dibayarkan.',
                showArrow: false,
              ),
              GuideCardItem(
                icon: Icons.payments_rounded,
                heading: 'Tahap 2: Lakukan Pembayaran',
                body: 'Lakukan pembayaran sesuai metode yang tersedia, seperti transfer bank, e-wallet, atau bayar langsung di konter.',
                showArrow: false,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepButtonCard({
    required String step,
    required IconData icon,
    required String title,
    required String desc,
    required List<Color> gradientColors,
    required Color bgColor,
    required Color borderColor,
    required WidgetBuilder halaman,
  }) {
    return MunculBerurutan(
      urutan: int.parse(step) - 1,
      child: KartuMekar(
        halaman: halaman,
        kartu: (buka) => EfekTekan(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: 1.3),
              boxShadow: [
                BoxShadow(
                  color: gradientColors.last.withValues(alpha: 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: buka,
                borderRadius: BorderRadius.circular(20),
                splashColor: gradientColors.first.withValues(alpha: 0.14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  child: Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: gradientColors,
                              ),
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: [
                                BoxShadow(
                                  color: gradientColors.last.withValues(
                                    alpha: 0.30,
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(icon, color: Colors.white, size: 24),
                          ),
                          Positioned(
                            right: -5,
                            top: -5,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5.5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: borderColor,
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: Text(
                                step,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                  color: gradientColors.last,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0A192F),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              desc,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF64748B),
                                height: 1.32,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: bgColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.chevron_right_rounded,
                          color: gradientColors.last,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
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
                    colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0284C7).withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.5),
                  child: Image.asset(
                    'assets/images/qr_phone_3d.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.qr_code_scanner_rounded,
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
                      'Cek Service',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0A192F),
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      'Pantau Progres Perbaikan Real-Time',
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

  Widget _buildCekServiceHeroBanner() {
    return Container(
      width: double.infinity,
      height: 175,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF062C5B), Color(0xFF0B5AA8), Color(0xFF0284C7)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0284C7).withValues(alpha: 0.30),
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
              child: CustomPaint(painter: _CekBannerDecorPainter()),
            ),
            Positioned(
              right: -12,
              bottom: -20,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF38BDF8).withValues(alpha: 0.55),
                      const Color(0xFF0284C7).withValues(alpha: 0.0),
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
                        color: const Color(0xFF7DD3FC).withValues(alpha: 0.6),
                        width: 1,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.qr_code_scanner_rounded,
                          color: Color(0xFF7DD3FC),
                          size: 13,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'LACAK REAL-TIME 24/7',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Pantau Progres\nServis Secara Akurat',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Masukkan Kode Unik untuk melihat tahap & rincian biaya.',
                    style: TextStyle(
                      color: Color(0xFFE0F2FE),
                      fontSize: 11.5,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 8,
              bottom: 8,
              child: Image.asset(
                'assets/images/qr_phone_3d.png',
                height: 148,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.qr_code_2_rounded,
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
              colors: [Color(0xFF2563EB), Color(0xFF1E3A8A)],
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

  Widget _buildNotFoundCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFFECACA), width: 1.4),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFFFEF2F2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: Color(0xFFDC2626),
              size: 32,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Data Servis Tidak Ditemukan',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0A192F),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _errorMessage ?? 'Periksa kembali Kode Unik Anda.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF64748B),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
