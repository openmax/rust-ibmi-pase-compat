# Third-party notices and release gate

The project license applies only to original material owned by the project author.
Upstream context in local diffs retains its original copyright and license.
IBM source RPM and full patched crates are downloaded locally, not bundled.

| Component | Version | License status / source |
|---|---|---|
| signal-hook | 0.3.18 | MIT OR Apache-2.0; verified upstream manifest and README: https://docs.rs/crate/signal-hook/0.3.18/source/Cargo.toml |
| rustix | 1.1.4 | Reported Apache-2.0 WITH LLVM-exception OR Apache-2.0 OR MIT; exact upstream license files pending: https://docs.rs/crate/rustix/1.1.4/source/ |
| mio | 1.1.1 | MIT; verified upstream manifest: https://docs.rs/crate/mio/1.1.1/source/Cargo.toml |
| libc | 0.2.189 | Exact license and IBM modifications pending |
| errno | 0.3.14 | Exact license and IBM modifications pending |
| crossterm | 0.29.0 | Exact license pending |
| ratatui | 0.30.2 | Exact license pending |
| ropey | 1.6.1 | Exact license pending |
| unicode-width | 0.2.3 | Exact license pending |

## Local diffs

- signal-hook: PASE MSG_NONBLOCK selection.
- rustix: PASE VMIN/VTIME initialization after cfmakeraw.

Original additions are dual licensed; upstream and IBM context is not relicensed.
Before release, preserve exact upstream copyright and license texts for both diffs,
inspect IBM SRPM license metadata and notices, and verify any redistributed binaries
separately. This file is a provisional inventory, not a complete license clearance.
