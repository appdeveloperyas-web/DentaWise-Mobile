# Deliver: iOS and App Store readiness

## Build from source
On macOS with Xcode 26+ and iOS 26+ SDK, install Flutter 3.35.7 and CocoaPods.
```sh
cd DentaWise_Mobile
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter build ios --simulator --debug
flutter build ios --release --no-codesign
```
The GitHub Actions iOS workflow runs on a standard public macOS runner and uploads a simulator app, startup screenshot and unsigned release app when successful. Simulator output runs on a compatible Mac simulator, not an iPhone. Unsigned builds cannot be installed on physical iPhones or uploaded to the store.

## Verified evidence (2026-12-28)

Baseline source commit `1be8da840a9619d0ed15a7469928673ca84b0d76`. [Successful iOS CI](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52388535562) used Xcode 26.6 and iOS SDK 26.5. Analysis: no issues. Automated tests: 23/23. App built, installed and launched on a simulated iPhone; the actual onboarding screenshot was visually checked. Unsigned device build: 16.0 MB unpacked. Downloaded archives verified by SHA-256:

| Artifact | SHA-256 |
|---|---|
| DentaWise-iOS-simulator.zip | `1875bc3edc63fedcf76f7e9476c37fb18f05b6027ba13b57a4a62b04ea89d303` |
| DentaWise-iOS-unsigned-release.zip | `f0a36771a5aed03485ef335d4f860b4c4cdbf8043fce4dd716935ee1fe09d4d0` |

Unsigned release archive inspection: bundle ID `ca.dentawise.demo.dentawise`, minimum iOS 13.0, no app code signature; the app, Flutter framework, url_launcher_ios and shared_preferences_foundation each include PrivacyInfo.xcprivacy. The manifests declare no tracking or collected data. This is a build inspection, not a comprehensive legal privacy audit. Lockfile from the successful iOS artifact is now recorded in the repository; CI enforces it. See latest CI for subsequent changes.

## Gate checklist
- [x] Local fictional-data policy and deletion controls; no sensitive datasets or new paid service.
- [x] iOS-oriented tabs, confirmation, startup choices, app icon and privacy manifest implementation in this change.
- [x] Verified baseline CI analysis/tests, simulator launch and unsigned release build (see exact commit above).
- [x] Record resolved dependencies from the verified artifact and inspect manifest presence, tracking and reasons.
- [ ] Confirm the latest CI build including additional accessibility tests and bundle verification, plus final distribution archive privacy details.
- [ ] Device QA plus accessibility and usability testing; fix issues.
- [ ] Production decision: functionality must be useful beyond a demo, safe for intended audience and accurately represented. No medical advice or coverage guarantee.
- [ ] Public stable privacy/support URLs and contact; verify App Privacy answers match the actual distribution binary.
- [ ] Confirm unique production bundle ID, app name availability, version/build, age rating, categories, regions and export-compliance answers.
- [ ] Verify App Store screenshots for supported device families, description, subtitle, keywords, review notes, and demo access if needed.
- [ ] Obtain user approval for Apple Developer Program enrollment/signing; do not commit credentials.
- [ ] Sign archive, validate in Xcode, distribute internal TestFlight, resolve feedback, then request submission approval.
- [ ] App Review; no guarantee of approval.

Sources: [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/), [submission requirements](https://developer.apple.com/news/upcoming-requirements/), [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/), [App privacy details](https://developer.apple.com/app-store/app-privacy-details/), [privacy manifests](https://developer.apple.com/documentation/bundleresources/privacy-manifest-files).
