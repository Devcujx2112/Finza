import 'package:app/l10n/app_localizations.dart';
import 'package:app/router/router_name.dart';
import 'package:app/src/core/widget/app_button.dart';
import 'package:app/src/core/widget/app_sheet.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Shown once, over the sign-in screen, when another device took the session.
void showSessionReplacedSheet(String? deviceName, DateTime? time) {
  Get.key.currentState?.push(
    appSheetRoute<void>(
      dismissible: false,
      builder: (context) => SessionReplacedSheet(
        deviceName: deviceName,
        time: time,
        onLoginAgain: () => Navigator.of(context).pop(),
        onChangePassword: () {
          Navigator.of(context).pop();
          Get.toNamed(RouterName.forgotPassword);
        },
      ),
    ),
  );
}

class SessionReplacedSheet extends StatelessWidget {
  const SessionReplacedSheet({
    super.key,
    required this.deviceName,
    required this.time,
    required this.onLoginAgain,
    required this.onChangePassword,
  });

  final String? deviceName;
  final DateTime? time;
  final VoidCallback onLoginAgain;
  final VoidCallback onChangePassword;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final device = deviceName ?? '';
    final at = time;
    final body = device.isEmpty || at == null
        ? l10n.sessionReplacedBodyShort
        : l10n.sessionReplacedBody(device, DateFormat('HH:mm').format(at));
    return AppMessageSheet(
      icon: CupertinoIcons.device_phone_portrait,
      title: l10n.sessionReplacedTitle,
      body: body,
      actions: <Widget>[
        AppButton(label: l10n.loginAgain, onPressed: onLoginAgain),
        AppButton(
          label: l10n.changePassword,
          kind: AppButtonKind.text,
          onPressed: onChangePassword,
        ),
      ],
    );
  }
}
