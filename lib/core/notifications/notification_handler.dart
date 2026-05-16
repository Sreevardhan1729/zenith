import 'package:firebase_messaging/firebase_messaging.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Background messages are handled by the OS notification tray automatically.
  // This handler is for any custom processing needed when the app is killed.
}

class NotificationHandler {
  static void Function(String assignmentId)? onNotificationTapped;

  static Future<void> handleInitialMessage() async {
    final message = await FirebaseMessaging.instance.getInitialMessage();
    if (message != null) {
      _handleMessageTap(message);
    }
  }

  static void setupOnMessageOpenedApp() {
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageTap);
  }

  static void _handleMessageTap(RemoteMessage message) {
    final assignmentId = message.data['assignmentId'];
    if (assignmentId != null) {
      onNotificationTapped?.call(assignmentId);
    }
  }
}
