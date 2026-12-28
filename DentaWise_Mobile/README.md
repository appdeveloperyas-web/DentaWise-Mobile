# DentaWise Mobile — cloud build and validation

DentaWise is a standalone Flutter Android/iOS prototype for household dental benefit planning. All included names, plan labels, expenses, appointments and clinic quotes are fictional. It is an estimate/planning tool, not an insurance decision or clinical advice; there is no connected AI, backend, account sync or automatic notification service.

## Cloud build (recommended)

The repository includes `.github/workflows/mobile-ci.yml`. GitHub Actions runs on pushes and pull requests affecting the app, and supports manual dispatch once the workflow is on the default branch. It provisions Flutter 3.35.7 (including Dart), Java 17 and the hosted Android SDK, generates missing Android and iOS projects from the matching Flutter SDK without replacing app source, resolves dependencies, analyzes source, runs all tests, and uploads a debug APK and SHA-256 checksum only if the build succeeds.

1. Open the repository **Actions** tab and choose **DentaWise Mobile CI**.
2. Select a successful run matching the desired commit.
3. In **Artifacts**, download `DentaWise-Android-debug` and extract `app-debug.apk` and its checksum. GitHub may require sign-in. Artifacts expire after 30 days.
4. Install the debug APK on an Android test device. Android may require permission to install apps from the browser/file manager. Do not distribute it as a production release.

The Android and iOS project source and dependency lock are committed. The separate `platform-scaffolds` artifact contains a copy of the native projects; it is not an APK. An iOS build requires macOS/Xcode and suitable signing for physical devices and distribution.

## iOS cloud build and local simulator

Open **Actions → DentaWise iOS CI**. The cloud job uses macOS / Xcode 26+ iOS SDK, Flutter 3.35.7, strict analysis, tests, simulator install/launch, and an unsigned release compilation. A verified baseline is [run 52388535562](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52388535562).

- `DentaWise-iOS-simulator`: a zipped simulator Runner.app, real startup screenshot, resolved dependency lock.
- `DentaWise-iOS-unsigned-release`: compiled device Runner.app, **not signed or installable on an iPhone**.
- On macOS: `flutter pub get --enforce-lockfile`, `flutter analyze`, `flutter test`, `flutter build ios --simulator --debug`, `flutter build ios --release --no-codesign`.
- No credentials or paid Apple membership are used by CI. See [App Store release gates](../product/05-release.md).

## Local Android build

Install Flutter 3.35.7 and Android Studio/SDK, Java 17, and accept SDK licenses. Verify with `flutter doctor -v`. From `DentaWise_Mobile`:

```sh
bash scripts/bootstrap_platforms.sh # Linux/macOS; only generates missing native projects
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

Windows PowerShell users can run `./setup_android.ps1` (or `./setup_android.ps1 -TestOnly`). The output APK will be at `build/app/outputs/flutter-apk/app-debug.apk` after a successful build. To run on a connected test device use `flutter run`.

## Features preserved

- Household dashboard and plan balances, renewal dates, add/edit/remove plans
- Rule-based cost estimate, eligible fee, rate, deductible, annual cap
- Expense entry/reimbursement logging, editable history and filters
- Appointment planning/completion, manual clinic quote comparison and official resource links
- Local fictional data via shared_preferences; export, confirmed clear/reset
- Original teal and white Material design, mobile navigation and adaptable layout

## Validation and changes

- New CI pipeline and cross-platform scaffold bootstrap; no paid service, API key, secret or medical data is required.
- A small injectable local storage boundary enables deterministic widget tests without using a real device's preferences; normal app storage remains SharedPreferencesAsync.
- Corrected currency input rounding and strict calendar date handling. Added guards around asynchronous UI changes, selected plan/filter handling, plan ordering and edited default rates. Corrected a narrow-screen plan balance overflow revealed by the first widget test run, and updated dropdowns to the supported Flutter API.
- Added domain boundary tests, plus widget tests covering dashboard totals, tab navigation, estimator calculation, confirmed clear/reset, persistence and appointment completion and expense form validation.
- The existing ten calculation/serialization tests are kept. The CI run is the authoritative record of actual analysis, test and build outcomes, not this README.

## Manual acceptance checklist (fictional samples only)

- Dashboard: maximum CAD 3,500; used CAD 1,195; left CAD 2,305.
- Estimate CAD 1,000 quote, CAD 800 eligible, 80% rate, CAD 50 deductible, Alex's sample plan: CAD 600 estimated payment; CAD 400 estimated out-of-pocket.
- Add CAD 100 fictional expense with CAD 80 paid, confirm household left CAD 2,225; restart, remove expense, confirm CAD 2,305.
- Add/edit/remove a plan with no linked expense; try deletion when linked expenses exist.
- Create/edit/complete/delete an appointment; create/edit/delete a quote and send it to estimator.
- Confirm settings reset/clear cancellation, test rotation/large text and narrow screens, and verify invalid input handling.

## Privacy and limitations

Keep sample data fictional. Local preferences are not encrypted health-record storage. No real account names, insurance identifiers, patient records, credentials, or secrets should be entered or committed. The research was exploratory (five interviews); it is not representative of Canada. Confirm any real coverage or care questions independently with an insurer and dental professional.
