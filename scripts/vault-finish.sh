#!/usr/bin/env bash
set -euo pipefail

PUSH=false
if [[ "${1:-}" == "--push" ]]; then
  PUSH=true
  shift
fi

if [[ $# -lt 2 ]]; then
  echo "Usage: scripts/vault-finish.sh [--push] \"commit message\" path [path ...]" >&2
  echo "[vault-finish] at least one path is required" >&2
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COMMIT_MESSAGE="$1"
UPSTREAM="$(git -C "$ROOT_DIR" rev-parse --abbrev-ref --symbolic-full-name "@{u}" 2>/dev/null || true)"
shift

if [[ "$PUSH" == true && -z "$UPSTREAM" ]]; then
  echo "[vault-finish] no upstream configured; cannot push" >&2
  exit 1
fi

if ! git -C "$ROOT_DIR" diff --cached --quiet; then
  echo "[vault-finish] staged changes already exist; commit or unstage them first" >&2
  exit 1
fi

git -C "$ROOT_DIR" add -- "$@"

if git -C "$ROOT_DIR" diff --cached --quiet; then
  if [[ "$PUSH" == true ]]; then
    echo "[vault-finish] no new changes; pushing pending commits"
    git -C "$ROOT_DIR" push
    git -C "$ROOT_DIR" status --short --branch
    exit 0
  fi
  echo "[vault-finish] no staged changes"
  exit 0
fi

git -C "$ROOT_DIR" commit -m "$COMMIT_MESSAGE"
if [[ "$PUSH" == true ]]; then
  git -C "$ROOT_DIR" push
else
  echo "[vault-finish] commit kept local; use --push to push"
fi
git -C "$ROOT_DIR" status --short --branch
