import 'package:flutter/material.dart';
import 'package:tracker_service_handphone/widgets/warna_peran.dart';

/// Dialog konfirmasi bergaya aplikasi (biru untuk admin, ungu untuk teknisi).
/// Mengembalikan true hanya jika disetujui.
Future<bool> tanyaKonfirmasi(
  BuildContext context, {
  required String judul,
  required String pesan,
  required String tombolYa,
}) async {
  final hasil = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup',
    barrierColor: const Color(0x990A1A33),
    transitionDuration: const Duration(milliseconds: 260),
    transitionBuilder: (_, animasi, _, anak) {
      final halus =
          CurvedAnimation(parent: animasi, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: halus,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.9, end: 1).animate(halus),
          child: anak,
        ),
      );
    },
    pageBuilder: (ctx, _, _) => _DialogKonfirmasi(
      judul: judul,
      pesan: pesan,
      tombolYa: tombolYa,
    ),
  );
  return hasil ?? false;
}

class _DialogKonfirmasi extends StatelessWidget {
  const _DialogKonfirmasi({
    required this.judul,
    required this.pesan,
    required this.tombolYa,
  });

  final String judul;
  final String pesan;
  final String tombolYa;

  @override
  Widget build(BuildContext context) {
    final utama = warnaPeran(const Color(0xFF1565C0));
    final gelap = warnaPeran(const Color(0xFF0D47A1));
    final bentuk = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(25),
    );

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [gelap, utama],
                  ),
                ),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.5),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
                child: Column(
                  children: [
                    Text(
                      judul,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0A2540),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      pesan,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: Color(0xFF5A6B82),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: utama,
                          shape: bentuk,
                        ),
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text(
                          'Lanjut Mengisi',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFDC2626),
                          side: const BorderSide(color: Color(0xFFFCA5A5)),
                          shape: bentuk,
                        ),
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(
                          tombolYa,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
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
}
