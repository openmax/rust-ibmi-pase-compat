# Rust IBM i PASE Compatibility Kit

Experimental compatibility toolkit for native Rust terminal applications on IBM i PASE. Validated on IBM i 7.5 with Rust 1.94.1, including a repeat installation under a non-root UID on the same system.

![Ratatui demonstration](docs/dt-ide-poc.webp)

## Quick start

Install the IBM Rust toolchain and prerequisites first (see [English guide](docs/installation-en.md) or [Italian guide](docs/IBM-i-PASE-Rust-Ratatui.md)). Use Bash and a non-privileged profile with a writable home. Cargo builds may execute third-party code.

```bash
bash scripts/prepare-crates.sh
bash scripts/run-tests.sh
cd ratatui_test
cargo build --locked && ./target/debug/ratatui_test
```

Use PuTTY or native Windows OpenSSH for interactive tests. Exit the demo with F10, Esc or Ctrl+C. The demo is read-only, not a complete IDE. Do not update the lockfiles or bypass the source RPM digest check.

## Terminal input reliability in v0.1.2

Version 0.1.2 introduces a local Crossterm 0.29.0 patch
for fragmented terminal escape sequences on IBM i PASE.

The modified Unix TTY implementation is selected only
when `target_env = "pase"`. Other targets retain the
original upstream implementation.

A nominal 150 ms deadline distinguishes a standalone
Escape key from a potentially fragmented escape sequence.
Ordinary characters and complete sequences do not receive
an artificial delay.

The installer prepares six crates, applies and reverse-checks
seven patches, and records preparation fingerprint format 3.
The original Crossterm archive is verified using a pinned
SHA-256 digest before extraction.

The R2 patch has passed native PASE laboratory validation
and full compatibility kit acceptance on IBM i 7.5,
subject to the documented terminal client limitation.

Acceptance includes 935 verified prepared files, ten installer
test cases, seven clean locked offline builds and functional
testing of all seven demonstration applications.

### Recommended terminal clients

| Client environment | Interactive TUI recommendation |
|---|---|
| Windows Terminal + native Windows OpenSSH | Recommended |
| PuTTY | Recommended |
| Windows Terminal + MSYS2 OpenSSH | Not recommended |

Intermittent resize failures, unexpected key events and SSH
disconnections were observed with MSYS2 OpenSSH in both
v0.1.1 and v0.1.2 (COMPAT-002).

The exact cause remains unresolved. No such failures were
observed during the comparative tests using native Windows
OpenSSH or PuTTY.

This limitation does not require changing the MSYS2 Git
development workflow.

See the [Crossterm R2 validation report](docs/crossterm-r2-validation.md)
for test results and limitations.

### Upgrading from v0.1.1

Use a separate fresh installation of v0.1.2.

Keep the v0.1.1 installation and its prepared crates intact
while validating the new version. Applications using local
Cargo patch paths must explicitly select the new installation.

Format 2 preparations are not accepted by the format 3
installer. Existing preparations are rejected without
overwriting their contents.

## Installer improvements in v0.1.1

Version 0.1.1 fixes silent patch skipping when the installer
is executed from a Git working tree.

The installer now prepares crates outside the repository,
verifies all six patches in both directions, records preparation
inputs and generates a SHA-256 integrity manifest.

Repeated execution verifies the existing preparation instead
of rebuilding it. Invalid or legacy preparations are rejected
without overwriting their contents.

Both Git working tree and source archive installations have
been validated on the same IBM i 7.5 host.

## Upgrading from v0.1.0

Stop builds and other processes using the prepared crates.
From the kit root, preserve the existing preparation:

```bash
BACKUP="$HOME/rust-ibmi-crate-patches-v0.1.0"

if [ -e "$BACKUP" ] || [ -L "$BACKUP" ]; then
    echo "Backup destination already exists."
else
    mv ibm-compat-1.94.1/crate-patches "$BACKUP" &&
    bash scripts/prepare-crates.sh &&
    bash scripts/run-tests.sh
fi
```

Run these commands using the v0.1.1 installer.

Do not copy old preparation markers into the new crate tree.
Do not delete the backup until validation is complete.

For a separate fresh installation, no migration is required.

## Compatibility

| Dependency | Version | Source |
|---|---|---|
| libc | 0.2.189 | IBM patch |
| errno | 0.3.14 | IBM patch |
| mio | 1.1.1 | IBM patch |
| rustix | 1.1.4 | IBM + local patch |
| signal-hook | 0.3.18 | Local patch |
| crossterm | 0.29.0 | Local PASE patch + use-dev-tty |
| ratatui | 0.30.2 | crossterm_0_29 |
| ropey | 1.6.1 | Upstream |
| unicode-width | 0.2.3 | Upstream |

See the [validation report](docs/validation-report.md) for evidence and limitations. IBM i 7.6 and a second host are not yet tested. The kit downloads IBM source RPM material rather than redistributing entire patched crates.

## Credits

IBM for the PASE Rust toolchain and dependency patches; [Richard Schoen](https://github.com/richardschoen/howtostuff/blob/master/install_rust_ibmi.md) for the installation guide; the upstream Rust, signal-hook, rustix, Mio, Crossterm, Ratatui and Ropey contributors.

## License

Original project material: Copyright (c) 2026 Massimo Fantin (openmax).
Licensed under [MIT](LICENSE-MIT) OR [Apache-2.0](LICENSE-APACHE), at your option.
Third-party material remains subject to its original terms; see
[third-party notices](THIRD-PARTY-NOTICES.md).

## Publication status

Version v0.1.2 (source only). The original project is dual
licensed, and the declared licenses of the nine principal dependencies have been
reviewed. Original license and copyright files for the six locally prepared crates
are preserved in [third-party-licenses/](third-party-licenses/).
The source RPM and full patched crates are not distributed by this repository.
See [third-party notices](THIRD-PARTY-NOTICES.md) for the provenance evidence,
review scope and remaining limitations. This is not a binary distribution or a
complete legal clearance of all upstream and IBM contributions.
