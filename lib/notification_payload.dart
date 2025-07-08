/// An enum representing a notification priority on Android.
///
/// Note; on devices which have channel support (Android 8.0 (API level 26) +),
/// this value will be ignored. Instead, the channel "importance" level is used.
enum AndroidNotificationPriority {
  /// The application small icon will not show up in the status bar, or alert the user. The notification
  /// will be in a collapsed state in the notification shade and placed at the bottom of the list.
  minimumPriority,

  /// The application small icon will show in the device status bar, however the notification will
  /// not alert the user (no sound or vibration). The notification will show in it's expanded state
  /// when the notification shade is pulled down.
  lowPriority,

  /// When a notification is received, the device smallIcon will appear in the notification shade.
  /// When the user pulls down the notification shade, the content of the notification will be shown
  /// in it's expanded state.
  defaultPriority,

  /// Notifications will appear on-top of applications, allowing direct interaction without pulling
  /// own the notification shade. This level is used for urgent notifications, such as
  /// incoming phone calls, messages etc, which require immediate attention.
  highPriority,

  /// The highest priority level a notification can be set to.
  maximumPriority,
}

/// An enum representing the visibility level of a notification on Android.
enum AndroidNotificationVisibility {
  /// Do not reveal any part of this notification on a secure lock-screen.
  secret,

  /// Show this notification on all lock-screens, but conceal sensitive or private information on secure lock-screens.
  private,

  /// Show this notification in its entirety on all lock-screens.
  public,
}

/// A class representing a message sent from Firebase Cloud Messaging.
class RemoteMessage {
  // ignore: public_member_api_docs
  const RemoteMessage({
    this.senderId,
    this.category,
    this.collapseKey,
    this.contentAvailable = false,
    this.data = const <String, dynamic>{},
    this.from,
    this.messageId,
    this.messageType,
    this.mutableContent = false,
    this.notification,
    this.sentTime,
    this.threadId,
    this.ttl,
  });

  /// Constructs a [RemoteMessage] from a raw Map.
  factory RemoteMessage.fromMap(Map<String, dynamic> map) {
    return RemoteMessage(
      senderId: map['senderId'] as String?,
      category: map['category'] as String?,
      collapseKey: map['collapseKey'] as String?,
      contentAvailable: map['contentAvailable'] == true,
      data: _safeMap(map['data']),
      from: map['from'] as String?,
      messageId: map['messageId']?.toString(),
      messageType: map['messageType'] as String?,
      mutableContent: map['mutableContent'] == true,
      notification: map['notification'] != null
          ? RemoteNotification.fromMap(_safeMap(map['notification']))
          : null,
      sentTime: _parseSentTime(map['sentTime']),
      threadId: map['threadId'] as String?,
      ttl: map['ttl'] is int
          ? map['ttl'] as int
          : int.tryParse(map['ttl']?.toString() ?? ''),
    );
  }

  /// The ID of the upstream sender location.
  final String? senderId;

  /// The iOS category this notification is assigned to.
  final String? category;

  /// The collapse key a message was sent with. Used to override existing messages with the same key.
  final String? collapseKey;

  /// Whether the iOS APNs message was configured as a background update notification.
  final bool contentAvailable;

  /// Any additional data sent with the message.
  final Map<String, dynamic> data;

  /// The topic name or message identifier.
  final String? from;

  /// A unique ID assigned to every message.
  final String? messageId;

  /// The message type of the message.
  final String? messageType;

  /// Whether the iOS APNs `mutable-content` property on the message was set
  /// allowing the app to modify the notification via app extensions.
  final bool mutableContent;

  /// Additional Notification data sent with the message.
  final RemoteNotification? notification;

  /// The time the message was sent, represented as a [DateTime].
  final DateTime? sentTime;

  /// An iOS app specific identifier used for notification grouping.
  final String? threadId;

  /// The time to live for the message in seconds.
  final int? ttl;
}

/// A class representing a notification which has been constructed and sent to the
/// device via FCM.
///
/// This class can be accessed via a [RemoteMessage.notification].
class RemoteNotification {
  // ignore: public_member_api_docs
  const RemoteNotification({
    this.android,
    this.apple,
    this.web,
    this.title,
    this.titleLocArgs = const <String>[],
    this.titleLocKey,
    this.body,
    this.bodyLocArgs = const <String>[],
    this.bodyLocKey,
  });

  /// Constructs a [RemoteNotification] from a raw Map.
  factory RemoteNotification.fromMap(Map<String, dynamic> map) {
    AndroidNotification? android;
    final androidMap = _safeMap(map['android']);
    if (androidMap.isNotEmpty) {
      android = AndroidNotification(
        channelId: androidMap['channelId'] as String?,
        clickAction: androidMap['clickAction'] as String?,
        color: androidMap['color'] as String?,
        count: androidMap['count'] as int?,
        imageUrl: androidMap['imageUrl'] as String?,
        link: androidMap['link'] as String?,
        priority: convertToAndroidNotificationPriority(androidMap['priority']),
        smallIcon: androidMap['smallIcon'] as String?,
        sound: androidMap['sound'] as String?,
        ticker: androidMap['ticker'] as String?,
        tag: androidMap['tag'] as String?,
        visibility:
            convertToAndroidNotificationVisibility(androidMap['visibility']),
      );
    }

    AppleNotification? apple;
    final appleMap = _safeMap(map['apple']);
    if (appleMap.isNotEmpty) {
      final soundValue = appleMap['sound'];
      final sound = soundValue is String
          ? AppleNotificationSound(name: soundValue)
          : null;

      apple = AppleNotification(
        badge: appleMap['badge'] as int?,
        subtitle: appleMap['subtitle'] as String?,
        subtitleLocArgs: _toList(appleMap['subtitleLocArgs']),
        subtitleLocKey: appleMap['subtitleLocKey'] as String?,
        imageUrl: appleMap['imageUrl'] as String?,
        sound: sound,
      );
    }

    WebNotification? web;
    final webMap = _safeMap(map['web']);
    if (webMap.isNotEmpty) {
      web = WebNotification(
        analyticsLabel: webMap['analyticsLabel'] as String?,
        image: webMap['image'] as String?,
        link: webMap['link'] as String?,
      );
    }

    final appleAlert = _safeMap(appleMap['alert']);
    return RemoteNotification(
      title: map['title']?.toString() ?? appleAlert['title']?.toString(),
      titleLocArgs: _toList(map['titleLocArgs']),
      titleLocKey: map['titleLocKey'] as String?,
      body: map['body']?.toString() ?? appleAlert['body']?.toString(),
      bodyLocArgs: _toList(map['bodyLocArgs']),
      bodyLocKey: map['bodyLocKey'] as String?,
      android: android,
      apple: apple,
      web: web,
    );
  }

  /// Android specific notification properties.
  final AndroidNotification? android;

  /// Apple specific notification properties.
  final AppleNotification? apple;

  /// Web specific notification properties.
  final WebNotification? web;

  /// The notification title.
  final String? title;

  /// Any arguments that should be formatted into the resource specified by titleLocKey.
  final List<String> titleLocArgs;

  /// The native localization key for the notification title.
  final String? titleLocKey;

  /// The notification body content.
  final String? body;

  /// Any arguments that should be formatted into the resource specified by bodyLocKey.
  final List<String> bodyLocArgs;

  /// The native localization key for the notification body content.
  final String? bodyLocKey;
}

/// Android specific properties of a [RemoteNotification].
///
/// This will only be populated if the current device is Android.
class AndroidNotification {
  // ignore: public_member_api_docs
  const AndroidNotification({
    this.channelId,
    this.clickAction,
    this.color,
    this.count,
    this.imageUrl,
    this.link,
    this.priority = AndroidNotificationPriority.defaultPriority,
    this.smallIcon,
    this.sound,
    this.ticker,
    this.tag,
    this.visibility = AndroidNotificationVisibility.private,
  });

  /// The channel the notification is delivered on.
  final String? channelId;

  /// A specific click action was defined for the notification.
  ///
  /// This property is not required to handle user interaction.
  final String? clickAction;

  /// The color of the notification.
  final String? color;

  /// The current notification count for the application.
  final int? count;

  /// The image URL for the notification.
  ///
  /// Will be `null` if the notification did not include an image.
  final String? imageUrl;

  // ignore: public_member_api_docs
  final String? link;

  /// The priority for the notification.
  ///
  /// This property only has impact on devices running Android 8.0 (API level 26) +.
  /// Later than this, they use the channel importance instead.
  final AndroidNotificationPriority priority;

  /// The resource file name of the small icon shown in the notification.
  final String? smallIcon;

  /// The resource file name of the sound used to alert users to the incoming notification.
  final String? sound;

  /// Ticker text for the notification, used for accessibility purposes.
  final String? ticker;

  /// The visibility level of the notification.
  final AndroidNotificationVisibility visibility;

  /// The tag of the notification.
  final String? tag;
}

/// Apple specific properties of a [RemoteNotification].
///
/// This will only be populated if the current device is Apple based (iOS/MacOS).
class AppleNotification {
  // ignore: public_member_api_docs
  const AppleNotification(
      {this.badge,
      this.sound,
      this.imageUrl,
      this.subtitle,
      this.subtitleLocArgs = const <String>[],
      this.subtitleLocKey});

  /// The value which sets the application badge.
  final int? badge;

  /// Sound values for the incoming notification.
  final AppleNotificationSound? sound;

  /// The image URL for the notification.
  ///
  /// Will be `null` if the notification did not include an image.
  final String? imageUrl;

  /// Any subtitle text on the notification.
  final String? subtitle;

  /// Any arguments that should be formatted into the resource specified by subtitleLocKey.
  final List<String> subtitleLocArgs;

  /// The native localization key for the notification subtitle.
  final String? subtitleLocKey;
}

/// Represents the sound property for [AppleNotification]
class AppleNotificationSound {
  // ignore: public_member_api_docs
  const AppleNotificationSound(
      {this.critical = false, this.name, this.volume = 0});

  /// Whether or not the notification sound was critical.
  final bool critical;

  /// The resource name of the sound played.
  final String? name;

  /// The volume of the sound.
  ///
  /// This value is a number between 0.0 & 1.0.
  final num volume;
}

/// Web specific properties of a [RemoteNotification].
class WebNotification {
  const WebNotification({
    this.analyticsLabel,
    this.image,
    this.link,
  });

  /// Optional message label for custom analytics.
  final String? analyticsLabel;

  /// The image URL for the notification.
  ///
  /// Will be `null` if the notification did not include an image.
  final String? image;

  /// The url which is typically being navigated to when the notification is clicked.
  final String? link;
}

/// Converts an [int] into it's [AndroidNotificationPriority] representation.
AndroidNotificationPriority convertToAndroidNotificationPriority(
    int? priority) {
  switch (priority) {
    case -2:
      return AndroidNotificationPriority.minimumPriority;
    case -1:
      return AndroidNotificationPriority.lowPriority;
    case 0:
      return AndroidNotificationPriority.defaultPriority;
    case 1:
      return AndroidNotificationPriority.highPriority;
    case 2:
      return AndroidNotificationPriority.maximumPriority;
    default:
      return AndroidNotificationPriority.defaultPriority;
  }
}

/// Converts an [int] into it's [AndroidNotificationVisibility] representation.
AndroidNotificationVisibility convertToAndroidNotificationVisibility(
    int? visibility) {
  switch (visibility) {
    case -1:
      return AndroidNotificationVisibility.secret;
    case 0:
      return AndroidNotificationVisibility.private;
    case 1:
      return AndroidNotificationVisibility.public;
    default:
      return AndroidNotificationVisibility.private;
  }
}

Map<String, dynamic> _safeMap(dynamic value) {
  if (value is Map) {
    try {
      return Map<String, dynamic>.from(value);
    } catch (error) {
      return {};
    }
  }
  return {};
}

DateTime? _parseSentTime(dynamic value) {
  try {
    if (value == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(int.parse(value.toString()));
  } catch (_) {
    return null;
  }
}

List<String> _toList(dynamic value) {
  if (value is List) {
    return value.map((e) => e.toString()).toList();
  }
  return <String>[];
}
