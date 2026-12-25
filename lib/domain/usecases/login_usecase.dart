import 'package:app/domain/entities/user/user.dart';
import 'package:app/domain/repositories/login_repository.dart';

class LoginUsecase {
  LoginUsecase(this._loginRepository);

  final LoginRepository _loginRepository;

  Future<User?> login(String identifier, String password) =>
      _loginRepository.login(identifier, password);

  Future<User?> loginWithSocial(
    SocialCredential credential, {
    String? trialAction,
  }) => _loginRepository.loginWithSocial(credential, trialAction: trialAction);

  Future<User?> trialAccount() => _loginRepository.trialAccount();
}
