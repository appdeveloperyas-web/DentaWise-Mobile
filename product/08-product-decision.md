# Product decision record — 2026-12-28

## Decision and accountable scope
The product lead confirmed that the current milestone is a fictional-data-only prototype, with real insurer/user data connections considered later. This is a product scope decision, not authorization to integrate insurers, handle personal records or enroll in paid services.

**Now:** retain the app's fully functional sample calculator, benefit ledger, expense and quote tracking, local privacy controls and fictional onboarding. Validate on iOS, run scripted usability sessions with fictional examples, refine UI and test on a physical iPhone via approved signing/TestFlight.

**Later:** validate the desirability and feasibility of retrieving real benefit allowances and balances from authorized insurance partners. Do not imply insurer integrations are available until verified and contracted.

## Production discovery and delivery gates (not implemented)
1. Interview users and insurers; confirm which benefit fields are accessible and useful and whether a self-service consent flow is feasible. Avoid collecting personal records in exploratory research.
2. Obtain written authorization to use official partner APIs or test sandboxes; no scraping insurer portals, no collecting insurer passwords, no paid service without approval.
3. Define a minimal data contract (anonymous test IDs, benefit category, plan maximum, eligible cost, deductible, renewal date, confidence and source freshness). Use synthetic test fixtures and sandbox responses only.
4. Complete a separate privacy impact assessment and threat model with qualified reviewers. Determine whether Canadian federal and provincial privacy requirements and Apple's legal-entity rules apply to the intended product and integration.
5. Design explicit, understandable consent, authorization scope, revocation, retention/deletion, encryption in transit and at rest, least-privilege access, audit and incident response. Do not store actual medical/insurance details in SharedPreferences; current storage is prototype-only.
6. Pilot using sandbox connections and fictional data. Set measured reliability, data correctness, authentication and failure/expiry acceptance criteria.
7. Obtain separate product-lead approval for real data, production credentials, contracts, signing, financial commitments and publication. No secret keys in GitHub commits or case study.

## Evidence and next steps
Latest cloud iOS build passed 25 tests, simulator launch, four privacy manifest checks and unsigned device compilation. Both iOS and Android CI runs succeeded. The product lead confirmed there is no Apple Developer Program membership yet; no enrollment, fees or signing are authorized. iPhone signing/TestFlight is a later approved gate. No user usability sessions, physical iPhone validation or live insurance connection has occurred. The next product-management milestone is a real usability study with the [test kit](07-usability-kit.md). App Store submission of a demo is not assumed acceptable; assess app completeness and lasting usefulness before public distribution.

Review references: [Apple App Review](https://developer.apple.com/app-store/review/), [Canadian privacy accountability guidance](https://www.priv.gc.ca/en/privacy-topics/privacy-laws-in-canada/the-personal-information-protection-and-electronic-documents-act-pipeda/p_principle/principles/p_accountability/), [Canadian privacy consent](https://www.priv.gc.ca/en/privacy-topics/privacy-laws-in-canada/the-personal-information-protection-and-electronic-documents-act-pipeda/p_principle/principles/p_consent/). Applicability to the eventual service must be reviewed rather than assumed.

## Distribution decision (2026-12-28, later)
Product lead explicitly selected **TestFlight beta only** (fictional data) rather than making the present prototype a public offline utility. Support/feedback email is not yet available and will be supplied later. Keep the current app scope unchanged; no paid enrollment, signing, account credentials, external distribution, public App Store submission, real user entries or insurance connection authorized. Prepare the beta metadata, [handoff and next steps](11-testflight-handoff.md), verify the public prototype help/privacy pages and pursue organic voluntary testers after Apple review/approval. A future public launch requires a new product decision.


## Updated decision — 2026-12-29
The product lead approved a genuinely useful offline numeric-only planning mode in addition to the fictional workspace. Implemented in a separate temporary route: two independent scenarios for written quote, eligible fee, confirmed annual limit, used benefits, rate and deductible, or no insurance. No personal identifiers, clinical details, insurance accounts, backend, paid integrations or persisted private planning data. Sample ledger remains fictional. Leaving the private planner discards both scenarios. This supersedes the prior fictional-only scope for numeric estimates only; signing, publication, real insurance/user records, and fees still require separate decisions. Validate with non-identifying fictional tasks first.
