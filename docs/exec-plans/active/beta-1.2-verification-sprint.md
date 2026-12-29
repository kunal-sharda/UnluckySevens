# Beta 1.2 verification sprint

## Purpose and Outcome
Decide which of #13, #14, #19 and #26 can close under the pre-launch [QA policy](../../quality/qa.md#issue-closure-and-visible-evidence-status) at 9d9d403. Report product and evidence gaps separately. Verification and test coverage only. No product changes. Preserve the unrelated build guide work.

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: Cross-ticket simulator and model verification with independently reviewable results. No new visual direction or product design.

## Locked proof and boundaries
Use current issue summaries over superseded preview directions. #13 uses the executable-only chooser and separate read-only Build Costs. #14 requires purchase timing and independent owned inspection. #19 uses corner tabs and the local private breakdown. #26 uses the manual info, Rules and Build Costs routes, without a separate hub or Strategy. Compare the existing evidence in [tips](gameplay-tips-integration.md), [awards](knight-award-polish.md), [table](approved-table-ui-integration.md) and [player details](player-details-integration.md) with the current production routes. The original preview-cost fixture does not prove a production purchase blocker.

- Run the Core game package tests for rules, availability, private scores, awards and transitions. Run focused Messages tests for presentation, costs, purchases, private Dev states, details, recap, tutorial and projection. Add missing focused coverage in those suites as needed.
- In Messages use the canonical screenshot harness with a production mixed-availability journey at Large and accessibility-medium on iPhone 17. Check the actual 4-player long-name table, Road/City versus Settlement, complete reference costs, blocked Dev purchase and separate owned access. Compare board mount, frame and action evidence across inspection. Capture and inspect controls, readable labels, overflow and privacy. Source-check off-turn/forced and compact routes. Prior simulator proof covers the 3-seat and setup cases, legal purchase, teaching cadence, private score, drafts, selection and reference. No physical-device or uncoached acceptance implied.
- Classify product failures as ticket findings. No retries of real defects. Inspect failed summary, runner activity, hierarchy and still and log before at most two targeted harness reruns per failure. Preserve separate evidence for passing subchecks. Run make build, doc freshness, diff, constraint, behavioral and UX reviews, simulator cleanup and make completion-gate. Verification rows cover the accuracy of the audit, not blanket issue closure. Keep unresolved acceptance open in GitHub. Record any deferred device scenario in #8 before closing.

## Verification Contract
<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| VS-001 | mechanical | #13 #14 #19 #26 | Establish canonical and presentation coverage and remaining gaps | Core and Messages tests and scoped source audit | report:model | pass | No rules changes |
| VS-002 | observable | #13 #14 | Exercise mixed availability, inspection and safe return at both sizes | Production controls, accessibility assertions and two simulator journeys | report:mixed | pass | No preview panel |
| VS-003 | judgment | #19 #26 | Inspect identity, readable score, help and content limits | Native captures, prior phase evidence, current source | report:surfaces | pass | Record gaps explicitly |
| VS-004 | mechanical | QA and owner | Map acceptance to evidence, isolate open defects and follow-up coverage | Review the four decisions against current ticket requirements | report:dispositions | pass | No blanket closure |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:sprint_contract |
| behavioral | yes | pass | report:sprint_behavior |
| product-ux | yes | pass | report:sprint_ux |
| architecture | no | not-applicable | No runtime changes |
<!-- fresh-review:end -->

## Living Record
Proof set locked after reading the four current GitHub issues and the related plans. Implement tests only. The separate controls practice and new-player observation remain outside this local sprint.

- Core passed 184 tests with zero failures. Large attempt 1 stopped on the first seat. The test summary, activity, hierarchy and screen confirm the local value includes “current turn”. Correct the expected accessible value to include the active turn and retain the other three exact checks for attempt 2.

### Source findings
- #13. The contract now separates Build Costs and executable-only Build. The screen model still derives a reason for each piece. GameAvailableBuildChooserView filters disabled items and GameBuildCostReferenceView uses static Core costs, so the current pair of surfaces does not explain an unavailable Settlement. Blocker text in an unused layout or a passing model test cannot establish this.
- #14. In GameShellView a robber move or victim choice can leave the shared hand visible while both the owned stack and hand hit testing are disabled. LobbyDriverViewModel and GameDevCardPanelModelBuilder also restrict forced steps. Preventing a play is correct. This does not satisfy independent read-only inspection. The compact owned status also needs to distinguish waiting for another turn from having spent this turn's action.
- #26. GameRulesReferenceView and GameTutorialStep describe the reversed second round but omit the shuffled first order. Rules gives a blanket wait instruction for newly bought cards without the immediate hidden VP exception. The optional strategy page and a separate reference hub are superseded. Prior phase evidence in the linked tips plan still applies.

- Large attempt 2 passed (iPhone 17, production controls in the long-username-players test state, output/sprint-large-2, matching built/installed extension hash 19a45a544396). Five ordered attachments show four score tabs within the ocean, all four planning costs, Road and City only, disabled Buy with “Need 1 Sheep”, and an independently opened owned spread with ready Knight and two hidden VP. The board, mount and action evidence remained stable. Names shorten visually while each full accessibility label, score and 44pt target remain available.
- Behavioral review confirmed the #13 and #14 reachability gaps. The closed hand stack announces earlier inventory as playable, including VP and cards held off turn (GameScreenModelBuilder.makeOwnedDevCards and GamePhysicalTurnActionSpreadView.ownedDevAccessibilityValue). The off-turn robber path can also present an unresponsive stack because the view and underlying mode disagree. These are source findings, not spoken VoiceOver or off-turn device observations. The test for required actions checks non-execution only. Score snapshots test both ownership assignments, while Core tests exercise actual award transitions.

- Accessibility Medium attempt 1 passed (output/sprint-accessibility-medium-1). Same built/installed hash as Large. The manifest records restoration to Large. The matching five native captures show intact costs, buy reason and owned access. The purchase sheet uses excess vertical space. The surrounding Bank, Dev Cards, End turn, Build Costs and Choose a Dev Card labels visibly truncate. A successful hit test and full accessibility string do not prove that the displayed text fits.
- #19. Both four-seat runs returned You 5 (current turn), LongestRoadEnjoyer 2, DefinitelyNotTheRobber 2 and brick_bandit 0. All four nonoverlapping score targets stayed within the board. At Accessibility Medium, names shorten to Longe…, Defini… and brick_…. The single digits remain visible. Those samples are distinct. They cannot establish legibility for identical prefixes, localization, double digits or color-independent turn identification. MessagesRootView treats transcript and compact fresh launch separately. The two installed runs are expanded table evidence only. A small phone by itself does not prove compact Messages behavior.

### Dispositions and proof
- Model results. 100 focused Messages tests passed with zero failures across the 12 selected suites for purchases, card models and interaction, screen and player details, normal turn, mode, header prompts, tutorial steps and composition, preferences and shell projection. The five new tests cover nine purchase combinations, piece blocker wording, private off-turn card data, non-execution during required actions and public score ownership changes. Core's 184 tests passed separately. The mixed journey closes Costs, cancels Build and closes Buy. It checks the unchanged board with owned cards open, without testing dismissal of that final spread.
- #13, partial. Keep open for the missing accessible piece reason and truncated entry labels. Preserve the action-only chooser. #14, partial. Keep open for forced read-only access, the misleading stack announcement, held reasons and enlarged-text labels. The 10pt/9pt owned captions remain small. Finish pre/post-roll, spent, forced and off-turn interaction coverage and the existing #8 discovery observation.
- #19, implemented with scoped proof. Keep open for remaining host, localization, common-prefix, larger score and color-independent identification checks with #42 and #22. No score math defect demonstrated. #26, partial. Align setup and VP guidance, then finish the phase, dismissal, focus and accessibility matrix. The prior manual-help results do not cover all contexts. No source closure or new deferred field row.
- Fresh behavioral review (sprint_behavior) inspected the test changes, screen projection, Core inventory queries, shell routes and card panel. Fresh product UX review (sprint_ux) inspected the ten original captures, info route and help sources. Both accepted the audit with the limits above.
- The extension build, doc freshness and whitespace checks passed. The iPhone was shut down. No booted devices or running Simulator app remained. Unrelated local changes to the DEBUG portrait build guide, assets and its plan were left untouched. The production-control test used the ordinary compact reference, without the portrait preview flag. QA now documents the reusable catalog. No product, design, protocol or architecture changes.
- Scope note for #14 from the constraint review. Capture 04 covers central hexes at both sizes. The geometry assertions run after closing Buy. They establish safe return, not an unobstructed board while buying. Review that layout separately from the approved owned-card direction. Empty-deck coverage here is model-level only. The actual empty-pile interaction still needs simulator proof.
- Fresh constraint audit (sprint_contract) passed VS-001 through VS-004 against the four issue criteria, owner docs, scoped diff, raw test logs, manifests, result bundles and selected screenshots. No ticket met its full closure requirements.
- The sprint contract passed. The repository completion gate stopped in harness-audit on pre-existing profile/rationale and required-reviewer errors and four unowned iPad workbench files (stamp-originals.zip, tree-and-road.png, tree-and-road.pdf, stamps-and-drawing-ideas.zip). The scoped build and checks ran separately. Do not interpret this sprint as a green repository gate or release acceptance.
