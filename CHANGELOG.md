# Changelog

Todos los cambios relevantes del proyecto **Señal Vial** se documentan en este archivo.

## [1.0.0] - 2026-12-30

### Agregado
- **Autenticación (RF-28):** Inicio y cierre de sesión con Firebase Authentication y guardia reactivo `AuthGate` en todas las rutas privadas.
- **Inventario y consulta (RF-29):** Listado en tiempo real de señaléticas activas desde Cloud Firestore con buscador por ID/nombre/ubicación, filtro por estado y manejo de estados de carga, vacío y error con reintento.
- **Registro de señaléticas (RF-30):** Formulario con validación regex `SIG-0001`, sugerencia correlativa de ID y prevención de duplicados.
- **Generación y exportación QR (RF-41, RF-42):** Código QR único codificando solo el ID del activo (sin datos personales), descarga PNG en galería, compartir imagen e impresión/exportación PDF.
- **Escaneo QR real (RF-33, RF-43, RF-44):** Lector con cámara (`mobile_scanner`), manejo de permisos con recuperación desde Ajustes, control anti-lectura duplicada y detección de QR no registrado o inactivo.
- **Inspecciones y evidencia fotográfica (RF-31, RF-32, RF-34, RF-35, RF-37):** Formulario con estado de conservación controlado (`Bueno`, `Regular`, `Malo`), observaciones obligatorias, recomendación opcional, captura fotográfica real con cámara, compresión JPEG (`1280×1280`, calidad `80`), subida a Firebase Storage y guardado atómico con `WriteBatch`.
- **Historial cronológico (RF-45):** Visualización de inspecciones ordenadas de más reciente a más antigua con respaldo en memoria si falta índice compuesto y compatibilidad de lectura para fotos Base64 legacy.
- **Identidad visual y calidad:** Tema Material Design 3 "Señal Vial", `ErrorMapper` centralizado, pruebas unitarias en `test/widget_test.dart`, documentación SDD en `/specs`, material comercial de tienda en `assets/store_listing/` y soporte de firma release mediante `android/key.properties`.
