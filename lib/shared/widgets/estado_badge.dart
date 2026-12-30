import 'package:flutter/material.dart';
import '../../data/models/estado_conservacion.dart';

/// Etiqueta accesible con color e ícono para representar el estado de conservación.
class EstadoBadge extends StatelessWidget {
  const EstadoBadge({
    super.key,
    required this.estadoTexto,
    this.compact = false,
  });

  final String estadoTexto;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final estado = EstadoConservacion.fromString(estadoTexto);

    return Semantics(
      label: 'Estado de conservación: ${estado.label}',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 12,
          vertical: compact ? 4 : 6,
        ),
        decoration: BoxDecoration(
          color: estado.backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: estado.color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              estado.icon,
              size: compact ? 14 : 16,
              color: estado.color,
            ),
            const SizedBox(width: 5),
            Text(
              estado.label,
              style: TextStyle(
                color: estado.color,
                fontWeight: FontWeight.w700,
                fontSize: compact ? 12 : 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
