import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../network/api_client.dart';
import '../constants/api_endpoints.dart';
import 'notification_handler.dart';

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final ApiClient _apiClient;

  NotificationService(this._apiClient);

  Future<void> initialize() async {
    await _requestPermission();
    await _initLocalNotifications();
    await _configureForegroundHandling();
    await _registerToken();
  }

  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      return;
    }
  }

  Future<void> _initLocalNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  Future<void> _configureForegroundHandling() async {
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'zenith_reminders',
          'Problem Reminders',
          channelDescription: 'Reminders to solve your daily LeetCode problems',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: message.data['assignmentId'],
    );
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Deep-link handling will be connected to the router
    // The payload contains the assignmentId
    final assignmentId = response.payload;
    if (assignmentId != null) {
      NotificationHandler.onNotificationTapped?.call(assignmentId);
    }
  }

  Future<void> _registerToken() async {
    final token = await _messaging.getToken();
    if (token == null) return;

    final platform = _getPlatform();

    try {
      await _apiClient.post(ApiEndpoints.registerToken, data: {
        'token': token,
        'platform': platform,
      });
    } catch (_) {}

    _messaging.onTokenRefresh.listen((newToken) async {
      try {
        await _apiClient.post(ApiEndpoints.registerToken, data: {
          'token': newToken,
          'platform': platform,
        });
      } catch (_) {}
    });
  }

  String _getPlatform() {
    if (kIsWeb) return 'web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return 'ios';
      case TargetPlatform.android:
        return 'android';
      case TargetPlatform.macOS:
        return 'macos';
      default:
        return 'web';
    }
  }

  Future<void> unregisterToken() async {
    final token = await _messaging.getToken();
    if (token != null) {
      try {
        await _apiClient.delete(ApiEndpoints.registerToken, data: {
          'token': token,
        });
      } catch (_) {}
    }
  }
}
