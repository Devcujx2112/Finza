import 'dart:async';

import 'package:app/domain/entities/user/user.dart';
import 'package:app/domain/repositories/login_repository.dart';
import 'package:app/domain/usecases/login_usecase.dart';
import 'package:app/l10n/app_localizations_vi.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/core/widget/app_notice.dart';
import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/feature/auth/login/login_controller.dart';
import 'package:flutter_test/flutter_test.dart';

const _user = User(
  userId: '7',
  email: 'a@b.vn',
  password: '',
  dateOfBirth: '',
  phoneNumber: '',
  fullName: 'An',
  role: '',
  avatar: '',
  accessToken: 't',
  refreshToken: 'r',
  hasSetupSpendingConfig: true,
);

class _Repository implements LoginRepository {
  final List<(String, String)> calls = [];
  Future<User?> Function() answer = () async => _user;

  @override
  Future<User?> login(String identifier, String password) {
    calls.add((identifier, password));
    return answer();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Storage implements TokenStorage {
  bool? remember;
  String? email;

  @override
  Future<bool?> getRememberPassword() async => remember;
  @override
  Future<String?> getEmail() async => email;
  @override
  Future<void> saveRememberPassword(bool value) async => remember = value;
  @override
  Future<void> saveEmail(String value) async => email = value;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final l10n = AppLocalizationsVi();
  late _Repository repository;
  late _Storage storage;
  late List<User> signedIn;
  late LoginController controller;

  setUp(() {
    AppNotice.dismiss();
    repository = _Repository();
    storage = _Storage();
    signedIn = [];
    controller = LoginController(
      usecase: LoginUsecase(repository),
      storage: storage,
      onSignedIn: (user) async => signedIn.add(user),
    );
    addTearDown(controller.dispose);
  });

  void fill(String identifier, String password) {
    controller.identifier.controller.text = identifier;
    controller.password.controller.text = password;
  }

  test('an empty form is not sent', () async {
    await controller.submit(l10n);

    expect(repository.calls, isEmpty);
    expect(controller.identifier.error.value, isNotNull);
    expect(controller.password.error.value, isNotNull);
  });

  test('signs in with a normalized phone number', () async {
    fill('0912345678', 'secret1');
    await controller.submit(l10n);

    expect(repository.calls, [('+84912345678', 'secret1')]);
    expect(signedIn, [_user]);
    expect(controller.isLoading.value, isFalse);
  });

  test('a second tap while signing in is ignored', () async {
    final pending = Completer<User?>();
    repository.answer = () => pending.future;
    fill('a@b.vn', 'secret1');

    final first = controller.submit(l10n);
    await controller.submit(l10n);
    pending.complete(_user);
    await first;

    expect(repository.calls, hasLength(1));
    expect(signedIn, hasLength(1));
  });

  for (final code in [
    ApiCode.unauthorized,
    ApiCode.emailNotExists,
    ApiCode.wrongPassword,
  ]) {
    test('refusal $code does not say which field was wrong', () async {
      repository.answer = () async =>
          throw AppException(statusCode: code, message: 'server text');
      fill('a@b.vn', 'secret1');
      await controller.submit(l10n);

      expect(AppNotice.current.value?.message, l10n.wrongCredentials);
      expect(signedIn, isEmpty);
      expect(controller.isLoading.value, isFalse);
    });
  }

  test('no network is a warning and the form can be sent again', () async {
    repository.answer = () async =>
        throw AppException(message: 'offline', isNetwork: true);
    fill('a@b.vn', 'secret1');
    await controller.submit(l10n);
    expect(AppNotice.current.value?.type, AppNoticeType.warning);

    repository.answer = () async => _user;
    await controller.submit(l10n);
    expect(signedIn, [_user]);
  });

  test('the identifier is kept only when asked', () async {
    fill('a@b.vn', 'secret1');
    controller.remember.value = true;
    await controller.submit(l10n);
    expect(storage.email, 'a@b.vn');

    controller.remember.value = false;
    await controller.submit(l10n);
    expect(storage.email, isEmpty);
  });

  test('a prefilled identifier wins over the remembered one', () async {
    storage
      ..remember = true
      ..email = 'old@b.vn';
    await controller.load(prefill: 'new@b.vn');

    expect(controller.identifier.text, 'new@b.vn');
    expect(controller.remember.value, isTrue);
  });
}
