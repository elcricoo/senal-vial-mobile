# 07 — Matriz de Trazabilidad (RF → HU → Spec → Código → Commit → Prueba → Evidencia)

| RF | Historia | Spec | Archivos principales | Commit | Prueba | Evidencia |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **RF-28** | HU-01 | `01-requirements.md`, `03-architecture.md` | `lib/app/routes.dart`, `lib/data/services/auth_service.dart`, `lib/features/auth/login_screen.dart` | `7bf0434`, `cc94c83` | TC-01, TC-02, TC-03 | `[COMPLETAR captura/video]` |
| **RF-29** | HU-02 | `01-requirements.md`, `05-ui-spec.md` | `lib/data/services/senaletica_service.dart`, `lib/features/senaleticas/home_screen.dart` | `cc94c83`, `b534ddd` | TC-04a | `[COMPLETAR captura/video]` |
| **RF-30** | HU-03 | `01-requirements.md`, `04-data-model.md` | `lib/features/senaleticas/crear_senaletica_screen.dart`, `lib/data/services/senaletica_service.dart`, `lib/shared/utils/formatters.dart` | `7bf0434`, `cc94c83`, `b534ddd` | TC-04b + unit test `SIG-0001` | `[COMPLETAR captura/video]` |
| **RF-31 / RF-32** | HU-06 | `01-requirements.md`, `04-data-model.md` | `lib/features/inspecciones/crear_inspeccion_screen.dart`, `lib/data/services/storage_service.dart`, `lib/shared/widgets/foto_evidencia_view.dart` | `7bf0434`, `cc94c83`, `b534ddd` | TC-07, TC-08, TC-09 | `[COMPLETAR captura Storage]` |
| **RF-33 / RF-43** | HU-05 | `01-requirements.md`, `03-architecture.md` | `lib/features/qr_scanner/qr_scanner_screen.dart`, `lib/data/services/senaletica_service.dart` | `cc94c83`, `b534ddd` | TC-05, TC-06, TC-07 | `[COMPLETAR captura/video]` |
| **RF-34** | HU-06 | `01-requirements.md`, `04-data-model.md` | `lib/data/models/inspeccion_model.dart`, `lib/data/services/inspeccion_service.dart` | `7bf0434`, `cc94c83` | TC-09, TC-11 | `[COMPLETAR captura Firestore]` |
| **RF-35** | HU-06 | `01-requirements.md`, `04-data-model.md` | `lib/data/models/estado_conservacion.dart`, `lib/features/inspecciones/crear_inspeccion_screen.dart` | `7bf0434`, `b534ddd` | TC-09 + unit test `EstadoConservacion` | `[COMPLETAR captura]` |
| **RF-37** | HU-06 | `01-requirements.md`, `05-ui-spec.md` | `lib/features/inspecciones/crear_inspeccion_screen.dart` | `b534ddd` | TC-09 | `[COMPLETAR captura Firestore]` |
| **RF-41** | HU-04 | `01-requirements.md`, `03-architecture.md` | `lib/shared/widgets/qr_card_widget.dart`, `lib/data/services/qr_export_service.dart` | `7bf0434`, `cc94c83` | TC-04b | `[COMPLETAR captura]` |
| **RF-42** | HU-04 | `01-requirements.md`, `05-ui-spec.md` | `lib/features/senaleticas/qr_preview_screen.dart`, `lib/data/services/qr_export_service.dart` | `cc94c83`, `b534ddd` | TC-04b | `[COMPLETAR captura/video]` |
| **RF-44** | HU-05 | `01-requirements.md`, `05-ui-spec.md` | `lib/features/senaleticas/senaletica_detalle_screen.dart` | `b534ddd` | TC-05 | `[COMPLETAR captura/video]` |
| **RF-45** | HU-07 | `01-requirements.md`, `04-data-model.md` | `lib/features/inspecciones/historial_inspecciones_widget.dart`, `lib/data/services/inspeccion_service.dart` | `cc94c83`, `b534ddd` | TC-10 | `[COMPLETAR captura/video]` |
