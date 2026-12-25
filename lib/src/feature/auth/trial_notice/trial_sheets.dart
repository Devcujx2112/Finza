import 'dart:async';

import 'package:app/gen/assets.gen.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/src/core/color/app_colors.dart';
import 'package:app/src/core/color/app_palette.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:app/src/core/widget/app_button.dart';
import 'package:app/src/core/widget/app_sheet.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The two ways out of a trial: keep the data in a new account, or start
/// over.
class TrialChoiceSheet extends StatefulWidget {
  const TrialChoiceSheet({
    super.key,
    required this.endsAt,
    required this.expired,
    required this.onKeepData,
    required this.onStartNew,
    required this.onLater,
    required this.onExpired,
    this.clock = DateTime.now,
  });

  final DateTime? endsAt;
  final bool expired;
  final VoidCallback onKeepData;
  final VoidCallback onStartNew;
  final VoidCallback onLater;

  /// The countdown reached zero while the sheet was open.
  final VoidCallback onExpired;
  final DateTime Function() clock;

  @override
  State<TrialChoiceSheet> createState() => _TrialChoiceSheetState();
}

class _TrialChoiceSheetState extends State<TrialChoiceSheet> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (!widget.expired && widget.endsAt != null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        if (_left <= Duration.zero) {
          _timer?.cancel();
          widget.onExpired();
        } else {
          setState(() {});
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Duration get _left =>
      widget.endsAt?.difference(widget.clock()) ?? Duration.zero;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = AppPalette.of(context);
    final endsAt = widget.endsAt?.toLocal();
    final body = widget.expired || endsAt == null
        ? l10n.trialChooseHow
        : l10n.trialDeadline(
            DateFormat('HH:mm').format(endsAt),
            DateFormat('d/M').format(endsAt),
          );

    return AppSheet(
      header: _Header(expired: widget.expired, left: _left),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(body, style: palette.text(15, color: palette.muted)),
          SizedBox(height: 16.dp),
          _Choice(
            icon: CupertinoIcons.person_badge_plus_fill,
            title: l10n.trialKeepTitle,
            description: l10n.trialKeepBody,
            isPrimary: true,
            onTap: widget.onKeepData,
          ),
          _Choice(
            icon: CupertinoIcons.trash_fill,
            title: l10n.trialNewTitle,
            description: l10n.trialNewBody,
            isRisk: true,
            onTap: widget.onStartNew,
          ),
          if (!widget.expired)
            AppButton(
              label: l10n.later,
              kind: AppButtonKind.text,
              color: palette.muted,
              onPressed: widget.onLater,
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.expired, required this.left});

  final bool expired;
  final Duration left;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = AppPalette.of(context);
    final white = AppColors.whiteColor;
    final faded = white.withValues(alpha: 0.8);
    // Rounded up, so a trial with 40 seconds left still reads one minute.
    final minutes = (left.inSeconds / 60).ceil().clamp(0, 24 * 60);

    return Container(
      constraints: BoxConstraints(minHeight: 196.dp),
      decoration: const BoxDecoration(gradient: AppPalette.brandGradient),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -10.dp,
            top: 10.dp,
            child: ExcludeSemantics(
              child: Assets.images.imgOnboard.image(
                width: 180.dp,
                height: 176.dp,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24.dp, 44.dp, 24.dp, 20.dp),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.dp,
                    vertical: 5.dp,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.amberBadge,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        expired
                            ? CupertinoIcons.lock_fill
                            : CupertinoIcons.clock_fill,
                        size: 13.dp,
                        color: AppColors.amberBadgeText,
                      ),
                      SizedBox(width: 5.dp),
                      Text(
                        expired ? l10n.trialExpired : l10n.trialEndingSoon,
                        style: palette.text(
                          12,
                          weight: FontWeight.w700,
                          color: AppColors.amberBadgeText,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12.dp),
                if (expired)
                  SizedBox(
                    width: 220.dp,
                    child: Text(
                      l10n.trialEndedTitle,
                      style: palette.text(
                        26,
                        weight: FontWeight.w700,
                        color: white,
                        height: 1.2,
                      ),
                    ),
                  )
                else ...<Widget>[
                  Text(
                    l10n.trialTimeLeft,
                    style: palette.text(
                      14,
                      weight: FontWeight.w500,
                      color: faded,
                    ),
                  ),
                  SizedBox(height: 8.dp),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _count(palette, '${minutes ~/ 60}', l10n.hoursUnit),
                      SizedBox(width: 8.dp),
                      _count(palette, '${minutes % 60}', l10n.minutesUnit),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _count(AppPalette palette, String value, String unit) => Container(
    width: 68.dp,
    padding: EdgeInsets.symmetric(vertical: 8.dp),
    decoration: BoxDecoration(
      color: AppColors.white10,
      borderRadius: BorderRadius.circular(16.dp),
    ),
    child: Column(
      children: <Widget>[
        Text(
          value,
          style: palette.text(
            24,
            weight: FontWeight.w700,
            color: AppColors.whiteColor,
            height: 1.2,
          ),
        ),
        Text(
          unit,
          style: palette.text(
            12,
            color: AppColors.whiteColor.withValues(alpha: 0.8),
          ),
        ),
      ],
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
    this.isPrimary = false,
    this.isRisk = false,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;
  final bool isPrimary;
  final bool isRisk;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final radius = BorderRadius.circular(16.dp);
    return Padding(
      padding: EdgeInsets.only(bottom: 12.dp),
      child: Semantics(
        button: true,
        child: Material(
          color: isPrimary ? palette.soft : palette.card,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: isPrimary ? palette.accent : palette.line,
              width: isPrimary ? 1.8 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.fromLTRB(14.dp, 16.dp, 12.dp, 16.dp),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 44.dp,
                    height: 44.dp,
                    decoration: BoxDecoration(
                      color: isPrimary ? palette.action : palette.errorSoft,
                      borderRadius: radius,
                    ),
                    child: Icon(
                      icon,
                      size: 22.dp,
                      color: isPrimary ? palette.onAction : palette.error,
                    ),
                  ),
                  SizedBox(width: 12.dp),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: palette.text(16, weight: FontWeight.w700),
                        ),
                        SizedBox(height: 3.dp),
                        Text(
                          description,
                          style: palette.text(
                            13,
                            color: isRisk ? palette.error : palette.muted,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 6.dp),
                  Icon(
                    CupertinoIcons.chevron_right,
                    size: 18.dp,
                    color: palette.muted,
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

/// Deleting cannot be undone, so it is confirmed.
class DiscardTrialSheet extends StatefulWidget {
  const DiscardTrialSheet({
    super.key,
    required this.onKeep,
    required this.onDelete,
  });

  final VoidCallback onKeep;
  final Future<void> Function() onDelete;

  @override
  State<DiscardTrialSheet> createState() => _DiscardTrialSheetState();
}

class _DiscardTrialSheetState extends State<DiscardTrialSheet> {
  bool _busy = false;

  Future<void> _delete() async {
    setState(() => _busy = true);
    await widget.onDelete();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppMessageSheet(
      icon: CupertinoIcons.trash_fill,
      destructive: true,
      title: l10n.deleteTrialTitle,
      body: l10n.deleteTrialBody,
      actions: <Widget>[
        AppButton(
          label: l10n.deleteTrialConfirm,
          kind: AppButtonKind.danger,
          isLoading: _busy,
          onPressed: _delete,
        ),
        SizedBox(height: 10.dp),
        AppButton(
          label: l10n.trialKeepData,
          kind: AppButtonKind.outline,
          isEnabled: !_busy,
          onPressed: widget.onKeep,
        ),
      ],
    );
  }
}
