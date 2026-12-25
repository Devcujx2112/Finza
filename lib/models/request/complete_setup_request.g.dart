// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'complete_setup_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$CompleteSetupRequestToJson(
  CompleteSetupRequest instance,
) => <String, dynamic>{
  'spendingMethod': instance.spendingMethod,
  'dayStarted': instance.dayStarted,
  'isLastDayOfMonth': instance.isLastDayOfMonth,
  'totalInCome': instance.totalInCome,
  'monthlySaving': instance.monthlySaving,
  'countryCode': instance.countryCode,
  'openingBalance': instance.openingBalance,
  'budgets': instance.budgets.map((e) => e.toJson()).toList(),
};
