import 'package:flutter/material.dart';
import '../../core/presentation/screen/home_page.dart';
import '../../core/presentation/screen/insights_page.dart';
import '../../services/storage_service.dart';

class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String insights = '/insights';

  static Route<dynamic> onGenerateRoute(RouteSettings settings, StorageService storageService) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(
          builder: (_) => HomePage(storageService: storageService),
          settings: settings,
        );
      case insights:
        return MaterialPageRoute(
          builder: (_) => const InsightsPage(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
