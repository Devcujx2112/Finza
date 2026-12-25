import 'package:app/domain/entities/onboarding_setup/allocation_percent.dart';
import 'package:app/domain/entities/onboarding_setup/custom_category.dart';
import 'package:app/domain/entities/onboarding_setup/onboarding_setup_config.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/src/core/color/app_colors.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:app/src/feature/onboarding_setup/onboarding_setup_controller.dart';
import 'package:app/src/feature/onboarding_setup/widgets/category_icons.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_controls.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_currency.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_labels.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_palette.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_typography.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

/// Every category with its amount and share, and last the money none of them
/// has taken. The server is not told about that last row.
class AllocationList extends StatelessWidget {
  const AllocationList({
    super.key,
    required this.controller,
    required this.palette,
    this.onEdit,
    this.onRemove,
  });

  final OnboardingSetupController controller;
  final SetupPalette palette;

  /// Given where the user's own categories can still be changed.
  final ValueChanged<CustomCategory>? onEdit;
  final ValueChanged<CustomCategory>? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final allocations = controller.effectiveAllocations;
    final custom = controller.customCategories.toList();
    final rest = controller.unallocatedAmount;
    final amounts = <double>[
      for (final category in SetupCategory.values)
        allocations[category.id] ?? 0,
      for (final category in custom) category.amount,
      rest < 0 ? 0 : rest,
    ];
    final percents = allocationPercents(
      amounts,
      controller.remainingBudget < 0 ? 0 : controller.remainingBudget,
    );
    var index = 0;

    return SetupPanel(
      palette: palette,
      padding: EdgeInsets.symmetric(horizontal: 10.dp, vertical: 8.dp),
      child: Column(
        children: <Widget>[
          for (final category in SetupCategory.values)
            _row(
              leading: Icon(
                SetupLabels.categoryIcon(category),
                size: 19.dp,
                color: palette.accent,
              ),
              name: SetupLabels.category(l10n, category),
              amount: amounts[index],
              percent: percents[index++],
            ),
          for (final category in custom)
            _row(
              leading: CategoryEmoji(category.iconKey),
              name: category.name,
              amount: amounts[index],
              percent: percents[index++],
              actions: <Widget>[
                if (onEdit != null)
                  _action(
                    CupertinoIcons.pencil,
                    l10n.edit,
                    palette.secondaryText,
                    () => onEdit!(category),
                  ),
                if (onRemove != null)
                  _action(
                    CupertinoIcons.trash,
                    l10n.delete,
                    palette.errorText,
                    () => onRemove!(category),
                  ),
              ],
            ),
          UnallocatedRow(
            palette: palette,
            amount: rest,
            percent: percents[index],
          ),
        ],
      ),
    );
  }

  Widget _row({
    required Widget leading,
    required String name,
    required double amount,
    required int percent,
    List<Widget> actions = const <Widget>[],
  }) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 6.dp, vertical: 8.dp),
    child: Row(
      children: <Widget>[
        Container(
          width: 36.dp,
          height: 36.dp,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: palette.accentSoft,
            borderRadius: BorderRadius.circular(12.dp),
          ),
          child: leading,
        ),
        SizedBox(width: 12.dp),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: SetupText.ledgerValue(
                  palette,
                ).copyWith(fontSize: 15.dp, height: 1.25),
              ),
              Text(
                '$percent%',
                style: SetupText.ledgerLabel(
                  palette,
                ).copyWith(fontSize: 12.dp, height: 1.25),
              ),
            ],
          ),
        ),
        SizedBox(width: 8.dp),
        Text(
          SetupCurrency.format(amount),
          style: SetupText.optionTitle(palette).copyWith(fontSize: 15.dp),
        ),
        ...actions,
      ],
    ),
  );

  Widget _action(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) => Semantics(
    button: true,
    label: label,
    child: SetupPressable(
      onTap: onTap,
      scale: 0.88,
      child: Padding(
        padding: EdgeInsets.only(left: 12.dp, top: 8.dp, bottom: 8.dp),
        child: Icon(icon, size: 19.dp, color: color),
      ),
    ),
  );
}

/// What is left over, or by how much the categories overshoot.
class UnallocatedRow extends StatelessWidget {
  const UnallocatedRow({
    super.key,
    required this.palette,
    required this.amount,
    required this.percent,
  });

  final SetupPalette palette;
  final double amount;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isOver = amount < -0.5;
    return Container(
      margin: EdgeInsets.symmetric(vertical: 2.dp),
      padding: EdgeInsets.all(6.dp),
      decoration: BoxDecoration(
        color: isOver ? palette.errorSurface : palette.restSurface,
        borderRadius: BorderRadius.circular(12.dp),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 36.dp,
            height: 36.dp,
            decoration: BoxDecoration(
              color: isOver ? palette.errorText : palette.restIcon,
              borderRadius: BorderRadius.circular(12.dp),
            ),
            child: Icon(
              CupertinoIcons.tray_fill,
              size: 19.dp,
              color: AppColors.whiteColor,
            ),
          ),
          SizedBox(width: 12.dp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.spendingPatternUnallocated,
                  style: SetupText.optionTitle(
                    palette,
                  ).copyWith(fontSize: 15.dp, height: 1.25),
                ),
                Text(
                  '$percent%',
                  style: SetupText.ledgerLabel(
                    palette,
                  ).copyWith(fontSize: 12.dp, height: 1.25),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.dp),
          Text(
            isOver
                ? l10n.setupOverBy(SetupCurrency.format(-amount))
                : SetupCurrency.format(amount),
            style: SetupText.optionTitle(palette).copyWith(
              fontSize: 15.dp,
              color: isOver ? palette.errorText : palette.restText,
            ),
          ),
        ],
      ),
    );
  }
}
