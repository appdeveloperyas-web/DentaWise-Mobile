# 10 — Launch and first-user acquisition plan

Product lead: Yasaman Azizi. Targets and channels below are hypotheses, not achieved metrics. Initial market: English-speaking people in Canada who budget for dental care; particularly households comparing benefit balances and planning a dental visit. No sensitive data, paid media, tracking SDK, insurer information, spam, fake reviews or outreach sent in this phase. Use opt-in and consent. The web preview is already public for fictional-data trials; keep beta labels until production approval.

## Positioning and promise
**Know what a dental visit could cost before you book.** Transparent estimate and benefit planning, not insurance verification or medical advice. The launch claim must match the final app. No guaranteed savings, actual coverage, insurer affiliation or clinical recommendation. Lead with one clear task rather than a list of features.

## 30-day, zero paid media plan
| Period | Action | Proposed target | Verification |
|---|---|---|---|
| Week 1 (prelaunch) | Moderate 5 usability sessions using fictional data; recruit voluntary adult participants from personal/college network | 5 sessions; ≥4/5 complete key tasks unaided; ≥5/5 understand estimate limitations and find deletion | Anonymized task sheet; no identifiers or clinical inputs |
| Week 2 (beta) | After developer membership and TestFlight approval, invite 10–20 willing testers; collect issues and opt-in feedback | 10 active testers, 5 actionable themes, 0 unresolved critical bugs | TestFlight metrics/feedback and de-identified notes |
| Week 3 (launch only after review) | Canada-first store listing: screenshot order dashboard, cost estimate, benefits, expenses, privacy; keyword optimization; post product story on LinkedIn and personal portfolio with live App Store link; 2 short demo clips with fictional data | 100 product-page views, 20 first-time downloads (goals, not forecasts) | App Store Connect Analytics, source/territory where available; public posts only if explicitly approved |
| Week 4 | With community moderators' permission, share useful dental-budgeting calculator examples with local/newcomer/student groups; ask opted-in users what helped; iterate on highest-priority finding | Cumulative 100 first-time downloads as stretch target; ≥5 authentic feedback responses | App Store Connect first-time downloads, feedback and revisited case-study results |

## First 100 users: channels and practical offer
1. Start with real usability interviews; ask each participant if they want a TestFlight invitation, not for personal records or their employer/insurer. No automatic follow-up unless approved.
2. LinkedIn / portfolio: write that you identified a problem from five exploratory interviews, built and tested the MVP, and are looking for voluntary beta feedback. Show screen recording of fictional estimates, never real records. Use #ProductManagement #DigitalHealth only if accurate; call an offline calculator a planning tool rather than health service.
3. Post educational micro-content in personal social profiles: how to read an estimate, explain deductible vs. annual limit, or compare two fictional quotes. Link the actual reviewed product or beta clearly accordingly. Keep education general; users confirm specifics with professionals.
4. Reach local student/newcomer organizations and dental-care community moderators individually for permission before sharing (no mass DMs, scraping or fabricated partnership). No paid services or ad campaigns.
5. App Store search: limited, relevant keywords, truthful name/subtitle/screenshots, localized Canadian English. Once enough impressions accrue, use Apple's built-in product-page optimization to compare truthful screenshot variants. Do not buy reviews or offer incentives for positive ratings.

## Measurement and decision rules
- Acquisition funnel: product page impressions → unique visitors → first-time downloads; define conversion = first-time downloads / product-page visitors (use the same territory/time/campaign scopes; reconcile Apple's analytics definitions). Targets are planning hypotheses, not baselines. Use Apple's aggregated analytics once available; no in-app tracking enabled. Monitor weekly.
- Activation: anonymous moderated session completed first estimate; no private fields or telemetry. Beta target ≥80% unaided (n=5 exploratory, not statistically representative). In-product activation/retention cannot be precisely measured without separate privacy-approved instrumentation; don't invent them. TestFlight feedback and Apple's aggregate usage metrics, where available, are distinct from activation.
- If user cannot explain estimate limitations or a critical calculation fails, pause launch and fix. If visibility is low, improve distribution and first screenshot; if conversion is low, interview users before changing positioning. Assess after 30 days; do not treat downloads alone as PMF.
- Weekly PM log: date, hypothesis, channel, action, impressions/visits/downloads (actual source), feedback themes, decision, owner/next deadline. Keep participant records anonymized, do not post identities or health data. Record actual observed numbers only.

## Example invitation (draft, not sent)
I'm building DentaWise, a dental-cost planning prototype for Canada. I'd love 10 minutes of feedback on the experience using fictional sample data only—no insurance account or personal details needed. If you're interested, try the preview here: https://appdeveloperyas-web.github.io/DentaWise-Mobile/. Tell me which part felt confusing or useful.

## Example launch message (draft; only after public app is approved and link verified)
I built DentaWise after exploring why dental costs can be difficult to plan for. It's an independent planning tool, not connected to insurers. It helps you estimate a possible out-of-pocket cost and organize planning assumptions. If you've ever wanted more clarity before your dental visit, I'd love your feedback. [Verified App Store link after release]

References: [Creating your product page](https://developer.apple.com/app-store/product-page/), [App Store Analytics and product-page tests](https://developer.apple.com/help/app-store-connect-analytics/acquisition/product-page-optimization).
