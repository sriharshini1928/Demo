# Servixa — Neighbourhood Service Request App

**Package ID:** `com.servixa.servixa`  
**Platforms:** Android & Web  
**Architecture:** Material 3 (Light & Dark), Offline-First Repository Pattern

## Demo Credentials
- **Email:** `demo@servixa.app`
- **Password:** `Servixa1`

*(Passcode is salted & hashed with pure-Dart SHA-256 on first seed.)*

## Local Setup & Commands

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
flutter run
```

## Release Builds

```powershell
cd Source-Code
flutter build apk --release
flutter build appbundle --release
```

> **Windows Application Control note:** If `font-subset.exe` is blocked during bundling, pass `--no-tree-shake-icons` to `flutter build`.

## Persistence Modes
1. **Local Offline-First (Active Default)**
   - Serialized async transaction queue in `lib/services/local_storage_service.dart`.
   - **Android:** `MethodChannel('com.servixa/storage')` backed by `SharedPreferences` in `MainActivity.kt`.
   - **Web:** conditional import using browser `window.localStorage` via `dart:js_interop`.
2. **Firebase Cloud (Ready Blueprint)**
   - Security rules: `backend/firestore.rules`, `backend/storage.rules`
   - Composite indexes: `backend/firestore.indexes.json`
   - Adapter skeleton: `lib/repositories/firebase_repositories.dart`
   - Key safeguards:
     - No open public writes; all routes require authenticated callers.
     - Owners only can edit active requests or transition statuses (`open -> inProgress -> resolved/cancelled`).
     - Terminal states (`resolved` / `cancelled`) are locked against further edits or transitions.
     - `statusHistory` and `comments` subcollections are append-only (`update, delete: if false`).
     - Reports are write-once; users can only read/mark-read their own notifications.

To switch to Firebase:
```powershell
flutter pub add firebase_core firebase_auth cloud_firestore firebase_storage
flutterfire configure
firebase deploy --only firestore:rules,firestore:indexes,storage
```
Then swap `LocalAuthRepository` / `LocalServiceRequestRepository` in `lib/app.dart` for `FirebaseAuthRepository` / `FirebaseServiceRequestRepository`.
