# NT-NAV-014 — local host defaults to HTTPS

id: NT-NAV-014
family: NAV
status: OBSERVED
date: 2026-11-30
found_by: headmate (NT-BUG-033 brief, 2026-11-30)
signature: https://127.0.0.1:5343/
source: `_app/_Sources/NhetrinhCore/_Navigation/_Address/_AddressParser.swift:15`
source: `_app/Tests/_NhetrinhCoreTests/_Navigation/_Address/_AddressParserTests.swift:4`
observed: a scheme-free local address became HTTPS against a plain HTTP server.
links: fix=yes lesson=no evidence=no toolgap=none

## Mechanism and family

`AddressParser.url` prefixed HTTPS to every scheme-free host. A local server often serves plain HTTP, so the
browser then requests the wrong protocol. The parser also searched for bracketed IPv6 instead of opening it.
The family includes valid IPv4, valid IPv6, and exact `localhost`, with or without a port or path.

## Fix and check

The parser uses HTTP for that family and HTTPS for named hosts. Explicit schemes are kept. The parameterized
test failed in three local cases before the fix and passed in eleven cases after it. Replacing the local
choice with HTTPS made five cases fail; the real choice was restored. The checker returned 0 violations;
`test.sh` passed 262 tests in 8 suites. The installed app was not read back. The fix has not reached `master`.
