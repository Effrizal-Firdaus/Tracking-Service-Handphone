import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

part 'service_ticket_model.g.dart';

@JsonSerializable()
class ServiceTicketModel {
  final String kodeUnik;
  final String namaPelanggan;
  final String emailPelanggan;
  final String noHp;
  final String alamat;
  final String modelHp;
  final String keluhanAwal;
  final String detailKerusakan;
  final List<String> komponenDiganti;
  final int rincianBiaya;
  final int estimasiHari;

  // Bukti Pengecekan (Tahap 2)
  final String? fotoBuktiPengecekan;

  // Bukti Selesai (Tahap 5 -> 6)
  final String? fotoBuktiSelesai;
  final String? catatanSelesai;
  final List<String> checklistQc;

  // Tahap 1 s/d 7
  final int statusStep;
  final bool isArchived;
  final String statusLabel;

  // Keputusan Tahap 3: 'pending', 'setuju', 'tidak_setuju'
  final String persetujuanPerbaikan;

  // Status Validasi QRIS Tahap 6: 'belum_bayar', 'menunggu_verifikasi', 'tidak_valid', 'lunas'
  final String statusPembayaran;

  // Pilihan setelah pembayaran valid: 'diantar' atau 'diambil'
  final String? metodePengambilan;
  final String? statusPengambilan;

  // Asal tiket: 'konter' atau 'go_service'
  final String sumberLayanan;

  final String? goServiceDocId;

  @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
  final DateTime? updatedAt;

  ServiceTicketModel({
    required this.kodeUnik,
    required this.namaPelanggan,
    required this.emailPelanggan,
    required this.noHp,
    required this.alamat,
    required this.modelHp,
    required this.keluhanAwal,
    this.detailKerusakan = '-',
    this.komponenDiganti = const [],
    this.rincianBiaya = 0,
    this.estimasiHari = 0,
    this.fotoBuktiPengecekan,
    this.fotoBuktiSelesai,
    this.catatanSelesai,
    this.checklistQc = const [],
    this.statusStep = 1,
    this.statusLabel = 'Dalam Antrian',
    this.persetujuanPerbaikan = 'pending',
    this.statusPembayaran = 'belum_bayar',
    this.metodePengambilan,
    this.statusPengambilan,
    this.sumberLayanan = 'konter',
    this.goServiceDocId,
    this.updatedAt,
    this.isArchived = false,
  });

  factory ServiceTicketModel.fromJson(Map<String, dynamic> json) =>
      _$ServiceTicketModelFromJson(json);

  Map<String, dynamic> toJson() => _$ServiceTicketModelToJson(this);

  static DateTime? _timestampFromJson(dynamic timestamp) {
    if (timestamp is Timestamp) return timestamp.toDate();
    if (timestamp is String) return DateTime.tryParse(timestamp);
    return null;
  }

  static dynamic _timestampToJson(DateTime? date) =>
      date != null ? Timestamp.fromDate(date) : FieldValue.serverTimestamp();
}