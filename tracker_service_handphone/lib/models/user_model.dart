import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final String uid;
  final String nama;
  final String email;
  final String role; // 'admin' atau 'teknisi'
  final String? fcmToken;

  UserModel({
    required this.uid,
    required this.nama,
    required this.email,
    required this.role,
    this.fcmToken,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}