import 'dart:async';

import 'package:app/models/user/user_model.dart';
import 'package:app/router/app_navigation.dart';
import 'package:app/router/router_name.dart';
import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/feature/auth/session/session_dispute_sheet.dart';
import 'package:app/src/feature/auth/session/session_replaced_sheet.dart';
import 'package:app/src/feature/main_controller/main_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

enum SessionEndReason {
  /// The account signed in on another device, and the 15-minute window to
  /// dispute it (if there was one) is already over.
  replaced,

  /// The refresh token is no longer accepted.
  rejected,

  /// This device's owner confirmed the other sign-in themselves ("Yes, it
  /// was me"): no need for the `replaced` sheet, just back to sign-in.
  confirmed,

  /// The owner chose "Log out" themselves.
  loggedOut,
}

/// Shows the dispute sheet; completes when it is closed, however that
/// happens, so the manager knows when it may show another one.
typedef DisputeShower =
    Future<void> Function({
      String? deviceName,
      DateTime? time,
      DateTime? disputeUntil,
      required String verifyBy,
    });

/// Owns the start and the end of the signed-in session. A session ends once,
/// however many requests or pushes report it.
class SessionManager {
  SessionManager({
    TokenStorage? storage,
    Future<void> Function()? goToLogin,
    void Function(String? deviceName, DateTime? time)? showReplaced,
    DisputeShower? showDispute,
    DateTime Function()? clock,
  }) : _storage = storage ?? SecureTokenStorage.instance,
       _goToLogin = goToLogin ?? _defaultGoToLogin,
       _showReplaced = showReplaced ?? showSessionReplacedSheet,
       _showDispute = showDispute ?? showSessionDisputeSheet,
       _clock = clock ?? DateTime.now;

  static SessionManager instance = SessionManager();

  final TokenStorage _storage;
  final Future<void> Function() _goToLogin;
  final void Function(String? deviceName, DateTime? time) _showReplaced;
  final DisputeShower _showDispute;
  final DateTime Function() _clock;

  bool _ended = false;

  /// A dispute sheet is already up: a second report (another push, another
  /// failed request) must not stack a second one on top of it.
  bool _disputeOpen = false;

  /// Stores what a sign-in, sign-up or upgrade returned.
  Future<void> start(UserModel user) async {
    await _storage.saveAccessToken(user.accessToken ?? '');
    await _storage.saveRefreshToken(user.refreshToken ?? '');
    await _storage.saveUserId(user.userId ?? '');
    await _storage.saveAccountTier(user.accountTier ?? '');
    await _storage.saveTrialEndsAt(
      DateTime.tryParse(user.trialEndsAt ?? ''),
    );
    await _storage.saveSetupDone(user.hasSetupSpendingConfig);
    await _storage.saveSignedInAt(_clock());
    if (user.email != null && user.email!.isNotEmpty) {
      await _storage.saveAccountEmail(user.email!);
    }
    _ended = false;
    _disputeOpen = false;
  }

  Future<void> end(
    SessionEndReason reason, {
    String? deviceName,
    DateTime? time,
  }) async {
    if (_ended) return;
    _ended = true;
    _disputeOpen = false;
    await _storage.clearTokens();
    if (Get.isRegistered<MainController>()) {
      Get.find<MainController>().markLoggedOut();
    }
    await _goToLogin();
    if (reason == SessionEndReason.replaced) {
      _showReplaced(deviceName, time);
    }
  }

  /// "Yes, it was me": the dispute is over, so the device just signs out,
  /// without the `replaced` sheet (the owner already knows what happened).
  Future<void> endConfirmed() => end(SessionEndReason.confirmed);

  /// The owner tapped "Log out" in Settings.
  Future<void> logout() => end(SessionEndReason.loggedOut);

  /// A `SESSION_REPLACED` report, from a response body, a refreshed push
  /// check, or a refresh-token body. Ignored when nobody is signed in, or
  /// when it is older than the current sign-in (an old notification tapped
  /// late). While `canDispute` is true the token is kept and the dispute
  /// sheet is shown instead of ending the session.
  Future<void> endReplaced(Object? data) async {
    final token = await _storage.getAccessToken();
    if (token == null || token.isEmpty) return;
    final map = data is Map ? data : const <Object?, Object?>{};
    final time = DateTime.tryParse('${map['time'] ?? ''}');
    final signedInAt = await _storage.getSignedInAt();
    // A minute of slack for clocks that disagree.
    if (time != null &&
        signedInAt != null &&
        time.isBefore(signedInAt.subtract(const Duration(minutes: 1)))) {
      return;
    }
    final deviceName = map['deviceName'] as String?;
    if (map['canDispute'] == true) {
      if (_disputeOpen) return;
      _disputeOpen = true;
      unawaited(
        _showDispute(
          deviceName: deviceName,
          time: time?.toLocal(),
          disputeUntil: DateTime.tryParse(
            '${map['disputeUntil'] ?? ''}',
          )?.toLocal(),
          verifyBy: map['verifyBy'] as String? ?? 'PASSWORD',
        ).whenComplete(() => _disputeOpen = false),
      );
      return;
    }
    // Either there never was a dispute window, or it just ran out while the
    // sheet was open: either way, this is now the ordinary "replaced" case.
    _disputeOpen = false;
    await end(
      SessionEndReason.replaced,
      deviceName: deviceName,
      time: time?.toLocal(),
    );
  }

  static Future<void> _defaultGoToLogin() async {
    if (Get.currentRoute == RouterName.login) return;
    openLogin();
    await WidgetsBinding.instance.endOfFrame;
  }
}
