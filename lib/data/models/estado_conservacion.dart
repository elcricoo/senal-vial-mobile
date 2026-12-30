import 'package:flutter/material.dart';
import '../../app/theme.dart';

/// Taxonomía controlada del estado de conservación (RF-35).
enum EstadoConservacion {
  bueno('Bueno', AppColors.estadoBueno, AppColors.estadoBuenoBg, Icons.check_circle_outline),
  regular('Regular', AppColors.estadoRegular, AppColors.estadoRegularBg, Icons.warning_amber_rounded),
  malo('Malo', AppColors.estadoMalo, AppColors.estadoMaloBg, Icons.error_outline);

  const EstadoConservacion(
    this.label,
    this.color,
    this.backgroundColor,
    this.icon,
  );

  final String label;
  final Color color;
  final Color backgroundColor;
  final IconData icon;

  /// Convierte de forma segura cualquier valor proveniente de Firestore.
  static EstadoConservacion fromString(Object? raw) {
    final normalized = raw?.toString().trim().toLowerCase() ?? '';
    switch (normalized) {
      case 'bueno':
        return EstadoConservacion.bueno;
      case 'regular':
        return EstadoConservacion.regular;
      case 'malo':
        return EstadoConservacion.malo;
      default:
        return EstadoConservacion.bueno;
    }
  }
}
