# 05 — Especificación de Interfaz de Usuario (UI/UX)

## 1. Identidad visual Señal Vial
Definida en `lib/app/theme.dart` y `lib/shared/widgets/app_brand_header.dart` usando **Material Design 3**:

| Rol | Color / Token | Hex |
| :--- | :--- | :--- |
| Primario (Ámbar vial) | `AppColors.primaryAmber` | `#F59E0B` |
| Primario oscuro | `AppColors.primaryAmberDark` | `#D97706` |
| Secundario (Pizarra) | `AppColors.secondarySlate` | `#1E293B` |
| Superficie oscura | `AppColors.surfaceSlate` | `#0F172A` |
| Fondo general | `AppColors.background` | `#F8FAFC` |
| Tarjetas | `AppColors.cardSurface` | `#FFFFFF` |
| Borde sutil | `AppColors.border` | `#E2E8F0` |
| Estado **Bueno** | Texto `#15803D` / Fondo `#DCFCE7` | Alto contraste |
| Estado **Regular** | Texto `#B45309` / Fondo `#FEF3C7` | Alto contraste |
| Estado **Malo** | Texto `#B91C1C` / Fondo `#FEE2E2` | Alto contraste |

- **Logotipo:** Ícono `Icons.traffic_rounded` en ámbar dentro de contenedor redondeado pizarra con borde ámbar + palabra `SEÑAL VIAL` + tagline `Gestión e Inspección en Terreno`.
- **Accesibilidad:** Contraste alto entre texto y fondo, botones con altura mínima `48–50dp`, `tooltip` en botones de ícono, etiquetas claras en campos de formulario.
- **Responsividad:** `SingleChildScrollView` + `ConstrainedBox(maxWidth: 420–520)` en formularios, `LayoutBuilder` en barra de acciones de `HomeScreen` (apila botones si ancho `< 330px`) y en marco guía de `QrScannerScreen`.

## 2. Flujo de navegación

```mermaid
flowchart LR
    Login["LoginScreen (/login)"] -->|Sesión válida| Home["HomeScreen (/home)"]
    Home -->|Escanear QR| Scanner["QrScannerScreen (/qr-scanner)"]
    Home -->|Nueva señal| Crear["CrearSenaleticaScreen (/senaleticas/crear)"]
    Home -->|Tocar tarjeta| Detalle["SenaleticaDetalleScreen (/senaleticas/detalle)"]
    Home -->|Ícono QR| QR["QrPreviewScreen (/senaleticas/qr)"]
    Crear -->|Guardar OK| QR
    Scanner -->|QR válido| Detalle
    QR -->|Ver ficha| Detalle
    Detalle -->|Ver/Descargar QR| QR
    Detalle -->|Registrar inspección| Insp["CrearInspeccionScreen (/inspecciones/crear)"]
    Insp -->|Guardar OK| Detalle
```

## 3. Pantallas y estados obligatorios

| Pantalla | Archivo | Componentes clave | Estados manejados |
| :--- | :--- | :--- | :--- |
| Inicio de sesión | `features/auth/login_screen.dart` | Logo, email, password con toggle visibilidad, botón `INGRESAR` | Validación inline, carga (`CircularProgressIndicator`), `InlineErrorBanner` |
| Inicio / Menú técnico | `features/senaleticas/home_screen.dart` | Banda de técnico activo, acciones `ESCANEAR QR` / `NUEVA SEÑAL`, buscador, `ChoiceChip` de estado, lista reactiva | Carga inicial, lista vacía, filtro sin resultados, error con botón reintentar, diálogo de cierre de sesión |
| Nueva señalética | `features/senaleticas/crear_senaletica_screen.dart` | Campo ID con sugerencia automática (`refresh`), nombre, ubicación, descripción, selector de estado | Cargando ID sugerido, validación regex `SIG-XXXX`, error de duplicado/red, guardando |
| Vista previa QR | `features/senaleticas/qr_preview_screen.dart` | `QrCardWidget`, aviso de privacidad (sin datos personales), botones PNG / Compartir / Imprimir PDF | Estado ocupado por acción (`_busyAction`), confirmación Snackbar verde, `InlineErrorBanner` |
| Escáner QR | `features/qr_scanner/qr_scanner_screen.dart` | `MobileScanner`, marco guía ámbar responsivo, botón linterna, banner inferior de estado | Verificando permiso, permiso denegado / denegado permanente (`Abrir Ajustes`), cámara no disponible, procesando lectura, QR no encontrado/inactivo |
| Ficha de señalética | `features/senaleticas/senaletica_detalle_screen.dart` | Tarjeta de detalle, `EstadoBadge`, botones `REGISTRAR INSPECCIÓN` y `VER/DESCARGAR/IMPRIMIR QR`, `HistorialInspeccionesWidget` | `RefreshIndicator`, historial vacío, error de carga |
| Formulario de inspección | `features/inspecciones/crear_inspeccion_screen.dart` | Resumen del activo, dropdown controlado (`Bueno`/`Regular`/`Malo`), observación obligatoria, recomendación opcional, captura de foto y vista previa | Validación obligatoria de foto y observación, permiso de cámara denegado, capturando foto, subiendo y guardando (`WriteBatch`), error de red |

## 4. Wireframes / Prototipos reales
Las capturas reales de la interfaz funcionando en Android se almacenarán en `assets/store_listing/screenshots/` (ver `assets/store_listing/store_listing.md`).
> `[COMPLETAR: Agregar aquí capturas o enlace a wireframes/Figma si el docente solicita bocetos previos.]`
