import 'dart:convert';
import 'dart:io';

import 'package:android_id/android_id.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../config/app_kind.dart';
import '../network/api_client.dart';
import '../storage/secure_storage.dart';

/// Top-level FCM background handler — required by firebase_messaging to run in its own
/// background isolate, so it can't be a class method. Registered once in `main()` before
/// `runApp`, mirroring the MAUI app's data-only Android path
/// (`LamaFirebaseMessagingService.OnMessageReceived`).
///
/// The backend sends Android pushes DATA-ONLY (see FirebasePushSender.BuildMessage — a
/// notification block would let the OS auto-build it with no hook for our own rendering), so
/// nothing shows on Android unless we build it ourselves here. iOS pushes carry a real APNs
/// alert, which the OS renders on its own when backgrounded/killed — building one here too
/// would double-notify, so iOS is intentionally a no-op in this handler (its tap is handled by
/// `FirebaseMessaging.onMessageOpenedApp` / `getInitialMessage` instead, see [PushService.start]).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  if (Platform.isAndroid) await PushService.showIfMine(message.data);
}

/// Owns the device's FCM token and incoming-notification routing for the Flutter app — the
/// Flutter counterpart of the MAUI parents app's `PushNotificationService.cs`.
class PushService {
  PushService(this._api);
  final ApiClient _api;

  /// Attached to the app's `GoRouter` (see `app_router.dart`) so a notification tap can
  /// navigate without needing a `BuildContext` passed down from the widget tree.
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();
  static const _secureStorage = FlutterSecureStorage();
  static const _deviceIdKey = 'push_device_id';

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'lama_default',
    'Notifications',
    description: 'LamaERP notifications',
    importance: Importance.high,
  );

  /// Called when a notification arrives while the app is open.
  static void Function()? onArrived;

  /// A tap that opened the app from closed, kept until the person is signed in and there are pages to
  /// open.
  static Map<String, dynamic>? _waitingTap;

  bool _wired = false;
  String? _lastRegisteredToken;
  String? _deviceId;

  /// One-time, app-wide setup: the local-notifications plugin + Android channel + this
  /// install's stable device id. Call once from `main()` before `runApp`, independent of
  /// whether anyone is signed in yet (registering with the backend happens later, in [start]).
  static Future<void> initLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@drawable/ic_notification');
    const iosInit = DarwinInitializationSettings();
    await _local.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (resp) => _handleTapPayload(resp.payload),
    );
    await _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // A tap that cold-started the app from a fully-killed state (Android only — our own
    // locally-built notification). The iOS equivalent is `getInitialMessage()` in `start()`.
    final launchDetails = await _local.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true) {
      _handleTapPayload(launchDetails!.notificationResponse?.payload);
    }
  }

  /// Whether a notification is meant for the signed-in user. Signing out without internet can't tell
  /// the server to stop, and the next person on this phone shouldn't see someone else's.
  static bool isFor(Map<String, dynamic> data, String? signedInUserId) {
    if (signedInUserId == null || signedInUserId.isEmpty) return false;
    final recipient = (data['userId'] as String?)?.trim() ?? '';
    return recipient.isEmpty || recipient.toLowerCase() == signedInUserId.toLowerCase();
  }

  static Future<bool> showIfMine(Map<String, dynamic> data) async {
    final user = await SecureStorage.user;
    if (!isFor(data, user?['userId']?.toString())) return false;
    await showLocalNotification(data);
    return true;
  }

  /// Builds and shows the tray notification ourselves (Android: always, since the backend sends
  /// data-only; iOS: only while foregrounded, see [start]), mirroring the MAUI app's
  /// company-name-as-headline styling (`orgName` as the bold title, the notification's own
  /// `title` as the body line underneath — falls back to the title alone when org branding is
  /// missing).
  static Future<void> showLocalNotification(Map<String, dynamic> data) async {
    final title = (data['title'] as String?)?.trim();
    final orgName = (data['orgName'] as String?)?.trim();
    final hasOrg = orgName != null && orgName.isNotEmpty;
    final headline = hasOrg ? orgName : (title?.isNotEmpty == true ? title! : 'Notification');
    final subText = hasOrg ? title : null;

    final notificationId = data['notificationId'] as String?;
    final id = notificationId?.hashCode ?? DateTime.now().millisecondsSinceEpoch.remainder(1 << 31);

    const androidDetails = AndroidNotificationDetails(
      'lama_default',
      'Notifications',
      channelDescription: 'LamaERP notifications',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@drawable/ic_notification',
    );
    const iosDetails = DarwinNotificationDetails();

    await _local.show(
      id,
      headline,
      subText,
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: jsonEncode(data),
    );
  }

  static void _handleTapPayload(String? payload) {
    if (payload == null || payload.isEmpty) return;
    try {
      final data = (jsonDecode(payload) as Map).cast<String, dynamic>();
      _route(data);
    } catch (_) {
      // malformed/legacy payload — nothing to route to.
    }
  }

  // The notification's `link` is a web-portal route that doesn't map onto this app's own routes, so
  // a tap opens the inbox, with Home underneath for the back button.
  static void _route(Map<String, dynamic> data) {
    final ctx = navigatorKey.currentContext;
    if (ctx == null) {
      _waitingTap = data;
      return;
    }
    final router = GoRouter.of(ctx);
    router.go('/home');
    router.push('/notifications');
  }

  /// Requests notification permission, wires the FCM listeners (once), and (re)registers the
  /// current token with the backend. Safe to call repeatedly — on sign-in AND on every app
  /// resume — so a user who denied the prompt and later enabled notifications from OS Settings
  /// gets picked up without reinstalling.
  Future<void> start() async {
    final tap = _waitingTap;
    if (tap != null) {
      _waitingTap = null;
      _route(tap);
    }
    try {
      await _ensureDeviceId();

      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (!_wired) {
        _wired = true;

        // We build every notification ourselves via flutter_local_notifications (consistent
        // company-name styling on both platforms) — suppress iOS's native foreground banner so
        // a foregrounded app doesn't show the alert twice.
        await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
          alert: false,
          badge: false,
          sound: false,
        );

        FirebaseMessaging.onMessage.listen((msg) async {
          if (await showIfMine(msg.data)) onArrived?.call();
        });
        // Fires when a BACKGROUND/killed-state tap reopens the app via an OS-rendered
        // notification — i.e. iOS (Android taps go through flutter_local_notifications instead,
        // since Android's tray entry is one we built ourselves).
        FirebaseMessaging.onMessageOpenedApp.listen((msg) => _route(msg.data));
        FirebaseMessaging.instance.onTokenRefresh.listen((token) => _register(token));

        final initial = await FirebaseMessaging.instance.getInitialMessage();
        if (initial != null) _route(initial.data);
      }

      // getToken() can return null on iOS for a moment if the APNs device token hasn't arrived
      // yet — retry with a short backoff rather than giving up after one miss.
      String? token;
      for (var attempt = 1; attempt <= 5; attempt++) {
        token = await FirebaseMessaging.instance.getToken();
        if (token != null && token.isNotEmpty) break;
        await Future.delayed(const Duration(milliseconds: 1500));
      }

      if (token != null && token.isNotEmpty) await _register(token);
    } catch (_) {
      // Best-effort — a missed token is picked up later via onTokenRefresh or the next resume.
    }
  }

  /// On sign-out: tell the backend to stop pushing to this device, before the session's bearer
  /// token is cleared.
  Future<void> deactivate() async {
    // Forget the registration first: the next sign-in on this device has to register again, even
    // though the FCM token itself hasn't changed.
    forgetRegistration();
    try {
      await _ensureDeviceId();
      await _api.post('/api/push-tokens/deactivate', body: {'DeviceId': _deviceId});
    } catch (_) {
      // best-effort — a stale token row is harmless, just gets reconciled on next register.
    }
  }

  void forgetRegistration() => _lastRegisteredToken = null;

  /// Registers even when notifications are blocked on the phone. The server keeps the on/off value of
  /// the first registration, so saying "off" here would keep them off after the person allows them.
  Future<void> _register(String token) async {
    if (token == _lastRegisteredToken) return;

    final platform = Platform.isAndroid ? 'Android' : (Platform.isIOS ? 'Ios' : 'MauiWebview');
    final deviceName = await _deviceName();
    final appVersion = await _appVersion();

    final result = await _api.post('/api/push-tokens', body: {
      'Platform': platform,
      'Channel': 'Fcm',
      'Token': token,
      'DeviceId': _deviceId,
      'DeviceName': deviceName,
      'AppVersion': appVersion,
    });
    // Only remember it once the backend has it, so a failed attempt is retried on next resume.
    if (result.ok) _lastRegisteredToken = token;
  }

  /// Resolves a stable per-install id so token rotations and re-registrations update the SAME
  /// backend row instead of piling up duplicates (which means duplicate notifications). Tries a
  /// hardware-stable id first (Android's `ANDROID_ID`, iOS's `identifierForVendor` — both
  /// survive this app's own reinstall), cached in Keychain/Keystore-backed secure storage so a
  /// later read is instant; falls back to a random id if the platform one can't be read.
  Future<void> _ensureDeviceId() async {
    if (_deviceId != null) return;

    final cached = await _secureStorage.read(key: _deviceIdKey);
    if (cached != null && cached.isNotEmpty) {
      _deviceId = _forThisApp(cached);
      return;
    }

    String? id;
    try {
      if (Platform.isAndroid) {
        id = await const AndroidId().getId();
      } else if (Platform.isIOS) {
        id = (await DeviceInfoPlugin().iosInfo).identifierForVendor;
      }
    } catch (_) {
      id = null;
    }

    id ??= DateTime.now().microsecondsSinceEpoch.toRadixString(16) +
        (1000 + DateTime.now().millisecond).toRadixString(16);

    _deviceId = _forThisApp(id);
    try {
      await _secureStorage.write(key: _deviceIdKey, value: id);
    } catch (_) {
      // best-effort — worst case a fresh id is minted again next launch.
    }
  }

  /// The server keeps one registration per person and device. A teacher who is also a parent can have
  /// both apps on one phone, so each app needs an id of its own.
  static String _forThisApp(String id) => AppInfo.isStaff ? '$id-staff' : id;

  Future<String?> _deviceName() async {
    try {
      final info = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final a = await info.androidInfo;
        return '${a.manufacturer} ${a.model}';
      } else if (Platform.isIOS) {
        final i = await info.iosInfo;
        return i.utsname.machine;
      }
    } catch (_) {
      // fall through
    }
    return null;
  }

  Future<String?> _appVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return info.version;
    } catch (_) {
      return null;
    }
  }
}
