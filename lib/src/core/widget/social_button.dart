import 'package:app/src/core/color/app_colors.dart';
import 'package:app/src/core/color/app_palette.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Logo and name of one sign-in provider. A spinner takes the logo's place
/// while that provider is being asked.
class SocialButton extends StatelessWidget {
  const SocialButton({
    super.key,
    required this.name,
    required this.logoAsset,
    required this.onPressed,
    this.isLoading = false,
    this.whiteLogoInDark = false,
  });

  final String name;
  final String logoAsset;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool whiteLogoInDark;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final radius = BorderRadius.circular(16.dp);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: Material(
        color: palette.card,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: palette.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            height: 52.dp,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                SizedBox.square(
                  dimension: 20.dp,
                  child: isLoading
                      ? CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: palette.accent,
                        )
                      : SvgPicture.asset(
                          logoAsset,
                          colorFilter: whiteLogoInDark && palette.isDark
                              ? const ColorFilter.mode(
                                  AppColors.whiteColor,
                                  BlendMode.srcIn,
                                )
                              : null,
                        ),
                ),
                SizedBox(width: 8.dp),
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: palette.text(14, weight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
