import 'package:app/src/core/constant/validators.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// One input of a form: its text, focus and current problem.
class AuthField {
  AuthField(this.validate, {bool validateOnBlur = true}) {
    if (validateOnBlur) focus.addListener(_onFocus);
    controller.addListener(_onText);
  }

  final FieldError? Function(String value) validate;
  final TextEditingController controller = TextEditingController();
  final FocusNode focus = FocusNode();
  final Rxn<FieldError> error = Rxn<FieldError>();

  /// Lets the form scroll to this field.
  final GlobalKey key = GlobalKey();

  bool _hadFocus = false;

  String get text => controller.text;

  void _onFocus() {
    if (focus.hasFocus) {
      _hadFocus = true;
    } else if (_hadFocus) {
      check();
    }
  }

  /// A shown error goes away as soon as the value is right.
  void _onText() {
    if (error.value != null) error.value = validate(text);
  }

  bool check() {
    error.value = validate(text);
    return error.value == null;
  }

  void dispose() {
    focus.removeListener(_onFocus);
    controller.removeListener(_onText);
    focus.dispose();
    controller.dispose();
  }
}
