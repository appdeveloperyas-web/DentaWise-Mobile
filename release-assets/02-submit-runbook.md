# App Store release runbook (Windows + cloud)

## 0. Release decision
Current build is a fictional-only prototype; Apple guideline 2.2 directs beta distribution to TestFlight. Do not submit the current prototype as a finished app. See [product decision](../product/08-product-decision.md). No purchases, enrollment, secrets, production data, real insurers or Apple submission are performed in this milestone. Support email is not yet available. Target first release: Canada, English, free (proposal only).

## 1. Current verified outputs
- Source `588407587d4d3b5b5e75f0e0b68f7c5b787f52f1`: [iOS CI](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52404630905) completed successfully: 25 tests, analysis, unsigned release, simulator build/launch and privacy-manifest validation. [Android CI](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52404630849) and [web release](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52404630927) passed.
- The iOS unsigned release artifact (`DentaWise-iOS-unsigned-release`), simulator artifact (`DentaWise-iOS-simulator`) and Android APK are evidence/testing outputs only; **none is an App Store upload**. A signed App Store distribution build is still required. The app's source and signing material are not manually uploaded to App Store Connect.
- Keep the original source in GitHub; use the current branch for review; no merge to main or public store submission without approval.

## 2. Get the account ready (user)
1. Open https://developer.apple.com/programs/enroll/ and sign in with the Apple Account you want to own the app. Do not share passwords, codes, private keys or certificate passwords. Apple's annual program fee is listed at USD 99 or local equivalent; verify actual price before paying. A legal entity may be necessary if the final product is a regulated service or requires sensitive user data; review App Review 5.1.1(ix). An individual account displays the legal personal seller name; organization enrollment has company identity requirements. Do not enroll until you understand this choice.
2. After approval, use https://appstoreconnect.apple.com/ and Certificates, Identifiers & Profiles to register a unique production Bundle ID. Confirm name availability and configure a matching new app record (iOS, English (Canada), unique SKU). Set availability and free pricing only after product-lead review.
3. Sign a distribution build using an approved Apple account via Xcode on macOS or a separately approved CI signing workflow on GitHub. Windows cannot run Xcode. A public macOS CI run built an unsigned app; do not put credentials in code, public artifacts, or messages. A signed distribution archive created by `flutter build ipa --release` with correct team, Bundle ID and provisioning can be uploaded with Xcode Organizer or Transporter on macOS, or a properly authorized CI uploader. The account holder must approve credential setup, signing and uploads. Xcode/iOS SDK requirements must be rechecked at actual upload.
4. Upload signed distribution build; wait for Apple's processing. Select it for TestFlight. Start internal, then invite external testers only after applicable Beta App Review and approval. Gather real feedback (without collecting private health details). No pretending simulations are human user validation.
5. Complete physical iPhone/Safari and VoiceOver QA, real-user sessions, regression fixes; retain iPad support only if tested and actual 13-inch screenshots prepared. Production release decision, privacy and support contact, legal entity check, final metadata, final binary privacy answers and export compliance, age-rating questionnaire, category, regions and review notes must be completed.
6. In App Store Connect, upload actual JPG/PNG screenshots under the iPhone required size (medium Dynamic Island; 1206×2622 or 1179×2556 accepted portrait) and iPad 13-inch (2064×2752 or 2048×2732 portrait if supporting iPad). Apple requires at least 1 per required family and supports up to 10. The current project supports iPhone and iPad (family 1,2); don't silently drop iPad. The screenshot CI will generate candidates on real simulators; visually approve every shot and re-generate for the signed release. For launch use 4–5 truthful screenshots ordered dashboard/estimator/benefits/expenses/privacy.
7. Fill App Store fields using [listing worksheet](01-listing-en-CA.md), add privacy and support URL plus contact, choose processed signed build, send for review only after explicit approval. Select manual release after approval (recommended), so product lead chooses launch date.

## 3. Required upload vs. preparation
| Item | Where | Status |
|---|---|---|
| Signed release build (IPA via Xcode/Transporter/authorized CI) | Builds | Waiting for membership, identity, product scope and signing |
| Actual iPhone and iPad feature screenshots | Version page | Screenshot generation pipeline; validate exact sizes and image content |
| App icon | Inside signed binary | Existing original 1024×1024 source in Runner assets |
| Name, subtitle, description, keywords, category, version | Store metadata | Draft, verify final scope |
| Privacy Policy and Support URLs | App information / version | Published prototype pages once Pages CI confirms; support contact pending |
| Age rating, privacy nutrition label, rights, export compliance, pricing, territories | App Store Connect fields | Account holder confirms actual final app and distribution decisions |
| App Review notes and contact | App Review information | Beta notes draft; final contact, real app scope and reviewer access pending |

No app preview video is required to submit; App Store preview video is optional. Do not upload APK, source ZIP, simulator app, unsigned ZIP, or case study as the app binary. Do not claim App Review approval or downloads before they happen.

Sources: https://developer.apple.com/programs/ • https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds/ • https://developer.apple.com/help/app-store-connect/manage-submissions-to-app-review/submit-an-app/ • https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications • https://developer.apple.com/app-store/review/guidelines/
