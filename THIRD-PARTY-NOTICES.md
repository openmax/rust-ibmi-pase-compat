# Third-party notices and license review

Review date: 2026-12-30.

Copyright (c) 2026 Massimo Fantin (openmax) applies only to original
project material. Such material is available under MIT OR Apache-2.0
at the recipient's option. Third-party material, including context in
the local patch files, retains its original copyright and license terms.
No ownership of upstream or IBM contributions is claimed.

## Principal dependencies

| Component | Version | Declared license (SPDX) | Evidence / origin |
|---|---|---|---|
| libc | 0.2.189 | MIT OR Apache-2.0 | [Local license files](third-party-licenses/libc-0.2.189/); IBM-patched crate manifest |
| errno | 0.3.14 | MIT OR Apache-2.0 | [Local license files](third-party-licenses/errno-0.3.14/); IBM-patched crate manifest |
| mio | 1.1.1 | MIT | [Local license file](third-party-licenses/mio-1.1.1/); IBM-patched crate manifest |
| rustix | 1.1.4 | Apache-2.0 WITH LLVM-exception OR Apache-2.0 OR MIT | [Local license and copyright files](third-party-licenses/rustix-1.1.4/); IBM- and locally patched crate manifest |
| signal-hook | 0.3.18 | Apache-2.0 OR MIT | [Local license files](third-party-licenses/signal-hook-0.3.18/); locally patched crate manifest |
| crossterm | 0.29.0 | MIT | [Local license file](third-party-licenses/crossterm-0.29.0/); locally patched upstream crate |
| ratatui | 0.30.2 | MIT | [Upstream license](https://docs.rs/crate/ratatui/0.30.2/source/LICENSE) |
| ropey | 1.6.1 | MIT | [Upstream license](https://docs.rs/crate/ropey/1.6.1/source/LICENSE.md) |
| unicode-width | 0.2.3 | MIT OR Apache-2.0 | [Upstream manifest](https://github.com/unicode-rs/unicode-width/blob/v0.2.3/Cargo.toml) |

The five original locally prepared crate manifests and their license
files were collected from a working IBM i PASE installation on
2026-12-29. Crossterm was added on 2026-12-30 using its verified
upstream crate archive.
The signal-hook manifest uses the historical expression
`Apache-2.0/MIT`; the table expresses this as a choice using SPDX syntax.
The rustix COPYRIGHT file identifies the three license alternatives and
notes that certain files contain code derived from Rust libstd. Any
file-specific terms and notices remain applicable.

The twelve upstream license and copyright files in
[third-party-licenses/](third-party-licenses/) are preserved as supplied,
including the LLVM exception. Other listed crates are obtained through
Cargo; their full code and license files are not vendored here.

## IBM source package and patch provenance

The preparation script obtains the source RPM from IBM's public repository:

- [rust-1.94.1-1.src.rpm](https://public.dhe.ibm.com/software/ibmi/products/pase/rpms/repo-base-7.5/src/rust-1.94.1-1.src.rpm)
- SHA-256 pinned by [scripts/prepare-crates.sh](scripts/prepare-crates.sh):
  `09db6849867402d3e2d8dfecb98d46788f8d4ed1607386c8e722fadb54e863f3`
- RPM metadata observed locally: name rust, version 1.94.1, release 1,
  architecture ppc64, License: MIT, Signature: (none).
- The package is unsigned according to the supplied RPM metadata.
  The pinned digest and RPM digest checks are not a publisher signature.
- IBM patch filenames used by the script:
  - `rust-libc-0.2.189.patch`
  - `rust-errno-0.3.14.patch`
  - `rust-mio-1.1.1.patch`
  - `rust-rustix-1.1.4.patch`

The RPM-level MIT declaration is package metadata, not a blanket
replacement for licenses of individual components or file-specific notices.
The original IBM source RPM, IBM patch files and full prepared crate
trees are downloaded/extracted locally, not redistributed in this
repository. Preserve their existing license and attribution files.
The review identifies the package and patch origins but does not
independently establish the licensing of every IBM patch hunk.

## Crossterm source archive and patch provenance

Crossterm 0.29.0 is obtained from its original crates.io archive:

- [crossterm-0.29.0.crate](https://static.crates.io/crates/crossterm/crossterm-0.29.0.crate)
- Pinned SHA-256:
  `d8b9f2e4c67f833b660cdb0a3523065869fb35570177239812ed4c905aeff87b`
- Declared license: MIT.
- The original license is preserved in
  [third-party-licenses/crossterm-0.29.0/](third-party-licenses/crossterm-0.29.0/).
- The archive digest is verified before extraction and included in
  the preparation input fingerprint.
- The full upstream archive and generated crate tree are not
  redistributed in this repository.

The local patch preserves the original Unix TTY implementation for
non-PASE targets and selects the modified implementation only when
`target_env = "pase"`. Both implementations retain the upstream
Crossterm copyright and applicable MIT license.

## Local patch files

All three local patches were developed during the IBM i PASE compatibility
laboratory. Original additions are offered under MIT OR Apache-2.0.
Pre-existing lines, including any IBM context, retain their applicable
licenses and notices.

| Patch | Local modification | Upstream notices |
|---|---|---|
| [rust-signal-hook-0.3.18-pase.patch](ibm-compat-1.94.1/local-patches/rust-signal-hook-0.3.18-pase.patch) | Select MSG_NONBLOCK for PASE as well as AIX; modifies iterator/backend.rs and low_level/pipe.rs. | [signal-hook notices](third-party-licenses/signal-hook-0.3.18/) |
| [rust-rustix-1.1.4-pase-termios.patch](ibm-compat-1.94.1/local-patches/rust-rustix-1.1.4-pase-termios.patch) | Set VMIN=1 and VTIME=0 after native cfmakeraw on PASE; modifies backend/libc/termios/syscalls.rs. Applied after the IBM rustix patch. | [rustix notices](third-party-licenses/rustix-1.1.4/) |
| [rust-crossterm-0.29.0-escape.patch](ibm-compat-1.94.1/local-patches/rust-crossterm-0.29.0-escape.patch) | PASE-only terminal input reliability correction, including fragmented escape sequences, a nominal 150 ms lone-ESC deadline, and polling behavior. | [Crossterm license](third-party-licenses/crossterm-0.29.0/) |

## Redistribution scope and limitations

This review covers the nine principal dependencies and the supplied
license evidence. It does not constitute a complete transitive dependency,
file-by-file or patent audit.

This repository is intended for source-only development and testing.
It excludes the IBM RPM, generated crate trees and Cargo build outputs.
The original project license does not relicense third-party software.

Before distributing full modified crates or binaries, review the exact
resolved dependency graph (including transitive crates, build-time
inputs and bundled runtime material where applicable), preserve all
required license and attribution notices, and verify any IBM-specific
or file-specific conditions. Where Apache-2.0 is selected, comply with
its modification and redistribution notice requirements. The source RPM
metadata alone is not sufficient to clear all such distributions.

References:
[MIT](https://opensource.org/license/mit),
[Apache-2.0](https://www.apache.org/licenses/LICENSE-2.0),
[LLVM-exception](https://spdx.org/licenses/LLVM-exception.html).
