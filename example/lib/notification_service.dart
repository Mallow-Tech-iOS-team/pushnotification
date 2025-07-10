import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart' as fcm;
import 'package:flutter/material.dart';
import 'package:pushnotification/notification_payload.dart';
import 'package:pushnotification/pushnotification.dart';
import 'package:pushnotification/pushnotification_manager.dart'
    hide RemoteMessage;

// Background and Killed State Notification listener for Android
@pragma('vm:entry-point')
Future<void> onBackgroundMessage(fcm.RemoteMessage message) async {
  debugPrint('Notification Received:');
  debugPrint('Title: ${message.notification?.title ?? 'Nil'}');
  debugPrint('Message: ${message.notification?.body ?? 'Nil'}');
  await NotificationService.instance.updateBadge();
}

class NotificationService {
  NotificationService._();

  static final instance = NotificationService._();

  RemoteMessage?
  initialNotification; // Use this variable to handle app launched from push notification cases

  Future<void> getInitialNotification() async {
    initialNotification = await Pushnotification.getClickedNotification();
    if (initialNotification != null) {
      await removeNotification();
    }
  }

  void setupListeners() {
    PushNotificationManager.instance.setBackgroundHandler(onBackgroundMessage);

    Pushnotification.clickedNotificationListener.listen((message) {
      // Called when user taps the notification when the app is in foreground or background
      debugPrint('Clicked Notification:');
      debugPrint('Title: ${message.notification?.title ?? 'Nil'}');
      debugPrint('Message: ${message.notification?.body ?? 'Nil'}:');
      removeNotification();
    });

    Pushnotification.notificationReceivedListener.listen((message) {
      // Called when app receives notification when it is in foreground or background
      debugPrint('Notification Received:');
      debugPrint('Title: ${message.notification?.title ?? 'Nil'}');
      debugPrint('Message: ${message.notification?.body ?? 'Nil'}');
      updateBadge();
    });
  }

  // To update the badge number on the app icon
  Future<void> updateBadge() async {
    // final preference = await SharedPreferences.getInstance();
    // await preference.reload();
    // int count = preference.getInt('count') ?? 0;
    // count++;
    // await preference.setInt('count', count);
    // unawaited(FlutterAppBadger.updateBadgeCount(count));
  }

  Future<void> removeNotification() async {
    PushNotificationManager.instance.removeNotification();
    // unawaited(FlutterAppBadger.removeBadge());
    // final preference = await SharedPreferences.getInstance();
    // await preference.setInt('count', 0);
  }
}
