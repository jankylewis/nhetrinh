# NT-BUG-034 — a session sign-in comes back after Quit with Remember sign-ins off

id: NT-BUG-034
family: TAB
status: OPEN
date: 2026-12-01
found_by: readback (R51, full readback of `p11/history` on the installed `47986ea+`, 2026-12-01 18:05)
signature: R51 FAIL: switch off: after Quit and a launch the page read "session: readback", not "session: none"
source: `_app/_Sources/NhetrinhReadback/_Steps/Tabs/Tools/Hub/RememberStep.swift:14`
source: `_app/_Sources/NhetrinhCore/Prefs/SignIns/SignInKeeper.swift:26`
observed: R51 FAIL 3 of 3 runs on 2026-12-01 (full run, rerun on `47986ea+`, one run on `cd9b848`). The
  switch-on half passed each time; only the switch-off half fails.
links: fix=no lesson=no evidence=no toolgap=none

## What is known

- `cd9b848` passed R51 on 2026-11-22 (`_PLAN.md` P11 row) and fails it now: the cause is not in the code
  changed since. macOS was not updated between (`softwareupdate --history`: last 27.0.1 on 2026-10-10).
- On 2026-12-01 the screen was locked and the display asleep (R26a, R26b said so in the same run). On
  2026-11-22 it was not proven either way.
- `SignInKeeper.launch` forgets the item and restores 0 when the switch is off; `quit` deletes the item when
  off. So the cookie came back some other way, or the switch was not off at quit. Not proven which.
- The app's `Logger` lines did not show in `log show` (info level not kept): the counts were not read.

## Mechanism

Not proven. Candidates to rule out: the locked screen (the Settings Hub's switch set but the prefs not read at
quit), WebKit keeping the session cookie in its website data, a Keychain item left from an earlier run.

## Next

Rerun R51 with the screen on. If it passes, record the locked screen as the condition (a readback limit, not a
user bug). If it fails, read the keeper's counts (enable the log's info level) before any fix.

## Same run, same condition

R48 and R50 (sidebar toggle) FAIL 2 of 2: after 5 s the sidebar is still shown. The toggle is animated
(`animator().isCollapsed`); with the display asleep the animation may not run. Not proven. R18 FAIL 1 of 2
(Stop: loading still true), PASS on the rerun: a flake, cause not proven.
