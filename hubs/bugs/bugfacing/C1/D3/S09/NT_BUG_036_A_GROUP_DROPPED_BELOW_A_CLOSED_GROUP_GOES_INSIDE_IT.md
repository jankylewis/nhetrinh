# NT-BUG-036 — a group dropped below a closed group goes inside it

id: NT-BUG-036
family: UIX
status: OBSERVED
date: 2026-12-10
found_by: headmate (2026-12-10, group names changed: "drag Notes group to between Work and Docs ... why Notes has to be the child of Work?")
signature: the dragged group lands as the first child of the closed group above the gap; that group is left open
source: `_app/_Sources/_Nhetrinh/UI/_Sidebar/SidebarView+Outline.swift` (`folderToggled`, `dropTarget`)
source: `_app/Tests/NhetrinhTests/Tabs/Lifecycle/Groups/GroupClickTests.swift` (`aDragKeepsAClosedGroupClosedAndDropsAfterIt`)
observed: top level Work (closed, 1 tab), Docs (closed), Notes (closed). The headmate dragged Notes to the gap
  between Work and Docs, and the drop always put Notes inside Work, as its first item, with Work open.
links: fix=yes lesson=no evidence=no toolgap=none

## Expected

A drop in the gap between two closed groups puts the dragged item between them, at their level: Work, Notes,
Docs. A drop on a group's row still puts it inside that group, at its end.

## Cause (proven by the mutation run of the fix's test)

1. During a drag, the outline opens a closed group under the pointer after a short pause (AppKit
   spring-loading). `folderToggled` took that opening as the user's own and saved Work as open in the tree.
2. With Work open, the gap below its row is "Work, child 0" for the outline, so the drop went inside Work.
3. Nothing put Work back to closed after the drag.

Not proven: the exact pause or pointer path at the headmate's drag (the readback cannot drag, D18).
