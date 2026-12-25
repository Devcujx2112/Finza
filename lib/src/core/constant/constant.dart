import 'package:app/src/data/network/api_path.dart';

class StatusConstant {
  static const int homeId = 0;
  static const int scheduleId = 1;
  static const int budgetId = 2;
  static const int profileId = 3;
}

class Constants {
  static const List<String> apiPublicPaths = [
    ApiPath.login,
    ApiPath.register,
    ApiPath.registerSendOtp,
    ApiPath.refreshToken,
    ApiPath.loginSocialMedia,
    ApiPath.trialAccount,
    ApiPath.sendOtp,
    ApiPath.verifyOtp,
    ApiPath.changePassword,
    ApiPath.sessionConfirm,
  ];

  static const String expenditureAnalysis = 'EXPENDITURE_ANALYSIS';
  static const String budgetManagement = 'BUDGET_MANAGEMENT';
  static const String fixedCost = 'FIXED_COST';
  static const String flexibleCosts = 'FLEXIBLE_COSTS';
}
