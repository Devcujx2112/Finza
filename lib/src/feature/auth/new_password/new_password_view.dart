import 'package:app/l10n/app_localizations.dart';
import 'package:app/src/core/color/app_palette.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:app/src/core/widget/app_button.dart';
import 'package:app/src/core/widget/app_scaffold.dart';
import 'package:app/src/core/widget/app_text_field.dart';
import 'package:app/src/feature/auth/new_password/new_password_controller.dart';
import 'package:app/src/feature/auth/widgets/field_messages.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NewPasswordView extends StatefulWidget {
  const NewPasswordView({super.key, this.controller});

  final NewPasswordController? controller;

  @override
  State<NewPasswordView> createState() => _NewPasswordViewState();
}

class _NewPasswordViewState extends State<NewPasswordView> {
  late final NewPasswordController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? _fromArguments();
  }

  NewPasswordController _fromArguments() {
    final arguments = (Get.arguments as Map).cast<String, dynamic>();
    return NewPasswordController(
      email: arguments['email'] as String,
      resetToken: arguments['resetToken'] as String,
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
      icon: CupertinoIcons.lock_shield_fill,
      title: l10n.newPasswordTitle,
      step: '3 / 3',
      description: Text(
        l10n.newPasswordDescription,
        style: palette.text(15, color: palette.muted),
      ),
      children: <Widget>[
        AutofillGroup(
          child: Obx(() {
            final hidden = c.hidePassword.value;
            final hiddenConfirmation = c.hideConfirmation.value;
            return Column(
              children: <Widget>[
                AppTextField(
                  label: l10n.newPasswordLabel,
                  icon: CupertinoIcons.lock,
                  controller: c.password.controller,
                  focusNode: c.password.focus,
                  errorText: fieldMessage(l10n, c.password.error.value),
                  helpText: l10n.passwordHelp,
                  obscureText: hidden,
                  trailingIcon: hidden
                      ? CupertinoIcons.eye_slash
                      : CupertinoIcons.eye,
                  trailingLabel: l10n.togglePassword,
                  onTrailingTap: c.hidePassword.toggle,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.newPassword],
                  onSubmitted: (_) => c.confirmation.focus.requestFocus(),
                ),
                SizedBox(height: 16.dp),
                AppTextField(
                  label: l10n.confirmPassword,
                  icon: CupertinoIcons.lock,
                  controller: c.confirmation.controller,
                  focusNode: c.confirmation.focus,
                  errorText: fieldMessage(l10n, c.confirmation.error.value),
                  obscureText: hiddenConfirmation,
                  trailingIcon: hiddenConfirmation
                      ? CupertinoIcons.eye_slash
                      : CupertinoIcons.eye,
                  trailingLabel: l10n.togglePassword,
                  onTrailingTap: c.hideConfirmation.toggle,
                  textInputAction: TextInputAction.done,
                  autofillHints: const <String>[AutofillHints.newPassword],
                  onSubmitted: (_) => _submit(),
                ),
              ],
            );
          }),
        ),
        SizedBox(height: 26.dp),
        Obx(
          () => AppButton(
            label: l10n.changePassword,
            isEnabled: c.isValid.value,
            isLoading: c.isLoading.value,
            onPressed: _submit,
          ),
        ),
      ],
    );
  }
}
