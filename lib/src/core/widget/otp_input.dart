import 'package:app/src/core/color/app_palette.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Six boxes drawn over one real text field, so pasting and the system's code
/// autofill work. Anything that is not a digit is dropped.
class OtpInput extends StatefulWidget {
  const OtpInput({
    super.key,
    required this.controller,
    required this.onCompleted,
    this.onChanged,
    this.focusNode,
    this.hasError = false,
    this.enabled = true,
    this.length = 6,
    this.semanticLabel,
  });

  final TextEditingController controller;
  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;
  final bool hasError;
  final bool enabled;
  final int length;
  final String? semanticLabel;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  FocusNode? _ownFocus;
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());
  String _last = '';

  @override
  void initState() {
    super.initState();
    _last = widget.controller.text;
    widget.controller.addListener(_onText);
    _focus.addListener(_repaint);
  }

  void _repaint() {
    if (mounted) setState(() {});
  }

  void _onText() {
    final text = widget.controller.text;
    if (text != _last) {
      _last = text;
      widget.onChanged?.call(text);
      if (text.length == widget.length) widget.onCompleted(text);
    }
    _repaint();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onText);
    _focus.removeListener(_repaint);
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final text = widget.controller.text;
    final active = text.length.clamp(0, widget.length - 1);

    return Stack(
      children: <Widget>[
        ExcludeSemantics(
          child: Row(
            children: <Widget>[
              for (var i = 0; i < widget.length; i++) ...<Widget>[
                if (i > 0) SizedBox(width: 10.dp),
                Expanded(child: _box(palette, i, text, i == active)),
              ],
            ],
          ),
        ),
        Positioned.fill(
          child: Semantics(
            label: widget.semanticLabel,
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              enabled: widget.enabled,
              autofocus: true,
              expands: true,
              maxLines: null,
              showCursor: false,
              keyboardType: TextInputType.number,
              autofillHints: const <String>[AutofillHints.oneTimeCode],
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(widget.length),
              ],
              style: const TextStyle(color: Colors.transparent, height: 1),
              decoration: const InputDecoration(
                border: InputBorder.none,
                counterText: '',
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _box(AppPalette palette, int index, String text, bool isActive) {
    final focused = isActive && _focus.hasFocus;
    return Container(
      height: 62.dp,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(16.dp),
        border: Border.all(
          color: widget.hasError
              ? palette.error
              : focused
              ? palette.accent
              : palette.line,
          width: focused || widget.hasError ? 1.8 : 1,
        ),
        boxShadow: focused
            ? <BoxShadow>[
                BoxShadow(
                  color: palette.action.withValues(alpha: 0.14),
                  spreadRadius: 3,
                ),
              ]
            : null,
      ),
      child: index < text.length
          ? Text(text[index], style: palette.text(26, weight: FontWeight.w700))
          : focused && index == text.length
          ? Container(width: 2, height: 26.dp, color: palette.accent)
          : null,
    );
  }
}
