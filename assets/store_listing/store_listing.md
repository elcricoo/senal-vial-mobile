# Ficha Comercial — Google Play Store (Señal Vial)

> **Nota:** Esta ficha está lista para presentar en la evaluación. No se requiere cuenta pagada ni publicación real en Google Play.

## Identidad y textos comerciales

- **Nombre de la app:** Señal Vial
- **Tagline / subtítulo:** Gestión e Inspección en Terreno
- **Descripción breve (76 / 80 caracteres):**
  `Registra y escanea señaléticas viales con QR, fotos e historial en terreno.`

- **Descripción completa:**
  > Señal Vial es una aplicación móvil Android diseñada para que técnicos de mantenimiento e inspección vial centralicen su trabajo en terreno de forma rápida, ordenada y trazable.
  >
  > **Funciones principales:**
  > - **Acceso seguro:** Inicio y cierre de sesión con Firebase Authentication; todas las pantallas operativas están protegidas.
  > - **Inventario en tiempo real:** Consulta el listado de señaléticas activas desde Cloud Firestore con búsqueda por ID, nombre o ubicación y filtros por estado de conservación.
  > - **Registro en terreno:** Crea nuevas señaléticas con identificador único correlativo (formato `SIG-0001`) y validación automática.
  > - **Códigos QR únicos:** Genera un QR seguro (sin datos personales) para cada señalética; descárgalo en la galería en formato PNG, compártelo o imprímelo en PDF.
  > - **Escáner QR con cámara:** Identifica activos al instante desde terreno con lectura real, control de permisos y apertura directa de su ficha.
  > - **Inspecciones con fotografía real:** Selecciona el estado de conservación controlado (`Bueno`, `Regular` o `Malo`), registra observaciones técnicas y recomendaciones, captura evidencia fotográfica con la cámara del dispositivo y almacénala de forma segura en Firebase Storage.
  > - **Historial cronológico:** Revisa inspecciones anteriores de cada señalética ordenadas de la más reciente a la más antigua.
  >
  > *Requiere conexión a Internet y cámara funcional para operar y sincronizar los registros en la nube.*

- **Público objetivo:** Técnicos de terreno, supervisores de mantenimiento vial y equipos de inspección de señalética urbana o carretera.
- **Propuesta de valor:** Reemplaza planillas dispersas y fotografías sueltas por un flujo único en el celular que vincula cada señalética mediante QR con su historial de inspecciones y evidencia fotográfica en la nube.
- **Categoría sugerida:** Productividad / Herramientas (o Empresa / Operaciones de campo).
- **Etiquetas / palabras clave:** señalética vial, inspección en terreno, código QR, mantenimiento vial, inventario, evidencia fotográfica, control de activos.

## Política breve de privacidad y permisos

> **Privacidad y uso de datos — Señal Vial**
>
> Señal Vial utiliza únicamente los datos y permisos necesarios para su operación técnica:
> - **Cuenta de usuario (correo electrónico y UID):** gestionada mediante Firebase Authentication para autenticar técnicos y asociar la autoría de cada inspección.
> - **Cámara (`android.permission.CAMERA`):** empleada exclusivamente para escanear códigos QR de señaléticas y capturar fotografías de evidencia durante las inspecciones.
> - **Almacenamiento/galería (`WRITE_EXTERNAL_STORAGE` en Android 10 o inferior):** usado únicamente cuando el usuario solicita descargar una etiqueta QR en PNG en su dispositivo.
> - **Conexión a Internet (`android.permission.INTERNET`):** necesaria para autenticar usuarios y sincronizar señaléticas, inspecciones y fotografías con Cloud Firestore y Firebase Storage.
> - **Código QR sin datos personales:** cada etiqueta QR codifica únicamente el identificador técnico de la señalética (por ejemplo, `SIG-0001`).
>
> La aplicación no vende datos a terceros ni almacena contraseñas fuera de Firebase Authentication.

## Checklist de piezas gráficas (`assets/store_listing/`)

| Pieza | Archivo | Especificación | Estado |
| :--- | :--- | :--- | :--- |
| Icono | `assets/store_listing/icon_512.png` | 512 × 512 px, PNG 32 bits | Generado |
| Feature graphic | `assets/store_listing/feature_graphic_1024x500.png` | 1024 × 500 px, PNG 24 bits (sin transparencia) | Generado |
| Capturas reales | `assets/store_listing/screenshots/` | Mínimo 4 (recomendado 6) capturas verticales reales de Android: login, listado, ficha, QR, escáner, inspección/historial | `[COMPLETAR: agregar tus capturas reales]` |
