import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/models/senaletica_model.dart';
import '../../data/services/qr_export_service.dart';
import '../../shared/utils/error_mapper.dart';
import '../../shared/widgets/qr_card_widget.dart';
import '../../shared/widgets/state_views.dart';

/// Pantalla para visualizar, descargar en galería, compartir e imprimir el QR (RF-41 y RF-42).
class QrPreviewScreen extends StatefulWidget {
  const QrPreviewScreen({super.key, required this.senaletica});

  final Senaletica senaletica;

  @override
  State<QrPreviewScreen> createState() => _QrPreviewScreenState();
}

class _QrPreviewScreenState extends State<QrPreviewScreen> {
  String? _busyAction;
  String? _errorMsg;

  Future<void> _ejecutar(
    String actionName,
    Future<void> Function() task, {
    String? successMessage,
  }) async {
    if (_busyAction != null) return;
    setState(() {
      _busyAction = actionName;
      _errorMsg = null;
    });

    try {
      await task();
      if (!mounted || successMessage == null) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successMessage),
          backgroundColor: AppColors.estadoBueno,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMsg = ErrorMapper.fromGeneral(e));
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _busyAction != null;

    return Scaffold(
      appBar: AppBar(
        title: Text('Código QR ${widget.senaletica.id}'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  QrCardWidget(senaletica: widget.senaletica),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryAmber.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.primaryAmber.withValues(alpha: 0.4),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          size: 18,
                          color: AppColors.secondarySlate,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Este código QR contiene únicamente el identificador del activo, sin datos personales.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.secondarySlate,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_errorMsg != null) ...[
                    const SizedBox(height: 12),
                    InlineErrorBanner(message: _errorMsg!),
                  ],
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: busy
                        ? null
                        : () => _ejecutar(
                              'descargar',
                              () => QrExportService.guardarEnGaleria(
                                widget.senaletica,
                              ),
                              successMessage:
                                  'Etiqueta QR guardada en la galería del dispositivo.',
                            ),
                    icon: _busyAction == 'descargar'
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.secondarySlate,
                            ),
                          )
                        : const Icon(Icons.download_rounded),
                    label: Text(
                      _busyAction == 'descargar'
                          ? 'GUARDANDO...'
                          : 'DESCARGAR EN GALERÍA (PNG)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: busy
                        ? null
                        : () => _ejecutar(
                              'compartir',
                              () => QrExportService.compartirQr(
                                widget.senaletica,
                              ),
                            ),
                    icon: _busyAction == 'compartir'
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.share_rounded),
                    label: const Text('COMPARTIR IMAGEN QR'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: busy
                        ? null
                        : () => _ejecutar(
                              'imprimir',
                              () => QrExportService.imprimirQr(
                                widget.senaletica,
                              ),
                            ),
                    icon: _busyAction == 'imprimir'
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.print_rounded),
                    label: const Text('IMPRIMIR / EXPORTAR PDF'),
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: () => Navigator.pushReplacementNamed(
                      context,
                      AppRoutes.senaleticaDetalle,
                      arguments: widget.senaletica,
                    ),
                    icon: const Icon(Icons.description_outlined),
                    label: const Text('Ver ficha de la señalética'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
