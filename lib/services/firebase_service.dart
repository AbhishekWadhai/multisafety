import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:multisafety/app_constants/app_strings.dart';
import 'package:multisafety/services/api_services.dart';

class FirebaseApi {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  Future<void> initNotifications() async {
    print("\n================ FCM INIT START ================\n");
    // print("PROJECT ID: ${Firebase.app().options.projectId}");
    // print("APP ID: ${Firebase.app().options.appId}");
    // 🔹 1. Request permission
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    print("🔔 Permission status: ${settings.authorizationStatus}");
    print("🔔 Alert: ${settings.alert}");
    print("🔔 Badge: ${settings.badge}");
    print("🔔 Sound: ${settings.sound}");

    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      print("❌ Notifications NOT allowed → STOP");
      return;
    }

    // 🔹 2. Initialize local notifications
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');

    const iosInit = DarwinInitializationSettings();

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _localNotifications.initialize(initSettings);

    print("✅ Local notifications initialized");

    // 🔹 3. Foreground presentation (iOS)
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    print("✅ Foreground presentation enabled");

    // 🔹 4. TOKENS (CRITICAL DEBUG)
    await _checkTokens();

    // 🔹 5. Setup listeners
    _setupListeners();

    print("\n================ FCM INIT END ================\n");
  }

  // 🔥 TOKEN DEBUG (MOST IMPORTANT)
  Future<void> _checkTokens() async {
    print("\n---------- TOKEN CHECK ----------");

    try {
      // Optional: only call on iOS
      final apns = await _messaging.getAPNSToken();
      //print("📱 APNS TOKEN: $apns");
    } catch (_) {}

    String? fcm;

    // 🔁 Retry logic
    for (int i = 0; i < 3; i++) {
      try {
        fcm = await _messaging.getToken();
        if (fcm != null) break;
      } catch (e) {
        print("⚠️ Token fetch failed (attempt ${i + 1}): $e");
        await Future.delayed(const Duration(seconds: 2));
      }
    }

    // print("🔥 FCM TOKEN: $fcm");

    // ❗ Only send if valid
    if (fcm != null && fcm.isNotEmpty) {
      await ApiService().updateData("user", Strings.userId, {"fcmToken": fcm});
    } else {
      print("❌ FCM token is null, skipping backend update");
    }

    // 🔁 Handle token refresh properly
    _messaging.onTokenRefresh.listen((newToken) async {
      print("♻️ FCM TOKEN REFRESHED: $newToken");

      await ApiService().updateData("user", Strings.userId, {
        "fcmToken": newToken,
      });
    });

    print("---------- TOKEN CHECK END ----------\n");
  }

  // 🔥 LISTENERS DEBUG
  void _setupListeners() {
    print("🔔 Setting up listeners...");

    // Foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("\n📩 ===== FOREGROUND MESSAGE =====");
      print("📩 Title: ${message.notification?.title}");
      print("📩 Body: ${message.notification?.body}");
      print("📩 Data: ${message.data}");
      print("📩 Full message: $message");

      if (message.notification != null) {
        _showNotification(
          message.notification!.title ?? '',
          message.notification!.body ?? '',
        );
      }
    });

    // Background open
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print("\n📲 ===== BACKGROUND CLICK =====");
      print("📲 Message: $message");
    });

    // Terminated open
    _messaging.getInitialMessage().then((message) {
      if (message != null) {
        print("\n🚀 ===== TERMINATED OPEN =====");
        print("🚀 Message: $message");
      }
    });

    print("✅ Listeners ready");
  }

  // 🔹 Local notification
  Future<void> _showNotification(String title, String body) async {
    print("🔔 Showing local notification...");

    const androidDetails = AndroidNotificationDetails(
      'channel_id',
      'channel_name',
      channelDescription: 'channel_description',
      importance: Importance.max,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );

    print("✅ Local notification shown");
  }
}
