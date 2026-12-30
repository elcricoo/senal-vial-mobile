# 08 — Release, Compilación y Firma

## 1. Datos de la versión
- **Aplicación:** Señal Vial (`com.senalvial.senal_vial`)
- **Versión:** `1.0.0+1` (`pubspec.yaml`)
- **Tag Git:** `v1.0.0` `[COMPLETAR: crear y subir tag]`
- **Repositorio GitHub:** https://github.com/elcricoo/senal-vial-mobile
- **GitHub Release:** https://github.com/elcricoo/senal-vial-mobile/releases/tag/v1.0.0 *(publicar tras compilar APK)*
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
- **APK release (`app-release.apk`):** Compilado el **30-12-2026 11:35**, Exit 0, **71,6 MB** (`75.026.105 bytes`). Firmado con keystore propio (`upload-keystore.jks`, alias `upload`). Comando usado: `flutter build apk --release --android-skip-build-dependency-validation` (NDK `30.0.16248370`).
- **AAB release (`app-release.aab`):** Compilado el **30-12-2026 11:36**, Exit 0, **65,6 MB** (`68.773.792 bytes`). Comando usado: `flutter build appbundle --release --android-skip-build-dependency-validation`.
- **Verificación de firma (`keytool -printcert -jarfile`, sin secretos):**
  - `Owner / Issuer`: `CN=Cristopher Lopez, L=Antofagasta`
  - `Algoritmo`: `SHA256withRSA` (2048-bit RSA)
  - `Válido hasta`: `17-05-2054`
  - `SHA1`: `EA:A0:0E:C6:D6:D5:56:49:54:9E:C0:53:B2:87:F0:8C:AA:74:D9:51`
  - `SHA256`: `DB:14:11:5B:B0:9A:7D:83:EB:B6:DE:2E:9B:3C:74:CA:D1:F8:B2:2A:DE:D6:0E:F3:F6:84:9C:F4:92:44:09:94`
- **Video demostrativo:** `Lopez_Cristopher_SenalVial_Demo.mp4` (`[COMPLETAR: duración 4–7 min, 720p+]`)

## 6. Seguridad de publicación
- El keystore (`.jks`), contraseñas, `android/key.properties`, `.env` y `android/app/google-services.json` **NO** se suben al repositorio.
- Verificar antes de hacer `git push` ejecutando `git status` y `git ls-files`.
