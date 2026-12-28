import 'package:json_annotation/json_annotation.dart';
part 'email_request.g.dart';

@JsonSerializable()
class EmailRequest {
  @JsonKey(name: 'service_id')
  final String serviceId;
  @JsonKey(name: 'template_id')
  final String templateId;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'template_params')
  final Map<String, dynamic> templateParams;

  EmailRequest({
    required this.serviceId,
    required this.templateId,
    required this.userId,
    required this.templateParams,
  });

  factory EmailRequest.fromJson(Map<String, dynamic> json) =>
      _$EmailRequestFromJson(json);
  Map<String, dynamic> toJson() => _$EmailRequestToJson(this);
}