# pushnotification

A Flutter plugin to simplify handling push notification logic.

## 📦 Features

* Request push notification permissions
* Retrieve FCM device token
* Listen for device token changes
* Detect push notification tap (from killed, background, or foreground states)
* Handle foreground/background push notifications
* Unregister device from notifications

## Installation

Add this to your app’s `pubspec.yaml`:

```yaml
dependencies:
  pushnotification:
    git:
      url: https://github.com/Mallow-Tech-iOS-team/pushnotification
```

## 🛠️ Usage

### Request Notification Permission

```dart
Pushnotification.getNotificationPermission();
```

### Get Device Token

**Note:** Make sure Firebase is initialized before calling this.

```dart
Pushnotification.getDeviceToken();
```

### Listen for Device Token Changes

```dart
Pushnotification.deviceTokenChangeListener.listen((token) {
  // Handle changed device token
});
```

## Additional APIs

* **`getClickedNotification()`**
  Get the push notification if the app was launched from a notification (from killed state).

* **`clickedNotificationListener`**
  Listen for notification taps when the app is in the foreground or background.

* **`notificationReceivedListener`**
  Listen for notifications received while the app is in the foreground or background.

* **`unregisterDevice()`**
  Unregister the device from notifications (e.g., on logout).

## Image Support in Notifications

To include an image in the push notification:

* Add the key `imageUrl` in the notification payload with the image URL.
* On **Android**, the image will be displayed automatically. (Tested with FCM notification)
* On **iOS**, create a *Notification Service Extension* target in Xcode and implement logic to download and display the image.

Refer to this guide for iOS setup:
[Image in iOS Push Notification using Notification Service Extension](https://maritafler.medium.com/image-in-ios-push-for-react-native-app-with-notification-service-extension-317aade22e45)

## 🧪 Example

Check out the included example app for integration reference.
