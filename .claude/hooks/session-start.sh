#!/bin/bash
# ABOUTME: SessionStart hook that fetches the Rust runner's crates for cloud sessions.
# ABOUTME: The fetch is skipped while the hook, Cargo.toml, Cargo.lock and the toolchain pin are unchanged.
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}"

# Cargo fills its registry outside the repository, so the check lives there
hashes="${CARGO_HOME:-$HOME/.cargo}/registry/.session-start-mirroir-runner.sha256"
if ! sha256sum --check --status "$hashes" 2>/dev/null; then
  # Delete the old hashes first, so a failed fetch runs again next time
  rm -f "$hashes"

  # --locked fails if Cargo.lock is out of date, so the committed lockfile is never rewritten
  cargo fetch --locked --manifest-path runner/Cargo.toml

  # List this script and every file that decides what gets fetched
  mkdir -p "$(dirname "$hashes")"
  sha256sum .claude/hooks/session-start.sh runner/Cargo.toml runner/Cargo.lock runner/rust-toolchain.toml > "$hashes"
fi
