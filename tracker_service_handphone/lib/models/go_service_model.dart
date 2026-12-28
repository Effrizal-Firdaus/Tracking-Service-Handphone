import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

part 'go_service_model.g.dart';

@JsonSerializable()
class GoServiceModel {
  final String? id;
  final String? kodeAntrian; // <-- TAMBAHAN: simpan kode GS-xxxxxx
  final String namaLengkap;
  final String email;
  final String noHp;
  final String modelHp;
  final String keluhan;
  final String alamatLengkap;
  // Status: 'menunggu', 'dikonfirmasi', 'ditolak', 'selesai_ditempat', 'eskalasi_bengkel'
  final String statusPesanan;
  final String? linkedKodeUnik;
  final int? totalBiaya;
  final String? metodePembayaran; // 'cash' atau 'qris'
  final String? statusPembayaran; // 'lunas'
  final String? catatanPerbaikan;
  final bool isArchived;

  @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
  final DateTime? createdAt;

  GoServiceModel({
    this.id,
    this.kodeAntrian,
    required this.namaLengkap,
    required this.email,
    required this.noHp,
    required this.modelHp,
    required this.keluhan,
    required this.alamatLengkap,
    this.statusPesanan = 'menunggu',
    this.linkedKodeUnik,
    this.createdAt,
    this.totalBiaya,
    this.metodePembayaran,
    this.statusPembayaran,
    this.catatanPerbaikan,
    this.isArchived = false,
  });

  factory GoServiceModel.fromJson(Map<String, dynamic> json) {
    return GoServiceModel(
      id: json['id']?.toString(),
      kodeAntrian: (json['kodeBooking'] ?? json['kodeAntrian'])?.toString(),
      namaLengkap:
          (json['namaLengkap'] ?? json['namaPelanggan'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      noHp: (json['noHp'] ?? json['noWhatsapp'] ?? '').toString(),
      modelHp: (json['modelHp'] ?? json['merkTipeHp'] ?? '').toString(),
      keluhan: (json['keluhan'] ?? '').toString(),
      alamatLengkap:
          (json['alamatLengkap'] ?? json['alamat'] ?? '').toString(),
      statusPesanan:
          (json['statusPesanan'] ?? json['status'] ?? 'menunggu').toString(),
      linkedKodeUnik: json['linkedKodeUnik']?.toString(),
      createdAt: _timestampFromJson(json['createdAt']),
      totalBiaya: (json['totalBiaya'] is num)
          ? (json['totalBiaya'] as num).toInt()
          : int.tryParse(json['totalBiaya']?.toString() ?? ''),
      metodePembayaran: json['metodePembayaran']?.toString(),
      statusPembayaran: json['statusPembayaran']?.toString(),
      catatanPerbaikan: json['catatanPerbaikan']?.toString(),
      isArchived: json['isArchived'] == true,
    );
  }

    Map<String, dynamic> toJson() => _$GoServiceModelToJson(this);

  static DateTime? _timestampFromJson(dynamic timestamp) {
    if (timestamp is Timestamp) return timestamp.toDate();
    if (timestamp is String) return DateTime.tryParse(timestamp);
    return null;
  }

  static dynamic _timestampToJson(DateTime? date) =>
      date != null ? Timestamp.fromDate(date) : FieldValue.serverTimestamp();
}