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

## Gate checklist
- [x] Local fictional-data policy and deletion controls; no sensitive datasets or new paid service.
- [x] iOS-oriented tabs, confirmation, startup choices, app icon and privacy manifest implementation in this change.
- [ ] Verify CI analysis/tests, simulator launch and unsigned release build for this exact commit.
- [ ] Lock resolved dependencies; check all SDK privacy manifests and required reasons in archive.
- [ ] Device QA plus accessibility and usability testing; fix issues.
- [ ] Production decision: functionality must be useful beyond a demo, safe for intended audience and accurately represented. No medical advice or coverage guarantee.
- [ ] Public stable privacy/support URLs and contact; verify App Privacy answers match the actual distribution binary.
- [ ] Confirm unique production bundle ID, app name availability, version/build, age rating, categories, regions and export-compliance answers.
- [ ] Verify App Store screenshots for supported device families, description, subtitle, keywords, review notes, and demo access if needed.
- [ ] Obtain user approval for Apple Developer Program enrollment/signing; do not commit credentials.
- [ ] Sign archive, validate in Xcode, distribute internal TestFlight, resolve feedback, then request submission approval.
- [ ] App Review; no guarantee of approval.

Sources: [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/), [submission requirements](https://developer.apple.com/news/upcoming-requirements/), [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/), [App privacy details](https://developer.apple.com/app-store/app-privacy-details/), [privacy manifests](https://developer.apple.com/documentation/bundleresources/privacy-manifest-files).
