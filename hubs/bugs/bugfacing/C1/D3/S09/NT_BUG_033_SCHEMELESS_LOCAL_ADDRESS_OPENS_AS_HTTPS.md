# NT-BUG-033 — a local HTTP address opens as HTTPS

id: NT-BUG-033
family: NAV
status: OBSERVED
date: 2026-11-30
found_by: headmate (2026-11-30 brief: the address bar showed HTTPS for a local dev server)
signature: https://127.0.0.1:5343/
source: `_app/_Sources/NhetrinhCore/_Navigation/_Address/_AddressParser.swift:15`
source: `_app/Tests/_NhetrinhCoreTests/_Navigation/_Address/_AddressParserTests.swift:4`
source: `_app/Tests/NhetrinhTests/Page/Outside/TLSFailureTests.swift:7`
source: `_app/_Sources/_Nhetrinh/_Browser/_Window/BrowserWindowController+WebKit.swift:36`
source: `_app/_Sources/_Nhetrinh/_Browser/Page/LoadFailure.swift:21`
observed: a local dev server answered HTTP 200; an HTTPS handshake failed. The headmate saw a white page and
  a partly filled loading bar. The test did not reproduce that white page.
links: fix=yes lesson=no evidence=no toolgap=none
cause: NT-NAV-014

## Steps

1. Serve a page over plain HTTP on a local port.
2. Type `127.0.0.1:<port>` in the address bar and submit it.

Expected: the address becomes `http://127.0.0.1:<port>/` and the page loads.
Observed: the parser chose HTTPS. The headmate's local server accepted HTTP only.

## Cause and family

`AddressParser.url` gave every scheme-free host an HTTPS prefix. The red test proved this for IPv4 and
`localhost`; it searched for `[::1]`. The family is scheme-free local hosts: IPv4, IPv6, and `localhost`.
An explicit HTTPS URL stays HTTPS. A named host still defaults to HTTPS.

## Fix and proof

The parser now chooses HTTP for a valid IP address or exact `localhost`. The parameterized test covers IPv4,
IPv6, `localhost`, a named host, and explicit HTTPS. It failed in three local cases before the fix, passed
afterward, then failed in five cases when the local choice was mutated back to HTTPS. The mutation was removed.

The WebKit test loaded an HTTPS URL against a plain HTTP listener. It showed nhetrinh's generic error page,
ended loading, and showed Retry. The challenge handler uses WebKit's default trust handling; the navigation
failure callback calls `showErrorPage`. A white page with stuck progress was not reproduced by this test.
The installed app was not started or read back, so its exact failure state remains not proven here.

Gates: `python3 _app/scripts/conventions/_check.py` returned `conventions: 600 files, 0 violations`.
`nice -n 10 _app/scripts/test.sh` returned `Test run with 262 tests in 8 suites passed` (exit 0).

Read back: R56 PASS on the installed `47986ea` and on the `47986ea+` (p11/history with NT-READBACK-1), 2026-12-01 18:00: `127.0.0.1:<port>/page/5`
typed without a scheme loaded "nhetrinh test 5" at `http://127.0.0.1:<port>/page/5`. Not run red (the build
before the fix is not kept).

## The white page (part b), 2026-12-01

Not reproduced, cause not proven. `TLSFailureTests` uses a server that answers and closes at once: the error page
shows. Candidate: the local dev server held the TLS connection without an answer, so WebKit waited for its load
timeout (a white page, a partly filled bar) before any error. Check next time with the server up:
`curl -sk -m 70 -o /dev/null -w '%{time_total} %{errormsg}' https://127.0.0.1:<port>/` (long = it holds).
On 2026-12-01 the server was down (`curl` exit 7), so it was not measured.

The fix is on this branch, not on `master`; status stays OBSERVED until merge and readback.
