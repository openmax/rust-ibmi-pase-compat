# Crossterm R2 validation

Date: 2026-12-30.

Status: native PASE laboratory validation completed.
Full compatibility kit acceptance pending.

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
with unrelated development dependencies and five unrelated
style tests excluded. It is not the complete upstream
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

## Limitations

- The Escape deadline is nominal and subject to scheduling.
- Escape followed by a character can be ambiguous with Alt.
- General EOF/HUP behavior is not resolved by this patch.
- Non-PASE compilation has not been validated.
- IBM i 7.6 and a second host have not been tested.
- The complete upstream all-feature suite was not executed.
- Full compatibility kit acceptance is still required.
- iCode integration and regression testing remain pending.

The deadline remains 150 ms. No additional timeout increase
or broader terminal backend rewrite is planned for v0.1.2.
