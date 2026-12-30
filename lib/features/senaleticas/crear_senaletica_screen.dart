import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/models/estado_conservacion.dart';
import '../../data/services/senaletica_service.dart';
import '../../shared/utils/error_mapper.dart';
import '../../shared/utils/formatters.dart';
import '../../shared/widgets/state_views.dart';

/// Formulario con validación para registrar nuevas señaléticas en terreno (RF-30).
/// Genera automáticamente un ID correlativo único tipo `SIG-0001`.
class CrearSenaleticaScreen extends StatefulWidget {
  const CrearSenaleticaScreen({super.key});

  @override
  State<CrearSenaleticaScreen> createState() => _CrearSenaleticaScreenState();
}

class _CrearSenaleticaScreenState extends State<CrearSenaleticaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idCtrl = TextEditingController();
  final _nombreCtrl = TextEditingController();
  final _ubicCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _service = SenaleticaService();

  EstadoConservacion _estado = EstadoConservacion.bueno;
  bool _cargandoId = true;
  bool _guardando = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _cargarIdSugerido();
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _nombreCtrl.dispose();
    _ubicCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarIdSugerido() async {
    setState(() => _cargandoId = true);
    try {
      final sugerido = await _service.generarSiguienteId();
      if (!mounted) return;
      _idCtrl.text = sugerido;
    } catch (_) {
      if (!mounted) return;
      if (_idCtrl.text.trim().isEmpty) {
        _idCtrl.text = 'SIG-0001';
      }
    } finally {
      if (mounted) setState(() => _cargandoId = false);
    }
  }

  Future<void> _guardar() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _guardando = true;
      _errorMsg = null;
    });

    try {
      final creada = await _service.crearSenaletica(
        id: _idCtrl.text,
        nombre: _nombreCtrl.text,
        ubicacionTexto: _ubicCtrl.text,
        descripcion: _descCtrl.text,
        estadoActual: _estado.label,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Señalética ${creada.id} registrada correctamente.'),
          backgroundColor: AppColors.estadoBueno,
        ),
      );
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.qrPreview,
        arguments: creada,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMsg = ErrorMapper.fromGeneral(e));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Señalética'),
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
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Identificación del activo',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'El código QR se generará automáticamente usando solo este ID (sin datos personales).',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _idCtrl,
                              enabled: !_guardando,
                              textCapitalization: TextCapitalization.characters,
                              decoration: InputDecoration(
                                labelText: 'ID único (ej. SIG-0001) *',
                                prefixIcon: const Icon(Icons.tag_rounded),
                                suffixIcon: _cargandoId
                                    ? const Padding(
                                        padding: EdgeInsets.all(14),
                                        child: SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      )
                                    : IconButton(
                                        tooltip: 'Sugerir siguiente ID',
                                        onPressed:
                                            _guardando ? null : _cargarIdSugerido,
                                        icon: const Icon(Icons.refresh_rounded),
                                      ),
                              ),
                              validator: AppValidators.senaleticaId,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _nombreCtrl,
                              enabled: !_guardando,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Nombre / tipo de señal *',
                                hintText: 'Ej. Señal PARE, Paso Peatonal',
                                prefixIcon: Icon(Icons.signpost_outlined),
                              ),
                              validator: (v) => AppValidators.requiredText(
                                v,
                                fieldName: 'El nombre o tipo',
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _ubicCtrl,
                              enabled: !_guardando,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Ubicación en terreno *',
                                hintText: 'Ej. Av. Libertad esq. Calle Prat',
                                prefixIcon: Icon(Icons.location_on_outlined),
                              ),
                              validator: (v) => AppValidators.requiredText(
                                v,
                                fieldName: 'La ubicación',
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _descCtrl,
                              enabled: !_guardando,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                labelText: 'Descripción técnica (opcional)',
                                hintText: 'Material, altura, visibilidad, referencias...',
                                alignLabelWithHint: true,
                                prefixIcon: Icon(Icons.notes_outlined),
                              ),
                            ),
                            const SizedBox(height: 14),
                            DropdownButtonFormField<EstadoConservacion>(
                              initialValue: _estado,
                              decoration: const InputDecoration(
                                labelText: 'Estado de conservación inicial *',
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
                                        setState(() => _estado = value);
                                      }
                                    },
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
                      onPressed: _guardando ? null : _guardar,
                      icon: _guardando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: AppColors.secondarySlate,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        _guardando
                            ? 'GUARDANDO...'
                            : 'GUARDAR Y GENERAR QR',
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
