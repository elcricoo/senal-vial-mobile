# Reglas de Seguridad de Referencia — Firebase

> **Importante:** Este archivo es una **referencia** para comparar y configurar las reglas directamente en **Firebase Console**. Verifica que las reglas publicadas actualmente en tu proyecto `senal-vial-mobile` no estén abiertas (`allow read, write: if true;`) y toma captura para el Hito 2.

## 1. Cloud Firestore Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function isSignedIn() {
      return request.auth != null;
    }

    function validEstado(estado) {
      return estado in ['Bueno', 'Regular', 'Malo'];
    }

    // Colección de señaléticas
    match /senaleticas/{senaleticaId} {
      allow read: if isSignedIn();
      allow create: if isSignedIn()
        && request.resource.data.id is string
        && request.resource.data.codigoQR is string
        && validEstado(request.resource.data.estadoActual);
      allow update: if isSignedIn()
        && validEstado(request.resource.data.estadoActual);
      allow delete: if false; // Evita borrado accidental desde clientes móviles
    }

    // Colección de inspecciones
    match /inspecciones/{inspeccionId} {
      allow read: if isSignedIn();
      allow create: if isSignedIn()
        && request.resource.data.tecnicoUid == request.auth.uid
        && request.resource.data.senaleticaId is string
        && request.resource.data.observacion is string
        && validEstado(request.resource.data.estadoConservacion);
      allow update, delete: if false; // Registros de inspección inmutables
    }

    // Denegar todo lo demás por defecto
    match /{document=**} {
      allow read, write: if false;
    }
  }
}
```

## 2. Firebase Storage Rules

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /inspecciones/{senaleticaId}/{fileName} {
      allow read: if request.auth != null;
      allow create, update: if request.auth != null
        && request.resource.size < 5 * 1024 * 1024
        && request.resource.contentType.matches('image/.*');
      allow delete: if request.auth != null;
    }

    match /{allPaths=**} {
      allow read, write: if false;
    }
  }
}
```

> **Nota sobre `delete` en Storage:** Se permite `request.auth != null` únicamente para que la app pueda limpiar automáticamente una fotografía huérfana si falla el `WriteBatch` en Firestore (`StorageService.deleteByPath`).
