import 'package:app/src/core/color/app_palette.dart';
import 'package:flutter/material.dart';

/// A localized sentence with the email it mentions set in bold.
class EmailDescription extends StatelessWidget {
  const EmailDescription({super.key, required this.text, required this.email});

  final String text;
  final String email;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final style = palette.text(15, color: palette.muted);
    final start = text.indexOf(email);
    if (start < 0) return Text(text, style: style);
    return Text.rich(
      TextSpan(
        style: style,
        children: <TextSpan>[
          TextSpan(text: text.substring(0, start)),
          TextSpan(
            text: email,
            style: palette.text(15, weight: FontWeight.w700),
          ),
          TextSpan(text: text.substring(start + email.length)),
        ],
      ),
    );
  }
}
