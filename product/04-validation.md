# Validate: research, metrics and tests

Verified baseline: [iOS CI run 52388535562](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52388535562) completed analysis without issues, all 23 tests, iPhone simulator launch and unsigned release compilation. Xcode 26.6 and iOS SDK 26.5. Android CI [run 52388104908](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52388104908) also passed 23 tests. Passing automated tests is not evidence of usability or market demand.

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
Additional automated checks for onboarding tap target size, labels, contrast and 200% text scaling have been added; their outcomes are tracked in the new CI run.
Manual device tests pending: VoiceOver order/labels, Dynamic Type, color contrast, touch target sizes, keyboard, safe areas, rotation, low-space and reinstall behavior, launch/resume, light/dark appearance. Verify iPad layout if supported. TestFlight participation and App Store approval are not yet achieved.
