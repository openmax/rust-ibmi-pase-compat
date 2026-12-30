# Crossterm R2 validation

Date: 2026-12-30.

Status: native PASE laboratory validation and compatibility
kit acceptance completed, with documented limitations.

Accepted implementation commit:

2ecfb42fae2ac614d11cdaece8da7d95a789fbd2

## Environment

- IBM i 7.5, GEOHA.
- Rust and Cargo 1.94.1.
- Target: powerpc64-ibm-os400-pase.
- Crossterm 0.29.0, use-dev-tty backend.
- Non-privileged user profile.

## Original problem

Fragmented terminal escape sequences were observed through
Windows Terminal, MSYS2 UCRT64 and MSYS2 OpenSSH.

A physical F10 key could produce an Escape event followed
by literal characters [21~ instead of a single F10 event.

The issue was reproduced independently of the iCode editor
using a minimal Crossterm event logger and a controlled PTY.

Observed gaps between decoded events were approximately
22.807 to 30.855 ms. These are not raw byte arrival timestamps.

The exact transport or scheduling cause remains unverified.

## R2 implementation

R2 selects the modified Unix TTY implementation only
for target_env = "pase".

The original implementation is retained byte for byte
for other targets.

The PASE implementation uses a nominal 150 ms deadline
for a pending standalone Escape, preserves the deadline
across poll calls and handles queued events during
zero-duration polling.

It also avoids an unconditional second read after TTY
readiness and preserves consecutive Escape events.

No changes to the existing rustix patch were required.

R2 patch SHA-256:

343a4652e9e7d4a7de603c1ed5f68b5a46f92900a3bcfb4da1e348661e48977c

## Native laboratory results

| Test | Result |
|---|---|
| Locked offline native build | PASS |
| Escape-specific unit tests | 14 passed |
| Full laboratory library suite | 102 passed, 7 ignored |
| PTY polling regression | 9/9 passed |
| Repeated F10 | 100/100 |
| PTY disconnect scenarios | 4/4 terminated |
| Deadline boundary trials | 55 valid, 0 invalid |

The library suite used an isolated laboratory manifest
with seven unrelated development dependencies removed,
five unrelated style tests excluded, and inactive optional
dependencies and corresponding features removed.

These laboratory-only adaptations did not modify the
distributed R2 patch. This is not the complete upstream
all-feature test suite.

The 14 Escape-specific tests are included in the 102
successful library tests.

## PTY polling regression

| Case | Result |
|---|---|
| P01 Empty zero poll | PASS |
| P02 Input zero poll | PASS |
| P03 Queued events | PASS |
| P04 Short poll with pending Escape | PASS |
| P05 Standalone Escape | PASS |
| P06 Fragmented F10 | PASS |
| P07 Incomplete CSI | PASS |
| P08 Incomplete SS3 | PASS |
| P09 100 F10 events | PASS |

Observed standalone Escape latency: 168.963 ms.

Observed fragmented F10 injection gap: 60.065 ms.

## Deadline boundary

| Actual injection gap (ms) | Trials | F10 | Split | Invalid |
|---|---:|---:|---:|---:|
| 100-130 | 2 | 2 | 0 | 0 |
| 130-145 | 5 | 4 | 1 | 0 |
| 145-150 | 2 | 1 | 1 | 0 |
| 150-155 | 3 | 2 | 1 | 0 |
| 155-170 | 12 | 1 | 11 | 0 |
| 170-200 | 18 | 0 | 18 | 0 |
| 200 and above | 13 | 0 | 13 | 0 |
| Total | 55 | 10 | 45 | 0 |

Minimum observed split gap: 144.394 ms.

Maximum observed decoded F10 gap: 162.276 ms.

The nominal deadline is not a real-time guarantee.
Injection timestamps are not equivalent to the timestamps
at which bytes are read by the application.

All observed outcomes matched either one F10 event
or Escape followed by the literal sequence characters.

## Disconnect regression

| Scenario | Exit status | Termination latency (ms) |
|---|---:|---:|
| Normal disconnect | SIGHUP | 81.433 |
| Ignore SIGHUP | 101 | 1034.934 |
| Pending Escape | 101 | 81.441 |
| Incomplete CSI | 101 | 946.273 |

All four processes terminated without watchdog intervention.

Exit status 101 is not a graceful shutdown result.
These tests do not establish general EOF/HUP correctness.

## Full compatibility kit acceptance

The integrated installer was validated on GEOHA using a
separate acceptance installation. The existing v0.1.1
installation was preserved throughout testing.

The first integrated preparation failed because the
Crossterm patch uses crate-relative paths, unlike the
other local patches.

The installer was corrected to apply the Crossterm patch
from its crate root in a subshell. Forward and reverse
patch checks were retained. No R2 source changes were
required.

The failed preparation left no published partial crate
tree or residual preparation lock.

Corrected installer SHA-256:

07158468d482bd918293ba0af5c3a718a72fd60a3794a5738541fe9889b63382

### Preparation and integrity

| Test | Result |
|---|---|
| Native preparation | PASS |
| Forward and reverse patch verification | 7/7 PASS |
| Prepared file manifest | 935/935 PASS |
| Repeated preparation | PASS |
| Preparation markers unchanged | PASS |
| Legacy crate comparison against v0.1.1 | 5/5 identical |
| Crossterm comparison against R2 laboratory | 79/79 identical |
| Preparation cleanup | PASS |
| Existing v0.1.1 installation integrity | PASS |

Repeated preparation completed in 54.581 seconds,
including archive and prepared file integrity verification.

### Installer negative tests

| Case | Expected RC | Result |
|---|---:|---|
| N01 Modified PASE source | 1 | PASS |
| N02 Missing original source | 1 | PASS |
| N03 Unexpected file | 1 | PASS |
| N04 Symbolic link | 1 | PASS |
| N05 Modified fingerprint | 1 | PASS |
| N06 Missing marker | 1 | PASS |
| N07 Legacy v0.1.1 preparation | 1 | PASS |
| N08 Corrupted Crossterm archive | 1 | PASS |
| N09 Existing preparation lock | 1 | PASS |
| N10 Restored positive control | 0 | PASS |

All nine invalid preparations were rejected with the
expected diagnostics. Existing test contents were preserved.

The final positive control passed in 54.381 seconds.
Both valid installations remained intact.

### Clean native offline builds

All projects were built with locked dependencies and
separate new target directories. The existing Cargo
source cache was available.

| Project | Result | Seconds |
|---|---|---:|
| hello_world | PASS | 3 |
| ropey_test | PASS | 9 |
| libc_test | PASS | 8 |
| mio_test | PASS | 12 |
| signal_test | PASS | 11 |
| crossterm_test | PASS | 42 |
| ratatui_test | PASS | 83 |
| Total | 7/7 PASS | 168 |

Cargo dependency trees confirmed the locally prepared
Crossterm R2 dependency in both relevant applications.

Cargo lockfiles and prepared crate contents remained
unchanged.

### Functional testing

| Application | Result |
|---|---|
| hello_world | PASS: architecture, endian and UTF-8 |
| ropey_test | PASS: editing and Unicode width |
| libc_test | PASS: exact ABCq byte sequence |
| mio_test | PASS: timeout, polling and stdin |
| signal_test | PASS: eight SIGWINCH events and SIGINT |
| crossterm_test | PASS: keyboard events and terminal restoration |
| ratatui_test | PASS with terminal client limitation |

The existing canonical stdin buffering behavior was
observed in the Mio test. No new regression was established.

The official Crossterm demonstration successfully exercised
function keys, modified arrows, Unicode input, resize
events and terminal restoration.

## COMPAT-002: terminal resize and SSH stability

Intermittent resize failures, unexpected key events and
SSH disconnections were reported during Ratatui testing
with Windows Terminal and MSYS2 OpenSSH.

A comparative test was performed using both v0.1.1 and
v0.1.2 with three client environments.

| Verification | MSYS2 v0.1.1 | MSYS2 v0.1.2 | Windows SSH v0.1.1 | Windows SSH v0.1.2 | PuTTY v0.1.1 | PuTTY v0.1.2 |
|---|---|---|---|---|---|---|
| Automatic redraw | PASS | PASS | PASS | PASS | PASS | PASS |
| Slow resize | FAIL | FAIL | PASS | PASS | PASS | PASS |
| Rapid resize | FAIL | FAIL | PASS | PASS | PASS | PASS |
| F2 after resize | FAIL | FAIL | PASS | PASS | PASS | PASS |
| Arrows after resize | FAIL | FAIL | PASS | PASS | PASS | PASS |
| No unexpected characters | FAIL | FAIL | PASS | PASS | PASS | PASS |
| F10 exit | PASS | PASS | PASS | PASS | PASS | PASS |
| SSH session remains active | FAIL | FAIL | PASS | PASS | PASS | PASS |

These interactive results were confirmed by the operator.

The failure is reproducible with the previous kit version.
The comparison does not establish a regression introduced
by R2, nor does it identify the exact failing component.

Native Windows OpenSSH and PuTTY are recommended for
interactive TUI applications. MSYS2 OpenSSH is not
recommended for this workload.

COMPAT-002 remains open as a known limitation. It is
classified as non-blocking for this release because
the recommended alternative clients passed the tests.

The MSYS2 Git development workflow is unaffected by
this recommendation.

## Limitations

- The Escape deadline is nominal and subject to scheduling.
- Escape followed by a character can be ambiguous with Alt.
- General EOF/HUP behavior is not resolved by this patch.
- Non-PASE compilation has not been validated.
- IBM i 7.6 and a second host have not been tested.
- The complete upstream all-feature suite was not executed.
- COMPAT-002 remains unresolved with MSYS2 OpenSSH.
- Interactive client comparisons are operator-confirmed,
  not exhaustive automated transport stress tests.
- A clean build without a populated Cargo source cache
  has not been demonstrated.
- iCode integration and regression testing remain pending.

The deadline remains 150 ms. No additional timeout increase
or broader terminal backend rewrite is planned for v0.1.2.
