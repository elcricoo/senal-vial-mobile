import 'package:cloud_firestore/cloud_firestore.dart';
import '../../app/config.dart';
import '../models/senaletica_model.dart';

/// Resultado detallado de búsqueda por QR para informar errores precisos.
enum QrLookupStatus { found, notFound, inactive }

class QrLookupResult {
  const QrLookupResult({
    required this.status,
    this.senaletica,
  });

  final QrLookupStatus status;
  final Senaletica? senaletica;
}

/// Repositorio Firestore para la colección `senaleticas` (RF-29, RF-30, RF-33, RF-43, RF-44).
class SenaleticaService {
  SenaleticaService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(AppConfig.colSenaleticas);

  /// Lista señaléticas activas en tiempo real, ordenadas por ID.
  /// Mantiene compatibilidad total con documentos ya existentes en Firebase.
  Stream<List<Senaletica>> watchSenaleticas() {
    return _col.snapshots().map((snapshot) {
      final items = snapshot.docs
          .map(Senaletica.fromFirestore)
          .where((item) => item.activa)
          .toList();
      items.sort((a, b) => a.id.compareTo(b.id));
      return items;
    });
  }

  /// Obtiene una señalética específica por su `docId`.
  Future<Senaletica?> getByDocId(String docId) async {
    final doc = await _col.doc(docId).get();
    if (!doc.exists) return null;
    return Senaletica.fromFirestore(doc);
  }

  /// Genera el próximo identificador único correlativo con formato `SIG-0001`.
  Future<String> generarSiguienteId() async {
    final snapshot = await _col.get();
    var maxNum = 0;
    final numRegex = RegExp(r'^SIG-(\d+)$', caseSensitive: false);

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final candidate = (data['id']?.toString().trim().isNotEmpty ?? false)
          ? data['id'].toString().trim()
          : doc.id;
      final match = numRegex.firstMatch(candidate);
      if (match != null) {
        final parsed = int.tryParse(match.group(1) ?? '');
        if (parsed != null && parsed > maxNum) {
          maxNum = parsed;
        }
      }
    }

    final nextNum = maxNum + 1;
    final padded = nextNum.toString().padLeft(AppConfig.senaleticaIdPadding, '0');
    return '${AppConfig.senaleticaIdPrefix}$padded';
  }

  /// Busca una señalética por código QR (o por su ID como respaldo compatible).
  Future<QrLookupResult> buscarPorQR(String rawQr) async {
    final code = rawQr.trim();
    if (code.isEmpty) {
      return const QrLookupResult(status: QrLookupStatus.notFound);
    }

    // 1. Buscar coincidencia exacta por campo `codigoQR`
    var query = await _col.where('codigoQR', isEqualTo: code).limit(1).get();

    // 2. Respaldo por campo `id` (si el QR contiene directamente SIG-0001)
    if (query.docs.isEmpty) {
      query = await _col.where('id', isEqualTo: code).limit(1).get();
    }

    Senaletica? found;
    if (query.docs.isNotEmpty) {
      found = Senaletica.fromFirestore(query.docs.first);
    } else {
      // 3. Respaldo por ID de documento directo
      final directDoc = await _col.doc(code).get();
      if (directDoc.exists) {
        found = Senaletica.fromFirestore(directDoc);
      }
    }

    if (found == null) {
      return const QrLookupResult(status: QrLookupStatus.notFound);
    }
    if (!found.activa) {
      return QrLookupResult(status: QrLookupStatus.inactive, senaletica: found);
    }
    return QrLookupResult(status: QrLookupStatus.found, senaletica: found);
  }

  /// Verifica duplicados y crea una nueva señalética cuyo QR contiene solo su ID.
  Future<Senaletica> crearSenaletica({
    required String id,
    required String nombre,
    required String ubicacionTexto,
    required String descripcion,
    required String estadoActual,
    DateTime? fechaInstalacion,
  }) async {
    final normalizedId = id.trim().toUpperCase();

    // Verificar si ya existe por docId o campo id
    final existingDoc = await _col.doc(normalizedId).get();
    if (existingDoc.exists) {
      throw Exception('Ya existe una señalética con el ID $normalizedId.');
    }
    final dupQuery = await _col
        .where('id', isEqualTo: normalizedId)
        .limit(1)
        .get();
    if (dupQuery.docs.isNotEmpty) {
      throw Exception('Ya existe una señalética registrada con el ID $normalizedId.');
    }

    final senaletica = Senaletica(
      docId: normalizedId,
      id: normalizedId,
      // Regla de seguridad: el QR contiene únicamente el identificador, sin datos personales.
      codigoQR: normalizedId,
      nombre: nombre.trim(),
      descripcion: descripcion.trim(),
      ubicacionTexto: ubicacionTexto.trim(),
      estadoActual: estadoActual,
      fechaInstalacion: fechaInstalacion ?? DateTime.now(),
      activa: true,
    );

    await _col.doc(normalizedId).set(senaletica.toMap());
    return senaletica;
  }
}
