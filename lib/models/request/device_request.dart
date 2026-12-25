import 'package:json_annotation/json_annotation.dart';

part 'device_request.g.dart';

/// Body of `/auth/trial`.
@JsonSerializable(createFactory: false)
class TrialRequest {
  final String deviceId;
  final String platform;
  final String deviceName;

  const TrialRequest({
    required this.deviceId,
    required this.platform,
    required this.deviceName,
  });

  Map<String, dynamic> toJson() => _$TrialRequestToJson(this);
}

/// Body of `/devices`.
@JsonSerializable(createFactory: false)
class DeviceTokenRequest {
  final String fcmToken;
  final String platform;
  final String deviceName;

  const DeviceTokenRequest({
    required this.fcmToken,
    required this.platform,
    required this.deviceName,
  });

  Map<String, dynamic> toJson() => _$DeviceTokenRequestToJson(this);
}
