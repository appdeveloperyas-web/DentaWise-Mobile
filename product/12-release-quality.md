# DentaWise: quality and path to real utility

## Evidence and intent
The five exploratory interviews indicate cost uncertainty (4/5), existing coverage (3/5), and postponement after coverage exhaustion (3/3 insured). This is discovery evidence, not market prevalence or proof of effectiveness. The job is to understand likely out-of-pocket cost before booking, know when confirmed benefits renew, and plan rather than postpone solely from uncertainty.

## Current beta changes
- Preserve design and fictional workspace; add explicitly approved private numeric-only planning in a separate, temporary calculator. Add explicit benefit periods, retain historical invoices, and calculate remaining allowance only from expenses inside the period. Renewal is the first day of the next period. Never automatically reset a policy: the user must confirm the new dates, maximum and starting usage. Old records without a start date remain readable.
- Label inactive period totals as recorded, pause estimates using inactive balances, and allow a hypothetical manual balance even without a saved plan. Preserve two-decimal rates and reject malformed or overly precise money input.
- Open official government resource links with a copy fallback; use the hosted privacy page.
- Correct screenshot automation's simulator battery-state parameter.
- Add regression tests for date boundaries, old data, decimals, expired estimates, and manual scenarios. Run cloud CI, then reproduce real-device issues. Do not report results until observed.

## Product release gates
1. **Beta:** fictional data only, successful analyzer/tests/Android and iOS builds, demo workflow smoke tests, screenshot verification. No paid services without approval.
2. **Validation:** recruit five consented testers for a sample-only scenario. Observe whether they can find allowance, estimate a quote, enter a payment, compare quotes, and understand renewal and limitations. Target at least 4/5 completing each critical task unaided; record actual outcomes separately. Fix blocking failures and retest. Do not solicit policy IDs or real records.
3. **Useful public MVP:** the product lead approved an offline numeric-only planner, now implemented with independent scenarios, non-persistent amounts and no identities. Verify estimate assumptions against representative plan examples, fulfill privacy/consent and accessibility requirements, and review App Store eligibility. Do not describe hypothetical quotes as live clinic prices or claim eligibility. A demo is not a completed consumer product.
4. **Release:** zero *known* critical/high severity issues, successful regression and physical iPhone validation including VoiceOver, large text, offline/resume, data deletion, app signing, actual App Store assets, approved support contact and privacy information. Apple review is not guaranteed.
5. **Later:** validated need for local reminders, real insurance integrations and family coordination; only with separate approval and a security/privacy/regulatory review. No real health data in existing sample storage.

## First-user experiment
Start with 5 research participants/volunteers (not automatic enrollments); invite up to 20 interested beta testers when signed TestFlight is available. Share a transparent demo link in relevant consenting student/newcomer communities and LinkedIn. Target: 20 beta invitations, 10 completed scenario sessions, 5 useful feedback interviews. Measure task completion, time to estimate, estimate comprehension, return intent, and critical issues using manual non-identifying counts; no analytics SDK. If the sample users do not understand the outputs or the tool does not reduce uncertainty, revise rather than advertise. Public launch targets (not guaranteed): first 100 opted-in users; review retention and feedback after four weeks.
