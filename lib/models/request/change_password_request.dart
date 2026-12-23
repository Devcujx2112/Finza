import 'package:json_annotation/json_annotation.dart';

part 'change_password_request.g.dart';

@JsonSerializable(createFactory: false)
class ChangePasswordRequest {
  final String? email;
  final String? password;

  const ChangePasswordRequest({this.email, this.password});

  Map<String, dynamic> toJson() => _$ChangePasswordRequestToJson(this);
}
