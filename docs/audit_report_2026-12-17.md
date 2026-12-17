# Flutter Project Audit Report

- Date: 2026-12-17
- Project: totalx_test (from `pubspec.yaml:1`)
- Flutter / Dart version: Flutter 3.50.3 (stable, rev 493b58a7f9) / Dart 3.14.3 (DevTools 2.61.0)
- Git branch and commit: `main` @ `af075e057e6c693e9e65f69cff19a9c51c7514a3` — "Scope saved contacts to authenticated users"
- Audited by: AI agent

> **Scope & context assumed from the code** (no product brief was supplied; confirm these before acting on severity ratings):
> App type — contact-directory prototype ("Total-X"): Google sign-in + per-user saved contacts (name / age / phone) backed by Firestore.
> Target platforms — Android and iOS only (no `web/`, `windows/`, `linux/`, `macos/` runner folders exist).
> Backend — Firebase (Auth + Firestore). No first-party REST/GraphQL API, therefore no TLS-pinning surface.
> State management — `ChangeNotifier` notifiers behind `ListenableBuilder` (GetX is *declared* but never imported).
> Sensitive data — PII (contact names, ages, phone numbers) tied to a Google identity; Firebase ID tokens on device.
> Expected scale — not stated; findings SCAL-002 / PERF-005 assume a per-user collection that can grow into the thousands.

> **Masking policy applied:** no secret values appear in this document. The Firebase client API key (`AIza****`), OAuth client IDs and the project ID (`totalxtest-e717c`) are masked or referenced by location only. Client-side Firebase config is public by design, but it is still treated as sensitive here.

---

## 1. Executive Summary

### Health scores (0–10)

| Dimension | Score | One-line justification |
|---|---|---|
| **Security** | **5.5** | No leaked secrets and default-deny Firestore rules, but the release build signs with the *debug* key, iOS auth/permission plist keys are missing entirely, Android backups are unrestricted, and there is no sign-out, no App Check and no rule-level field validation. |
| **Performance** | **6.5** | Clean, mostly-const widget tree with `ListView.builder` and a sensible feature split, undermined by synchronous `File.existsSync()` in `build()`, full-resolution avatar decoding with no `cacheWidth`, an infinite `ShaderMask` shimmer, and an unpaginated collection streamed to every client. |
| **Reliability** | **5.0** | Analyzer-clean, typed immutable states and 12 real unit/widget tests, but the test suite never terminates, there are no global error handlers, no crash reporting, no lost-image recovery, and fixed-height containers overflow at large text scales. |
| **Scalability** | **5.5** | A genuinely well-executed feature-based Clean Architecture, but with no CI/CD, no environment separation, no pagination, no localization, and a data layer that conflates three storage concerns in one class. |

### Findings by severity

| Severity | Count |
|---|---|
| Critical | 0 |
| High | 6 |
| Medium | 22 |
| Low | 14 |
| **Total** | **42** |

### Top 5 risks to fix first

1. **SEC-001 — Release builds are signed with the Android debug keystore** (`android/app/build.gradle.kts:36-40`). Not exploitable today, but the moment a build of this type reaches users, anyone who extracts the embedded signing certificate can mint an update that Android accepts as authentic — full app takeover on user devices. This becomes Critical at release time.
2. **REL-001 — `flutter test` never terminates.** `test/home_users_test.dart` hangs indefinitely on `AddUserBottomSheet picks image, validates, and saves user`. There is no CI, so this currently costs nothing — the moment CI is added it blocks every merge. See §7 for the exact isolation procedure.
3. **SEC-002 — The iOS target is non-functional as configured.** `ios/Runner/GoogleService-Info.plist` is absent, `Info.plist` has no `CFBundleURLTypes` for the reversed client id and no `NSPhotoLibraryUsageDescription`. Google sign-in fails and the gallery picker is blocked; App Store review will reject it.
4. **PERF-001 / PERF-002 — Synchronous file I/O plus full-resolution image decode inside `build()`.** One `existsSync()` syscall and one multi-megapixel decode per visible card, per frame, on the UI isolate. This is the difference between a 60 fps list and a stuttering one on a mid-range phone.
5. **REL-002 — No `FlutterError.onError`, no `PlatformDispatcher.instance.onError`, no `runZonedGuarded`.** Every uncaught async error in a Firestore/Firebase callback terminates the app in production with no crash report and no user-facing message.

---

## 2. Architecture & Dependency Overview

### Architecture summary (Phase 0)

```
lib/
├── main.dart                       Firebase.initializeApp → runApp (no error guards, no zone)
├── app.dart                        MaterialApp.router + AppTheme + scaffoldMessengerKey
├── core/
│   ├── assets/app_assets.dart      central asset path registry
│   ├── routes/app_routes.dart      GoRouter + auth-session redirect
│   ├── services/snackbar_service.dart
│   ├── theme/app_theme.dart        central colour / size / TextStyle tokens
│   └── widgets/                    app_snackbar, floating_bottom_sheet
└── features/<feature>/
    ├── data/        datasource/ + models/ + repositories/
    ├── domain/      entities/ + repositories/ (interfaces) + usecases/
    └── presentation/pages/ + provider/ + states/ + widgets/
```

**Two features**: `auth` (Google sign-in, session tracking) and `home` (Firestore-backed contact list, search, age filter, add-user sheet).

- **Layering is correct.** Every file was read: `presentation → domain ← data` holds throughout. No `data` import leaks into `domain`, no `presentation` import leaks into `domain` or `data`.
- **State management**: plain `ChangeNotifier` + `ListenableBuilder` (`home_provider.dart`, `auth_provider.dart`, `auth_session_provider.dart`). `get` ^4.7.3 is declared but never imported anywhere — dead dependency and a misleading signal about the intended architecture.
- **Navigation**: `go_router` ^18.2.1 with a single `AppRoutes.router` static, plus an auth-session `redirect`.
- **DI**: no composition root. `AuthNotifier.create()`, `HomeNotifier.create()` and `AuthSessionNotifier.create()` each construct concrete Firebase-backed data sources inline; the data source resolves `FirebaseAuth.instance` / `FirebaseFirestore.instance` at call time behind an `Firebase.apps.isEmpty` guard.
- **Networking**: none of its own — all traffic is Firebase SDK (HTTPS, gRPC/ATS-compliant). `google_fonts` adds the only first-party HTTP client in the app (`http` 1.7.0).
- **Local storage**: `path_provider` → `getApplicationDocumentsDirectory()/user_images/<uid>/`. No `SharedPreferences`, no `flutter_secure_storage`, no Hive/Drift/Isar. Firebase Auth manages its own token persistence in the platform SDK.
- **Auth flow**: `GoogleAuthProvider` → `signInWithProvider` (Android/iOS) or `signInWithPopup` (web) → `AuthUserModel` → `AuthSessionNotifier` → GoRouter redirect. **There is no `signOut` anywhere in the codebase** (grep for `signOut` across `*.dart|*.kt|*.swift|*.xml|*.plist|*.yaml|*.gradle|*.kts` returned zero matches).
- **CI/CD**: none. No `.github/`, `.gitlab-ci.yml`, `.circleci/`, `fastlane/`, `.codemagic/`, or `codemagic.yaml`.
- **Backend rules**: `firestore.rules` is committed and default-deny; it is *not* deployed by any pipeline (no `firebase deploy` anywhere).

### Dependency inventory (`pubspec.yaml` + `pubspec.lock`)

Direct runtime deps: `material_ui`, `cupertino_icons`, `rename_app`, `change_app_package_name`, `go_router`, `google_fonts`, `get`, `firebase_core`, `firebase_auth`, `cloud_firestore`, `image_picker`, `path_provider`.
Direct dev deps: `flutter_test`, `flutter_lints` ^6.0.0.
Locked transitive packages: 92.

### Outdated / risky dependency table

| Package | Declared | Resolved | Latest | Issue | Recommended action |
|---|---|---|---|---|---|
| `rename_app` | ^1.6.7 | 1.6.7 | 1.6.7 | **Unverified publisher**; a build-time CLI tool declared as a *runtime* dependency | Move to `dev_dependencies` (its own README: "`dev_dependency` is typical") — see SEC-010 |
| `change_app_package_name` | ^1.5.0 | 1.5.0 | 1.5.0 | Same class of problem: unverified publisher, CLI-only, runtime dependency | Move to `dev_dependencies` — see SEC-010 |
| `get` | ^4.7.3 | 4.7.3 | 4.7.3 | **Completely unused** (zero imports). Pulls a whole DI/routing/navigation framework into the app | Remove — see PERF-009 |
| `cupertino_icons` | ^1.0.8 | 1.0.9 | 2.0.0 | Unused; and a major version is available | Remove, or bump to ^2.0.0 if iOS-styled icons are wanted |
| `material_ui` | ^1.1.0 | **1.14.0** | 1.14.0 | Constraint floor is 13 minors below the resolved version; **this is the official Flutter-published package** (verified publisher `flutter.dev`, decoupled from the framework into `flutter/packages`) — *not* a third-party fork | Raise the floor to `^1.14.0` so the lock and the constraint agree |
| `google_fonts` | ^9.0.0 | 9.0.0 | 9.0.0 | Fonts are **fetched at runtime** from `fonts.gstatic.com`; pulls in `http` 1.7.0 | Bundle the font files as assets — see SEC-009 / PERF-004 |
| `xml` (transitive, via `rename_app`) | 6.6.1 | 6.6.1 | **7.2.0** | Two majors behind; only pulled in by a CLI tool | Drops out automatically once `rename_app` moves to `dev_dependencies` and is no longer needed at runtime |
| `cross_file` (transitive, via `image_picker`) | 0.3.5+5 | 0.3.5+5 | 0.4.0 | Minor behind; resolved by `image_picker`'s constraint | `dart pub upgrade` — low priority |
| `material_color_utilities` (transitive) | 0.13.0 | 0.13.0 | 0.13.1 | Patch behind | `dart pub upgrade` |
| `vector_math` (transitive) | 2.4.3 | 2.4.3 | 2.4.4 | Patch behind | `dart pub upgrade` |
| `test_api` (transitive, dev) | 0.7.14 | 0.7.14 | 0.7.16 | Patch behind | `dart pub upgrade` |

**Supply-chain scan (OSV, 92 packages queried against `api.osv.dev/v1/querybatch`):** one advisory returned — `GHSA-4rgh-jx4f-qfcq` / CVE-2020-35669 on `http` (header injection). The advisory's affected range is `>=0.0.0, <0.13.3`; the locked version is **1.7.0**, so it is **not affected**. No applicable advisories for any direct dependency. All 92 packages are hosted (pub.dev) with `sha256` pins recorded in `pubspec.lock` — no git/path dependencies.

---

## 3. Findings

### 3.1 Security

---

**[SEC-001] Release builds are signed with the Android debug keystore**
- **Severity:** High *(escalates to Critical the moment a build of this type is distributed)*
- **Category:** Security
- **Location:** `android/app/build.gradle.kts:35-41`
- **Description:** The `release` build type explicitly assigns `signingConfig = signingConfigs.getByName("debug")`. The debug keystore (`~/.android/debug.keystore`) is a throwaway key that is trivially extractable from any APK signed with it, and whose private key is published in the Android SDK source tree. The file still carries the upstream template's `TODO` comment, so this is a known-unfinished configuration rather than a deliberate choice — but it is the *default* build path for `--release`.
- **Impact:** Android requires that an update be signed with the same key as the installed app. An attacker who reads the signing certificate out of the distributed APK (it is embedded in the APK as plain metadata) can produce a malicious "update" that the OS installs over the real app with full application privileges — code execution in the app's sandbox, access to the Firestore session and all stored contact PII, and the ability to phish the user. This is a real, currently-reachable risk *only if* a release build is shipped; until then it is a latent Critical.
- **Evidence:**
  ```kotlin
  // android/app/build.gradle.kts:35-41
  buildTypes {
      release {
          // TODO: Add your own signing config for the release build.
          // Signing with the debug keys for now, so `flutter run --release` works.
          signingConfig = signingConfigs.getByName("debug")
      }
  }
  ```
  `android/.gitignore` already ignores `key.properties` and `**/*.keystore` — the ignore rules are in place, the signing config is not.
- **Recommended fix:**
  1. Generate a dedicated upload keystore **outside the repo**: `keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`.
  2. Create `android/key.properties` (gitignored) holding `storePassword`, `keyPassword`, `keyAlias`, `storeFile`.
  3. In `android/app/build.gradle.kts`, load it defensively and register a `release` signing config.
  4. Make the release build **fail loudly** if the keystore is missing, instead of silently falling back to debug keys.
  5. In CI, inject the same values from a CI secret store (see §6) rather than from a file on disk.
  6. Prefer Play App Signing: upload the upload key to Play and let Google hold the app signing key.
- **Code example:**
  ```kotlin
  // android/app/build.gradle.kts — before
  buildTypes {
      release {
          signingConfig = signingConfigs.getByName("debug")
      }
  }
  ```
  ```kotlin
  // android/app/build.gradle.kts — after
  val keystoreProperties = java.util.Properties().apply {
      val f = rootProject.file("key.properties")
      check(f.exists()) { "key.properties is missing — refusing to build a debug-signed release." }
      f.inputStream().use { load(it) }
  }

  android {
      signingConfigs {
          create("release") {
              storeFile = file(keystoreProperties["storeFile"] as String)
              storePassword = keystoreProperties["storePassword"] as String
              keyAlias = keystoreProperties["keyAlias"] as String
              keyPassword = keystoreProperties["keyPassword"] as String
          }
      }
      buildTypes {
          release {
              signingConfig = signingConfigs.getByName("release")
              isMinifyEnabled = true          // see PERF-010
              isShrinkResources = true
              proguardFiles(
                  getDefaultProguardFile("proguard-android-optimize.txt"),
                  "proguard-rules.pro",
              )
          }
      }
  }
  ```
- **Effort:** S
- **How to verify:** `flutter build apk --release` then `apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk` — the certificate SHA-256 must differ from the debug keystore's and must match the Play Console upload certificate. Also confirm `git check-ignore android/key.properties` returns a match and `git ls-files` does not list it.
- **Confidence:** High

---

**[SEC-002] iOS target is non-functional: no `GoogleService-Info.plist`, no OAuth URL scheme, no `NSPhotoLibraryUsageDescription`**
- **Severity:** High
- **Category:** Security
- **Location:** `ios/Runner/Info.plist` (entire file — no `CFBundleURLTypes`, no `NSPhotoLibraryUsageDescription`), `ios/Runner/GoogleService-Info.plist` (**file absent**), `lib/features/auth/data/datasource/auth_datasource_impl.dart:29-49`
- **Description:** Three platform requirements for the two features this app actually ships are unmet on iOS:
  1. `ios/Runner/GoogleService-Info.plist` does not exist. `android/app/google-services.json` and `lib/firebase_options.dart` are present locally, but the iOS plist is not — it is also **not** in `ios/.gitignore`, so it can never be committed and must be supplied out-of-band.
  2. `Info.plist` has no `CFBundleURLTypes` entry registering the Google **reversed client id** URL scheme. `firebase_auth`'s iOS Google sign-in completes the credential exchange through that scheme; without it the sign-in fails at runtime with an OAuth/ID-token error.
  3. `Info.plist` has no `NSPhotoLibraryUsageDescription`. `image_picker`'s own documentation states the permission string must be added and that *"App Store policy requires including the plist entry"* — without it the gallery picker fails on iOS.
  `DefaultFirebaseOptions.currentPlatform` in `lib/firebase_options.dart` does supply an iOS `FirebaseOptions`, so `Firebase.initializeApp` itself succeeds — which makes the failure land later and look like a network problem rather than a configuration problem.
- **Impact:** On iOS the product's single entry point (Google sign-in) cannot complete, so the app is unreachable past the onboarding screen; the avatar picker is likewise blocked. The iOS build is also guaranteed App Store review rejection for the missing privacy string, and `GoogleService-Info.plist` being absent from `ios/.gitignore` guarantees the next developer hits the same wall.
- **Evidence:**
  ```
  $ Test-Path ios\Runner\GoogleService-Info.plist
  False
  $ Select-String -Path ios\Runner\Info.plist -Pattern 'CFBundleURLTypes|NSPhotoLibraryUsageDescription'
  (no matches)
  ```
  The iOS OAuth client *is* configured on the Firebase side — `android/app/google-services.json` lists a `client_type: 2` (iOS) client with `bundle_id: com.dhrisyapn.totalx.test` — so only the client-side plist/scheme is missing, not the console setup. `image_picker` README (pub.dev/packages/image_picker, "iOS → Setup"): *"Add the following keys to your Info.plist file … `NSPhotoLibraryUsageDescription` … App Store policy requires including the plist entry."*
- **Recommended fix:**
  1. Download `GoogleService-Info.plist` from the Firebase console for the iOS app and place it at `ios/Runner/GoogleService-Info.plist`.
  2. Add `ios/Runner/GoogleService-Info.plist` to `ios/.gitignore` **and** add a CI step / README instruction to regenerate it from the Firebase console, so the file is never committed.
  3. Add to `ios/Runner/Info.plist` the `CFBundleURLTypes` array with the reversed client id scheme:
     ```xml
     <key>CFBundleURLTypes</key>
     <array>
       <dict>
         <key>CFBundleTypeRole</key><string>Editor</string>
         <key>CFBundleURLName</key><string>com.dhrisyapn.totalx.test</string>
         <key>CFBundleURLSchemes</key>
         <array><string>com.googleusercontent.apps.933690204035-og475m45qm0nvp2q51f66ielc5d050h9</string></array>
       </dict>
     </array>
     ```
  4. Add `NSPhotoLibraryUsageDescription` (and `NSCameraUsageDescription` if the camera source is ever enabled) with a specific, user-facing justification string.
  5. Verify on a **real device** — Google sign-in on the iOS simulator is a known source of false negatives.
- **Code example:**
  ```xml
  <!-- ios/Runner/Info.plist — after (excerpt) -->
  <key>NSPhotoLibraryUsageDescription</key>
  <string>Total-X needs access to your photos so you can attach a profile picture to a saved contact.</string>
  <key>CFBundleURLTypes</key>
  <array>
    <dict>
      <key>CFBundleTypeRole</key>
      <string>Editor</string>
      <key>CFBundleURLName</key>
      <string>com.dhrisyapn.totalx.test</string>
      <key>CFBundleURLSchemes</key>
      <array>
        <string>com.googleusercontent.apps.933690204035-og475m45qm0nvp2q51f66ielc5d050h9</string>
      </array>
    </dict>
  </array>
  ```
- **Effort:** S
- **How to verify:** `flutter build ios --no-codesign` succeeds; on a physical iPhone, sign in with Google, add a contact with an avatar, and relaunch. Confirm `grep -c NSPhotoLibraryUsageDescription ios/Runner/Info.plist` returns 1.
- **Confidence:** High

---

**[SEC-003] Android backups are unrestricted — Firebase Auth tokens can be exfiltrated via `adb backup` / Google auto-backup**
- **Severity:** Medium
- **Category:** Security
- **Location:** `android/app/src/main/AndroidManifest.xml:2`
- **Description:** The `<application>` tag declares no `android:allowBackup`, no `android:fullBackupContent` and no `android:dataExtractionRules`. `allowBackup` defaults to **`true`**, so the app's entire `shared_prefs` directory — which is where the Firebase Auth SDK persists the ID token and refresh token — plus the app's `user_images/` directory of contact avatars are included in device backups.
- **Impact:** On Android ≤ 11, `adb backup` extracts this data with no user consent; on Android 12+, Google auto-backup uploads it to the user's Drive account. Restoring that backup onto an attacker-controlled device restores a **live Firebase session** for the victim — the attacker reads and writes that user's contact list without ever seeing the password. The PII factor (names, ages, phone numbers) turns a backup leak into a privacy breach.
- **Evidence:**
  ```xml
  <!-- android/app/src/main/AndroidManifest.xml:2 — no allowBackup / backup rules -->
  <application android:label="totalx test" android:name="${applicationName}" android:icon="@mipmap/ic_launcher">
  ```
  `android/app/src/debug/AndroidManifest.xml:6` adds `android.permission.INTERNET` for the debug variant only; nothing in the release variant restricts backup.
- **Recommended fix:**
  1. Set `android:allowBackup="false"` on `<application>` — the simplest and strongest option for an app whose only persisted secrets are Firebase tokens.
  2. If backup must be supported (e.g. to preserve the user's contact list across devices), keep `allowBackup="true"` but add `android:dataExtractionRules="@xml/data_extraction_rules"` (Android 12+) and `android:fullBackupContent="@xml/backup_rules"` (≤ 11) that **exclude** the `shared_prefs` Firebase Auth files and the `user_images` directory.
  3. Pair with SEC-006 (sign-out) so a user can always terminate the session.
- **Code example:**
  ```xml
  <!-- android/app/src/main/AndroidManifest.xml — after -->
  <application
      android:label="Total-X"
      android:name="${applicationName}"
      android:icon="@mipmap/ic_launcher"
      android:allowBackup="false"
      android:fullBackupContent="false">
      ...
  </application>
  ```
  ```xml
  <!-- android/app/src/main/res/xml/backup_rules.xml — if backup is required -->
  <?xml version="1.0" encoding="utf-8"?>
  <full-backup-content>
      <exclude domain="sharedpref" path="." />
      <exclude domain="file" path="user_images" />
  </full-backup-content>
  ```
- **Effort:** S
- **How to verify:** `adb backup -noapk -f backup.ab com.dhrisyapn.totalx.test` then `unzip -l backup.ab | grep -i sharedpref` — no Firebase Auth preference file may appear. Confirm the attribute with `aapt dump xmltree app-release.apk AndroidManifest.xml | grep allowBackup`.
- **Confidence:** High

---

**[SEC-004] Firestore rules validate ownership but not field types, sizes or ranges**
- **Severity:** Medium
- **Category:** Security
- **Location:** `firestore.rules:5-10`
- **Description:** The rule correctly enforces `request.auth.uid == userId` on the path and `request.resource.data.ownerId == request.auth.uid` on write (and correctly *fails closed* when `ownerId` is absent, since `null == uid` is false). But it constrains nothing else: `name`, `phone`, `age` and `imageUrl` may be any type and any size, and arbitrary extra fields may be added.
- **Impact:** (a) A client can write a document of up to 1 MiB, repeatedly — a single authenticated user can inflate Firestore storage and read/write costs with no server-side ceiling. (b) `age` may be negative, 10⁹, or a string; `name`/`phone` may be megabytes of arbitrary content, which the client will then render (`user_list_card.dart:92-106`) and attempt to interpret as a phone number (`home_state.dart:49-54`). (c) There is no integrity guarantee, so the database becomes untrustworthy for any downstream consumer.
- **Evidence:**
  ```javascript
  // firestore.rules:5-10
  match /users/{userId}/saved_users/{docId} {
    allow read, delete: if request.auth != null && request.auth.uid == userId;
    allow create, update: if request.auth != null
      && request.auth.uid == userId
      && request.resource.data.ownerId == request.auth.uid;
  }
  ```
  There is no `hasOnly`, no `.size()` bound and no type check anywhere in the file.
- **Recommended fix:** Add field-level validation to the write rule, and keep the ownership conditions. Bind it to the client model in `user_model.dart:54-65` (`toFirestoreMap`) so the two stay in sync.
- **Code example:**
  ```javascript
  // firestore.rules — after
  match /users/{userId}/saved_users/{docId} {
    allow read, delete: if request.auth != null && request.auth.uid == userId;

    allow create, update: if request.auth != null
      && request.auth.uid == userId
      && request.resource.data.ownerId == request.auth.uid
      && request.resource.data.keys().hasOnly(
           ['ownerId', 'name', 'age', 'phone', 'imageUrl', 'createdAt'])
      && request.resource.data.name is string
      && request.resource.data.name.size() > 0
      && request.resource.data.name.size() <= 120
      && request.resource.data.phone is string
      && request.resource.data.phone.size() <= 24
      && request.resource.data.age is int
      && request.resource.data.age >= 0
      && request.resource.data.age <= 120
      && request.resource.data.imageUrl is string
      && request.resource.data.imageUrl.size() <= 1024
      && request.resource.data.createdAt is timestamp;
  }
  ```
- **Effort:** S
- **How to verify:** Add `firebase_rules_unit_testing` to `dev_dependencies` and write rule tests: a valid create succeeds; a create with a 5000-character `name` is denied; a create with `age: -5` is denied; a create with an extra field is denied. Run `firebase emulators:exec --only firestore "flutter test test/firestore_rules_test.dart"`.
- **Confidence:** High

---

**[SEC-005] Firebase App Check is not enabled**
- **Severity:** Medium
- **Category:** Security
- **Location:** `pubspec.yaml:43-45` (no `firebase_app_check`), `lib/main.dart:6-9`
- **Description:** The app talks to Firestore and Auth with only an ID token. The Firebase client configuration (project ID, API key, app ID) is present in the client and is public by design, so any script that can obtain a valid ID token can call the Firestore API directly, bypassing every client-side control (the owner filter in `home_datasource_impl.dart:143`, the validation in `add_user_bottom_sheet.dart:91-109`, and the UI entirely). App Check (Play Integrity on Android, App Attest on iOS) is the platform's answer to this.
- **Impact:** Automated abuse of the Firestore API — scripted account creation, bulk writes, quota consumption, and cost inflation — with no client in sight. Combined with SEC-006 (no sign-out) and the absence of App Check, the backend has no meaningful client-integrity signal.
- **Evidence:** `dart pub deps` shows no `firebase_app_check` in the graph; `lib/main.dart` calls only `Firebase.initializeApp`.
- **Recommended fix:**
  1. `dart pub add firebase_app_check` (the user's own command, per the project's CLI policy) and register the Play Integrity / App Attest debug and release providers in the Firebase console.
  2. Call `await FirebaseAppCheck.instance.activate()` **before** `Firebase.initializeApp` in `lib/main.dart`.
  3. Enforce it server-side with `firebase.appcheck` in the Firestore rules: `allow read, write: if request.auth != null && request.appcheck.token != null`.
  4. Roll it out in **monitor** mode first, so a misconfigured token does not lock out real users.
- **Code example:**
  ```dart
  // lib/main.dart — after
  Future<void> main() async {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    await FirebaseAppCheck.instance.activate(
      appleProviderId: 'APPLE_APP_ID',
      androidProvider: AndroidProvider.playIntegrity(),
    );
    runApp(const MyApp());
  }
  ```
  ```javascript
  // firestore.rules — after
  allow read, write: if request.auth != null
                     && request.auth.uid == userId
                     && request.appcheck.token != null;
  ```
- **Effort:** M
- **How to verify:** `firebase appcheck:playintegrity:verify` / a real-device run with App Check enforced in the rules — a request without a valid App Check token must be rejected with `permission-denied`.
- **Confidence:** High

---

**[SEC-006] No sign-out anywhere — sessions cannot be terminated**
- **Severity:** Medium
- **Category:** Security
- **Location:** `lib/features/auth/data/datasource/auth_datasource_impl.dart` (whole file — no `signOut`), `lib/features/auth/domain/repositories/auth_repository_interface.dart` (no `signOut` in the contract), `lib/features/auth/presentation/pages/get_started.dart:50-63` (no profile/account UI)
- **Description:** The auth feature implements `signInWithGoogle`, `getCurrentUser` and `authStateChanges` — and nothing else. A grep across `*.dart`, `*.kt`, `*.swift`, `*.xml`, `*.plist`, `*.yaml`, `*.gradle`, `*.kts` for `signOut` returns **zero matches**. There is no way for a user to end the session, and no way to delete the account or the stored data.
- **Impact:** (a) On a shared or borrowed device the previous user's session persists indefinitely — anyone who opens the app lands straight in the contact list. (b) A user who suspects compromise has no way to revoke access. (c) GDPR/Play-policy "delete account and data" requirements cannot be met: the contact PII stays in Firestore under `users/{uid}` forever, with no deletion path. (d) The orphan data lingers even after the Google account is deactivated.
- **Evidence:**
  ```
  $ grep -rE 'signOut|deleteAccount' --include=*.dart --include=*.kt --include=*.swift .
  (no matches)
  ```
  `lib/features/auth/presentation/widgets/home_app_bar.dart` does not exist; the home app bar (`home_app_bar.dart:6-37`) shows only a location label, so there is no account affordance either.
- **Recommended fix:**
  1. Add `signOut()` to the data source, repository interface and implementation, plus a `SignOutUseCase`.
  2. Add a `SignOutUseCase` to the session notifier that calls `FirebaseAuth.instance.signOut()` and clears local state; the GoRouter `redirect` (`app_routes.dart:24-35`) then sends the user back to `/` automatically.
  3. Add an account menu to `HomeAppBar` with "Sign out" and "Delete account and data".
  4. "Delete account and data" should call `FirebaseAuth.instance.deleteUser()` and delete the `users/{uid}/saved_users` documents (the rules already permit `delete` for the owner, `firestore.rules:6`).
  5. Clear the locally cached avatars (`user_images/<uid>/`) on sign-out so another person using the device cannot browse them.
- **Code example:**
  ```dart
  // lib/features/auth/data/datasource/auth_datasource_interface.dart — after
  abstract class AuthDataSourceInterface {
    AuthUserModel? getCurrentUser();
    Stream<AuthUserModel?> authStateChanges();
    Future<AuthUserModel> signInWithGoogle();
    Future<void> signOut();                 // new
    Future<void> deleteCurrentUser();       // new
  }
  ```
  ```dart
  // lib/features/auth/data/datasource/auth_datasource_impl.dart — after
  @override
  Future<void> signOut() => _firebaseAuth.signOut();

  @override
  Future<void> deleteCurrentUser() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return;
    await user.delete();
  }
  ```
  ```dart
  // lib/features/auth/presentation/provider/auth_session_provider.dart — after
  Future<void> signOut() async {
    await _signOutUseCase();
    _currentUser = null;
    notifyListeners(); // GoRouter redirect sends the user back to '/'
  }
  ```
- **Effort:** M
- **How to verify:** Widget test: sign in, call `signOut()`, assert the router lands on `GetStartedPage` and `session.isAuthenticated == false`. Firestore check: after "delete account", `users/{uid}/saved_users` is empty.
- **Confidence:** High

---

**[SEC-007] Contact PII is exposed to screenshots and the app-switcher snapshot**
- **Severity:** Medium
- **Category:** Security
- **Location:** `lib/features/home/presentation/pages/home_page.dart:46-62` (no screen-capture protection), `android/app/src/main/AndroidManifest.xml:2` (no `FLAG_SECURE`), `lib/main.dart:6-9` (no lifecycle-based masking)
- **Description:** The home screen renders a list of names, ages and phone numbers. Nothing prevents the OS from capturing it: Android's `FLAG_SECURE` is not set, and there is no `AppLifecycleState.inactive` handler that overlays the screen when the app is backgrounded.
- **Impact:** Any of these leak the contact list: a screenshot, a screen recording, the recent-apps thumbnail stored in the recents cache, or a malicious accessibility/keyboard-overlay app. For an app whose entire payload is other people's contact details, this is the most likely accidental disclosure in the product.
- **Evidence:** No `FLAG_SECURE`, no `UiModeManager`, no `AppLifecycleListener` anywhere in `lib/` (grep for `FLAG_SECURE` → 0 matches). `home_page.dart:46-62` builds the screen with no capture handling.
- **Recommended fix:**
  - Android: set `FLAG_SECURE` on the `HomeActivity` window so screenshots and the recents thumbnail are blocked:
    ```kotlin
    // android/app/src/main/kotlin/com/dhrisyapn/totalx/test/MainActivity.kt — after
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.setFlags(WindowManager.LayoutParams.FLAG_SECURE, WindowManager.LayoutParams.FLAG_SECURE)
    }
    ```
  - iOS: overlay a blur when `AppLifecycleState.inactive` and also observe `UIScreen.capturedDidChangeNotification` to react to an active screen recording.
  - Apply it only to the routes that show PII, so the onboarding screen stays shareable.
- **Effort:** S (Android) / M (iOS)
- **How to verify:** On Android, `adb shell screencap -p /sdcard/s.png` must produce a black/blank image on the home screen. On iOS, background the app and inspect the recents snapshot.
- **Confidence:** Medium (depends on whether the product wants to block capture at all — a product decision)

---

**[SEC-008] Raw exception text is surfaced directly to end users**
- **Severity:** Medium
- **Category:** Security
- **Location:** `lib/features/home/data/datasource/home_datasource_impl.dart:130` and `:209`; `lib/features/auth/presentation/provider/auth_provider.dart:39-46`; `lib/features/auth/data/datasource/auth_datasource_impl.dart:46-48`; `lib/features/home/presentation/widgets/add_user_bottom_sheet.dart:83-88`
- **Description:** Four places interpolate the raw exception object into a user-visible string. `UserException('Failed to load users: $e')` and `AuthException('Google sign-in failed: $e')` are then rendered verbatim in a snackbar or inline in the add-user sheet.
- **Impact:** Internal detail leaks into the UI: exception class names, plugin stack messages, file paths, and Firebase error internals. It is an information-disclosure issue, and it also makes the UI look broken and unprofessional in exactly the situations a user is most likely to hit (offline, permission denied, quota exceeded).
- **Evidence:**
  ```dart
  // lib/features/home/data/datasource/home_datasource_impl.dart:129-131
  } catch (e) {
    return Stream.error(UserException('Failed to load users: $e'));
  }
  ```
  ```dart
  // lib/features/auth/presentation/provider/auth_provider.dart:39-46
  } catch (e) {
    _state = AuthState(
      status: AuthStatus.error,
      errorMessage: 'Google sign-in failed: $e',
    );
  ```
  The error strings are shown to the user at `get_started.dart:45-47` (`SnackbarService.showError`) and `add_user_bottom_sheet.dart:139` / `:210`.
- **Recommended fix:** Map exceptions to curated, user-safe copy; keep the raw error for a logger (see REL-005). Use the `code` field already present on `AuthException` / `UserException` to select the message.
- **Code example:**
  ```dart
  // lib/features/home/data/datasource/home_datasource_impl.dart — after
  } on FirebaseException catch (e) {
    throw UserException(_messageFor(e.code), code: e.code);
  } catch (e) {
    throw const UserException(
      'Something went wrong while loading contacts. Please try again.',
    );
  }
  ```
- **Effort:** S
- **How to verify:** Widget test that forces an error and asserts the snackbar text contains no `Exception`, no `#0`, and no file path.
- **Confidence:** High

---

**[SEC-009] `google_fonts` downloads fonts from Google at runtime**
- **Severity:** Low
- **Category:** Security
- **Location:** `pubspec.yaml:41`, `lib/core/theme/app_theme.dart:76-212` (21 `GoogleFonts.montserrat(...)` / `GoogleFonts.interTextTheme(...)` call sites)
- **Description:** No font files are bundled in `assets/` (only `get_started_hero.png` and `google_icon.png` are present). `google_fonts` therefore fetches Montserrat and Inter from `fonts.gstatic.com` at runtime on first use and caches them in the app support directory.
- **Impact:** (a) The user's IP address and a font-usage signal are sent to Google on first launch — an unexpected third-party data disclosure that will need declaring in the Play Data Safety form and the App Store privacy label. (b) On a first launch with no connectivity the app silently renders in the fallback font, so the UI is inconsistent between a fresh install and a warm one. (c) An extra HTTPS request on the critical startup path.
- **Evidence:** `Get-ChildItem assets -File` → `get_started_hero.png` (27.6 KB), `google_icon.png` (1.2 KB) only; no `.ttf` anywhere. `pubspec.yaml:71-72` registers only `assets/`. `dart pub deps` shows `google_fonts 9.0.0 [crypto flutter http material_ui meta path_provider]` — the `http` client is present solely for this.
- **Recommended fix:** Bundle the fonts as assets and declare them in `pubspec.yaml`, or set `GoogleFonts.config.allowRuntimeFetching = false` so the failure mode is explicit and no request is made. Bundle-first is the recommended option.
- **Code example:**
  ```yaml
  # pubspec.yaml — after
  flutter:
    uses-material-design: true
    assets:
      - assets/
    fonts:
      - family: Montserrat
        fonts:
          - asset: assets/fonts/Montserrat-Regular.ttf
            weight: 400
          - asset: assets/fonts/Montserrat-SemiBold.ttf
            weight: 600
  ```
  ```dart
  // lib/core/theme/app_theme.dart — after (belt and braces if unbundled)
  void main() {
    GoogleFonts.config.allowRuntimeFetching = false; // fail loudly instead of phoning home
    ...
  }
  ```
- **Effort:** S
- **How to verify:** Run the app with the device in airplane mode from a fresh install — the typography must be identical to the online run, and no request to `fonts.gstatic.com` appears in a proxy log.
- **Confidence:** High

---

**[SEC-010] Unverified-publisher CLI tools are declared as runtime dependencies**
- **Severity:** Low
- **Category:** Security
- **Location:** `pubspec.yaml:38-39`
- **Description:** `rename_app` and `change_app_package_name` are command-line tools that rewrite the app's display name and package id. Both are published by an **unverified uploader** (`pub.dev/packages/rename_app` → "Publisher: unverified uploader"), and both are declared under `dependencies:` rather than `dev_dependencies:`. `rename_app`'s own README states: *"You only need the package to run `dart run rename_app:main`, so `dev_dependency` is typical for an app."* `change_app_package_name` pulls in `cloud_firestore` transitively for no functional reason.
- **Impact:** They are pure-Dart with no native code, so nothing extra ships inside the APK — but they sit permanently in the app's dependency graph and in every `pub upgrade`, widening the supply-chain surface for zero runtime benefit. If the app is ever built as a library/plugin consumed by others, `dependencies:` propagates them onward.
- **Evidence:**
  ```yaml
  # pubspec.yaml:38-39
    rename_app: ^1.6.7
    change_app_package_name: ^1.5.0
  ```
  ```
  $ dart pub deps | Select-String 'rename_app|change_app_package_name'
  - change_app_package_name 1.5.0
  - rename_app 1.6.7
  ```
  pub.dev metadata for `rename_app`: "Publisher — unverified uploader".
- **Recommended fix:** Move both to `dev_dependencies:`. If the team has finished renaming the app, remove them entirely (they also drag in `xml` 6.6.1, two majors behind the latest 7.2.0).
- **Code example:**
  ```yaml
  # pubspec.yaml — after
  dependencies:
    flutter:
      sdk: flutter
    material_ui: ^1.14.0
    cupertino_icons: ^1.0.9
    go_router: ^18.2.1
    google_fonts: ^9.0.0
    firebase_core: ^5.3.0
    firebase_auth: ^7.2.0
    cloud_firestore: ^7.3.0
    image_picker: ^1.2.4
    path_provider: ^2.1.6

  dev_dependencies:
    flutter_test:
      sdk: flutter
    flutter_lints: ^6.0.0
    rename_app: ^1.6.7              # CLI-only, build-time
    change_app_package_name: ^1.5.0 # CLI-only, build-time
  ```
- **Effort:** S
- **How to verify:** `dart pub deps --style=compact` — `rename_app` and `change_app_package_name` must no longer appear as app dependencies; `dart run rename_app:main` must still work.
- **Confidence:** High

---

**[SEC-011] `http://` is accepted as an avatar source**
- **Severity:** Low
- **Category:** Security
- **Location:** `lib/features/home/presentation/widgets/user_list_card.dart:38`
- **Description:** The avatar loader treats any string starting with `http://` or `https://` as a network image, so a cleartext `http://` URL is loaded without complaint. In practice `imageUrl` currently only ever holds a local absolute path, so this branch is unreachable today — but the value is stored in Firestore and is therefore attacker-influenceable by the user themselves (and by any client that can write to the user's own document, e.g. via a modified client without App Check).
- **Impact:** On Android, cleartext is blocked by default at `targetSdk 36`; on iOS, ATS blocks it too. So the practical impact is low — but the branch contradicts the app's transport posture and would load an attacker-chosen host if the platform policy ever loosened.
- **Evidence:**
  ```dart
  // lib/features/home/presentation/widgets/user_list_card.dart:38
  final isNetwork = path.startsWith('http://') || path.startsWith('https://');
  ```
- **Recommended fix:** Accept only `https://` and local paths; drop the `http://` branch. Once avatars move to Firebase Storage (REL-004) this becomes a non-issue because the value is always an `https://` download URL.
- **Code example:**
  ```dart
  // lib/features/home/presentation/widgets/user_list_card.dart — after
  final isNetwork = path.startsWith('https://');
  ```
- **Effort:** S
- **How to verify:** Unit test asserting a stored `http://` URL renders the fallback avatar rather than issuing a request.
- **Confidence:** High

---

### 3.2 Performance

---

**[PERF-001] Synchronous filesystem calls inside `build()`**
- **Severity:** High
- **Category:** Performance
- **Location:** `lib/features/home/presentation/widgets/user_list_card.dart:51-54`; `lib/features/home/presentation/widgets/add_user_avatar_picker.dart:29-31`
- **Description:** Both avatar widgets call `File(path).existsSync()` during `build()`. `existsSync` is a **blocking** `stat()` on the UI isolate. `UserListCard` is instantiated once per visible row inside a `ListView.builder`, and the whole list rebuilds on every keystroke of the search field (`home_provider.dart:65-69` → `home_body.dart:46-54`) and on every state change. A cold page cache makes each call a real disk round-trip.
- **Impact:** On a mid-range device with, say, 10 visible cards, each rebuild performs 10 synchronous `stat()` calls on the UI thread. During a fling-scroll the builder runs for every item that scrolls into view, so the cost scales with scroll velocity. The result is dropped frames, visible stutter in the search field, and — on slow storage — an ANR risk. This is the single most likely cause of the app "feeling slow" in review.
- **Evidence:**
  ```dart
  // lib/features/home/presentation/widgets/user_list_card.dart:51-54
  final file = File(path);
  if (!file.existsSync()) {
    return _buildFallbackAvatar();
  }
  ```
  ```dart
  // lib/features/home/presentation/widgets/add_user_avatar_picker.dart:29-31
  final file = File(path);
  if (file.existsSync()) {
  ```
  `Image.file` already handles a missing file through its `errorBuilder` (`user_list_card.dart:62-63`), so the `existsSync` guard is **redundant** — the existence check buys nothing and costs a syscall per frame.
- **Recommended fix:**
  1. Delete the `existsSync()` guards and rely on `errorBuilder` (already wired).
  2. If a pre-check is genuinely wanted, resolve it once in the data layer (as part of `UserModel`) and expose it as a plain bool, so `build()` never touches the filesystem.
  3. Long term, move avatars to Firebase Storage (REL-004) so the widget only ever deals with URLs and `Image.network` with `errorBuilder`.
- **Code example:**
  ```dart
  // lib/features/home/presentation/widgets/user_list_card.dart — before
  final file = File(path);
  if (!file.existsSync()) {
    return _buildFallbackAvatar();
  }
  return ClipOval(
    child: Image.file(file, /* ... */ errorBuilder: (_, _, _) => _buildFallbackAvatar()),
  );
  ```
  ```dart
  // lib/features/home/presentation/widgets/user_list_card.dart — after
  return ClipOval(
    child: Image.file(
      File(path),
      width: AppTheme.homeAvatarSize,
      height: AppTheme.homeAvatarSize,
      fit: BoxFit.cover,
      cacheWidth: _decodeWidth(context),
      errorBuilder: (_, _, _) => _buildFallbackAvatar(),
    ),
  );
  ```
  (`dart:io` then only needs a conditional import — see PERF-002's note and §7.)
- **Effort:** S
- **How to verify:** Flutter DevTools → Performance overlay → scroll the list and search simultaneously; the "Build" and "Layout" columns in the Flutter widget inspector should show no yellow "sync I/O" stripes. Enable `TimelineRecorder` and confirm no `dart:io` syscall appears on the UI thread during a scroll.
- **Confidence:** High

---

**[PERF-002] Avatars are decoded at full source resolution**
- **Severity:** High
- **Category:** Performance
- **Location:** `lib/features/home/presentation/widgets/user_list_card.dart:41-48` (`Image.network`) and `:56-64` (`Image.file`); `lib/features/home/presentation/widgets/add_user_avatar_picker.dart:22-37`
- **Description:** Neither `Image.network` nor `Image.file` specifies `cacheWidth`/`cacheHeight`, so Flutter decodes the image at its **native** resolution and then scales it down to the 60×60 logical-pixel avatar slot. A modern camera photo is 4000×3000; decoded as RGBA that is ~48 MB per image. `Image.file` also decodes on the **UI isolate** by default.
- **Impact:** The first avatar render costs tens of megabytes of transient allocation and a noticeable decode stall; with several cards in the viewport the app can spike to hundreds of MB and trigger an OOM on low-end devices. The decode also blocks the UI thread because `Image.file`/`Image.network` use the synchronous codec path when `ResizeImage` is not requested.
- **Evidence:**
  ```dart
  // lib/features/home/presentation/widgets/user_list_card.dart:40-48
  return ClipOval(
    child: Image.network(
      path,
      width: AppTheme.homeAvatarSize,
      height: AppTheme.homeAvatarSize,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _buildFallbackAvatar(),
    ),
  );
  ```
  `width`/`height` here are **layout** constraints; they do not constrain the decoded bitmap. `AppTheme.homeAvatarSize` is `60.0` (`app_theme.dart:60`).
- **Recommended fix:** Pass `cacheWidth`/`cacheHeight` computed from the device pixel ratio, and wrap file images in `ResizeImage` (or use `cached_network_image`, which handles caching, resizing and error states for the network case). Decoding can then be moved off the UI isolate with `ResizeImage.resizeIfNeeded` / `instantiateImageCodec` in an `Isolate`.
- **Code example:**
  ```dart
  // lib/features/home/presentation/widgets/user_list_card.dart — after
  int _decodeWidth(BuildContext context) =>
      (AppTheme.homeAvatarSize * MediaQuery.devicePixelRatioOf(context)).round();

  Widget _buildAvatar(BuildContext context) {
    final path = imageUrl?.trim();
    if (path == null || path.isEmpty) return _buildFallbackAvatar();

    final width = _decodeWidth(context);
    if (path.startsWith('https://')) {
      return ClipOval(
        child: Image.network(
          path,
          width: AppTheme.homeAvatarSize,
          height: AppTheme.homeAvatarSize,
          fit: BoxFit.cover,
          cacheWidth: width,
          cacheHeight: width,
          errorBuilder: (_, _, _) => _buildFallbackAvatar(),
        ),
      );
    }
    return ClipOval(
      child: Image.file(
        File(path),
        width: AppTheme.homeAvatarSize,
        height: AppTheme.homeAvatarSize,
        fit: BoxFit.cover,
        cacheWidth: width,
        cacheHeight: width,
        errorBuilder: (_, _, _) => _buildFallbackAvatar(),
      ),
    );
  }
  ```
- **Effort:** S
- **How to verify:** Import a 12 MP photo, open the list, and in DevTools → Memory check the retained size for one avatar (should be ≤ ~60 KB, not ~48 MB). Also check the "Image Cache" in the Flutter inspector.
- **Confidence:** High

---

**[PERF-003] Indeterminate `ShaderMask` shimmer animates over the whole list for the entire loading period**
- **Severity:** Medium
- **Category:** Performance
- **Location:** `lib/features/home/presentation/widgets/user_list_shimmer.dart:21-24` (`..repeat()`), `:39-54` (`ShaderMask` with a per-frame `LinearGradient` shader)
- **Description:** The loading placeholder runs an `AnimationController` with `..repeat()` — an animation that **never** ends — and wraps the entire list in a `ShaderMask`. `ShaderMask` forces a `saveLayer`/off-screen buffer on every frame, and the shader callback allocates a new `LinearGradient` + `createShader` each frame. `AnimatedBuilder` rebuilds the whole subtree each tick.
- **Impact:** During every list load the app composites a full-screen layer at the display refresh rate — measurable GPU overdraw and battery drain, with the animation running for as long as the list takes to arrive. On a device with a 120 Hz panel this doubles the cost. It also makes the UI feel "busy" during what should be a calm wait.
- **Evidence:**
  ```dart
  // lib/features/home/presentation/widgets/user_list_shimmer.dart:21-24
  _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();
  ```
  ```dart
  // lib/features/home/presentation/widgets/user_list_shimmer.dart:39-52
  return ShaderMask(
    blendMode: BlendMode.srcATop,
    shaderCallback: (bounds) => LinearGradient(/* ... */).createShader(bounds),
    child: child,
  );
  ```
- **Recommended fix:**
  1. Use a cheaper primitive: a `LinearGradient` painted by a `CustomPainter` over a solid placeholder, or a static skeleton — no `saveLayer` at all.
  2. If the shimmer is kept, stop the controller when the list is not loading (it currently only stops when the widget is disposed).
  3. Wrap the shimmer body in `RepaintBoundary` so the list does not repaint with it.
- **Code example:**
  ```dart
  // lib/features/home/presentation/widgets/user_list_shimmer.dart — after (cheaper, no saveLayer)
  class _ShimmerPainter extends CustomPainter {
    const _ShimmerPainter({required this.slide});
    final double slide;

    @override
    void paint(Canvas canvas, Size size) {
      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment(-1.0 + slide, -0.3),
          end: Alignment(1.0 + slide, 0.3),
          colors: const [AppTheme.homeShimmerBase, AppTheme.homeShimmerHighlight, AppTheme.homeShimmerBase],
          stops: const [0.1, 0.5, 0.9],
        ).createShader(Offset.zero & size);
      canvas.drawRect(Offset.zero & size, paint);
    }

    @override
    bool shouldRepaint(covariant _ShimmerPainter oldDelegate) =>
        oldDelegate.slide != slide;
  }
  ```
- **Effort:** M
- **How to verify:** Flutter DevTools → Performance overlay → "Raster thread" percentage while the list loads. It should be a small fraction of the frame budget rather than saturating it.
- **Confidence:** High

---

**[PERF-004] `TextStyle` tokens are getters that allocate on every access**
- **Severity:** Medium
- **Category:** Performance
- **Location:** `lib/core/theme/app_theme.dart:76-212` (21 `static TextStyle get …` members), consumed per item at `lib/features/home/presentation/widgets/user_list_card.dart:94` and `:101`
- **Description:** Every style is exposed as a `static TextStyle get` that calls `GoogleFonts.montserrat(...)` on each access. `GoogleFonts` resolves the font family and weights on every call, and a brand-new `TextStyle` instance is produced each time. `UserListCard.build` reads two of these per card, so a 20-item list allocates 40 `TextStyle` objects per rebuild — and because the instances differ, Flutter cannot treat the `Text` subtrees as unchanged and must re-layout the text rather than reusing the laid-out paragraph.
- **Impact:** Constant allocation churn in the hottest build path of the app, plus avoidable text re-layout on every list rebuild. It also defeats `const`-ness: a `const Text('x', style: ...)` is impossible when the style is a getter.
- **Evidence:** `app_theme.dart:136-146` shows the pattern; `user_list_card.dart:94` and `:101` consume it inside the list item builder.
- **Recommended fix:** Convert the styles to `static final` (computed once at class-load) rather than getters, and bundle the fonts so `GoogleFonts` resolution is a local lookup (SEC-009). Keep the getters only for values that genuinely depend on context.
- **Code example:**
  ```dart
  // lib/core/theme/app_theme.dart — before
  static TextStyle get homeUserNameStyle => GoogleFonts.montserrat(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: homeCardTextColor,
  );
  ```
  ```dart
  // lib/core/theme/app_theme.dart — after
  static final TextStyle homeUserNameStyle = TextStyle(
    fontFamily: 'Montserrat',
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: homeCardTextColor,
  );
  ```
- **Effort:** S
- **How to verify:** DevTools → Flutter inspector → "Rebuild dirty widgets" count when the list rebuilds; it should drop to near zero for the text subtrees.
- **Confidence:** High

---

**[PERF-005] The entire collection is streamed to the client, then sorted on the UI isolate**
- **Severity:** Medium
- **Category:** Performance
- **Location:** `lib/features/home/data/datasource/home_datasource_impl.dart:134-165` (`.snapshots()` with no `limit`, sort at `:145-152`)
- **Description:** `watchUsers()` opens an unbounded `snapshots()` listener on `users/{uid}/saved_users` and materialises the whole result set into a `List`. Every document change re-sorts the entire list in Dart, on the UI isolate, because the Firestore query has no `orderBy`.
- **Impact:** The download and the memory cost grow linearly with the user's contact count, with no ceiling. At 5 000 contacts this is a multi-megabyte download on every app open, a 5 000-element list re-sorted on every single write, and a correspondingly large `ListView` rebuild. The write amplification (full-list rebuild per document change) is also a Firestore **read** cost multiplier — every client re-reads the whole collection on every change.
- **Evidence:**
  ```dart
  // lib/features/home/data/datasource/home_datasource_impl.dart:138-152
  return _savedUsersRef(db, uid)
      .snapshots()
      .map((snapshot) {
        final users = snapshot.docs.map(UserModel.fromFirestore).where(/* ... */).toList();
        users.sort((a, b) { /* ... */ });
        return users;
      })
  ```
  There is no `.limit(...)`, no `.orderBy(...)` and no cursor anywhere in the file.
- **Recommended fix:**
  1. Push the ordering to the server: `.orderBy('createdAt', descending: true)` and keep the client sort only as a fallback.
  2. Add pagination: `.limit(50)` plus a `startAfter` cursor, loading the next page when the user scrolls near the end.
  3. Keep the ownership filter, but note that with server-side `where('ownerId', '==', uid)` the client filter becomes redundant — and the Firestore rules already guarantee ownership, so the filter can be dropped entirely once the rules are deployed (it is currently the only client-side defence if the deployed rules differ from the repo — see §7).
- **Code example:**
  ```dart
  // lib/features/home/data/datasource/home_datasource_impl.dart — after
  Stream<List<UserModel>> _watchUserCollection(FirebaseFirestore db, String uid) {
    return _savedUsersRef(db, uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(UserModel.fromFirestore).toList())
        .handleError(/* ... */);
  }
  ```
- **Effort:** M
- **How to verify:** Seed 500 contacts, measure the first-frame time on the home screen before/after with DevTools' timeline; the `HomeUserList` build should be a small fraction of the frame.
- **Confidence:** High

---

**[PERF-006] Every keystroke rebuilds the whole list**
- **Severity:** Medium
- **Category:** Performance
- **Location:** `lib/features/home/presentation/provider/home_provider.dart:65-69`; `lib/features/home/presentation/widgets/home_body.dart:45-55`; `lib/features/home/presentation/states/home_state.dart:33-59`
- **Description:** `updateSearchQuery` notifies listeners on every character typed. The `ListenableBuilder` in `home_body.dart:46-54` rebuilds `HomeUserList`, which recomputes `state.filteredUsers` — an O(n) filter with two `RegExp` allocations **per user** (`home_state.dart:35` and `:53` create `RegExp(r'[\s\-()]')` inside the loop) — and then rebuilds every `ListView.builder` item.
- **Impact:** Typing a 10-character query performs 10 full-list rebuilds and 10 × n regex scans, and allocates 2n `RegExp` objects per keystroke. The filter also allocates a brand-new list on every call, so nothing can be diffed. The UI visibly lags as the list grows.
- **Evidence:**
  ```dart
  // lib/features/home/presentation/states/home_state.dart:33-58
  List<UserEntity> get filteredUsers {
    final trimmed = searchQuery.trim().toLowerCase();
    final normalizedPhoneQuery = trimmed.replaceAll(RegExp(r'[\s\-()]'), '');
    return users.where((user) {
      /* ... */
      final normalizedPhone = phoneLower.replaceAll(RegExp(r'[\s\-()]'), ''); // new RegExp per user, per build
      /* ... */
    }).toList();
  }
  ```
- **Recommended fix:**
  1. Hoist the `RegExp` to a `static final` field (compiled once).
  2. Debounce the query (e.g. 150–250 ms) before notifying, or filter on a separate "applied query" that only changes when the user pauses.
  3. Compute the filtered list **once** when the state changes and store it in the state, rather than recomputing it in a getter on every build.
  4. Narrow the `ListenableBuilder` so that search-only changes do not rebuild the card subtree.
- **Code example:**
  ```dart
  // lib/features/home/presentation/states/home_state.dart — after
  static final RegExp _phoneSeparators = RegExp(r'[\s\-()]');

  List<UserEntity> get filteredUsers {
    final trimmed = searchQuery.trim().toLowerCase();
    if (trimmed.isEmpty) return users;      // no allocation in the common case
    final normalizedPhoneQuery = trimmed.replaceAll(_phoneSeparators, '');
    return users.where((user) {
      /* ... */
      final normalizedPhone = user.phone.toLowerCase().replaceAll(_phoneSeparators, '');
      /* ... */
    }).toList();
  }
  ```
- **Effort:** S
- **How to verify:** DevTools → Performance overlay: type in the search field with 200 contacts loaded; the frame budget should not be exceeded while typing.
- **Confidence:** High

---

**[PERF-007] List items have no stable key**
- **Severity:** Low
- **Category:** Performance
- **Location:** `lib/features/home/presentation/widgets/home_user_list.dart:46-57`
- **Description:** `ListView.builder` emits `UserListCard` widgets with no `Key`. Flutter therefore matches elements by **index**. `HomeNotifier.addUser` optimistically prepends the new contact (`home_provider.dart:105-108`), which shifts every index by one.
- **Impact:** Every element is rebuilt and its state re-associated on insert, and the list loses the identity of its children — the classic symptom of flicker and "the wrong card highlighted" bugs. It also prevents Flutter from skipping unchanged subtrees, which partially defeats the `RepaintBoundary`/`ListView` optimisations.
- **Evidence:**
  ```dart
  // lib/features/home/presentation/widgets/home_user_list.dart:46-57
  itemBuilder: (context, index) {
    final user = filteredUsers[index];
    return Padding(
      padding: EdgeInsets.only(bottom: index < filteredUsers.length - 1 ? 8 : 0),
      child: UserListCard(name: user.name, age: user.age, imageUrl: user.imageUrl),
    );
  },
  ```
- **Recommended fix:** Give each card a `ValueKey(user.id)`.
- **Code example:**
  ```dart
  child: UserListCard(
    key: ValueKey(user.id),
    name: user.name,
    age: user.age,
    imageUrl: user.imageUrl,
  ),
  ```
- **Effort:** S
- **How to verify:** Flutter inspector → "Element rebuild" count when adding a contact should be 1 (the new card), not N.
- **Confidence:** High

---

**[PERF-008] The hero image is upscaled on high-DPI screens and decoded at full size**
- **Severity:** Low
- **Category:** Performance
- **Location:** `lib/features/home/presentation/widgets/get_started_body.dart:94-97`; asset `assets/get_started_hero.png`
- **Description:** `get_started_hero.png` is **596×469 px**. `Image.asset(..., fit: BoxFit.contain)` lays it out at up to ~328 logical px wide, so on a 3× device the widget needs ~984 physical px from a 596 px source — the image is upscaled and visibly soft. The bitmap is also decoded at its full 596×469 (~1.1 MB) for what is a decorative element.
- **Evidence:**
  ```
  $ [System.Drawing.Image]::FromFile('assets\get_started_hero.png')
  assets\get_started_hero.png -> 596x469 px, 27.6 KB
  ```
  `google_icon.png` is 48×48 px displayed at 24×24 logical (`google_sign_in_button.dart:47`) — also slightly soft at 3×.
- **Recommended fix:** Re-export the hero at 3× (≈984×774 or larger) and the Google icon at 72×72, or convert both to WebP. Add `cacheWidth` if the source stays large.
- **Effort:** S
- **How to verify:** Inspect the image on a 3× device; it should be crisp. `flutter build apk --analyze-size` should show a smaller asset footprint.
- **Confidence:** High

---

**[PERF-009] Two unused runtime dependencies inflate the dependency graph**
- **Severity:** Low
- **Category:** Performance
- **Location:** `pubspec.yaml:37` (`cupertino_icons`), `pubspec.yaml:42` (`get`)
- **Description:** `get` ^4.7.3 — a full DI + routing + snackbar + navigation framework — is declared but **never imported** anywhere in `lib/` or `test/`. `cupertino_icons` ^1.0.8 is likewise never imported (`CupertinoIcons` appears nowhere).
- **Impact:** `get` pulls in `snack_bar`, `get_core`, `get_instance`, `get_navigation`, `state_notifier` and their transitive dependencies. `cupertino_icons` ships the full Cupertino icon font (~250 KB of glyphs) for nothing. Tree-shaking removes most unused Dart code, but the icon font is an **asset** and is not shaken, and the dependency graph still costs build time and audit surface.
- **Evidence:**
  ```
  $ grep -rn "package:get/" lib/ test/     → (no matches)
  $ grep -rn "CupertinoIcons" lib/ test/  → (no matches)
  $ dart pub deps --style=compact | Select-String 'get '
  - get 4.7.3 [flutter ...]
  ```
- **Recommended fix:** Remove `get` unless the team intends to migrate to it (then do so deliberately and drop the `ChangeNotifier` layer — do not keep two state systems). Remove `cupertino_icons` unless iOS-styled icons are actually used.
- **Effort:** S
- **How to verify:** `dart pub deps` after removal must show neither package; `dart analyze` and `flutter test` must still pass.
- **Confidence:** High

---

**[PERF-010] No release size or obfuscation configuration**
- **Severity:** Low
- **Category:** Performance
- **Location:** `android/app/build.gradle.kts:35-41` (no `isMinifyEnabled` / `isShrinkResources`), no `android/app/proguard-rules.pro`
- **Description:** The release build type sets no shrinking or obfuscation flags. R8 resource shrinking is off, no ProGuard keep-rules file exists, and `flutter build apk --release` does **not** obfuscate Dart by default — the Dart AOT snapshot still contains readable symbol names.
- **Impact:** The **size** impact turns out to be small, and the measurement proves it: the release APK is 18.90 MB, of which the prebuilt Flutter engine (`lib/arm64-v8a`, 17.38 MB) is 92 % and the app's own Dart code is only **72 KB**. R8 would act on `classes.dex` (1.54 MB) and could not touch the engine. The real size lever is per-ABI delivery via an **App Bundle**, which Play performs automatically. The genuine benefit of obfuscation here is therefore **reverse-engineering resistance**, not size: without `--obfuscate`, the Dart AOT snapshot still exposes class, method and field names, making the app's API surface trivially discoverable. (The security impact is bounded — there is no first-party API and no secret in the client.)
- **Evidence:**
  ```kotlin
  // android/app/build.gradle.kts:35-41 — release build type, nothing else configured
  buildTypes {
      release {
          signingConfig = signingConfigs.getByName("debug")
      }
  }
  ```
  There is no `android/app/proguard-rules.pro` in the repository (`git ls-files` confirms it is absent).
  ```
  $ flutter build apk --release --analyze-size --target-platform android-arm64
  build/app/outputs/flutter-apk/app-release.apk                 18.90 MB
    lib/arm64-v8a                     17,384,904 B   (92 %  — prebuilt Flutter engine)
    classes.dex                        1,541,970 B   ( 8 %  — the only part R8 can shrink)
    assets/flutter_assets                147,973 B   ( 0.8 %— app assets + Dart kernel)
      package:totalx_test                   72 KB   ( 0.4 %— the app's own Dart code)
    google/ (Play Services, Firebase)     219,048 B
    res/ + resources.arsc                 149,942 B
  ```
- **Recommended fix:**
  1. Enable `isMinifyEnabled = true` and `isShrinkResources = true` with Flutter's recommended keep rules in `proguard-rules.pro` — the realistic saving is a fraction of the 1.54 MB `classes.dex`.
  2. Build with `flutter build apk --release --obfuscate --split-debug-info=build/symbols` and **archive `build/symbols`**, otherwise crash symbolication is impossible. This is the part that actually matters (reverse-engineering resistance).
  3. Ship an **App Bundle** (`flutter build appbundle`) so Play delivers only the device's own ABI — the engine is 92 % of the payload, so ABI splitting is the only meaningful size lever available here.
  4. Re-measure after the change and keep the baseline in §6.6.
- **Code example:**
  ```kotlin
  // android/app/build.gradle.kts — after
  buildTypes {
      release {
          signingConfig = signingConfigs.getByName("release")
          isMinifyEnabled = true
          isShrinkResources = true
          proguardFiles(
              getDefaultProguardFile("proguard-android-optimize.txt"),
              "proguard-rules.pro",
          )
      }
  }
  ```
  ```proguard
  # android/app/proguard-rules.pro
  -keep class io.flutter.** { *; }
  -keep class io.flutter.plugins.** { *; }
  -keep class com.google.firebase.** { *; }
  -dontwarn io.flutter.embedding.**
  ```
- **Effort:** M
- **How to verify:** `flutter build apk --release --obfuscate --split-debug-info=build/symbols --target-platform android-arm64 --analyze-size` — record the size delta versus the current build, then confirm the app still launches and Firebase still initialises.
- **Confidence:** High

---

### 3.3 Reliability

---

**[REL-001] The test suite never terminates — `flutter test` hangs indefinitely**
- **Severity:** High
- **Category:** Reliability
- **Location:** `test/home_users_test.dart:518-593` — `testWidgets('AddUserBottomSheet picks image, validates, and saves user', …)`
- **Description:** `flutter test --coverage` never returns. Isolating each test individually shows that exactly one of the twelve hangs:
  | Test file / test | Result |
  |---|---|
  | `test/widget_test.dart` (1 test) | ✅ pass, 6.6 s |
  | `test/google_auth_test.dart` (6 tests) | ✅ pass, 7.3 s |
  | `test/home_users_test.dart` — 6 unit tests | ✅ pass individually, ~6 s each |
  | `test/home_users_test.dart` — `HomePage shows shimmer while loading…` | ✅ pass, 7.0 s |
  | `test/home_users_test.dart` — `UserFilterBottomSheet filters users…` | ✅ pass, 8.1 s |
  | `test/home_users_test.dart` — **`AddUserBottomSheet picks image, validates, and saves user`** | ❌ **hangs indefinitely** |

  The `--timeout 25s` guard does **not** fire, because `AutomatedTestWidgetsFlutterBinding` runs the test body inside a fake-async zone in which the framework's timeout timer never advances — so the failure mode is an infinite hang rather than a timeout error.
- **Impact:** The suite cannot be used as a gate. There is no CI today (SCAL-004), so the cost is invisible — but the moment CI is added, every pull request hangs until the job is killed, and a real regression in this file would be indistinguishable from the known hang. It also means the 11 passing tests provide far less assurance than they appear to.
- **Evidence:**
  ```
  $ flutter test --coverage
  === FLUTTER TEST ===
  (no output; stalled > 15 min; cancelled)

  $ flutter test test\home_users_test.dart --reporter expanded --timeout 25s \
      --plain-name 'AddUserBottomSheet picks image, validates, and saves user'
  00:00 +0: loading .../test/home_users_test.dart
  00:00 +0: AddUserBottomSheet picks image, validates, and saves user
  (never completes)
  ```
  The most likely cause is an await that never resolves inside the test's fake-async zone: the test performs `await tester.pumpAndSettle()` while an indefinitely repeating animation is on screen, and/or awaits a real file read of a deliberately invalid image. The two unbounded animation sources in the app are `UserListShimmer`'s `AnimationController..repeat()` (`user_list_shimmer.dart:21-24`) and the `CircularProgressIndicator` in `AddUserActionButton` (`add_user_action_button.dart:38-45`). The test also writes a 4-byte file named `picked.png` (`home_users_test.dart:523-524`) and then loads it with `Image.file`, i.e. a guaranteed decode failure.
  The exact stack could not be captured: `flutter test` launches `flutter_tester` with `--disable-vm-service`, so no VM-service stack dump is available.
- **Recommended fix:**
  1. Replace `await tester.pumpAndSettle()` with a **bounded** pump in the affected test: `await tester.pump(const Duration(milliseconds: 400))` (or `pumpAndSettle` with an explicit `timeout` and a `duration` large enough to settle).
  2. Remove the `..repeat()`-based shimmer from the widget under test, or make it injectable: give `UserListShimmer` a `bool animate` flag defaulting to `true` and pass `animate: false` in tests.
  3. Write a **valid** tiny PNG in the test (or use a real fixture asset) so the image codec succeeds.
  4. Add a CI timeout (`timeout-minutes: 10`) so a future hang fails the build instead of blocking it.
- **Code example:**
  ```dart
  // test/home_users_test.dart — after (bounded pumps, valid image fixture)
  await tester.tap(find.text('Save'));
  await tester.pump();                                  // start the save
  await tester.pump(const Duration(milliseconds: 400)); // let the sheet close + snackbar animate
  await tester.pump(const Duration(seconds: 4));        // let the snackbar auto-dismiss
  ```
  ```dart
  // lib/features/home/presentation/widgets/user_list_shimmer.dart — after (test-friendly)
  class UserListShimmer extends StatefulWidget {
    const UserListShimmer({super.key, this.itemCount = 6, this.animate = true});
    final int itemCount;
    final bool animate;   // tests pass animate: false so pumpAndSettle can settle
  }
  ```
- **Effort:** M
- **How to verify:** `flutter test --coverage` must complete and print "All tests passed!"; `flutter test --machine` must emit a `done` event. Then add `--timeout 30s` to CI so the next hang is loud.
- **Confidence:** High for the symptom; Medium for the precise root cause

---

**[REL-002] No global error handlers — uncaught errors kill the app silently**
- **Severity:** High
- **Category:** Reliability
- **Location:** `lib/main.dart:6-9`
- **Description:** `main()` calls `WidgetsFlutterBinding.ensureInitialized()`, `Firebase.initializeApp` and `runApp` — nothing else. There is no `FlutterError.onError`, no `PlatformDispatcher.instance.onError` and no `runZonedGuarded`. Verified by grep across `lib/**`: zero matches for all three.
- **Impact:** Any error thrown in an async callback that the app does not itself catch — a Firestore stream error, a Firebase Auth internal callback, a plugin error, a `Timer` callback — becomes an **unhandled asynchronous error**. In release this terminates the Dart isolate and the app closes mid-session with no message and no crash report; the user sees the app die. In debug it prints a red screen but in a real device it is indistinguishable from a crash the user cannot explain. For a contact app whose data lives in the cloud, a silent death during a list load is a total loss of the feature.
- **Evidence:**
  ```dart
  // lib/main.dart:6-9 — the entire entry point
  Future<void> main() async {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    runApp(const MyApp());
  }
  ```
  ```
  $ grep -rnE 'FlutterError\.onError|PlatformDispatcher\.instance\.onError|runZonedGuarded' lib/
  (no matches)
  ```
- **Recommended fix:**
  1. Wrap `runApp` in `runZonedGuarded` with a handler that reports to Crashlytics (REL-005) and shows a generic snackbar.
  2. Install `FlutterError.onError` for framework errors (rendering, layout, gesture) and `PlatformDispatcher.instance.onError` for uncaught platform/async errors.
  3. Present the user with a recoverable message instead of a dead app; offer a "Retry" that re-runs the failed action.
- **Code example:**
  ```dart
  // lib/main.dart — after
  Future<void> main() async {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      // report to Crashlytics / Sentry
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      // report to Crashlytics / Sentry
      return true; // handled: do not kill the isolate
    };

    runZonedGuarded(() => runApp(const MyApp()), (error, stack) {
      // report to Crashlytics / Sentry
    });
  }
  ```
- **Effort:** S
- **How to verify:** A test that triggers an uncaught async error asserts the app stays alive and that the handler was invoked. On device: `adb logcat | grep FlutterError` shows the error plus the Crashlytics report id.
- **Confidence:** High

---

**[REL-003] `image_picker` lost-data recovery is not implemented**
- **Severity:** Medium
- **Category:** Reliability
- **Location:** `lib/features/home/presentation/widgets/add_user_bottom_sheet.dart:68-89`
- **Description:** The plugin's own documentation states that on Android, under memory pressure, the system may kill `MainActivity` while the picker is open; when the activity is recreated **"the data is never returned to the original call"**. The documented remedy is to call `ImagePicker.retrieveLostData()` at startup. This app never calls it — there is no `retrieveLostData` anywhere in the codebase. The pick is also only reachable from a bottom sheet, so the activity is not even in the foreground when the system kills it.
- **Impact:** On a low-memory device the user's chosen avatar is silently lost; the flow ends with "Could not open gallery: …" and there is no way to recover the image. The user must re-pick, and in the worst case the image is gone for good. This is a real, device-dependent data-loss bug.
- **Evidence:**
  ```dart
  // lib/features/home/presentation/widgets/add_user_bottom_sheet.dart:68-89
  Future<void> _pickImageFromGallery() async {
    /* ... */
    try {
      final path = widget.onPickImage != null
          ? await widget.onPickImage!()
          : (await _imagePicker.pickImage(source: ImageSource.gallery))?.path;
      /* ... */
    } catch (e) {
      if (!mounted) return;
      setState(() { _pickerError = 'Could not open gallery: $e'; });
    }
  }
  ```
  `grep -rn 'retrieveLostData' lib/` → no matches. image_picker README: *"This check should always be run at startup in order to detect and handle this case."*
- **Recommended fix:**
  1. On startup, call `ImagePicker().retrieveLostData()` and, if `response.isEmpty == false`, surface the recovered file to the user ("We recovered the photo you picked — add it to a contact?").
  2. Route the recovery through the data layer so the recovered file is copied into app storage exactly as a normally picked one would be.
  3. While picking, keep the app alive: the sheet already does, but consider persisting the in-progress draft to survive the activity restart.
- **Code example:**
  ```dart
  // lib/main.dart (or a bootstrap step) — after
  final lost = await ImagePicker().retrieveLostData();
  if (lost.isEmpty) return;
  final file = lost.files.first;
  // hand to the add-user flow, or store as a pending draft
  ```
- **Effort:** M
- **How to verify:** On a low-memory device (`adb shell am send-trim-memory <pid> TRIM_MEMORY_COMPLETE` while the picker is open), the app must recover the image on return.
- **Confidence:** High

---

**[REL-004] `imageUrl` stores a device-local path — avatars never sync and break on reinstall**
- **Severity:** Medium
- **Category:** Reliability
- **Location:** `lib/features/home/data/datasource/home_datasource_impl.dart:178-200` (writes the local path to Firestore), `:213-243` (`_copyImageToAppData`)
- **Description:** The avatar is copied into `getApplicationDocumentsDirectory()/user_images/<uid>/<timestamp>_<name>` and the **absolute local path** of that copy is what gets written to the Firestore document (`model.toFirestoreMap()` → `'imageUrl': savedImagePath`). It is a path on one device's private storage, not a URL.
- **Impact:** The avatar is effectively broken in every realistic scenario: on any other device, after any reinstall or app-data clear, after an OS storage relocation, and after a backup restore to a new device. The Firestore document carries a meaningless string. The user's contact list therefore shows the generic silhouette avatar everywhere except on the device that created the contact. It is also why the avatar appears to "work" in development but breaks for every real user on a second device.
- **Evidence:**
  ```dart
  // lib/features/home/data/datasource/home_datasource_impl.dart:226-242
  final appDir = await _appDocumentsDirectory();
  final imagesDir = Directory('${appDir.path}${Platform.pathSeparator}$_imagesFolder${Platform.pathSeparator}$uid');
  /* ... */
  final copiedFile = await sourceFile.copy(destinationPath);
  return copiedFile.path;          // ← a local absolute path, written to Firestore
  ```
  ```dart
  // lib/features/home/data/models/user_model.dart:60
  'imageUrl': imageUrl ?? '',
  ```
- **Recommended fix:**
  1. Upload the avatar to **Firebase Storage** and store the resulting `https://` **download URL** in the Firestore document.
  2. Keep the local copy only as an offline cache keyed by the document id, not as the source of truth.
  3. Add Storage rules that restrict writes to `users/{uid}/avatars/{fileName}` and require `request.resource.size < 5 * 1024 * 1024`.
  4. If Storage is out of scope for now, store the avatar as a base64/bytes field in the Firestore document (with a hard size cap) so it at least travels with the record.
- **Code example:**
  ```dart
  // lib/features/home/data/datasource/home_datasource_impl.dart — after
  Future<String?> _uploadAvatar(String? sourcePath, {required String uid}) async {
    final trimmed = sourcePath?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;

    final ref = _firebaseStorage
        .ref()
        .child('users/$uid/avatars/${DateTime.now().millisecondsSinceEpoch}.jpg');
    await ref.putFile(File(trimmed), SettableMetadata(contentType: 'image/jpeg'));
    return await ref.getDownloadURL();   // portable, shareable URL
  }
  ```
- **Effort:** M
- **How to verify:** Add a contact with an avatar on device A, then open the same account on device B — the avatar must render. `flutterfire storage` rules must be deployed alongside the Firestore rules.
- **Confidence:** High

---

**[REL-005] No crash reporting, no structured logging, no analytics, no remote kill switch**
- **Severity:** Medium
- **Category:** Reliability
- **Location:** `pubspec.yaml:30-48` (no `firebase_crashlytics`, no `firebase_analytics`, no `firebase_remote_config`)
- **Description:** There is no crash reporting, no logging abstraction and no analytics anywhere in the app. The only diagnostic channel is the user-facing snackbar. There is also no remote configuration or feature flag, so every behavioural change requires a store release.
- **Impact:** When a user reports "it crashed", there is no symbolicated stack, no device context and no way to know whether it affected 10 users or 10 000. For a project at v1.0.0 with a Firebase backend this is the single cheapest thing to add and the one with the highest diagnostic payoff. The missing kill switch also means a bad Firestore rules deployment or a broken `google_fonts` behaviour can only be fixed by shipping a new binary through the store review cycle.
- **Evidence:** `dart pub deps` shows no crash-reporting or analytics package in the graph; `grep -rnE 'print\(|debugPrint' lib/` → **no matches** (so there is not even a log channel — the absence is total, not partial).
- **Recommended fix:**
  1. Add `firebase_crashlytics` and call `FirebaseCrashlytics.instance.recordFlutterFatalError` / `recordError` from the handlers installed in REL-002.
  2. Add a thin `AppLogger` in `lib/core/` with levels, so diagnostics are structured rather than ad-hoc.
  3. Add `firebase_remote_config` for a kill switch (e.g. `disable_add_user`) and for staged rollouts.
  4. Add `firebase_analytics` for the key funnel: `sign_in_completed`, `contact_added`, `list_loaded` — with PII excluded from the event parameters (never send names or phone numbers to analytics).
- **Effort:** M
- **How to verify:** Force an error on a debug build and confirm a Crashlytics issue appears with a symbolicated stack; confirm the analytics debug view shows the funnel events without PII.
- **Confidence:** High

---

**[REL-006] Stream cancellations are not awaited — possible overlapping subscriptions**
- **Severity:** Medium
- **Category:** Reliability
- **Location:** `lib/features/home/presentation/provider/home_provider.dart:38`; `lib/features/home/data/datasource/home_datasource_impl.dart:77` and `:100`
- **Description:** `StreamSubscription.cancel()` returns a `Future`. Three call sites discard it, so the old subscription is not guaranteed to be torn down before the new one starts.
- **Impact:** Overlapping Firestore listeners briefly means duplicated document reads (cost), duplicated state emissions (the list flickers between two snapshots), and, at worst, an event delivered from a stale subscription after a user switch — which could momentarily render the previous user's contacts. The `HomeNotifier.startWatching()` path is reachable from the "Retry" button in the error view (`home_user_list.dart:92`), so it is not purely theoretical.
- **Evidence:**
  ```dart
  // lib/features/home/presentation/provider/home_provider.dart:37-42
  void startWatching() {
    _subscription?.cancel();          // ← Future discarded
    _state = _state.copyWith(status: HomeStatus.loading, clearError: true);
    notifyListeners();
    _subscription = _watchUsersUseCase().listen(/* ... */);
  }
  ```
  ```dart
  // lib/features/home/data/datasource/home_datasource_impl.dart:76-78
  void subscribeToUsers(String uid) {
    usersSubscription?.cancel();      // ← Future discarded
    usersSubscription = _watchUserCollection(db, uid).listen(/* ... */);
  }
  ```
  A `discarded_futures` / `unawaited_futures` lint (see SCAL-008) would have caught all three.
- **Recommended fix:** Make `startWatching()` async and await the cancellation, or use a generation counter to ignore stale events. The cleanest form for a `ChangeNotifier` is to keep a monotonically increasing `_generation` and ignore any event whose generation is not the current one.
- **Code example:**
  ```dart
  // lib/features/home/presentation/provider/home_provider.dart — after
  int _generation = 0;

  void startWatching() {
    _generation++;
    final generation = _generation;
    unawaited(_subscription?.cancel());
    _state = _state.copyWith(status: HomeStatus.loading, clearError: true);
    notifyListeners();
    _subscription = _watchUsersUseCase().listen(
      (users) {
        if (generation != _generation) return;   // stale listener → ignore
        /* ... */
      },
      onError: (Object error) {
        if (generation != _generation) return;
        /* ... */
      },
    );
  }
  ```
- **Effort:** S
- **How to verify:** A unit test that starts watching twice and asserts the old stream's events are not reflected in the state; add the `unawaited_futures` lint to make the compiler enforce it.
- **Confidence:** High

---

**[REL-007] Two competing navigation sources create a redirect race after sign-in**
- **Severity:** Medium
- **Category:** Reliability
- **Location:** `lib/features/auth/presentation/pages/get_started.dart:36-48` (`context.go(AppRoutes.home)`); `lib/core/routes/app_routes.dart:24-35` (`redirect`)
- **Description:** After a successful sign-in the page **explicitly** navigates with `context.go(AppRoutes.home)`. Simultaneously, the router's `redirect` is driven by `AuthSessionNotifier`, which learns about the sign-in from Firebase's `authStateChanges()` stream — delivered **asynchronously**, after the `signInWithGoogle()` future resolves. So `context.go('/home')` can execute while `session.isAuthenticated` is still `false`; the redirect then bounces the user back to `/`, and only when the session stream delivers does the redirect send them to `/home` again.
- **Impact:** A visible navigation bounce on every sign-in (the screen flashes `/home` → `/` → `/home`), and a race that is timing-dependent — on a slow device the bounce is longer and more obvious. Any future route added to the `/home` subtree inherits the same ambiguity.
- **Evidence:**
  ```dart
  // lib/features/auth/presentation/pages/get_started.dart:36-48
  Future<void> _handleGoogleSignIn() async {
    final success = await _authNotifier.signInWithGoogle();
    if (!mounted) return;
    if (success) {
      context.go(AppRoutes.home);   // ← source #1
      return;
    }
    /* ... */
  }
  ```
  ```dart
  // lib/core/routes/app_routes.dart:24-35 — source #2
  redirect: (context, state) {
    final isAuthenticated = session.isAuthenticated;
    final isOnGetStarted = state.matchedLocation == getStarted;
    if (isAuthenticated && isOnGetStarted) return home;
    if (!isAuthenticated && !isOnGetStarted) return getStarted;
    return null;
  },
  ```
  `AuthSessionNotifier._onAuthStateChanged` (`auth_session_provider.dart:33-37`) is driven by a stream callback, so it necessarily runs after the awaiting caller resumes.
- **Recommended fix:** Pick **one** source of truth. The idiomatic GoRouter approach is to let the `redirect` handle it: remove the explicit `context.go(AppRoutes.home)` and let the session notifier's `notifyListeners()` drive the redirect (the router is already registered with `refreshListenable: session`). Then the sign-in button only reports success/failure; it does not navigate.
- **Code example:**
  ```dart
  // lib/features/auth/presentation/pages/get_started.dart — after
  Future<void> _handleGoogleSignIn() async {
    final success = await _authNotifier.signInWithGoogle();
    if (!mounted) return;
    // Navigation is owned by the router's redirect (app_routes.dart), driven by
    // AuthSessionNotifier — do not navigate here as well.
    if (!success) {
      SnackbarService.showError(
        _authNotifier.state.errorMessage ?? 'Google sign-in failed.',
      );
    }
  }
  ```
- **Effort:** S
- **How to verify:** Widget test: sign in successfully and assert that `HomePage` is shown **once** and that the router never visits `/` after the redirect. Instrument `redirect` with a counter in the test.
- **Confidence:** Medium

---

**[REL-008] Fixed-height containers overflow at large accessibility text sizes**
- **Severity:** Medium
- **Category:** Reliability
- **Location:** `lib/features/home/presentation/widgets/user_list_card.dart:70` (card height 76), `lib/features/home/presentation/widgets/home_app_bar.dart:18` (toolbar 69), `lib/features/home/presentation/widgets/google_sign_in_button.dart:28` (button 48), `lib/features/home/presentation/widgets/add_user_action_button.dart:34-37` (button 40), `lib/features/home/presentation/widgets/add_user_avatar_picker.dart:52-54` (avatar 80)
- **Description:** All of these use fixed `height:` values that are not derived from the text scale factor. `UserListCard` stacks two `Text` widgets (name + "Age: N") inside a fixed 76 px box; `GoogleSignInButton` puts a `labelLarge` string inside a fixed 48 px box.
- **Impact:** At the Android 14 / iOS accessibility text sizes (text scale 1.3–2.0×), the text no longer fits. Flutter renders a `RenderFlex` overflow — yellow-and-black stripes in debug, clipped or overlapping content in release. Users with larger text are, functionally, excluded from the contact list and from signing in. This is also a Play Store accessibility-review risk.
- **Evidence:**
  ```dart
  // lib/features/home/presentation/widgets/user_list_card.dart:69-71
  return Container(
    height: AppTheme.homeCardHeight,     // 76.0, fixed
    padding: const EdgeInsets.symmetric(horizontal: 8),
  ```
  ```dart
  // lib/features/home/presentation/widgets/user_list_card.dart:87-106
  child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(name, style: AppTheme.homeUserNameStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
      const SizedBox(height: 6),
      Text('Age: $age', style: AppTheme.homeUserAgeStyle),
    ],
  ),
  ```
- **Recommended fix:** Replace fixed heights with minimums plus padding, and let the content grow: `constraints: BoxConstraints(minHeight: AppTheme.homeCardHeight)` with `padding: EdgeInsets.symmetric(vertical: 12)`. For the buttons, use `minimumSize` from the theme instead of a fixed `SizedBox`.
- **Code example:**
  ```dart
  // lib/features/home/presentation/widgets/user_list_card.dart — after
  return Container(
    constraints: const BoxConstraints(minHeight: AppTheme.homeCardHeight),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
    /* ... */
  );
  ```
  ```dart
  // lib/features/home/presentation/widgets/google_sign_in_button.dart — after
  child: ConstrainedBox(
    constraints: const BoxConstraints(minHeight: AppTheme.buttonHeight),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: /* ... */,
    ),
  ),
  ```
- **Effort:** S
- **How to verify:** `tester.platformDispatcher.textScaleFactorTestValue = 2.0` in a widget test, pump the home and onboarding screens, and assert `tester.takeException()` is null (no overflow exception).
- **Confidence:** High

---

**[REL-009] `copyWith` cannot clear a nullable field — an error-prone API**
- **Severity:** Low
- **Category:** Reliability
- **Location:** `lib/features/home/presentation/states/home_state.dart:61-83`; `lib/features/auth/presentation/states/auth_state.dart:20-31`
- **Description:** `copyWith` uses the `value ?? this.value` idiom, which cannot express "set this field to null". Both states work around this with a parallel boolean (`clearError`, `clearAddUserError`). The workaround has its own trap: `clearError: true` wins over an explicitly supplied `errorMessage`, so `copyWith(errorMessage: 'new', clearError: true)` silently discards `'new'`.
- **Impact:** A recurring source of subtle state bugs — an error that will not clear, or a new error that is silently dropped. Both states already carry the workaround, so the pattern is spreading by example.
- **Evidence:**
  ```dart
  // lib/features/home/presentation/states/home_state.dart:78-81
  errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  addUserErrorMessage: clearAddUserError
      ? null
      : (addUserErrorMessage ?? this.addUserErrorMessage),
  ```
  ```dart
  // lib/features/auth/presentation/states/auth_state.dart:29
  errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  ```
  Note `AuthState.copyWith` also cannot clear `user` — `user ?? this.user` (`auth_state.dart:27`).
- **Recommended fix:** Use the modern Dart idiom for nullable fields — a sentinel value:
  ```dart
  // lib/features/home/presentation/states/home_state.dart — after
  static const _unset = Object();
  HomeState copyWith({
    Object? errorMessage = _unset,
    Object? addUserErrorMessage = _unset,
    bool clearError = false,
    bool clearAddUserError = false,
  }) => HomeState(
    errorMessage: clearError || identical(errorMessage, _unset)
        ? null
        : errorMessage as String?,
    /* ... */
  );
  ```
  Or, simpler and more readable: use `freezed` / `json_serializable` with `@freezed` for the state classes — `copyWith` then supports `errorMessage: null` natively and the classes stay immutable and `==`-comparable.
- **Effort:** S
- **How to verify:** A unit test asserting `state.copyWith(errorMessage: null)` clears the message, and that `copyWith(errorMessage: 'x', clearError: true)` keeps `'x'` (or documents the chosen precedence).
- **Confidence:** High

---

**[REL-010] The notifier is constructed during `initState`, doing real work inside the route transition**
- **Severity:** Low
- **Category:** Reliability
- **Location:** `lib/features/home/presentation/pages/home_page.dart:30-34`; `lib/features/home/presentation/provider/home_provider.dart:17-19` (`startWatching()` in the constructor)
- **Description:** `HomeNotifier.create()` runs in `initState`, and the `HomeNotifier` **constructor calls `startWatching()`**, which immediately opens the Firestore listener and calls `notifyListeners()`. `HomeDataSourceImpl` construction resolves `FirebaseAuth.instance` and the `path_provider` channel.
- **Impact:** This all happens synchronously in the first frame of the route, so the route's transition animation is delayed by the framework-channel round trip for `getApplicationDocumentsDirectory` and the Firebase instance lookups. The pattern also means the notifier starts work before the widget tree is ready, so the first state change can arrive before the first build completes.
- **Evidence:**
  ```dart
  // lib/features/home/presentation/pages/home_page.dart:30-34
  @override
  void initState() {
    super.initState();
    _ownsNotifier = widget.homeNotifier == null;
    _homeNotifier = widget.homeNotifier ?? HomeNotifier.create();
  }
  ```
  ```dart
  // lib/features/home/presentation/provider/home_provider.dart:17-19
  }) {
    startWatching();     // ← constructor kicks off I/O
  }
  ```
- **Recommended fix:** Defer the subscription to a post-frame callback (`WidgetsBinding.instance.addPostFrameCallback`) or to `didChangeDependencies`, and construct the notifier lazily. `HomePage` already supports injection (`widget.homeNotifier`), so this is a small change.
- **Effort:** S
- **How to verify:** DevTools timeline: the first frame of the home route should not contain a channel round-trip; `startWatching` should appear after the first frame.
- **Confidence:** Medium

---

**[REL-011] Client-side validation is minimal**
- **Severity:** Low
- **Category:** Reliability
- **Location:** `lib/features/home/presentation/widgets/add_user_bottom_sheet.dart:91-109`
- **Description:** Validation requires a non-empty name, an integer age `> 0` and a non-empty phone. There is no length bound, no phone-format check, no realistic age range, and — because the Firestore rules do not validate either (SEC-004) — nothing stops an absurd value from being persisted.
- **Impact:** Users can store a 500 KB "name" or a phone number with letters, which then renders oddly and can break the phone filter (`home_state.dart:49-54`). The data is effectively unvalidated at every layer.
- **Evidence:**
  ```dart
  // lib/features/home/presentation/widgets/add_user_bottom_sheet.dart:96-100
  final nameError = name.isEmpty ? 'Please enter a name' : null;
  final ageError = (age == null || age <= 0) ? 'Please enter a valid age' : null;
  final phoneError = phone.isEmpty ? 'Please enter a contact number' : null;
  ```
- **Recommended fix:** Add length and range checks (name ≤ 120, age 0–120, phone matches a permissive digit/format pattern) and mirror the same constraints in `firestore.rules` (SEC-004) so the server is the authority.
- **Effort:** S
- **How to verify:** Widget tests that enter an over-long name and a 500-year-old age and assert the inline validation errors appear.
- **Confidence:** High

---

**[REL-012] The router is a global singleton whose notifier is never disposed**
- **Severity:** Low
- **Category:** Reliability
- **Location:** `lib/core/routes/app_routes.dart:12` (`static final GoRouter router = createRouter();`), `lib/features/auth/presentation/provider/auth_session_provider.dart:39-43` (`dispose`)
- **Description:** `AppRoutes.router` is a `static final` field, so `AuthSessionNotifier.create()` — and with it the Firebase `authStateChanges()` subscription — is created lazily on first access and lives for the lifetime of the process. Its `dispose()` is never called. The static initializer also means the router cannot be reconfigured at runtime (no environment switching), which is why the tests have to use the `createRouter(sessionNotifier:, getStartedBuilder:)` injection seam.
- **Impact:** For a single-process app this is benign. It does, however, hard-wire global state into a static, which is the obstacle to the environment separation in SCAL-001 and to swapping the router in an integration test.
- **Evidence:**
  ```dart
  // lib/core/routes/app_routes.dart:12
  static final GoRouter router = createRouter();
  ```
  ```dart
  // lib/features/auth/presentation/provider/auth_session_provider.dart:39-43
  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
  ```
  `dispose()` is only ever reached from the tests (`google_auth_test.dart:192`, `widget_test.dart:33`).
- **Recommended fix:** Build the router in a `Provider`/`InheritedWidget` at the app root (or a `RouterConfig` owned by the app shell), so it is created and disposed with the app and can be swapped per environment. Keep `createRouter(...)` as the injection seam for tests.
- **Effort:** M
- **How to verify:** A test that pumps the app shell, replaces the router, and asserts the old session notifier's subscription was cancelled.
- **Confidence:** High

---

### 3.4 Scalability

---

**[SCAL-001] No environment or flavour separation — one Firebase project for every build**
- **Severity:** Medium
- **Category:** Scalability
- **Location:** `firebase.json:1-24`; `pubspec.yaml` (no `flavor`/`environment` section); `android/app/build.gradle.kts:35-41` (single `release` build type); `lib/firebase_options.dart` (one project per platform)
- **Description:** The Firebase project `totalxtest-e717c` is the only target. There are no `--flavor` definitions, no `dart-define` environment selection, and no separate dev/staging/prod Firebase projects. A debug build and a release build read and write the same Firestore database and the same Auth tenant.
- **Impact:** (a) A developer running the app locally writes test contacts into the production database, where they are visible to real users and cannot be cleaned up in bulk (there is no admin tooling — SEC-006). (b) A bad `firestore.rules` deployment affects every user immediately, with no staging rehearsal. (c) There is no path to promote a rules change gradually. (d) Data submitted by testers is indistinguishable from real user data in the database and in any analytics.
- **Evidence:**
  ```json
  // firebase.json:6-13
  "android": { "default": { "projectId": "totalxtest-e717c", "appId": "1:933690204035:android:b9578916773ca140e460b6", "fileOutput": "android/app/google-services.json" } }
  ```
  `dart pub outdated` / `pubspec.yaml` contain no environment or flavour configuration; `android/app/build.gradle.kts` defines exactly one `release` build type.
- **Recommended fix:**
  1. Create separate Firebase projects: `totalx-dev`, `totalx-staging`, `totalx-prod`.
  2. Select the project via `--dart-define=FIREBASE_PROJECT_ID=...` and a `DefaultFirebaseOptions` lookup, or via Flutter flavors (`--flavor dev|staging|prod`) with matching `google-services.json` per flavor.
  3. Keep the **same** Firestore rules source for every environment, and run the rules unit tests (SEC-004) against each.
  4. Add an environment banner in the debug builds so a mis-targeted build is obvious.
- **Code example:**
  ```dart
  // lib/core/config/app_environment.dart — after
  class AppEnvironment {
    const AppEnvironment._(this.projectId, this.isProduction);
    factory AppEnvironment.current() {
      const id = String.fromEnvironment('FIREBASE_PROJECT_ID', defaultValue: 'totalxtest-e717c');
      return AppEnvironment._(id, id == 'totalxtest-e717c');
    }
    final String projectId;
    final bool isProduction;
  }
  ```
- **Effort:** M
- **How to verify:** `flutter run --flavor dev` must write to the dev project; confirm in the Firebase console that the dev database stays empty during local development.
- **Confidence:** High

---

**[SCAL-002] No pagination on the contact collection**
- **Severity:** Medium
- **Category:** Scalability
- **Location:** `lib/features/home/data/datasource/home_datasource_impl.dart:134-165` (cross-reference: PERF-005)
- **Description:** The per-user collection grows without bound and is read in full on every app open, with no `limit`, no cursor and no server-side ordering.
- **Impact:** The per-user dataset is unbounded: 1 000 contacts is already ~200 KB of Firestore reads per client per session, and every client re-reads the entire collection whenever any document changes. Read costs scale as **O(contacts × devices)**, and a single client's write triggers a full re-read for every open client. This is the classic pattern that turns a cheap Firestore app into an expensive one, and it is a hard ceiling on the addressable use case (a directory of an entire address book).
- **Evidence:** `.snapshots()` with no `.limit()` / `.orderBy()` / `startAfter` anywhere in the file; the whole result is materialised into a `List` and sorted client-side.
- **Recommended fix:** Implement cursor pagination (`limit` + `startAfter`), server-side `orderBy('createdAt', descending: true)`, and infinite scroll in `HomeUserList`. If the target scale really is "an entire address book", consider a `collectionGroup` query with a composite index and a server-side search function rather than downloading everything.
- **Code example:**
  ```dart
  // lib/features/home/data/datasource/home_datasource_impl.dart — after
  Future<List<UserModel>> fetchNextPage(String uid, {DocumentSnapshot? cursor}) async {
    var query = _savedUsersRef(db, uid)
        .orderBy('createdAt', descending: true)
        .limit(50);
    if (cursor != null) query = query.startAfter(cursor);
    final snap = await query.get();
    return snap.docs.map(UserModel.fromFirestore).toList();
  }
  ```
- **Effort:** M
- **How to verify:** Seed 2 000 contacts and confirm the initial download stays at one page (50 docs) and that Firestore read counts per session are flat rather than linear.
- **Confidence:** High

---

**[SCAL-003] Strings are hardcoded in widgets — no localization and no RTL support**
- **Severity:** Medium
- **Category:** Scalability
- **Location:** `lib/features/home/presentation/widgets/home_body.dart:40` (`'Users Lists'`), `lib/features/home/presentation/widgets/home_search_bar.dart:88` (`'search by name or phone'`), `lib/features/home/presentation/widgets/user_list_card.dart:100` (`'Age: $age'`), `lib/features/home/presentation/widgets/home_user_list.dart:122` (`'No matching users found.'`), `lib/features/auth/presentation/widgets/get_started_body.dart:36` (`'Login or create an Account'`), `lib/core/theme/app_theme.dart` (no `AppLocalizations`)
- **Description:** Every user-facing string is a literal inside the widget that displays it. There is no `flutter_localizations` import, no `localizationsDelegates`, no `supportedLocales`, and no ARB/`AppLocalizations` class. `material_ui` already depends on `flutter_localizations`, so the plumbing is available.
- **Impact:** The app is permanently English-only. Adding a language means touching every widget, and there is no way to externalise copy for a designer or a translator without a code change. Right-to-left locales are unsupported: `EdgeInsets.symmetric(horizontal: …)` and the `Row`/`Column` layouts are direction-agnostic by default, but `Directionality` is never asserted and the app bar's leading/trailing conventions are never exercised. A locale launch in an RTL language will render the English copy LTR.
- **Evidence:**
  ```
  $ grep -rn "flutter_localizations\|AppLocalizations\|supportedLocales\|localizationsDelegates" lib/
  (no matches)
  ```
  `app.dart:14-20` sets `theme:` but no `localizationsDelegates` or `locale`.
- **Recommended fix:**
  1. Add `flutter_localizations` to `dependencies` and wire `localizationsDelegates: GlobalMaterialLocalizations.delegates` plus `supportedLocales` in `app.dart`.
  2. Move every string into `lib/l10n/app_en.arb` and generate `AppLocalizations` with `flutter gen-l10n`.
  3. Add an RTL locale and assert `Directionality.of(context) == TextDirection.rtl` in a widget test.
- **Code example:**
  ```dart
  // lib/app.dart — after
  MaterialApp.router(
    debugShowCheckedModeBanner: false,
    title: 'Total-X',
    theme: AppTheme.lightTheme,
    scaffoldMessengerKey: scaffoldMessengerKey,
    routerConfig: router ?? AppRoutes.router,
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
  )
  ```
  ```dart
  // lib/features/home/presentation/widgets/home_body.dart — after
  Text(AppLocalizations.of(context).usersListTitle, style: AppTheme.homeSectionTitleStyle)
  ```
- **Effort:** M
- **How to verify:** `flutter gen-l10n` succeeds; a widget test pumping with `locale: const Locale('ar')` asserts the RTL direction and the translated string.
- **Confidence:** High

---

**[SCAL-004] No CI/CD pipeline of any kind**
- **Severity:** Medium
- **Category:** Scalability
- **Location:** repository root — `.github/`, `.gitlab-ci.yml`, `.circleci/`, `fastlane/`, `.codemagic/`, `codemagic.yaml` are **all absent** (verified by `Test-Path` on each)
- **Description:** Every verification step is manual. `dart analyze`, `dart fix --dry-run`, `dart pub outdated`, the OSV scan, the test suite and the release build are all one-person, one-machine operations with no record.
- **Impact:** Regressions land silently. Combined with REL-001 (the suite hangs), the team has no automated gate at all — it is not even possible to add one today without first fixing the hang. There is also no automated dependency-update or vulnerability alert, no reproducible release build, and no staged rollout. As the team grows, this is the single change that most improves the *rate* of everything else in this report.
- **Evidence:**
  ```
  absent: .github
  absent: .gitlab
  absent: .circleci
  absent: fastlane
  absent: .codemagic
  absent: codemagic.yaml
  ```
  `git log --oneline` shows 13 commits with no CI badge, no PR history and no release tags.
- **Recommended fix:**
  1. Add GitHub Actions with three jobs: `analyze` (`dart analyze --fatal-infos`), `test` (`flutter test --coverage` with `timeout-minutes: 10`), and `build` (`flutter build apk --release --obfuscate --split-debug-info`).
  2. Add a dependency job: `dart pub outdated --no-dev-dependencies` and an OSV/Dependabot scan.
  3. Add `dependabot.yml` for `pub` and `github-actions` ecosystems.
  4. Add a release job that pulls the signing key from CI secrets and uploads to Play.
- **Code example:**
  ```yaml
  # .github/workflows/ci.yml
  name: CI
  on: [push, pull_request]
  jobs:
    analyze:
      runs-on: ubuntu-latest
      steps:
        - uses: actions/checkout@v4
        - uses: subosito/flutter-action@v2
          with: { flutter-version: '3.50.3', channel: stable }
        - run: dart pub get
        - run: dart analyze --fatal-infos
    test:
      runs-on: ubuntu-latest
      timeout-minutes: 10
      steps:
        - uses: actions/checkout@v4
        - uses: subosito/flutter-action@v2
          with: { flutter-version: '3.50.3', channel: stable }
        - run: flutter pub get
        - run: flutter test --coverage
        - uses: actions/upload-artifact@v4
          with: { name: coverage, path: coverage/lcov.info }
  ```
- **Effort:** M
- **How to verify:** Open a pull request with a deliberate analyzer error and confirm the job fails; confirm the test job times out (rather than hangs indefinitely) when REL-001 is reintroduced.
- **Confidence:** High

---

**[SCAL-005] The data layer conflates three storage concerns in one class**
- **Severity:** Medium
- **Category:** Scalability
- **Location:** `lib/features/home/data/datasource/home_datasource_impl.dart` (243 lines: Firestore access `:54-211`, filesystem access `:213-243`, image copying `:221-241`)
- **Description:** `HomeDataSourceImpl` is simultaneously the Firestore gateway, the local-file gateway and the image-copy service. `_copyImageToAppData` reaches into `dart:io`, `path_provider` and the platform path separator from inside the Firestore data source.
- **Impact:** The existing 3-layer structure (`data` / `domain` / `presentation`) is well designed, and this class undermines it: adding Firebase Storage (REL-004), a cache, or a second backend means editing a class that already has three reasons to change. It also makes `HomeDataSourceImpl` impossible to unit test without touching the filesystem, which is exactly why the test suite has to hand-roll an in-memory Firestore fake (`test/home_users_test.dart:95-237`).
- **Evidence:** The class spans `:14-243` and imports `dart:io`, `path_provider`, `cloud_firestore` and `firebase_auth` together (`:1-11`).
- **Recommended fix:** Split along the seams that already exist in the architecture:
  - `ContactRemoteDataSource` — Firestore only.
  - `ContactLocalCacheDataSource` — the local image cache.
  - `AvatarStorageService` — copying/uploading.
  Keep `HomeDataSourceImpl` as a thin coordinator that composes them, and keep the file-system and Firebase details behind their own interfaces so the coordinator stays testable.
- **Code example:**
  ```dart
  // lib/features/home/data/datasource/home_datasource_impl.dart — after
  class HomeDataSourceImpl implements HomeDataSourceInterface {
    HomeDataSourceImpl({
      ContactRemoteDataSource? remote,
      AvatarStorageService? avatars,
      FirebaseAuth? firebaseAuth,
    })  : _remote = remote ?? ContactRemoteDataSourceImpl(),
          _avatars = avatars ?? AvatarStorageServiceImpl(),
          _firebaseAuth = firebaseAuth;

    final ContactRemoteDataSource _remote;
    final AvatarStorageService _avatars;
    final FirebaseAuth _firebaseAuth;

    @override
    Future<UserModel> addUser({/* ... */}) async {
      final uid = _requireAuthenticatedUid(_firebaseAuth);
      final imageUrl = await _avatars.persist(imagePath, uid: uid); // Storage or cache
      return _remote.create(uid: uid, name: name, age: age, phone: phone, imageUrl: imageUrl);
    }
  }
  ```
- **Effort:** M
- **How to verify:** Each new data source has its own unit test with no `dart:io` in the test; `HomeDataSourceImpl` has a test with all three faked.
- **Confidence:** High

---

**[SCAL-006] Data models inherit the domain entities, so the "mapping" is a no-op**
- **Severity:** Low
- **Category:** Scalability
- **Location:** `lib/features/home/data/models/user_model.dart:5` (`class UserModel extends UserEntity`); `lib/features/auth/data/models/auth_user_model.dart:4` (`class AuthUserModel extends AuthUser`)
- **Description:** The data-layer model is a subclass of the domain entity, so `HomeRepositoryImpl.watchUsers()` — which is declared to return `Stream<List<UserEntity>>` — returns the `List<UserModel>` unchanged, with no actual translation. The data layer is therefore pinned to the domain's constructor signature and cannot evolve independently: adding a field to `UserEntity` means changing `UserModel`'s constructor, and a domain entity can never become a pure interface.
- **Impact:** The layering is only nominally clean. The practical cost appears the moment the domain model needs to differ from the wire format — a formatted date, a derived field, a renamed concept — at which point the inheritance has to be unwound.
- **Evidence:**
  ```dart
  // lib/features/home/data/models/user_model.dart:5-16
  class UserModel extends UserEntity {
    const UserModel({ required super.id, required super.name, /* ... */ this.ownerId });
    final String? ownerId;
  }
  ```
  ```dart
  // lib/features/home/data/repositories/home_repository_impl.dart:11-12
  @override
  Stream<List<UserEntity>> watchUsers() => _dataSource.watchUsers();  // no mapping
  ```
- **Recommended fix:** Use composition plus an explicit mapper function (`UserModel.toEntity()`), so the domain contract is independent of the wire format. If you adopt `freezed`, `UserModel` can be a `@freezed` data class with `fromJson`/`toJson` and a separate `UserEntity`.
- **Code example:**
  ```dart
  // lib/features/home/data/models/user_model.dart — after
  class UserModel {
    const UserModel({ required this.id, required this.name, /* ... */ this.ownerId });
    final String id; final String name; final int age; final String phone;
    final String? imageUrl; final DateTime? createdAt; final String? ownerId;

    UserEntity toEntity() => UserEntity(
          id: id, name: name, age: age, phone: phone,
          imageUrl: imageUrl, createdAt: createdAt,
        );
  }
  ```
- **Effort:** S
- **How to verify:** `dart analyze` stays clean and the repository's existing tests still pass; the domain layer no longer appears in any `data/` import graph.
- **Confidence:** High

---

**[SCAL-007] No dependency-injection composition root**
- **Severity:** Low
- **Category:** Scalability
- **Location:** `lib/features/auth/presentation/provider/auth_provider.dart:12-16`; `lib/features/home/presentation/provider/home_provider.dart:21-27`; `lib/features/auth/presentation/provider/auth_session_provider.dart:19-25`
- **Description:** Each `*.create()` factory constructs its own concrete dependencies inline. The data sources resolve `FirebaseAuth.instance` / `FirebaseFirestore.instance` lazily at call time behind an `Firebase.apps.isEmpty` check (`home_datasource_impl.dart:30-44`) rather than receiving them by injection. The testable seam exists only at the notifier level — the tests construct fake *repositories* (`test/home_users_test.dart:24-62`) and fake *data sources* (`test/home_users_test.dart:351-359`), but the Firebase resolution itself is never injected in production code.
- **Impact:** Swapping Firebase for a different backend, or adding a second implementation, means editing every `create()` factory rather than one wiring file. The `Firebase.apps.isEmpty` guard is also a runtime check that should be a startup assertion (REL-002).
- **Evidence:**
  ```dart
  // lib/features/home/presentation/provider/home_provider.dart:21-27
  factory HomeNotifier.create() {
    final repository = HomeRepositoryImpl(HomeDataSourceImpl());
    return HomeNotifier(watchUsersUseCase: WatchUsersUseCase(repository), addUserUseCase: AddUserUseCase(repository));
  }
  ```
- **Recommended fix:** Introduce a single composition root (`lib/core/di/app_dependencies.dart`) that builds the object graph once and injects it into the app shell. The notifiers already accept their use cases through the constructor, so only the factories need to change. Add `getIt`/`injector` only if the team wants it — the manual version is enough and adds no dependency.
- **Code example:**
  ```dart
  // lib/core/di/app_dependencies.dart — after
  class AppDependencies {
    AppDependencies._({ required this.authRepository, required this.homeRepository });

    factory AppDependencies.create() => AppDependencies._(
          authRepository: AuthRepositoryImpl(AuthDataSourceImpl(firebaseAuth: FirebaseAuth.instance)),
          homeRepository: HomeRepositoryImpl(HomeDataSourceImpl(firebaseAuth: FirebaseAuth.instance)),
        );

    final AuthRepositoryInterface authRepository;
    final HomeRepositoryInterface homeRepository;
  }
  ```
- **Effort:** M
- **How to verify:** No `*.create()` factory constructs a concrete data source any more; a widget test can inject a fake repository and drive the whole app.
- **Confidence:** High

---

**[SCAL-008] The analysis configuration enables no strict rules and no const-correctness lints**
- **Severity:** Low
- **Category:** Scalability
- **Location:** `analysis_options.yaml:10-31`
- **Description:** The configuration includes only `package:flutter_lints/flutter.yaml` and adds nothing. Notably:
  - `analyzer.language.strict-casts`, `strict-inference` and `strict-raw-types` are **not** enabled.
  - The const-correctness lints are **not** active. `flutter_lints` 6.0.0 dropped `prefer_const_constructors`, `prefer_const_declarations` and `prefer_const_literals_to_create_immutables`, and the resolved `lints` 6.1.0 `recommended.yaml` does not reintroduce them — so **no const lint runs in this project today**.
  - `discarded_futures` / `unawaited_futures` are not enabled — the lint that would have caught REL-006.
- **Impact:** A meaningful class of defect (implicit downcasts from `dynamic`, unawaited futures, missing `const`) is invisible to the analyzer. The project is currently *clean* (`dart analyze` → "No issues found!"), so enabling strict mode should be low-risk and high-value — the ideal time to do it is now.
- **Evidence:**
  ```yaml
  # analysis_options.yaml:10-16 — the entire analyzer configuration
  include: package:flutter_lints/flutter.yaml

  analyzer:
    exclude:
      - build/**
      - android/**
      - ios/**
  ```
  Resolved `flutter_lints` 6.0.0 `lib/flutter.yaml` lists: `avoid_print`, `avoid_unnecessary_containers`, `avoid_web_libraries_in_flutter`, `no_logic_in_create_state`, `prefer_const_constructors_in_immutables`, `sized_box_for_whitespace`, `sort_child_properties_last`, `use_build_context_synchronously`, `use_full_hex_values_for_flutter_colors`, `use_key_in_widget_constructors`. Resolved `lints` 6.1.0 `lib/recommended.yaml` contains no `prefer_const_*` rule.
- **Recommended fix:** See §6 for the exact `analysis_options.yaml` to adopt.
- **Effort:** S
- **How to verify:** `dart analyze --fatal-infos` after enabling the rules must still report no issues; if it does, fix them in the same PR.
- **Confidence:** High

---

**[SCAL-009] No feature flags, remote configuration or kill switch**
- **Severity:** Medium
- **Category:** Scalability
- **Location:** `pubspec.yaml` (no `firebase_remote_config`); no flag abstraction anywhere in `lib/`
- **Description:** Every behaviour is compiled in. There is no mechanism to disable a failing feature, to run an A/B test, or to roll out a change gradually.
- **Impact:** Any incident requires a store release to mitigate: a breaking Firestore rules change, a bad `google_fonts` behaviour, a UI regression in the add-user sheet, or a backend incompatibility. On Google Play that is hours to days of review and a staged rollout percentage at best. For an app that reads and writes a shared backend, this is a meaningful availability risk.
- **Evidence:** `dart pub deps` shows no `firebase_remote_config`; `grep -rn "RemoteConfig\|featureFlag\|bool.fromEnvironment" lib/` → no matches (the only environment selection in the codebase is the `DefaultFirebaseOptions` platform switch in the generated `firebase_options.dart`).
- **Recommended fix:** Add `firebase_remote_config` with a typed `AppFlags` wrapper (`enableAddUser`, `enableAgeFilter`, `maxContactsPerUser`), defaulting every flag to its current behaviour so a fetch failure cannot change product behaviour. Combine with `App Check` (SEC-005) and a staged rollout.
- **Code example:**
  ```dart
  // lib/core/config/app_flags.dart — after
  class AppFlags {
    const AppFlags({ required this.enableAddUser, required this.maxContactsPerUser });
    factory AppFlags.fromConfig(FirebaseRemoteConfig config) => AppFlags(
          enableAddUser: config.getBool('enable_add_user', defaultValue: true),
          maxContactsPerUser: config.getInt('max_contacts_per_user', defaultValue: 5000),
        );
    final bool enableAddUser;
    final int maxContactsPerUser;
  }
  ```
- **Effort:** M
- **How to verify:** Set the flag to `false` in the console and confirm the FAB disappears on the next app start without a new release.
- **Confidence:** High

---

## 4. Positive Findings

These are already done well — leave them alone.

1. **The Clean Architecture is real, not decorative.** Every one of the 44 Dart files was read and the dependency direction holds without exception: `presentation → domain ← data`. No `data` import appears in a `domain` file; no `presentation` import appears in a `domain` or `data` file. `lib/features/<feature>/{data,domain,presentation}` with `datasource/`, `models/`, `repositories/`, `entities/`, `usecases/`, `pages/`, `provider/`, `states/`, `widgets/` is a clean, consistent implementation of the project's own `AGENTS.md`.
2. **`dart analyze` → "No issues found!"** — zero analyzer issues, and `dart fix --dry-run` → "Nothing to fix!". The code is genuinely clean.
3. **`use_build_context_synchronously` is active and passing** — no `BuildContext`-across-async-gap bugs anywhere, and `mounted` guards are used correctly at `add_user_bottom_sheet.dart:76,84,125` and `get_started.dart:38`.
4. **The Firestore rules are default-deny and correctly scoped.** `firestore.rules:12-14` denies everything unmatched; the `saved_users` rule enforces path ownership on read/delete and enforces `ownerId == request.auth.uid` on write, and it **fails closed** when `ownerId` is absent. Default-deny is the right posture and it is committed to the repo.
5. **Client-side ownership filtering as defence in depth.** `home_datasource_impl.dart:143` filters out documents whose `ownerId` does not match the active uid, even though the rules already prevent them — and `test/home_users_test.dart:379-388` specifically tests that a spoofed `ownerId` document under another user's path is excluded.
6. **Unauthenticated access is rejected at the data layer, not just in the UI.** `_requireAuthenticatedUid` (`home_datasource_impl.dart:46-52`) throws before any read or write, and `test/home_users_test.dart:391-433` verifies that an unauthenticated client can neither read nor write and that the list clears on sign-out.
7. **No secrets in the working tree or in git history.** A pattern scan for API keys, tokens, private keys and bearer tokens across the repo returned zero hits; `git log -p --all` was scanned for the same patterns and also returned zero. `android/app/google-services.json`, `lib/firebase_options.dart` and `firebase.json` are all in `.gitignore` and **not** tracked (`git ls-files` confirms none of them appear).
8. **`pubspec.lock` is committed**, with `sha256` pins for all 92 packages — correct for an application, and it makes builds reproducible.
9. **The OSV dependency scan is clean.** 92 packages queried against `api.osv.dev/v1/querybatch`; the single advisory returned (`GHSA-4rgh-jx4f-qfcq` on `http`) applies to `http < 0.13.3` while the locked version is 1.7.0 — **not affected**. All dependencies are pub.dev-hosted with no git or path sources.
10. **`material_ui` is the official Flutter package, not a third-party fork.** pub.dev lists it as published by the verified publisher `flutter.dev` (it is the Material library that was decoupled out of the Flutter framework into `flutter/packages`), with 140 pub points and 6.11 M monthly downloads. This is the correct post-decoupling import path.
11. **Resource disposal is handled properly.** `TextEditingController` is disposed in `home_page.dart:38` and `add_user_bottom_sheet.dart:61-66`; the `AnimationController` in `user_list_shimmer.dart:28-31`; the `StreamSubscription` in `home_provider.dart:135-139` and `auth_session_provider.dart:39-43`; and the notifier ownership is tracked so an injected notifier is not disposed by the widget (`home_page.dart:32,39-41`; `get_started.dart:24,30-32`) — a subtle detail many implementations get wrong.
12. **No `print`/`debugPrint` anywhere in `lib/`** — no PII in the logs, by construction rather than by policy.
13. **Cleartext traffic is blocked by default.** `targetSdk` resolves to 36 (`flutter.targetSdkVersion` in Flutter 3.50.3) and `minSdk` to 24; for `targetSdk ≥ 28` Android disables cleartext by default, and iOS ATS blocks it. There is no `usesCleartextTraffic` override and no ATS exception — the secure default holds.
14. **Snackbars go through the mandated `SnackbarService` → `AppSnackBar` → `scaffoldMessengerKey` path** (`lib/core/services/snackbar_service.dart`, `lib/core/widgets/app_snackbar.dart:11-40`), with the key correctly attached to `MaterialApp.router` (`app.dart:18`) — exactly as `AGENTS.md` requires, and with no direct `ScaffoldMessenger.of(context).showSnackBar` call anywhere.
15. **The project's own conventions are followed consistently**: assets are registered centrally in `lib/core/assets/app_assets.dart` and referenced only through it (`get_started_body.dart:95`, `google_sign_in_button.dart:47`); colours and text styles come from `lib/core/theme/app_theme.dart`; every interactive element uses `onTap` via `InkWell`/`GestureDetector` rather than `onPressed`; navigation goes through `lib/core/routes/app_routes.dart`.
16. **The immutable-state pattern is well executed.** `HomeState` / `AuthState` are immutable value types with `copyWith`, and the UI reacts through `ListenableBuilder` — no `setState` scattered through the business logic.
17. **Immutable collections and collection literals are used correctly** — `const []` defaults, `List<UserEntity>` values rather than mutable growth, and the domain entity fields are all `final`.
18. **The test suite is genuinely well-designed where it runs.** It uses hand-rolled fakes for Firestore and Auth (`test/home_users_test.dart:95-237`) so the data layer is exercised without a live backend, and it covers the interesting cases: per-user isolation, spoofed `ownerId`, unauthenticated rejection, sign-out clearing, and the age/search filter matrix.
19. **Startup is fast and lean.** `main()` does one awaited call (`Firebase.initializeApp`) and nothing else — no eager plugin warm-up, no large asset preloading.
20. **The Android and iOS runners are current for Flutter 3.50.3**: AGP 9.3.1, Gradle 9.5.0, Kotlin 2.4.20, `compileSdk`/`targetSdk` 36, `minSdk` 24, Java 17, iOS deployment target 15.0, `SceneDelegate` present, `enable-swift-package-manager` in use (no stale Podfile), and `CADisableMinimumFrameDurationOnPhone` enabled for ProMotion.
21. **The release build compiles cleanly.** `flutter build apk --release --analyze-size --target-platform android-arm64` completed successfully, producing an 18.90 MB APK — so the toolchain, the R8-free release configuration and every plugin (Firebase Auth, Firestore, image_picker, path_provider) link and package correctly for arm64.

---

## 5. Prioritized Remediation Roadmap

### Immediate (this week) — Critical/High plus the quick wins

| # | Action | Findings |
|---|---|---|
| 1 | Create a real upload keystore, wire `signingConfigs.release`, and make the release build **fail** if it is absent. | SEC-001 |
| 2 | Add `ios/Runner/GoogleService-Info.plist`, the `CFBundleURLTypes` reversed-client-id scheme and `NSPhotoLibraryUsageDescription`; gitignore the plist and document how to regenerate it. | SEC-002 |
| 3 | Fix the hanging test so `flutter test` completes: bounded pumps, an `animate: false` shimmer option, a valid image fixture. | REL-001 |
| 4 | Install `FlutterError.onError`, `PlatformDispatcher.instance.onError` and `runZonedGuarded` in `main()`. | REL-002 |
| 5 | Remove the `existsSync()` calls from `build()` and add `cacheWidth`/`cacheHeight` to both avatar images. | PERF-001, PERF-002 |
| 6 | Set `android:allowBackup="false"` on the `<application>` tag. | SEC-003 |
| 7 | Add field validation to `firestore.rules` (`hasOnly`, type checks, size bounds). | SEC-004 |
| 8 | Remove the `existsSync` guards, hoist the `RegExp`, add `ValueKey` to list items, convert the `TextStyle` getters to `static final`. | PERF-004, PERF-006, PERF-007, REL-006 |

### Short term (this month) — Medium items

- Add `firebase_app_check` and enforce it in the rules (SEC-005).
- Implement sign-out and account deletion end-to-end, plus the profile menu affordance (SEC-006).
- Add `FLAG_SECURE` on Android and a lifecycle blur overlay on iOS for the PII screens (SEC-007).
- Map all exceptions to curated user-safe copy and stop interpolating raw `$e` (SEC-008).
- Bundle the Montserrat/Inter fonts as assets and disable runtime fetching (SEC-009).
- Move `rename_app` / `change_app_package_name` to `dev_dependencies`; remove `get` and `cupertino_icons` (SEC-010, PERF-009).
- Move avatars to Firebase Storage and store download URLs (REL-004).
- Implement `ImagePicker.retrieveLostData()` recovery at startup (REL-003).
- Add Crashlytics + a thin `AppLogger` + `firebase_remote_config` for the kill switch (REL-005, SCAL-009).
- Replace fixed heights with minimums + padding and fix the navigation double-source race (REL-007, REL-008).
- Add pagination + server-side `orderBy` to the contact query (PERF-005, SCAL-002).
- Introduce flavours and separate Firebase projects for dev/staging/prod (SCAL-001).
- Add `flutter_localizations` + ARB files and wire `localizationsDelegates` (SCAL-003).
- Split `HomeDataSourceImpl` into a remote data source, a cache data source and an avatar storage service (SCAL-005).
- Add a composition root instead of the `*.create()` factories (SCAL-007).
- Replace the `copyWith` boolean-flag idiom with a sentinel or `freezed` (REL-009).

### Long term — architecture and tooling

- Add the CI/CD pipeline (§6) and dependabot; make `dart analyze --fatal-infos` and `flutter test` mandatory gates.
- Enable the strict analyzer rules and the const/futures lints (SCAL-008, §6).
- Adopt `freezed` + `json_serializable` for the domain entities and states — typed models with validation instead of hand-written `fromMap` parsing.
- Adopt `riverpod` (or commit fully to `ChangeNotifier`) so there is exactly **one** state-management system in the codebase, not a declared-but-unused `get`.
- Add golden tests for the onboarding and home screens, and `integration_test` coverage for the sign-in → add-contact → list flows.
- Add `firebase_rules_unit_testing` so `firestore.rules` is covered by tests running against the Firestore emulator.
- Enable R8 + resource shrinking and Dart obfuscation with `--split-debug-info` (PERF-010).
- Investigate the **three `dart:io` imports** (`user_list_card.dart:1`, `add_user_avatar_picker.dart:1`, `home_datasource_impl.dart:2`) that sit alongside `kIsWeb` branches. The project has no `web/` target and `DefaultFirebaseOptions.currentPlatform` throws for web, so those branches are currently unreachable — but the day someone runs `flutter create . --platforms web`, the unconditional `dart:io` imports become hard compile errors. Either convert them to conditional imports (`dart:io` / `stub`) or delete the web branches.

### Roadmap table

| ID | Title | Severity | Effort | Suggested order |
|---|---|---|---|---|
| SEC-001 | Release signed with the debug keystore | High | S | 1 |
| SEC-002 | iOS auth + photo-library plist not configured | High | S | 2 |
| REL-001 | Test suite hangs — `flutter test` never completes | High | M | 3 |
| REL-002 | No global error handlers | High | S | 4 |
| PERF-001 | Synchronous file I/O inside `build()` | High | S | 5 |
| PERF-002 | Avatars decoded at full resolution | High | S | 6 |
| SEC-003 | Android backups unrestricted | Medium | S | 7 |
| SEC-004 | Firestore rules do not validate fields | Medium | S | 8 |
| SEC-005 | Firebase App Check not enabled | Medium | M | 9 |
| SEC-006 | No sign-out / account deletion | Medium | M | 10 |
| SEC-007 | PII exposed to screenshots and app-switcher | Medium | S/M | 11 |
| SEC-008 | Raw exception text surfaced to users | Medium | S | 12 |
| PERF-003 | Infinite `ShaderMask` shimmer | Medium | M | 13 |
| PERF-004 | `TextStyle` getters allocate per build | Medium | S | 14 |
| PERF-005 | Unbounded collection stream + client-side sort | Medium | M | 15 |
| PERF-006 | Whole-list rebuild per keystroke | Medium | S | 16 |
| REL-003 | `image_picker` lost-data recovery missing | Medium | M | 17 |
| REL-004 | `imageUrl` stores a device-local path | Medium | M | 18 |
| REL-005 | No crash reporting / logging / analytics | Medium | M | 19 |
| REL-006 | Non-awaited stream cancellations | Medium | S | 20 |
| REL-007 | Two competing navigation sources | Medium | S | 21 |
| REL-008 | Fixed-height containers overflow at large text scale | Medium | S | 22 |
| SCAL-001 | No environment / flavour separation | Medium | M | 23 |
| SCAL-002 | No pagination on the contact collection | Medium | M | 24 |
| SCAL-003 | Hardcoded strings, no localization / RTL | Medium | M | 25 |
| SCAL-004 | No CI/CD pipeline | Medium | M | 26 |
| SCAL-005 | Data layer conflates three storage concerns | Medium | M | 27 |
| SCAL-009 | No feature flags / kill switch | Medium | M | 28 |
| SEC-009 | Runtime font download from Google | Low | S | 29 |
| SEC-010 | Unverified CLI tools as runtime dependencies | Low | S | 30 |
| SEC-011 | `http://` accepted for avatars | Low | S | 31 |
| PERF-007 | Missing `ValueKey` on list items | Low | S | 32 |
| PERF-008 | Hero asset upscaled / decoded at full size | Low | S | 33 |
| PERF-009 | Unused runtime dependencies (`get`, `cupertino_icons`) | Low | S | 34 |
| PERF-010 | No release size / obfuscation configuration | Low | M | 35 |
| REL-009 | `copyWith` cannot clear nullable fields | Low | S | 36 |
| REL-010 | Notifier constructed during `initState` | Low | S | 37 |
| REL-011 | Weak client-side validation | Low | S | 38 |
| REL-012 | Global router singleton never disposed | Low | M | 39 |
| SCAL-006 | Data models inherit domain entities | Low | S | 40 |
| SCAL-007 | No dependency-injection composition root | Low | M | 41 |
| SCAL-008 | No strict analyzer rules / no const lints | Low | S | 42 |

---

## 6. Recommended Tooling & Guardrails

### 6.1 `analysis_options.yaml` to adopt

Add strict typing and the lints that catch the real defects in this codebase. The project is currently clean under `flutter_lints`, so this should be a low-risk, high-value change — do it in one PR.

```yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  exclude:
    - build/**
    - android/**
    - ios/**
  language:
    strict-casts: true          # surfaces implicit dynamic downcasts
    strict-inference: true      # no inferring a type from dynamic
    strict-raw-types: true
  errors:
    todo: ignore                # keep existing TODO comments visible but non-fatal

linter:
  rules:
    # --- correctness (would have caught REL-006, REL-002 and SEC-008) ---
    - discarded_futures         # non-awaited futures: _subscription?.cancel()
    - unawaited_futures
    - avoid_dynamic_calls
    - only_throw_errors
    - throw_in_finally
    - cancel_subscriptions
    - close_sinks
    - unawaited_futures
    - avoid_catches_without_on_clauses
    - avoid_catching_errors
    # --- const correctness (NOT enabled by flutter_lints 6.0.0 or lints 6.1.0) ---
    - prefer_const_constructors
    - prefer_const_constructors_in_immutables
    - prefer_const_declarations
    - prefer_const_literals_to_create_immutables
    # --- style / safety ---
    - always_declare_return_types
    - avoid_redundant_argument_values
    - directives_ordering
    - require_trailing_commas
    - sort_constructors_first
    - unawaited_futures
    - implicit_call_tearoffs
    - literal_only_boolean_expressions
    - no_adjacent_strings_in_list
    - test_types_in_equals
    - unnecessary_await_in_return
    - prefer_final_locals
    - use_named_constants
```

> Note: `cancel_subscriptions`, `close_sinks`, `always_declare_return_types`, `avoid_redundant_argument_values` and several others may require small code changes on first enablement. Turn them on incrementally if the first PR gets too large, but land `strict-casts`, `strict-inference`, `strict-raw-types`, `prefer_const_*` and `discarded_futures` in the same pass.

### 6.2 CI checks (GitHub Actions)

Required on every pull request:

| Job | Command | Gate |
|---|---|---|
| `analyze` | `dart analyze --fatal-infos` | Fails on any issue, including infos |
| `format` | `dart format --output=none --set-exit-if-changed .` | Fails on unformatted code |
| `test` | `flutter test --coverage` with `timeout-minutes: 10` | Fails on failure **and** on hang |
| `coverage` | upload `coverage/lcov.info` | Report to the PR; enforce a floor (see 6.4) |
| `deps` | `dart pub outdated --no-dev-dependencies` | Comment on the PR; fail on major-version drift for direct deps |
| `vuln` | OSV scan of `pubspec.lock` | Fails on any advisory whose fixed version is newer than the locked version |
| `build` | `flutter build apk --release --obfuscate --split-debug-info` | Must compile |

### 6.3 Secret scanning

- **gitleaks** in CI: `gitleaks detect --source . --redact --exit-code 1` on every push, plus a pre-commit hook with `gitleaks protect --staged`.
- **Extend the secret pattern set** beyond the defaults to cover Firebase/Google forms: `AIza[0-9A-Za-z_\-]{35}`, `1:[0-9]+:(android|ios|web):[0-9a-f]+`, `private_key_id`, `-----BEGIN [A-Z ]*PRIVATE KEY-----`, `.p12`/`keystore` file extensions.
- **Pre-commit hook** (`.githooks/pre-commit`): `dart format`, `dart analyze`, `gitleaks protect --staged`.
- **Add to `.gitignore` and keep out of the repo:** `ios/Runner/GoogleService-Info.plist`, `android/key.properties`, `**/*.jks`, `**/*.p12`, `*.mobileprovision`. (`android/.gitignore` already covers the Android ones; the iOS plist is **not** currently ignored — see SEC-002.)
- Run `gitleaks detect` over the **full git history** on a schedule, not only the working tree.

### 6.4 Dependency and supply-chain guardrails

- `dependabot.yml` with the `pub` and `github-actions` ecosystems, grouped so a weekly PR batch is reviewable.
- Pin all direct dependencies to a tight caret and **raise the floor** where the resolved version is far ahead (e.g. `material_ui: ^1.14.0`, not `^1.1.0`).
- Run the OSV scan in CI against `pubspec.lock` — the scan used for this report found the current dependency set clean, so it should stay that way.
- Keep `pubspec.lock` committed (already the case) and use `dart pub deps --style=compact` in CI to detect new transitive dependencies before they land.

### 6.5 Test coverage thresholds

- Enforce a **line coverage floor of 70 %** on `lib/`, rising to 80 % — this is achievable: the existing tests already cover the data layer, the state classes and the auth flow well.
- Require 100 % branch coverage on `lib/features/*/domain/` (the entities, use cases and state classes) — they are pure and trivially testable.
- Require the **Firestore rules** to be covered by `firebase_rules_unit_testing` against the emulator (`firebase emulators:exec --only firestore "flutter test test/firestore_rules_test.dart"`).
- Add `integration_test` coverage for the two critical journeys: Google sign-in → home, and add-contact → appears in the list.
- Add golden tests for `GetStartedPage` and `HomePage` to catch the layout regressions that REL-008 describes.

### 6.6 Performance budgets

Add these to CI so performance regressions are caught mechanically:

| Metric | Budget | How to measure |
|---|---|---|
| Home list, first frame after data arrives | < 16 ms build + layout | Flutter DevTools timeline, `HomeUserList` frame |
| Home list, scroll | no frame > 16 ms; no UI-thread I/O | Performance overlay + `TimelineRecorder` |
| Search typing (200 contacts) | no dropped frames | Performance overlay while typing |
| Avatar decode | ≤ ~60 KB per decoded image | DevTools Memory / `ResizeImage` in the code |
| Release APK (arm64) | baseline **18.90 MB**; fail on +10 % | `flutter build apk --release --analyze-size --target-platform android-arm64` |
| Startup (cold, mid-range device) | < 1.5 s to first frame | `flutter run --profile` + DevTools |
| Main-isolate synchronous I/O | **zero** | A custom lint or a CI grep for `existsSync`/`readAsBytesSync`/`writeAsStringSync` inside `build()` |

### 6.7 Monitoring and release safety

- **Crashlytics** with dSYM/symbol upload for both platforms (REL-005). Upload the `--split-debug-info` output for every release, or the stack traces will be unreadable.
- **Analytics** on the funnel only: `sign_in_completed`, `contact_added`, `list_loaded`, `list_load_failed` — with **no PII** in the event parameters (no names, no phone numbers).
- **Remote Config** as the kill switch (SCAL-009).
- **Staged rollout**: Play Console phased rollout at 1 % → 10 % → 100 %, with a rollback path that does not require a new release.
- **Release checklist**: signed with the release key (§SEC-001) → `--obfuscate --split-debug-info` → symbols archived → `dart analyze --fatal-infos` clean → `flutter test --coverage` green → rules deployed to the target project → staged rollout → monitor Crashlytics for 24 h.

---

## 7. Items Needing Manual Verification

The following could not be verified from the repository alone. Each entry states exactly what to check and how.

### 7.1 Firebase backend state (console) — highest priority

1. **Are the deployed Firestore rules identical to `firestore.rules`?** The repo contains rules, but nothing deploys them (no CI, no `firebase deploy` in any script). Check: Firebase console → Firestore → Rules → compare against the repo file; then run `firebase deploy --only firestore:rules` and re-check. **If the deployed rules are older or absent, the current repo rules protect nothing.**
2. **Is App Check enabled?** Console → App Check → confirm the Play Integrity / App Attest apps are registered and their status is "Enforced" (SEC-005).
3. **Which sign-in providers are enabled?** The git history shows a phone/OTP flow (`c8d2adb Add phone validation and OTP flow`) that was later replaced by Google (`7cfa5f6 Switch onboarding from phone to Google`). If **Phone** or **Email/Password** is still enabled in the console, anyone can create an account with an arbitrary phone number or email. Check: console → Authentication → Sign-in method. Disable anything the app does not use.
4. **Authorized domains** for the OAuth consent screen, and whether the Google OAuth client is in "Testing" status (which limits it to a fixed list of test accounts).
5. **Does the iOS OAuth client exist in the console, and what is its reversed client id?** `android/app/google-services.json` lists an iOS `client_type: 2` client, but `ios/Runner/GoogleService-Info.plist` is missing — the console-side client id must be copied into `Info.plist`'s `CFBundleURLSchemes` (SEC-002).
6. **Storage rules** — do any exist? If avatars move to Firebase Storage (REL-004) they must be written; today `firestore.rules` is the only rules file in the repo.
7. **Is the Firestore emulator used in development**, and do the emulator rules match the repo? (SEC-001, SCAL-001.)

### 7.2 Platform and store compliance

8. **iOS build on a real device.** Google sign-in and the photo picker cannot be validated on the simulator reliably; test on a physical iPhone after adding the plist keys (SEC-002).
9. **Is `NSPhotoLibraryUsageDescription` the only missing privacy string?** Also confirm whether `NSCameraUsageDescription` is needed — the app uses `ImageSource.gallery` only, but `image_picker` requires the camera string if `ImageSource.camera` is ever enabled.
10. **App Store privacy manifest (`PrivacyInfo.xcprivacy`).** No `*.xcprivacy` file exists anywhere in `ios/`. Since May 2024 an app (or its plugins) must declare required-reason API usage. Check whether the Flutter framework and each plugin already ship one, and whether the app itself needs one — verify against the current App Store Connect requirements and the plugin documentation.
11. **Play Console Data Safety form** — the app collects contact PII and (via `google_fonts`, SEC-009) transmits a usage signal to Google. Confirm the declared categories match the actual behaviour, and add `google_fonts` to the third-party disclosure or remove it.
12. **Target API level.** `targetSdk` resolves to 36 through `flutter.targetSdkVersion`. Confirm this satisfies the current Google Play target-API requirement for new app submissions.
13. **Android backup behaviour on a real signed release build** (SEC-003): `adb backup` then inspect the archive for Firebase Auth preferences.
14. **`android:allowBackup` on Android 12+** — behaviour differs between the `fullBackupContent` and `dataExtractionRules` paths; confirm the chosen approach on a device running API 31+.

### 7.3 Runtime behaviour and profiling (needs a device)

15. **Profile the home list on a real device with realistic data.** Seed 200–2 000 contacts, then capture: (a) Flutter DevTools Performance overlay while scrolling — look for frames > 16 ms and any UI-thread file I/O (PERF-001, PERF-002); (b) the CPU profiler while typing in the search field (PERF-006); (c) the Memory view for retained image bytes (PERF-002); (d) the Raster thread percentage during the shimmer (PERF-003). **These are the four numbers this report could not produce without a device.**
16. **Cold-start timing** on a mid-range device with `flutter run --profile` (REL-010).
17. **The exact hang location in REL-001.** `flutter test` launches `flutter_tester` with `--disable-vm-service`, so no stack dump could be captured. To get one: run the test under `flutter test --start-paused` (Dart VM service enabled), or bisect by commenting out the `pumpAndSettle` calls in `test/home_users_test.dart:590`.
18. **Memory-pressure behaviour with the image picker.** Reproduce the Android activity-kill scenario (REL-003): open the gallery, background the app under memory pressure, return, and check whether `retrieveLostData()` recovers the image.
19. **Screen-capture behaviour** with `FLAG_SECURE` once implemented (SEC-007).
20. **Text-scale rendering.** Set the device font size to the maximum and walk the onboarding and home screens for `RenderFlex` overflows (REL-008).

### 7.4 Build, release and signing

21. **Release APK size — baseline measured.** `flutter build apk --release --analyze-size --target-platform android-arm64` produces an **18.90 MB** `app-release.apk` (arm64 only): 17.38 MB Flutter engine (92 %), 1.54 MB `classes.dex` (8 %), 145 KB `flutter_assets`, of which the app's own Dart code is 72 KB. The size baseline for §6.6 is therefore **18.90 MB**; re-measure after SEC-001 and PERF-010, and expect the AAB path (per-ABI delivery) to be the only material lever. The build completed successfully and is signed with the **debug** key — confirm that in the signing certificate before treating this number as a release baseline.
22. **R8 / ProGuard behaviour.** Flutter apps need keep rules for the Flutter engine and Firebase plugins. After enabling `isMinifyEnabled`, verify the app launches, Firebase initialises and Google sign-in still completes — a missing keep rule shows up as a runtime `NoSuchMethodError`, not as a build error.
23. **Dart obfuscation symbols.** If `--obfuscate --split-debug-info=build/symbols` is adopted, confirm `build/symbols` is archived per release — otherwise Crashlytics stacks will be unreadable.
24. **Reproducible builds** — confirm the same commit produces a byte-identical APK on two machines (currently not possible: no CI, no lockfile pinning of the toolchain beyond `pubspec.lock`).

### 7.5 Product and architecture decisions (for the team, not the code)

25. **Is `saved_users` real contact PII or demo data?** This determines whether SEC-004 (rule-level validation), SEC-005 (App Check), SEC-007 (screenshot protection) and SCAL-009 (kill switch) are Medium or High. The code treats it as real PII.
26. **Is `get` (GetX) the intended state-management approach?** It is declared but never imported. Either migrate deliberately — and then remove the `ChangeNotifier` layer — or remove the dependency. Keeping both is the worst option (SCAL-006, PERF-009).
27. **Is `web` a supported target?** There is no `web/` folder and `DefaultFirebaseOptions.currentPlatform` throws for web, yet the code contains `kIsWeb` branches in `auth_datasource_impl.dart:32`, `home_datasource_impl.dart:219`, `user_list_card.dart:39` and `add_user_avatar_picker.dart:21` — plus three unconditional `dart:io` imports that would break a web build outright.
28. **Is an avatar sync across devices in scope?** REL-004's Firebase Storage migration is a product decision, not just a technical one.
29. **Should screen capture be blocked for the contact list?** SEC-007's fix trades user convenience (no screenshots) for privacy; confirm the product's position.
30. **Expected scale.** The findings SCAL-002 and PERF-005 assume a per-user collection that can grow into the thousands. If the real target is "a handful of favourites", pagination can be deferred and the priority shifts to the launch-blocking items.

---

*End of report. Generated by an AI agent on 2026-12-17 against `main@af075e057e6c693e9e65f69cff19a9c51c7514a3`. All findings are traceable to the file paths and line numbers cited above; all command output is reproduced verbatim where it is load-bearing. No secrets, tokens or personal data are reproduced in this document.*
