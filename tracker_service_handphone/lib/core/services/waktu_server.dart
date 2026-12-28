import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Jam yang dikoreksi dengan jam server hosting, supaya status BUKA/TUTUP
/// tidak salah walaupun jam di HP salah. Jika gagal, pakai jam HP.
class WaktuServer {
  static Duration _selisih = Duration.zero;

  static DateTime sekarangUtc() => DateTime.now().toUtc().add(_selisih);

  static Future<void> sinkronkan() async {
    if (!kIsWeb) return;
    try {
      final url = Uri.base.resolve(
        'version.json?t=${DateTime.now().millisecondsSinceEpoch}',
      );
      final respons = await Dio(
        BaseOptions(receiveTimeout: const Duration(seconds: 8)),
      ).headUri<void>(url);
      final server = _bacaTanggal(respons.headers.value('date'));
      if (server != null) {
        _selisih = server.difference(DateTime.now().toUtc());
      }
    } catch (e) {
      debugPrint('Jam server tidak terbaca: $e');
    }
  }

  /// Format header: "Fri, 25 Dec 2026 10:00:00 GMT"
  static DateTime? _bacaTanggal(String? teks) {
    if (teks == null) return null;
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final m = RegExp(
      r'(\d{1,2}) (\w{3}) (\d{4}) (\d{2}):(\d{2}):(\d{2})',
    ).firstMatch(teks);
    if (m == null) return null;
    final b = bulan.indexOf(m[2]!) + 1;
    if (b == 0) return null;
    return DateTime.utc(
      int.parse(m[3]!),
      b,
      int.parse(m[1]!),
      int.parse(m[4]!),
      int.parse(m[5]!),
      int.parse(m[6]!),
    );
  }
}
