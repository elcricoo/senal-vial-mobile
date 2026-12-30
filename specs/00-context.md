# 00 — Contexto del Proyecto: Señal Vial

## 1. Problema
Una empresa dedicada a la fabricación e instalación de señaléticas viales necesita que sus técnicos en terreno consulten el inventario de activos, los identifiquen rápidamente mediante un código QR y registren inspecciones periódicas con evidencia fotográfica. Cuando estos registros se llevan en formularios en papel, fotos sueltas o planillas manuales, la información queda dispersa, se pierde la trazabilidad del estado de conservación y resulta difícil consultar el historial de cada señalética.

## 2. Objetivo
Desarrollar de forma individual una aplicación móvil Android (**Señal Vial**) en **Flutter/Dart** integrada con **Firebase** (Authentication, Cloud Firestore y Storage) que permita a un técnico autenticado:
- Consultar y registrar señaléticas viales con identificador único (`SIG-XXXX`).
- Generar, descargar/compartir/imprimir y escanear códigos QR únicos por señalética.
- Capturar fotografías reales con la cámara del dispositivo y asociarlas a cada inspección en la nube.
- Registrar inspecciones actualizando el estado de conservación (`Bueno`, `Regular`, `Malo`) y consultar su historial cronológico.

## 3. Usuarios objetivo
- **Técnico de terreno (usuario principal):** persona autorizada que cuenta con credenciales en Firebase Authentication y utiliza la aplicación desde un dispositivo Android para consultar señaléticas, escanear códigos QR, registrar inspecciones y adjuntar fotografías.

## 4. Alcance (MVP incluido)
- Autenticación con correo y contraseña y protección de todas las vistas privadas (`AuthGate` / `AppRouter`).
- Listado en tiempo real de señaléticas activas desde Cloud Firestore, con búsqueda y filtro por estado.
- Creación de nuevas señaléticas con validación de formato (`SIG-0001`), sugerencia correlativa de ID y prevención de duplicados.
- Generación de código QR único (payload únicamente el ID, sin datos personales), descarga PNG en galería, compartir imagen e impresión/exportación a PDF.
- Escaneo real de QR con cámara (`mobile_scanner`), manejo de permisos y control anti-lectura duplicada.
- Ficha de detalle de señalética con acceso a QR, nueva inspección e historial ordenado de más reciente a más antigua.
- Formulario de inspección con estado controlado (`Bueno`, `Regular`, `Malo`), observación obligatoria, recomendación opcional y foto obligatoria tomada con cámara real.
- Persistencia atómica en Firestore (`WriteBatch`) y almacenamiento de evidencia en Firebase Storage con metadatos y reversión ante fallos.
- Manejo de errores comprensibles (credenciales inválidas, QR desconocido/inactivo, permiso de cámara denegado, sin conexión).

## 5. Exclusiones (fuera del alcance)
- Publicación pagada en Google Play Store (solo se prepara APK release y AAB firmado).
- Modo offline completo con cola de sincronización diferida.
- Gestión administrativa de usuarios, roles avanzados o eliminación masiva de activos desde la app móvil.
- Captura GPS / mapa interactivo de geolocalización.
- Panel web de reportería o dashboard gerencial.

## 6. Restricciones
- Plataforma objetivo: **Android** (con `minSdk >= 24`, Gradle Kotlin DSL, Java 17).
- Stack tecnológico obligatorio: Flutter/Dart, Firebase Auth, Cloud Firestore, Firebase Storage, Git + GitHub.
- Seguridad: no almacenar datos personales en el QR; no publicar keystores (`*.jks`, `*.keystore`), `key.properties`, `.env` ni `google-services.json` en el repositorio.
- Captura fotográfica y lectura QR deben realizarse con cámara real (no simulaciones ni imágenes estáticas).

## 7. Supuestos
- El dispositivo Android dispone de cámara funcional y conexión a Internet para autenticarse, consultar y persistir datos en Firebase.
- Las cuentas de técnicos son creadas previamente en Firebase Authentication.
- El proyecto Firebase `senal-vial-mobile` está configurado para el paquete `com.senalvial.senal_vial`.
- Los documentos de `senaleticas` existentes en Firestore respetan los campos definidos en `04-data-model.md`.
