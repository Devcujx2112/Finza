import 'package:app/gen/assets.gen.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/router/router_name.dart';
import 'package:app/src/core/color/app_colors.dart';
import 'package:app/src/core/color/app_palette.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:app/src/core/widget/app_button.dart';
import 'package:app/src/core/widget/app_scaffold.dart';
import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/feature/auth/trial_notice/trial_guard.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Shown to a trial account before it sets up: what it can do and until when.
class TrialNoticeView extends StatefulWidget {
  const TrialNoticeView({super.key, this.storage});

  final TokenStorage? storage;

  @override
  State<TrialNoticeView> createState() => _TrialNoticeViewState();
}

class _TrialNoticeViewState extends State<TrialNoticeView> {
  DateTime? _endsAt;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final endsAt = await (widget.storage ?? SecureTokenStorage.instance)
        .getTrialEndsAt();
    if (mounted) setState(() => _endsAt = endsAt?.toLocal());
  }

  void _back() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      Get.offAllNamed(RouterName.mainLogin);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = AppPalette.of(context);

    return PopScope(
      canPop: Navigator.of(context).canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: palette.isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: palette.background,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Padding(
                      padding: EdgeInsets.fromLTRB(24.dp, 4.dp, 24.dp, 0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AppBackButton(onPressed: _back),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(24.dp, 16.dp, 24.dp, 8.dp),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            _card(l10n, palette),
                            SizedBox(height: 10.dp),
                            _Feature(
                              icon: CupertinoIcons.chart_pie_fill,
                              title: l10n.trialNoticeAnalyticsTitle,
                              body: l10n.trialNoticeAnalyticsDesc,
                              isAvailable: true,
                            ),
                            Container(height: 1, color: palette.line),
                            _Feature(
                              icon: CupertinoIcons.money_dollar_circle_fill,
                              title: l10n.trialNoticeBudgetTitle,
                              body: l10n.trialNoticeBudgetDesc,
                              isAvailable: false,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(24.dp, 8.dp, 24.dp, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            l10n.trialNoticeLockHint,
                            textAlign: TextAlign.center,
                            style: palette.text(13, color: palette.muted),
                          ),
                          SizedBox(height: 14.dp),
                          AppButton(
                            label: l10n.trialNoticeContinue,
                            icon: CupertinoIcons.arrow_right,
                            onPressed: () => Get.toNamed(
                              RouterName.onboardingSetup,
                              arguments: const <String, dynamic>{
                                'isTrial': true,
                              },
                            ),
                          ),
                          AppButton(
                            label: l10n.trialNoticeCreateAccount,
                            kind: AppButtonKind.text,
                            onPressed: TrialGuard.instance.showChoices,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(AppLocalizations l10n, AppPalette palette) {
    final endsAt = _endsAt;
    final locale = Localizations.localeOf(context).toString();
    final until = endsAt == null
        ? null
        : l10n.trialUntil(
            DateFormat('HH:mm').format(endsAt),
            '${DateFormat.EEEE(locale).format(endsAt)} '
            '${DateFormat('d/M').format(endsAt)}',
          );
    final white = AppColors.whiteColor;

    return Container(
      constraints: BoxConstraints(minHeight: 268.dp),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppPalette.brandGradient,
        borderRadius: BorderRadius.circular(28.dp),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 22.dp,
            top: 22.dp,
            child: Assets.images.logoApp.svg(
              width: 44.dp,
              height: 44.dp,
              colorFilter: ColorFilter.mode(palette.mint, BlendMode.srcIn),
              semanticsLabel: 'Finza',
            ),
          ),
          Positioned(
            right: -6.dp,
            top: 4.dp,
            child: ExcludeSemantics(
              child: Assets.images.imgOnboard.image(
                width: 230.dp,
                height: 190.dp,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(22.dp, 190.dp, 22.dp, 20.dp),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.trialNoticeTitle,
                  style: palette.text(
                    28,
                    weight: FontWeight.w700,
                    color: white,
                    height: 1.2,
                  ),
                ),
                if (until != null) ...<Widget>[
                  SizedBox(height: 10.dp),
                  Row(
                    children: <Widget>[
                      Icon(
                        CupertinoIcons.clock,
                        size: 16.dp,
                        color: palette.mint,
                      ),
                      SizedBox(width: 6.dp),
                      Expanded(
                        child: Text(
                          until,
                          style: palette.text(
                            14,
                            weight: FontWeight.w500,
                            color: white.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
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
}

class _Feature extends StatelessWidget {
  const _Feature({
    required this.icon,
    required this.title,
    required this.body,
    required this.isAvailable,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool isAvailable;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final tint = isAvailable ? palette.accent : palette.muted;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 14.dp),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 44.dp,
            height: 44.dp,
            decoration: BoxDecoration(
              color: isAvailable
                  ? palette.soft
                  : palette.line.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16.dp),
            ),
            child: Icon(icon, size: 22.dp, color: tint),
          ),
          SizedBox(width: 14.dp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: palette.text(16, weight: FontWeight.w700)),
                SizedBox(height: 2.dp),
                Text(body, style: palette.text(14, color: palette.muted)),
              ],
            ),
          ),
          SizedBox(width: 8.dp),
          Icon(
            isAvailable
                ? CupertinoIcons.checkmark_circle_fill
                : CupertinoIcons.lock_fill,
            size: 20.dp,
            color: tint,
          ),
        ],
      ),
    );
  }
}
