@echo off
REM One-time project setup for Windows.
setlocal
cd /d "%~dp0"

where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter was not found in PATH. Install it: https://docs.flutter.dev/get-started/install
  exit /b 1
)

echo ==^> Generating android/ and ios/ platform folders
call flutter create --project-name whatbytes_task_manager --org com.ishan --platforms=android,ios .
if errorlevel 1 exit /b 1

echo ==^> Making sure Android minSdk is at least 23 (required by Firebase)
if exist android\app\build.gradle.kts (
  powershell -NoProfile -Command "(Get-Content 'android\app\build.gradle.kts') -replace 'minSdk = flutter.minSdkVersion','minSdk = maxOf(flutter.minSdkVersion, 23)' | Set-Content 'android\app\build.gradle.kts'"
)
if exist android\app\build.gradle (
  powershell -NoProfile -Command "(Get-Content 'android\app\build.gradle') -replace 'minSdkVersion flutter.minSdkVersion','minSdkVersion Math.max(flutter.minSdkVersion, 23)' | Set-Content 'android\app\build.gradle'"
)

echo ==^> Installing packages
call flutter pub get

echo.
echo Platform folders are ready. Next: see SETUP_INSTRUCTIONS.md, step 3
echo   1. Create the Firebase project, enable Email/Password, create Firestore
echo   2. Run: flutterfire configure
echo   3. Run: flutter run
