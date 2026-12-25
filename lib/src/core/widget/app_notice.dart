import 'dart:async';

import 'package:app/l10n/app_localizations.dart';
import 'package:app/src/core/color/app_colors.dart';
import 'package:app/src/core/color/app_palette.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/core/util/design_unit.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

enum AppNoticeType { success, warning, error }

@immutable
class AppNoticeData {
  const AppNoticeData({
    required this.type,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final AppNoticeType type;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
}

/// The floating notice at the bottom of the screen. One at a time; it lives
/// above the navigator, so it survives a change of screen.
class AppNotice {
  const AppNotice._();

  static final ValueNotifier<AppNoticeData?> current =
      ValueNotifier<AppNoticeData?>(null);

  static const Duration visibleFor = Duration(seconds: 4);

  static void show(
    AppNoticeType type,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    if (message.isEmpty) return;
    current.value = AppNoticeData(
      type: type,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  static void success(String message) => show(AppNoticeType.success, message);
  static void warning(String message) => show(AppNoticeType.warning, message);
  static void error(String message) => show(AppNoticeType.error, message);

  /// A warning when the request can simply be retried (no network, too many
  /// attempts), an error when the server refused it. Session and trial errors
  /// carry no message: their sheet already says what happened.
  static void exception(
    AppException exception, {
    String? actionLabel,
    VoidCallback? onAction,
  }) => show(
    exception.isRetryable ? AppNoticeType.warning : AppNoticeType.error,
    exception.message,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  static void dismiss() => current.value = null;
}

/// Draws [AppNotice] over [child]. Placed once, in the app builder.
class AppNoticeHost extends StatefulWidget {
  const AppNoticeHost({super.key, required this.child});

  final Widget child;

  @override
  State<AppNoticeHost> createState() => _AppNoticeHostState();
}

class _AppNoticeHostState extends State<AppNoticeHost> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    AppNotice.current.addListener(_onChanged);
  }

  void _onChanged() {
    _timer?.cancel();
    final data = AppNotice.current.value;
    // A notice with an action waits for the user.
    if (data != null && data.onAction == null) {
      _timer = Timer(AppNotice.visibleFor, AppNotice.dismiss);
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    AppNotice.current.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final data = AppNotice.current.value;
    final keyboard = media.viewInsets.bottom;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        widget.child,
        Positioned(
          left: 16.dp,
          right: 16.dp,
          bottom: (keyboard > 0 ? keyboard : media.padding.bottom) + 16.dp,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) => SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.6),
                end: Offset.zero,
              ).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: data == null
                ? const SizedBox(width: double.infinity)
                : Center(
                    key: ObjectKey(data),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Dismissible(
                        key: ObjectKey(data),
                        direction: DismissDirection.down,
                        onDismissed: (_) => AppNotice.dismiss(),
                        child: AppNoticeCard(data: data),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class AppNoticeCard extends StatelessWidget {
  const AppNoticeCard({super.key, required this.data});

  final AppNoticeData data;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final dark = palette.isDark;
    final l10n = AppLocalizations.of(context)!;
    final (title, icon, strong, fill) = switch (data.type) {
      AppNoticeType.success => (
        l10n.noticeSuccess,
        CupertinoIcons.checkmark_alt,
        dark ? AppColors.noticeSuccessDark : AppColors.noticeSuccess,
        dark ? AppColors.noticeSuccessDarkSoft : AppColors.noticeSuccessSoft,
      ),
      AppNoticeType.warning => (
        l10n.noticeWarning,
        CupertinoIcons.exclamationmark_triangle_fill,
        dark ? AppColors.darkAmber : AppColors.noticeWarning,
        dark ? AppColors.darkAmberSoft : AppColors.amberBadge,
      ),
      AppNoticeType.error => (
        l10n.noticeError,
        CupertinoIcons.xmark,
        dark ? AppColors.darkError : AppColors.setupErrorText,
        dark ? AppColors.noticeErrorDarkSoft : AppColors.errorSoft,
      ),
    };

    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          padding: EdgeInsets.fromLTRB(14.dp, 14.dp, 8.dp, 14.dp),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(16.dp),
            border: Border.all(color: strong.withValues(alpha: 0.28)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.homeHeroStart.withValues(
                  alpha: dark ? 0.45 : 0.10,
                ),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 36.dp,
                height: 36.dp,
                decoration: BoxDecoration(
                  color: strong,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 19.dp,
                  color: dark ? AppColors.noticeIconDark : AppColors.whiteColor,
                ),
              ),
              SizedBox(width: 12.dp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      style: palette.text(
                        15,
                        weight: FontWeight.w700,
                        color: strong,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 2.dp),
                    Text(data.message, style: palette.text(14, height: 1.35)),
                    if (data.onAction != null && data.actionLabel != null)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          AppNotice.dismiss();
                          data.onAction!();
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.dp),
                          child: Text(
                            data.actionLabel!,
                            style: palette.text(
                              14,
                              weight: FontWeight.w700,
                              color: strong,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: l10n.close,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: AppNotice.dismiss,
                  child: SizedBox(
                    width: 40.dp,
                    height: 36.dp,
                    child: Icon(
                      CupertinoIcons.xmark,
                      size: 15.dp,
                      color: palette.muted,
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
}
