import 'package:app/src/core/color/app_palette.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Labelled input with a leading icon, an optional prefix and trailing
/// action, and the error or help line underneath.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    this.focusNode,
    this.errorText,
    this.helpText,
    this.hintText,
    this.prefixText,
    this.trailingIcon,
    this.trailingLabel,
    this.onTrailingTap,
    this.obscureText = false,
    this.readOnly = false,
    this.onTap,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String? errorText;
  final String? helpText;
  final String? hintText;
  final String? prefixText;
  final IconData? trailingIcon;
  final String? trailingLabel;
  final VoidCallback? onTrailingTap;
  final bool obscureText;
  final bool readOnly;
  final VoidCallback? onTap;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool autofocus;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  FocusNode? _ownFocus;
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_repaint);
  }

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_repaint);
      _focus.addListener(_repaint);
    }
  }

  void _repaint() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    (widget.focusNode ?? _ownFocus)?.removeListener(_repaint);
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final focused = _focus.hasFocus && !widget.readOnly;
    final error = widget.errorText;
    final borderColor = error != null
        ? palette.error
        : focused
        ? palette.accent
        : palette.line;
    final valueStyle = palette.text(16);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          widget.label,
          style: palette.text(
            13,
            weight: FontWeight.w500,
            color: palette.muted,
          ),
        ),
        SizedBox(height: 6.dp),
        GestureDetector(
          onTap: () {
            widget.onTap?.call();
            if (!widget.readOnly) _focus.requestFocus();
          },
          child: Container(
            constraints: BoxConstraints(minHeight: 52.dp),
            padding: EdgeInsets.symmetric(horizontal: 14.dp),
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(16.dp),
              border: Border.all(
                color: borderColor,
                width: error != null || focused ? 1.6 : 1,
              ),
              boxShadow: focused
                  ? <BoxShadow>[
                      BoxShadow(
                        color: (error != null ? palette.error : palette.action)
                            .withValues(alpha: 0.14),
                        spreadRadius: 3,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  widget.icon,
                  size: 20.dp,
                  color: focused ? palette.accent : palette.muted,
                ),
                SizedBox(width: 12.dp),
                if (widget.prefixText != null) ...<Widget>[
                  Text(
                    widget.prefixText!,
                    style: palette.text(16, weight: FontWeight.w500),
                  ),
                  Container(
                    width: 1,
                    height: 22.dp,
                    margin: EdgeInsets.symmetric(horizontal: 12.dp),
                    color: palette.line,
                  ),
                ],
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    enabled: widget.enabled,
                    autofocus: widget.autofocus,
                    readOnly: widget.readOnly,
                    canRequestFocus: !widget.readOnly,
                    onTap: widget.onTap,
                    obscureText: widget.obscureText,
                    keyboardType: widget.keyboardType,
                    textInputAction: widget.textInputAction,
                    textCapitalization: widget.textCapitalization,
                    autocorrect: false,
                    autofillHints: widget.autofillHints,
                    inputFormatters: widget.inputFormatters,
                    onChanged: widget.onChanged,
                    onSubmitted: widget.onSubmitted,
                    scrollPadding: EdgeInsets.all(80.dp),
                    cursorColor: palette.accent,
                    style: valueStyle,
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: widget.hintText,
                      hintStyle: valueStyle.copyWith(color: palette.muted),
                    ),
                  ),
                ),
                if (widget.trailingIcon != null)
                  Semantics(
                    button: widget.onTrailingTap != null,
                    label: widget.trailingLabel,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onTrailingTap ?? widget.onTap,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(10.dp, 12.dp, 0, 12.dp),
                        child: Icon(
                          widget.trailingIcon,
                          size: 20.dp,
                          color: palette.muted,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (error != null) ...<Widget>[
          SizedBox(height: 5.dp),
          Semantics(
            liveRegion: true,
            child: Row(
              children: <Widget>[
                Icon(
                  CupertinoIcons.exclamationmark_circle_fill,
                  size: 14.dp,
                  color: palette.error,
                ),
                SizedBox(width: 6.dp),
                Expanded(
                  child: Text(
                    error,
                    style: palette.text(13, color: palette.error),
                  ),
                ),
              ],
            ),
          ),
        ] else if (widget.helpText != null) ...<Widget>[
          SizedBox(height: 5.dp),
          Text(widget.helpText!, style: palette.text(13, color: palette.muted)),
        ],
      ],
    );
  }
}
