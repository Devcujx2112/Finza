import 'package:app/domain/entities/user/user.dart';
import 'package:app/domain/repositories/signup_repository.dart';
import 'package:app/models/request/register_request.dart';

class SignupUsecase {
  SignupUsecase(this._signupRepository);

  final SignupRepository _signupRepository;

  Future<void> sendRegisterOtp(String email) =>
      _signupRepository.sendRegisterOtp(email);

  Future<void> register(RegisterRequest request) =>
      _signupRepository.register(request);

  Future<User?> upgradeTrial(RegisterRequest request) =>
      _signupRepository.upgradeTrial(request);

  Future<void> discardTrial() => _signupRepository.discardTrial();

  Future<void> forgotPassword(String email) =>
      _signupRepository.forgotPassword(email);

  Future<String> verifyOtp(String email, String otp) =>
      _signupRepository.verifyOtp(email, otp);

  Future<void> changePassword(String resetToken, String password) =>
      _signupRepository.changePassword(resetToken, password);
}
