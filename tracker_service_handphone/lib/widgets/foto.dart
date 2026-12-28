import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tracker_service_handphone/widgets/top_toast.dart';

/// Membuka kamera bawaan HP, lalu foto diperkecil dan dikompres.
Future<Uint8List?> ambilFotoKamera(BuildContext context) async {
  try {
    final XFile? file = await ImagePicker().pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.rear,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 65,
    );
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    // Dijaga agar 2 foto tetap muat dalam 1 dokumen Firestore (maks 1 MB)
    if (bytes.length > 350000) {
      if (context.mounted) {
        TopToast.gagal(context, 'Ukuran foto terlalu besar, silakan foto ulang.');
      }
      return null;
    }
    return bytes;
  } catch (e) {
    if (context.mounted) TopToast.gagal(context, 'Gagal memotret: $e');
    return null;
  }
}

/// Foto tampil utuh. Diketuk untuk membuka halaman zoom.
class FotoBisaZoom extends StatelessWidget {
  const FotoBisaZoom({super.key, required this.foto, this.gagal});

  final ImageProvider foto;
  final Widget? gagal;

  Widget _gagal() =>
      gagal ??
      const SizedBox(
        height: 120,
        child: Center(child: Text('Gagal memuat foto')),
      );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => _HalamanFoto(foto: foto)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            ColoredBox(
              color: const Color(0xFFF1F5F9),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 420),
                child: Image(
                  image: foto,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                  errorBuilder: (_, __, ___) => _gagal(),
                ),
              ),
            ),
            const Positioned(
              right: 8,
              bottom: 8,
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Colors.black54,
                child: Icon(Icons.zoom_in_rounded, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HalamanFoto extends StatelessWidget {
  const _HalamanFoto({required this.foto});

  final ImageProvider foto;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      // SizedBox.expand: halaman foto harus selebar dan setinggi layar
      body: SizedBox.expand(
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                child: SizedBox.expand(
                  child: Image(image: foto, fit: BoxFit.contain),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: Colors.black54),
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
