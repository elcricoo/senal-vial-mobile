import 'package:cloud_firestore/cloud_firestore.dart';
import 'estado_conservacion.dart';

/// Modelo de datos null-safe para la colección `inspecciones` en Cloud Firestore.
class Inspeccion {
  final String id;
  final String senaleticaId;
  final String tecnicoUid;
  final String tecnicoEmail;
  final DateTime? fechaHora;
  final String estadoConservacion;
  final String observacion;
  final String recomendacion;
  final String fotoPath;
  final String fotoUrl;

  const Inspeccion({
    required this.id,
    required this.senaleticaId,
    required this.tecnicoUid,
    required this.tecnicoEmail,
    this.fechaHora,
    required this.estadoConservacion,
    required this.observacion,
    this.recomendacion = '',
    this.fotoPath = '',
    this.fotoUrl = '',
  });

  EstadoConservacion get estado => EstadoConservacion.fromString(estadoConservacion);

  /// Permite compatibilidad con inspecciones antiguas guardadas en Base64.
  bool get isBase64Photo => fotoUrl.trim().startsWith('data:image');

  bool get hasPhoto => fotoUrl.trim().isNotEmpty;

  static DateTime? _parseFecha(Object? value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value.trim());
    }
    return null;
  }

  factory Inspeccion.fromMap(String docId, Map<String, dynamic> map) {
    final parsedId = (map['id']?.toString().trim().isNotEmpty ?? false)
        ? map['id'].toString().trim()
        : docId;

    return Inspeccion(
      id: parsedId,
      senaleticaId: map['senaleticaId']?.toString().trim() ?? '',
      tecnicoUid: map['tecnicoUid']?.toString().trim() ?? '',
      tecnicoEmail: map['tecnicoEmail']?.toString().trim() ?? 'No registrado',
      fechaHora: _parseFecha(map['fechaHora']),
      estadoConservacion:
          EstadoConservacion.fromString(map['estadoConservacion']).label,
      observacion: map['observacion']?.toString().trim() ?? '',
      recomendacion: map['recomendacion']?.toString().trim() ?? '',
      fotoPath: map['fotoPath']?.toString().trim() ?? '',
      fotoUrl: map['fotoUrl']?.toString().trim() ?? '',
    );
  }

  factory Inspeccion.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    return Inspeccion.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
  }

  Map<String, dynamic> toMap({bool useServerTimestamp = true}) {
    return {
      'id': id,
      'senaleticaId': senaleticaId,
      'tecnicoUid': tecnicoUid,
      'tecnicoEmail': tecnicoEmail,
      'fechaHora': useServerTimestamp
          ? FieldValue.serverTimestamp()
          : (fechaHora != null ? Timestamp.fromDate(fechaHora!) : null),
      'estadoConservacion':
          EstadoConservacion.fromString(estadoConservacion).label,
      'observacion': observacion.trim(),
      'recomendacion': recomendacion.trim(),
      'fotoPath': fotoPath.trim(),
      'fotoUrl': fotoUrl.trim(),
    };
  }
}
