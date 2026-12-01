# NT-GAT-017 — R48 and R50 fail with the screen locked

id: NT-GAT-017
family: GAT
status: OPEN
date: 2026-12-01
found_by: readback (full readback of `p11/history` on the installed `47986ea+`, 2026-12-01 18:05)
signature: R48 FAIL: View > Toggle Sidebar: after 5 s the sidebar is shown, not hidden
signature: R50 FAIL: the toolbar's toggle: after 5 s the sidebar is shown, not hidden
source: `_app/_Sources/_Nhetrinh/_Browser/_Window/Chrome/BrowserWindowController+Actions.swift:39`
source: `_app/_Sources/NhetrinhReadback/_Steps/Tabs/Sidebar/ToggleStep.swift:47`
observed: R48 and R50 FAIL 2 of 2 each (full run and a rerun), the screen locked and the display asleep.
  Both passed on 2026-11-22 (`_PLAN.md` P8/P11 rows); the same run's R26a, R26b said the screen was locked.
links: fix=yes lesson=no evidence=no toolgap=none

## What is known

The toggle collapses the sidebar through the animator (`sideItem?.animator().isCollapsed.toggle()`). The steps
read the sidebar's width for 5 s. A user toggles with the screen on; nothing here shows a user-facing bug.

## Mechanism

Not proven. Candidate: with the display asleep the collapse animation does not run to its end, so the width
stays. Ruled out (2026-12-01 18:26): a change in the app. `cd9b848`, which passed R48 on 2026-11-22, FAILS it
now the same way ("after 5 s the sidebar is shown"). R50 on `cd9b848` stopped earlier ("the sidebar's or the
web view's frame: not read"): that build's probe has no frame fields, so it says nothing here.

## Next

Rerun R48 and R50 with the screen on. If they pass, this is a readback condition: make the steps say NOT READ
BACK when the screen is locked, as R26a and R26b do. If they fail, it is an app bug to open.

## Changed 2026-12-01 18:30

`ToggleStep.missed`: a toggle that did not land is NOT READ BACK when the screen is locked or the display asleep
(`Focus.screenNow`, as R26a and R26b), FAIL otherwise. Test `aToggleThatDidNotLandWithTheScreenOffIsNotReadBack`
red first (no `missed`), green, and a mutation (FAIL when locked) turned it red. On the installed app, screen
locked: R48 NOT READ BACK; R50 alone NOT READ BACK 2 of 2. R50 right after R48 in one run read
"the sidebar's or the web view's frame: not read": R48's toggle, stopped halfway, leaves the sidebar for R50.
Still OPEN: no screen-on run yet.

## Same run

R18 (Stop) FAIL 1 of 2 ("after Stop: loading true"), PASS on the rerun: a flake, cause not proven.
