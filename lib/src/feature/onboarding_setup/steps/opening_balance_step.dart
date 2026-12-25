import 'package:app/l10n/app_localizations.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:app/src/feature/onboarding_setup/onboarding_setup_controller.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_controls.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_currency.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_fields.dart';
import 'package:app/src/feature/onboarding_setup/widgets/setup_palette.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Asked when setup starts between two paydays.
class OpeningBalanceStep extends StatefulWidget {
  const OpeningBalanceStep({
    super.key,
    required this.controller,
    required this.palette,
  });

  final OnboardingSetupController controller;
  final SetupPalette palette;

  @override
  State<OpeningBalanceStep> createState() => _OpeningBalanceStepState();
}

class _OpeningBalanceStepState extends State<OpeningBalanceStep> {
  late final TextEditingController _amount = TextEditingController(
    text: widget.controller.openingBalance.value == null
        ? ''
        : SetupCurrency.formatPlain(widget.controller.openingBalance.value!),
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final payday = widget.controller.nextCycleStart;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SetupStepHeader(
          title: l10n.setupOpeningTitle,
          description: l10n.setupOpeningDescription(
            DateFormat('d/M').format(payday),
          ),
          palette: widget.palette,
        ),
        SizedBox(height: 22.dp),
        SetupAmountField(
          controller: _amount,
          palette: widget.palette,
          label: l10n.setupOpeningFieldLabel,
          isLarge: true,
          autofocus: true,
          onChanged: (_) {},
          onText: (text) => widget.controller.openingBalance.value =
              text.isEmpty ? null : SetupCurrency.parse(text),
        ),
      ],
    );
  }
}
