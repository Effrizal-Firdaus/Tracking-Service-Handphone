import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:tracker_service_handphone/core/constants/app_constants.dart';
import 'package:tracker_service_handphone/models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Login Admin / Teknisi dan ambil profil + role dari Firestore
  Future<UserModel?> loginStaff(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final uid = credential.user?.uid;
    if (uid == null) return null;

    final doc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .get();

    if (!doc.exists || doc.data() == null) {
      await _auth.signOut();
      throw Exception('Data peran pengguna tidak ditemukan di database.');
    }

    final data = Map<String, dynamic>.from(doc.data()!);
    data['uid'] = uid;
    data['email'] ??= credential.user?.email ?? email.trim();
    data['nama'] ??= 'Staf Konter';
    data['role'] ??= 'admin';

    final userModel = UserModel.fromJson(data);

    // Simpan FCM Token perangkat agar Admin bisa menerima notifikasi otomatis
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(uid)
            .update({'fcmToken': token});
      }
    } catch (_) {
      // Abaikan jika dijalankan di emulator tanpa Google Play Services
    }

    return userModel;
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}