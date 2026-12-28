// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  uid: json['uid'] as String,
  nama: json['nama'] as String,
  email: json['email'] as String,
  role: json['role'] as String,
  fcmToken: json['fcmToken'] as String?,
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'uid': instance.uid,
  'nama': instance.nama,
  'email': instance.email,
  'role': instance.role,
  'fcmToken': instance.fcmToken,
};
