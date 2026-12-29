# App Store submission fields — working draft (not submitted)

**Status:** Current artifact is an offline numeric-only planning beta plus fictional workspace, appropriate for beta evaluation; not presented as a consumer-ready product. The product lead approved temporary numeric-only private planning on December 29, 2026. Public listing remains conditional on testing the final binary, reviewer and support information, physical-device QA, and Apple review. Do not claim connected insurance, live eligibility, medical care, automatic reminders, or real clinic quotes.

## Copy/paste fields (proposed public offline utility; revise after implementation)
- App name: DentaWise (availability not checked)
- Subtitle: Plan your dental costs
- Primary language: English (Canada)
- Category recommendation: Health & Fitness, subject to final review; no clinical functionality.
- SKU proposal: DENTAWISE-IOS-001 (internal; cannot be changed after app record creation)
- Bundle ID: currently `ca.dentawise.demo.dentawise` (development identifier only; register a unique production ID before upload and update Xcode consistently). Do not create an App Store record with an unconfirmed ID.
- Version: 1.0.0; build number: increment on each distinct upload.
- Price proposal: free, Canada-first (product decision, not configured).
- Privacy Policy URL (current prototype): https://appdeveloperyas-web.github.io/DentaWise-Mobile/privacy.html
- Support URL (current prototype): https://appdeveloperyas-web.github.io/DentaWise-Mobile/support.html — product lead must supply and monitor a contact before public submission. A public issue tracker is for non-sensitive beta bugs only.
- Marketing URL: https://appdeveloperyas-web.github.io/DentaWise-Mobile/ (current prototype — label as beta until the public release is live).
- Keywords (draft): dental,benefits,coverage,budget,estimate,expenses,insurance,planning
- Promotional text (draft): Plan ahead with transparent dental cost estimates and a simple benefit planning workspace.

### Public description — only if the non-demo utility is approved and actually delivered
Plan ahead for dental expenses using DentaWise. Enter numeric cost and benefit assumptions privately, without saving them, estimate what you may pay, compare two independent scenarios, and explore a fictional household workspace and official Canadian resources. DentaWise does not connect to your insurer, decide eligibility, submit claims, or provide medical advice. Actual reimbursement depends on your individual plan; confirm costs and coverage with your insurer and dental provider.

### Current TestFlight description
DentaWise is an offline mobile dental cost planning beta. Try Plan privately to enter numeric estimates and compare two temporary scenarios; explore a fictional household, add sample expenses, compare quotes, and review privacy and deletion controls. No real insurer connection, medical information, signup, paid features or clinic bookings. Please use invented values only.

### Current beta review notes
No login. On launch, tap Explore sample workspace. Home displays sample benefit allowances and remaining balances; Estimate lets you model a quote; Expenses accepts fictional payments and rejects overpayment; More contains comparisons, resources, privacy and deletion. The app is local-only, with no DentaWise backend, analytics or ads. The private planner accepts only numeric assumptions, in memory without saving or transmitting them. All workspace records and screenshots use fictional data. No real insurers are connected. The app is not a medical service or an eligibility determination. Contact details must be supplied privately in App Store Connect by the account holder.

## Account holder decisions still required
- App name and registered production bundle ID; developer membership type and legal-entity applicability (App Review 5.1.1(ix) applies to highly regulated services or apps requiring sensitive data). Current concept is not a healthcare provider; no assumption of exception or acceptance.
- Monitored support contact, reviewer contact, privacy policy matching final binary; age questionnaire, content rights, territories, export compliance, pricing, App Privacy (verify actual SDK behavior; no developer data collection is a candidate answer only for current prototype).
- App icon is embedded in the build (1024×1024 source); use screenshots of actual in-use app with fictional data, no device frames or misleading claims. Current beta screenshots must not be uploaded as final public screenshots if its UI changes.

Sources: [App information](https://developer.apple.com/help/app-store-connect/reference/app-information/app-information/), [product page](https://developer.apple.com/app-store/product-page/), [screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/), [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/).
