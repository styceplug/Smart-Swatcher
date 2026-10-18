# Smart Swatcher Flutter client

Mobile client for Smart Swatcher stylist and company workflows.

## Prerequisites

- Flutter matching the Dart constraint in `pubspec.yaml`
- Android Studio/Xcode for the target platform
- A running Smart Swatcher API

## Environment configuration

Endpoints are compile-time settings. Copy `dart-defines.example.json` to
`dart-defines.json` (the local file is ignored), then set the API, upload,
media, and WebSocket origins for the environment.

```sh
flutter run --dart-define-from-file=dart-defines.json
```

Production builds must use `APP_ENV=production`, HTTPS for all HTTP endpoints,
and WSS for WebSockets. A production example is:

```sh
flutter build appbundle --release \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL=https://api.example.com \
  --dart-define=UPLOAD_BASE_URL=https://uploads.example.com \
  --dart-define=MEDIA_BASE_URL=https://media.example.com \
  --dart-define=WS_BASE_URL=wss://api.example.com
```

## Android signing

Local debug builds do not require release credentials. For a signed release,
create `android/key.properties` locally with `storeFile`, `storePassword`,
`keyAlias`, and `keyPassword`. Keystores and the properties file are ignored.
CI should inject both at build time from encrypted secrets.

## Verification

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug --dart-define-from-file=dart-defines.example.json
```

The repository currently contains pre-existing analyzer warnings. CI rejects
compile errors and test failures while those warnings are reduced separately.

## Release checklist

1. Use approved staging endpoints and run the formulation wizard with camera
   and gallery images.
2. Confirm uploaded photos are normalized or visibly rejected; no original
   image is silently uploaded after normalization failure.
3. Confirm desired tone selections clear when the tone family changes and are
   revalidated when the level changes.
4. Verify API, upload, media, and WebSocket traffic reaches the intended hosts.
5. Run analyze, tests, and clean Android/iOS builds.
6. Inject production endpoints and signing credentials from deployment secrets.
