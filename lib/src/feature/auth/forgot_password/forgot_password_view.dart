import 'package:app/l10n/app_localizations.dart';
import 'package:app/src/core/color/app_palette.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:app/src/core/widget/app_button.dart';
import 'package:app/src/core/widget/app_scaffold.dart';
import 'package:app/src/core/widget/app_text_field.dart';
import 'package:app/src/feature/auth/forgot_password/forgot_password_controller.dart';
import 'package:app/src/feature/auth/widgets/field_messages.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key, this.controller});

  final ForgotPasswordController? controller;

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  late final ForgotPasswordController _controller;

  @override
  void initState() {
    super.initState();
    final arguments = Get.arguments;
    _controller =
        widget.controller ??
        ForgotPasswordController(
          email: arguments is Map ? arguments['email'] as String? : null,
        );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => _controller.submit(AppLocalizations.of(context)!);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = AppPalette.of(context);
    final c = _controller;

    return AppFocusScaffold(
      icon: CupertinoIcons.lock_rotation,
      title: l10n.forgotPassword,
      step: '1 / 3',
      description: Text(
        l10n.forgotPasswordDescription,
        style: palette.text(15, color: palette.muted),
      ),
      children: <Widget>[
        Obx(
          () => AppTextField(
            label: l10n.email,
            icon: CupertinoIcons.mail,
            controller: c.email.controller,
            focusNode: c.email.focus,
            errorText: fieldMessage(l10n, c.email.error.value),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.email],
            onSubmitted: (_) => _submit(),
          ),
        ),
        SizedBox(height: 26.dp),
        Obx(
          () => AppButton(
            label: l10n.sendCode,
            icon: CupertinoIcons.arrow_right,
            isEnabled: c.isValid.value,
            isLoading: c.isLoading.value,
            onPressed: _submit,
          ),
        ),
      ],
    );
  }
}
