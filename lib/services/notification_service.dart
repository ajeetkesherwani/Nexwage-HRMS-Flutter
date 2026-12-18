import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nexwage/services/firebase_message_handler.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  String? _fcmToken;

  String? get fcmToken => _fcmToken;

  Future<void> init({
    void Function(String token)? onTokenRefresh,
    void Function(Map<String, dynamic> data)? onNotificationTap,
  }) async {
    if (_initialized) return;

    try {
      await _initLocalNotifications(onNotificationTap: onNotificationTap);
      await _requestPermissions();

      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // Foreground push -> show banner via local notifications
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        FirebaseMessageHandler.handleForegroundMessage(
          _localNotifications,
          message,
        );
      });

      // App opened by tapping notification from background
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        FirebaseMessageHandler.handleNotificationTap(
          message.data,
          onNotificationTap: onNotificationTap,
        );
      });

      // App opened by tapping notification from terminated state
      final RemoteMessage? initialMessage =
      await _messaging.getInitialMessage();
      if (initialMessage != null) {
        FirebaseMessageHandler.handleNotificationTap(
          initialMessage.data,
          onNotificationTap: onNotificationTap,
        );
      }

      // Fetch current FCM token
      await getToken();

      // Re-capture token if Firebase rotates it
      _messaging.onTokenRefresh.listen((String newToken) {
        _fcmToken = newToken;
        debugPrint('FCM TOKEN REFRESHED: $newToken');
        onTokenRefresh?.call(newToken);
      });

      _initialized = true;
    } catch (e, stackTrace) {
      debugPrint('NotificationService init error: $e\n$stackTrace');
    }
  }

  Future<void> _initLocalNotifications({
    void Function(Map<String, dynamic> data)? onNotificationTap,
  }) async {
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );

    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (response) {
        FirebaseMessageHandler.handleLocalNotificationTap(
          response,
          onNotificationTap: onNotificationTap,
        );
      },
    );

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(highImportanceChannel);
  }

  Future<void> _requestPermissions() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint('FCM permission status: ${settings.authorizationStatus}');

    // Triggers the Android 13+ runtime notification permission dialog
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
  }

  Future<String?> getToken() async {
    try {
      _fcmToken = await _messaging.getToken();
      debugPrint('FCM TOKEN: $_fcmToken');
      return _fcmToken;
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      return null;
    }
  }

  /// Optional: call during logout so this device stops receiving old user pushes.
  Future<void> deleteToken() async {
    try {
      await _messaging.deleteToken();
      _fcmToken = null;
    } catch (e) {
      debugPrint('Error deleting FCM token: $e');
    }
  }

  /// Quick helper to verify local notification channel & banner display.
  Future<void> showLocalTestNotification({
    String title = 'NexWages Test',
    String body = 'Firebase notification channel is working!',
  }) async {
    await _localNotifications.show(
      id: DateTime.now().millisecondsSinceEpoch & 0x7fffffff,
      title: title,
      body: body,
      notificationDetails: FirebaseMessageHandler.buildNotificationDetails(),
    );
  }
}
