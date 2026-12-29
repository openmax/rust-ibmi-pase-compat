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

Use PuTTY for interactive tests. Exit the demo with F10, Esc or Ctrl+C. The demo is read-only, not a complete IDE. Do not update the lockfiles or bypass the source RPM digest check.

## Compatibility

| Dependency | Version | Source |
|---|---|---|
| libc | 0.2.189 | IBM patch |
| errno | 0.3.14 | IBM patch |
| mio | 1.1.1 | IBM patch |
| rustix | 1.1.4 | IBM + local patch |
| signal-hook | 0.3.18 | Local patch |
| crossterm | 0.29.0 | use-dev-tty |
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

Public development candidate v0.1.0 (source only). The original project is dual
licensed, and the declared licenses of the nine principal dependencies have been
reviewed. Original license and copyright files for the five locally prepared crates
are preserved in [third-party-licenses/](third-party-licenses/).
The source RPM and full patched crates are not distributed by this repository.
See [third-party notices](THIRD-PARTY-NOTICES.md) for the provenance evidence,
review scope and remaining limitations. This is not a binary distribution or a
complete legal clearance of all upstream and IBM contributions.
