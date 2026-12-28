part of 'unified_dashboard.dart';

// ignore_for_file: invalid_use_of_protected_member

extension MenuDashboard on _UnifiedDashboardState {
  // =========================================================================
  // 1. FUNGSI DIALOG KONFIRMASI KELUAR (Tombol Kanan Atas)
  // =========================================================================
  void _konfirmasiKeluar() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: Color(0xFFFEE2E2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: Color(0xFFDC2626),
                  size: 30,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Apakah Anda yakin ingin keluar?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: warnaPeran(const Color(0xFF0A2540)),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Semua perubahan yang ada di dalam dashboard akan disimpan secara otomatis.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Tidak',
                        style: TextStyle(
                          color: Color(0xFF334155),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(ctx); // Tutup dialog konfirmasi
                        await _authService.logout();
                        if (mounted) Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDC2626),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Ya, Keluar',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // 2. FUNGSI MENU PENGATURAN (Tombol Kiri Atas)
  // =========================================================================
  void _bukaMenuPengaturan() {
    Navigator.push(
      context,
      RuteHalus(
        builder: (_) => PengaturanDashboardPage(
          namaAdmin: widget.currentUser.nama,
          roleAdmin: widget.currentUser.role.toUpperCase(),
          onSinkronkan: () async {
            if (mounted) setState(() {});
          },
          onLogout: () async {
            await _authService.logout();
            if (mounted) Navigator.pop(context);
          },
        ),
      ),
    );
  }
}
