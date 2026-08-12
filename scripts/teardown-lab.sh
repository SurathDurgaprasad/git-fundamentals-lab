#!/usr/bin/env bash
#
# teardown-lab.sh — remove a lab directory created by setup-lab.sh.
#
# Usage:
#   ./scripts/teardown-lab.sh [target-dir]
#
# target-dir defaults to "./lab". Refuses to run on anything that doesn't
# look like a lab directory produced by setup-lab.sh, as a guard against
# accidentally deleting an unrelated folder.

set -euo pipefail

TARGET_DIR="${1:-lab}"

if [ ! -d "$TARGET_DIR" ]; then
  echo "Nothing to remove: '$TARGET_DIR' does not exist"
  exit 0
fi

if [ ! -d "$TARGET_DIR/RemoteRepo.git" ] || [ ! -d "$TARGET_DIR/LocalRepo_User1" ]; then
  echo "error: '$TARGET_DIR' doesn't look like a lab directory created by setup-lab.sh (missing RemoteRepo.git / LocalRepo_User1) — refusing to delete it" >&2
  exit 1
fi

rm -rf "$TARGET_DIR"
echo "Removed lab directory: $TARGET_DIR"
