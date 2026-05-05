import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:multisafety/app_constants/colors.dart';
import 'package:multisafety/routes/routes.dart';
import 'package:multisafety/routes/routes_string.dart';
import 'package:multisafety/services/connection_service.dart';

import 'package:multisafety/services/jwt_service.dart';
import 'package:multisafety/services/load_dropdown_data.dart';
import 'package:multisafety/services/notification_service/notification_handler.dart';
import 'package:multisafety/services/permission_handler.dart';
import 'package:multisafety/tenants.dart';

void main() async {
  const tenantStr = String.fromEnvironment('TENANT');

  if (tenantStr.isEmpty) {
    throw Exception('TENANT not provided');
  }

  final tenant = _parseTenant(tenantStr);

  AppEnvironment.setupEnv(tenant);

  WidgetsFlutterBinding.ensureInitialized();
  print('🚀 STEP 0: Widgets binding initialized');

  final stopwatch = Stopwatch()..start();

  try {
    Get.put(NotificationHandler());
    print('✅ STEP 1: NotificationHandler injected');

    // Firebase init
    print('⏳ STEP 2: Initializing Firebase...');
    // await Firebase.initializeApp(
    //   options: DefaultFirebaseOptions.currentPlatform,
    // );
    print('✅ STEP 2 DONE (${stopwatch.elapsedMilliseconds} ms)');

    // Notifications (⚠️ suspected freeze point)
    print('⏳ STEP 3: Initializing Notifications...');
    // await FirebaseApi().initNotifications();
    // print('✅ STEP 3 DONE (${stopwatch.elapsedMilliseconds} ms)');

    // Background handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    print('✅ STEP 4: Background handler set');

    // Token check
    print('⏳ STEP 5: Checking token...');
    bool isLoggedIn = await isTokenValid();
    print('✅ STEP 5 DONE (${stopwatch.elapsedMilliseconds} ms)');

    // Load dropdown
    print('⏳ STEP 6: Loading dropdown data...');
    await loadDropdownData();
    print('✅ STEP 6 DONE (${stopwatch.elapsedMilliseconds} ms)');

    print('🚀 STEP 7: Running App...');
    runApp(MyApp(isLoggedIn: isLoggedIn));
    print('🎉 APP STARTED');
  } catch (e, stack) {
    print('❌ ERROR during init: $e');
    print(stack);

    // fallback
    try {
      print(
        '⚠️ FALLBACK MODE - Requesting permissions and loading data... weweweweweweweweweweewe',
      );

      await requestEssentialPermissions();

      bool isLoggedIn = await isTokenValid();
      await loadDropdownData();

      runApp(MyApp(isLoggedIn: isLoggedIn));
    } catch (innerError, stack) {
      print('❌ FALLBACK ERROR: $innerError laldlsladsaldasdlsdlasdlsdld');
      print(stack);
      runApp(const MyApp(isLoggedIn: false));
    }
  }
}

Tenants _parseTenant(String value) {
  switch (value) {
    case 'teknow':
      return Tenants.teknow;
    case 'bygging':
      return Tenants.bygging;
    case 'axiomos':
      return Tenants.axiomos;
    default:
      throw Exception('Invalid TENANT: $value');
  }
}

// Background message handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Ensure Firebase is initialized before handling the background message
  //await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  try {
    // Access the NotificationController
    NotificationHandler notificationController =
        Get.find<NotificationHandler>();
    notificationController.getNotifications(); // Call the method
    print('getNotifications called successfully');
  } catch (e) {
    print('Error calling getNotifications: $e');
  }
  print('Handling a background message: ${message.messageId}');
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    Get.put(ConnectivityService());
    return GetMaterialApp(
      theme: ThemeData(
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.appMainDark,
          foregroundColor: Colors.white,
        ),
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.appMainDark),
        useMaterial3: false,
      ),
      initialRoute: isLoggedIn ? Routes.homePage : Routes.loginPage,
      getPages: AppRoutes.routes,
    );
  }
}
