#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
for project in hello_world ropey_test libc_test mio_test signal_test crossterm_test ratatui_test; do
  (cd "$ROOT/$project" && cargo build --locked)
done
for project in hello_world ropey_test; do
  (cd "$ROOT/$project" && cargo run --locked)
done
echo 'Interactive tests: run separately according to documentation.'
