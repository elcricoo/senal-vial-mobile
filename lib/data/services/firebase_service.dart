import 'dart:io';
import '../models/inspeccion_model.dart';
import '../models/senaletica_model.dart';
import 'inspeccion_service.dart';
import 'senaletica_service.dart';

/// Fachada de compatibilidad que agrupa los servicios de Firestore y Storage.
class FirebaseService {
  FirebaseService({
    SenaleticaService? senaleticaService,
    InspeccionService? inspeccionService,
  })  : _senaleticaService = senaleticaService ?? SenaleticaService(),
        _inspeccionService = inspeccionService ?? InspeccionService();

  final SenaleticaService _senaleticaService;
  final InspeccionService _inspeccionService;

  Stream<List<Senaletica>> getSenaleticas() =>
      _senaleticaService.watchSenaleticas();

  Future<QrLookupResult> buscarPorQR(String qrCode) =>
      _senaleticaService.buscarPorQR(qrCode);

  Future<String> generarSiguienteId() =>
      _senaleticaService.generarSiguienteId();

  Future<Senaletica> crearSenaletica({
    required String id,
    required String nombre,
    required String ubicacionTexto,
    required String descripcion,
    required String estadoActual,
  }) {
    return _senaleticaService.crearSenaletica(
      id: id,
      nombre: nombre,
      ubicacionTexto: ubicacionTexto,
      descripcion: descripcion,
      estadoActual: estadoActual,
    );
  }

  Future<Inspeccion> registrarInspeccion({
    required Senaletica senaletica,
    required String nuevoEstado,
    required String observacion,
    required String recomendacion,
    required File imagenFile,
  }) {
    return _inspeccionService.registrarInspeccion(
      senaletica: senaletica,
      nuevoEstado: nuevoEstado,
      observacion: observacion,
      recomendacion: recomendacion,
      imagenFile: imagenFile,
    );
  }

  Stream<List<Inspeccion>> getHistorial(String senaleticaId) =>
      _inspeccionService.watchHistorial(senaleticaId);
}
