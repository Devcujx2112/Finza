import 'package:json_annotation/json_annotation.dart';

part 'social_login_request.g.dart';

@JsonSerializable(createFactory: false)
class SocialLoginRequest {
  final String provider;
  @JsonKey(includeIfNull: false)
  final String? idToken;
  @JsonKey(includeIfNull: false)
  final String? accessToken;

  const SocialLoginRequest({
    required this.provider,
    this.idToken,
    this.accessToken,
  });

  Map<String, dynamic> toJson() => _$SocialLoginRequestToJson(this);
}
