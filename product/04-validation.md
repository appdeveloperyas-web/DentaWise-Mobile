# Validate: research, metrics and tests

Verified latest application source `55151cd0ae20fc0a85b367ed313cabe576796a3f`: [iOS CI run 52394364512](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52394364512) completed analysis without issues, all 25 tests, iPhone simulator launch, four privacy manifest checks and unsigned release compilation. Xcode 26.6 and iOS SDK 26.5. Android CI [run 52394364548](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52394364548) also passed. Passing automated tests is not evidence of usability or market demand.

## Expert functional walkthrough (completed)
The [manual QA record and findings](09-qa-and-iteration.md) documents the live Chrome walkthrough with fictional data, actual calculations, persistence, expense validation, quote transfer, appointment status, privacy and deletion. This is not a participant study. Three improvements are being tested before the moderated sessions.

## Usability plan (not completed)
Five moderated sessions with fictional cases. Use the same scenario and avoid participant policy identifiers.
| Task | Measure | Proposed threshold |
|---|---|---|
| Find remaining household benefits | Unaided completion | At least 4/5 |
| Estimate a fictional dental quote | Correct completion / explanation | At least 4/5 |
| Understand estimates aren't guarantees | Correct teach-back | 5/5 |
| Record a fictional expense and find updated balance | Completion | At least 4/5 |
| Find privacy and clear controls | Completion | 5/5 |

Record task times, failures, corrective actions and severity. No metrics collected by app telemetry. Do not report thresholds as achieved results.

## Release QA
Unit tests: calculation boundaries, invalid money values, remaining balances, serialization.
Widget tests: narrow layout, calculator, forms, persistence, first-run blank/sample, iOS tabs, privacy access.
Additional automated checks for onboarding tap target size, labels, contrast and 200% text scaling passed in the follow-up CI run; these cover onboarding rather than a complete accessibility audit.
Manual device tests pending: VoiceOver order/labels, Dynamic Type, color contrast, touch target sizes, keyboard, safe areas, rotation, low-space and reinstall behavior, launch/resume, light/dark appearance. Verify iPad layout if supported. TestFlight participation and App Store approval are not yet achieved.
