import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../app/config.dart';
import '../models/inspeccion_model.dart';
import '../models/senaletica_model.dart';
import 'auth_service.dart';
import 'storage_service.dart';

/// Servicio Firestore + Storage para la colección `inspecciones` (RF-31, RF-32, RF-34, RF-35, RF-37, RF-45).
class InspeccionService {
  InspeccionService({
    FirebaseFirestore? firestore,
    AuthService? authService,
    StorageService? storageService,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _authService = authService ?? AuthService(),
        _storageService = storageService ?? StorageService();

  final FirebaseFirestore _db;
  final AuthService _authService;
  final StorageService _storageService;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(AppConfig.colInspecciones);

  /// Registra una nueva inspección subiendo la foto a Firebase Storage
  /// y actualizando atómicamente `inspecciones` y `senaleticas.estadoActual`.
  Future<Inspeccion> registrarInspeccion({
    required Senaletica senaletica,
    required String nuevoEstado,
    required String observacion,
    required String recomendacion,
    required File imagenFile,
  }) async {
    final user = _authService.requireCurrentUser();
    final docRef = _col.doc();

    // 1. Subir evidencia fotográfica a Firebase Storage (RF-31 / RF-32)
    final uploaded = await _storageService.uploadInspeccionPhoto(
      senaleticaId: senaletica.id,
      inspeccionId: docRef.id,
      tecnicoUid: user.uid,
      file: imagenFile,
    );

    final inspeccion = Inspeccion(
      id: docRef.id,
      senaleticaId: senaletica.id,
      tecnicoUid: user.uid,
      tecnicoEmail: user.email ?? '',
      estadoConservacion: nuevoEstado,
      observacion: observacion.trim(),
      recomendacion: recomendacion.trim(),
      fotoPath: uploaded.fotoPath,
      fotoUrl: uploaded.fotoUrl,
    );

    // 2. Persistir inspección y actualizar estado de la señalética en un batch atómico
    final batch = _db.batch();
    batch.set(docRef, inspeccion.toMap(useServerTimestamp: true));
    batch.update(
      _db.collection(AppConfig.colSenaleticas).doc(senaletica.docId),
      {'estadoActual': nuevoEstado},
    );

    try {
      await batch.commit();
      return inspeccion;
    } catch (e) {
      // Revertir archivo en Storage para evitar datos huérfanos
      await _storageService.deleteByPath(uploaded.fotoPath);
      rethrow;
    }
  }

  /// Consulta el historial de inspecciones ordenado de más reciente a más antigua (RF-45).
  /// Si aún no se crea el índice compuesto en Firestore, usa respaldo automático
  /// ordenado en memoria para no interrumpir la operación.
  Stream<List<Inspeccion>> watchHistorial(String senaleticaId) {
    final controller = StreamController<List<Inspeccion>>();
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? sub;
    var usingFallback = false;

    List<Inspeccion> mapAndSort(QuerySnapshot<Map<String, dynamic>> snap) {
      final list = snap.docs.map(Inspeccion.fromFirestore).toList();
      list.sort((a, b) {
        final da = a.fechaHora ?? DateTime.fromMillisecondsSinceEpoch(0);
        final db = b.fechaHora ?? DateTime.fromMillisecondsSinceEpoch(0);
        return db.compareTo(da);
      });
      return list;
    }

    void startFallback() {
      if (usingFallback || controller.isClosed) return;
      usingFallback = true;
      sub?.cancel();
      sub = _col
          .where('senaleticaId', isEqualTo: senaleticaId)
          .snapshots()
          .listen(
            (snap) => controller.add(mapAndSort(snap)),
            onError: controller.addError,
          );
    }

    sub = _col
        .where('senaleticaId', isEqualTo: senaleticaId)
        .orderBy('fechaHora', descending: true)
        .snapshots()
        .listen(
          (snap) => controller.add(snap.docs.map(Inspeccion.fromFirestore).toList()),
          onError: (Object error, StackTrace stack) {
            if (error is FirebaseException &&
                error.code == 'failed-precondition') {
              startFallback();
            } else if (!controller.isClosed) {
              controller.addError(error, stack);
            }
          },
        );

    controller.onCancel = () async {
      await sub?.cancel();
    };

    return controller.stream;
  }
}
