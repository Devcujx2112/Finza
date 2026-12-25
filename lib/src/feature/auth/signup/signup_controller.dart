import 'package:app/domain/usecases/login_usecase.dart';
import 'package:app/domain/usecases/signup_usecase.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/models/request/register_request.dart';
import 'package:app/router/app_navigation.dart';
import 'package:app/router/router_name.dart';
import 'package:app/src/core/constant/validators.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/core/widget/app_notice.dart';
import 'package:app/src/data/repositories/login_repository_impl.dart';
import 'package:app/src/data/repositories/signup_repository_impl.dart';
import 'package:app/src/feature/auth/social/social_auth_controller.dart';
import 'package:app/src/feature/auth/widgets/form_field_state.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class SignupController {
  SignupController({
    this.isUpgrade = false,
    SignupUsecase? usecase,
    LoginUsecase? loginUsecase,
    DateTime Function()? clock,
  }) : _usecase = usecase ?? SignupUsecase(SignupRepositoryImpl()),
       clock = clock ?? DateTime.now {
    social = SocialAuthController(
      loginUsecase ?? LoginUsecase(LoginRepositoryImpl()),
    );
    birthDateField = AuthField(
      (_) => Validators.birthDate(birthDate.value, today: this.clock()),
      validateOnBlur: false,
    );
  }

  /// The trial account becomes the new account and keeps its data.
  final bool isUpgrade;
  final SignupUsecase _usecase;
  final DateTime Function() clock;
  late final SocialAuthController social;

  final AuthField name = AuthField(Validators.name);
  final AuthField email = AuthField(Validators.email);
  final AuthField phone = AuthField(Validators.phone);
  late final AuthField birthDateField;
  final AuthField password = AuthField(Validators.password);

  final Rxn<DateTime> birthDate = Rxn<DateTime>();
  final RxBool hidePassword = true.obs;
  final RxBool isLoading = false.obs;

  List<AuthField> get _fields => <AuthField>[
    name,
    email,
    phone,
    birthDateField,
    password,
  ];

  void setBirthDate(DateTime date) {
    birthDate.value = date;
    birthDateField.controller.text = DateFormat('dd/MM/yyyy').format(date);
    birthDateField.check();
  }

  RegisterRequest get request => RegisterRequest(
    fullName: Validators.normalizeName(name.text),
    email: Validators.normalizeEmail(email.text),
    phoneNumber: Validators.normalizePhone(phone.text),
    dateOfBirth: DateFormat('yyyy-MM-dd', 'en_US').format(birthDate.value!),
    password: password.text,
  );

  /// The first field that is wrong, after checking them all.
  AuthField? validateAll() {
    final wrong = <AuthField>[
      for (final field in _fields)
        if (!field.check()) field,
    ];
    return wrong.firstOrNull;
  }

  Future<void> submit(AppLocalizations l10n) async {
    if (isLoading.value) return;
    final wrong = validateAll();
    if (wrong != null) {
      final target = wrong.key.currentContext;
      if (target != null) {
        await Scrollable.ensureVisible(
          target,
          alignment: 0.1,
          duration: const Duration(milliseconds: 250),
        );
      }
      return;
    }

    isLoading.value = true;
    AppNotice.dismiss();
    final data = request;
    try {
      await _usecase.sendRegisterOtp(data.email);
      Get.toNamed(
        RouterName.verifyCode,
        arguments: <String, dynamic>{
          'purpose': 'register',
          'email': data.email,
          'request': data,
          'upgrade': isUpgrade,
        },
      );
    } on AppException catch (e) {
      showSignupError(e, data.email, l10n);
    } finally {
      isLoading.value = false;
    }
  }

  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
  }
}

/// An email that is already registered comes with a way to sign in with it.
void showSignupError(AppException e, String email, AppLocalizations l10n) {
  if (e.statusCode == ApiCode.emailExists) {
    AppNotice.exception(
      e,
      actionLabel: l10n.login,
      onAction: () => openLogin(arguments: <String, dynamic>{'email': email}),
    );
  } else {
    AppNotice.exception(e);
  }
}
