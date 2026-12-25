import 'package:app/src/data/network/api_path.dart';

class StatusConstant {
  static const int homeId = 0;
  static const int scheduleId = 1;
  static const int budgetId = 2;
  static const int profileId = 3;
}

class ConstantsScreenSize {
  /// Tablet landscape
  static const double kTabletDesignWidthLandscape = 1366;
  static const double kTabletDesignHeightLandscape = 1024;

  /// Tablet poitrait
  static const double kTabletDesignWidthPoitrait = 1024;
  static const double kTabletDesignHeightPoitrait = 1366;

  /// Phone landscape
  static const double kPhoneDesignWidthLandscape = 844;
  static const double kPhoneDesignHeightLandscape = 390;

  /// Phone poitrait
  static const double kPhoneDesignWidthPoitrait = 390;
  static const double kPhoneDesignHeightPoitrait = 844;

  static const int kPageSize = 20;
}

class ConstantsFontSize {}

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
