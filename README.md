# Total-X

A Flutter app with Sign in with Google, that keep a personal list of
saved contacts — name, age, phone number and an optional avatar — synced to
Cloud Firestore and scoped to the signed-in account.

- **App name:** `totalx_test`
- **Version:** `1.0.0+1`
- **Platforms:** Android

---

## Features

### Onboarding & authentication

- **Get started screen** with a "Welcome / TOTAL-X" brand header, hero
  artwork, a "Continue With Google" button and a terms/privacy notice.
- **Google sign-in** via `firebase_auth` — `signInWithProvider` on Android/iOS,
  `signInWithPopup` on web.
- **Session-driven routing.** `AuthSessionNotifier` is the single source of truth
  and is registered as the router's `refreshListenable`, so signing in or out
  moves the user between routes automatically. No screen navigates explicitly
  after a session change.
- **Sign out** from the home screen's overflow menu. Only the remote session
  ends — locally cached avatars are kept for the next launch.

### Contact list

- **Live list** backed by a Firestore snapshot stream, ordered newest first.
- **Search** by name or phone number, debounced by 200 ms so a fast typist does
  not rebuild the list on every keystroke. Phone matching ignores separators,
  so `919876` matches `91 98765 43210`.
- **Age filter** sheet — _All_, _Below 60_, _Above 60_. Combines with the
  search query.
- **Pagination.** Pages of 50 documents; the next page is requested when the
  scroll position is within 300 px of the end.
- **Loading, empty and error states** — a shimmer placeholder while loading, a
  distinct message for "no contacts yet" vs "no matching contacts", and a
  retry action on failure.

### Add contact

- Floating action button opens a modal bottom sheet with an avatar picker and
  name / age / contact number fields.
- **Inline validation** before saving: name required (max 120 chars), age
  required (1–120), phone required (max 24 chars, digits plus `+ - ( )` and
  spaces).
- **Avatar selection** from the gallery. The picked image is copied into the
  app's documents directory under `user_images/<uid>/`; the stored path is
  written to Firestore.
- **Lost-pick recovery.** If the OS kills the app while the gallery picker is
  open, `ImagePicker.retrieveLostData()` restores the selection on next launch
  and pre-fills the avatar.

### Reliability

- `runZonedGuarded` plus `FlutterError.onError` and
  `PlatformDispatcher.instance.onError` route uncaught errors to the console
  instead of terminating the isolate silently.
- All user-facing messages go through `SnackbarService`, which wraps the
  global `scaffoldMessengerKey` attached to `MaterialApp.router`.

---

## Tech Stack

| Layer            | Choice                                                      |
| ---------------- | ----------------------------------------------------------- |
| UI               | Flutter 3.50.3 (stable) / Dart 3.14.3, Material 3           |
| Navigation       | `go_router` ^18.2.1                                         |
| Backend          | Firebase Auth + Cloud Firestore                             |
| Media            | `image_picker` ^1.2.4                                       |
| Storage          | `path_provider` ^2.1.6 (local avatar cache)                 |
| Fonts            | Montserrat + Inter, bundled as assets (no runtime download) |
| State management | `ChangeNotifier` + `ListenableBuilder`                      |
| Lints            | `flutter_lints` ^6.0.0 with strict analyzer modes           |

Direct dependencies are declared in `pubspec.yaml`: `material_ui`,
`cupertino_icons`, `go_router`, `firebase_core`, `firebase_auth`,
`cloud_firestore`, `image_picker` and `path_provider`. `flutter_lints` is the
only dev dependency besides `flutter_test`.

---

## Architecture

Feature-based **Clean Architecture**. Dependencies point inward:
`presentation → domain ← data`. The `domain` layer never imports from `data`
or `presentation`.

```
lib/
├── main.dart                          Firebase init, error guards, lost-image recovery
├── app.dart                           MaterialApp.router + theme + global snackbar key
├── core/
│   ├── assets/app_assets.dart         central asset path registry
│   ├── routes/app_routes.dart         GoRouter + auth-session redirect
│   ├── services/
│   │   ├── snackbar_service.dart      SnackbarService
│   │   └── pending_image_service.dart holds a recovered image between launches
│   ├── theme/app_theme.dart           colour, size and TextStyle tokens
│   └── widgets/
│       ├── app_snackbar.dart          AppSnackbar + global scaffoldMessengerKey
│       └── floating_bottom_sheet.dart shared sheet presentation
└── features/
    ├── auth/
    │   ├── data/        datasource/ models/ repositories/
    │   ├── domain/      entities/ repositories/ usecases/
    │   └── presentation/ pages/ provider/ states/ widgets/
    └── home/
        ├── data/        datasource/ models/ repositories/
        ├── domain/      entities/ repositories/ usecases/
        └── presentation/ pages/ provider/ states/ widgets/
```

---

## Getting Started

### Prerequisites

- Flutter **3.50.3** (stable) with Dart **3.14.3**
- Android Studio / Xcode for device builds
- A Firebase project with Google sign-in enabled
- [FlutterFire CLI](https://firebase.flutter.dev/docs/cli) (`dart pub global activate flutterfire_cli`)

### Steps

```bash
# 1. Install dependencies
flutter pub get

# 2. Confirm the project is clean
dart analyze

# 3. Run on a device or emulator
flutter run
```

The Firebase configuration files are **git-ignored** and therefore not part of
the repository. `android/app/google-services.json` and `lib/firebase_options.dart`
must be generated locally for your own Firebase project — see
[Firebase Setup](#firebase-setup) below.

To point the app at a different Firebase project, re-run FlutterFire:

```bash
flutterfire configure
```

That rewrites `lib/firebase_options.dart` and the platform config files.

### Ignored files

These paths are listed in `.gitignore` and are never committed:

| Path                               | Purpose                            |
| ---------------------------------- | ---------------------------------- |
| `android/app/google-services.json` | Android Firebase SDK config        |
| `lib/firebase_options.dart`        | Generated FlutterFire options      |
| `firebase.json`                    | Firebase CLI project configuration |

`firestore.rules` **is** committed and is the source of truth for database
access control.

---

## Firebase Setup

To set up Firebase from scratch:

1. Create a project in the [Firebase console](https://console.firebase.google.com/).
2. Enable **Google** under Authentication → Sign-in method.
3. Create a **Cloud Firestore** database.
4. Add an **Android app** with the package name `com.dhrisyapn.totalx.test`,
   and download `google-services.json` to `android/app/`.
5. Add an **iOS app** with the bundle id `com.dhrisyapn.totalx.test`, and
   download `GoogleService-Info.plist` to `ios/Runner/`.
6. Run `flutterfire configure` to regenerate `lib/firebase_options.dart`.
7. Deploy the rules: `firebase deploy --only firestore:rules`.

Because `firebase.json` is git-ignored, point the CLI at your project
explicitly when deploying rules:

```bash
firebase deploy --only firestore:rules --project <your-project-id>
```

---

## Testing

```bash
flutter test
```

| File                         | Covers                                                                                                                     |
| ---------------------------- | -------------------------------------------------------------------------------------------------------------------------- |
| `test/widget_test.dart`      | App shell and router smoke tests                                                                                           |
| `test/home_users_test.dart`  | Search and age filtering, state copy semantics, model parsing, per-user data isolation, unauthenticated access, pagination |
| `test/google_auth_test.dart` | Sign-in, sign-out and session-driven redirects                                                                             |

The tests use hand-written fakes for Firestore and Firebase Auth, so the suite
runs without a live Firebase project.

---
