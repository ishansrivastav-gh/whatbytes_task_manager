#!/usr/bin/env bash
# One-time project setup for macOS / Linux / Git Bash.
set -e
cd "$(dirname "$0")"

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter was not found in PATH. Install it: https://docs.flutter.dev/get-started/install"
  exit 1
fi

echo "==> Generating android/ and ios/ platform folders"
flutter create --project-name whatbytes_task_manager --org com.ishan --platforms=android,ios .

echo "==> Making sure Android minSdk is at least 23 (required by Firebase)"
for f in android/app/build.gradle.kts android/app/build.gradle; do
  if [ -f "$f" ]; then
    sed -i.bak -E \
      -e 's/minSdk = flutter\.minSdkVersion/minSdk = maxOf(flutter.minSdkVersion, 23)/' \
      -e 's/minSdkVersion flutter\.minSdkVersion/minSdkVersion Math.max(flutter.minSdkVersion, 23)/' \
      "$f" && rm -f "$f.bak"
  fi
done

echo "==> Installing packages"
flutter pub get

cat <<'MSG'

Platform folders are ready. Next (see SETUP_INSTRUCTIONS.md, step 3):
  1. Create the Firebase project, enable Email/Password, create Firestore
  2. Run:  flutterfire configure
  3. Run:  flutter run
MSG
