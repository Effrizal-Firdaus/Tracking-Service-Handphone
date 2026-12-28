import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tracker_service_handphone/widgets/top_toast.dart';

/// Ikon kecil untuk menyalin kode ke papan klip.
class TombolSalin extends StatelessWidget {
  const TombolSalin(
    this.teks, {
    super.key,
    this.warna = const Color(0xFF1565C0),
    this.ukuran = 18,
  });

  final String teks;
  final Color warna;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Salin kode',
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () async {
          try {
            await Clipboard.setData(ClipboardData(text: teks));
            if (context.mounted) TopToast.sukses(context, 'Kode $teks disalin.');
          } catch (_) {
            if (context.mounted) {
              TopToast.gagal(context, 'Kode gagal disalin, salin manual.');
            }
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Icon(Icons.copy_rounded, size: ukuran, color: warna),
        ),
      ),
    );
  }
}
