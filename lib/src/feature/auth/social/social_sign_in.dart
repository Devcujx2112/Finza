import 'package:app/domain/repositories/login_repository.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Asks a provider's SDK for a credential.
class SocialSignIn {
  const SocialSignIn();

  static Future<void>? _googleReady;

  /// Null when the user backed out, which is not an error.
  Future<SocialCredential?> obtain(
    SocialProvider provider,
    AppLocalizations l10n,
  ) async {
    try {
      return switch (provider) {
        SocialProvider.google => await _google(l10n),
        SocialProvider.facebook => await _facebook(l10n),
        SocialProvider.apple => await _apple(l10n),
      };
    } on AppException {
      rethrow;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      debugPrint('Google sign-in failed: ${e.code}');
      throw AppException(message: l10n.errorLoginGoogle);
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return null;
      debugPrint('Apple sign-in failed: ${e.code}');
      throw AppException(message: l10n.errorLoginApple);
    } catch (e) {
      debugPrint('Social sign-in failed: ${e.runtimeType}');
      throw AppException(message: _failure(provider, l10n));
    }
  }

  String _failure(SocialProvider provider, AppLocalizations l10n) =>
      switch (provider) {
        SocialProvider.google => l10n.errorLoginGoogle,
        SocialProvider.facebook => l10n.errorLoginFacebook,
        SocialProvider.apple => l10n.errorLoginApple,
      };

  Future<SocialCredential> _google(AppLocalizations l10n) async {
    final google = GoogleSignIn.instance;
    try {
      await (_googleReady ??= google.initialize());
    } catch (_) {
      _googleReady = null;
      rethrow;
    }
    final account = await google.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) throw AppException(message: l10n.errorLoginGoogle);
    return SocialCredential(provider: SocialProvider.google, idToken: idToken);
  }

  Future<SocialCredential?> _facebook(AppLocalizations l10n) async {
    final result = await FacebookAuth.instance.login(
      permissions: ['email', 'public_profile'],
      loginTracking: LoginTracking.enabled,
    );
    if (result.status == LoginStatus.cancelled) return null;
    final token = result.accessToken;
    if (result.status != LoginStatus.success || token == null) {
      throw AppException(message: l10n.errorLoginFacebook);
    }
    return SocialCredential(
      provider: SocialProvider.facebook,
      accessToken: token.tokenString,
    );
  }

  Future<SocialCredential> _apple(AppLocalizations l10n) async {
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );
    final token = credential.identityToken;
    if (token == null || token.isEmpty) {
      throw AppException(message: l10n.errorLoginApple);
    }
    // Apple only gives the name the first time.
    final name = [
      credential.givenName,
      credential.familyName,
    ].whereType<String>().where((part) => part.isNotEmpty).join(' ');
    return SocialCredential(
      provider: SocialProvider.apple,
      idToken: token,
      fullName: name.isEmpty ? null : name,
    );
  }
}
