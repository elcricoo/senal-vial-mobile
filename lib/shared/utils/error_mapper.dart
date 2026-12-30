import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';

/// Traduce errores técnicos (Auth, Firestore, Storage, red) a mensajes claros.
class ErrorMapper {
  const ErrorMapper._();

  static String fromAuth(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'El formato del correo electrónico no es válido.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'user-disabled':
        return 'Esta cuenta ha sido deshabilitada por el administrador.';
      case 'too-many-requests':
        return 'Demasiados intentos fallidos. Espera unos minutos e intenta nuevamente.';
      case 'network-request-failed':
        return 'Sin conexión a Internet. Verifica tu red y vuelve a intentar.';
      case 'operation-not-allowed':
        return 'El inicio de sesión con correo y contraseña no está habilitado en Firebase.';
      default:
        return 'No se pudo iniciar sesión (${e.code}). Intenta nuevamente.';
    }
  }

  static String fromGeneral(Object error, {String fallback = 'Ocurrió un error inesperado.'}) {
    if (error is FirebaseAuthException) return fromAuth(error);

    if (error is FirebaseException) {
      switch (error.code) {
        case 'unavailable':
        case 'network-request-failed':
          return 'Sin conexión a Internet o servicio temporalmente no disponible. Verifica tu red.';
        case 'permission-denied':
        case 'unauthorized':
          return 'No tienes permisos suficientes para realizar esta operación en Firebase.';
        case 'unauthenticated':
          return 'Tu sesión ha expirado. Inicia sesión nuevamente.';
        case 'object-not-found':
        case 'not-found':
          return 'No se encontró el recurso solicitado en la nube.';
        case 'quota-exceeded':
          return 'Se superó la cuota disponible de almacenamiento o consultas.';
        case 'canceled':
          return 'La operación fue cancelada antes de completarse.';
        case 'failed-precondition':
          return 'Falta un índice o condición previa en Cloud Firestore.';
        case 'deadline-exceeded':
          return 'La operación tardó demasiado en responder. Verifica tu conexión.';
        default:
          return error.message?.trim().isNotEmpty == true
              ? error.message!.trim()
              : '$fallback (${error.code})';
      }
    }

    if (error is SocketException) {
      return 'Sin conexión a Internet. Verifica tus datos móviles o Wi-Fi.';
    }

    final text = error.toString().replaceFirst('Exception: ', '').trim();
    return text.isNotEmpty ? text : fallback;
  }
}
