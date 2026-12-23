#!/usr/bin/env bash
# Refresh the worker source from the public rust-pds monorepo.
# NOTE: this overwrites src/ and Cargo.lock. wrangler.toml is left alone — it
# holds your per-deployment config — and Cargo.toml is never touched; just bump
# the stelyph-core `rev` to the hash printed below.
#   MONOREPO=/path/to/rust-pds ./sync.sh     # defaults to ../rust-pds
set -euo pipefail
cd "$(dirname "$0")"
MONOREPO="${MONOREPO:-../rust-pds}"
WORKER="$MONOREPO/rust-worker"
[[ -d "$WORKER/src" ]] || { echo "ERROR: $WORKER/src not found. Set MONOREPO=/path/to/rust-pds." >&2; exit 1; }
rm -f src/*.rs; cp "$WORKER"/src/*.rs src/; cp "$WORKER/Cargo.lock" Cargo.lock

# The copied lockfile still names the monorepo's crate as its root package, so
# a fresh clone of this template rewrote its own Cargo.lock on the first build,
# before the user had changed anything. `cargo metadata` re-resolves the graph
# and corrects that one entry without building; dependency versions are kept.
cargo metadata --format-version 1 --quiet >/dev/null

echo "synced src/ from $WORKER"
REV="$(git -C "$MONOREPO" rev-parse HEAD)"
echo "monorepo rev: $REV"
echo "ACTION: bump the stelyph-core 'rev' in Cargo.toml to: $REV"
echo "NOTE: wrangler.toml was NOT synced (it holds your per-deployment config)."
