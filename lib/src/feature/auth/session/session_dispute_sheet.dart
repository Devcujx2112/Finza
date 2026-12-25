import 'dart:async';

import 'package:app/domain/repositories/login_repository.dart';
import 'package:app/domain/usecases/login_usecase.dart';
import 'package:app/domain/usecases/signup_usecase.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/models/request/refresh_token_request.dart';
import 'package:app/router/router_name.dart';
import 'package:app/src/core/color/app_palette.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:app/src/core/widget/app_button.dart';
import 'package:app/src/core/widget/app_notice.dart';
import 'package:app/src/core/widget/app_sheet.dart';
import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/data/network/services/auth_service.dart';
import 'package:app/src/data/network/session_manager.dart';
import 'package:app/src/data/repositories/api_call.dart';
import 'package:app/src/data/repositories/login_repository_impl.dart';
import 'package:app/src/data/repositories/signup_repository_impl.dart';
import 'package:app/src/feature/auth/social/social_auth_controller.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Shown over whatever screen the app was on when another device signed in,
/// while the 15-minute window to dispute it (R8) is still open. Dismissible
/// by neither a tap outside, a drag nor Back: the two buttons are the only
/// way out.
Future<void> showSessionDisputeSheet({
  String? deviceName,
  DateTime? time,
  DateTime? disputeUntil,
  required String verifyBy,
}) async {
  final state = Get.key.currentState;
  if (state == null) return;
  await state.push(
    appSheetRoute<void>(
      dismissible: false,
      builder: (context) => SessionDisputeSheet(
        deviceName: deviceName,
        time: time,
        disputeUntil: disputeUntil,
        verifyBy: verifyBy,
      ),
    ),
  );
}

class SessionDisputeSheet extends StatefulWidget {
  const SessionDisputeSheet({
    super.key,
    required this.deviceName,
    required this.time,
    required this.disputeUntil,
    required this.verifyBy,
  });

  final String? deviceName;
  final DateTime? time;
  final DateTime? disputeUntil;

  /// `PASSWORD`, `GOOGLE`, `FACEBOOK` or `APPLE`, as the server sent it.
  final String verifyBy;

  @override
  State<SessionDisputeSheet> createState() => _SessionDisputeSheetState();
}

class _SessionDisputeSheetState extends State<SessionDisputeSheet> {
  bool _loading = false;

  Future<void> _confirm(AppLocalizations l10n) async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final refreshToken = await SecureTokenStorage.instance.getRefreshToken();
      await apiCall(
        () => Get.find<AuthService>().confirmSession(
          RefreshTokenRequest(refreshToken: refreshToken ?? ''),
        ),
      );
      if (mounted) Navigator.of(context).pop();
      await SessionManager.instance.endConfirmed();
    } on AppException catch (e) {
      AppNotice.exception(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _deny(AppLocalizations l10n) async {
    if (_loading) return;
    final provider = SocialProvider.values.asNameMap()[widget.verifyBy
        .toLowerCase()];
    if (provider == null) {
      await _denyWithPassword(l10n);
    } else {
      Navigator.of(context).pop();
      unawaited(_showSocialReverify(provider, l10n));
    }
  }

  Future<void> _denyWithPassword(AppLocalizations l10n) async {
    setState(() => _loading = true);
    try {
      final email = await SecureTokenStorage.instance.getAccountEmail();
      if (email == null || email.isEmpty) {
        throw AppException(message: l10n.errorOccurredPleaseTryAgain);
      }
      await SignupUsecase(SignupRepositoryImpl()).forgotPassword(email);
      if (!mounted) return;
      Navigator.of(context).pop();
      Get.toNamed(
        RouterName.verifyCode,
        arguments: <String, dynamic>{'email': email},
      );
    } on AppException catch (e) {
      AppNotice.exception(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showSocialReverify(
    SocialProvider provider,
    AppLocalizations l10n,
  ) {
    final state = Get.key.currentState;
    if (state == null) return Future<void>.value();
    return state.push(
      appSheetRoute<void>(
        dismissible: false,
        builder: (context) => SocialReverifySheet(provider: provider),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = AppPalette.of(context);
    final device = widget.deviceName ?? '';
    final at = widget.time;
    final until = widget.disputeUntil;
    final body = device.isEmpty || at == null || until == null
        ? l10n.sessionReplacedBodyShort
        : l10n.sessionDisputeBody(
            device,
            DateFormat('HH:mm').format(at),
            DateFormat('HH:mm').format(until),
          );
    return AppSheet(
      child: IgnorePointer(
        ignoring: _loading,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 56.dp,
                  height: 56.dp,
                  decoration: BoxDecoration(
                    color: palette.soft,
                    borderRadius: BorderRadius.circular(16.dp),
                  ),
                  child: Icon(
                    CupertinoIcons.device_phone_portrait,
                    size: 28.dp,
                    color: palette.accent,
                  ),
                ),
                SizedBox(width: 14.dp),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.sessionDisputeTitle,
                        style: palette.text(
                          18,
                          weight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                      SizedBox(height: 6.dp),
                      Text(
                        body,
                        style: palette.text(14, color: palette.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.dp),
            AppButton(
              label: l10n.sessionDisputeConfirm,
              isLoading: _loading,
              onPressed: () => _confirm(l10n),
            ),
            SizedBox(height: 8.dp),
            AppButton(
              label: l10n.sessionDisputeDeny,
              kind: AppButtonKind.text,
              color: palette.error,
              onPressed: () => _deny(l10n),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Không phải tôi" for a social account: this just leads back into the
/// provider's own sign-in, the way `SocialAuthController` already does it on
/// the login screen (same device id, so the other device's session ends the
/// moment it succeeds).
class SocialReverifySheet extends StatefulWidget {
  const SocialReverifySheet({super.key, required this.provider});

  final SocialProvider provider;

  @override
  State<SocialReverifySheet> createState() => _SocialReverifySheetState();
}

class _SocialReverifySheetState extends State<SocialReverifySheet> {
  late final SocialAuthController _social = SocialAuthController(
    LoginUsecase(LoginRepositoryImpl()),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = switch (widget.provider) {
      SocialProvider.google => 'Google',
      SocialProvider.facebook => 'Facebook',
      SocialProvider.apple => 'Apple',
    };
    return AppMessageSheet(
      icon: CupertinoIcons.lock_shield,
      title: l10n.socialReverifyTitle,
      body: l10n.socialReverifyBody(name),
      actions: <Widget>[
        Obx(
          () => AppButton(
            label: name,
            isLoading: _social.busy.value == widget.provider,
            onPressed: () => _social.signIn(widget.provider, l10n),
          ),
        ),
      ],
    );
  }
}
