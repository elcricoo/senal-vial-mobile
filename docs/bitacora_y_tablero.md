# Tablero de Tareas y Checklist de Hitos — Señal Vial

| Hito | Tarea | Estado | Evidencia / Archivo |
| :--- | :--- | :--- | :--- |
| **Hito 1** | Definir contexto, requerimientos RF/RNF e historias de usuario | Hecho | `specs/00-context.md`, `specs/01-requirements.md`, `specs/02-user-stories.md` |
| **Hito 1** | Documentar arquitectura, modelo de datos, UI, pruebas y trazabilidad | Hecho | `specs/03-architecture.md` a `specs/07-traceability.md` |
| **Hito 1** | Crear repositorio GitHub y realizar commits iniciales ordenados | Hecho | `https://github.com/elcricoo/senal-vial-mobile` (`3469e7f` → `cd6efb5`) |
| **Hito 2** | Implementar Firebase Auth y rutas protegidas (`AuthGate`) | Hecho | `lib/app/routes.dart`, `lib/data/services/auth_service.dart`, `lib/features/auth/login_screen.dart` |
| **Hito 2** | Configurar/revisar reglas de seguridad en Firebase Console y capturar | Pendiente (manual) | `docs/firebase_rules_referencia.md` + captura consola |
| **Hito 2** | Evidenciar login exitoso, clave inválida y acceso sin sesión | Pendiente (manual) | Capturas reales |
| **Hito 3** | Implementar listado, creación, ficha y vista previa/exportación QR | Hecho | `lib/features/senaleticas/`, `lib/data/services/qr_export_service.dart` |
| **Hito 3** | Implementar escáner QR real, cámara, inspección e historial | Hecho | `lib/features/qr_scanner/`, `lib/features/inspecciones/`, `lib/data/services/storage_service.dart` |
| **Hito 3** | Evidenciar flujo completo QR/cámara/Firestore/Storage | Pendiente (manual) | Capturas + video `Lopez_Cristopher_SenalVial_Demo.mp4` |
| **Hito 4** | Generar textos Play Store, ícono `512×512` y feature graphic `1024×500` | Hecho | `assets/store_listing/` |
| **Hito 4** | Tomar mínimo 6 capturas reales de la app en Android | Pendiente (manual) | `assets/store_listing/screenshots/` |
| **Hito 4** | Ejecutar `flutter analyze`, `flutter test` y matriz TC-01..TC-12 | Pendiente (manual) | `specs/06-test-plan.md` |
| **Hito 5** | Configurar lectura de `android/key.properties` en Gradle | Hecho | `android/app/build.gradle.kts` |
| **Hito 5** | Crear keystore propio, compilar APK/AAB release y verificar firma | Pendiente (manual) | `specs/08-release.md` |
| **Hito 5** | Publicar Tag `v1.0.0` y GitHub Release con `app-release.apk` | Pendiente (manual) | URL Release en `README.md` y `specs/08-release.md` |
| **Hito 5** | Completar fichas en Word, comprimir `lib/` y subir a Moodle | Pendiente (manual) | `docs/fichas_evidencias_hitos.md` |
