# 04 — Modelo de Datos y Seguridad Firebase

## 1. Cloud Firestore

### Colección: `senaleticas`
ID de documento: igual al identificador único normalizado (ej. `SIG-0001`).

| Campo | Tipo | Obligatorio | Descripción |
| :--- | :--- | :--- | :--- |
| `id` | `String` | Sí | Identificador único con formato `^SIG-\d{4,}$` (ej. `SIG-0001`). |
| `codigoQR` | `String` | Sí | Valor codificado en el QR. Por seguridad es idéntico a `id` (sin datos personales). |
| `nombre` | `String` | Sí | Nombre o tipo de señalética (ej. `Señal PARE`). |
| `descripcion` | `String` | No | Detalles técnicos (material, altura, referencias). |
| `ubicacionTexto` | `String` | Sí | Ubicación descriptiva en terreno. |
| `estadoActual` | `String` | Sí | Valor controlado: `Bueno`, `Regular` o `Malo`. |
| `fechaInstalacion` | `Timestamp` | Sí | Fecha de instalación/registro (`FieldValue.serverTimestamp()` si no se entrega). |
| `activa` | `bool` | Sí | Indica si el activo está operativo y visible en el listado (`true` por defecto). |

### Colección: `inspecciones`
ID de documento: autogenerado por Firestore (`_col.doc()`).

| Campo | Tipo | Obligatorio | Descripción |
| :--- | :--- | :--- | :--- |
| `id` | `String` | Sí | Identificador único de la inspección (mismo `doc.id`). |
| `senaleticaId` | `String` | Sí | Clave foránea lógica hacia `senaleticas.id`. |
| `tecnicoUid` | `String` | Sí | UID del técnico autenticado en Firebase Auth. |
| `tecnicoEmail` | `String` | Sí | Correo del técnico autenticado al momento de inspeccionar. |
| `fechaHora` | `Timestamp` | Sí | Fecha/hora del servidor (`FieldValue.serverTimestamp()`). |
| `estadoConservacion` | `String` | Sí | Valor controlado: `Bueno`, `Regular` o `Malo`. |
| `observacion` | `String` | Sí | Observación técnica obligatoria registrada en terreno. |
| `recomendacion` | `String` | No | Acción recomendada o seguimiento sugerido. |
| `fotoPath` | `String` | Sí (nuevas) | Ruta relativa en Firebase Storage (`inspecciones/{senaleticaId}/{inspeccionId}.jpg`). |
| `fotoUrl` | `String` | Sí | URL de descarga de Storage (o Base64 `data:image...` en registros legacy). |

### Relaciones
```mermaid
erDiagram
    SENALETICAS ||--o{ INSPECCIONES : "tiene"
    SENALETICAS {
        string id PK
        string codigoQR
        string nombre
        string ubicacionTexto
        string estadoActual
        timestamp fechaInstalacion
        bool activa
    }
    INSPECCIONES {
        string id PK
        string senaleticaId FK
        string tecnicoUid
        string tecnicoEmail
        timestamp fechaHora
        string estadoConservacion
        string observacion
        string recomendacion
        string fotoPath
        string fotoUrl
    }
```

### Índice compuesto recomendado
- Colección: `inspecciones`
- Campos: `senaleticaId` (**Ascending**), `fechaHora` (**Descending**)
- *Nota:* Si el índice aún no existe en la consola de Firebase, `InspeccionService.watchHistorial` detecta `failed-precondition` y aplica ordenamiento en memoria automáticamente.

## 2. Firebase Storage
- **Ruta:** `inspecciones/{safeSignId}/{inspeccionId}.jpg`
- **Content-Type:** `image/jpeg`
- **Custom metadata:** `senaleticaId`, `inspeccionId`, `tecnicoUid`.
- **Optimización cliente:** resolución máxima `1280×1280 px`, calidad JPEG `80`.

## 3. Reglas de seguridad
No dejar reglas abiertas (`if true`). Revisar las reglas recomendadas y compararlas con lo publicado en Firebase Console en [docs/firebase_rules_referencia.md](../docs/firebase_rules_referencia.md).

- **Principio mínimo:** solo usuarios autenticados (`request.auth != null`) pueden leer/escribir `senaleticas`, `inspecciones` y `inspecciones/{senaleticaId}/{archivo}`.
- **Integridad de inspección:** `request.resource.data.tecnicoUid == request.auth.uid` y `estadoConservacion in ['Bueno', 'Regular', 'Malo']`.
- **Validación Storage:** solo `image/.*` y tamaño máximo razonable (ej. `< 5 MB`).
