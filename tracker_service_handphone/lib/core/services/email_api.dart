import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'email_request.dart';
part 'email_api.g.dart';

@RestApi(baseUrl: 'https://api.emailjs.com/api/v1.0')
abstract class EmailApi {
  factory EmailApi(Dio dio, {String? baseUrl}) = _EmailApi;

  @POST('/email/send')
  @DioResponseType(ResponseType.plain)
  Future<String> kirim(@Body() EmailRequest body);
}