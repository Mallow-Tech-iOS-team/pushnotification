import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'notification_payload.dart';
import 'pushnotification_interface.dart';

enum ChannelValue {
  deviceTokenListener,
  getDeviceToken,
  unregister,
  notificationClickedListener,
  notificationReceiverListener,
  requestPermission,
  showNotification,
  removeNotification,
}

extension MethodName on ChannelValue {
  String get name => [
        'deviceTokenListener',
        'getDeviceToken',
        'unregister',
        'notificationClickedListener',
        'notificationReceiverListener',
        'requestPermission',
        'showNotification',
        'removeNotification',
      ][index];
}

class IOSPermission {
  final bool

      /// To register the device when we request permission
      ///
      ///ios only.
      registerOnRequest,

      /// Request permission to display alerts. Defaults to `true`.
      ///
      /// iOS only.
      alert,

      /// Request permission for Siri to automatically read out notification messages over AirPods.
      /// Defaults to `false`.
      ///
      /// iOS only.
      announcement,

      /// Request permission to update the application badge. Defaults to `true`.
      ///
      /// iOS only.
      badge,

      /// Request permission to display notifications in a CarPlay environment.
      /// Defaults to `false`.
      ///
      /// iOS only.
      carPlay,

      /// Request permission for critical alerts. Defaults to `false`.
      ///
      /// Note; your application must explicitly state reasoning for enabling
      /// critical alerts during the App Store review process or your may be
      /// rejected.
      ///
      /// iOS only.
      criticalAlert,

      /// Request permission to provisionally create non-interrupting notifications.
      /// Defaults to `false`.
      ///
      /// iOS only.
      provisional,

      /// Request permission to play sounds. Defaults to `true`.
      ///
      /// iOS only.
      sound,

      /// Show notification if the app is in foreground. Defaults to `true`.
      ///
      /// iOS only.
      showForegroundNotification;

  IOSPermission({
    this.registerOnRequest = true,
    this.alert = true,
    this.announcement = true,
    this.badge = true,
    this.carPlay = true,
    this.criticalAlert = true,
    this.provisional = true,
    this.sound = true,
    this.showForegroundNotification = true,
  });

  toJson() => <String, bool>{
        'alert': alert,
        'announcement': announcement,
        'badge': badge,
        'carPlay': carPlay,
        'criticalAlert': criticalAlert,
        'provisional': provisional,
        'sound': sound,
        'showForegroundNotification': showForegroundNotification,
      };
}

class PushNotificationManager extends PushNotificationInterface {
  late MethodChannel _channel;
  late StreamController<String> _deviceTokenStreamController;
  late StreamController<RemoteMessage> _notificationReceivedStreamController;
  late StreamController<RemoteMessage> _clickedNotificationStreamController;
  static PushNotificationManager? _instance;

  static PushNotificationManager get instance =>
      _instance ??= PushNotificationManager._();

  PushNotificationManager._() {
    WidgetsFlutterBinding.ensureInitialized(); //all widgets are rendered here
    _channel = const MethodChannel(
      'com.mallow.pushnotification/messaging',
    );
    _deviceTokenStreamController = StreamController<String>.broadcast();
    _notificationReceivedStreamController =
        StreamController<RemoteMessage>.broadcast();
    _clickedNotificationStreamController =
        StreamController<RemoteMessage>.broadcast();
    _channel.setMethodCallHandler((call) async {
      if (call.method == ChannelValue.deviceTokenListener.name) {
        _deviceTokenStreamController.add(call.arguments as String);
      } else if (call.method ==
          ChannelValue.notificationReceiverListener.name) {
        _notificationReceivedStreamController.add(
          RemoteMessage.fromMap(
            Map<String, dynamic>.from(
              call.arguments,
            ),
          ),
        );
      } else if (call.method == ChannelValue.notificationClickedListener.name) {
        _clickedNotificationStreamController.add(
          RemoteMessage.fromMap(
            Map<String, dynamic>.from(
              call.arguments,
            ),
          ),
        );
      }
    });
  }

  @override
  Stream<String> get deviceTokenChangeListener =>
      _deviceTokenStreamController.stream;

  @override
  Future<String> getDeviceToken() async {
    try {
      var data = await _channel.invokeMapMethod<String, String>(
        ChannelValue.getDeviceToken.name,
      );
      return data?['token'] ?? '';
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> unregisterDevice() async {
    try {
      await _channel.invokeMethod(
        ChannelValue.unregister.name,
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<RemoteMessage?> getClickedNotification() async {
    try {
      var response = await _channel.invokeMapMethod(
        ChannelValue.notificationClickedListener.name,
      );
      if (response == null) return null;
      return RemoteMessage.fromMap(
        Map<String, dynamic>.from(
          response,
        ),
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Stream<RemoteMessage> get clickedNotificationListener =>
      _clickedNotificationStreamController.stream;

  @override
  Stream<RemoteMessage> get notificationReceivedListener =>
      _notificationReceivedStreamController.stream;

  @override
  Future<bool> getNotificationPermission(
    IOSPermission? iosPermission,
  ) async {
    try {
      return await _channel.invokeMethod(
        ChannelValue.requestPermission.name,
        (iosPermission ?? IOSPermission()).toJson(),
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> removeNotification({
    String? tag,
    int? id,
  }) async {
    try {
      await _channel.invokeMethod(
        ChannelValue.removeNotification.name,
        <String, Object?>{
          'tag': tag,
          'id': id,
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> showNotification(
    RemoteMessage notification,
  ) async {
    try {
      await _channel.invokeMethod(
        ChannelValue.showNotification.name,
        notification,
      );
    } catch (e) {
      rethrow;
    }
  }
}
