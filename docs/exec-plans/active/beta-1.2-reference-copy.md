# Beta 1.2 Rules and walkthrough wording

> Superseded in part by [the standalone walkthrough removal](beta-1.2-retire-walkthrough.md). The lobby now has a single Settings button below the primary action. Rules and contextual tips remain available. Earlier captures and checks below describe the previous build.

## Purpose and Outcome
Address the two approved [#26](https://github.com/kunal-sharda/UnluckySevens/issues/26) wording issues from the [verification sprint](beta-1.2-verification-sprint.md). Keep [Rules and Tutorial](../../product-specs/ui-flows.md#settings-rules-and-tutorial-tips) navigation, gameplay, automatic tips and #13 unchanged.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: approved player-facing copy correction using existing surfaces. No new design or game behavior.

## Locked proof
Correct both setup order and Dev timing in Rules and the walkthrough, including visible callouts and accessible guidance. Keep setup resource and road instructions, the one-card limit and passive VP. Update stale assertions. Run GameTutorialStepTests and GameTutorialStateComposerTests. Drive a focused ready-lobby Messages screenshot catalog via the QA runner on iPhone 17 at Large and Accessibility Medium. Open both topics and return to Settings, inspect walkthrough steps 1 and 14, exit to lobby. Check the text, fit and navigation in native evidence. Initial run and at most two diagnosed harness corrections per route, no retries of product failures. Run build, diff, doc freshness, fresh constraint and product UX review, simulator cleanup and completion gate. No gameplay, distributed state, #13 redesign or full #26 phase matrix in scope.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| RC-001 | mechanical | #26 | Guidance and callouts reflect shuffled then reversed setup, non-VP waiting and immediate VP | Source audit and focused tests | report:copy | pass | No rule changes |
| RC-002 | observable | #26 | Both expanded Rules topics and corresponding walkthrough instructions are reachable and dismissible | Two installed Messages journeys | report:journeys | pass | Ordinary lobby entry |
| RC-003 | judgment | #26 | Wording reads clearly at normal and accessibility text sizes | Inspect native captures at both sizes | report:fit | pass | Keep the existing UI |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:copy26_constraint |
| product-ux | yes | pass | report:copy26_ux |
| behavioral | no | not-applicable | Copy only, existing navigation and state unchanged |
| architecture | no | not-applicable | No boundary changes |
<!-- fresh-review:end -->

## Living Record
Proof locked before edits. The standalone Dev step repeats the broad wait rule, so fix it alongside Rules. Preserve unrelated local preview edits and simulator sessions.

- Large attempt 1 stopped after expanding Setup. Reviewed the summary, runner log, activity, available hierarchy attachments and simulator still. XCTest rejected the long identifier before evaluating the text. Use an exact label predicate for the two long paragraphs and scroll the identified Rules surface directly. No app change or acceptance change.
- Large attempt 2 passed. The isolated Integration iPhone 17 run (output/rules26-large-2, matching built/installed a4e670399366) opened and read both Rules paragraphs, returned through Settings, verified both walkthrough callouts and exited to the ready lobby. All four native attachments show the changed text in full. At step 14 the bubble sits over the lower local seat, separate from the hand. The navigation and bubble layout are unchanged.
- 2026-12-28 amendment before edits. The first Accessibility Medium journey passed the text and navigation assertions (output/rules26-accessibility-medium-1). Visual inspection for RC-003 found the same shuffle sentence twice and repeated Dev timing in the ordered guide before the numbered callouts. The extra Dev text also covered more of the cards. Limit the correction to the two ordered-guide introductions. Retain full progress hints, normal callouts and Rules. Verify these introductions in the model tests and rerun only the affected accessibility route for a clean final visual check. The original Large route remains unchanged.
- Separate discovery from the owner's question about the older tutorial. MessagesRootView.showTutorial still presents GameTutorialView from the production lobby. GameTutorialPreviewView renders the shared shell with allowsContextualHelp false, so the standalone 16-step walkthrough uses numbered callouts instead of the 20 gameplay help topics. Step 5 still asks the player to open an already-visible hand. Track this independently of Rules copy on #26. No replacement, removal, or new curriculum approved here.
- Accessibility Medium attempt 2 stopped before Settings. The summary, runner log, activity and hierarchy show an eight-second DEBUG host style wait after Expand. The still shows the tall ready lobby and the hierarchy records a 402 × 748 usable canvas, but the style expectation did not pass. Exclude this run. For the final bounded retry, isolate the cold launch on the Integration iPhone from the passing Large route, with accessibility-medium and no concurrent unit/build work. Retain the expansion and content assertions.
- Model checks. The final GameTutorialStepTests and GameTutorialStateComposerTests run passed 12 tests with zero failures. The ordered introduction now complements its numbered instructions while progress hints retain the full rule. Normal-size Rules and callouts use the same strings as the Large run. No remaining references to the old setup or blanket wait sentences in MessagesExtension, UI tests or scripts. QA documents the new catalog. Product flows and existing design rules, navigation, preferences, scoring, gameplay, transport and historical plans are unaffected.
- Accessibility Medium attempt 3 passed (output/rules26-accessibility-medium-3, matching built/installed e436b2a1bac8). Inspected the four native attachments. Both expanded topics are readable after scrolling. The ordered guide displays the changed words in full once and returns to the lobby. The existing overlay still occupies the middle of the preview, including some Dev cards, which is a separate limitation of the old walkthrough. This does not verify all walkthrough steps, the broader phase/accessibility matrix, or release readiness.
- The fresh constraint auditor checked the source, docs, tests, matching manifests, result bundles and eight captures. The product UX reviewer checked the native images and copy diff. Both passed the scoped checks and noted the existing overlay limitation. The extension build, doc freshness and diff checks passed. The two test simulators are shut down with no Simulator app running.
- The plan contract passed. The overall completion gate stopped at the unrelated repository harness audit (three existing plan validation errors and unowned bubbles17 and ipad workbench files). No repository-wide or release acceptance claimed.
