import 'package:app/domain/entities/user/user.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

/// The server sends the id as a number.
String? _idFromJson(Object? value) => value?.toString();

@JsonSerializable()
class UserModel {
  @JsonKey(name: 'user_id', fromJson: _idFromJson)
  String? userId;
  String? email;
  String? password;
  String? phoneNumber;
  String? fullName;
  String? dateOfBirth;
  String? role;
  String? avatar;
  String? accessToken;
  String? refreshToken;
  @JsonKey(defaultValue: false)
  bool hasSetupSpendingConfig;
  String? accountTier;

  /// ISO-8601 UTC, only for a trial account.
  String? trialEndsAt;

  UserModel({
    this.userId,
    this.email,
    this.password,
    this.phoneNumber,
    this.fullName,
    this.dateOfBirth,
    this.role,
    this.avatar,
    this.accessToken,
    this.refreshToken,
    required this.hasSetupSpendingConfig,
    this.accountTier,
    this.trialEndsAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  User toEntity() {
    return User(
      userId: userId ?? "",
      email: email ?? "",
      password: password ?? "",
      phoneNumber: phoneNumber ?? '',
      fullName: fullName ?? "",
      role: role ?? '',
      dateOfBirth: dateOfBirth ?? "",
      avatar: avatar ?? "",
      accessToken: accessToken ?? "",
      refreshToken: refreshToken ?? "",
      hasSetupSpendingConfig: hasSetupSpendingConfig,
      accountTier: accountTier ?? '',
      trialEndsAt: DateTime.tryParse(trialEndsAt ?? ''),
    );
  }
}
