import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:async';

import 'pengaturan_dashboard_page.dart';
import 'package:tracker_service_handphone/widgets/warna_peran.dart';
import 'package:tracker_service_handphone/widgets/animasi_halus.dart';
import 'package:tracker_service_handphone/widgets/transisi_halus.dart';
import 'package:tracker_service_handphone/widgets/top_toast.dart';
import 'package:tracker_service_handphone/widgets/cek_koneksi.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tracker_service_handphone/core/services/admin_settings_service.dart';
import 'package:tracker_service_handphone/core/services/auth_service.dart';
import 'package:tracker_service_handphone/core/services/email_service.dart';
import 'package:tracker_service_handphone/core/services/firestore_service.dart';
import 'package:tracker_service_handphone/models/go_service_model.dart';
import 'package:tracker_service_handphone/models/service_ticket_model.dart';
import 'package:tracker_service_handphone/models/user_model.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:tracker_service_handphone/widgets/ruang_keyboard.dart';
import 'package:tracker_service_handphone/widgets/lipat_keyboard.dart';
import 'package:tracker_service_handphone/widgets/foto.dart';
import 'package:tracker_service_handphone/widgets/konfirmasi.dart';
import 'package:tracker_service_handphone/widgets/format_rupiah.dart';
import 'package:tracker_service_handphone/widgets/tombol_salin.dart';
import 'package:tracker_service_handphone/widgets/proses.dart';

part 'tab_tiket.dart';
part 'tab_go_service.dart';
part 'tab_buat_kode.dart';
part 'menu_dashboard.dart';
part '../tiket/detail_tiket_page.dart';
part 'dashboard_widgets.dart';
part '../tiket/input_pengecekan_page.dart';
part '../tiket/kamera_page.dart';
part '../tiket/panel_tiket.dart';
part '../tiket/input_bukti_selesai_page.dart';
part '../riwayat/arsip_riwayat_page.dart';

class UnifiedDashboard extends StatefulWidget {
  final UserModel currentUser;

  const UnifiedDashboard({super.key, required this.currentUser});

  @override
  State<UnifiedDashboard> createState() => _UnifiedDashboardState();
}

// Panggil ini di onTap tombol "Lihat Semua →"
void _bukaSemuaTiketSheet(
  BuildContext context,
  List<ServiceTicketModel> allTickets,
  Widget Function(ServiceTicketModel) buildTiketCard,
) {
  String keyword = '';
  String filterStatus = 'Semua'; // Semua, Menunggu, Proses, Selesai

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (context, setModalState) {
        final filtered = allTickets.where((t) {
          final q = keyword.toLowerCase();
          final matchText =
              t.kodeUnik.toLowerCase().contains(q) ||
              t.namaPelanggan.toLowerCase().contains(q) ||
              t.modelHp.toLowerCase().contains(q);

          final bool isSelesai = t.statusStep >= 7;
          final bool isMenunggu = t.statusStep == 1;
          final bool isProses = !isSelesai && !isMenunggu;

          if (filterStatus == 'Menunggu') return matchText && isMenunggu;
          if (filterStatus == 'Proses') return matchText && isProses;
          if (filterStatus == 'Selesai') return matchText && isSelesai;
          return matchText;
        }).toList();

        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          builder: (_, scrollCtrl) => Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Semua Tiket Servis',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: warnaPeran(const Color(0xFF0A2540)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => setModalState(() => keyword = v),
                  decoration: InputDecoration(
                    hintText: 'Cari kode, nama, atau tipe HP...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: warnaPeran(const Color(0xFFF1F5F9)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['Semua', 'Menunggu', 'Proses', 'Selesai'].map((
                      label,
                    ) {
                      final active = filterStatus == label;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: active,
                          selectedColor: warnaPeran(const Color(0xFF1565C0)),
                          labelStyle: TextStyle(
                            color: active
                                ? Colors.white
                                : const Color(0xFF334155),
                            fontWeight: FontWeight.w700,
                          ),
                          onSelected: (_) =>
                              setModalState(() => filterStatus = label),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(
                          child: Text(
                            'Tidak ada tiket yang cocok.',
                            style: TextStyle(color: Color(0xFF64748B)),
                          ),
                        )
                      : ListView.builder(
                          controller: scrollCtrl,
                          itemCount: filtered.length,
                          itemBuilder: (_, i) => buildTiketCard(filtered[i]),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

bool _formHasError = false;
int _selectedStepFilter = 0; // 0 = Semua, 1..7 = sesuai tahap persis
String _searchKeyword = '';

const Map<int, String> _stepLabels = {
  1: 'Dalam Antrian',
  2: 'Dalam Pengecekan',
  3: 'Konfirmasi Perbaikan',
  4: 'Proses Diperbaiki',
  5: 'Kondisi Selesai',
  6: 'Pembayaran',
  7: 'Siap Diambil/Diantar',
};

String _labelForStep(int step) => _stepLabels[step] ?? 'Tahap $step';

class _UnifiedDashboardState extends State<UnifiedDashboard> {
  final _firestoreService = FirestoreService();
  final _authService = AuthService();
  final _settingsService = AdminSettingService();

  bool _notifGoServiceAktif = true;
  bool _notifPembayaranAktif = true;
  StreamSubscription<Map<String, dynamic>>? _prefSub;
  StreamSubscription<List<GoServiceModel>>? _goServiceNotifSub;
  StreamSubscription<List<ServiceTicketModel>>? _tiketNotifSub;
  final Set<String> _knownGoServiceIds = {};
  bool _isFirstLoadGoService = true;

  int _selectedTab = 0; // 0: Tiket Servis, 1: Go Service, 2: Buat Kode
  final Map<String, String> _lastStatusPembayaran = {};
  final Map<String, String> _lastMetodePengambilan = {};
  bool _isFirstLoadTiket = true;
  final Map<String, int> _lastStatusStep = {};

  @override
  void initState() {
    super.initState();

    // 1. Dengarkan perubahan switch ON/OFF dari Pengaturan secara real-time
    _prefSub = _settingsService.streamPreferensi().listen((pref) {
      if (!mounted) return;
      setState(() {
        _notifGoServiceAktif = pref['notifGoService'] ?? true;
        _notifPembayaranAktif = pref['notifPembayaran'] ?? true;
      });
    });

    // 2. Dengarkan pesanan Go Service baru masuk
    _goServiceNotifSub = _firestoreService.streamPesananGoService().listen((list) {
      if (_isFirstLoadGoService) {
        for (final g in list) {
          if (g.id != null) _knownGoServiceIds.add(g.id!);
        }
        _isFirstLoadGoService = false;
        return;
      }

      for (final g in list) {
        final docId = g.id;
        if (docId != null &&
            !_knownGoServiceIds.contains(docId) &&
            g.statusPesanan == 'menunggu') {
          _knownGoServiceIds.add(docId);
          // EFEK UTAMA: Hanya munculkan toast jika switch Go Service ON
          if (_notifGoServiceAktif && mounted) {
            _showTopToast(
              title: 'Pesanan Go Service Baru!',
              message: '${g.namaLengkap} (${g.modelHp}) baru saja memesan.',
              icon: Icons.delivery_dining_rounded,
              accentColor: warnaPeran(const Color(0xFF4F46E5)),
              bgTint: warnaPeran(const Color(0xFFEEF2FF)),
              durationSeconds: 4,
            );
          }
        }
      }
    });

    // 3. Dengarkan konfirmasi pembayaran baru dari pelanggan
    _tiketNotifSub = _firestoreService.streamSemuaTiket().listen((list) {
      if (_isFirstLoadTiket) {
        for (final t in list) {
          _lastStatusPembayaran[t.kodeUnik] = t.statusPembayaran;
          _lastStatusStep[t.kodeUnik] = t.statusStep;
        }
        _isFirstLoadTiket = false;
        return;
      }

      for (final t in list) {
        final tahapLama = _lastStatusStep[t.kodeUnik];
        _lastStatusStep[t.kodeUnik] = t.statusStep;

        if (tahapLama == 3 &&
            (t.statusStep == 4 || t.statusStep == 7) &&
            mounted) {
          final setuju = t.statusStep == 4;
          _showTopToast(
            title: setuju ? 'Perbaikan Disetujui!' : 'Perbaikan Dibatalkan',
            message: setuju
                ? '${t.namaPelanggan} (${t.kodeUnik}) setuju. Silakan lanjutkan perbaikan.'
                : '${t.namaPelanggan} (${t.kodeUnik}) membatalkan perbaikan.',
            icon: setuju ? Icons.thumb_up_alt_rounded : Icons.cancel_rounded,
            accentColor: setuju ? const Color(0xFF059669) : const Color(0xFFDC2626),
            bgTint: setuju ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
            durationSeconds: 4,
          );
        }

        final prev = _lastStatusPembayaran[t.kodeUnik] ?? '';
        final curr = t.statusPembayaran;
        _lastStatusPembayaran[t.kodeUnik] = curr;

        final isBaruKonfirmasi =
            prev != curr &&
            (curr == 'menunggu_verifikasi' || curr == 'bayar_di_akhir');

        // EFEK UTAMA: Hanya munculkan toast jika switch Konfirmasi Pembayaran ON
        if (isBaruKonfirmasi && _notifPembayaranAktif && mounted) {
          _showTopToast(
            title: 'Konfirmasi Pembayaran!',
            message: curr == 'menunggu_verifikasi'
                ? '${t.namaPelanggan} (${t.kodeUnik}) telah mengunggah bukti bayar.'
                : '${t.namaPelanggan} (${t.kodeUnik}) memilih bayar Cash.',
            icon: Icons.payments_rounded,
            accentColor: const Color(0xFF0891B2),
            bgTint: const Color(0xFFECFEFF),
            durationSeconds: 4,
          );
        }
      }
    });
  }

  // Controller untuk Form Buat Tiket Baru
  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _hpCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _keluhanCtrl = TextEditingController();
  String? _linkedGoServiceId;
  final _buatKodeFormKey = GlobalKey<FormState>();
  Timer? _buatKodeErrorTimer;

  OverlayEntry? _topToastEntry;

  // BARU: mulai di sini
  Future<bool> _jalankanAman(Future<void> Function() aksi) async {
    try {
      await aksi();
      return true;
    } catch (e) {
      if (mounted) {
        _showTopToast(
          title: 'Gagal Menyimpan',
          message: '$e',
          icon: Icons.error_outline_rounded,
          accentColor: const Color(0xFFDC2626),
          bgTint: const Color(0xFFFEF2F2),
        );
      }
      return false;
    }
  }

  void _showTopToast({
    required String title,
    required String message,
    required IconData icon,
    required Color accentColor,
    required Color bgTint,
    int durationSeconds = 3,
  }) {
    TopToast.show(
      context,
      title: title,
      message: message,
      icon: icon,
      accentColor: accentColor,
      bgTint: bgTint,
      durationSeconds: durationSeconds,
    );
  }


  @override
  void dispose() {
    _prefSub?.cancel();
    _goServiceNotifSub?.cancel();
    _tiketNotifSub?.cancel();
    _buatKodeErrorTimer?.cancel();
    _topToastEntry?.remove();
    _topToastEntry = null;
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _hpCtrl.dispose();
    _alamatCtrl.dispose();
    _modelCtrl.dispose();
    _keluhanCtrl.dispose();
    super.dispose();
  }










  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.currentUser.role == 'admin';
    WarnaPeran.teknisi = !isAdmin;

    return Scaffold(
      resizeToAvoidBottomInset: false, // latar & footer tetap diam
      backgroundColor: warnaPeran(const Color(0xFFEBF3FF)),
      body: LipatKeyboard(
        jarak: 90,
        builder: (_, kendali) => Column(
          children: [
            // =========================================================
            // 1. HEADER BIRU + TAB KAPSUL (FIXED - TIDAK IKUT SCROLL)
            // =========================================================
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onVerticalDragUpdate: kendali.geser,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Diberi margin bawah 24 agar tab kapsul tetap mengambang
                  // namun 100% berada di dalam area klik (hit-test) Stack
                  Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(32),
                        bottomRight: Radius.circular(32),
                      ),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(20, 42, 20, 50),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              warnaPeran(const Color(0xFF052766)),
                              warnaPeran(const Color(0xFF0D47A1)),
                              warnaPeran(const Color(0xFF1976D2)),
                            ],
                          ),
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            // Motif Lingkaran Besar Kanan Atas
                            Positioned(
                              right: -55,
                              top: -50,
                              child: Container(
                                width: 210,
                                height: 210,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.08),
                                ),
                              ),
                            ),
                            // Motif Lingkaran Bercahaya di Belakang tech_3d.png
                            Positioned(
                              right: 6,
                              bottom: -15,
                              child: Container(
                                width: 140,
                                height: 140,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      warnaPeran(const Color(0xFF64B5F6))
                                          .withValues(alpha: 0.45),
                                      warnaPeran(const Color(0xFF1976D2))
                                          .withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Motif Lingkaran Halus Kiri Bawah
                            Positioned(
                              left: -45,
                              bottom: -55,
                              child: Container(
                                width: 160,
                                height: 160,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: warnaPeran(const Color(0xFF4FC3F7))
                                      .withValues(alpha: 0.14),
                                ),
                              ),
                            ),
                            // Motif Titik-Titik (Dot Grid) di Tengah Atas
                            Positioned(
                              left: 135,
                              top: 6,
                              child: CustomPaint(
                                size: const Size(52, 32),
                                painter: _HeaderDotGridPainter(),
                              ),
                            ),
                            // Motif Gear Besar Kanan Atas
                            Positioned(
                              right: -12,
                              top: 2,
                              child: Icon(
                                Icons.settings_rounded,
                                size: 86,
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                            ),
                            // Motif Gear Kecil Tengah Kanan
                            Positioned(
                              right: 66,
                              top: -6,
                              child: Icon(
                                Icons.settings_rounded,
                                size: 42,
                                color: Colors.white.withValues(alpha: 0.10),
                              ),
                            ),
                            // Motif Percikan Garis Putih di dekat Maskot
                            Positioned(
                              right: 148,
                              top: 72,
                              child: Transform.rotate(
                                angle: -0.65,
                                child: Container(
                                  width: 16,
                                  height: 3.5,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.55),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 158,
                              top: 86,
                              child: Transform.rotate(
                                angle: -0.15,
                                child: Container(
                                  width: 11,
                                  height: 3,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                            // Motif Titik Bintang Kecil
                            Positioned(
                              left: 175,
                              bottom: 18,
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: warnaPeran(const Color(0xFF81D4FA))
                                      .withValues(alpha: 0.65),
                                ),
                              ),
                            ),
    
                            // Isi Teks Header (Kiri)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    // TOMBOL PENGATURAN (KIRI ATAS)
                                    InkWell(
                                      onTap: _bukaMenuPengaturan,
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.16,
                                          ),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: Colors.white.withValues(
                                              alpha: 0.8,
                                            ),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.settings_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'iFixTracker',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                        Text(
                                          'Service Management System',
                                          style: TextStyle(
                                            color: warnaPeran(const Color(0xFFD0E4FF)),
                                            fontSize: 9,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    // TOMBOL ARSIP & RIWAYAT (KANAN ATAS)
                                    Tooltip(
                                      message: 'Arsip & Riwayat',
                                      child: InkWell(
                                        onTap: () => Navigator.push(
                                          context,
                                          RuteHalus(
                                            builder: (_) => ArsipRiwayatPage(
                                              firestoreService: _firestoreService,
                                              buildTiketCard: _buildTiketCard,
                                            ),
                                          ),
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(
                                              alpha: 0.22,
                                            ),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: Colors.white.withValues(
                                                alpha: 0.35,
                                              ),
                                              width: 1,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.inventory_2_rounded,
                                            color: Colors.white,
                                            size: 19,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
    
                                    // TOMBOL KELUAR (KANAN ATAS - SERASI DENGAN ARSIP)
                                    Tooltip(
                                      message: 'Keluar',
                                      child: InkWell(
                                        onTap: _konfirmasiKeluar,
                                        borderRadius: BorderRadius.circular(12),
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(
                                              alpha: 0.22,
                                            ),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: Colors.white.withValues(
                                                alpha: 0.35,
                                              ),
                                              width: 1,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.logout_rounded,
                                            color: Colors.white,
                                            size: 19,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                AnimatedBuilder(
                                  animation: kendali.lipat,
                                  builder: (_, __) =>
                                      SizedBox(height: 18 - 10 * kendali.lipat.value),
                                ),
                                SizedBox(
                                  width: MediaQuery.sizeOf(context).width * 0.56,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Selamat Datang,',
                                        style: TextStyle(
                                          color: warnaPeran(const Color(0xFFE3F0FF)),
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        widget.currentUser.role.toLowerCase() ==
                                                'admin'
                                            ? 'Admin!'
                                            : 'Teknisi!',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Lipat(
                                        lipat: kendali.lipat,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const SizedBox(height: 3),
                                            Text(
                                              '${widget.currentUser.nama} (${widget.currentUser.role.toUpperCase()})',
                                              style: TextStyle(
                                                color: warnaPeran(const Color(0xFF90CAF9)),
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              'Kelola layanan dengan lebih mudah dan efisien',
                                              style: TextStyle(
                                                color: warnaPeran(const Color(0xFFD0E4FF)),
                                                fontSize: 11.5,
                                                height: 1.3,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Container(
                                        width: 44,
                                        height: 3.5,
                                        decoration: BoxDecoration(
                                          color: warnaPeran(const Color(0xFF4FC3F7)),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
    
                  // Gambar Maskot 3D: bottom dinaikkan jadi 46 (22 + 24)
                  Positioned(
                    right: 8,
                    bottom: 46,
                    child: AnimatedBuilder(
                      animation: kendali.lipat,
                      builder: (_, __) => Opacity(
                        opacity: 1 - kendali.lipat.value,
                        child: Image.asset(
                          'assets/images/tech_3d.png',
                          height: 162 * (1 - kendali.lipat.value),
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 115,
                              height: 135,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Icons.engineering_rounded,
                                size: 72,
                                color: Colors.white,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
    
                  // Tab Kapsul Mengambang: bottom: 0 agar 100% bisa diklik
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: warnaPeran(const Color(0xFF0D47A1)).withValues(alpha: 0.14),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          _buildTabPill(
                            0,
                            Icons.confirmation_number_rounded,
                            'Tiket Servis',
                          ),
                          // Tab Go Service dengan Badge Notifikasi Real-Time
                          Expanded(
                            child: StreamBuilder<List<GoServiceModel>>(
                              stream: _firestoreService.streamPesananGoService(),
                              builder: (context, snapshot) {
                                final pendingCount = _notifGoServiceAktif
                                    ? (snapshot.data ?? [])
                                        .where((g) => g.statusPesanan == 'menunggu')
                                        .length
                                    : 0;
                                return _buildTabPill(
                                  1,
                                  Icons.delivery_dining_rounded,
                                  'Go Service',
                                  badgeCount: pendingCount,
                                  isExpanded: false,
                                );
                              },
                            ),
                          ),
                          _buildTabPill(2, Icons.qr_code_2_rounded, 'Buat Kode'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
  
            AnimatedBuilder(
              animation: kendali.lipat,
              builder: (_, __) =>
                  SizedBox(height: 36 - 22 * kendali.lipat.value),
            ),
  
            // =========================================================
            // 2. AREA DATA / FORM (HANYA BAGIAN INI YANG BISA DI-SCROLL)
            // =========================================================
            Expanded(
              child: RuangKeyboard(
                tertutup: 112, // tinggi footer
                child: SingleChildScrollView(
                  physics: kendali.fisika,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: MasukHalus(
                    kunci: _selectedTab,
                    child: _selectedTab == 0
                        ? _buildTabDaftarTiket(isAdmin)
                        : _selectedTab == 1
                        ? _buildTabGoService(isAdmin)
                        : _buildTabInputTiketBaru(),
                  ),
                ),
              ),
            ),
  
            // =========================================================
            // 3. FOOTER iFixTracker + GELOMBANG BIRU (FIXED DI BAWAH)
            // =========================================================
            SizedBox(
              height: 112,
              width: double.infinity,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _DashboardBottomWavePainter()),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 18,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        height: 76,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFFFFFFF), warnaPeran(const Color(0xFFDCEBFF))],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: warnaPeran(const Color(0xFF0D47A1))
                                  .withValues(alpha: 0.14),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            // Sisi Kanan: Gambar Kota Rata Kanan (Utuh, tidak terpotong)
                            Positioned(
                              right: -12, // Geser ke kanan untuk membuang ruang kosong di tepi PNG
                              bottom: 0,
                              child: Image.asset(
                                'assets/images/footer_city_phone.png',
                                height: 68,
                                fit: BoxFit.contain,
                                alignment: Alignment.bottomRight,
                                errorBuilder: (context, error, stackTrace) {
                                  return SizedBox(
                                    width: 110,
                                    height: 68,
                                    child: CustomPaint(
                                      painter: _FooterCityFallbackPainter(),
                                    ),
                                  );
                                },
                              ),
                            ),
  
                            // Sisi Kiri: Ikon + Teks (Punya ruang lega, tidak terpotong & tidak nabrak)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 10, 118, 10),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          warnaPeran(const Color(0xFF1E88E5)),
                                          warnaPeran(const Color(0xFF0D47A1)),
                                        ],
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.verified_user_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'iFixTracker',
                                          maxLines: 1,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                            color: warnaPeran(const Color(0xFF0A2540)),
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'Solusi layanan servis smartphone terpercaya',
                                          maxLines: 2,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            height: 1.2,
                                            color: Color(0xFF4A607A),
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
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget Tab Kapsul dengan Efek Glow
  Widget _buildTabPill(
    int index,
    IconData icon,
    String label, {
    int badgeCount = 0,
    bool isExpanded = true,
  }) {
    final isActive = _selectedTab == index;
    final pill = GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          gradient: isActive
              ? LinearGradient(
                  colors: [warnaPeran(const Color(0xFF1E88E5)), warnaPeran(const Color(0xFF0D47A1))],
                )
              : null,
          borderRadius: BorderRadius.circular(24),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: warnaPeran(const Color(0xFF1565C0)).withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: isActive ? Colors.white : warnaPeran(const Color(0xFF1E3A5F)),
                ),
                if (badgeCount > 0)
                  Positioned(
                    right: -7,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4.5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDC2626),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.2),
                      ),
                      child: Text(
                        '$badgeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                  color: isActive ? Colors.white : warnaPeran(const Color(0xFF1E3A5F)),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return isExpanded ? Expanded(child: pill) : pill;
  }
}
