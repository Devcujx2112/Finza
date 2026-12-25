import 'package:app/models/request/change_password_request.dart';
import 'package:app/models/request/device_request.dart';
import 'package:app/models/request/login_request.dart';
import 'package:app/models/request/refresh_token_request.dart';
import 'package:app/models/request/register_request.dart';
import 'package:app/models/request/send_otp_request.dart';
import 'package:app/models/request/send_register_otp_request.dart';
import 'package:app/models/request/social_login_request.dart';
import 'package:app/models/request/verify_otp_request.dart';
import 'package:app/models/response/reset_token_model.dart';
import 'package:app/models/user/user_model.dart';
import 'package:app/src/data/base_response/base_response_data.dart';
import 'package:app/src/data/network/api_path.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'auth_service.g.dart';

@RestApi()
abstract class AuthService {
  factory AuthService(Dio dio, {String? baseUrl}) = _AuthService;

  @POST(ApiPath.login)
  Future<BaseResponseData<UserModel>> login(@Body() LoginRequest body);

  /// [authorization] is only set when the request acts on the trial account.
  @POST(ApiPath.loginSocialMedia)
  Future<BaseResponseData<UserModel>> loginSocial(
    @Body() SocialLoginRequest body,
    @Header('Authorization') String? authorization,
  );

  @POST(ApiPath.trialAccount)
  Future<BaseResponseData<UserModel>> trialAccount(@Body() TrialRequest body);

  /// With the raw response, so the body of a refusal can be read.
  @POST(ApiPath.refreshToken)
  Future<HttpResponse<BaseResponseData<UserModel>>> refreshToken(
    @Body() RefreshTokenRequest body,
  );

  @POST(ApiPath.registerSendOtp)
  Future<BaseResponseData<dynamic>> sendRegisterOtp(
    @Body() SendRegisterOtpRequest body,
  );

  @POST(ApiPath.register)
  Future<BaseResponseData<UserModel>> register(@Body() RegisterRequest body);

  @POST(ApiPath.upgradeTrial)
  Future<BaseResponseData<UserModel>> upgradeTrial(
    @Body() RegisterRequest body,
  );

  @POST(ApiPath.discardTrial)
  Future<BaseResponseData<dynamic>> discardTrial();

  @POST(ApiPath.sendOtp)
  Future<BaseResponseData<dynamic>> sendOtp(@Body() SendOtpRequest body);

  @POST(ApiPath.verifyOtp)
  Future<BaseResponseData<ResetTokenModel>> verifyOtp(
    @Body() VerifyOtpRequest body,
  );

  @POST(ApiPath.changePassword)
  Future<BaseResponseData<dynamic>> changePassword(
    @Body() ChangePasswordRequest body,
  );

  /// "Đúng là tôi": ends the other device's 15-minute dispute window.
  @POST(ApiPath.sessionConfirm)
  Future<BaseResponseData<dynamic>> confirmSession(
    @Body() RefreshTokenRequest body,
  );
}
