import 'package:app/domain/repositories/login_repository.dart';
import 'package:app/gen/assets.gen.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/src/core/color/app_palette.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:app/src/core/widget/social_button.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// "or continue with" and the provider buttons. Apple is offered on iOS only.
class SocialRow extends StatelessWidget {
  const SocialRow({
    super.key,
    required this.busy,
    required this.onTap,
    this.isEnabled = true,
  });

  final SocialProvider? busy;
  final ValueChanged<SocialProvider> onTap;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = AppPalette.of(context);
    final providers = <SocialProvider>[
      SocialProvider.google,
      SocialProvider.facebook,
      if (defaultTargetPlatform == TargetPlatform.iOS) SocialProvider.apple,
    ];
    final line = Expanded(child: Container(height: 1, color: palette.line));

    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            line,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.dp),
              child: Text(
                l10n.orContinueWith,
                style: palette.text(13, color: palette.muted),
              ),
            ),
            line,
          ],
        ),
        SizedBox(height: 16.dp),
        Row(
          children: <Widget>[
            for (final (index, provider) in providers.indexed) ...<Widget>[
              if (index > 0) SizedBox(width: 10.dp),
              Expanded(child: _button(provider)),
            ],
          ],
        ),
      ],
    );
  }

  Widget _button(SocialProvider provider) {
    final (name, logo) = switch (provider) {
      SocialProvider.google => ('Google', Assets.images.icGoogleLogin),
      SocialProvider.facebook => ('Facebook', Assets.images.icFacebookLogin),
      SocialProvider.apple => ('Apple', Assets.images.icAppleLogin),
    };
    return SocialButton(
      name: name,
      logoAsset: logo.path,
      whiteLogoInDark: provider == SocialProvider.apple,
      isLoading: busy == provider,
      onPressed: isEnabled && busy == null ? () => onTap(provider) : null,
    );
  }
}
