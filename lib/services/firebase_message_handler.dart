import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nexwage/firebase_options.dart';

/// Attach this to MaterialApp.navigatorKey if you want tap-to-navigate later.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

const AndroidNotificationChannel highImportanceChannel =
AndroidNotificationChannel(
  'high_importance_channel',
  'High Importance Notifications',
  description: 'Used for NexWages push notifications.',
  importance: Importance.max,
  playSound: true,
  enableVibration: true,
);

/// Top-level handler for background & terminated FCM messages.
/// Must remain top-level with the @pragma annotation.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  debugPrint(
    'BG FCM received: id=${message.messageId}, '
        'title=${message.notification?.title}, data=${message.data}',
  );

  // Android already shows standard `message.notification` payloads in background.
  // Only show a local banner manually for data-only messages to avoid duplicates.
  if (message.notification == null &&
      (message.data['title'] != null || message.data['body'] != null)) {
    final plugin = FlutterLocalNotificationsPlugin();
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );

    await plugin.initialize(
      settings: initSettings,
    );

    final androidPlugin = plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(highImportanceChannel);

    await FirebaseMessageHandler.showNotificationFromMessage(plugin, message);
  }
}

class FirebaseMessageHandler {
  FirebaseMessageHandler._();

  static int _safeNotificationId(RemoteMessage? message) {
    final raw =
        message?.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch;
    // Android NotificationManager expects a 32-bit signed integer ID.
    return raw & 0x7fffffff;
  }

  static NotificationDetails buildNotificationDetails() {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        highImportanceChannel.id,
        highImportanceChannel.name,
        channelDescription: highImportanceChannel.description,
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        playSound: true,
        enableVibration: true,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  static Future<void> showNotificationFromMessage(
      FlutterLocalNotificationsPlugin plugin,
      RemoteMessage message,
      ) async {
    final String? title =
        message.notification?.title ?? message.data['title']?.toString();
    final String? body =
        message.notification?.body ?? message.data['body']?.toString();

    if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
      return;
    }

    await plugin.show(
      id: _safeNotificationId(message),
      title: title ?? 'NexWages',
      body: body ?? '',
      notificationDetails: buildNotificationDetails(),
      payload: jsonEncode(message.data),
    );
  }

  static Future<void> handleForegroundMessage(
      FlutterLocalNotificationsPlugin plugin,
      RemoteMessage message,
      ) async {
    debugPrint(
      'FG FCM received: id=${message.messageId}, '
          'title=${message.notification?.title}, data=${message.data}',
    );
    await showNotificationFromMessage(plugin, message);
  }

  static void handleLocalNotificationTap(
      NotificationResponse response, {
        void Function(Map<String, dynamic> data)? onNotificationTap,
      }) {
    final rawPayload = response.payload;
    if (rawPayload == null || rawPayload.isEmpty) return;

    try {
      final decoded = jsonDecode(rawPayload);
      if (decoded is Map<String, dynamic>) {
        handleNotificationTap(decoded, onNotificationTap: onNotificationTap);
      }
    } catch (e) {
      debugPrint('Notification payload parse error: $e');
    }
  }

  static void handleNotificationTap(
      Map<String, dynamic> data, {
        void Function(Map<String, dynamic> data)? onNotificationTap,
      }) {
    debugPrint('Notification tapped with data: $data');
    if (onNotificationTap != null) {
      onNotificationTap(data);
      return;
    }

    // Example navigation later using rootNavigatorKey:
    // if (data['screen'] == 'notification') {
    //   rootNavigatorKey.currentState?.push(...);
    // }
  }
}
