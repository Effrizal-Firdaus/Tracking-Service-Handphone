import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'top_toast.dart';

/// true jika server Firestore bisa dihubungi.
Future<bool> adaKoneksi(BuildContext context) async {
  try {
    await FirebaseFirestore.instance
        .collection('app_settings')
        .doc('admin_preferences')
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 5));
    return true;
  } on FirebaseException catch (e) {
    if (e.code == 'permission-denied') return true; // server terjangkau
  } catch (_) {}
  if (context.mounted) {
    TopToast.gagal(context, 'Periksa jaringan Anda, lalu coba lagi.',
        judul: 'Tidak Ada Koneksi');
  }
  return false;
}