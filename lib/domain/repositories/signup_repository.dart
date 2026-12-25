import 'package:app/domain/entities/user/user.dart';
import 'package:app/models/request/register_request.dart';

abstract class SignupRepository {
  Future<void> sendRegisterOtp(String email);
  Future<void> register(RegisterRequest request);

  /// Writes the sign-up into the signed-in trial account.
  Future<User?> upgradeTrial(RegisterRequest request);

  /// Deletes the trial account and its data on the server.
  Future<void> discardTrial();

  Future<void> forgotPassword(String email);

  /// Returns the token that allows the password to be changed.
  Future<String> verifyOtp(String email, String otp);
  Future<void> changePassword(String resetToken, String password);
}
