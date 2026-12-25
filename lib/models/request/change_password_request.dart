import 'package:json_annotation/json_annotation.dart';

part 'change_password_request.g.dart';

@JsonSerializable(createFactory: false)
class ChangePasswordRequest {
  final String resetToken;
  final String password;

  const ChangePasswordRequest({
    required this.resetToken,
    required this.password,
  });

  Map<String, dynamic> toJson() => _$ChangePasswordRequestToJson(this);
}
