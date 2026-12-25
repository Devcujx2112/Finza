import 'package:app/l10n/app_localizations.dart';
import 'package:app/router/router_name.dart';
import 'package:app/src/core/color/app_palette.dart';
import 'package:app/src/core/constant/validators.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:app/src/core/widget/app_button.dart';
import 'package:app/src/core/widget/app_scaffold.dart';
import 'package:app/src/core/widget/app_text_field.dart';
import 'package:app/src/feature/auth/login/login_controller.dart';
import 'package:app/src/feature/auth/widgets/field_messages.dart';
import 'package:app/src/feature/auth/widgets/social_row.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key, this.controller});

  final LoginController? controller;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  late final LoginController _controller =
      widget.controller ?? LoginController();

  @override
  void initState() {
    super.initState();
    final arguments = Get.arguments;
    _controller.load(
      prefill: arguments is Map ? arguments['email'] as String? : null,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    _controller.submit(AppLocalizations.of(context)!);
  }

  void _forgotPassword() {
    final typed = _controller.identifier.text;
    Get.toNamed(
      RouterName.forgotPassword,
      arguments: <String, dynamic>{
        if (typed.contains('@')) 'email': Validators.normalizeEmail(typed),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppHeroScaffold(
      title: l10n.loginTitle,
      description: l10n.loginSubtitle,
      showBack: false,
      footer: AppLinkLine(
        question: l10n.noAccountQuestion,
        action: l10n.signUp,
        onTap: () => Get.toNamed(RouterName.signUp),
      ),
      body: AutofillGroup(
        child: Obx(() {
          final palette = AppPalette.of(context);
          final identifier = _controller.identifier;
          final password = _controller.password;
          final hidden = _controller.hidePassword.value;
          final social = _controller.social.busy.value;
          final loading = _controller.isLoading.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppTextField(
                key: const Key('login-identifier'),
                label: l10n.identifierLabel,
                icon: CupertinoIcons.person,
                controller: identifier.controller,
                focusNode: identifier.focus,
                errorText: fieldMessage(l10n, identifier.error.value),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const <String>[AutofillHints.username],
                onSubmitted: (_) => password.focus.requestFocus(),
              ),
              SizedBox(height: 16.dp),
              AppTextField(
                key: const Key('login-password'),
                label: l10n.password,
                icon: CupertinoIcons.lock,
                controller: password.controller,
                focusNode: password.focus,
                hintText: l10n.enterPasswordHint,
                errorText: fieldMessage(l10n, password.error.value),
                obscureText: hidden,
                trailingIcon: hidden
                    ? CupertinoIcons.eye_slash
                    : CupertinoIcons.eye,
                trailingLabel: l10n.togglePassword,
                onTrailingTap: _controller.hidePassword.toggle,
                textInputAction: TextInputAction.done,
                autofillHints: const <String>[AutofillHints.password],
                onSubmitted: (_) => _submit(),
              ),
              SizedBox(height: 4.dp),
              Row(
                children: <Widget>[
                  Flexible(child: _remember(palette, l10n)),
                  const Spacer(),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _forgotPassword,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.dp),
                      child: Text(
                        l10n.forgotPassword,
                        style: palette.text(
                          14,
                          weight: FontWeight.w700,
                          color: palette.accent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.dp),
              AppButton(
                label: l10n.login,
                isLoading: loading,
                onPressed: social == null ? _submit : null,
              ),
              SizedBox(height: 28.dp),
              SocialRow(
                busy: social,
                isEnabled: !loading,
                onTap: (provider) => _controller.socialSignIn(provider, l10n),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _remember(AppPalette palette, AppLocalizations l10n) {
    final checked = _controller.remember.value;
    return Semantics(
      checked: checked,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _controller.remember.toggle,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12.dp),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                checked
                    ? CupertinoIcons.checkmark_square_fill
                    : CupertinoIcons.square,
                size: 20.dp,
                color: checked ? palette.accent : palette.muted,
              ),
              SizedBox(width: 8.dp),
              Flexible(
                child: Text(l10n.rememberAccount, style: palette.text(14)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
