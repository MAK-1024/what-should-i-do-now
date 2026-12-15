import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wsidappp/app/app.dart';
import 'package:wsidappp/core/bootstrap/app_startup.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppStartup.splashVisibleSince = DateTime.now();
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
                'Unable to start What Should I Do?.\n$error',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
