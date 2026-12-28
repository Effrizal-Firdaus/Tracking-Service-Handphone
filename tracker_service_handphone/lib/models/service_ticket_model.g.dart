// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_ticket_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServiceTicketModel _$ServiceTicketModelFromJson(Map<String, dynamic> json) =>
    ServiceTicketModel(
      kodeUnik: json['kodeUnik'] as String,
      namaPelanggan: json['namaPelanggan'] as String,
      emailPelanggan: json['emailPelanggan'] as String,
      noHp: json['noHp'] as String,
      alamat: json['alamat'] as String,
      modelHp: json['modelHp'] as String,
      keluhanAwal: json['keluhanAwal'] as String,
      detailKerusakan: json['detailKerusakan'] as String? ?? '-',
      komponenDiganti:
          (json['komponenDiganti'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      rincianBiaya: (json['rincianBiaya'] as num?)?.toInt() ?? 0,
      estimasiHari: (json['estimasiHari'] as num?)?.toInt() ?? 0,
      fotoBuktiPengecekan: json['fotoBuktiPengecekan'] as String?,
      fotoBuktiSelesai: json['fotoBuktiSelesai'] as String?,
      catatanSelesai: json['catatanSelesai'] as String?,
      checklistQc:
          (json['checklistQc'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      statusStep: (json['statusStep'] as num?)?.toInt() ?? 1,
      statusLabel: json['statusLabel'] as String? ?? 'Dalam Antrian',
      persetujuanPerbaikan:
          json['persetujuanPerbaikan'] as String? ?? 'pending',
      statusPembayaran: json['statusPembayaran'] as String? ?? 'belum_bayar',
      metodePengambilan: json['metodePengambilan'] as String?,
      statusPengambilan: json['statusPengambilan'] as String?,
      sumberLayanan: json['sumberLayanan'] as String? ?? 'konter',
      goServiceDocId: json['goServiceDocId'] as String?,
      updatedAt: ServiceTicketModel._timestampFromJson(json['updatedAt']),
      isArchived: json['isArchived'] as bool? ?? false,
    );

Map<String, dynamic> _$ServiceTicketModelToJson(ServiceTicketModel instance) =>
    <String, dynamic>{
      'kodeUnik': instance.kodeUnik,
      'namaPelanggan': instance.namaPelanggan,
      'emailPelanggan': instance.emailPelanggan,
      'noHp': instance.noHp,
      'alamat': instance.alamat,
      'modelHp': instance.modelHp,
      'keluhanAwal': instance.keluhanAwal,
      'detailKerusakan': instance.detailKerusakan,
      'komponenDiganti': instance.komponenDiganti,
      'rincianBiaya': instance.rincianBiaya,
      'estimasiHari': instance.estimasiHari,
      'fotoBuktiPengecekan': instance.fotoBuktiPengecekan,
      'fotoBuktiSelesai': instance.fotoBuktiSelesai,
      'catatanSelesai': instance.catatanSelesai,
      'checklistQc': instance.checklistQc,
      'statusStep': instance.statusStep,
      'isArchived': instance.isArchived,
      'statusLabel': instance.statusLabel,
      'persetujuanPerbaikan': instance.persetujuanPerbaikan,
      'statusPembayaran': instance.statusPembayaran,
      'metodePengambilan': instance.metodePengambilan,
      'statusPengambilan': instance.statusPengambilan,
      'sumberLayanan': instance.sumberLayanan,
      'goServiceDocId': instance.goServiceDocId,
      'updatedAt': ServiceTicketModel._timestampToJson(instance.updatedAt),
    };
