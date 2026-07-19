import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../di/service_locator.dart';
import '../router/app_router.dart';
import '../theme/app_theme.dart';
import '../widgets/connectivity_listener.dart';
import 'app_config.dart';

Future<void> initApp() async {
  AppConfig.load();
  await initDependencies();
}

class CoreApp extends StatelessWidget {
  const CoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      navigatorKey: AppRouter.navigatorKey,
      onGenerateRoute: AppRouter.onGenerateRoute,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      builder: (context, child) => ConnectivityListener(child: child!),
    );
  }
}
