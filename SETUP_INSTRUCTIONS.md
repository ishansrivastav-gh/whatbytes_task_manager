# SETUP_INSTRUCTIONS - things YOU need to do

The Dart code is complete. The only things that cannot be bundled in a zip are
your **own Firebase project** and the **generated android/ios folders**.
Total time: about 15 minutes.

---

## 0. Prerequisites

- Flutter SDK (stable channel) - check with `flutter doctor`
- Android Studio with an emulator, or a physical Android phone (USB debugging on)
- Node.js (only needed to install the Firebase CLI)
- A Google account (for Firebase - the free Spark plan is enough)

## 1. Generate the platform folders (one time)

From the project root (the folder that contains `pubspec.yaml`):

- macOS / Linux / Git Bash: `./setup.sh`
- Windows (CMD or PowerShell): `setup.bat`

This runs `flutter create` (adds `android/` and `ios/`), raises Android
`minSdk` to at least 23 (needed by Firebase) and runs `flutter pub get`.

Manual equivalent:

```bash
flutter create --project-name whatbytes_task_manager --org com.ishan --platforms=android,ios .
flutter pub get
```

(Then make sure `minSdk` in `android/app/build.gradle(.kts)` is 23 or higher.)

## 2. Create the Firebase project

1. Open https://console.firebase.google.com -> **Add project** (any name, e.g. `gigtasks`). Google Analytics is optional.
2. **Build -> Authentication -> Get started -> Sign-in method -> Email/Password -> Enable -> Save.**
3. **Build -> Firestore Database -> Create database** -> choose a location (e.g. `asia-south1` Mumbai) -> start in **production mode**.
4. Open the Firestore **Rules** tab, paste the content of `firestore.rules` from this project, and click **Publish**.
   (It makes every user able to read/write only `users/{their uid}/tasks/*`.)

## 3. Connect the app to Firebase (FlutterFire CLI)

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

- Pick the project you created, tick **android** (and **ios** if you have a Mac).
- This overwrites the placeholder `lib/firebase_options.dart` and adds
  `android/app/google-services.json` (+ `ios/Runner/GoogleService-Info.plist`).
- If `flutterfire` is "not found", add the pub cache to PATH:
  `~/.pub-cache/bin` (macOS/Linux) or `%LOCALAPPDATA%\Pub\Cache\bin` (Windows).

## 4. Run it

```bash
flutter run
```

Create an account on the Sign up screen, then add tasks. If you see a
**"Firebase setup needed"** screen, step 3 was not completed.

## 5. Run the checks (recommended before submitting)

```bash
flutter analyze
flutter test
```

`flutter analyze` must be clean - if it reports anything, fix it or send me the
output and I will fix it.

## 6. Build an APK for the reviewers

```bash
flutter build apk --release
```

File: `build/app/outputs/flutter-apk/app-release.apk` - upload it to Google
Drive (anyone with the link) so reviewers can test without any setup.

## iOS only (needs a Mac with Xcode)

- In `ios/Podfile` set `platform :ios, '13.0'` (use `'15.0'` if CocoaPods asks for it).
- Run `cd ios && pod install && cd ..`, then `flutter run`.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| "Firebase setup needed" screen | Run `flutterfire configure` (step 3) and restart the app |
| `minSdkVersion ... cannot be smaller than 23` | Set `minSdk = 23` in `android/app/build.gradle(.kts)` |
| `permission-denied` shown in the app | Publish `firestore.rules` (step 2.4) and make sure you are logged in |
| "Email/password sign-in is not enabled" | Enable it in Authentication -> Sign-in method |
| Gradle / Kotlin version errors | `flutter upgrade`, then `flutter clean && flutter pub get` |
| Dependency version conflict | `flutter pub upgrade --major-versions`, then `flutter analyze` |

## Before you submit (checklist)

1. Reply **to the original email using Reply All** (they asked for this).
2. Attach/link: **GitHub repo** (push this project), **APK link**, and a **1-2 minute screen recording** of login -> create -> edit -> filter -> complete -> delete.
3. Keep `lib/firebase_options.dart` and `android/app/google-services.json` in the repo so reviewers can run it against your Firebase project (these keys are not secrets - the security rules protect the data).
4. Mention in the email: Clean Architecture + Riverpod, Firestore with offline support, per-user security rules, unit/widget tests.
5. Confirm you can work **Mon-Sat, 11:00 AM - 8:00 PM IST** with a stable connection, as the role requires.
6. Submit before the deadline: **28 Nov 2026 EOD**.
