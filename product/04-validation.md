# Validate: research, metrics and tests

Baseline: the preceding Android CI passed 21 automated tests; the new iOS CI verifies current source. Passing automated tests is not evidence of usability or market demand.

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
Manual device tests pending: VoiceOver order/labels, Dynamic Type, color contrast, touch target sizes, keyboard, safe areas, rotation, low-space and reinstall behavior, launch/resume, light/dark appearance. Verify iPad layout if supported. TestFlight participation and App Store approval are not yet achieved.
