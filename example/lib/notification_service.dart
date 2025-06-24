import 'package:flutter/material.dart';
import 'package:pushnotification/notification_payload.dart';
import 'package:pushnotification/pushnotification.dart';

class NotificationService {
  NotificationService._();

  static final instance = NotificationService._();

  RemoteMessage?
  initialNotification; // Use this variable to handle app launched from push notification cases

  Future<void> getInitialNotification() async {
    initialNotification = await Pushnotification.getClickedNotification();
  }

  void setupListeners() {
    Pushnotification.clickedNotificationListener.listen((message) {
      // Called when user taps the notification when the app is in foreground or background
      debugPrint('Clicked Notification:');
      debugPrint('Title: ${message.notification?.title ?? 'Nil'}');
      debugPrint('Message: ${message.notification?.body ?? 'Nil'}:');
    });

    Pushnotification.notificationReceivedListener.listen((message) {
      // Called when app receives notification when it is in foreground or background
      debugPrint('Notification Received:');
      debugPrint('Title: ${message.notification?.title ?? 'Nil'}');
      debugPrint('Message: ${message.notification?.body ?? 'Nil'}');
    });
  }
}
