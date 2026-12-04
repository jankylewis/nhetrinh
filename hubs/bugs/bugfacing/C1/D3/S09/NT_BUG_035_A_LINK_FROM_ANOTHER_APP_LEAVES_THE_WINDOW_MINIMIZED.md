# NT-BUG-035 — a link opened from another app leaves the window minimized

id: NT-BUG-035
family: UIX
status: OPEN
date: 2026-12-04
found_by: headmate (2026-12-04: a link clicked in a chat app, nhetrinh the default browser, its window minimized)
signature: the link opens as a tab, but the window stays minimized in the Dock
source: `_app/_Sources/_Nhetrinh/_Browser/Page/Outside/BrowserWindowController+Outside.swift:52`
observed: the window was minimized (⌘M). A link clicked in another app opened in nhetrinh as a new tab, but
  the window stayed in the Dock. Another browser set as the default, minimized the same way, came to the front.
links: fix=no lesson=no evidence=no toolgap=none

## Expected

A link from another app shows nhetrinh's window with the new tab: a minimized window comes back from the Dock,
a hidden app (⌘H) shows, and the window comes to the front (other browsers do this).

## Cause (read from the code, not proven by a test)

`openIncoming` adds the tab and selects it, and does nothing else. No code in the app calls
`deminiaturize`, `makeKeyAndOrderFront` or `NSApp.activate` (grep, 2026-12-04). macOS makes the app
active when it hands over the link, but a minimized window stays in the Dock.

## Fix plan

1. Red first: a test that minimizes the window, hands a link to `openIncoming`, and expects the window
   not minimized and visible (`isMiniaturized == false`, `isVisible`).
2. In `openIncoming`, after the tab is selected: `deminiaturize` the window if it is minimized, then
   `makeKeyAndOrderFront` and activate the app. Check the hidden-app (⌘H) case too.
3. Readback: a step that minimizes the window, opens a link through Launch Services, and reads the window
   back (not minimized, front).
