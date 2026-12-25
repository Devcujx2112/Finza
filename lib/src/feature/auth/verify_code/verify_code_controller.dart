import 'dart:async';

import 'package:app/domain/entities/user/user.dart';
import 'package:app/domain/usecases/signup_usecase.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/models/request/register_request.dart';
import 'package:app/router/app_navigation.dart';
import 'package:app/router/router_name.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/core/widget/app_notice.dart';
import 'package:app/src/data/repositories/signup_repository_impl.dart';
import 'package:app/src/feature/auth/auth_flow.dart';
import 'package:app/src/feature/auth/signup/signup_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// The six digit code, for a new account or for a forgotten password.
class VerifyCodeController {
  VerifyCodeController({
    required this.email,
    this.request,
    this.isUpgrade = false,
    SignupUsecase? usecase,
    DateTime Function()? clock,
    Future<void> Function(User user)? onUpgraded,
  }) : _usecase = usecase ?? SignupUsecase(SignupRepositoryImpl()),
       _clock = clock ?? DateTime.now,
       _onUpgraded =
           onUpgraded ??
           ((user) => AuthFlow.completeSignIn(user, announce: false)) {
    _restart();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  static const Duration codeLifetime = Duration(minutes: 3);
  static const Duration resendAfter = Duration(seconds: 60);

  final String email;

  /// The sign-up waiting for this code; null when resetting a password.
  final RegisterRequest? request;
  final bool isUpgrade;
  final SignupUsecase _usecase;
  final DateTime Function() _clock;
  final Future<void> Function(User user) _onUpgraded;

  bool get isRegistration => request != null;

  final TextEditingController code = TextEditingController();
  final FocusNode focus = FocusNode();

  final RxBool isLoading = false.obs;
  final RxBool isResending = false.obs;
  final RxBool hasError = false.obs;
  final RxBool isExpired = false.obs;
  final RxInt secondsValid = 0.obs;
  final RxInt secondsToResend = 0.obs;
  final RxInt length = 0.obs;

  late DateTime _expiresAt;
  late DateTime _resendAt;
  Timer? _timer;

  bool get canResend => secondsToResend.value == 0 || isExpired.value;

  void _restart() {
    final now = _clock();
    _expiresAt = now.add(codeLifetime);
    _resendAt = now.add(resendAfter);
    isExpired.value = false;
    tick();
  }

  /// Counted from the clock, so time spent in the background is included.
  void tick() {
    final now = _clock();
    int left(DateTime until) =>
        (until.difference(now).inMilliseconds / 1000).ceil().clamp(0, 86400);
    secondsValid.value = left(_expiresAt);
    secondsToResend.value = left(_resendAt);
    if (secondsValid.value == 0) isExpired.value = true;
  }

  void onChanged(String value) {
    length.value = value.length;
    if (value.isNotEmpty) hasError.value = false;
  }

  Future<void> resend(AppLocalizations l10n) async {
    if (!canResend || isResending.value) return;
    isResending.value = true;
    try {
      if (isRegistration) {
        await _usecase.sendRegisterOtp(email);
      } else {
        await _usecase.forgotPassword(email);
      }
      code.clear();
      hasError.value = false;
      _restart();
      focus.requestFocus();
      AppNotice.success(l10n.resendOtpSuccess);
    } on AppException catch (e) {
      final data = e.data;
      final wait = data is Map ? data['retryAfterSeconds'] : null;
      if (wait is int && wait > 0) {
        // The server says how long; the button counts that down.
        _resendAt = _clock().add(Duration(seconds: wait));
        tick();
        AppNotice.warning(l10n.otpTooManyWait(wait));
      } else {
        AppNotice.exception(e);
      }
    } finally {
      isResending.value = false;
    }
  }

  Future<void> submit(AppLocalizations l10n) async {
    if (isLoading.value || code.text.length != 6) return;
    isLoading.value = true;
    AppNotice.dismiss();
    try {
      final pending = request;
      if (pending == null) {
        final token = await _usecase.verifyOtp(email, code.text);
        Get.toNamed(
          RouterName.newPassword,
          arguments: <String, dynamic>{'email': email, 'resetToken': token},
        );
      } else if (isUpgrade) {
        final user = await _usecase.upgradeTrial(pending.withOtp(code.text));
        if (user != null) {
          await _onUpgraded(user);
          AppNotice.success(l10n.upgradeSuccess);
        }
      } else {
        await _usecase.register(pending.withOtp(code.text));
        openLogin(arguments: <String, dynamic>{'email': email});
        AppNotice.success(l10n.registerSuccess);
      }
    } on AppException catch (e) {
      _handle(e, l10n);
    } finally {
      isLoading.value = false;
    }
  }

  void _handle(AppException e, AppLocalizations l10n) {
    if (e.statusCode == ApiCode.otpInvalid) {
      code.clear();
      hasError.value = true;
      focus.requestFocus();
    } else if (e.statusCode == ApiCode.otpExpired) {
      code.clear();
      hasError.value = true;
      isExpired.value = true;
      _expiresAt = _clock();
      tick();
    }
    showSignupError(e, email, l10n);
  }

  void dispose() {
    _timer?.cancel();
    code.dispose();
    focus.dispose();
  }
}
