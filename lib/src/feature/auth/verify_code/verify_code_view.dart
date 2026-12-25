import 'package:app/l10n/app_localizations.dart';
import 'package:app/models/request/register_request.dart';
import 'package:app/src/core/color/app_palette.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:app/src/core/widget/app_button.dart';
import 'package:app/src/core/widget/app_scaffold.dart';
import 'package:app/src/core/widget/otp_input.dart';
import 'package:app/src/feature/auth/verify_code/verify_code_controller.dart';
import 'package:app/src/feature/auth/widgets/email_description.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VerifyCodeView extends StatefulWidget {
  const VerifyCodeView({super.key, this.controller});

  final VerifyCodeController? controller;

  @override
  State<VerifyCodeView> createState() => _VerifyCodeViewState();
}

class _VerifyCodeViewState extends State<VerifyCodeView> {
  late final VerifyCodeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? _fromArguments();
  }

  VerifyCodeController _fromArguments() {
    final arguments = (Get.arguments as Map).cast<String, dynamic>();
    return VerifyCodeController(
      email: arguments['email'] as String,
      request: arguments['request'] as RegisterRequest?,
      isUpgrade: arguments['upgrade'] == true,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static String _clock(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:'
      '${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = AppPalette.of(context);
    final c = _controller;

    return AppFocusScaffold(
      icon: CupertinoIcons.envelope_open_fill,
      title: l10n.checkEmailTitle,
      step: c.isRegistration ? '2 / 2' : '2 / 3',
      description: EmailDescription(
        text: l10n.codeSentTo(c.email),
        email: c.email,
      ),
      children: <Widget>[
        Obx(
          () => OtpInput(
            controller: c.code,
            focusNode: c.focus,
            hasError: c.hasError.value,
            enabled: !c.isLoading.value,
            semanticLabel: l10n.enterCode,
            onChanged: c.onChanged,
            onCompleted: (_) => c.submit(l10n),
          ),
        ),
        SizedBox(height: 10.dp),
        Obx(() {
          final expired = c.isExpired.value;
          final canResend = c.canResend;
          final color = expired ? palette.error : palette.muted;
          return Row(
            children: <Widget>[
              Icon(CupertinoIcons.timer, size: 16.dp, color: color),
              SizedBox(width: 6.dp),
              Expanded(
                child: Text(
                  expired
                      ? l10n.codeExpired
                      : l10n.codeValidFor(_clock(c.secondsValid.value)),
                  style: palette.text(14, color: color),
                ),
              ),
              Semantics(
                button: canResend,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: canResend ? () => c.resend(l10n) : null,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 10.dp),
                    child: Text(
                      canResend
                          ? l10n.resendCode
                          : l10n.resendIn(c.secondsToResend.value),
                      style: palette.text(
                        14,
                        weight: FontWeight.w600,
                        color: canResend ? palette.accent : palette.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
        SizedBox(height: 20.dp),
        Obx(
          () => AppButton(
            label: l10n.verify,
            isEnabled: c.length.value == 6,
            isLoading: c.isLoading.value,
            onPressed: () => c.submit(l10n),
          ),
        ),
        SizedBox(height: 4.dp),
        Center(
          child: AppButton(
            label: l10n.useAnotherEmail,
            kind: AppButtonKind.text,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
      ],
    );
  }
}
