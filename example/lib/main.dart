import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pushnotification/pushnotification.dart';
import 'package:pushnotification/pushnotification_manager.dart';

import 'firebase_options.dart';
import 'notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await PushNotificationManager.instance.getNotificationPermission(null);
  NotificationService.instance.setupListeners();
  await NotificationService.instance.getInitialNotification();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Push Notification Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  bool? isGranted;
  String? deviceToken;
  String? fcmToken;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkForInitialMessage();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Push Notification Demo')),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Center(
          child: Column(
            spacing: 10,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: getPermission,
                child: Text('Get Notification Permission'),
              ),
              Text('Notification Permission is Granted: ${isGranted ?? ''}'),
              ElevatedButton(
                onPressed: getDeviceToken,
                child: Text('Get Device Token'),
              ),
              InkWell(
                onTap: () {
                  debugPrint('📱 deviceToken: $deviceToken');
                  Clipboard.setData(ClipboardData(text: deviceToken ?? ''));
                  show('Copied to clipboard');
                },
                child: RichText(
                  text: TextSpan(
                    text: 'Device Token: ',
                    style: TextStyle(color: Colors.black),
                    children: [
                      TextSpan(
                        text: deviceToken ?? '',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ],
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: getFCMToken,
                child: Text('Get FCM Token'),
              ),
              InkWell(
                onTap: () async {
                  debugPrint('📱 fcmToken: $fcmToken');
                  Clipboard.setData(ClipboardData(text: fcmToken ?? ''));
                  show('Copied to clipboard');
                },
                child: RichText(
                  text: TextSpan(
                    text: 'FCM Token: ',
                    style: TextStyle(color: Colors.black),
                    children: [
                      TextSpan(
                        text: fcmToken ?? '',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ],
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  await NotificationService.instance.removeNotification();
                },
                child: Text('Clear Notifications'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void checkForInitialMessage() {
    final message =
        NotificationService.instance.initialNotification?.notification;
    if (message != null) {
      show(
        'App opened by notification: ${message.title ?? ''} - ${message.body}',
      );
      NotificationService.instance.initialNotification = null;
    }
  }

  Future<void> getPermission() async {
    try {
      isGranted = await Pushnotification.getNotificationPermission(
        iosPermission: IOSPermission(showForegroundNotification: true),
      );
      setState(() {});
    } catch (error) {
      show(error.toString());
    }
  }

  Future<void> getDeviceToken() async {
    try {
      deviceToken = await Pushnotification.getDeviceToken();
      setState(() {});
    } catch (error) {
      show(error.toString());
    }
  }

  Future<void> getFCMToken() async {
    try {
      fcmToken = await Pushnotification.getFCMToken();
      setState(() {});
    } catch (error) {
      show(error.toString());
    }
  }

  void show(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
