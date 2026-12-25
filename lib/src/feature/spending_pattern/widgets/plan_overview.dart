import 'dart:math' as math;

import 'package:app/domain/entities/onboarding_setup/onboarding_setup_config.dart';
import 'package:app/domain/entities/spending_pattern/spending_pattern.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/src/core/color/app_colors.dart';
import 'package:app/src/feature/spending_pattern/widgets/spending_pattern_labels.dart';
import 'package:app/src/feature/spending_pattern/widgets/spending_pattern_tokens.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One colour per group, shared by the overview bar and the rows below it so
/// a slice can be matched to its group at a glance.
class PlanColors {
  const PlanColors._();

  static const Color fixed = AppColors.notificationWarning;

  static const List<Color> _categories = <Color>[
    AppColors.homeAccentBlue,
    AppColors.homeAccentOrange,
    AppColors.planViolet,
  ];

  static const List<Color> _custom = <Color>[
    AppColors.planTeal,
    AppColors.planPink,
    AppColors.accentGreen,
  ];

  static Color category(SetupCategory category) =>
      _categories[category.index % _categories.length];

  static Color custom(int index) => _custom[index % _custom.length];

  static IconData icon(SetupCategory category) => switch (category) {
    SetupCategory.transport => Icons.directions_car_rounded,
    SetupCategory.shopping => Icons.shopping_bag_rounded,
    SetupCategory.entertainment => Icons.sports_esports_rounded,
  };
}

/// The figure the whole screen is about: a ring showing where the spending
/// budget goes, with what is still waiting to be split in the middle.
class PlanDonut extends StatelessWidget {
  const PlanDonut({super.key, required this.tokens, required this.draft});

  final SpendingPatternTokens tokens;
  final SpendingPattern draft;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final l10n = AppLocalizations.of(context)!;
    final budget = math.max(0.0, draft.spendingBudget);
    final used = draft.totalFixedExpenses + draft.allocatedTotal;
    final left = budget - used;
    final total = math.max(budget, used);
    final size = 190.r;

    final slices = <(Color, double)>[
      (PlanColors.fixed, draft.totalFixedExpenses),
      for (final category in SetupCategory.values)
        (PlanColors.category(category), draft.amountFor(category)),
      for (final (index, item) in draft.customCategories.indexed)
        (PlanColors.custom(index), item.amount),
    ];

    return Column(
      children: <Widget>[
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RingPainter(
              slices: <(Color, double)>[
                for (final (color, amount) in slices)
                  if (amount > 0 && total > 0) (color, amount / total),
              ],
              track: t.isDark ? AppColors.white10 : AppColors.homeBudgetTrack,
              stroke: 18.r,
            ),
            child: Padding(
              padding: EdgeInsets.all(30.r),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    left < 0
                        ? l10n.spendingPatternOver
                        : l10n.spendingPatternUnallocated,
                    textAlign: TextAlign.center,
                    style: t.text(12, color: t.secondaryText),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      SpendingPatternLabels.amount(left.abs()),
                      style: t.text(
                        22,
                        weight: FontWeight.w700,
                        color: left < 0 ? t.danger : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 10.h),
        Text(
          l10n.spendingPatternAllocated(
            SpendingPatternLabels.amount(used),
            SpendingPatternLabels.amount(budget),
          ),
          textAlign: TextAlign.center,
          style: t.text(12.5, color: t.secondaryText),
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.slices,
    required this.track,
    required this.stroke,
  });

  /// Colour and fraction of the whole ring.
  final List<(Color, double)> slices;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawArc(rect, 0, math.pi * 2, false, paint);

    const gap = 0.025;
    var start = -math.pi / 2;
    for (final (color, fraction) in slices) {
      final sweep = fraction * math.pi * 2;
      paint.color = color;
      canvas.drawArc(rect, start, math.max(0.01, sweep - gap), false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      !listEquals(old.slices, slices) || old.track != track;
}

/// Income and saving goal side by side. Tapping one opens its input.
class PlanIncomeCard extends StatelessWidget {
  const PlanIncomeCard({super.key, required this.tokens, required this.items});

  final SpendingPatternTokens tokens;
  final List<PlanIncomeItem> items;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    return Container(
      decoration: t.card(),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final (index, item) in items.indexed) ...<Widget>[
                if (index > 0)
                  VerticalDivider(
                    width: 1,
                    color: t.border,
                    indent: 14.h,
                    endIndent: 14.h,
                  ),
                Expanded(child: _cell(t, item)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _cell(SpendingPatternTokens t, PlanIncomeItem item) => Semantics(
    button: true,
    child: InkWell(
      onTap: item.onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 2,
                    style: t.text(12, color: t.secondaryText),
                  ),
                ),
                Icon(Icons.edit_outlined, size: 14.sp, color: t.link),
              ],
            ),
            SizedBox(height: 4.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                SpendingPatternLabels.amount(item.amount),
                style: t.text(
                  16,
                  weight: FontWeight.w700,
                  color: item.hasError ? t.danger : null,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class PlanIncomeItem {
  const PlanIncomeItem({
    required this.label,
    required this.amount,
    required this.onTap,
    this.hasError = false,
  });

  final String label;
  final double amount;
  final VoidCallback onTap;
  final bool hasError;
}

/// One line of the plan: a coloured dot with an icon, the name with its share
/// of the budget, and the amount.
class PlanRow extends StatelessWidget {
  const PlanRow({
    super.key,
    required this.tokens,
    required this.color,
    required this.icon,
    required this.label,
    required this.amount,
    required this.share,
    required this.onTap,
  });

  final SpendingPatternTokens tokens;
  final Color color;
  final Widget icon;
  final String label;
  final double amount;
  final double share;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 11.h),
        child: Row(
          children: <Widget>[
            Container(
              width: 40.r,
              height: 40.r,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: icon,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.text(14, weight: FontWeight.w600),
                  ),
                  Text(
                    '${(share * 100).round()}%',
                    style: t.text(11.5, color: t.secondaryText),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              SpendingPatternLabels.amount(amount),
              style: t.text(14, weight: FontWeight.w700),
            ),
            SizedBox(width: 2.w),
            Icon(
              Icons.chevron_right_rounded,
              size: 20.sp,
              color: t.secondaryText,
            ),
          ],
        ),
      ),
    );
  }
}
