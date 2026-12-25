/// Input rules shared by the authentication forms. Pure functions: each
/// returns what is wrong, and the view turns that into a localized sentence.
enum FieldError {
  nameRequired,
  nameLength,
  emailRequired,
  emailInvalid,
  phoneRequired,
  phoneInvalid,
  birthDateRequired,
  birthDateRange,
  passwordRequired,
  passwordLength,
  loginPasswordRequired,
  identifierRequired,
  identifierInvalid,
  confirmRequired,
  confirmMismatch,
}

class Validators {
  const Validators._();

  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final RegExp _vietnamPhone = RegExp(r'^\+84[1-9][0-9]{8}$');

  static const int nameMin = 2;
  static const int nameMax = 50;
  static const int emailMax = 255;
  static const int passwordMin = 6;
  static const int passwordMax = 72;
  static final DateTime earliestBirthDate = DateTime(1900);

  static String normalizeName(String value) =>
      value.trim().replaceAll(RegExp(r'\s+'), ' ');

  static String normalizeEmail(String value) =>
      value.replaceAll(RegExp(r'\s'), '').toLowerCase();

  /// Drops spaces, dots and dashes and the leading 0, then prefixes +84.
  /// Returns an empty string for an empty input.
  static String normalizePhone(String value) {
    var digits = value.replaceAll(RegExp(r'[\s.\-()]'), '');
    if (digits.isEmpty) return '';
    if (digits.startsWith('+84')) {
      digits = digits.substring(3);
    } else if (digits.startsWith('84') && digits.length == 11) {
      digits = digits.substring(2);
    }
    if (digits.startsWith('0')) digits = digits.substring(1);
    return '+84$digits';
  }

  /// The login identifier as it is sent: an email, or a +84 phone number.
  static String normalizeIdentifier(String value) =>
      value.contains('@') ? normalizeEmail(value) : normalizePhone(value);

  static FieldError? name(String value) {
    final name = normalizeName(value);
    if (name.isEmpty) return FieldError.nameRequired;
    if (name.length < nameMin || name.length > nameMax) {
      return FieldError.nameLength;
    }
    return null;
  }

  static FieldError? email(String value) {
    final email = normalizeEmail(value);
    if (email.isEmpty) return FieldError.emailRequired;
    if (email.length > emailMax || !_email.hasMatch(email)) {
      return FieldError.emailInvalid;
    }
    return null;
  }

  static FieldError? phone(String value) {
    final phone = normalizePhone(value);
    if (phone.isEmpty) return FieldError.phoneRequired;
    return _vietnamPhone.hasMatch(phone) ? null : FieldError.phoneInvalid;
  }

  static FieldError? birthDate(DateTime? value, {required DateTime today}) {
    if (value == null) return FieldError.birthDateRequired;
    final lastMoment = DateTime(today.year, today.month, today.day);
    if (value.isBefore(earliestBirthDate) || value.isAfter(lastMoment)) {
      return FieldError.birthDateRange;
    }
    return null;
  }

  /// A new password. It is never trimmed.
  static FieldError? password(String value) {
    if (value.isEmpty) return FieldError.passwordRequired;
    if (value.length < passwordMin || value.length > passwordMax) {
      return FieldError.passwordLength;
    }
    return null;
  }

  /// Signing in only asks for something to be there.
  static FieldError? loginPassword(String value) =>
      value.isEmpty ? FieldError.loginPasswordRequired : null;

  static FieldError? identifier(String value) {
    final input = value.trim();
    if (input.isEmpty) return FieldError.identifierRequired;
    final invalid = input.contains('@')
        ? email(input) != null
        : phone(input) != null;
    return invalid ? FieldError.identifierInvalid : null;
  }

  static FieldError? confirmation(String password, String confirmation) {
    if (confirmation.isEmpty) return FieldError.confirmRequired;
    return password == confirmation ? null : FieldError.confirmMismatch;
  }
}
