import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../app/config.dart';
import '../../app/theme.dart';
import '../../data/models/estado_conservacion.dart';
import '../../data/models/senaletica_model.dart';
import '../../data/services/inspeccion_service.dart';
import '../../shared/utils/error_mapper.dart';
import '../../shared/utils/formatters.dart';
import '../../shared/widgets/state_views.dart';

/// Formulario de inspección en terreno con captura fotográfica real y subida a Firebase Storage
/// (RF-31, RF-32, RF-34, RF-35, RF-37).
class CrearInspeccionScreen extends StatefulWidget {
  const CrearInspeccionScreen({super.key, required this.senaletica});

  final Senaletica senaletica;

  @override
  State<CrearInspeccionScreen> createState() => _CrearInspeccionScreenState();
}

class _CrearInspeccionScreenState extends State<CrearInspeccionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _obsCtrl = TextEditingController();
  final _recCtrl = TextEditingController();
  final _service = InspeccionService();
  final _picker = ImagePicker();

  late EstadoConservacion _estadoSeleccionado;
  File? _fotoCapturada;
  bool _capturandoFoto = false;
  bool _guardando = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _estadoSeleccionado =
        EstadoConservacion.fromString(widget.senaletica.estadoActual);
  }

  @override
  void dispose() {
    _obsCtrl.dispose();
    _recCtrl.dispose();
    super.dispose();
  }

  Future<void> _tomarFoto() async {
    if (_capturandoFoto || _guardando) return;
    setState(() {
      _capturandoFoto = true;
      _errorMsg = null;
    });

    try {
      final status = await Permission.camera.request();
      if (!mounted) return;

      if (!status.isGranted) {
        final permanent = status.isPermanentlyDenied;
        setState(() {
          _errorMsg = permanent
              ? 'Permiso de cámara denegado permanentemente. Habilítalo en los ajustes del dispositivo.'
              : 'Debes otorgar permiso de cámara para capturar la evidencia fotográfica.';
        });
        if (permanent) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Permiso de cámara denegado.'),
              action: SnackBarAction(
                label: 'Ajustes',
                onPressed: openAppSettings,
              ),
            ),
          );
        }
        return;
      }

      final XFile? foto = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: AppConfig.maxPhotoWidth,
        maxHeight: AppConfig.maxPhotoHeight,
        imageQuality: AppConfig.photoQuality,
      );

      if (!mounted) return;
      if (foto != null) {
        setState(() => _fotoCapturada = File(foto.path));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMsg = ErrorMapper.fromGeneral(
          e,
          fallback:
              'No se pudo abrir la cámara del dispositivo. Verifica los permisos.',
        );
      });
    } finally {
      if (mounted) setState(() => _capturandoFoto = false);
    }
  }

  Future<void> _guardar() async {
    FocusScope.of(context).unfocus();
    if (_guardando) return;
    if (!_formKey.currentState!.validate()) return;

    if (_fotoCapturada == null) {
      setState(() {
        _errorMsg =
            'Debes capturar una fotografía de evidencia con la cámara antes de guardar.';
      });
      return;
    }

    setState(() {
      _guardando = true;
      _errorMsg = null;
    });

    try {
      await _service.registrarInspeccion(
        senaletica: widget.senaletica,
        nuevoEstado: _estadoSeleccionado.label,
        observacion: _obsCtrl.text,
        recomendacion: _recCtrl.text,
        imagenFile: _fotoCapturada!,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Inspección y fotografía guardadas exitosamente.'),
          backgroundColor: AppColors.estadoBueno,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMsg = ErrorMapper.fromGeneral(
          e,
          fallback:
              'No se pudo guardar la inspección. Verifica tu conexión a Internet e intenta nuevamente.',
        );
      });
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _guardando || _capturandoFoto;

    return Scaffold(
      appBar: AppBar(
        title: Text('Inspeccionar ${widget.senaletica.id}'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Resumen del activo seleccionado
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.secondarySlate,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.signpost_rounded,
                                color: AppColors.primaryAmber,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${widget.senaletica.id} · ${widget.senaletica.nombre}',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.senaletica.ubicacionTexto,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Datos de inspección
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DropdownButtonFormField<EstadoConservacion>(
                              initialValue: _estadoSeleccionado,
                              decoration: const InputDecoration(
                                labelText: 'Estado de conservación *',
                                prefixIcon: Icon(Icons.fact_check_outlined),
                              ),
                              items: EstadoConservacion.values
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Row(
                                        children: [
                                          Icon(e.icon, size: 18, color: e.color),
                                          const SizedBox(width: 8),
                                          Text(e.label),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: _guardando
                                  ? null
                                  : (value) {
                                      if (value != null) {
                                        setState(
                                          () => _estadoSeleccionado = value,
                                        );
                                      }
                                    },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _obsCtrl,
                              enabled: !_guardando,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                labelText: 'Observaciones técnicas *',
                                hintText:
                                    'Describe daños, visibilidad, reflectancia, estado del soporte...',
                                alignLabelWithHint: true,
                                prefixIcon: Icon(Icons.edit_note_rounded),
                              ),
                              validator: (v) => AppValidators.requiredText(
                                v,
                                fieldName: 'La observación técnica',
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _recCtrl,
                              enabled: !_guardando,
                              maxLines: 2,
                              decoration: const InputDecoration(
                                labelText: 'Recomendación (opcional)',
                                hintText:
                                    'Ej. Limpiar lámina, reprogramar mantención o reemplazar.',
                                alignLabelWithHint: true,
                                prefixIcon: Icon(Icons.lightbulb_outline),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Evidencia fotográfica
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Evidencia fotográfica *',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'La foto se captura con la cámara real y se sube a Firebase Storage.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (_fotoCapturada != null) ...[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  _fotoCapturada!,
                                  height: 220,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            OutlinedButton.icon(
                              onPressed: busy ? null : _tomarFoto,
                              icon: _capturandoFoto
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.camera_alt_outlined),
                              label: Text(
                                _fotoCapturada == null
                                    ? 'CAPTURAR FOTOGRAFÍA'
                                    : 'VOLVER A TOMAR FOTO',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    if (_errorMsg != null) ...[
                      const SizedBox(height: 14),
                      InlineErrorBanner(message: _errorMsg!),
                    ],

                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: busy ? null : _guardar,
                      icon: _guardando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: AppColors.secondarySlate,
                              ),
                            )
                          : const Icon(Icons.cloud_upload_outlined),
                      label: Text(
                        _guardando
                            ? 'SUBIENDO Y GUARDANDO...'
                            : 'GUARDAR INSPECCIÓN',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
