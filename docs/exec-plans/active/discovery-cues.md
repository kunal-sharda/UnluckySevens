# Player and edition discovery previews (#55)

## Execution Settings
- Validation profile: `standard`
- Delivery posture: `checkpointed`
- Rationale: Owner requests visual options before implementation. Temporary DEBUG-only real component mockups. No persistence or shipping changes.

## Locked proof
Two native iPhone 17 Large captures, four-player table and editable invitation via scoped UX Lab fixture tests. Verify tab detail open and edition switch, no new tap targets. Two visual rounds maximum and at most two diagnosed harness retries. Remove temporary overlays and fixture code after capture. Pause for user approval before production, fresh review or gate.

<!-- verification-contract:start -->
| ID | Class | Source | Acceptance | Verification | Evidence | Status | Rationale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| DC-001 | observable | owner | Two usable preview states | Native captures and taps | report:previews | pass | Visual only |
| DC-002 | judgment | owner | Approve before wiring | Owner review | report:approval | pending | No rollout |
<!-- verification-contract:end -->
<!-- fresh-review:start -->
| Reviewer | Required | Verdict | Evidence |
| --- | --- | --- | --- |
| constraint-auditor | yes | pending | report:post-approval |
<!-- fresh-review:end -->

## Progress
Preview proof locked. Awaiting captures.

2026-12-31: Initial harness build succeeded, but fresh simulator migration was followed by stalled Messages prelaunch (no tests started). Stopped only the affected simulator. Retry using the migrated target, serialized after the unit lane.

Attempt 2 passed both native routes at Large on the dedicated iPhone 17. Matched installed and built e84291bd. Evidence in output/discovery-previews/20261231T052745Z-iphone. Reviewed both attachments. The noninteractive hand and Tap names in the lower gap left You actionable and opened details without changing gameplay evidence. The gap is tight and requires adaptive placement if approved. The subtle capsule and amber swap arrows make the edition label look actionable. Base switched to 5896 with Send Invite still available. Temporary DEBUG visual and fixture edits removed from the isolated checkout. No first-use state, persistence, production code or other device claims. Owner decision pending. No review or completion gate on this checkpoint.

## Round 2
Owner declined the edition treatment. Keep the existing 5896 Easter egg unchanged. Owner found Tap names too prominent. Standard/checkpointed. One four-player Large capture using the same testDiscoverySeats UX Lab route. Preview a quiet inline chevron after each short name with the original compact fallback. No label, hand or new button. Verify You still opens details without changing game evidence. Use an isolated DEBUG checkout, stop after this visual round and at most two diagnosed harness retries. No production wiring, approval review or completion gate.

Round 2 passed on attempt one, iPhone 17 Large, output/discovery-previews/20261231T054210Z-iphone, matched 38da8d25. Inspected the attachment. All four names have a muted chevron, lower gap clear. You opened details with unchanged gameplay evidence. Short names only verified. Removed temporary preview code, checkout and dedicated simulator. No production or edition edits. Player cue awaits owner decision. Only this plan changed. No final review or gate while pending.
