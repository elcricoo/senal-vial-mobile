# Señal Vial — Aplicación Móvil Android (CS-430-0)

Aplicación móvil desarrollada en **Flutter / Dart** y **Firebase** para que técnicos autenticados en terreno consulten señaléticas viales, generen y escaneen códigos QR únicos, registren inspecciones con estado de conservación controlado y adjunten evidencia fotográfica persistida en la nube.

---

## Alcance funcional implementado (MVP)

- **RF-28 — Autenticación**: Inicio y cierre de sesión con Firebase Authentication (correo y contraseña). Todas las rutas privadas están protegidas por `AuthGate` y `AppRouter`.
- **RF-29 — Consultar señaléticas**: Listado en tiempo real desde Cloud Firestore (`senaleticas`) con búsqueda por ID/nombre/ubicación, filtro por estado, indicadores de carga, estado vacío y reintento ante errores de red.
- **RF-30 — Crear señalética**: Formulario con validación para registrar nuevas señaléticas desde terreno con ID único correlativo tipo `SIG-0001`.
- **RF-41 y RF-42 — Generar y descargar QR**: Generación de código QR único por señalética (**contiene únicamente el ID**, sin datos personales) con opciones para **descargar PNG en galería**, **compartir imagen** e **imprimir / exportar PDF**.
- **RF-33, RF-43 y RF-44 — Escanear QR y mostrar ficha**: Escaneo real con cámara (`mobile_scanner`), control de permisos (`permission_handler`), prevención de lecturas duplicadas y apertura directa de la ficha de detalle (o error claro si no existe o está inactiva).
- **RF-31 y RF-32 — Capturar y asociar fotografías**: Captura real con cámara (`image_picker`), vista previa, carga a **Firebase Storage** (`inspecciones/{senaleticaId}/{inspeccionId}.jpg`) y guardado de `fotoPath` y `fotoUrl` en Firestore. *(Incluye compatibilidad de lectura para inspecciones anteriores guardadas en Base64.)*
- **RF-34, RF-35 y RF-37 — Registrar inspección**: Formulario vinculado a la señalética que persiste `id`, `senaleticaId`, `tecnicoUid`, `tecnicoEmail`, `fechaHora`, `estadoConservacion` (`Bueno`, `Regular`, `Malo`), `observacion`, `recomendacion`, `fotoPath` y `fotoUrl`, y actualiza `estadoActual` en la señalética de forma atómica (`WriteBatch`).
- **RF-45 — Consultar historial**: Historial de inspecciones en la ficha de la señalética ordenado de más reciente a más antigua (con respaldo automático en memoria si aún no se crea el índice compuesto en Firestore).

---

## Estructura del proyecto (`lib/`)

```text
lib/
├── main.dart                                  # Arranque e inicialización de Firebase
├── firebase_options.dart                      # Configuración FlutterFire existente (intacta)
├── app/
│   ├── app.dart                               # MaterialApp principal
│   ├── config.dart                            # Constantes globales y colecciones
│   ├── routes.dart                            # Rutas nombradas y AuthGate protegido
│   └── theme.dart                             # Identidad visual Material Design 3
├── data/
│   ├── models/
│   │   ├── estado_conservacion.dart           # Enum controlado (Bueno, Regular, Malo)
│   │   ├── senaletica_model.dart              # Modelo null-safe de señalética
│   │   └── inspeccion_model.dart              # Modelo null-safe de inspección
│   └── services/
│       ├── auth_service.dart                  # Firebase Auth
│       ├── senaletica_service.dart            # Firestore señaléticas + ID SIG-XXXX + QR
│       ├── storage_service.dart               # Firebase Storage (evidencias)
│       ├── inspeccion_service.dart            # Firestore inspecciones + batch atómico
│       ├── qr_export_service.dart             # PNG galería, compartir y PDF imprimible
│       └── firebase_service.dart              # Fachada de compatibilidad
├── features/
│   ├── auth/
│   │   └── login_screen.dart                  # RF-28
│   ├── senaleticas/
│   │   ├── home_screen.dart                   # RF-29
│   │   ├── crear_senaletica_screen.dart       # RF-30
│   │   ├── senaletica_detalle_screen.dart     # RF-44 y RF-45
│   │   └── qr_preview_screen.dart             # RF-41 y RF-42
│   ├── qr_scanner/
│   │   └── qr_scanner_screen.dart             # RF-33, RF-43 y RF-44
│   └── inspecciones/
│       ├── crear_inspeccion_screen.dart       # RF-31, RF-32, RF-34, RF-35, RF-37
│       └── historial_inspecciones_widget.dart # RF-45
└── shared/
    ├── utils/
    │   ├── error_mapper.dart                  # Mensajes claros de red/Firebase/permisos
    │   └── formatters.dart                    # Formateo de fechas y validadores
    └── widgets/
        ├── app_brand_header.dart              # Logotipo e identidad "Señal Vial"
        ├── estado_badge.dart                  # Chip accesible de estado
        ├── foto_evidencia_view.dart           # Imagen Storage URL + compatibilidad Base64
        ├── qr_card_widget.dart                # Tarjeta visual QR
        └── state_views.dart                   # Vistas de carga, vacío, error y banners
```

---

## Modelo de datos en Firebase

### Cloud Firestore

1. **Colección `senaleticas`**:
   - `id` (`String`, ej. `SIG-0001`)
   - `codigoQR` (`String`, mismo valor que `id`, sin datos personales)
   - `nombre` (`String`)
   - `descripcion` (`String`)
   - `ubicacionTexto` (`String`)
   - `estadoActual` (`String`: `Bueno` | `Regular` | `Malo`)
   - `fechaInstalacion` (`Timestamp`)
   - `activa` (`bool`)

2. **Colección `inspecciones`**:
   - `id` (`String`)
   - `senaleticaId` (`String`)
   - `tecnicoUid` (`String`)
   - `tecnicoEmail` (`String`)
   - `fechaHora` (`Timestamp`, generado por `FieldValue.serverTimestamp()`)
   - `estadoConservacion` (`String`: `Bueno` | `Regular` | `Malo`)
   - `observacion` (`String`)
   - `recomendacion` (`String`)
   - `fotoPath` (`String`, ruta en Storage)
   - `fotoUrl` (`String`, URL de descarga o Base64 legacy en registros antiguos)

> **Índice compuesto recomendado (opcional para rendimiento)**:
> Colección `inspecciones` → `senaleticaId` (Ascendente) + `fechaHora` (Descendente).
> Si el índice aún no existe en consola, la app aplica ordenamiento en memoria automáticamente.

### Firebase Storage

- Ruta: `inspecciones/{senaleticaId}/{inspeccionId}.jpg`
- Metadatos: `contentType: image/jpeg`, `senaleticaId`, `inspeccionId`, `tecnicoUid`.

---

## Dependencias principales y justificación

| Paquete | Función |
| :--- | :--- |
| `firebase_core` | Inicialización de Firebase con `lib/firebase_options.dart` |
| `firebase_auth` | Autenticación con correo/contraseña y cierre de sesión (RF-28) |
| `cloud_firestore` | Persistencia en tiempo real de `senaleticas` e `inspecciones` |
| `firebase_storage` | Almacenamiento de fotografías de evidencia (RF-31/RF-32) |
| `image_picker` | Captura fotográfica real con la cámara del dispositivo |
| `mobile_scanner` | Lectura real de códigos QR con cámara y anti-duplicado |
| `qr_flutter` | Generación visual y renderizado PNG del código QR |
| `path_provider` | Creación de archivos temporales PNG para compartir o descargar |
| `gal` | Guardado directo de la etiqueta QR en la galería Android |
| `share_plus` | Compartir la imagen QR mediante el menú nativo de Android |
| `pdf` y `printing` | Exportación e impresión directa en PDF de la etiqueta QR |
| `permission_handler` | Solicitud y recuperación de permisos de cámara |
| `intl` | Formateo de fechas en ficha e historial |

Entorno verificado: **Flutter 3.47.9 (stable)** / **Dart 3.13.7**.

---

## Permisos Android configurados

En `android/app/src/main/AndroidManifest.xml`:
- `android.permission.INTERNET`
- `android.permission.CAMERA`
- `android.permission.WRITE_EXTERNAL_STORAGE` (`maxSdkVersion="29"`, para guardar QR en galería en Android 10 o inferior)

---

## Seguridad y configuración local

- No subir archivos de firma (`*.jks`, `*.keystore`, `key.properties`), `.env` ni `android/app/google-services.json` a repositorios públicos (ya excluidos en `.gitignore`).
- El proyecto inicializa Firebase mediante `lib/firebase_options.dart` (proyecto `senal-vial-mobile`).
- Si necesitas vincular `android/app/google-services.json`, colócalo localmente y asegúrate de que `applicationId` en `android/app/build.gradle.kts` (`com.senalvial.senal_vial`) coincida con el `package_name` registrado en Firebase Console.

---

## Comandos de ejecución, pruebas y compilación

```bash
# Instalar dependencias
flutter pub get

# Análisis estático y pruebas unitarias
flutter analyze
flutter test

# Ejecutar en dispositivo o emulador Android
flutter run

# Compilar APK de producción (release)
flutter build apk --release
# Salida: build/app/outputs/flutter-apk/app-release.apk

# Compilar Android App Bundle (AAB) release
flutter build appbundle --release
# Salida: build/app/outputs/bundle/release/app-release.aab
```

### Firma release (ejemplo sin credenciales reales)

`android/app/build.gradle.kts` lee automáticamente `android/key.properties` cuando existe (archivo ignorado en Git). Puedes copiar la plantilla `android/key.properties.example` como `android/key.properties`:

```properties
storePassword=TU_PASSWORD_KEYSTORE
keyPassword=TU_PASSWORD_KEY
keyAlias=upload
storeFile=C:/ruta/segura/upload-keystore.jks
```

---

## Documentación SDD, Evidencias y Publicación

- **Especificaciones SDD (`/specs`):** `00-context.md` a `08-release.md`.
- **Documentación y apoyo (`/docs`):** `firebase_rules_referencia.md`, `bitacora_y_tablero.md` y `fichas_evidencias_hitos.md`.
- **Material Google Play (`assets/store_listing/`):** `icon_512.png` (512×512, 32-bit), `feature_graphic_1024x500.png` (1024×500, 24-bit), `store_listing.md` y carpeta `screenshots/`.
- **Notas de versión:** [CHANGELOG.md](CHANGELOG.md).
- **GitHub Release (APK):** `[COMPLETAR: enlace al Release v1.0.0]`
