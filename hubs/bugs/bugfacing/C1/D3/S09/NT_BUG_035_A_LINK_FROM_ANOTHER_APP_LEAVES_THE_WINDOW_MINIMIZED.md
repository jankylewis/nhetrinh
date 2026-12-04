# NT-BUG-035 — a link opened from another app leaves the window minimized

id: NT-BUG-035
family: UIX
status: OBSERVED
date: 2026-12-04
found_by: headmate (2026-12-04: a link clicked in a chat app, nhetrinh the default browser, its window minimized)
signature: the link opens as a tab, but the window stays minimized in the Dock
source: `_app/_Sources/_Nhetrinh/_Browser/Page/Outside/BrowserWindowController+Outside.swift:52`
source: `_app/_Sources/_Nhetrinh/Support/Screen.swift` (`AppKitScreen.restore`)
source: `_app/Tests/NhetrinhTests/Page/Outside/IncomingTests.swift` (`aLinkFromAnotherAppRestoresTheWindow`)
observed: the window was minimized (⌘M). A link clicked in another app opened in nhetrinh as a new tab, but
  the window stayed in the Dock. Another browser set as the default, minimized the same way, came to the front.
links: fix=yes lesson=no evidence=no toolgap=none

## Expected

A link from another app shows nhetrinh's window with the new tab: a minimized window comes back from the Dock,
a hidden app (⌘H) shows, and the window comes to the front (other browsers do this).

## Cause (read from the code, not proven by a test)

`openIncoming` adds the tab and selects it, and does nothing else. No code in the app calls
`deminiaturize`, `makeKeyAndOrderFront` or `NSApp.activate` (grep, 2026-12-04). macOS makes the app
active when it hands over the link, but a minimized window stays in the Dock.

## Fix (2026-12-04)

`openIncoming` asks the screen to restore the window after the tab is selected. The launched app's screen
(`AppKitScreen.restore`) unhides the app and deminiaturizes the window, and takes no focus itself (`open -g`
keeps nhetrinh in the background, D18; a normal click: macOS makes the app active).
- Unit test `aLinkFromAnotherAppRestoresTheWindow`: red (does not compile, then the seam alone: nothing
  restored), green with the call. Removing the call is the red state, so it doubles as the mutation check.
- Readback R60 (new): Window > Minimize, then `open -g -b <bundle id> <url>`. On the installed `e05afbf`:
  FAIL "minimized true" (the bug, in the real app). On the installed `26d4207+`: PASS; R35 and R46 PASS too.
- Family (2026-12-04), every way a link reaches nhetrinh:
  - Handoff: unit test `aPageHandedOffBringsTheWindowBack` (green; red with the restore call removed).
  - R61 (new): hidden with ⌘H (probe `window("Hide")`), then a link: the window shows again. PASS. Not run red.
  - R62 (new): nhetrinh not running, a link starts it: the window shows with the link's tab. PASS.
  - R60 had no guard against a second nhetrinh (its link could reach the headmate's app): now shares R35's
    `IncomingStep.onlyOurs`.
  - Not read back: a window in another Space or full screen (needs the screen; not proven).

Status OBSERVED: the fix is on `p11/history`, not on `master` yet.
