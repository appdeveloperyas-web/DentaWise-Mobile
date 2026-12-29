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

## Latest verified build (2026-12-28)

Source commit `55151cd0ae20fc0a85b367ed313cabe576796a3f`: [iOS CI run 52394364512](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52394364512) succeeded on Xcode 26.6 / iOS SDK 26.5. Strict analysis passed, 25/25 tests passed, simulated iPhone install and launch succeeded, the updated onboarding screenshot was inspected, and the unsigned device build succeeded. Automated checks passed for all four privacy manifests. [Android CI run 52394364548](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52394364548) also succeeded. Both iOS ZIP downloads were verified against GitHub's exact SHA-256 digests:

| Artifact | SHA-256 |
|---|---|
| DentaWise-iOS-simulator.zip | `610b4d854b033a9f29056fe70574e15b2313ec60128cc718e4c6981b892ac22b` |
| DentaWise-iOS-unsigned-release.zip | `17d08494b23e628969cc6f00aded6058acd617884cda993932d35a79f1bb02e1` |

Download from the successful run's Artifacts section while signed in. Artifacts are subject to retention limits. The run reported a nonblocking Node 20 deprecation warning for upload-artifact; review action versions in future maintenance. The app is not signed or approved for distribution. Subsequent changes to project documentation do not change the validated application source.

## Gate checklist
- [x] Local fictional-data policy and deletion controls; no sensitive datasets or new paid service.
- [x] iOS-oriented tabs, confirmation, startup choices, app icon and privacy manifest implementation in this change.
- [x] Verified baseline CI analysis/tests, simulator launch and unsigned release build (see exact commit above).
- [x] Record resolved dependencies from the verified artifact and inspect manifest presence, tracking and reasons.
- [x] Confirm latest CI including onboarding accessibility tests and automated bundle verification.
- [ ] Verify final signed distribution archive privacy details.
- [ ] Device QA plus accessibility and usability testing; fix issues.
- [ ] Production decision: functionality must be useful beyond a demo, safe for intended audience and accurately represented. No medical advice or coverage guarantee.
- [ ] Public stable privacy/support URLs and contact; verify App Privacy answers match the actual distribution binary.
- [ ] Confirm unique production bundle ID, app name availability, version/build, age rating, categories, regions and export-compliance answers.
- [ ] Verify App Store screenshots for supported device families, description, subtitle, keywords, review notes, and demo access if needed.
- [ ] Obtain user approval for Apple Developer Program enrollment/signing. Product lead confirmed no membership yet; do not enroll or pay without approval. Do not commit credentials.
- [ ] Sign archive, validate in Xcode, distribute internal TestFlight, resolve feedback, then request submission approval.
- [ ] App Review; no guarantee of approval.

Sources: [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/), [submission requirements](https://developer.apple.com/news/upcoming-requirements/), [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/), [App privacy details](https://developer.apple.com/app-store/app-privacy-details/), [privacy manifests](https://developer.apple.com/documentation/bundleresources/privacy-manifest-files).

## Latest QA iteration and release preparation

Exact source `588407587d4d3b5b5e75f0e0b68f7c5b787f52f1` passed [iOS CI](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52404630905), including 25 tests, analysis, simulator launch, unsigned release and privacy manifest validation; duplicate PR job cancellation was not a compile error. [Android CI](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52404630849) and [web CI](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52404630927) passed. See [release handoff](../release-assets/02-submit-runbook.md), [store metadata worksheet](../release-assets/01-listing-en-CA.md), [growth plan](10-launch-and-growth.md). Prototype privacy/support pages are deployed via the existing Pages workflow, pending confirmation of the current deployment and a monitored support contact. No signed build, Apple developer membership, clinical data integration or App Store distribution yet.
