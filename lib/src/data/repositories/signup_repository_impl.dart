import 'package:app/domain/entities/user/user.dart';
import 'package:app/domain/repositories/signup_repository.dart';
import 'package:app/models/request/change_password_request.dart';
import 'package:app/models/request/register_request.dart';
import 'package:app/models/request/send_otp_request.dart';
import 'package:app/models/request/send_register_otp_request.dart';
import 'package:app/models/request/verify_otp_request.dart';
import 'package:app/src/core/error/error_handle.dart';
import 'package:app/src/data/network/services/auth_service.dart';
import 'package:app/src/data/network/session_manager.dart';
import 'package:app/src/data/repositories/api_call.dart';
import 'package:get/get.dart';

class SignupRepositoryImpl extends SignupRepository {
  AuthService get _service => Get.find<AuthService>();

  @override
  Future<void> sendRegisterOtp(String email) => apiCall(
    () => _service.sendRegisterOtp(SendRegisterOtpRequest(email: email)),
  );

  @override
  Future<void> register(RegisterRequest request) =>
      apiCall(() => _service.register(request));

  @override
  Future<User?> upgradeTrial(RegisterRequest request) async {
    final response = await apiCall(() => _service.upgradeTrial(request));
    final model = response.data;
    if (model == null) return null;
    await SessionManager.instance.start(model);
    return model.toEntity();
  }

  @override
  Future<void> discardTrial() => apiCall(() => _service.discardTrial());

  @override
  Future<void> forgotPassword(String email) =>
      apiCall(() => _service.sendOtp(SendOtpRequest(email: email)));

  @override
  Future<String> verifyOtp(String email, String otp) async {
    final response = await apiCall(
      () => _service.verifyOtp(VerifyOtpRequest(email: email, otp: otp)),
    );
    final token = response.data?.resetToken;
    if (token == null || token.isEmpty) {
      throw ErrorHandler.business(0, null);
    }
    return token;
  }

  @override
  Future<void> changePassword(String resetToken, String password) => apiCall(
    () => _service.changePassword(
      ChangePasswordRequest(resetToken: resetToken, password: password),
    ),
  );
}
