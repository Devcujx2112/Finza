import 'package:app/src/feature/onboarding_setup/widgets/setup_controls.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_currency.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_palette.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_typography.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:app/src/core/widget/app_text_field.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SetupAmountField extends StatefulWidget {
  const SetupAmountField({
    super.key,
    required this.controller,
    required this.palette,
    required this.onChanged,
    this.label,
    this.hintText = '0',
    this.isLarge = false,
    this.autofocus = false,
    this.alignEnd = false,
    this.textInputAction = TextInputAction.done,
    this.onText,
  });

  final TextEditingController controller;
  final SetupPalette palette;
  final ValueChanged<double> onChanged;

  /// The typed text, to tell an empty field from a typed zero.
  final ValueChanged<String>? onText;
  final String? label;
  final String hintText;
  final bool isLarge;
  final bool autofocus;

  final bool alignEnd;
  final TextInputAction textInputAction;

  @override
  State<SetupAmountField> createState() => _SetupAmountFieldState();
}

class _SetupAmountFieldState extends State<SetupAmountField> {
  late final FocusNode _focusNode = FocusNode()..addListener(_onFocusChanged);
  bool _hasFocus = false;

  void _onFocusChanged() {
    if (!mounted) return;
    setState(() => _hasFocus = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final valueStyle = widget.isLarge
        ? SetupText.amount(palette)
        : SetupText.ledgerValue(palette).copyWith(fontSize: 16.dp);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (widget.label != null) ...<Widget>[
          Text(widget.label!, style: SetupText.fieldLabel(palette)),
          SizedBox(height: 6.dp),
        ],
        AnimatedContainer(
          duration: SetupMotion.resolve(context, SetupMotion.selection),
          curve: SetupMotion.curve,
          constraints: BoxConstraints(minHeight: (widget.isLarge ? 68 : 48).dp),
          padding: EdgeInsets.symmetric(
            horizontal: (widget.isLarge ? 18 : 14).dp,
          ),
          decoration: BoxDecoration(
            color: palette.fieldSurface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: _hasFocus ? palette.accent : palette.border,
              width: _hasFocus ? 1.6.w : 1.w,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  autofocus: widget.autofocus,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                    signed: false,
                  ),
                  textInputAction: widget.textInputAction,
                  inputFormatters: <TextInputFormatter>[
                    ThousandsSeparatorFormatter(),
                  ],
                  style: valueStyle,
                  textAlign: widget.alignEnd ? TextAlign.end : TextAlign.start,
                  cursorColor: palette.accentStrong,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 8.dp),
                    hintText: widget.hintText,
                    hintStyle: valueStyle.copyWith(
                      color: palette.secondaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onChanged: (value) {
                    widget.onChanged(SetupCurrency.parse(value));
                    widget.onText?.call(value);
                  },
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                SetupCurrency.symbol,
                style: valueStyle.copyWith(
                  color: palette.secondaryText,
                  fontSize: (widget.isLarge ? 18 : 16).dp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SetupTextField extends StatelessWidget {
  const SetupTextField({
    super.key,
    required this.controller,
    required this.palette,
    required this.label,
    required this.hintText,
    this.autofocus = false,
    this.onChanged,
    this.textInputAction = TextInputAction.next,
  });

  final TextEditingController controller;
  final SetupPalette palette;
  final String label;
  final String hintText;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) => AppTextField(
    label: label,
    icon: CupertinoIcons.tag,
    controller: controller,
    hintText: hintText,
    autofocus: autofocus,
    textInputAction: textInputAction,
    textCapitalization: TextCapitalization.sentences,
    inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(40)],
    onChanged: onChanged,
  );
}
