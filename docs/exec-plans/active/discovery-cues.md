# Player and edition discovery previews (#55)

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `direct`
- Rationale: Owner approved the second-round nameplate chevrons after the checkpoint. Leave edition switching unchanged.

## Preview proof
Two native iPhone 17 Large captures, four-player table and editable invitation via scoped UX Lab fixture tests. Verify tab detail open and edition switch, no new tap targets. Two visual rounds maximum and at most two diagnosed harness retries. Remove temporary overlays and fixture code after capture. Pause for user approval before production, fresh review or gate.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| DC-001 | observable | owner | Two usable preview states | Native captures and taps | report:previews | pass | Visual only |
| DC-002 | judgment | owner | Approve before wiring | Owner review | report:approval | pass | Round 2 chevrons only |
| DC-003 | observable | owner, DESIGN | Approved inline chevrons yield to names and scores, preserve accessible buttons and details | Inspect native four and six seat journeys and compare source to preview | report:production | pass | No new action |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pass | report:chevron-review |
| product-ux | yes | pass | report:chevron-review |
| behavioral | yes | pass | report:chevron-review |
<!-- fresh-review:end -->

## Progress
Preview proof locked. Awaiting captures.

2026-12-31: Initial harness build succeeded, but fresh simulator migration was followed by stalled Messages prelaunch (no tests started). Stopped only the affected simulator. Retry using the migrated target, serialized after the unit lane.

Attempt 2 passed both native routes at Large on the dedicated iPhone 17. Matched installed and built e84291bd. Evidence in output/discovery-previews/20261231T052745Z-iphone. Reviewed both attachments. The noninteractive hand and Tap names in the lower gap left You actionable and opened details without changing gameplay evidence. The gap is tight and requires adaptive placement if approved. The subtle capsule and amber swap arrows make the edition label look actionable. Base switched to 5896 with Send Invite still available. Temporary DEBUG visual and fixture edits removed from the isolated checkout. No first-use state, persistence, production code or other device claims. Owner decision pending. No review or completion gate on this checkpoint.

## Round 2
Owner declined the edition treatment. Keep the existing 5896 Easter egg unchanged. Owner found Tap names too prominent. Standard/checkpointed. One four-player Large capture using the same testDiscoverySeats UX Lab route. Preview a quiet inline chevron after each short name with the original compact fallback. No label, hand or new button. Verify You still opens details without changing game evidence. Use an isolated DEBUG checkout, stop after this visual round and at most two diagnosed harness retries. No production wiring, approval review or completion gate.

Round 2 passed on attempt one, iPhone 17 Large, output/discovery-previews/20261231T054210Z-iphone, matched 38da8d25. Inspected the attachment. All four names have a muted chevron, lower gap clear. You opened details with unchanged gameplay evidence. Short names only verified. Removed temporary preview code, checkout and dedicated simulator. No production or edition edits. Player cue awaits owner decision. Only this plan changed. No final review or gate while pending.

## Production proof locked before implementation
Owner approved the quiet chevrons. Standard/direct. Use the existing shared name layout with full-name and compact fallbacks. No changes to lobby, tap actions, tip history or score logic. Run testStandingsIdentityAndScoreFit and testWoodCornerTabsScoreBadgeSix on iPhone 17 Large, inspect the three attachments and verify full labels, score privacy, board continuity and detail actions. Initial run plus at most two diagnosed retries. Check DEBUG-free source against approved preview, update DESIGN, run doc freshness and fresh constraint, behavioral and UX reviews. Standard completion gate on matching clean diff with existing evidence linked to isolate unrelated design scratch. No hardware or release claim.

Attempt one (055413) stopped before XCTest during concurrent simulator work with error 405, Shutting Down. Retry on dedicated clone after concurrent mixed-purchase run exits, with target-only resets.

Attempt 2 (output/ui-screenshot-harness/20261231T060044Z-iphone) passed both production routes at Large with matching cc4153e5 hashes. Inspected three attachments. The two similar names keep their suffixes without chevrons, the Japanese name and You show the cue, and 10 fits. All four accessible names and scores, nonoverlap, owner-only breakdown, opponent details, stable board frame/mount and unchanged game actions passed. The six-seat fixture preserves full accessible names, short-name chevrons and 44pt targets. Long names use the existing compact fallback. SwiftUI content matches the approved preview without DEBUG gating. The decorative mark adds no new action or accessibility element. Both used simulators confirmed shut down, temporary clone removed and Simulator absent.

DESIGN owns the new visual guidance. The product flow, edition Easter egg, rules, protocols, QA procedures and history are unaffected.

Fresh independent review passed without blockers. Constraint auditor verified DC-001–003 against the approved preview, production diff, manifests and two XCTest bundles. Behavioral review verified accessible labels, targets, private scores, detail taps and continuity. Product UX compared all three captures to the approved preview and confirmed suffixes, compact fallback and two-digit scores.

Standard completion gate passed on the matching scoped diff at 13b5f1b with existing verification output linked. Contract, harness audit, doc freshness, generation and simulator build passed. No other active slice included.
