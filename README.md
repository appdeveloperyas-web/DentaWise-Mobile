# DentaWise Mobile

A research-led Flutter prototype for household dental benefit tracking and transparent out-of-pocket cost estimation. All app records are fictional; do not enter real health or insurance information.

## Build and test

- Active Flutter project: [DentaWise_Mobile/](DentaWise_Mobile/)
- Complete setup, build instructions and validation checklist: [Mobile README](DentaWise_Mobile/README.md)
- Automated analysis, tests and Android debug APK: [GitHub Actions](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions)

In a successful **DentaWise Mobile CI** run, select **Artifacts → DentaWise-Android-debug**, then unzip the archive to find `app-debug.apk` and its SHA-256 checksum. This is a debug/test package, not a production release.

The Android and iOS platform source directories are included. Building or signing an iOS app still requires macOS/Xcode.

The original `DentaWise_Mobile_Flutter.zip` is a historical source handoff. Use the active project directory instead of that archive for current development and builds.
