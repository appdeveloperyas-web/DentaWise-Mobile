# DentaWise Mobile

A research-led, iOS-first Flutter beta with temporary private numeric planning and a separate fictional household workspace. Private estimates compare independent cost and coverage assumptions without saving or transmitting numbers. Sample records must be invented; do not enter identifiable or health records.

## iOS-first product and testing

- [Product management case study](product/README.md): discovery, PRD, prioritization, validation, release gates and usability testing kit.
- [Privacy policy](PRIVACY.md) (offline planning beta; no persistent private planner numbers or health records).
- [Successful iOS validation run](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52394364512): Xcode 26.6 / iOS SDK 26.5, 25 passing tests, launched on an iPhone simulator, unsigned iOS build, screenshot and four verified privacy manifests. Accessible from a signed-in GitHub account; builds expire according to artifact retention.
- [Release readiness](product/05-release.md). Signed store distribution and real-device QA are intentionally separate gates.

## Interactive web preview

[Browser build instructions](web-preview/README.md). This is the same Flutter application with its private numeric-only planner and sample workspace, not a mockup. The native iOS release gates remain separate.

## Build and test

- Active Flutter project: [DentaWise_Mobile/](DentaWise_Mobile/)
- Complete setup, build instructions and validation checklist: [Mobile README](DentaWise_Mobile/README.md)
- Automated analysis, tests and Android debug APK: [GitHub Actions](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions)

In a successful **DentaWise Mobile CI** run, select **Artifacts → DentaWise-Android-debug**, then unzip the archive to find `app-debug.apk` and its SHA-256 checksum. This is a debug/test package, not a production release.

The Android and iOS platform source directories are included. Building or signing an iOS app still requires macOS/Xcode.

The original `DentaWise_Mobile_Flutter.zip` is a historical source handoff. Use the active project directory instead of that archive for current development and builds.
