# NT-BUG-036 — a group dropped below a closed group goes inside it — fix

id: NT-BUG-036
family: UIX
status: OBSERVED
date: 2026-12-10
source: `_app/_Sources/NhetrinhCore/Tabs/Lifecycle/Tree/TreeSteps.swift` (`TabPath.dropPlace`)
source: `_app/_Sources/_Nhetrinh/UI/_Sidebar/SidebarView+Outline.swift` (drag session, `shouldExpandItem`)
links: fix=yes lesson=no evidence=no toolgap=none

## Change

- While a row is dragged (`SidebarView.dragging`, from the drag session's begin and end), the outline does
  not open a closed group, and an open or close it reports is not saved to the tree. At the drag's end the
  groups are shown as the tree has them (`showTreeExpansion`).
- `TabPath.dropPlace`: a drop the outline proposes among a closed group's children lands after the group,
  at its level. A drop on the group's row still goes to its end; an open group keeps the proposed place.

## Proof

- Core `aDropOnAClosedGroupLandsAfterIt` (5 cases): red (no `dropPlace`, does not compile), then green.
- App `aDragKeepsAClosedGroupClosedAndDropsAfterIt`: green with the fix. Mutation run with the three old
  lines put back: red, 2 issues ("Work" opened, t1 dropped inside Work): the headmate's symptom.
- Full `test.sh`: 161 + 124 (1 known issue, older) + 266 tests passed; conventions 0 violations.
- Not read back: a real pointer drag (D18). The headmate's own drag on the installed build is the readback.

Status OBSERVED: the fix is on `p11/group-drop`, not on `master`.
