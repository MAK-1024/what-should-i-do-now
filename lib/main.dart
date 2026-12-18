import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wsidappp/app/app.dart';
import 'package:wsidappp/core/bootstrap/app_startup.dart';
import 'package:wsidappp/core/notifications/fcm_service.dart';
import 'package:wsidappp/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppStartup.splashVisibleSince = DateTime.now();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (e) {
    debugPrint('Firebase/FCM pre-init skipped: $e');
  }
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    AppStartup.initialThemeMode = AppStartup.readThemeMode(prefs);
    await AppStartup.run();
    runApp(const WhatShouldIDoApp());
  } catch (error, stackTrace) {
    debugPrint('Startup failed: $error\n$stackTrace');
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                "Unable to start Da'oob - دَؤوب.\n$error",
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
