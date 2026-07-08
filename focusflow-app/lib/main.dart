import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config/constants/app_constants.dart';
import 'config/dio/dio_client.dart';
import 'config/routes/app_routes.dart';
import 'config/theme/app_theme.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sharedPreferences = await SharedPreferences.getInstance();

  final baseUrl = AppConstants.resolveApiBaseUrl();
  final dio = DioClient.createDio(baseUrl: baseUrl);

  runApp(
    MyApp(
      storageService: StorageService(
        sharedPreferences: sharedPreferences,
        baseUrl: baseUrl,
        dio: dio,
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  MyApp({super.key, StorageService? storageService})
      : storageService = storageService ??
            StorageService(
              baseUrl: AppConstants.resolveApiBaseUrl(),
              dio: DioClient.createDio(),
            );

  final StorageService storageService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FocusFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.home,
      onGenerateRoute: (settings) => AppRoutes.onGenerateRoute(settings, storageService),
    );
  }
}
