import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/models/senaletica_model.dart';
import '../../data/services/senaletica_service.dart';
import '../../shared/utils/formatters.dart';
import '../../shared/widgets/estado_badge.dart';
import '../inspecciones/historial_inspecciones_widget.dart';

/// Ficha de detalle de una señalética: datos, acceso a QR, nueva inspección e historial (RF-44 y RF-45).
class SenaleticaDetalleScreen extends StatefulWidget {
  const SenaleticaDetalleScreen({super.key, required this.senaletica});

  final Senaletica senaletica;

  @override
  State<SenaleticaDetalleScreen> createState() =>
      _SenaleticaDetalleScreenState();
}

class _SenaleticaDetalleScreenState extends State<SenaleticaDetalleScreen> {
  final _service = SenaleticaService();
  late Senaletica _actual;

  @override
  void initState() {
    super.initState();
    _actual = widget.senaletica;
  }

  Future<void> _recargarFicha() async {
    try {
      final updated = await _service.getByDocId(_actual.docId);
      if (updated != null && mounted) {
        setState(() => _actual = updated);
      }
    } catch (_) {
      // Mantiene los datos locales si no hay red momentáneamente.
    }
  }

  Future<void> _abrirNuevaInspeccion() async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.crearInspeccion,
      arguments: _actual,
    );
    if (result == true) {
      await _recargarFicha();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ficha ${_actual.id}'),
        actions: [
          IconButton(
            tooltip: 'Ver y descargar QR',
            icon: const Icon(Icons.qr_code_2_rounded),
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.qrPreview,
              arguments: _actual,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _recargarFicha,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                _actual.id,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.primaryAmberDark,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                            EstadoBadge(estadoTexto: _actual.estadoActual),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _actual.nombre,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _DetailRow(
                          icon: Icons.location_on_outlined,
                          label: 'Ubicación',
                          value: _actual.ubicacionTexto,
                        ),
                        const SizedBox(height: 8),
                        _DetailRow(
                          icon: Icons.qr_code_rounded,
                          label: 'Código QR',
                          value: _actual.qrPayload,
                        ),
                        if (_actual.fechaInstalacion != null) ...[
                          const SizedBox(height: 8),
                          _DetailRow(
                            icon: Icons.calendar_today_outlined,
                            label: 'Instalación',
                            value: AppFormatters.fechaCorta(
                              _actual.fechaInstalacion,
                            ),
                          ),
                        ],
                        if (_actual.descripcion.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          _DetailRow(
                            icon: Icons.notes_outlined,
                            label: 'Descripción',
                            value: _actual.descripcion,
                          ),
                        ],
                        const SizedBox(height: 18),
                        ElevatedButton.icon(
                          onPressed: _abrirNuevaInspeccion,
                          icon: const Icon(Icons.assignment_add),
                          label: const Text('REGISTRAR INSPECCIÓN'),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () => Navigator.pushNamed(
                            context,
                            AppRoutes.qrPreview,
                            arguments: _actual,
                          ),
                          icon: const Icon(Icons.qr_code_2_rounded),
                          label: const Text('VER / DESCARGAR / IMPRIMIR QR'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const Row(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 20,
                      color: AppColors.secondarySlate,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Historial de inspecciones',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      'Más reciente primero',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                HistorialInspeccionesWidget(senaleticaId: _actual.id),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
