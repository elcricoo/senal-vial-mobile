import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../data/models/senaletica_model.dart';
import '../features/auth/login_screen.dart';
import '../features/inspecciones/crear_inspeccion_screen.dart';
import '../features/qr_scanner/qr_scanner_screen.dart';
import '../features/senaleticas/crear_senaletica_screen.dart';
import '../features/senaleticas/home_screen.dart';
import '../features/senaleticas/qr_preview_screen.dart';
import '../features/senaleticas/senaletica_detalle_screen.dart';
import '../shared/widgets/state_views.dart';

/// Nombres de ruta centralizados.
class AppRoutes {
  const AppRoutes._();

  static const String authGate = '/';
  static const String login = '/login';
  static const String home = '/home';
  static const String crearSenaletica = '/senaleticas/crear';
  static const String senaleticaDetalle = '/senaleticas/detalle';
  static const String qrPreview = '/senaleticas/qr';
  static const String qrScanner = '/qr-scanner';
  static const String crearInspeccion = '/inspecciones/crear';
}

/// Guardia de autenticación reactivo que impide acceder a pantallas privadas sin sesión (RF-28).
class AuthGate extends StatelessWidget {
  const AuthGate({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: LoadingStateView(message: 'Verificando sesión...'),
          );
        }
        if (snapshot.hasData && snapshot.data != null) {
          return child ?? const HomeScreen();
        }
        return const LoginScreen();
      },
    );
  }
}

/// Generador centralizado de rutas con protección de sesión en todas las vistas privadas.
class AppRouter {
  const AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final name = settings.name ?? AppRoutes.authGate;
    final args = settings.arguments;

    Widget protected(Widget page) => AuthGate(child: page);

    switch (name) {
      case AppRoutes.login:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const LoginScreen(),
        );
      case AppRoutes.authGate:
      case AppRoutes.home:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => protected(const HomeScreen()),
        );
      case AppRoutes.crearSenaletica:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => protected(const CrearSenaleticaScreen()),
        );
      case AppRoutes.qrScanner:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => protected(const QrScannerScreen()),
        );
      case AppRoutes.senaleticaDetalle:
        if (args is Senaletica) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => protected(SenaleticaDetalleScreen(senaletica: args)),
          );
        }
        return _missingArgumentRoute(settings);
      case AppRoutes.qrPreview:
        if (args is Senaletica) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => protected(QrPreviewScreen(senaletica: args)),
          );
        }
        return _missingArgumentRoute(settings);
      case AppRoutes.crearInspeccion:
        if (args is Senaletica) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => protected(CrearInspeccionScreen(senaletica: args)),
          );
        }
        return _missingArgumentRoute(settings);
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => protected(const HomeScreen()),
        );
    }
  }

  static Route<dynamic> _missingArgumentRoute(RouteSettings settings) {
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Ruta inválida')),
        body: const ErrorStateView(
          title: 'Información incompleta',
          message: 'No se recibió la señalética seleccionada. Vuelve al listado.',
          icon: Icons.warning_amber_rounded,
        ),
      ),
    );
  }
}
