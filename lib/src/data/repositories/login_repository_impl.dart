import 'package:app/domain/entities/user/user.dart';
import 'package:app/domain/repositories/login_repository.dart';
import 'package:app/models/request/device_request.dart';
import 'package:app/models/request/login_request.dart';
import 'package:app/models/request/social_login_request.dart';
import 'package:app/models/user/user_model.dart';
import 'package:app/src/data/base_response/base_response_data.dart';
import 'package:app/src/data/local/device_info.dart';
import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/data/network/services/auth_service.dart';
import 'package:app/src/data/network/session_manager.dart';
import 'package:app/src/data/repositories/api_call.dart';
import 'package:get/get.dart';

class LoginRepositoryImpl extends LoginRepository {
  AuthService get _service => Get.find<AuthService>();

  @override
  Future<User?> login(String identifier, String password) async {
    final device = await DeviceInfo.read();
    return _startSession(
      await apiCall(
        () => _service.login(
          LoginRequest(
            identifier: identifier,
            password: password,
            deviceId: device.deviceId,
            platform: device.platform,
            deviceName: device.deviceName,
          ),
        ),
      ),
    );
  }

  @override
  Future<User?> loginWithSocial(
    SocialCredential credential, {
    String? trialAction,
  }) async {
    final device = await DeviceInfo.read();
    final token = trialAction == null
        ? null
        : await SecureTokenStorage.instance.getAccessToken();
    return _startSession(
      await apiCall(
        () => _service.loginSocial(
          SocialLoginRequest(
            provider: credential.provider.name.toUpperCase(),
            idToken: credential.idToken,
            accessToken: credential.accessToken,
            fullName: credential.fullName,
            trialAction: trialAction,
            deviceId: device.deviceId,
            platform: device.platform,
            deviceName: device.deviceName,
          ),
          token == null ? null : 'Bearer $token',
        ),
      ),
    );
  }

  @override
  Future<User?> trialAccount() async {
    final device = await DeviceInfo.read();
    return _startSession(
      await apiCall(
        () => _service.trialAccount(
          TrialRequest(
            deviceId: device.deviceId,
            platform: device.platform,
            deviceName: device.deviceName,
          ),
        ),
      ),
    );
  }

  Future<User?> _startSession(BaseResponseData<UserModel> response) async {
    final model = response.data;
    if (model == null) return null;
    await SessionManager.instance.start(model);
    return model.toEntity();
  }
}
