# 02 — Historias de Usuario y Criterios de Aceptación

## HU-01 — Inicio y cierre de sesión (RF-28)
- **Como** técnico de terreno,
- **Quiero** iniciar y cerrar sesión con mi correo y contraseña,
- **Para** acceder de forma segura a los activos e inspecciones de la empresa.

**Criterios de aceptación (Given/When/Then):**
- *Dado* que no tengo sesión iniciada, *cuando* intento abrir cualquier ruta privada (`/home`, `/qr-scanner`, `/senaleticas/*`, `/inspecciones/crear`), *entonces* `AuthGate` me muestra `LoginScreen` y bloquea el acceso.
- *Dado* que ingreso credenciales válidas, *cuando* presiono `INGRESAR`, *entonces* Firebase Auth autentica la sesión y accedo al menú principal.
- *Dado* que ingreso una contraseña incorrecta o un correo inválido, *cuando* envío el formulario, *entonces* visualizo un mensaje de error claro y no se inicia sesión.
- *Dado* que tengo sesión activa, *cuando* confirmo "Cerrar sesión", *entonces* `AuthService.signOut()` cierra la sesión y vuelvo a `LoginScreen`.

## HU-02 — Consulta y búsqueda de señaléticas (RF-29)
- **Como** técnico de terreno,
- **Quiero** visualizar el listado de señaléticas activas, buscarlas y filtrarlas por estado,
- **Para** ubicar rápidamente un activo y revisar su ficha.

**Criterios de aceptación:**
- *Dado* que existen documentos activos en `senaleticas`, *cuando* cargo el inicio, *entonces* se muestran en tiempo real ordenados por ID con indicador de carga inicial.
- *Dado* que no existen señaléticas o el filtro no tiene coincidencias, *cuando* observo el listado, *entonces* se muestra un estado vacío comprensible.
- *Dado* que ocurre un error de red, *cuando* falla la consulta, *entonces* veo un mensaje de error con botón de reintento.

## HU-03 — Registro de nueva señalética en terreno (RF-30)
- **Como** técnico de terreno,
- **Quiero** crear una nueva señalética desde la aplicación,
- **Para** incorporar activos nuevos al inventario con su identificador único.

**Criterios de aceptación:**
- *Dado* que abro "Nueva Señalética", *cuando* carga la pantalla, *entonces* el sistema sugiere el siguiente ID correlativo con formato `SIG-XXXX`.
- *Dado* que ingreso un ID con formato inválido o dejo campos obligatorios vacíos, *cuando* intento guardar, *entonces* el formulario muestra validación inline y no escribe en Firestore.
- *Dado* que ingreso un ID que ya existe, *cuando* guardo, *entonces* el servicio rechaza la duplicación con un mensaje descriptivo.
- *Dado* que los datos son válidos y únicos, *cuando* guardo, *entonces* se crea el documento en `senaleticas` con `codigoQR == id` y navega a la vista previa del QR.

## HU-04 — Generación y descarga de código QR (RF-41, RF-42)
- **Como** técnico de terreno,
- **Quiero** generar, descargar, compartir e imprimir la etiqueta QR de una señalética,
- **Para** etiquetar físicamente el activo y facilitar futuras inspecciones.

**Criterios de aceptación:**
- *Dado* una señalética creada, *cuando* abro su vista QR, *entonces* se muestra un QR cuyo contenido es únicamente su identificador (`SIG-XXXX`), sin datos personales.
- *Dado* que presiono "Descargar en galería (PNG)", *cuando* otorgo permiso de almacenamiento/galería, *entonces* se guarda la imagen PNG en la galería del dispositivo.
- *Dado* que presiono "Compartir imagen QR" o "Imprimir / Exportar PDF", *cuando* se ejecuta la acción, *entonces* se abre el diálogo nativo de compartir o impresión PDF.

## HU-05 — Escaneo de QR y apertura de ficha (RF-33, RF-43, RF-44)
- **Como** técnico de terreno,
- **Quiero** escanear el código QR de una señalética con la cámara,
- **Para** abrir directamente su ficha de detalle sin buscarla manualmente.

**Criterios de aceptación:**
- *Dado* que otorgo permiso de cámara, *cuando* apunto a un QR registrado y activo, *entonces* el escáner evita lecturas repetidas, detiene el lector y abre la ficha correcta.
- *Dado* que escaneo un QR no registrado o de una señalética inactiva, *cuando* finaliza la consulta, *entonces* veo un mensaje claro y el escáner se reanuda.
- *Dado* que deniego el permiso de cámara, *cuando* abro el escáner, *entonces* veo un mensaje explicativo con botón para reintentar o abrir Ajustes sin que la app se bloquee.

## HU-06 — Registro de inspección con fotografía real (RF-31, RF-32, RF-34, RF-35, RF-37)
- **Como** técnico de terreno,
- **Quiero** registrar una inspección eligiendo estado de conservación, escribiendo observaciones y tomando una foto real,
- **Para** dejar evidencia verificable del estado del activo en Firebase.

**Criterios de aceptación:**
- *Dado* que abro "Registrar inspección", *cuando* intento guardar sin foto o sin observación, *entonces* la app bloquea el envío e informa qué falta.
- *Dado* que selecciono un estado controlado (`Bueno`, `Regular` o `Malo`), ingreso observación, recomendación opcional y capturo una fotografía con la cámara real, *cuando* presiono "Guardar inspección", *entonces* se sube la foto a Storage, se guarda la inspección en Firestore y se actualiza `estadoActual` en la señalética mediante un `WriteBatch` atómico.
- *Dado* que falla la red al guardar, *cuando* ocurre el error, *entonces* se informa el problema (sin mostrar éxito falso) y se limpia la foto huérfana en Storage si corresponde.

## HU-07 — Consulta del historial de inspecciones (RF-45)
- **Como** técnico de terreno,
- **Quiero** revisar el historial de inspecciones de una señalética,
- **Para** conocer su evolución y reparaciones previas.

**Criterios de aceptación:**
- *Dado* una señalética con inspecciones registradas, *cuando* abro su ficha, *entonces* veo las inspecciones ordenadas de más reciente a más antigua con fecha, técnico, estado, observaciones, recomendación y fotografía de evidencia.
- *Dado* que aún no hay inspecciones, *cuando* reviso la sección, *entonces* se muestra un estado vacío informativo.
