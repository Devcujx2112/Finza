import 'package:app/src/core/color/app_colors.dart';
import 'package:app/src/core/color/app_palette.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:flutter/material.dart';

enum AppButtonKind { primary, outline, text, danger }

/// The one button of the shared UI. While [isLoading] it shows a spinner and
/// ignores taps.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = AppButtonKind.primary,
    this.isEnabled = true,
    this.isLoading = false,
    this.icon,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonKind kind;
  final bool isEnabled;
  final bool isLoading;
  final IconData? icon;

  /// Label colour of a [AppButtonKind.text] button.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final enabled = isEnabled && onPressed != null;
    final isText = kind == AppButtonKind.text;
    final filled =
        kind == AppButtonKind.primary || kind == AppButtonKind.danger;
    final Color fill = !filled
        ? Colors.transparent
        : !enabled
        ? palette.soft
        : kind == AppButtonKind.danger
        ? AppColors.setupErrorText
        : palette.action;
    final Color foreground = !enabled
        ? palette.muted
        : switch (kind) {
            AppButtonKind.primary || AppButtonKind.danger => palette.onAction,
            AppButtonKind.outline => palette.ink,
            AppButtonKind.text => color ?? palette.accent,
          };
    final radius = BorderRadius.circular(16.dp);

    return Semantics(
      button: true,
      enabled: enabled && !isLoading,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: filled && enabled
              ? <BoxShadow>[
                  BoxShadow(
                    color: fill.withValues(alpha: 0.26),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: fill,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: kind == AppButtonKind.outline
                ? BorderSide(color: palette.line, width: 1.4)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled && !isLoading ? onPressed : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: isText ? 48.dp : 54.dp),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.dp),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: isText ? MainAxisSize.min : MainAxisSize.max,
                  children: <Widget>[
                    if (isLoading)
                      SizedBox.square(
                        dimension: 22.dp,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: foreground,
                        ),
                      )
                    else ...<Widget>[
                      Flexible(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: palette.text(
                            isText ? 15 : 16,
                            weight: isText ? FontWeight.w600 : FontWeight.w700,
                            color: foreground,
                          ),
                        ),
                      ),
                      if (icon != null) ...<Widget>[
                        SizedBox(width: 8.dp),
                        Icon(icon, size: 18.dp, color: foreground),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A sentence followed by a link, such as "No account? Sign up".
class AppLinkLine extends StatelessWidget {
  const AppLinkLine({
    super.key,
    required this.question,
    required this.action,
    required this.onTap,
  });

  final String question;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 44.dp,
          child: Center(
            child: Text.rich(
              TextSpan(
                text: '$question ',
                style: palette.text(14, color: palette.muted),
                children: <TextSpan>[
                  TextSpan(
                    text: action,
                    style: palette.text(
                      14,
                      weight: FontWeight.w700,
                      color: palette.accent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
