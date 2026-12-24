import 'package:json_annotation/json_annotation.dart';

part 'send_otp_request.g.dart';

@JsonSerializable(createFactory: false)
class SendOtpRequest {
  final String? email;

  const SendOtpRequest({this.email});

  Map<String, dynamic> toJson() => _$SendOtpRequestToJson(this);
}
