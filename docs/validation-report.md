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
