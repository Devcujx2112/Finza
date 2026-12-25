import 'package:app/domain/entities/onboarding_setup/cycle_day.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_controls.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_labels.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_palette.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_typography.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CycleDayStep extends StatelessWidget {
  const CycleDayStep({
    super.key,
    required this.title,
    required this.description,
    required this.presetDays,
    required this.selected,
    required this.isCustomOpen,
    required this.onSelectPreset,
    required this.onSelectLastDay,
    required this.onOpenCustom,
    required this.onSelectCustomDay,
    required this.palette,
    required this.today,
    this.footer,
  });

  final String title;
  final String description;
  final List<int> presetDays;
  final CycleDay? selected;
  final bool isCustomOpen;
  final ValueChanged<int> onSelectPreset;
  final VoidCallback onSelectLastDay;
  final VoidCallback onOpenCustom;
  final ValueChanged<int> onSelectCustomDay;
  final SetupPalette palette;
  final DateTime today;

  /// Extra question under the days.
  final Widget? footer;

  bool _isPresetSelected(int day) =>
      !isCustomOpen && selected == CycleDay.onDay(day);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SetupStepHeader(
          title: title,
          description: description,
          palette: palette,
        ),
        SizedBox(height: 22.dp),
        LayoutBuilder(
          builder: (context, constraints) {
            final gap = 10.dp;
            // Rounded down so rounding never pushes a chip to the next line.
            final third = ((constraints.maxWidth - gap * 2) / 3)
                .floorToDouble();
            final half = ((constraints.maxWidth - gap) / 2).floorToDouble();
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: <Widget>[
                for (final day in presetDays)
                  SetupChoiceChip(
                    palette: palette,
                    width: third,
                    label: SetupLabels.dayNumber(l10n, day),
                    isSelected: _isPresetSelected(day),
                    onTap: () => onSelectPreset(day),
                  ),
                SetupChoiceChip(
                  palette: palette,
                  width: half,
                  label: l10n.setupLastDayOfMonth,
                  isSelected:
                      !isCustomOpen &&
                      selected == const CycleDay.lastDayOfMonth(),
                  onTap: onSelectLastDay,
                ),
                SetupChoiceChip(
                  palette: palette,
                  width: half,
                  label: l10n.setupCustomDay,
                  isSelected: isCustomOpen,
                  onTap: onOpenCustom,
                ),
              ],
            );
          },
        ),
        AnimatedSize(
          duration: SetupMotion.resolve(context, SetupMotion.reveal),
          curve: SetupMotion.curve,
          alignment: Alignment.topCenter,
          child: isCustomOpen
              ? Padding(
                  padding: EdgeInsets.only(top: 16.dp),
                  child: _CustomDayGrid(
                    palette: palette,
                    // The last day stands in for the 31st, past the grid.
                    selectedDay: selected != null && !selected!.isLastDayOfMonth
                        ? selected!.day
                        : null,
                    onSelect: onSelectCustomDay,
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
        if (selected != null &&
            (selected!.isLastDayOfMonth || selected!.day >= 29))
          Padding(
            padding: EdgeInsets.only(top: 16.dp),
            child: CycleExplanation(
              palette: palette,
              day: selected!,
              today: today,
            ),
          ),
        if (footer != null)
          Padding(
            padding: EdgeInsets.only(top: 22.dp),
            child: footer,
          ),
      ],
    );
  }
}

/// What happens in short months, with the next three start dates.
class CycleExplanation extends StatelessWidget {
  const CycleExplanation({
    super.key,
    required this.palette,
    required this.day,
    required this.today,
  });

  final SetupPalette palette;
  final CycleDay day;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dates = day
        .upcomingStarts(today)
        .map((date) => DateFormat('d/M').format(date))
        .join(' · ');
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.dp),
      decoration: BoxDecoration(
        color: palette.accentSoft,
        borderRadius: BorderRadius.circular(16.dp),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(CupertinoIcons.calendar, size: 20.dp, color: palette.accent),
          SizedBox(width: 10.dp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  day.isLastDayOfMonth
                      ? l10n.setupAlwaysLastDay
                      : l10n.setupShortMonthHint(day.day),
                  style: SetupText.optionBody(
                    palette,
                  ).copyWith(fontSize: 13.dp, color: palette.primaryText),
                ),
                SizedBox(height: 8.dp),
                Text(
                  l10n.setupNextCycles(dates),
                  style: SetupText.optionTitle(
                    palette,
                  ).copyWith(fontSize: 14.dp, color: palette.accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomDayGrid extends StatelessWidget {
  const _CustomDayGrid({
    required this.palette,
    required this.selectedDay,
    required this.onSelect,
  });

  final SetupPalette palette;
  final int? selectedDay;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: 30,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 8.dp,
        crossAxisSpacing: 8.dp,
        mainAxisExtent: 44.dp,
      ),
      itemBuilder: (context, index) {
        final day = index + 1;
        final isSelected = selectedDay == day;
        return Semantics(
          button: true,
          selected: isSelected,
          label: SetupLabels.dayNumber(l10n, day),
          child: SetupPressable(
            onTap: () => onSelect(day),
            scale: 0.9,
            child: AnimatedContainer(
              duration: SetupMotion.resolve(context, SetupMotion.selection),
              curve: SetupMotion.curve,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? palette.actionFill : palette.fieldSurface,
                borderRadius: BorderRadius.circular(12.dp),
                border: Border.all(
                  color: isSelected ? palette.actionFill : palette.border,
                ),
              ),
              child: Text(
                '$day',
                style: SetupText.ledgerValue(palette).copyWith(
                  color: isSelected ? palette.onAccent : palette.primaryText,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
