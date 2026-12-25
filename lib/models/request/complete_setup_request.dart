import 'package:app/models/onboarding/setup_user_budget_request_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'complete_setup_request.g.dart';

/// Body of `/onboarding/complete`: the configuration and the budget lines in
/// one call.
@JsonSerializable(createFactory: false, explicitToJson: true)
class CompleteSetupRequest {
  final String spendingMethod;
  final int? dayStarted;
  final bool isLastDayOfMonth;
  final int? totalInCome;
  final int? monthlySaving;
  final String? countryCode;
  final int? openingBalance;
  final List<SetupUserBudgetRequestModel> budgets;

  const CompleteSetupRequest({
    required this.spendingMethod,
    required this.dayStarted,
    required this.isLastDayOfMonth,
    this.totalInCome,
    this.monthlySaving,
    this.countryCode,
    this.openingBalance,
    this.budgets = const <SetupUserBudgetRequestModel>[],
  });

  Map<String, dynamic> toJson() => _$CompleteSetupRequestToJson(this);
}
