# 03 — Arquitectura Técnica

## 1. Estilo arquitectónico
La aplicación utiliza una **arquitectura modular por capas y funcionalidades (*feature-first*)**, separando configuración/navegación, modelos y servicios de datos, vistas por módulo y utilidades/widgets compartidos.

```text
lib/
├── main.dart                     # Inicialización de WidgetsFlutterBinding y Firebase
├── firebase_options.dart         # Opciones FlutterFire para proyecto senal-vial-mobile
├── app/
│   ├── app.dart                  # MaterialApp con tema y AppRouter
│   ├── config.dart               # Constantes de dominio, colecciones y límites de foto
│   ├── routes.dart               # Rutas nombradas, AuthGate y AppRouter protegido
│   └── theme.dart                # Sistema de diseño Material 3 (identidad Señal Vial)
├── data/
│   ├── models/                   # Modelos null-safe y enum EstadoConservacion
│   └── services/                 # Repositorios Firebase (Auth, Firestore, Storage) y QR export
├── features/
│   ├── auth/                     # LoginScreen (RF-28)
│   ├── senaleticas/              # Home, Crear, Detalle y Vista previa QR
│   ├── qr_scanner/               # Escáner real con cámara y control de permisos
│   └── inspecciones/             # Formulario de inspección e historial cronológico
└── shared/
    ├── utils/                    # ErrorMapper y AppFormatters/AppValidators
    └── widgets/                  # Logo, EstadoBadge, FotoEvidenciaView, QrCard, StateViews
```

## 2. Diagrama de componentes y flujo de datos

```mermaid
flowchart TD
    UI["Pantallas Flutter (features/)"] --> Router["AppRouter + AuthGate"]
    Router --> Auth["AuthService (Firebase Auth)"]
    UI --> SenSvc["SenaleticaService"]
    UI --> InspSvc["InspeccionService"]
    UI --> QrExp["QrExportService"]
    InspSvc --> StoSvc["StorageService"]
    InspSvc --> Auth
    SenSvc --> FS["Cloud Firestore (senaleticas / inspecciones)"]
    InspSvc --> FS
    StoSvc --> ST["Firebase Storage (inspecciones/)"]
    QrExp --> Device["Galería / Share / PDF Print"]
    UI --> Cam["Cámara real (image_picker / mobile_scanner)"]
```

## 3. Navegación y protección de rutas
Todas las rutas privadas en `AppRouter` (`/` / `/home`, `/senaleticas/crear`, `/senaleticas/detalle`, `/senaleticas/qr`, `/qr-scanner`, `/inspecciones/crear`) están envueltas por `AuthGate`, un `StreamBuilder<User?>` conectado a `FirebaseAuth.instance.authStateChanges()`.

- Si el estado está en espera: muestra `LoadingStateView`.
- Si no hay usuario autenticado: renderiza `LoginScreen`.
- Si falta el argumento `Senaletica` en rutas de detalle/QR/inspección: renderiza una vista controlada de error (`_missingArgumentRoute`) en vez de lanzar excepción.

## 4. Decisiones técnicas clave
1. **Payload mínimo en QR:** solo se codifica el `id` único (`SIG-XXXX`) sin datos personales ni URLs sensibles.
2. **Escritura atómica (`WriteBatch`):** `InspeccionService.registrarInspeccion` sube primero la foto a Storage, luego crea la inspección y actualiza `senaleticas.estadoActual` en un solo batch. Si el batch falla, se invoca `deleteByPath` para evitar fotos huérfanas.
3. **Fallback de índice compuesto en historial:** `watchHistorial` intenta consultar con `where('senaleticaId', isEqualTo: ...).orderBy('fechaHora', descending: true)`. Si Firestore devuelve `failed-precondition` por falta de índice compuesto, cambia automáticamente a ordenamiento en memoria.
4. **Anti-duplicado en QR:** `MobileScannerController` usa `DetectionSpeed.noDuplicates` y un flag `_isProcessing` con `_controller.stop()` antes de consultar Firestore.
5. **Optimización de imágenes:** `image_picker` limita capturas a `1280×1280 px` y calidad JPEG `80`.
6. **Compatibilidad legacy:** `FotoEvidenciaView` y `Inspeccion.isBase64Photo` permiten seguir visualizando fotos antiguas en Base64 mientras las nuevas se guardan en Firebase Storage.
7. **Manejo centralizado de errores:** `ErrorMapper` estandariza mensajes claros para Firebase Auth, Cloud Firestore, Firebase Storage y fallos de red (`SocketException`).
8. **Entorno y dependencias principales:** Flutter 3.47.9 / Dart 3.13.7; `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `image_picker`, `mobile_scanner`, `qr_flutter`, `path_provider`, `gal`, `share_plus`, `pdf`, `printing`, `permission_handler`, `intl`.

## 5. Permisos Android
Declarados en `android/app/src/main/AndroidManifest.xml`:
- `android.permission.INTERNET`
- `android.permission.CAMERA` (hardware `required="false"`)
- `android.permission.WRITE_EXTERNAL_STORAGE` con `android:maxSdkVersion="29"` (guardado QR en Android ≤ 10)
