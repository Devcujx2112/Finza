import 'package:app/models/onboarding/spending_config_model.dart';
import 'package:app/models/onboarding/setup_user_budget_request_model.dart';
import 'package:app/src/data/base_response/base_response_data.dart';
import 'package:app/src/data/network/api_path.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'onboarding_service.g.dart';

@RestApi()
abstract class OnboardingService {
  factory OnboardingService(Dio dio, {String? baseUrl}) = _OnboardingService;

  @POST(ApiPath.saveBudget)
  Future<BaseResponseData<dynamic>> saveBudget(
    @Body() List<SetupUserBudgetRequestModel> body,
  );

  @POST(ApiPath.saveSpendingConfig)
  Future<BaseResponseData<dynamic>> saveSpendingConfig(
    @Body() SpendingConfigModel body,
  );
}
