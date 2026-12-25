import 'package:app/gen/assets.gen.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/src/core/color/app_colors.dart';
import 'package:app/src/core/color/app_palette.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Widest a single column of content grows to, on tablets.
const double _maxContentWidth = 520;

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed, this.onBrand = false});

  final VoidCallback? onPressed;

  /// Set on the dark brand block, where the button is translucent white.
  final bool onBrand;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Semantics(
      button: true,
      label: AppLocalizations.of(context)?.setupBack,
      child: Material(
        color: onBrand ? AppColors.white10 : palette.card,
        borderRadius: BorderRadius.circular(16.dp),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed ?? () => Navigator.of(context).maybePop(),
          child: SizedBox.square(
            dimension: 44.dp,
            child: Icon(
              CupertinoIcons.chevron_back,
              size: 22.dp,
              color: onBrand ? AppColors.whiteColor : palette.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// Screens with the brand block on top and the form on a rounded sheet
/// below (sign in, sign up).
class AppHeroScaffold extends StatelessWidget {
  const AppHeroScaffold({
    super.key,
    required this.title,
    required this.description,
    required this.body,
    this.footer,
    this.step,
    this.showBack = true,
    this.heroHeight = 236,
    this.scrollController,
  });

  final String title;
  final String description;
  final Widget body;

  /// Pinned under the scrolling content, above the keyboard.
  final Widget? footer;
  final String? step;
  final bool showBack;
  final double heroHeight;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final topInset = MediaQuery.paddingOf(context).top;
    final radius = 28.dp;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: palette.background,
        body: GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                clipBehavior: Clip.hardEdge,
                decoration: const BoxDecoration(
                  gradient: AppPalette.brandGradient,
                ),
                child: Stack(
                  children: <Widget>[
                    Positioned(
                      right: -46.dp,
                      top: 34.dp,
                      child: ExcludeSemantics(
                        child: Opacity(
                          opacity: 0.09,
                          child: Assets.images.logoApp.svg(
                            width: 230.dp,
                            height: 230.dp,
                            colorFilter: const ColorFilter.mode(
                              AppColors.whiteColor,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: _maxContentWidth,
                        ),
                        child: _hero(palette, topInset, keyboardOpen),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: radius,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: palette.background,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(radius),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SafeArea(
                  top: false,
                  child: _Centered(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Expanded(
                          child: SingleChildScrollView(
                            controller: scrollController,
                            padding: EdgeInsets.fromLTRB(
                              24.dp,
                              0,
                              24.dp,
                              16.dp,
                            ),
                            child: body,
                          ),
                        ),
                        if (footer != null)
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              24.dp,
                              8.dp,
                              24.dp,
                              6.dp,
                            ),
                            child: footer,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hero(AppPalette palette, double topInset, bool keyboardOpen) {
    final white = AppColors.whiteColor;
    final faded = white.withValues(alpha: 0.8);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: keyboardOpen ? 0 : heroHeight.dp + 28.dp,
      ),
      child: Padding(
        padding: EdgeInsets.only(top: topInset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            if (showBack || step != null)
              Padding(
                padding: EdgeInsets.fromLTRB(24.dp, 4.dp, 24.dp, 0),
                child: SizedBox(
                  height: 44.dp,
                  child: Row(
                    children: <Widget>[
                      if (showBack) const AppBackButton(onBrand: true),
                      const Spacer(),
                      if (step != null)
                        Text(
                          step!,
                          style: palette.text(
                            14,
                            weight: FontWeight.w500,
                            color: faded,
                          ),
                        ),
                    ],
                  ),
                ),
              )
            else
              const SizedBox.shrink(),
            Padding(
              padding: EdgeInsets.fromLTRB(
                24.dp,
                12.dp,
                24.dp,
                (keyboardOpen ? 12 : 20).dp + 28.dp,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: palette.text(
                      keyboardOpen ? 24 : 30,
                      weight: FontWeight.w700,
                      color: white,
                      height: 1.2,
                    ),
                  ),
                  if (!keyboardOpen) ...<Widget>[
                    SizedBox(height: 6.dp),
                    Text(description, style: palette.text(15, color: faded)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screens that ask for one thing (code, forgot password, new password).
class AppFocusScaffold extends StatelessWidget {
  const AppFocusScaffold({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.children,
    this.step,
  });

  final IconData icon;
  final String title;
  final Widget description;
  final List<Widget> children;
  final String? step;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: palette.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: palette.background,
        body: GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: SafeArea(
            child: _Centered(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.fromLTRB(24.dp, 4.dp, 24.dp, 0),
                    child: Row(
                      children: <Widget>[
                        const AppBackButton(),
                        const Spacer(),
                        if (step != null)
                          Text(
                            step!,
                            style: palette.text(
                              14,
                              weight: FontWeight.w500,
                              color: palette.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(24.dp, 32.dp, 24.dp, 24.dp),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              width: 64.dp,
                              height: 64.dp,
                              decoration: BoxDecoration(
                                gradient: AppPalette.brandGradient,
                                borderRadius: BorderRadius.circular(16.dp),
                              ),
                              child: Icon(
                                icon,
                                color: palette.mint,
                                size: 30.dp,
                              ),
                            ),
                          ),
                          SizedBox(height: 20.dp),
                          Text(
                            title,
                            style: palette.text(
                              28,
                              weight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 8.dp),
                          description,
                          SizedBox(height: 28.dp),
                          ...children,
                        ],
                      ),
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

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxContentWidth),
      child: child,
    ),
  );
}
