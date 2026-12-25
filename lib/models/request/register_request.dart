import 'package:json_annotation/json_annotation.dart';

part 'register_request.g.dart';

/// Body of `/auth/register` and `/auth/upgrade-trial`.
@JsonSerializable(createFactory: false)
class RegisterRequest {
  final String fullName;
  final String email;
  final String phoneNumber;

  /// yyyy-MM-dd
  final String dateOfBirth;
  final String password;
  final String otp;

  const RegisterRequest({
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.dateOfBirth,
    required this.password,
    this.otp = '',
  });

  RegisterRequest withOtp(String otp) => RegisterRequest(
    fullName: fullName,
    email: email,
    phoneNumber: phoneNumber,
    dateOfBirth: dateOfBirth,
    password: password,
    otp: otp,
  );

  Map<String, dynamic> toJson() => _$RegisterRequestToJson(this);
}
