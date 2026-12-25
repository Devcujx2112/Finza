import 'package:app/src/feature/onboarding_setup/widgets/setup_palette.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_typography.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:app/src/core/widget/app_button.dart';
import 'package:app/src/core/widget/app_scaffold.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SetupMotion {
  const SetupMotion._();

  static const Duration selection = Duration(milliseconds: 180);
  static const Duration reveal = Duration(milliseconds: 240);
  static const Duration stepChange = Duration(milliseconds: 280);
  static const Curve curve = Curves.easeOutCubic;

  static Duration resolve(BuildContext context, Duration duration) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false
      ? Duration.zero
      : duration;
}

class SetupPressable extends StatefulWidget {
  const SetupPressable({
    super.key,
    required this.onTap,
    required this.child,
    this.scale = 0.985,
  });

  final VoidCallback? onTap;
  final Widget child;
  final double scale;

  @override
  State<SetupPressable> createState() => _SetupPressableState();
}

class _SetupPressableState extends State<SetupPressable> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null || _isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _isPressed ? widget.scale : 1,
        duration: SetupMotion.resolve(context, SetupMotion.selection),
        curve: SetupMotion.curve,
        child: widget.child,
      ),
    );
  }
}

class SetupHeader extends StatelessWidget {
  const SetupHeader({
    super.key,
    required this.palette,
    required this.stepNumber,
    required this.stepCount,
    required this.canGoBack,
    required this.onBack,
    required this.backLabel,
  });

  final SetupPalette palette;
  final int stepNumber;
  final int stepCount;
  final bool canGoBack;
  final VoidCallback onBack;
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    // A single question is not counted.
    final counted = stepCount > 1;
    final progress = counted ? stepNumber / stepCount : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          height: 48.dp,
          child: Row(
            children: <Widget>[
              if (canGoBack)
                Semantics(
                  label: backLabel,
                  child: AppBackButton(onPressed: onBack),
                ),
              const Spacer(),
              if (counted)
                Text(
                  '$stepNumber / $stepCount',
                  style: SetupText.stepCounter(palette),
                ),
            ],
          ),
        ),
        if (counted) ...<Widget>[
          SizedBox(height: 10.dp),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
              duration: SetupMotion.resolve(context, SetupMotion.stepChange),
              curve: SetupMotion.curve,
              builder: (context, value, child) => LinearProgressIndicator(
                value: value,
                minHeight: 5.dp,
                backgroundColor: palette.progressTrack,
                valueColor: AlwaysStoppedAnimation<Color>(palette.actionFill),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class SetupStepHeader extends StatelessWidget {
  const SetupStepHeader({
    super.key,
    required this.title,
    this.description,
    required this.palette,
  });

  final String title;
  final String? description;
  final SetupPalette palette;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: SetupText.question(palette)),
        if (description != null) ...<Widget>[
          SizedBox(height: 10.h),
          Text(description!, style: SetupText.description(palette)),
        ],
      ],
    );
  }
}

class SetupSelectionTile extends StatelessWidget {
  const SetupSelectionTile({
    super.key,
    required this.title,
    required this.isSelected,
    required this.onTap,
    required this.palette,
    this.description,
    this.icon,
    this.compact = false,
  });

  final String title;
  final String? description;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;
  final SetupPalette palette;

  /// The smaller card used for a yes/no style choice.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final box = (compact ? 44 : 48).dp;
    return Semantics(
      button: true,
      selected: isSelected,
      child: SetupPressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: SetupMotion.resolve(context, SetupMotion.selection),
          curve: SetupMotion.curve,
          padding: EdgeInsets.all((compact ? 14 : 16).dp),
          decoration: BoxDecoration(
            color: palette.fieldSurface,
            borderRadius: BorderRadius.circular(16.dp),
            border: Border.all(
              color: isSelected ? palette.actionFill : palette.border,
              width: isSelected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Container(
                  width: box,
                  height: box,
                  decoration: BoxDecoration(
                    color: palette.accentSoft,
                    borderRadius: BorderRadius.circular(16.dp),
                  ),
                  child: Icon(
                    icon,
                    size: (compact ? 22 : 24).dp,
                    color: palette.accent,
                  ),
                ),
                SizedBox(width: (compact ? 12 : 14).dp),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: SetupText.optionTitle(palette)),
                    if (description != null) ...<Widget>[
                      SizedBox(height: 3.dp),
                      Text(
                        description!,
                        style: compact
                            ? SetupText.optionBody(
                                palette,
                              ).copyWith(fontSize: 13.dp)
                            : SetupText.optionBody(palette),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 8.dp),
              Icon(
                isSelected
                    ? CupertinoIcons.checkmark_circle_fill
                    : CupertinoIcons.circle,
                size: 24.dp,
                color: isSelected ? palette.accent : palette.border,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SetupChoiceChip extends StatelessWidget {
  const SetupChoiceChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.palette,
    this.width,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final SetupPalette palette;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: SetupPressable(
        onTap: onTap,
        scale: 0.96,
        child: AnimatedContainer(
          duration: SetupMotion.resolve(context, SetupMotion.selection),
          curve: SetupMotion.curve,
          width: width,
          constraints: BoxConstraints(minHeight: 52.dp),
          padding: EdgeInsets.symmetric(horizontal: 8.dp, vertical: 8.dp),
          decoration: BoxDecoration(
            color: isSelected ? palette.actionFill : palette.fieldSurface,
            borderRadius: BorderRadius.circular(16.dp),
            border: Border.all(
              color: isSelected ? palette.actionFill : palette.border,
            ),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: SetupText.optionTitle(palette).copyWith(
                fontSize: 15.dp,
                fontWeight: FontWeight.w500,
                color: isSelected ? palette.onAccent : palette.primaryText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SetupPrimaryButton extends StatelessWidget {
  const SetupPrimaryButton({
    super.key,
    required this.label,
    required this.isEnabled,
    required this.onTap,
    required this.palette,
    this.isBusy = false,
  });

  final String label;
  final bool isEnabled;
  final VoidCallback onTap;
  final SetupPalette palette;
  final bool isBusy;

  @override
  Widget build(BuildContext context) => AppButton(
    label: label,
    isEnabled: isEnabled,
    isLoading: isBusy,
    onPressed: onTap,
  );
}

enum SetupMessageTone { guidance, error }

class SetupValidationMessage extends StatelessWidget {
  const SetupValidationMessage({
    super.key,
    required this.message,
    required this.palette,
    this.tone = SetupMessageTone.error,
  });

  final String? message;
  final SetupPalette palette;
  final SetupMessageTone tone;

  @override
  Widget build(BuildContext context) {
    final text = message;
    final isError = tone == SetupMessageTone.error;
    return AnimatedSize(
      duration: SetupMotion.resolve(context, SetupMotion.reveal),
      curve: SetupMotion.curve,
      alignment: Alignment.topCenter,
      child: text == null
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              margin: EdgeInsets.only(bottom: 12.h),
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
              decoration: BoxDecoration(
                color: isError ? palette.errorSurface : palette.fieldSurface,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    isError
                        ? Icons.error_outline_rounded
                        : Icons.info_outline_rounded,
                    size: 17.sp,
                    color: isError ? palette.errorText : palette.accentStrong,
                  ),
                  SizedBox(width: 9.w),
                  Expanded(
                    child: Text(
                      text,
                      style: SetupText.validation(palette).copyWith(
                        color: isError
                            ? palette.errorText
                            : palette.primaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class SetupPanel extends StatelessWidget {
  const SetupPanel({
    super.key,
    required this.child,
    required this.palette,
    this.padding,
  });

  final Widget child;
  final SetupPalette palette;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding:
          padding ?? EdgeInsets.symmetric(horizontal: 16.dp, vertical: 8.dp),
      decoration: BoxDecoration(
        color: palette.fieldSurface,
        borderRadius: BorderRadius.circular(16.dp),
        border: Border.all(color: palette.border),
      ),
      child: child,
    );
  }
}

class SetupLedgerRow extends StatelessWidget {
  const SetupLedgerRow({
    super.key,
    required this.label,
    required this.value,
    required this.palette,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final SetupPalette palette;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 7.h),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: isTotal
                  ? SetupText.ledgerValue(
                      palette,
                    ).copyWith(fontWeight: FontWeight.w600)
                  : SetupText.ledgerLabel(palette),
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            value,
            style: isTotal
                ? SetupText.ledgerValue(palette).copyWith(
                    color: palette.accentStrong,
                    fontSize: 17.dp,
                    fontWeight: FontWeight.w700,
                  )
                : SetupText.ledgerValue(palette),
          ),
        ],
      ),
    );
  }
}

class SetupHairline extends StatelessWidget {
  const SetupHairline({super.key, required this.palette});

  final SetupPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: EdgeInsets.symmetric(vertical: 8.h),
      color: palette.border,
    );
  }
}

class SetupRowAction extends StatelessWidget {
  const SetupRowAction({
    super.key,
    required this.palette,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final SetupPalette palette;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: SetupPressable(
        onTap: onTap,
        scale: 0.88,
        child: Padding(
          padding: EdgeInsets.all(10.w),
          child: Icon(icon, size: 20.sp, color: color ?? palette.secondaryText),
        ),
      ),
    );
  }
}

class SetupAddTile extends StatelessWidget {
  const SetupAddTile({
    super.key,
    required this.palette,
    required this.label,
    required this.onTap,
  });

  final SetupPalette palette;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: SetupPressable(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: palette.accent, width: 1.2.w),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                CupertinoIcons.add,
                size: 20.sp,
                color: palette.accentStrong,
              ),
              SizedBox(width: 8.w),
              Text(
                label,
                style: SetupText.optionTitle(
                  palette,
                ).copyWith(color: palette.accentStrong),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
