import 'package:app/l10n/app_localizations.dart';
import 'package:app/src/core/constant/validators.dart';

String? fieldMessage(AppLocalizations l10n, FieldError? error) =>
    switch (error) {
      null => null,
      FieldError.nameRequired => l10n.errorNameRequired,
      FieldError.nameLength => l10n.errorNameLength,
      FieldError.emailRequired => l10n.errorEmailRequired,
      FieldError.emailInvalid => l10n.errorEmailInvalid,
      FieldError.phoneRequired => l10n.errorPhoneRequired,
      FieldError.phoneInvalid => l10n.errorPhoneInvalid,
      FieldError.birthDateRequired => l10n.errorBirthDateRequired,
      FieldError.birthDateRange => l10n.errorBirthDateRange,
      FieldError.passwordRequired => l10n.errorPasswordRequired,
      FieldError.passwordLength => l10n.errorPasswordLength,
      FieldError.loginPasswordRequired => l10n.errorLoginPasswordRequired,
      FieldError.identifierRequired => l10n.errorIdentifierRequired,
      FieldError.identifierInvalid => l10n.errorIdentifierInvalid,
      FieldError.confirmRequired => l10n.errorConfirmRequired,
      FieldError.confirmMismatch => l10n.errorConfirmMismatch,
    };
