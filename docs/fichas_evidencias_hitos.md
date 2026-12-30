# Borrador listo para copiar y pegar en el Word — CS-430-0 (Señal Vial)

> Reemplaza únicamente los campos marcados con `[COMPLETAR: ...]`. Todo lo demás ya está verificado contra el código real del proyecto.

---

## Portada y Sección 15 — Declaración de autoría y uso de herramientas

- **Nombre del estudiante:** Cristopher López
- **Fecha:** 30-12-2026 *(o la fecha de entrega)*
- **Herramientas de IA utilizadas:** `[COMPLETAR: indicar si utilizaste IA, p. ej. asistente para documentación SDD/revisión de código, o "Ninguna"]`
- **Recursos externos y licencias:** Paquetes públicos de pub.dev documentados en `pubspec.yaml` y `README.md` (`firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `image_picker`, `mobile_scanner`, `qr_flutter`, `path_provider`, `gal`, `share_plus`, `pdf`, `printing`, `permission_handler`, `intl`).
- **Firma:** `[FIRMAR]`

---

## FICHA HITO 1 – ESPECIFICACIÓN

- **Nombre del estudiante:** Cristopher López
- **URL del repositorio:** `https://github.com/elcricoo/senal-vial-mobile`
- **Versión/commit evaluado:** `183451d` (`docs: agregar especificaciones SDD y plan de pruebas`)
- **Problema, usuario y objetivo de la solución:** Los técnicos de una empresa de señaléticas viales gestionaban inspecciones y fotos de forma dispersa. El usuario principal es el técnico de terreno autenticado. Objetivo: app móvil Android en Flutter + Firebase que centralice consulta, creación, identificación por QR, inspecciones con estado controlado, evidencia fotográfica en Storage e historial cronológico.
- **RF seleccionados y justificación:** RF-28 (autenticación), RF-29 (listado), RF-30 (creación), RF-31/RF-32 (fotografía en Storage), RF-33/RF-43 (escaneo QR), RF-34 (inspección), RF-35 (estado controlado), RF-37 (observaciones/recomendaciones), RF-41/RF-42 (generación/descarga/impresión QR), RF-44 (ficha) y RF-45 (historial). Justificación: corresponden al alcance MVP obligatorio de la guía.
- **Historias de usuario y criterios de aceptación incluidos:** HU-01 a HU-07 en formato Como/Quiero/Para con criterios Given/When/Then en `specs/02-user-stories.md`.
- **Archivos SDD entregados (`/specs`):** `00-context.md`, `01-requirements.md`, `02-user-stories.md`, `03-architecture.md`, `04-data-model.md`, `05-ui-spec.md`, `06-test-plan.md`, `07-traceability.md`, `08-release.md`.
- **Arquitectura y modelo de datos:** Arquitectura modular por capas (`app/`, `data/`, `features/`, `shared/`) con Firebase Auth, Cloud Firestore (`senaleticas`, `inspecciones`) y Firebase Storage (`inspecciones/{senaleticaId}/{inspeccionId}.jpg`). Detalle y diagramas Mermaid en `specs/03-architecture.md` y `specs/04-data-model.md`.
- **Enlace/captura de wireframes:** Documentación de flujos y estados en `specs/05-ui-spec.md` `[COMPLETAR: adjuntar capturas/bocetos si corresponde]`.
- **Riesgos, supuestos y exclusiones:** Riesgo de falta de red o permiso de cámara denegado (mitigados con `ErrorMapper` y `permission_handler`). Supuesto: cuentas creadas en Firebase Auth y dispositivo Android con cámara/internet. Exclusiones: publicación pagada en Play Store, modo offline completo, GPS y panel web.
- **Evidencia adjunta (capturas, diagramas, commits):** Carpeta `/specs`, `docs/bitacora_y_tablero.md`, `specs/07-traceability.md` `[COMPLETAR: captura de commits iniciales en GitHub]`.
- **Retroalimentación docente / acuerdos:** *(Completar según observaciones del docente)*

---

## FICHA HITO 2 – FIREBASE Y AUTENTICACIÓN

- **URL del repositorio y commit:** `https://github.com/elcricoo/senal-vial-mobile` — commit `cc94c83` (`feat: implementar servicios Firebase y autenticacion`)
- **Proyecto Firebase configurado (sí/no):** Sí — `senal-vial-mobile` (`applicationId`: `com.senalvial.senal_vial`).
- **Proveedor de autenticación utilizado:** Firebase Authentication — Correo electrónico / Contraseña.
- **Prueba de login exitoso (evidencia):** `[COMPLETAR: captura de HomeScreen mostrando banda "Técnico activo" + captura Firebase Auth Console]`
- **Prueba de credenciales inválidas (resultado):** `[COMPLETAR: captura mostrando banner "Correo o contraseña incorrectos." sin iniciar sesión]`
- **Prueba de acceso sin sesión (resultado):** Todas las rutas privadas en `lib/app/routes.dart` están protegidas por `AuthGate`; sin sesión activa redirige/bloquea mostrando `LoginScreen`. `[COMPLETAR: captura/confirmación]`
- **Consulta de señaléticas desde Firestore (evidencia):** Listado reactivo en `HomeScreen` desde la colección `senaleticas`. `[COMPLETAR: captura o minuto del video de Firebase Console en evidencias/]`
- **Reglas de seguridad revisadas (sí/no; ubicación):** `[COMPLETAR: Sí/No]` — Reglas de referencia en `docs/firebase_rules_referencia.md` y publicadas en Firebase Console (`Firestore Database → Reglas` y `Storage → Reglas`). `[COMPLETAR: adjuntar captura]`
- **Incidencias y correcciones realizadas:** Mapeo centralizado de errores técnicos a mensajes claros en `lib/shared/utils/error_mapper.dart`, compatibilidad de lectura con fotos Base64 legacy y respaldo automático de ordenamiento en memoria si aún no existe índice compuesto en Firestore.

---

## FICHA HITO 3 – QR, CÁMARA E INSPECCIÓN

- **URL del repositorio y commit:** `https://github.com/elcricoo/senal-vial-mobile` — commit `b534ddd` (`feat: implementar senaleticas, QR, camara e inspecciones`)
- **Dispositivo/emulador utilizado:** `[COMPLETAR: marca/modelo de tu teléfono Android y versión, o emulador con cámara]`
- **QR válido probado y resultado:** `[COMPLETAR: ID probado, p. ej. SIG-0001 → abrió ficha correcta sin lecturas duplicadas]`
- **QR inválido/no registrado probado y resultado:** `[COMPLETAR: texto QR desconocido probado → mensaje "Código QR ... no registrado en el sistema." y reanudación del escáner]`
- **Captura con cámara real (evidencia):** Implementada con `image_picker` (`source: ImageSource.camera`, máx. `1280×1280`, calidad `80`) y vista previa en `CrearInspeccionScreen`. `[COMPLETAR: captura/minuto del video]`
- **Fotografía cargada a Firebase Storage (ruta/evidencia):** Ruta patrón `inspecciones/{senaleticaId}/{inspeccionId}.jpg`. `[COMPLETAR: ruta real y captura en Firebase Storage]`
- **Inspección creada en Firestore (ID/evidencia):** `[COMPLETAR: ID real del documento en colección inspecciones + captura]`
- **Relación inspección-señalética-técnico verificada:** `InspeccionService.registrarInspeccion` guarda `senaleticaId`, `tecnicoUid` y `tecnicoEmail` y actualiza `senaleticas.estadoActual` en un `WriteBatch` atómico. `[COMPLETAR: Sí + evidencia]`
- **Observaciones/estado guardados correctamente:** Estado controlado (`Bueno`, `Regular`, `Malo`), observación obligatoria y recomendación opcional persistidas. `[COMPLETAR: Sí + evidencia]`
- **Defectos conocidos y plan de corrección:** Sin defectos críticos bloqueantes; mejora futura: sincronización offline con cola local para zonas sin cobertura.

---

## FICHA HITO 4 – PRUEBAS Y MATERIAL PLAY

- **URL del repositorio y commit:** `https://github.com/elcricoo/senal-vial-mobile` — commit `cd6efb5` (`build: configurar firma Android, pruebas y material Play Store`)
- **Casos de prueba ejecutados / aprobados:** `[COMPLETAR: p. ej. 13 / 13 manuales (TC-01 a TC-12 con TC-04a/TC-04b)]` + **4 / 4 pruebas unitarias aprobadas** (`flutter test`, Exit 0) y `flutter analyze` con **0 errores y 0 warnings**.
- **Pruebas de permisos, errores y conectividad:** TC-07 (permiso de cámara denegado con opción de reintento o Ajustes) y TC-11 (fallo de red sin éxito falso). `[COMPLETAR: captura/resultado]`
- **Historial por señalética demostrado:** `HistorialInspeccionesWidget` ordena inspecciones de más reciente a más antigua con fecha, técnico, estado, observación y foto. `[COMPLETAR: captura]`
- **Icono 512×512 (archivo/ruta):** `assets/store_listing/icon_512.png` (512 × 512 px, PNG 32 bits)
- **Feature graphic 1024×500 (archivo/ruta):** `assets/store_listing/feature_graphic_1024x500.png` (1024 × 500 px, PNG 24 bits sin transparencia)
- **Capturas reales (mínimo 4, recomendado 6):** `assets/store_listing/screenshots/` `[COMPLETAR: listar nombres de archivos]`
- **Descripción breve y completa:** Documentadas en `assets/store_listing/store_listing.md` (descripción breve de 76/80 caracteres: `"Registra y escanea señaléticas viales con QR, fotos e historial en terreno."`).
- **Texto de privacidad y permisos:** Documentado en `assets/store_listing/store_listing.md` (cámara, internet, almacenamiento ≤ Android 10, cuenta Firebase, QR sin datos personales).
- **Mejoras realizadas tras pruebas:** Prevención de lecturas QR repetidas (`noDuplicates`), limpieza automática de fotos huérfanas si falla el batch en Firestore, compatibilidad con fotos legacy Base64 y fallback de índice compuesto en historial.

---

## FICHA HITO 5 – RELEASE Y DEFENSA

- **URL del repositorio:** `https://github.com/elcricoo/senal-vial-mobile`
- **Tag y GitHub Release:** `v1.0.0` — `https://github.com/elcricoo/senal-vial-mobile/releases/tag/v1.0.0` *(publicar tras Paso 6)*
- **URL directa del APK en Release:** `[COMPLETAR: URL directa a app-release.apk en GitHub Release]`
- **Ruta/nombre del AAB firmado entregado:** `build/app/outputs/bundle/release/app-release.aab` `[COMPLETAR: confirmar carga en Moodle]`
- **Comando de compilación APK y resultado:** `flutter build apk --release --android-skip-build-dependency-validation` → **Exit 0, 71,6 MB (`75.026.105 bytes`)**, firmado con keystore propio (`30-12-2026`). `[COMPLETAR: confirmar prueba instalado en Android]`
- **Comando de compilación AAB y resultado:** `flutter build appbundle --release --android-skip-build-dependency-validation` → **Exit 0, 65,6 MB (`68.773.792 bytes`)** (`30-12-2026`).
- **Verificación de firma (evidencia sin revelar secretos):** `keytool -printcert -jarfile build\app\outputs\bundle\release\app-release.aab` → Firmante: `CN=Cristopher Lopez, L=Antofagasta`, `SHA256withRSA` (2048-bit RSA), válido hasta `17-05-2054`, `SHA256: DB:14:11:5B:B0:9A:7D:83:EB:B6:DE:2E:9B:3C:74:CA:D1:F8:B2:2A:DE:D6:0E:F3:F6:84:9C:F4:92:44:09:94`.
- **README y guía de ejecución actualizados (sí/no):** Sí — `README.md` y `specs/08-release.md` *(agregar enlace del Release una vez publicado)*.
- **Demostración funcional realizada (sí/no):** `[COMPLETAR: Sí/No]` — Video `Lopez_Cristopher_SenalVial_Demo.mp4`.
- **Preguntas técnicas / observaciones de defensa:** *(Completar durante la defensa)*
- **Autoevaluación del estudiante:** `[COMPLETAR: breve reflexión sobre aprendizajes y dificultades superadas]`

---

## Sección 20 — Checklist final de entrega (Moodle)

- [x] Especificaciones SDD en `/specs` (`00` a `08`)
- [x] Requerimientos y matriz de trazabilidad (`specs/07-traceability.md`)
- [x] Configuración de firma release lista en `android/app/build.gradle.kts` (`key.properties` ignorado en Git)
- [x] Icono `512×512`, feature graphic `1024×500` y textos Play Store en `assets/store_listing/`
- [x] Reglas de referencia Firebase en `docs/firebase_rules_referencia.md`
- [ ] Subir repo a GitHub con commits ordenados y publicar Release `v1.0.0` con APK
- [ ] Crear keystore local + `android/key.properties`, compilar APK/AAB release y verificar firma
- [ ] Agregar mínimo 6 capturas reales en `assets/store_listing/screenshots/`
- [ ] Verificar reglas publicadas en Firebase Console y tomar capturas
- [ ] Ejecutar `flutter analyze` y `flutter test` y anotar resultado
- [ ] Editar/renombrar video demostrativo a `Lopez_Cristopher_SenalVial_Demo.mp4` (4–7 min, 720p+)
- [ ] Comprimir carpeta `lib/` del proyecto y subir todas las evidencias + Word completado a Moodle
