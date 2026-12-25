import 'package:app/domain/repositories/login_repository.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/src/core/color/app_palette.dart';
import 'package:app/src/core/constant/validators.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:app/src/core/widget/app_button.dart';
import 'package:app/src/core/widget/app_scaffold.dart';
import 'package:app/src/core/widget/app_sheet.dart';
import 'package:app/src/core/widget/app_text_field.dart';
import 'package:app/src/feature/auth/signup/signup_controller.dart';
import 'package:app/src/feature/auth/widgets/field_messages.dart';
import 'package:app/src/feature/auth/widgets/social_row.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key, this.controller});

  final SignupController? controller;

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  late final SignupController _controller;

  @override
  void initState() {
    super.initState();
    final arguments = Get.arguments;
    _controller =
        widget.controller ??
        SignupController(
          isUpgrade: arguments is Map && arguments['mode'] == 'upgrade',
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

  Future<void> _pickBirthDate() async {
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context)!;
    final now = _controller.clock();
    final today = DateTime(now.year, now.month, now.day);
    var picked = _controller.birthDate.value ?? DateTime(2000);

    await Navigator.of(context).push(
      appSheetRoute<void>(
        builder: (context) {
          final palette = AppPalette.of(context);
          return AppSheet(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  height: 216.dp,
                  child: CupertinoTheme(
                    data: CupertinoThemeData(
                      brightness: palette.isDark
                          ? Brightness.dark
                          : Brightness.light,
                    ),
                    child: CupertinoDatePicker(
                      mode: CupertinoDatePickerMode.date,
                      dateOrder: DatePickerDateOrder.dmy,
                      initialDateTime: picked,
                      minimumDate: Validators.earliestBirthDate,
                      maximumDate: today,
                      onDateTimeChanged: (value) => picked = value,
                    ),
                  ),
                ),
                SizedBox(height: 12.dp),
                AppButton(
                  label: l10n.done,
                  onPressed: () {
                    _controller.setBirthDate(picked);
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
    if (mounted) _controller.password.focus.requestFocus();
  }

  Future<bool> _confirmDiscardTrial() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await Navigator.of(context).push<bool>(
      appSheetRoute<bool>(
        builder: (context) => AppMessageSheet(
          icon: CupertinoIcons.trash_fill,
          destructive: true,
          title: l10n.trialEmailExistsTitle,
          body: l10n.trialEmailExistsBody,
          actions: <Widget>[
            AppButton(
              label: l10n.trialEmailExistsConfirm,
              kind: AppButtonKind.danger,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            SizedBox(height: 10.dp),
            AppButton(
              label: l10n.trialKeepData,
              kind: AppButtonKind.outline,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
    return confirmed ?? false;
  }

  void _social(SocialProvider provider) => _controller.social.signIn(
    provider,
    AppLocalizations.of(context)!,
    keepTrialData: true,
    confirmDiscard: _confirmDiscardTrial,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final upgrade = _controller.isUpgrade;

    return AppHeroScaffold(
      title: l10n.signUpTitle,
      description: l10n.signUpSubtitle,
      step: '1 / 2',
      heroHeight: 188,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Obx(
            () => AppButton(
              label: l10n.setupContinue,
              icon: CupertinoIcons.arrow_right,
              isLoading: _controller.isLoading.value,
              onPressed: _controller.social.busy.value == null ? _submit : null,
            ),
          ),
          if (!upgrade) ...<Widget>[
            SizedBox(height: 6.dp),
            AppLinkLine(
              question: l10n.haveAccountQuestion,
              action: l10n.login,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ],
        ],
      ),
      body: AutofillGroup(child: Obx(() => _form(l10n))),
    );
  }

  Widget _form(AppLocalizations l10n) {
    final c = _controller;
    final hidden = c.hidePassword.value;
    final gap = SizedBox(height: 14.dp);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        KeyedSubtree(
          key: c.name.key,
          child: AppTextField(
            key: const Key('signup-name'),
            label: l10n.fullName,
            icon: CupertinoIcons.person,
            controller: c.name.controller,
            focusNode: c.name.focus,
            hintText: l10n.fullNameHint,
            errorText: fieldMessage(l10n, c.name.error.value),
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.name],
            onSubmitted: (_) => c.email.focus.requestFocus(),
          ),
        ),
        gap,
        KeyedSubtree(
          key: c.email.key,
          child: AppTextField(
            key: const Key('signup-email'),
            label: l10n.email,
            icon: CupertinoIcons.mail,
            controller: c.email.controller,
            focusNode: c.email.focus,
            errorText: fieldMessage(l10n, c.email.error.value),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.email],
            onSubmitted: (_) => c.phone.focus.requestFocus(),
          ),
        ),
        gap,
        KeyedSubtree(
          key: c.phone.key,
          child: AppTextField(
            key: const Key('signup-phone'),
            label: l10n.phoneNumber,
            icon: CupertinoIcons.phone,
            controller: c.phone.controller,
            focusNode: c.phone.focus,
            prefixText: '+84',
            errorText: fieldMessage(l10n, c.phone.error.value),
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.telephoneNumber],
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'[0-9 .+\-]')),
              LengthLimitingTextInputFormatter(16),
            ],
          ),
        ),
        gap,
        KeyedSubtree(
          key: c.birthDateField.key,
          child: AppTextField(
            key: const Key('signup-birth-date'),
            label: l10n.dateOfBirth,
            icon: CupertinoIcons.gift,
            controller: c.birthDateField.controller,
            hintText: l10n.chooseDate,
            errorText: fieldMessage(l10n, c.birthDateField.error.value),
            readOnly: true,
            onTap: _pickBirthDate,
            trailingIcon: CupertinoIcons.calendar,
            trailingLabel: l10n.chooseDate,
          ),
        ),
        gap,
        KeyedSubtree(
          key: c.password.key,
          child: AppTextField(
            key: const Key('signup-password'),
            label: l10n.password,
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
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.newPassword],
            onSubmitted: (_) => _submit(),
          ),
        ),
        if (c.isUpgrade) ...<Widget>[
          SizedBox(height: 24.dp),
          SocialRow(
            busy: c.social.busy.value,
            isEnabled: !c.isLoading.value,
            onTap: _social,
          ),
        ],
      ],
    );
  }
}
