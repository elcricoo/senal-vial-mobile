# 01 — Requerimientos Funcionales y No Funcionales

## Requerimientos Funcionales (MVP obligatorio)

| ID | Requerimiento | Prioridad | Criterio de aceptación verificable | Estado |
| :--- | :--- | :--- | :--- | :--- |
| **RF-28** | Autenticar técnicos | Alta | Inicio y cierre de sesión con Firebase Auth (correo/contraseña). `AuthGate` redirige a `LoginScreen` si no hay sesión activa e impide abrir rutas privadas. Credenciales inválidas muestran mensaje claro sin iniciar sesión. | Implementado |
| **RF-29** | Consultar señaléticas | Alta | Listado reactivo desde Cloud Firestore (`senaleticas` activas), con búsqueda por ID/nombre/ubicación, filtro por estado (`Todos`, `Bueno`, `Regular`, `Malo`), indicador de carga, estado vacío y acceso a la ficha de detalle. | Implementado |
| **RF-30** | Crear señalética desde terreno | Alta | Formulario validado con ID único formato `SIG-XXXX` (sugerido correlativo automáticamente), nombre/tipo y ubicación obligatorios, descripción opcional y estado inicial controlado. Evita duplicados en Firestore. | Implementado |
| **RF-31 / RF-32** | Capturar y asociar fotografías | Alta | Abre cámara real (`image_picker`), muestra vista previa, exige foto antes de guardar, la sube a Firebase Storage (`inspecciones/{senaleticaId}/{inspeccionId}.jpg`) con metadatos y guarda `fotoPath` y `fotoUrl` en Firestore. | Implementado |
| **RF-33 / RF-43** | Escanear QR | Alta | Lee códigos QR con cámara real (`mobile_scanner`), controla permisos (`permission_handler`), evita lecturas duplicadas (`DetectionSpeed.noDuplicates` + flag `_isProcessing`) y resuelve el activo en Firestore; informa si no existe o está inactivo. | Implementado |
| **RF-34** | Registrar inspecciones | Alta | Guarda documento en `inspecciones` vinculado a una única `senaleticaId`, con `id`, `tecnicoUid`, `tecnicoEmail`, `fechaHora` (`serverTimestamp`), `estadoConservacion`, `observacion`, `recomendacion`, `fotoPath` y `fotoUrl`. | Implementado |
| **RF-35** | Actualizar conservación | Alta | Selector controlado (`DropdownButtonFormField<EstadoConservacion>`) con valores `Bueno`, `Regular`, `Malo`. Actualiza `estadoActual` en `senaleticas` en el mismo `WriteBatch` atómico de la inspección. | Implementado |
| **RF-37** | Registrar observaciones | Alta | Campo obligatorio de observaciones técnicas y campo opcional de recomendación, ambos almacenados en el documento de inspección. | Implementado |
| **RF-41** | Generar QR | Alta | Genera un código QR único por señalética (`qr_flutter`) cuyo contenido es exclusivamente el ID del activo (sin datos personales). | Implementado |
| **RF-42** | Descargar QR | Media | Permite guardar la etiqueta PNG en la galería Android (`gal`), compartir la imagen (`share_plus`) e imprimir / exportar en PDF (`pdf` + `printing`). | Implementado |
| **RF-44** | Mostrar ficha | Alta | Al seleccionar desde el listado o escanear un QR válido, muestra la ficha con ID, estado, nombre, ubicación, código QR, fecha de instalación (si existe), descripción y accesos a QR, inspección e historial. | Implementado |
| **RF-45** | Consultar historial | Alta | Lista las inspecciones anteriores de la señalética ordenadas de más reciente a más antigua (`orderBy('fechaHora', descending: true)` con fallback automático en memoria si falta el índice compuesto). | Implementado |

## Requerimientos No Funcionales (RNF)

| ID | Categoría | Descripción / criterio verificable |
| :--- | :--- | :--- |
| **RNF-01** | Seguridad y privacidad | El QR no contiene datos personales. Las credenciales, keystores (`*.jks`, `*.keystore`, `key.properties`), `.env` y `google-services.json` están excluidos en `.gitignore`. Las reglas de Firebase restringen lectura/escritura a usuarios autenticados. |
| **RNF-02** | Usabilidad y accesibilidad | Interfaz Material Design 3 coherente con identidad Señal Vial, alto contraste en badges de estado (`Bueno`, `Regular`, `Malo`), áreas táctiles mínimas de `48dp` en botones, validaciones inline y mensajes legibles. |
| **RNF-03** | Resiliencia y errores | `ErrorMapper` traduce excepciones de Auth, Firestore, Storage y red (`SocketException`) a mensajes comprensibles. No se muestra éxito falso si falla la carga. En caso de fallo del batch en Firestore, se intenta eliminar la foto huérfana de Storage. |
| **RNF-04** | Integridad de datos | Uso de `WriteBatch` atómico para crear la inspección y actualizar `estadoActual` en la señalética. Prevención de doble envío mediante deshabilitación de controles mientras `_guardando == true`. |
| **RNF-05** | Rendimiento y optimización | Imágenes capturadas redimensionadas a máximo `1280×1280 px` y calidad JPEG `80` antes de subir a Storage. Compilación Android en modo `release`. |
| **RNF-06** | Compatibilidad | Compatible con Android API 24+ (`minSdk = maxOf(flutter.minSdkVersion, 24)`). Compatibilidad de lectura para registros legacy con `fotoUrl` en Base64. |
| **RNF-07** | Mantenibilidad | Arquitectura separada por capas (`app/`, `data/models/`, `data/services/`, `features/`, `shared/`) y código validado con `flutter analyze` y pruebas unitarias (`test/widget_test.dart`). |
