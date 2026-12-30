# Validation report — 2026-12-29

IBM i 7.5, Rust 1.94.1, POWER64 big endian. Initial laboratory tests used UID 0; a second installation on the same host used UID 122. Special IBM i authorities were not inspected.

| Test | Result |
|---|---|
| Hello World / Ropey / Unicode | Passed; repeated with UID 122 |
| libc ABI smoke test | Passed in original lab |
| Native C poll and cfmakeraw | Diagnostic results confirmed |
| Mio explicit reregister | Passed |
| signal-hook SIGWINCH | Passed; isolated SIGINT exit not confirmed |
| Crossterm PuTTY | 11/11 groups passed |
| Ratatui memory rendering | Passed, 50 ms observed runtime |
| Ratatui + Crossterm | Build and interactive demo passed |
| Independent directory / UID 122 | Operator reported successful kit preparation and build; Hello World and Ropey output supplied |
| Demo under UID 122 | Keys confirmed by operator; screenshot shows resize to 79 x 29; shell returned |
| Second IBM i host / IBM i 7.6 | Not tested |

These are observed smoke tests, not exhaustive ABI certification or statistical benchmarks. The GitHub candidate changes documentation and packaging only; no new PASE execution was performed after packaging.

---

## v0.1.1 validation - 2026-12-30

### Environment

- IBM i 7.5, GEOHA, non-root profile.
- Rust and Cargo 1.94.1.
- Target: powerpc64-ibm-os400-pase.
- LLVM 21.1.8.
- Git 2.47.0 on PASE.
- PuTTY SSH, TERM=xterm-256color.
- UTF-8 terminal input.

### Root cause

The v0.1.0 installer created its temporary preparation
directory inside the kit directory.

When the kit was installed as a Git working tree,
git apply could silently skip patches because of Git
working-directory prefix filtering, returning RC=0.

An isolated reproduction confirmed the difference between
patch application inside and outside a Git working tree.

The original source archive and Git installation produced
different signal-hook and rustix sources despite identical
installer scripts, local patches and source RPM digests.

### Installer revisions

| Revision | Result |
|---|---|
| R1 | Isolated preparation, six patches verified, manifest generated |
| R1 cleanup | Failed with Device busy while removing the current directory |
| R2 | Cleanup corrected, preparation and idempotence passed |
| R3 | Exclusive lock, tree validation and cleanup hardening passed |

The final R3 installer SHA-256 is:

    16c2951002f26e41a249812e3e0bde2f6d039942f8bf963a9d1a26c1fd6a08df

### Preparation and integrity

| Test | Result |
|---|---|
| Source RPM SHA-256 verification | PASS |
| Source RPM digest verification | PASS |
| Four IBM patches | PASS |
| Two local patches | PASS |
| Reverse application checks | PASS, 6/6 |
| Explicit PASE source checks | PASS |
| R1 comparison with original archive | Identical crate contents |
| R2/R3 crate manifest comparison | Identical |
| Existing lock rejection | PASS |
| Legacy preparation fingerprint rejection | PASS |
| Modified file detection | PASS |
| Additional file detection | PASS |
| Missing file detection | PASS |
| Symbolic link rejection | PASS |
| FIFO rejection | PASS |
| Git working tree / archive comparison | Identical |
| Preparation markers comparison | Identical |
| Repeated preparation after build | PASS |
| Final manifest verification | RC=0 |
| Final lock cleanup | RC=0 |
| Final temporary directory cleanup | RC=0 |

The manifest covers 856 regular crate files.
The prepared directory contains 859 regular files,
including the three preparation markers.

The manifest detects accidental changes but is not
a cryptographic signature or authenticity guarantee.

### Observed preparation times

| Operation | Elapsed time |
|---|---:|
| R3 source archive preparation | 113.058 s |
| R3 archive idempotence after build | 50.845 s |
| Complete locked build and basic runtime tests | 158.499 s |

These are individual observations, not statistical benchmarks.

### Build and runtime validation

| Application | Build | Runtime |
|---|---|---|
| hello_world | PASS | PASS |
| ropey_test | PASS | PASS |
| libc_test | PASS | PASS |
| mio_test | PASS | PASS with observation |
| signal_test | PASS | PASS |
| crossterm_test | PASS | PASS |
| ratatui_test | PASS | Operator-confirmed functional PASS |

All seven projects were built with locked dependencies.
The two local compatibility patches and Cargo lockfiles
were unchanged.

### Runtime observations

Hello World confirmed the 64-bit big-endian environment
and UTF-8 output. Ropey confirmed Unicode buffer operations.

The libc_test application confirmed canonical stdin byte
input and normal exit with RC=0.

Mio confirmed approximately 2.030-second polling timeouts,
18 readable events, explicit reregister and RC=0.
Some buffered characters were not reported until further
terminal input arrived. Interaction between canonical input,
Rust stdin buffering and descriptor polling is suspected
but was not isolated.

Signal-hook received two SIGWINCH events and one SIGINT.
The application exited normally with RC=0.

Crossterm received 28 events, including ASCII, accented
characters, navigation keys, editing keys, control modifiers
and two terminal resize events. Ctrl+Q exited with RC=0.
Terminal settings were restored.

Ratatui navigation, rendering, Unicode display, function
keys, PageUp/PageDown, scrolling, resize and F10 exit
were confirmed by the operator. Terminal settings after
exit were consistent with the original settings.
The explicit Ratatui process return code was not recorded.

### Known warnings

- Rustix: ignored hints.mostly-unused manifest setting.
- Signal-hook: mismatched lifetime syntax warning.
- Ratatui demo: unused import.

No automatic cargo fix was performed.

### Remaining limitations

- Validation was performed on one IBM i 7.5 host.
- IBM i 7.6 has not been tested.
- A second independent IBM i host has not been tested.
- Fresh source RPM download with an empty cache was not
  repeated with R3.
- The explicit Ratatui exit code was not captured.
- Mio canonical-input buffering requires further analysis
  if that input path is used by future applications.
- The tests do not constitute exhaustive ABI certification.
- The DT-IDE demonstration remains read-only.

The v0.1.1 release fixes the preparation process.
It does not introduce new dependency versions or new
terminal compatibility patches.
