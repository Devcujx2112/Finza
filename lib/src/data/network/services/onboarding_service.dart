import 'package:app/models/request/complete_setup_request.dart';
import 'package:app/src/data/base_response/base_response_data.dart';
import 'package:app/src/data/network/api_path.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'onboarding_service.g.dart';

@RestApi()
abstract class OnboardingService {
  factory OnboardingService(Dio dio, {String? baseUrl}) = _OnboardingService;

  @POST(ApiPath.completeSetup)
  Future<BaseResponseData<dynamic>> complete(
    @Body() CompleteSetupRequest body,
  );
}
