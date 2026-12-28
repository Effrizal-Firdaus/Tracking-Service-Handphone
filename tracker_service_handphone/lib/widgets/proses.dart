import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tracker_service_handphone/widgets/top_toast.dart';
import 'package:tracker_service_handphone/widgets/warna_peran.dart';

/// Menampilkan lapisan loading selama [aksi] berjalan. Hasil dan error dari
/// [aksi] diteruskan apa adanya, jadi alur pemanggil tidak berubah.
/// [tampilGagal] dipakai bila pemanggil tidak punya pesan error sendiri.
Future<T> denganProses<T>(
  BuildContext context,
  Future<T> Function() aksi, {
  String pesan = 'Menyimpan...',
  bool tampilGagal = false,
}) async {
  final overlay =
      context.mounted ? Overlay.maybeOf(context, rootOverlay: true) : null;
  OverlayEntry? lapisan;
  if (overlay != null) {
    lapisan = OverlayEntry(
      builder: (_) => _LapisanProses(
        pesan: pesan,
        tutup: () {
          lapisan?.remove();
          lapisan = null;
        },
      ),
    );
    overlay.insert(lapisan!);
  }
  try {
    return await aksi();
  } catch (e) {
    if (tampilGagal && context.mounted) {
      TopToast.gagal(context, 'Gagal, cek koneksi lalu coba lagi. ($e)');
    }
    rethrow;
  } finally {
    lapisan?.remove();
    lapisan = null;
  }
}

class _LapisanProses extends StatefulWidget {
  const _LapisanProses({required this.pesan, required this.tutup});

  final String pesan;
  final VoidCallback tutup;

  @override
  State<_LapisanProses> createState() => _LapisanProsesState();
}

class _LapisanProsesState extends State<_LapisanProses> {
  Timer? _timer;
  int _detik = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _detik++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final utama = warnaPeran(const Color(0xFF1565C0));
    return Stack(
      children: [
        // Menahan ketukan ganda selama proses berjalan
        const ModalBarrier(dismissible: false, color: Color(0x660A1A33)),
        Center(
          child: Material(
            color: Colors.white,
            elevation: 8,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              width: 250,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      strokeWidth: 3.5,
                      color: utama,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.pesan,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0A2540),
                    ),
                  ),
                  if (_detik >= 8) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Koneksi lambat, mohon tunggu dan jangan tutup halaman.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: Color(0xFF5A6B82),
                      ),
                    ),
                  ],
                  if (_detik >= 30) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: widget.tutup,
                      child: const Text('Tutup (proses tetap berjalan)'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
