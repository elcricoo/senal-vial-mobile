# 08 — Release, Compilación y Firma

## 1. Datos de la versión
- **Aplicación:** Señal Vial (`com.senalvial.senal_vial`)
- **Versión:** `1.0.0+1` (`pubspec.yaml`)
- **Tag Git:** `v1.0.0` `[COMPLETAR: crear y subir tag]`
- **Repositorio GitHub:** `[COMPLETAR: https://github.com/TU_USUARIO/senal-vial-mobile]`
- **GitHub Release:** `[COMPLETAR: https://github.com/TU_USUARIO/senal-vial-mobile/releases/tag/v1.0.0]`
- **Enlace directo APK en Release:** `[COMPLETAR: URL asset app-release.apk]`

## 2. Resumen de cambios (v1.0.0)
Ver [CHANGELOG.md](../CHANGELOG.md) para el detalle completo del MVP incluido en la primera versión estable.

## 3. Configuración de firma release (sin secretos)
`android/app/build.gradle.kts` carga automáticamente `android/key.properties` si existe (archivo ignorado en `.gitignore`).

Ejemplo ficticio de `android/key.properties`:
```properties
storePassword=TU_PASSWORD_KEYSTORE
keyPassword=TU_PASSWORD_KEY
keyAlias=upload
storeFile=C:/ruta/segura/upload-keystore.jks
```

Generación del keystore **fuera** del repositorio:
```powershell
keytool -genkey -v -keystore C:\Users\lcris\keystores\upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

## 4. Comandos de compilación y verificación
```powershell
# Dependencias y calidad
flutter pub get
flutter analyze
flutter test

# APK release (distribuible en GitHub Release)
flutter build apk --release
# Salida: build/app/outputs/flutter-apk/app-release.apk

# Android App Bundle release firmado (entrega en Moodle)
flutter build appbundle --release
# Salida: build/app/outputs/bundle/release/app-release.aab

# Verificación de firma (sin revelar secretos)
keytool -printcert -jarfile build\app\outputs\bundle\release\app-release.aab
jarsigner -verify -verbose -certs build\app\outputs\bundle\release\app-release.aab
```

## 5. Resultados de compilación y verificación
- **APK release (`app-release.apk`):** `[COMPLETAR: fecha, tamaño en MB, resultado instalación en Android real]`
  *(Nota: el APK previo en `build/app/outputs/flutter-apk/app-release.apk` debe recompilarse tras crear `android/key.properties` para quedar firmado con llave release propia.)*
- **AAB release (`app-release.aab`):** `[COMPLETAR: fecha, tamaño en MB, salida keytool -printcert sin secretos]`
- **Video demostrativo:** `Lopez_Cristopher_SenalVial_Demo.mp4` (`[COMPLETAR: duración 4–7 min, 720p+]`)

## 6. Seguridad de publicación
- El keystore (`.jks`), contraseñas, `android/key.properties`, `.env` y `android/app/google-services.json` **NO** se suben al repositorio.
- Verificar antes de hacer `git push` ejecutando `git status` y `git ls-files`.
