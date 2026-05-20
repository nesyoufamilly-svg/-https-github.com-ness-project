Big Icon App — Cordova build instructions (Windows PowerShell)

This folder contains a Cordova wrapper for the web app located at the project root. The `www/` folder contains the web assets that Cordova will package into the Android APK.

Prerequisites
- Node.js and npm installed
- Java JDK 11+ installed
- Android SDK (via Android Studio) and command-line tools
- Environment variables configured: `JAVA_HOME`, `ANDROID_SDK_ROOT` (or `ANDROID_HOME`) and platform-tools on PATH

Quick build steps (PowerShell)

1) Install Cordova (one-time):

```powershell
npm install -g cordova
```

2) From this `cordova` folder, install platforms/plugins and build the APK:

```powershell
# change to the cordova folder
Set-Location -Path "C:\Users\Admin\Desktop\cli open claud\cordova"

# install the Android platform (will add a platforms/android folder)
cordova platform add android

# build a debug APK (quick test)
cordova build android

# locate the built APK under platforms/android/app/build/outputs/apk/debug/
```

3) Release build and signing

```powershell
# Build release (unsigned)
cordova build android --release

# The unsigned release APK is under platforms/android/app/build/outputs/apk/release/
# You need to sign and align the APK using jarsigner/apksigner and zipalign (Android SDK build-tools).
# Alternatively open the platform project in Android Studio and use its signing tools.
```

Notes
- `cordova.js` is included in `www/index.html` but is injected at build/runtime on device/emulator; do not attempt to open the Cordova `www/index.html` directly in the browser and expect Cordova APIs to exist.
- If you prefer Capacitor or a direct Android Studio wrapper, I can provide instructions to migrate.

If you'd like, I can also:
- Add Android launcher icons (adaptive icons)
- Configure plugin(s) such as splashscreen or statusbar
- Run through a local emulator build (if you have Android SDK installed) and report back errors

