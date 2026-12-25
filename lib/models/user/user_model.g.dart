// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  userId: _idFromJson(json['user_id']),
  email: json['email'] as String?,
  password: json['password'] as String?,
  phoneNumber: json['phoneNumber'] as String?,
  fullName: json['fullName'] as String?,
  dateOfBirth: json['dateOfBirth'] as String?,
  role: json['role'] as String?,
  avatar: json['avatar'] as String?,
  accessToken: json['accessToken'] as String?,
  refreshToken: json['refreshToken'] as String?,
  hasSetupSpendingConfig: json['hasSetupSpendingConfig'] as bool? ?? false,
  accountTier: json['accountTier'] as String?,
  trialEndsAt: json['trialEndsAt'] as String?,
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'user_id': instance.userId,
  'email': instance.email,
  'password': instance.password,
  'phoneNumber': instance.phoneNumber,
  'fullName': instance.fullName,
  'dateOfBirth': instance.dateOfBirth,
  'role': instance.role,
  'avatar': instance.avatar,
  'accessToken': instance.accessToken,
  'refreshToken': instance.refreshToken,
  'hasSetupSpendingConfig': instance.hasSetupSpendingConfig,
  'accountTier': instance.accountTier,
  'trialEndsAt': instance.trialEndsAt,
};
