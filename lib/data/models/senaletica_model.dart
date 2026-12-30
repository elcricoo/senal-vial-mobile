import 'package:cloud_firestore/cloud_firestore.dart';
import 'estado_conservacion.dart';

/// Modelo de datos null-safe para la colección `senaleticas` en Cloud Firestore.
class Senaletica {
  final String docId;
  final String id;
  final String codigoQR;
  final String nombre;
  final String descripcion;
  final String ubicacionTexto;
  final String estadoActual;
  final DateTime? fechaInstalacion;
  final bool activa;

  const Senaletica({
    required this.docId,
    required this.id,
    required this.codigoQR,
    required this.nombre,
    required this.descripcion,
    required this.ubicacionTexto,
    required this.estadoActual,
    this.fechaInstalacion,
    this.activa = true,
  });

  /// Estado de conservación tipado para controles UI.
  EstadoConservacion get estado => EstadoConservacion.fromString(estadoActual);

  /// Contenido seguro para codificar en QR (prioriza el ID único sin datos personales).
  String get qrPayload {
    final candidate = codigoQR.trim();
    return candidate.isNotEmpty ? candidate : id.trim();
  }

  static DateTime? _parseFecha(Object? value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value.trim());
    }
    return null;
  }

  factory Senaletica.fromMap(String docId, Map<String, dynamic> map) {
    final parsedId = (map['id']?.toString().trim().isNotEmpty ?? false)
        ? map['id'].toString().trim()
        : docId;
    final parsedQr = (map['codigoQR']?.toString().trim().isNotEmpty ?? false)
        ? map['codigoQR'].toString().trim()
        : parsedId;

    return Senaletica(
      docId: docId,
      id: parsedId,
      codigoQR: parsedQr,
      nombre: map['nombre']?.toString().trim() ?? 'Sin nombre',
      descripcion: map['descripcion']?.toString().trim() ?? '',
      ubicacionTexto: map['ubicacionTexto']?.toString().trim() ?? 'Sin ubicación',
      estadoActual: EstadoConservacion.fromString(map['estadoActual']).label,
      fechaInstalacion: _parseFecha(map['fechaInstalacion']),
      activa: map['activa'] is bool ? map['activa'] as bool : true,
    );
  }

  factory Senaletica.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    return Senaletica.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id.trim(),
      'codigoQR': qrPayload,
      'nombre': nombre.trim(),
      'descripcion': descripcion.trim(),
      'ubicacionTexto': ubicacionTexto.trim(),
      'estadoActual': EstadoConservacion.fromString(estadoActual).label,
      'fechaInstalacion': fechaInstalacion != null
          ? Timestamp.fromDate(fechaInstalacion!)
          : FieldValue.serverTimestamp(),
      'activa': activa,
    };
  }

  Senaletica copyWith({
    String? docId,
    String? id,
    String? codigoQR,
    String? nombre,
    String? descripcion,
    String? ubicacionTexto,
    String? estadoActual,
    DateTime? fechaInstalacion,
    bool? activa,
  }) {
    return Senaletica(
      docId: docId ?? this.docId,
      id: id ?? this.id,
      codigoQR: codigoQR ?? this.codigoQR,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      ubicacionTexto: ubicacionTexto ?? this.ubicacionTexto,
      estadoActual: estadoActual ?? this.estadoActual,
      fechaInstalacion: fechaInstalacion ?? this.fechaInstalacion,
      activa: activa ?? this.activa,
    );
  }
}
