# Changelog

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
