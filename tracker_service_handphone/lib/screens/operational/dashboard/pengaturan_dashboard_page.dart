import 'package:tracker_service_handphone/widgets/warna_peran.dart';
import 'package:tracker_service_handphone/widgets/top_toast.dart';
import 'package:flutter/material.dart';
import '../../../core/services/admin_settings_service.dart';

class PengaturanDashboardPage extends StatefulWidget {
  final String namaAdmin;
  final String roleAdmin;
  final Future<void> Function() onSinkronkan;
  final VoidCallback? onBukaArsip;
  final VoidCallback? onLogout;

  const PengaturanDashboardPage({
    super.key,
    this.namaAdmin = 'Admin Service',
    this.roleAdmin = 'ADMIN',
    required this.onSinkronkan,
    this.onBukaArsip,
    this.onLogout,
  });

  @override
  State<PengaturanDashboardPage> createState() =>
      _PengaturanDashboardPageState();
}

class _PengaturanDashboardPageState extends State<PengaturanDashboardPage> {
  final _settingsService = AdminSettingService();

  bool _notifGoService = true;
  bool _notifPembayaran = true;
  bool _isLoadingPref = true;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _muatPreferensi();
  }

  Future<void> _muatPreferensi() async {
    final pref = await _settingsService.getPreferensi();
    if (!mounted) return;
    setState(() {
      _notifGoService = pref['notifGoService'] ?? true;
      _notifPembayaran = pref['notifPembayaran'] ?? true;
      _isLoadingPref = false;
    });
  }

  Future<void> _simpanPreferensi(String field, bool value) async {
    try {
      await _settingsService.simpanPreferensi(field, value);
    } catch (e) {
      if (!mounted) return;
      TopToast.gagal(context, 'Gagal menyimpan pengaturan: $e');
    }
  }


  void _tampilkanNotifAtas({
    required String pesan,
    required Color bgColor,
    required Color borderColor,
    required IconData icon,
  }) {
    TopToast.show(
      context,
      title: icon == Icons.error_outline_rounded ? 'Gagal' : 'Berhasil',
      message: pesan,
      icon: icon,
      accentColor: borderColor,
      bgTint: bgColor,
    );
  }

  Future<void> _jalankanSinkronisasi() async {
    setState(() => _isSyncing = true);
    try {
      await _settingsService.sinkronkanDataServer();
      await widget.onSinkronkan();

      if (!mounted) return;
      _tampilkanNotifAtas(
        pesan: 'Data terbaru dari server berhasil disinkronkan!',
        bgColor: const Color(0xFFECFDF5),
        borderColor: const Color(0xFF059669),
        icon: Icons.check_circle_rounded,
      );
    } catch (e) {
      if (!mounted) return;
      _tampilkanNotifAtas(
        pesan: 'Gagal menyinkronkan data: $e',
        bgColor: const Color(0xFFFEF2F2),
        borderColor: const Color(0xFFDC2626),
        icon: Icons.error_outline_rounded,
      );
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  void _tampilkanInfoDialog({
    required String judul,
    required IconData icon,
    required Color color,
    required List<Widget> konten,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                judul,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: warnaPeran(const Color(0xFF0A2540)),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: konten,
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            style: FilledButton.styleFrom(
              backgroundColor: warnaPeran(const Color(0xFF1565C0)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Tutup',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  void _konfirmasiLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          'Keluar dari Akun?',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: warnaPeran(const Color(0xFF0A2540)),
          ),
        ),
        content: const Text(
          'Anda harus login kembali untuk mengakses Dashboard Admin iFixTracker.',
          style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
              widget.onLogout?.call();
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Ya, Keluar',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: warnaPeran(const Color(0xFFEAF2FC)),
      body: Stack(
        children: [
          // Header Wave Biru (Selaras dengan Dashboard Admin)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 210,
            child: CustomPaint(painter: _SettingsHeaderPainter()),
          ),
          // Dekorasi Gear Samar di Kanan Atas
          Positioned(
            top: 26,
            right: -18,
            child: Icon(
              Icons.settings_rounded,
              size: 115,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // App Bar Kustom
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Row(
                    children: [
                      Material(
                        color: Colors.white.withValues(alpha: 0.20),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.pop(context),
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
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pengaturan Dashboard',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                            Text(
                              'Kelola akun, konter & sistem iFixTracker',
                              style: TextStyle(
                                color: warnaPeran(const Color(0xFFDBEAFE)),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Konten Scrollable
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. KARTU PROFIL ADMIN
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: warnaPeran(const Color(0xFFDBEAFE)),
                              width: 1.4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: warnaPeran(const Color(0xFF0A4DA2))
                                    .withValues(alpha: 0.10),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      warnaPeran(const Color(0xFF2563EB)),
                                      warnaPeran(const Color(0xFF1E3A8A)),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: const Icon(
                                  Icons.admin_panel_settings_rounded,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.namaAdmin,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: warnaPeran(const Color(0xFF0A2540)),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: warnaPeran(const Color(0xFFDBEAFE)),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        'ROLE: ${widget.roleAdmin}',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: warnaPeran(const Color(0xFF1D4ED8)),
                                          letterSpacing: 0.4,
                                        ),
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
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircleAvatar(
                                      radius: 3.5,
                                      backgroundColor: Color(0xFF16A34A),
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'Online',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF15803D),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // 2. SECTION: AKUN & KONTER
                        _buildSectionLabel('Akun & Operasional Konter'),
                        const SizedBox(height: 10),
                        _buildGroupCard([
                          _buildMenuItem(
                            icon: Icons.person_outline_rounded,
                            iconColor: warnaPeran(const Color(0xFF2563EB)),
                            iconBg: warnaPeran(const Color(0xFFEFF6FF)),
                            title: 'Informasi Akun',
                            subtitle:
                                '${widget.namaAdmin} (${widget.roleAdmin})',
                            onTap: () => _tampilkanInfoDialog(
                              judul: 'Informasi Akun',
                              icon: Icons.person_rounded,
                              color: warnaPeran(const Color(0xFF2563EB)),
                              konten: [
                                _infoRow('Nama', widget.namaAdmin),
                                const SizedBox(height: 8),
                                _infoRow('Hak Akses', widget.roleAdmin),
                                const SizedBox(height: 8),
                                _infoRow('Status', 'Aktif & Terverifikasi'),
                              ],
                            ),
                          ),
                          _divider(),
                          _buildMenuItem(
                            icon: Icons.storefront_rounded,
                            iconColor: const Color(0xFF059669),
                            iconBg: const Color(0xFFECFDF5),
                            title: 'Info Konter iFixTracker',
                            subtitle: 'Jl. PH.H. Mustofa No. 23, Bandung',
                            onTap: () => _tampilkanInfoDialog(
                              judul: 'Info Konter iFixTracker',
                              icon: Icons.storefront_rounded,
                              color: const Color(0xFF059669),
                              konten: [
                                _infoRow(
                                  'Alamat',
                                  'Jl. PH.H. Mustofa No. 23, Bandung',
                                ),
                                const SizedBox(height: 8),
                                _infoRow('Layanan', 'Servis Konter & Go Service'),
                                const SizedBox(height: 8),
                                _infoRow('Jam Buka', '09.00 – 21.00 WIB'),
                              ],
                            ),
                          ),
                          if (widget.onBukaArsip != null) ...[
                            _divider(),
                            _buildMenuItem(
                              icon: Icons.inventory_2_outlined,
                              iconColor: const Color(0xFFD97706),
                              iconBg: const Color(0xFFFFFBEB),
                              title: 'Arsip & Riwayat Servis',
                              subtitle: 'Lihat tiket & Go Service yang selesai',
                              onTap: () {
                                Navigator.pop(context);
                                widget.onBukaArsip?.call();
                              },
                            ),
                          ],
                        ]),

                        const SizedBox(height: 20),

                        // 3. SECTION: PREFERENSI NOTIFIKASI
                        _buildSectionLabel('Preferensi Notifikasi'),
                        const SizedBox(height: 10),
                        _buildGroupCard([
                          _buildSwitchItem(
                            icon: Icons.two_wheeler_rounded,
                            iconColor: warnaPeran(const Color(0xFF4F46E5)),
                            iconBg: warnaPeran(const Color(0xFFEEF2FF)),
                            title: 'Pesanan Go Service Baru',
                            subtitle: _notifGoService
                                ? 'Aktif — notifikasi panggilan masuk muncul'
                                : 'Nonaktif — notifikasi Go Service disembunyikan',
                            value: _notifGoService,
                            onChanged: _isLoadingPref
                                ? (_) {}
                                : (v) {
                                    setState(() => _notifGoService = v);
                                    _simpanPreferensi('notifGoService', v);
                                  },
                          ),
                          _divider(),
                          _buildSwitchItem(
                            icon: Icons.payments_outlined,
                            iconColor: const Color(0xFF0891B2),
                            iconBg: const Color(0xFFECFEFF),
                            title: 'Konfirmasi Pembayaran',
                            subtitle: _notifPembayaran
                                ? 'Aktif — notifikasi bukti bayar muncul'
                                : 'Nonaktif — notifikasi pembayaran disembunyikan',
                            value: _notifPembayaran,
                            onChanged: _isLoadingPref
                                ? (_) {}
                                : (v) {
                                    setState(() => _notifPembayaran = v);
                                    _simpanPreferensi('notifPembayaran', v);
                                  },
                          ),
                        ]),

                        const SizedBox(height: 20),

                        // 4. SECTION: SISTEM & APLIKASI
                        _buildSectionLabel('Sistem & Aplikasi'),
                        const SizedBox(height: 10),
                        _buildGroupCard([
                          _buildMenuItem(
                            icon: Icons.sync_rounded,
                            iconColor: const Color(0xFF7C3AED),
                            iconBg: const Color(0xFFF5F3FF),
                            title: 'Sinkronkan Data Terbaru',
                            subtitle: _isSyncing
                                ? 'Sedang menyinkronkan...'
                                : 'Semua perubahan tersimpan otomatis',
                            trailing: _isSyncing
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFF7C3AED),
                                    ),
                                  )
                                : null,
                            onTap: _isSyncing ? null : _jalankanSinkronisasi,
                          ),
                          _divider(),
                          _buildMenuItem(
                            icon: Icons.info_outline_rounded,
                            iconColor: const Color(0xFF475569),
                            iconBg: warnaPeran(const Color(0xFFF1F5F9)),
                            title: 'Tentang Aplikasi',
                            subtitle: 'iFixTracker v1.0.0',
                            onTap: () => _tampilkanInfoDialog(
                              judul: 'Tentang iFixTracker',
                              icon: Icons.settings_suggest_rounded,
                              color: warnaPeran(const Color(0xFF1565C0)),
                              konten: [
                                const Text(
                                  'iFixTracker adalah sistem manajemen & pelacakan servis smartphone real-time (Konter & Go Service).',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF475569),
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _infoRow('Versi', '1.0.0'),
                                const SizedBox(height: 6),
                                _infoRow('Database', 'Cloud Firestore Real-Time'),
                              ],
                            ),
                          ),
                        ]),

                        if (widget.onLogout != null) ...[
                          const SizedBox(height: 22),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: OutlinedButton.icon(
                              onPressed: _konfirmasiLogout,
                              style: OutlinedButton.styleFrom(
                                backgroundColor: const Color(0xFFFEF2F2),
                                foregroundColor: const Color(0xFFDC2626),
                                side: const BorderSide(
                                  color: Color(0xFFFECACA),
                                  width: 1.4,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              icon: const Icon(Icons.logout_rounded, size: 20),
                              label: const Text(
                                'Keluar dari Akun',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 20),
                        Center(
                          child: Text(
                            'iFixTracker Service Management System • v1.0.0',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF64748B)
                                  .withValues(alpha: 0.8),
                            ),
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

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: warnaPeran(const Color(0xFF1565C0)),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: warnaPeran(const Color(0xFF0A2540)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: warnaPeran(const Color(0xFFDBEAFE)), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: warnaPeran(const Color(0xFF0D47A1)).withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: warnaPeran(const Color(0xFF0A2540)),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              trailing ??
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF94A3B8),
                    size: 22,
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: warnaPeran(const Color(0xFF0A2540)),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: Colors.white,
            activeTrackColor: warnaPeran(const Color(0xFF1565C0)),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Padding(
      padding: EdgeInsets.only(left: 68, right: 14),
      child: Divider(height: 1, color: warnaPeran(const Color(0xFFF1F5F9))),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 82,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Text(': ', style: TextStyle(color: Color(0xFF64748B))),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              color: warnaPeran(const Color(0xFF0A2540)),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingsHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [warnaPeran(const Color(0xFF0A2E7A)), warnaPeran(const Color(0xFF1565C0)), warnaPeran(const Color(0xFF2563EB))],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path()
      ..lineTo(0, size.height - 45)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height + 10,
        size.width,
        size.height - 55,
      )
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
