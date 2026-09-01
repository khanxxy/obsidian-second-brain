#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
findings=0

identity_allowed() {
  local name="$1"
  local email="$2"

  case "$name <$email>" in
    "khanxxy <khanxxy@users.noreply.github.com>"|\
    "GitHub <noreply@github.com>"|\
    "Cursor Agent <cursoragent@cursor.com>") return 0 ;;
    *) return 1 ;;
  esac
}

email_allowed() {
  case "$1" in
    *@users.noreply.github.com|noreply@github.com|cursoragent@cursor.com|*@example.invalid) return 0 ;;
    *) return 1 ;;
  esac
}

while IFS=$'\t' read -r author_name author_email committer_name committer_email; do
  if ! identity_allowed "$author_name" "$author_email"; then
    printf 'PRIVATE commit identity: %s <%s>\n' "$author_name" "$author_email"
    findings=$((findings + 1))
  fi
  if ! identity_allowed "$committer_name" "$committer_email"; then
    printf 'PRIVATE commit identity: %s <%s>\n' "$committer_name" "$committer_email"
    findings=$((findings + 1))
  fi
done < <(git -C "$REPO_ROOT" log --all --format='%an%x09%ae%x09%cn%x09%ce')

while IFS= read -r email; do
  if ! email_allowed "$email"; then
    printf 'PRIVATE historical email: %s\n' "$email"
    findings=$((findings + 1))
  fi
done < <(
  {
    while IFS= read -r commit; do
      git -C "$REPO_ROOT" grep -I -h -E -o \
        '[[:alnum:]._%+-]+@[[:alnum:].-]+\.[[:alpha:]]{2,}' "$commit" -- . || true
    done < <(git -C "$REPO_ROOT" rev-list --all)
    git -C "$REPO_ROOT" grep -I -h -E -o \
      '[[:alnum:]._%+-]+@[[:alnum:].-]+\.[[:alpha:]]{2,}' -- . || true
  } | sed '/^$/d' | sort -u
)

if [[ $findings -gt 0 ]]; then
  printf 'PRIVACY FAIL: %s finding(s)\n' "$findings"
  exit 1
fi

printf 'PRIVACY PASS: 0 findings\n'
