# NT-GAT-016 — Test run ended in an unattributed fatal error

id: NT-GAT-016
family: GAT
status: OPEN
date: 2026-11-28
found_by: self-test (first test.sh run on the combined branch during NT-RULING-1)
signature: error: fatalError
source: NT-RULING-1 self-test report, first combined-branch run and rerun (2026-11-28)
source: NT-FLAKE-1 self-test report, five sequential combined-branch runs (2026-11-28)
source: matemaster loop on p12/combine 8ba69c6, two full runs with logs kept (2026-12-01)
observed: the first run exited 1 with final line `error: fatalError`; its rerun exited 0
links: fix=no lesson=no evidence=no toolgap=none

## What is known

The first failing run's detailed output was not retained. The failing test name is not proven.
The underlying fatal error message is not proven; `error: fatalError` is only the retained footer.
The immediate rerun passed. Five more sequential `nice -n 10 _app/scripts/test.sh` runs passed,
each with 276 tests in 8 suites and exit 0. No fatal line appeared in those five runs.
On 2026-12-01 two more full runs on `p12/combine` at `8ba69c6` passed (exit 0, no `fatalError` line, logs
kept); the loop was stopped after run 2 to free the machine for the readback. So far: 1 crash in 9 runs.

## Mechanism

Not proven. The first run might have failed during build or test execution; the retained footer
cannot tell which. No source line or test can be assigned to this finding yet.

## Confirm next time

Retain merged stdout and stderr from the full `test.sh` run, its exit code, and the lines around
the first fatal error. Name a test only if that output identifies it. Then compare repeated runs
at the same revision before claiming a cause or fix.
