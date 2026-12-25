import 'package:app/src/core/constant/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 12, 24);

  test('name is trimmed, collapsed and 2 to 50 characters', () {
    expect(Validators.normalizeName('  Nguyễn   An '), 'Nguyễn An');
    expect(Validators.name('   '), FieldError.nameRequired);
    expect(Validators.name('A'), FieldError.nameLength);
    expect(Validators.name('A' * 51), FieldError.nameLength);
    expect(Validators.name('An'), isNull);
  });

  test('email is lower-cased and checked', () {
    expect(Validators.normalizeEmail(' An@Mail.COM '), 'an@mail.com');
    expect(Validators.email(''), FieldError.emailRequired);
    expect(Validators.email('an@mail'), FieldError.emailInvalid);
    expect(Validators.email('an@mail.com'), isNull);
  });

  test('phone numbers become +84', () {
    for (final input in ['0912 345 678', '+84912345678', '84912345678']) {
      expect(Validators.normalizePhone(input), '+84912345678', reason: input);
      expect(Validators.phone(input), isNull, reason: input);
    }
    expect(Validators.phone(''), FieldError.phoneRequired);
    expect(Validators.phone('0912345'), FieldError.phoneInvalid);
  });

  test('birth date lies between 1900 and today', () {
    FieldError? check(DateTime? date) =>
        Validators.birthDate(date, today: today);
    expect(check(null), FieldError.birthDateRequired);
    expect(check(DateTime(1899, 12, 31)), FieldError.birthDateRange);
    expect(check(DateTime(2026, 12, 25)), FieldError.birthDateRange);
    expect(check(DateTime(1900)), isNull);
    expect(check(today), isNull);
  });

  test('a new password has 6 to 72 characters, login only needs one', () {
    expect(Validators.password(''), FieldError.passwordRequired);
    expect(Validators.password('12345'), FieldError.passwordLength);
    expect(Validators.password('1' * 73), FieldError.passwordLength);
    expect(Validators.password('123456'), isNull);
    expect(Validators.loginPassword('1'), isNull);
    expect(Validators.loginPassword(''), FieldError.loginPasswordRequired);
  });

  test('the login identifier is an email or a phone number', () {
    expect(Validators.identifier(' '), FieldError.identifierRequired);
    expect(Validators.identifier('abc'), FieldError.identifierInvalid);
    expect(Validators.identifier('a@b.vn'), isNull);
    expect(Validators.identifier('0912345678'), isNull);
    expect(Validators.normalizeIdentifier('0912345678'), '+84912345678');
  });

  test('the confirmation must match', () {
    expect(Validators.confirmation('123456', ''), FieldError.confirmRequired);
    expect(
      Validators.confirmation('123456', '123457'),
      FieldError.confirmMismatch,
    );
    expect(Validators.confirmation('123456', '123456'), isNull);
  });
}
