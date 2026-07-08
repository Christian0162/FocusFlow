import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/home_page.dart';
import 'services/storage_service.dart';

String _resolveApiBaseUrl() {
  const envUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');
  if (envUrl.isNotEmpty) {
    return envUrl;
  }

  if (!kIsWeb && Platform.isAndroid) {
    return 'http://10.0.2.2:8080/api/tasks';
  }

  return 'http://localhost:8080/api/tasks';
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sharedPreferences = await SharedPreferences.getInstance();
  runApp(
    MyApp(
      storageService: StorageService(
        sharedPreferences: sharedPreferences,
        baseUrl: _resolveApiBaseUrl(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  MyApp({super.key, StorageService? storageService})
      : storageService = storageService ?? StorageService();

  final StorageService storageService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FocusFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        scaffoldBackgroundColor: const Color(0xFFF6F4FF),
      ),
      home: HomePage(storageService: storageService),
    );
  }
}
