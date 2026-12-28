import 'package:cloud_firestore/cloud_firestore.dart';

class AdminSettingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _prefDoc =>
      _db.collection('app_settings').doc('admin_preferences');

  /// Ambil preferensi pengaturan admin satu kali (saat halaman dibuka)
  Future<Map<String, dynamic>> getPreferensi() async {
    try {
      final doc = await _prefDoc.get();
      final data = doc.data() ?? {};
      return {
        'notifGoService': data['notifGoService'] ?? true,
        'notifPembayaran': data['notifPembayaran'] ?? true,
      };
    } catch (_) {
      return {'notifGoService': true, 'notifPembayaran': true};
    }
  }

  /// Stream preferensi secara real-time (bisa dipakai di UnifiedDashboard)
  Stream<Map<String, dynamic>> streamPreferensi() {
    return _prefDoc.snapshots().map((doc) {
      final data = doc.data() ?? {};
      return {
        'notifGoService': data['notifGoService'] ?? true,
        'notifPembayaran': data['notifPembayaran'] ?? true,
      };
    });
  }

  /// Simpan satu preferensi switch ke Firestore
  Future<void> simpanPreferensi(String field, bool value) async {
    await _prefDoc.set({
      field: value,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Cek apakah jenis notifikasi tertentu sedang diaktifkan admin
  Future<bool> isNotifikasiAktif(String type) async {
    final pref = await getPreferensi();
    if (type == 'go_service_baru') {
      return pref['notifGoService'] ?? true;
    }
    if (type == 'konfirmasi_pembayaran') {
      return pref['notifPembayaran'] ?? true;
    }
    return true;
  }

  /// Sinkronisasi paksa seluruh data operasional langsung dari server Firestore
  Future<void> sinkronkanDataServer() async {
    await _db.waitForPendingWrites();
    await Future.wait([
      _db
          .collection('go_services')
          .get(const GetOptions(source: Source.server)),
      _db
          .collection('services')
          .get(const GetOptions(source: Source.server)),
      _db
          .collection('admin_notifications')
          .get(const GetOptions(source: Source.server)),
    ]);
  }
}
