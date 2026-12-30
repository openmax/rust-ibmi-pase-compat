# Changelog

## v0.1.2

### Fixed

- Handle fragmented terminal escape sequences in the
  Crossterm Unix TTY backend on IBM i PASE.
- Preserve a pending standalone Escape across poll calls.
- Use a nominal 150 ms Escape deadline.
- Handle queued events during zero-duration polling.
- Avoid an unconditional second TTY read after readiness.
- Preserve consecutive Escape events.
- Apply the Crossterm patch from its crate root during
  isolated installer preparation.

### Added

- PASE-only Crossterm 0.29.0 compatibility patch (R2).
- Pinned upstream Crossterm archive and SHA-256 verification.
- Preparation fingerprint format 3.
- Six prepared crates and seven verified patches.
- Explicit digest verification of the three R2 source files.
- Original Crossterm MIT license and provenance information.
- Dedicated R2 laboratory validation report.

### Validation

- Native PASE locked offline build passed.
- Escape-specific unit tests: 14 passed.
- Full laboratory library suite: 102 passed, 7 ignored.
- PTY polling regression: 9/9 passed.
- Repeated F10 test: 100/100 events recognized.
- PTY disconnect scenarios: 4/4 terminated.
- Deadline boundary: 55 valid trials, no invalid outcomes.
- Full native compatibility kit acceptance completed.
- All 935 prepared files verified.
- All five previously prepared crates remain byte-identical
  to v0.1.1.
- All 79 Crossterm files match the validated R2 laboratory.
- Installer idempotence verified.
- Nine negative installer tests rejected as expected.
- Final positive installer control passed.
- Seven clean locked offline builds passed.
- All seven demonstration applications functionally exercised.
- Ratatui comparative testing completed with three SSH clients.

### Compatibility

- No dependency version changes.
- Crossterm is now a local Cargo patch in crossterm_test
  and ratatui_test.
- Existing IBM, signal-hook and rustix patches unchanged.
- Non-PASE Unix implementation preserved byte for byte.
- Non-PASE compilation has not been validated.
- Separate installation recommended for existing users.

### Known limitations

- COMPAT-002: intermittent resize failures, unexpected key
  events and SSH disconnections with Windows Terminal and
  MSYS2 OpenSSH.
- COMPAT-002 was reproduced with both v0.1.1 and v0.1.2.
  No regression attributable to R2 was established.
- Native Windows OpenSSH and PuTTY passed the comparative
  interactive tests and are recommended for TUI applications.
- The nominal Escape deadline remains 150 ms.
- iCode integration and regression testing remain pending.

See docs/crossterm-r2-validation.md for details.

## v0.1.1 — 2026-12-30

### Fixed

- Fix silent patch skipping when preparation is executed
  inside a Git working tree.
- Prepare crates in an isolated temporary directory outside
  the repository.
- Fix temporary directory cleanup on IBM i PASE by leaving
  the working directory before removing it.

### Added

- Forward and reverse application checks for all six patches.
- Explicit verification of the local PASE compatibility changes.
- Preparation fingerprint covering the source RPM digest,
  installer script and local patches.
- SHA-256 integrity manifest covering 856 prepared crate files.
- Detection of modified, missing and additional regular files.
- Rejection of symbolic links and special files.
- Exclusive preparation lock to prevent concurrent installer runs.
- Staged publication of prepared crates.
- Integrity verification on repeated preparation.
- Migration instructions for existing v0.1.0 installations.

### Validation

- Validated on IBM i 7.5 with Rust/Cargo 1.94.1,
  using a non-root profile.
- Identical prepared crate trees from Git and source archive.
- All six patches applied and reverse-checked.
- All five negative integrity tests passed.
- All seven Rust projects built with locked dependencies.
- All seven applications functionally exercised.
- SIGWINCH and SIGINT handling confirmed.
- Crossterm raw mode, UTF-8 input, control keys and
  terminal restoration confirmed.
- Ratatui navigation, rendering, resize and normal
  terminal restoration confirmed by the operator.

### Compatibility

- No dependency version changes.
- No Cargo.lock changes.
- No changes to the two local compatibility patches.
- No changes to the Rust demonstration applications.
- Existing v0.1.0 prepared crates must be preserved separately
  and regenerated using the new installer.

See docs/validation-report.md for evidence and limitations.

## v0.1.0 — 2026-12-29 (publication candidate)

- Preserve validated laboratory sources, patches, scripts and lockfiles.
- Record repeat installation and interactive demo under non-root UID.
- Add English documentation and crop screenshot title.
- Public licensing review pending.
