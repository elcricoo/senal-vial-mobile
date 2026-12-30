import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../../app/config.dart';

/// Resultado de la carga de una fotografía en Firebase Storage.
class UploadedPhotoResult {
  const UploadedPhotoResult({
    required this.fotoPath,
    required this.fotoUrl,
  });

  final String fotoPath;
  final String fotoUrl;
}

/// Servicio de almacenamiento de fotografías de inspección en Firebase Storage (RF-31 / RF-32).
class StorageService {
  StorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Future<UploadedPhotoResult> uploadInspeccionPhoto({
    required String senaleticaId,
    required String inspeccionId,
    required String tecnicoUid,
    required File file,
  }) async {
    final safeSignId = senaleticaId.trim().replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final storagePath =
        '${AppConfig.storageInspeccionesDir}/$safeSignId/$inspeccionId.jpg';

    final ref = _storage.ref().child(storagePath);
    final metadata = SettableMetadata(
      contentType: 'image/jpeg',
      customMetadata: {
        'senaleticaId': senaleticaId.trim(),
        'inspeccionId': inspeccionId.trim(),
        'tecnicoUid': tecnicoUid.trim(),
      },
    );

    final snapshot = await ref.putFile(file, metadata);
    final downloadUrl = await snapshot.ref.getDownloadURL();

    return UploadedPhotoResult(
      fotoPath: storagePath,
      fotoUrl: downloadUrl,
    );
  }

  /// Eliminación tolerante a fallos usada para revertir archivos huérfanos.
  Future<void> deleteByPath(String path) async {
    if (path.trim().isEmpty) return;
    try {
      await _storage.ref().child(path).delete();
    } catch (_) {
      // No interrumpir el flujo principal si la limpieza falla.
    }
  }
}
