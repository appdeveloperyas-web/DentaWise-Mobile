# 09 — Expert QA and pre-usability iteration

Date: 2026-12-28. Product lead: Yasaman Azizi. **This is an expert functional walkthrough, not participant usability research.** Original deployed source `229138c055fd4810fa2f5fcc91de89b591a882c6`, [web preview](https://appdeveloperyas-web.github.io/DentaWise-Mobile/), Windows Chrome, separate fresh incognito session; used only invented sample entries. Normal user browser data was not edited.

## Manual observations (observed, not simulated participant responses)

| Check | Expected | Observed | Result |
|---|---|---|---|
| First launch and sample workspace | Choice displayed; CAD 2,305 household availability | Welcome choices appeared, sample dashboard CAD 2,305 | Pass |
| Estimator | CAD 1,000 quote, eligible CAD 800, 80% and CAD 50 deductible: insurer CAD 600, user CAD 400 | Both exact values, deductible and visible estimate disclaimer | Pass |
| Expense validation | CAD 100 invoice, CAD 120 reimbursement rejected | Error shown; rejected. After changing to CAD 80 the previous error remained visible until Save. | Pass with UX issue Q-01 |
| Add valid expense | CAD 100 invoice and CAD 80 reimbursement: CAD 20 personal cost, CAD 2,225 balance | Fourth expense created, recorded payments CAD 665, out-of-pocket CAD 185, balance CAD 2,225 | Pass |
| Persistence | Reload retains sample expense and balance | CAD 2,225 remained after reload | Pass |
| Benefits breakdown | Starting usage, logged reimbursements, independent plan totals shown | Alex CAD 260 starting usage + CAD 560 logged = CAD 820 used; remaining CAD 1,180 | Pass; potential confusion Q-02 |
| Appointments | Mark one sample visit done and undo | Moved to completed, then planned | Pass |
| Quote comparison | Open Sample Clinic A CAD 180 in estimator | Quote and eligible amount CAD 180; default 80% produced CAD 36 personal cost | Pass |
| Privacy and clear | Find clear through More / Privacy & data / Manage local data; require confirmation | Privacy and Settings accessible; Cancel preserved CAD 2,225; confirmed clear produced 0 plans and CAD 0 | Pass; copy issue Q-03 |
| Cleared state persistence | Reload does not restore deleted sample entries | 0 plans and CAD 0 persisted | Pass |

No human teach-back, task duration, preference, satisfaction, quantitative usability or market-validation result was measured. No browser accessibility audit, Safari device test, physical iPhone test, or external link validation was completed during this pass.

## Prioritized findings and acceptance criteria

| ID | Finding / evidence | Priority | Pre-participant decision and acceptance |
|---|---|---|---|
| Q-01 | Cross-field payment validation error remained after correcting from CAD 120 to CAD 80 | P1, interaction clarity | Re-evaluate the existing error on edits. If the payment is still over the invoice, error remains; correct payment clears immediately; Save still validates and preserves the balance. Regression assertion added. |
| Q-02 | Dashboard used CAD 1,195 (includes opening usage), but expenses aggregate logged CAD 585; plan breakdown explains difference, dashboard says “paid” | P2, comprehension risk | Rename aggregate to “Logged insurer payments,” clarify starting usage resides in Benefits, label aggregate dashboard “used.” Verify labels. Test understanding with participants; no claim of improved comprehension yet. |
| Q-03 | Privacy screen originally described “no server” and app uninstall only, unclear for hosted browser preview | P1, transparency | Clarify no DentaWise backend and browser local storage, hosting technical request metadata, and clearing website data. Preserve fictional-only warning and deletion confirmation. Regression assertions added. |

These small justified fixes are prepared before participant testing; the original calculations, existing design and feature scope are preserved. Updated build and CI outcomes are not assumed until observed in the workflow. Real-user findings can still overturn the wording decisions.

## Iteration retest

First iteration (commit `87370488554628437422f79fbdc8874f17e1abda`) passed 25 standard and 25 Chrome automated tests and [web deployment](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52403837699). In a fresh separate in-app browser session the published dashboard and expenses showed the revised labels; privacy showed browser local storage, host technical metadata and clearing website data. The browser's accessibility semantics could be activated by keyboard, but this is not full accessibility certification. A second observation on the live expense form: after submitting 120 on a 100 invoice and typing 110 incrementally, transient valid values (1, 11) cleared the error and it did not reappear at 110. Correcting to 80 cleared it, but the partial-edit behavior still needed improvement. No record was saved from that retest.

Follow-up change: after any Save attempt, cross-field validation continues across subsequent edits, including transitions from valid back to invalid values. The regression test now covers values 1 → 11 → 110 → 80. Native and browser tests run again; do not assume success before checking CI.

## Participant validation round — not yet conducted

Recruit 5 voluntary participants, test each on a fresh sample workspace and log only P1–P5; use an incognito/private tab or a separate browser profile so personal workspaces are never cleared. Obtain consent for anonymous notes, use the same script and avoid collecting real plan details, records, names, or recordings. See the [moderated kit](07-usability-kit.md). Task success is a hypothesis until observed: at least 4/5 unaided on benefits, estimator, expense; 5/5 correctly explain limitations and find deletion. Collect timing, assistance, observations and a 1–5 ease rating; give no hints until the participant asks or the task is stopped. Retest highest-priority findings after changes.

**Release recommendation:** run the published prototype sessions before deciding on additional features; real insurer integration, physical iPhone/VoiceOver QA, signing, and App Store submission remain gated.
