import 'package:app/domain/entities/user/user.dart';
import 'package:app/domain/repositories/signup_repository.dart';
import 'package:app/domain/usecases/signup_usecase.dart';
import 'package:app/l10n/app_localizations_vi.dart';
import 'package:app/models/request/register_request.dart';
import 'package:app/router/router_name.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/core/widget/app_notice.dart';
import 'package:app/src/feature/auth/verify_code/verify_code_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

const _request = RegisterRequest(
  fullName: 'An',
  email: 'a@b.vn',
  phoneNumber: '+84912345678',
  dateOfBirth: '2000-01-01',
  password: 'secret1',
);

class _Repository implements SignupRepository {
  final List<String> calls = [];
  AppException? refusal;
  RegisterRequest? registered;

  Future<void> _answer(String call) async {
    calls.add(call);
    final e = refusal;
    if (e != null) throw e;
  }

  @override
  Future<void> sendRegisterOtp(String email) => _answer('register-otp');
  @override
  Future<void> forgotPassword(String email) => _answer('forgot');
  @override
  Future<void> register(RegisterRequest request) {
    registered = request;
    return _answer('register');
  }

  @override
  Future<User?> upgradeTrial(RegisterRequest request) async => null;
  @override
  Future<String> verifyOtp(String email, String otp) async {
    await _answer('verify $otp');
    return 'reset-token';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final l10n = AppLocalizationsVi();
  late DateTime now;
  late _Repository repository;

  setUp(() {
    AppNotice.dismiss();
    now = DateTime(2026, 12, 25, 9);
    repository = _Repository();
  });
  tearDown(Get.reset);

  VerifyCodeController create({RegisterRequest? request}) =>
      VerifyCodeController(
        email: 'a@b.vn',
        request: request,
        usecase: SignupUsecase(repository),
        clock: () => now,
      );

  VerifyCodeController build({RegisterRequest? request}) {
    final controller = create(request: request);
    addTearDown(controller.dispose);
    return controller;
  }

  void pass(VerifyCodeController controller, int seconds) {
    now = now.add(Duration(seconds: seconds));
    controller.tick();
  }

  test('a new code can be asked for after 60 seconds, not before', () async {
    final controller = build(request: _request);
    pass(controller, 59);
    await controller.resend(l10n);
    expect(repository.calls, isEmpty);

    pass(controller, 1);
    await controller.resend(l10n);
    expect(repository.calls, ['register-otp']);
    expect(controller.secondsToResend.value, 60);
    expect(controller.secondsValid.value, 180);
    expect(AppNotice.current.value?.message, l10n.resendOtpSuccess);
  });

  test('a password reset asks for its own kind of code', () async {
    final controller = build();
    pass(controller, 60);
    await controller.resend(l10n);

    expect(repository.calls, ['forgot']);
  });

  test('resending clears the old code and its error', () async {
    final controller = build(request: _request);
    controller.code.text = '123456';
    controller.hasError.value = true;
    pass(controller, 200);
    expect(controller.isExpired.value, isTrue);
    await controller.resend(l10n);

    expect(controller.code.text, isEmpty);
    expect(controller.hasError.value, isFalse);
    expect(controller.isExpired.value, isFalse);
  });

  test('the wait the server asks for is counted down', () async {
    final controller = build(request: _request);
    pass(controller, 60);
    repository.refusal = AppException(
      statusCode: ApiCode.otpTooMany,
      message: 'too many',
      data: {'retryAfterSeconds': 90},
    );
    await controller.resend(l10n);

    expect(controller.secondsToResend.value, 90);
    expect(controller.canResend, isFalse);
    expect(controller.isResending.value, isFalse);
    expect(AppNotice.current.value?.message, l10n.otpTooManyWait(90));
  });

  test('a wrong code is cleared, an expired one opens resend', () async {
    final controller = build(request: _request);
    controller.code.text = '111111';
    repository.refusal = AppException(
      statusCode: ApiCode.otpInvalid,
      message: 'wrong',
    );
    await controller.submit(l10n);
    expect(controller.code.text, isEmpty);
    expect(controller.hasError.value, isTrue);
    expect(controller.canResend, isFalse);

    controller.code.text = '222222';
    repository.refusal = AppException(
      statusCode: ApiCode.otpExpired,
      message: 'expired',
    );
    await controller.submit(l10n);
    expect(controller.isExpired.value, isTrue);
    expect(controller.canResend, isTrue);
  });

  test('fewer than six digits are not sent', () async {
    final controller = build(request: _request);
    controller.code.text = '12345';
    await controller.submit(l10n);

    expect(repository.calls, isEmpty);
  });

  testWidgets('the right code registers, or carries the reset token on', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: '/start',
        getPages: [
          for (final name in [
            '/start',
            RouterName.mainLogin,
            RouterName.login,
            RouterName.newPassword,
          ])
            GetPage(name: name, page: () => const Scaffold()),
        ],
      ),
    );

    final reset = create()..code.text = '123456';
    await reset.submit(l10n);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, RouterName.newPassword);
    expect(Get.arguments, {'email': 'a@b.vn', 'resetToken': 'reset-token'});

    final register = create(request: _request)..code.text = '654321';
    await register.submit(l10n);
    await tester.pumpAndSettle();
    expect(repository.registered?.otp, '654321');
    expect(repository.registered?.email, 'a@b.vn');
    expect(Get.currentRoute, RouterName.login);
    expect(Get.arguments, {'email': 'a@b.vn'});

    // Their timers have to stop inside the test.
    reset.dispose();
    register.dispose();
  });
}
