#!/usr/bin/env bash
#
# setup-lab.sh — reproducibly build the bare-repo / multi-user Git lab.
#
# Recreates, end-to-end and from scratch, the exercise this project is
# based on: a bare "remote" repository on a server plus two independent
# client working repositories that push and pull changes through it.
#
# Usage:
#   ./scripts/setup-lab.sh [target-dir]
#
# target-dir defaults to "./lab". The directory must not already exist
# (run teardown-lab.sh first, or pass a fresh path) so the script never
# clobbers unrelated data.

set -euo pipefail

TARGET_DIR="${1:-lab}"
BRANCH="main"

USER1_NAME="User1"
USER1_EMAIL="user1@example.com"
USER2_NAME="User2"
USER2_EMAIL="user2@example.com"

info()  { printf '\n\033[1;34m==>\033[0m %s\n' "$1"; }
step()  { printf '    \033[0;32m$\033[0m %s\n' "$1"; }

if ! command -v git >/dev/null 2>&1; then
  echo "error: git is not installed or not on PATH" >&2
  exit 1
fi

if [ -e "$TARGET_DIR" ]; then
  echo "error: '$TARGET_DIR' already exists — run scripts/teardown-lab.sh first, or pass a different target directory" >&2
  exit 1
fi

mkdir -p "$TARGET_DIR"
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"

# ---------------------------------------------------------------------------
info "1. Creating the bare 'remote' repository (RemoteRepo.git)"
# ---------------------------------------------------------------------------
REMOTE_PATH="$TARGET_DIR/RemoteRepo.git"
step "git init --bare -b $BRANCH RemoteRepo.git"
git -c init.defaultBranch="$BRANCH" init --quiet --bare "$REMOTE_PATH"

# ---------------------------------------------------------------------------
info "2. User1: creating a working repository and publishing the first commit"
# ---------------------------------------------------------------------------
USER1_PATH="$TARGET_DIR/LocalRepo_User1"
mkdir -p "$USER1_PATH"
(
  cd "$USER1_PATH" || exit 1
  step "git init -b $BRANCH"
  git -c init.defaultBranch="$BRANCH" init --quiet
  git config user.name "$USER1_NAME"
  git config user.email "$USER1_EMAIL"

  step "git remote add origin $REMOTE_PATH"
  git remote add origin "$REMOTE_PATH"

  echo "This is the script-1 file" > Script1.txt
  step "git add Script1.txt && git commit"
  git add Script1.txt
  git commit --quiet -m "1st commit from LocalRepo_User1: add Script1.txt"

  step "git push -u origin $BRANCH"
  git push --quiet -u origin "$BRANCH"
)

# ---------------------------------------------------------------------------
info "3. User2: cloning the remote and contributing a second commit"
# ---------------------------------------------------------------------------
USER2_PATH="$TARGET_DIR/LocalRepo_User2"
step "git clone $REMOTE_PATH LocalRepo_User2"
git clone --quiet "$REMOTE_PATH" "$USER2_PATH"
(
  cd "$USER2_PATH" || exit 1
  git config user.name "$USER2_NAME"
  git config user.email "$USER2_EMAIL"

  echo "This is the script-2 file" > Script2.txt
  step "git add Script2.txt && git commit"
  git add Script2.txt
  git commit --quiet -m "2nd commit from LocalRepo_User2: add Script2.txt"

  step "git push origin $BRANCH"
  git push --quiet origin "$BRANCH"
)

# ---------------------------------------------------------------------------
info "4. User1: pulling User2's change to complete the collaboration loop"
# ---------------------------------------------------------------------------
(
  cd "$USER1_PATH" || exit 1
  step "git pull origin $BRANCH"
  git pull --quiet origin "$BRANCH"
)

# ---------------------------------------------------------------------------
info "5. Lab ready. History as seen from each clone:"
# ---------------------------------------------------------------------------
for repo in "$USER1_PATH" "$USER2_PATH"; do
  printf '\n%s\n' "${repo#"$TARGET_DIR"/}:"
  git -C "$repo" log --oneline --graph --decorate
done

printf '\nLab created at: %s\n' "$TARGET_DIR"
printf 'Tear it down with: ./scripts/teardown-lab.sh %s\n' "$TARGET_DIR"
