import 'package:app/domain/usecases/signup_usecase.dart';
import 'package:app/router/app_navigation.dart';
import 'package:app/router/router_name.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/core/widget/app_notice.dart';
import 'package:app/src/core/widget/app_sheet.dart';
import 'package:app/src/data/local/local_data.dart';
import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/data/repositories/signup_repository_impl.dart';
import 'package:app/src/feature/auth/trial_notice/trial_sheets.dart';
import 'package:app/src/feature/main_controller/main_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum TrialState {
  /// Not a trial account.
  none,
  running,

  /// A day or less left: remind, the sheet can be closed.
  endingSoon,

  /// Locked until an account is created.
  expired,
}

/// Reminds about, and locks, an ending trial. The server does the real
/// blocking; this only puts the choices in front of the user.
class TrialGuard {
  TrialGuard({TokenStorage? storage, DateTime Function()? clock})
    : _storage = storage ?? SecureTokenStorage.instance,
      clock = clock ?? DateTime.now;

  static TrialGuard instance = TrialGuard();

  final TokenStorage _storage;
  final DateTime Function() clock;

  static const Duration remindWithin = Duration(hours: 24);

  ModalBottomSheetRoute<void>? _route;
  bool _routeLocks = false;

  static TrialState stateFor(String? tier, DateTime? endsAt, DateTime now) {
    if (tier != 'TRIAL') return TrialState.none;
    if (endsAt == null) return TrialState.running;
    final left = endsAt.difference(now);
    if (left <= Duration.zero) return TrialState.expired;
    return left <= remindWithin ? TrialState.endingSoon : TrialState.running;
  }

  Future<TrialState> currentState() async {
    final token = await _storage.getAccessToken();
    if (token == null || token.isEmpty) return TrialState.none;
    return stateFor(
      await _storage.getAccountTier(),
      await _storage.getTrialEndsAt(),
      clock(),
    );
  }

  /// On launch, on return to the app and when a reminder push is opened.
  Future<void> check() async {
    switch (await currentState()) {
      case TrialState.endingSoon:
        await _present(expired: false);
      case TrialState.expired:
        await _present(expired: true);
      case TrialState.none:
      case TrialState.running:
        break;
    }
  }

  /// The server answered `TRIAL_EXPIRED`.
  Future<void> showLocked() => _present(expired: true);

  /// "Create an account" on the trial notice screen: the same two choices.
  Future<void> showChoices() async {
    final state = await currentState();
    await _present(expired: state == TrialState.expired);
  }

  Future<void> _present({required bool expired}) async {
    final endsAt = await _storage.getTrialEndsAt();
    final navigator = Get.key.currentState;
    if (navigator == null) return;
    final open = _route;
    if (open != null && open.isActive) {
      // A closable reminder gives way to the lock, never the other way round.
      if (_routeLocks || !expired) return;
      navigator.removeRoute(open);
    }
    final route = appSheetRoute<void>(
      dismissible: !expired,
      builder: (context) => TrialChoiceSheet(
        endsAt: endsAt,
        expired: expired,
        clock: clock,
        onKeepData: () => Get.toNamed(
          RouterName.signUp,
          arguments: const <String, dynamic>{'mode': 'upgrade'},
        ),
        onStartNew: _confirmDiscard,
        onLater: () => Navigator.of(context).pop(),
        onExpired: showLocked,
      ),
    );
    _route = route;
    _routeLocks = expired;
    navigator.push(route);
  }

  void _confirmDiscard() {
    Get.key.currentState?.push(
      appSheetRoute<void>(
        builder: (context) => DiscardTrialSheet(
          onKeep: () => Navigator.of(context).pop(),
          onDelete: discard,
        ),
      ),
    );
  }

  /// Deletes the trial on the server, then everything about it here. A failed
  /// request changes nothing.
  Future<void> discard() async {
    try {
      await SignupUsecase(SignupRepositoryImpl()).discardTrial();
    } on AppException catch (e) {
      AppNotice.exception(e);
      return;
    }
    await _storage.clearTokens();
    await LocalData.clear();
    if (Get.isRegistered<MainController>()) {
      Get.find<MainController>().markLoggedOut();
    }
    openLogin();
  }
}
