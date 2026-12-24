import 'package:app/models/request/register_request.dart';
import 'package:app/models/request/send_otp_request.dart';
import 'package:app/models/request/verify_otp_request.dart';
import 'package:app/models/request/change_password_request.dart';
import 'package:app/domain/entities/user/user.dart';
import 'package:app/domain/repositories/signup_repository.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/core/error/error_handle.dart';
import 'package:app/src/data/network/services/auth_service.dart';
import 'package:get/get.dart';

class SignupRepositoryImpl extends SignupRepository {
  @override
  Future<User?> register(User user) async {
    try {
      final request = RegisterRequest(
        email: user.email,
        password: user.password,
        fullName: user.fullName,
        phoneNumber: user.phoneNumber,
        dateOfBirth: user.dateOfBirth,
      );

      final response = await Get.find<AuthService>().register(request);

      if (response.isSuccess) {
        return response.data?.toEntity();
      }

      throw AppException(
        statusCode: response.statusCode,
        message: response.message,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  @override
  Future<bool?> forgotPassword(String? email) async {
    try {
      final request = SendOtpRequest(email: email);

      final response = await Get.find<AuthService>().sendOtp(request);

      if (response.isSuccess) {
        return true;
      }
      throw AppException(
        statusCode: response.statusCode,
        message: response.message,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool?> verifyOtp(String? email, String? otp) async {
    try {
      final request = VerifyOtpRequest(email: email, otp: otp);

      final response = await Get.find<AuthService>().verifyOtp(request);

      if (response.isSuccess) {
        return true;
      }
      throw AppException(
        statusCode: response.statusCode,
        message: response.message,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> changePassword(String? email, String? password) async {
    try {
      final request = ChangePasswordRequest(email: email, password: password);
      final response = await Get.find<AuthService>().changePassword(request);
      return response.isSuccess;
    } on AppException {
      rethrow;
    } catch (e) {
      return false;
    }
  }
}
