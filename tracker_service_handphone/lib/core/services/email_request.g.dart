// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'email_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmailRequest _$EmailRequestFromJson(Map<String, dynamic> json) => EmailRequest(
  serviceId: json['service_id'] as String,
  templateId: json['template_id'] as String,
  userId: json['user_id'] as String,
  templateParams: json['template_params'] as Map<String, dynamic>,
);

Map<String, dynamic> _$EmailRequestToJson(EmailRequest instance) =>
    <String, dynamic>{
      'service_id': instance.serviceId,
      'template_id': instance.templateId,
      'user_id': instance.userId,
      'template_params': instance.templateParams,
    };
