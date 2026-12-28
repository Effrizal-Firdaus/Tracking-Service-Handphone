// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'go_service_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GoServiceModel _$GoServiceModelFromJson(Map<String, dynamic> json) =>
    GoServiceModel(
      id: json['id'] as String?,
      kodeAntrian: json['kodeAntrian'] as String?,
      namaLengkap: json['namaLengkap'] as String,
      email: json['email'] as String,
      noHp: json['noHp'] as String,
      modelHp: json['modelHp'] as String,
      keluhan: json['keluhan'] as String,
      alamatLengkap: json['alamatLengkap'] as String,
      statusPesanan: json['statusPesanan'] as String? ?? 'menunggu',
      linkedKodeUnik: json['linkedKodeUnik'] as String?,
      createdAt: GoServiceModel._timestampFromJson(json['createdAt']),
      totalBiaya: (json['totalBiaya'] as num?)?.toInt(),
      metodePembayaran: json['metodePembayaran'] as String?,
      statusPembayaran: json['statusPembayaran'] as String?,
      catatanPerbaikan: json['catatanPerbaikan'] as String?,
      isArchived: json['isArchived'] as bool? ?? false,
    );

Map<String, dynamic> _$GoServiceModelToJson(GoServiceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kodeAntrian': instance.kodeAntrian,
      'namaLengkap': instance.namaLengkap,
      'email': instance.email,
      'noHp': instance.noHp,
      'modelHp': instance.modelHp,
      'keluhan': instance.keluhan,
      'alamatLengkap': instance.alamatLengkap,
      'statusPesanan': instance.statusPesanan,
      'linkedKodeUnik': instance.linkedKodeUnik,
      'totalBiaya': instance.totalBiaya,
      'metodePembayaran': instance.metodePembayaran,
      'statusPembayaran': instance.statusPembayaran,
      'catatanPerbaikan': instance.catatanPerbaikan,
      'isArchived': instance.isArchived,
      'createdAt': GoServiceModel._timestampToJson(instance.createdAt),
    };
