/// Configuración global y constantes de dominio para Señal Vial.
class AppConfig {
  const AppConfig._();

  static const String appName = 'Señal Vial';
  static const String appTagline = 'Gestión e Inspección en Terreno';
  static const String appVersion = '1.0.0';

  // Colecciones en Cloud Firestore
  static const String colSenaleticas = 'senaleticas';
  static const String colInspecciones = 'inspecciones';

  // Carpeta raíz en Firebase Storage
  static const String storageInspeccionesDir = 'inspecciones';

  // Formato de identificador único para señaléticas (ej. SIG-0001)
  static const String senaleticaIdPrefix = 'SIG-';
  static const int senaleticaIdPadding = 4;
  static final RegExp senaleticaIdRegex = RegExp(r'^SIG-\d{4,}$');

  // Límites de captura fotográfica
  static const double maxPhotoWidth = 1280;
  static const double maxPhotoHeight = 1280;
  static const int photoQuality = 80;
}
