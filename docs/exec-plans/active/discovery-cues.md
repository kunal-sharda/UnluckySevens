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
