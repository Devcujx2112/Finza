import 'dart:async';
import 'dart:ui' as ui;

import 'package:app/l10n/app_localizations.dart';
import 'package:app/models/request/device_request.dart';
import 'package:app/models/request/refresh_token_request.dart';
import 'package:app/src/data/local/device_info.dart';
import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/data/network/services/auth_service.dart';
import 'package:app/src/data/network/services/device_service.dart';
import 'package:app/src/feature/auth/trial_notice/trial_guard.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

/// `type` of the data messages the server sends.
class PushType {
  const PushType._();

  static const String sessionReplaced = 'SESSION_REPLACED';
  static const String trialExpiring = 'TRIAL_EXPIRING';
}

const String _channelId = 'high_importance_channel';
const int _trialNotificationId = 1001;

/// A data message has nothing for the system to draw, so a trial reminder that
/// arrives while the app is away is drawn here.
@pragma('vm:entry-point')
Future<void> pushBackgroundHandler(RemoteMessage message) async {
  if (message.notification != null) return;
  if (message.data['type'] != PushType.trialExpiring) return;
  try {
    ui.DartPluginRegistrant.ensureInitialized();
    await _showTrialNotification(await _initialiseNotifications(null));
  } catch (e) {
    debugPrint('Push: background notification skipped ($e)');
  }
}

/// Strings in the language the user saved; there is no BuildContext here.
Future<AppLocalizations> _savedL10n() async {
  final language = await SecureTokenStorage.instance.getLanguage();
  return lookupAppLocalizations(ui.Locale(language == 'vi' ? 'vi' : 'en'));
}

Future<FlutterLocalNotificationsPlugin> _initialiseNotifications(
  void Function()? onTap,
) async {
  final plugin = FlutterLocalNotificationsPlugin();
  await plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
    onDidReceiveNotificationResponse: (_) => onTap?.call(),
  );
  // The server's remote pushes (SESSION_REPLACED, and any future alert-type
  // one) name this channel directly, so it must exist before the first one
  // arrives rather than only once a local notification happens to create it.
  final l10n = await _savedL10n();
  await plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(
        AndroidNotificationChannel(
          _channelId,
          l10n.pushChannelName,
          importance: Importance.high,
        ),
      );
  return plugin;
}

Future<void> _showTrialNotification(
  FlutterLocalNotificationsPlugin plugin,
) async {
  final l10n = await _savedL10n();
  await plugin.show(
    id: _trialNotificationId,
    title: l10n.trialPushTitle,
    body: l10n.trialPushBody,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        l10n.pushChannelName,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    ),
  );
}

/// Optional: without Firebase, a permission or an APNs key, every call here
/// does nothing and the app carries on. The server enforces sessions and trial
/// expiry by itself.
class PushService {
  PushService._();

  static final PushService instance = PushService._();

  bool _ready = false;
  FlutterLocalNotificationsPlugin? _local;
  StreamSubscription<String>? _tokenRefresh;

  Future<void> init() async {
    if (_ready) return;
    try {
      if (Firebase.apps.isEmpty) return;
      FirebaseMessaging.onBackgroundMessage(pushBackgroundHandler);
      _local = await _initialiseNotifications(_openTrialReminder);
      FirebaseMessaging.onMessage.listen(_onForeground);
      FirebaseMessaging.onMessageOpenedApp.listen(_onOpened);
      _ready = true;
    } catch (e) {
      debugPrint('Push: unavailable ($e)');
    }
  }

  /// The message the app was launched from, once the first screen is up.
  Future<void> handleLaunchMessage() async {
    if (!_ready) return;
    try {
      final message = await FirebaseMessaging.instance.getInitialMessage();
      if (message != null) _onOpened(message);
    } catch (e) {
      debugPrint('Push: no launch message ($e)');
    }
  }

  /// Asks for permission and sends this device's token to the server. Called
  /// after signing in and on launch while signed in.
  Future<void> registerDevice() async {
    if (!_ready) return;
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      _tokenRefresh ??= messaging.onTokenRefresh.listen(
        _send,
        onError: (Object e) => debugPrint('Push: token refresh failed ($e)'),
      );
      // Throws on an iOS simulator or before the APNs key is set up.
      final token = await messaging.getToken();
      if (token != null) await _send(token);
    } catch (e) {
      debugPrint('Push: device not registered ($e)');
    }
  }

  Future<void> _send(String token) async {
    try {
      final access = await SecureTokenStorage.instance.getAccessToken();
      if (access == null || !Get.isRegistered<DeviceService>()) return;
      final device = await DeviceInfo.read();
      await Get.find<DeviceService>().register(
        DeviceTokenRequest(
          fcmToken: token,
          platform: device.platform,
          deviceName: device.deviceName,
        ),
      );
    } catch (e) {
      debugPrint('Push: token not saved ($e)');
    }
  }

  Future<void> _onForeground(RemoteMessage message) async {
    switch (message.data['type']) {
      case PushType.sessionReplaced:
        await _checkSessionReplaced();
      case PushType.trialExpiring:
        final local = _local;
        if (local != null) {
          try {
            await _showTrialNotification(local);
          } catch (e) {
            debugPrint('Push: notification not shown ($e)');
          }
        }
    }
  }

  void _onOpened(RemoteMessage message) {
    switch (message.data['type']) {
      case PushType.sessionReplaced:
        unawaited(_checkSessionReplaced());
      case PushType.trialExpiring:
        _openTrialReminder();
    }
  }

  void _openTrialReminder() => unawaited(TrialGuard.instance.check());

  /// A push is only a hint: it may be stale, or the owner may already have
  /// resolved it on another screen. Asking the server through the ordinary
  /// refresh call gets the current, real state; a `SESSION_REPLACED` body is
  /// then handled by [ApiInterceptor], the same way any other request's
  /// would be, with the server's own data (not the push's).
  Future<void> _checkSessionReplaced() async {
    try {
      final refreshToken = await SecureTokenStorage.instance.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) return;
      final result = await Get.find<AuthService>().refreshToken(
        RefreshTokenRequest(refreshToken: refreshToken),
      );
      final envelope = result.data;
      final accessToken = envelope.data?.accessToken;
      if (envelope.isSuccess && accessToken != null) {
        await SecureTokenStorage.instance.saveAccessToken(accessToken);
        final rotated = envelope.data?.refreshToken;
        if (rotated != null && rotated.isNotEmpty) {
          await SecureTokenStorage.instance.saveRefreshToken(rotated);
        }
      }
    } catch (e) {
      debugPrint('Push: could not confirm session state ($e)');
    }
  }
}
