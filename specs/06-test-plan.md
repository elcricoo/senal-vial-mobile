# 06 — Plan y Registro de Pruebas (QA)

## 1. Pruebas unitarias automatizadas (`test/widget_test.dart`)
Casos verificados por código en `test/widget_test.dart`:
1. `Senaletica.fromMap maneja valores nulos de forma segura`
2. `Inspeccion detecta correctamente fotos Base64 legacy y URLs Storage`
3. `EstadoConservacion normaliza etiquetas válidas`
4. `Validador de ID acepta formato SIG-0001 y rechaza inválidos`

- **Resultado real `flutter test` (30-12-2026):** **4 / 4 pruebas aprobadas** (`All tests passed!`, Exit 0).
- **Resultado real `flutter analyze` (30-12-2026):** **0 errores, 0 warnings** (solo avisos `info` por deprecación futura de `package:flutter/material.dart` en Flutter 3.47+; no afecta compilación ni ejecución).

## 2. Matriz de pruebas funcionales mínima (TC-01 a TC-12)

> **Nota:** En el documento de evaluación del docente el ID `TC-04` aparece asignado tanto a *Consultar señaléticas* como a *Generar QR*; ambos se incluyen explícitamente aquí como `TC-04a` y `TC-04b`.

| ID | Escenario | Datos / Pasos de prueba | Resultado esperado | Estado / Evidencia |
| :--- | :--- | :--- | :--- | :--- |
| **TC-01** | Login con credenciales válidas | Correo y contraseña de cuenta existente en Firebase Auth. | Acceso a `HomeScreen` y sesión activa visible en banda superior. | `[COMPLETAR: Aprobado + captura/minuto video]` |
| **TC-02** | Login con contraseña incorrecta | Correo válido + clave errónea. | `InlineErrorBanner`: "Correo o contraseña incorrectos." Sin inicio de sesión. | `[COMPLETAR: Aprobado + captura]` |
| **TC-03** | Abrir pantalla privada sin sesión | Cerrar sesión e intentar navegar a `/home` o ruta protegida. | `AuthGate` redirige/bloquea mostrando `LoginScreen`. | `[COMPLETAR: Aprobado + captura]` |
| **TC-04a** | Consultar señaléticas | Iniciar sesión con documentos existentes en `senaleticas`. | Listado en tiempo real desde Firestore; permite filtrar, buscar y abrir ficha. | `[COMPLETAR: Aprobado + captura/video Firebase]` |
| **TC-04b** | Generar QR | Crear nueva señalética (`SIG-XXXX`) o pulsar ícono QR en tarjeta. | Se genera etiqueta QR única cuyo contenido es solo el ID (sin datos personales). Permite PNG/compartir/PDF. | `[COMPLETAR: Aprobado + captura]` |
| **TC-05** | Escanear QR registrado | Escanear con cámara real el QR de una señalética activa. | Se detiene lectura (sin duplicados) y abre la ficha correcta. | `[COMPLETAR: Aprobado + captura/minuto video]` |
| **TC-06** | Escanear QR desconocido | Escanear un QR con texto que no existe (o señalética inactiva). | Informa error comprensible y el escáner se reanuda. | `[COMPLETAR: Aprobado + captura]` |
| **TC-07** | Denegar permiso de cámara | Denegar permiso al abrir escáner o al capturar foto. | Mensaje explicativo con botón para reintentar o abrir Ajustes; app no se cae. | `[COMPLETAR: Aprobado + captura]` |
| **TC-08** | Capturar fotografía | En formulario de inspección pulsar `CAPTURAR FOTOGRAFÍA`. | Se abre cámara real, captura imagen y se muestra vista previa. | `[COMPLETAR: Aprobado + captura/video]` |
| **TC-09** | Guardar inspección y fotografía | Elegir estado, ingresar observación y recomendación, adjuntar foto y guardar. | Documento creado en `inspecciones` (Firestore), foto subida a `inspecciones/{id}/{inspId}.jpg` (Storage) y `estadoActual` actualizado en `senaleticas`. | `[COMPLETAR: Aprobado + ID doc + ruta Storage]` |
| **TC-10** | Consultar historial | Abrir ficha de la señalética tras guardar inspección. | Muestra inspecciones ordenadas de más reciente a más antigua con evidencia fotográfica. | `[COMPLETAR: Aprobado + captura]` |
| **TC-11** | Fallo de red al guardar | Desactivar Wi-Fi/datos y presionar `GUARDAR INSPECCIÓN`. | Muestra error de red vía `ErrorMapper`; no informa éxito falso. | `[COMPLETAR: Aprobado + captura]` |
| **TC-12** | Instalar APK release | Instalar `app-release.apk` firmado en dispositivo Android real. | App instala, inicia y completa el flujo principal sin errores. | `[COMPLETAR: Aprobado + modelo dispositivo]` |
