import 'package:flutter_test/flutter_test.dart';
import 'package:senal_vial/data/models/estado_conservacion.dart';
import 'package:senal_vial/data/models/inspeccion_model.dart';
import 'package:senal_vial/data/models/senaletica_model.dart';
import 'package:senal_vial/shared/utils/formatters.dart';

void main() {
  group('Modelos y validadores Señal Vial', () {
    test('Senaletica.fromMap maneja valores nulos de forma segura', () {
      final s = Senaletica.fromMap('doc-1', {});
      expect(s.id, 'doc-1');
      expect(s.codigoQR, 'doc-1');
      expect(s.estadoActual, 'Bueno');
      expect(s.activa, isTrue);
    });

    test('Inspeccion detecta correctamente fotos Base64 legacy y URLs Storage', () {
      final legacy = Inspeccion.fromMap('i1', {
        'fotoUrl': 'data:image/jpeg;base64,AAAA',
      });
      final storage = Inspeccion.fromMap('i2', {
        'fotoPath': 'inspecciones/SIG-0001/i2.jpg',
        'fotoUrl': 'https://firebasestorage.googleapis.com/example.jpg',
      });
      expect(legacy.isBase64Photo, isTrue);
      expect(storage.isBase64Photo, isFalse);
      expect(storage.hasPhoto, isTrue);
    });

    test('EstadoConservacion normaliza etiquetas válidas', () {
      expect(EstadoConservacion.fromString('malo'), EstadoConservacion.malo);
      expect(EstadoConservacion.fromString('Regular'), EstadoConservacion.regular);
      expect(EstadoConservacion.fromString('desconocido'), EstadoConservacion.bueno);
    });

    test('Validador de ID acepta formato SIG-0001 y rechaza inválidos', () {
      expect(AppValidators.senaleticaId('SIG-0001'), isNull);
      expect(AppValidators.senaleticaId('ABC-12'), isNotNull);
      expect(AppValidators.senaleticaId(''), isNotNull);
    });
  });
}
