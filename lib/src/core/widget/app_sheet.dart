import 'package:app/src/core/color/app_colors.dart';
import 'package:app/src/core/color/app_palette.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:flutter/material.dart';

/// A bottom sheet route. When [dismissible] is false neither a tap outside, a
/// drag nor the Back button closes it.
ModalBottomSheetRoute<T> appSheetRoute<T>({
  required WidgetBuilder builder,
  bool dismissible = true,
}) => ModalBottomSheetRoute<T>(
  isScrollControlled: true,
  isDismissible: dismissible,
  enableDrag: dismissible,
  backgroundColor: Colors.transparent,
  modalBarrierColor: AppColors.scrim,
  builder: (context) => PopScope(
    canPop: dismissible,
    child: Builder(builder: builder),
  ),
);

/// The panel of a bottom sheet. With a [header] the block runs to the edges,
/// otherwise the content starts under a drag handle.
class AppSheet extends StatelessWidget {
  const AppSheet({super.key, required this.child, this.header});

  final Widget child;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.92,
      ),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.dp)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (header != null)
                header!
              else
                Padding(
                  padding: EdgeInsets.only(top: 12.dp, bottom: 8.dp),
                  child: Center(
                    child: Container(
                      width: 40.dp,
                      height: 4.dp,
                      decoration: BoxDecoration(
                        color: palette.line,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: header != null
                    ? EdgeInsets.fromLTRB(20.dp, 18.dp, 20.dp, 8.dp)
                    : EdgeInsets.fromLTRB(24.dp, 12.dp, 24.dp, 8.dp),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Icon tile, title, one paragraph and the actions.
class AppMessageSheet extends StatelessWidget {
  const AppMessageSheet({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.actions,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final List<Widget> actions;

  /// Red icon tile instead of the amber one.
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return AppSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 56.dp,
              height: 56.dp,
              decoration: BoxDecoration(
                color: destructive ? palette.errorSoft : palette.warningSoft,
                borderRadius: BorderRadius.circular(16.dp),
              ),
              child: Icon(
                icon,
                size: 28.dp,
                color: destructive ? palette.error : palette.warning,
              ),
            ),
          ),
          SizedBox(height: 16.dp),
          Text(
            title,
            style: palette.text(22, weight: FontWeight.w700, height: 1.25),
          ),
          SizedBox(height: 8.dp),
          Text(body, style: palette.text(15, color: palette.muted)),
          SizedBox(height: 24.dp),
          ...actions,
        ],
      ),
    );
  }
}
