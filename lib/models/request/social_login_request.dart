import 'package:json_annotation/json_annotation.dart';

part 'social_login_request.g.dart';

/// Turns the trial account in place, or gives it up for an existing account.
class TrialAction {
  const TrialAction._();

  static const String keep = 'KEEP';
  static const String discardConfirmed = 'DISCARD_CONFIRMED';
}

@JsonSerializable(createFactory: false, includeIfNull: false)
class SocialLoginRequest {
  final String provider;
  final String? idToken;
  final String? accessToken;
  final String? fullName;
  final String deviceId;
  final String platform;
  final String deviceName;
  final String? trialAction;

  const SocialLoginRequest({
    required this.provider,
    required this.deviceId,
    required this.platform,
    required this.deviceName,
    this.idToken,
    this.accessToken,
    this.fullName,
    this.trialAction,
  });

  Map<String, dynamic> toJson() => _$SocialLoginRequestToJson(this);
}
