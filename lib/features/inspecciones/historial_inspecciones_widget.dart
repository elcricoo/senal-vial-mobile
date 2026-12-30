import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../data/models/inspeccion_model.dart';
import '../../data/services/inspeccion_service.dart';
import '../../shared/utils/error_mapper.dart';
import '../../shared/utils/formatters.dart';
import '../../shared/widgets/estado_badge.dart';
import '../../shared/widgets/foto_evidencia_view.dart';
import '../../shared/widgets/state_views.dart';

/// Vista de historial de inspecciones ordenadas de más reciente a más antigua (RF-45).
class HistorialInspeccionesWidget extends StatelessWidget {
  const HistorialInspeccionesWidget({
    super.key,
    required this.senaleticaId,
    this.inspeccionService,
  });

  final String senaleticaId;
  final InspeccionService? inspeccionService;

  @override
  Widget build(BuildContext context) {
    final service = inspeccionService ?? InspeccionService();

    return StreamBuilder<List<Inspeccion>>(
      stream: service.watchHistorial(senaleticaId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: InlineErrorBanner(
              message: ErrorMapper.fromGeneral(
                snapshot.error!,
                fallback: 'No se pudo cargar el historial de inspecciones.',
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: LoadingStateView(message: 'Cargando historial...'),
          );
        }

        final inspecciones = snapshot.data ?? const <Inspeccion>[];
        if (inspecciones.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    Icons.history_toggle_off_rounded,
                    size: 36,
                    color: AppColors.textSecondary.withValues(alpha: 0.7),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Sin inspecciones registradas',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Cuando registres una inspección con foto aparecerá aquí, ordenada desde la más reciente.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: inspecciones.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) => _InspeccionCard(
            inspeccion: inspecciones[index],
          ),
        );
      },
    );
  }
}

class _InspeccionCard extends StatelessWidget {
  const _InspeccionCard({required this.inspeccion});

  final Inspeccion inspeccion;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    AppFormatters.fechaHora(inspeccion.fechaHora),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                EstadoBadge(
                  estadoTexto: inspeccion.estadoConservacion,
                  compact: true,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Técnico: ${inspeccion.tecnicoEmail.isNotEmpty ? inspeccion.tecnicoEmail : inspeccion.tecnicoUid}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const Divider(height: 18),
            const Text(
              'Observación',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              inspeccion.observacion.isNotEmpty
                  ? inspeccion.observacion
                  : 'Sin observaciones.',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
            ),
            if (inspeccion.recomendacion.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text(
                'Recomendación',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                inspeccion.recomendacion,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
            if (inspeccion.hasPhoto) ...[
              const SizedBox(height: 12),
              FotoEvidenciaView(
                fotoUrl: inspeccion.fotoUrl,
                height: 180,
              ),
              if (inspeccion.fotoPath.isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.cloud_done_outlined,
                      size: 14,
                      color: AppColors.estadoBueno,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Almacenada en Firebase Storage',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary.withValues(alpha: 0.9),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
