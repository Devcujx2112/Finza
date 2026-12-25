import 'package:json_annotation/json_annotation.dart';

part 'send_register_otp_request.g.dart';

@JsonSerializable(createFactory: false)
class SendRegisterOtpRequest {
  final String email;

  const SendRegisterOtpRequest({required this.email});

  Map<String, dynamic> toJson() => _$SendRegisterOtpRequestToJson(this);
}
