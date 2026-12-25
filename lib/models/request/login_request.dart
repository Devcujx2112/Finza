import 'package:json_annotation/json_annotation.dart';

part 'login_request.g.dart';

@JsonSerializable(createFactory: false)
class LoginRequest {
  /// An email, or a phone number as +84…
  final String identifier;
  final String password;
  final String deviceId;
  final String platform;
  final String deviceName;

  const LoginRequest({
    required this.identifier,
    required this.password,
    required this.deviceId,
    required this.platform,
    required this.deviceName,
  });

  Map<String, dynamic> toJson() => _$LoginRequestToJson(this);
}
