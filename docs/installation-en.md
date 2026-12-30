# Installation and technical notes

## Prerequisites

Validated environment: IBM i 7.5, POWER64 big endian, Bash 5.2, Rust/Cargo 1.94.1, LLVM/Clang 21.1.8, OpenSSL 3.5.10. The target is `powerpc64-ibm-os400-pase`, with `target_os="os400"` and `target_env="pase"`. The runtime OS string was `aix`; do not use it as a substitute for compiler cfg.

Richard Schoen’s [guide](https://github.com/richardschoen/howtostuff/blob/master/install_rust_ibmi.md) lists SJ08142/MJ12216 for 7.5 and SJ08143/MJ12217 for 7.6. Check supersedence and site policy. 7.6 is untested here. IBM repository: https://public.dhe.ibm.com/software/ibmi/products/pase/rpms/repo-base-7.5 . Configure it according to your security policy; do not disable signature checks indiscriminately.

Administrative prerequisites include rust, cargo, rust-src, clang21, gzip, git, curl, tar and ca-certificates. Verify installed versions before changing RPMs. Use a non-privileged account for builds.

The installer also requires rpm, sha256sum, mktemp, find,
sort, xargs, cmp, mv, cp, rm, mkdir, rmdir and id.
Verify that the required utilities are available in PATH.

## Prepare and build

From the kit root run `bash scripts/prepare-crates.sh` and `bash scripts/run-tests.sh`. The first downloads the pinned IBM source RPM, checks SHA-256, extracts into an isolated RPM topdir and applies four IBM patches and three local patches.
It also downloads the pinned Crossterm 0.29.0 archive
and verifies its SHA-256 digest before extraction. The second builds seven projects with locked dependencies and runs Hello World and Ropey. Interactive tests are separate. Since v0.1.1, preparation takes place outside the Git working tree.
All seven patches are checked before application and reverse-checked
after application.

The installer records three preparation markers:

- `.prepared-sha256`: pinned source RPM digest.
- `.prepared-inputs`: preparation format, source RPM digest,
  installer and local patch fingerprints.
- `.prepared-files.sha256`: integrity manifest of prepared files.

Repeated execution verifies the preparation inputs and file contents.
Modified, missing or additional regular files are rejected.
Symbolic links and special files are also rejected.

An exclusive directory lock prevents concurrent installer runs.
Prepared crates are staged before publication.

Use a writable absolute TMPDIR outside any Git working tree,
or leave TMPDIR unset to use /tmp.

Existing invalid or legacy preparations are preserved, not overwritten.

## Upgrading from v0.1.0

A fresh installation in a separate directory is recommended.

For an in-place upgrade, stop all builds and installer processes,
install the v0.1.1 sources and move the existing crate-patches
directory to a separate, unused backup path.

Run the new installer and the locked build tests again.
See the upgrade commands in the repository README.

Do not reuse old preparation markers or delete the backup
before validation is complete.

If preparation reports a stale `.prepare.lock` directory,
verify that no installer process is active before removing
the empty lock directory with rmdir.

Never remove an active preparation lock.

The integrity manifest is not a cryptographic signature.

## Installer validation

Version 0.1.1 was validated on IBM i 7.5 with Rust 1.94.1
using both a Git working tree and a source archive.

Both installations produced identical prepared crate trees.
All seven projects built successfully with locked dependencies
and were functionally exercised.

See [validation report](validation-report.md) for detailed
results, known warnings and remaining limitations.

## Technical findings

- Upstream libc 0.2.192 failed on the PASE target with unresolved unistd. IBM's standard library uses patched libc 0.2.189. Unpatched errno also caused an undefined .errno_location symbol.
- PASE exposes MSG_NONBLOCK rather than MSG_DONTWAIT. The signal-hook diff extends the existing AIX branch to PASE.
- Native C diagnostics showed cfmakeraw preserved VMIN=4 and VTIME=255. The local Rustix diff sets VMIN=1 and VTIME=0 after cfmakeraw on PASE, resolving delayed keyboard reads.
- Mio's generic poll selector removes notified interest. SourceFd requires explicit reregister; the standalone test demonstrated this. Crossterm's existing use-dev-tty feature avoids that path without modifying Mio further.
- MSYS2 SSH showed fragmented escape sequences and resize disconnects; PuTTY passed all eleven keyboard/resize groups. The exact MSYS2 cause remains unknown.

## Interactive tests

Run `cargo build --locked` in each project before executing its binary. Use PuTTY. For Mio and stdin tests save terminal settings with `stty -g`, set `stty -icanon -echo min 1 time 0`, and restore settings with a shell EXIT trap. Mio exits with q; the Crossterm logger exits with Ctrl+Q; signal_test exits with Ctrl+C; SIGWINCH and SIGINT handling were confirmed during v0.1.1 validation. The Ratatui demo exits with F10, Esc or Ctrl+C. Do not run interactive tests without a TTY.

The archived main.rs variants are diagnostic snapshots, not all independent tests. See the [Italian technical report](IBM-i-PASE-Rust-Ratatui.md) for the full chronology, native C tests and manifest example.

## Version 0.1.2 - Terminal input reliability

Version 0.1.2 adds a local Crossterm 0.29.0 patch
for fragmented terminal escape sequences on IBM i PASE.

The installer prepares six crates and verifies seven
patches. Preparation fingerprint format 3 includes
the pinned Crossterm archive digest.

Use a separate installation directory for v0.1.2.
Preserve existing v0.1.1 installations and prepared crates.

Do not copy preparation markers from older versions.
Format 2 preparations are rejected without overwriting
their contents.

Applications using local Cargo patch paths must explicitly
select the new installation and add the Crossterm override
to their existing patch table:

~~~toml
[patch.crates-io]
crossterm = { path = "../rust-ibmi-pase-compat-v0.1.2/ibm-compat-1.94.1/crate-patches/crossterm-0.29.0" }
~~~

Adjust the relative path to match the application layout.
Retain all existing required crate overrides.

Review Cargo.lock after switching the local dependency.
Do not perform an unrestricted dependency update.

The nominal standalone Escape deadline is 150 ms.
It is subject to scheduling and is not a real-time guarantee.

Native Windows OpenSSH is an alternative transport if
MSYS2 OpenSSH exhibits fragmented terminal input.

See [Crossterm R2 validation](crossterm-r2-validation.md)
for laboratory results and remaining limitations.

Full compatibility kit acceptance is pending.
