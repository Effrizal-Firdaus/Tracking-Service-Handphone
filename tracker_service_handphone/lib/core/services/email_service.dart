import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'email_api.dart';
import 'email_request.dart';

class EmailService {
  static String lastError = '';
  static const String _serviceId = 'service_1f7hy1e';
  static const String _templateId = 'template_vgiprhq';
  static const String _templateIdGoService = 'template_qhcdk2d';
  static const String _publicKey = 'FcEEIy9LZxLuuIlrD';

  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.emailjs.com/api/v1.0',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      responseType: ResponseType.plain, // penting! EmailJS balas teks "OK", bukan JSON
      headers: {
        'Content-Type': 'application/json',
      },
    ),
  );

  // BARU: Retrofit memakai Dio di atas
  static final EmailApi _api = EmailApi(_dio);

  static Future<bool> teruskanKodeKeEmail({
    required String emailPelanggan,
    required String namaPelanggan,
    required String modelHp,
    required String kodeUnik,
    String keluhan = '-',
  }) async {
    try {
      final body = await _api.kirim(
        EmailRequest(
          serviceId: _serviceId,
          templateId: _templateId,
          userId: _publicKey,
          templateParams: {
            'to_email': emailPelanggan,
            'to_name': namaPelanggan,
            'kode_unik': kodeUnik,
            'model_hp': modelHp,
            'keluhan': keluhan.isEmpty ? '-' : keluhan,
          },
        ),
      );

      debugPrint('EMAILJS BODY: $body');
      return true;
    } on DioException catch (e) {
      debugPrint(
        'EMAILJS ERROR: ${e.response?.statusCode} | ${e.response?.data} | ${e.message}',
      );
      return false;
    } catch (e) {
      debugPrint('EMAILJS UNKNOWN ERROR: $e');
      return false;
    }
  }

  /// Kirim notifikasi status Go Service (Dikonfirmasi / Ditolak) ke Email pelanggan
  static Future<bool> kirimStatusGoService({
    required String emailPelanggan,
    required String namaPelanggan,
    required String modelHp,
    required String keluhan,
    required String alamat,
    required String kodeAntrian,
    required bool isDikonfirmasi,
    String alasanPenolakan = '',
  }) async {
    final String pesanStatus = isDikonfirmasi
        ? 'Dikonfirmasi. Teknisi kami akan segera menuju ke alamat: $alamat.'
        : 'Ditolak.${alasanPenolakan.isNotEmpty ? ' Alasan: $alasanPenolakan.' : ' Mohon maaf, pesanan belum dapat diproses saat ini.'}';

    try {
      final body = await _api.kirim(
        EmailRequest(
          serviceId: _serviceId,
          templateId: _templateIdGoService,
          userId: _publicKey,
          templateParams: {
            'to_email': emailPelanggan,
            'to_name': namaPelanggan,
            'kode_antrian': kodeAntrian,
            'model_hp': modelHp,
            'keluhan': keluhan.isEmpty ? '-' : keluhan,
            'pesan_status': pesanStatus,
          },
        ),
      );

      debugPrint('EMAILJS GO SERVICE BODY: $body');
      return true;
    } on DioException catch (e) {
      lastError = e.response?.data?.toString() ?? e.message ?? 'DioError';
      debugPrint(
        'EMAILJS GO SERVICE ERROR: ${e.response?.statusCode} | ${e.response?.data} | ${e.message}',
      );
      return false;
    } catch (e) {
      lastError = e.toString();
      debugPrint('EMAILJS GO SERVICE UNKNOWN ERROR: $e');
      return false;
    }
  }
}