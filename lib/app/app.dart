import 'package:flutter/material.dart';
import 'config.dart';
import 'routes.dart';
import 'theme.dart';

/// Widget raíz de la aplicación "Señal Vial".
class SenalVialApp extends StatelessWidget {
  const SenalVialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.authGate,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
