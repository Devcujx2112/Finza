import 'package:app/domain/entities/user/user.dart';

enum SocialProvider { google, facebook, apple }

/// What a provider handed back once the user approved.
class SocialCredential {
  const SocialCredential({
    required this.provider,
    this.idToken,
    this.accessToken,
    this.fullName,
  });

  final SocialProvider provider;
  final String? idToken;
  final String? accessToken;
  final String? fullName;
}

abstract class LoginRepository {
  Future<User?> login(String identifier, String password);

  /// [trialAction] is only given when the signed-in trial account is being
  /// turned into, or given up for, a social account.
  Future<User?> loginWithSocial(
    SocialCredential credential, {
    String? trialAction,
  });

  Future<User?> trialAccount();
}
