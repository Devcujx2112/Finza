import 'package:json_annotation/json_annotation.dart';

part 'verify_otp_request.g.dart';

@JsonSerializable(createFactory: false)
class VerifyOtpRequest {
  final String? email;
  final String? otp;

  const VerifyOtpRequest({this.email, this.otp});

  Map<String, dynamic> toJson() => _$VerifyOtpRequestToJson(this);
}
