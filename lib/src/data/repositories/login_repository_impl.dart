import 'package:app/models/request/login_request.dart';
import 'package:app/models/request/social_login_request.dart';
import 'package:app/domain/entities/user/user.dart';
import 'package:app/domain/repositories/login_repository.dart';
import 'package:app/models/user/user_model.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/core/error/error_handle.dart';
import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/data/base_response/base_response_data.dart';
import 'package:app/src/data/network/services/auth_service.dart';
import 'package:get/get.dart';

class LoginRepositoryImpl extends LoginRepository {
  @override
  Future<User?> login(String email, String password) async {
    try {
      final request = LoginRequest(email: email, password: password);

      return await _startSession(await Get.find<AuthService>().login(request));
    } on AppException {
      rethrow;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  @override
  Future<User?> loginWithGoogle({
    required String provider,
    required String idToken,
  }) async {
    try {
      final request = SocialLoginRequest(provider: provider, idToken: idToken);

      return await _startSession(
        await Get.find<AuthService>().loginSocial(request),
      );
    } on AppException {
      rethrow;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  @override
  Future<User?> loginWithFacebook({
    required String provider,
    required String accessToken,
  }) async {
    try {
      final request = SocialLoginRequest(
        provider: provider,
        accessToken: accessToken,
      );

      return await _startSession(
        await Get.find<AuthService>().loginSocial(request),
      );
    } on AppException {
      rethrow;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  @override
  Future<User?> loginWithApple({
    required String provider,
    required String idToken,
  }) async {
    try {
      final request = SocialLoginRequest(provider: provider, idToken: idToken);

      return await _startSession(
        await Get.find<AuthService>().loginSocial(request),
      );
    } on AppException {
      rethrow;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  @override
  Future<User?> trialAccount() async {
    try {
      return await _startSession(await Get.find<AuthService>().trialAccount());
    } on AppException {
      rethrow;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<User?> _startSession(BaseResponseData<UserModel> response) async {
    if (!response.isSuccess) {
      throw AppException(
        statusCode: response.statusCode,
        message: response.message,
      );
    }
    await SecureTokenStorage.instance.saveAccessToken(
      response.data?.accessToken ?? "",
    );
    await SecureTokenStorage.instance.saveRefreshToken(
      response.data?.refreshToken ?? "",
    );
    return response.data?.toEntity();
  }
}
