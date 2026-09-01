#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/obsidian-second-brain-tests.XXXXXX")"
trap 'rm -rf "$TEST_ROOT"' EXIT

pass_count=0
fail_count=0

pass() {
  printf 'PASS %s\n' "$1"
  pass_count=$((pass_count + 1))
}

fail() {
  printf 'FAIL %s: %s\n' "$1" "$2" >&2
  fail_count=$((fail_count + 1))
}

new_vault() {
  local name="$1"
  local path="$TEST_ROOT/$name"

  git clone --quiet "$REPO_ROOT" "$path"
  cp "$REPO_ROOT"/scripts/*.sh "$path/scripts/"
  if [[ -z "$(git -C "$path" branch --show-current)" ]]; then
    git -C "$path" switch --quiet -c test-fixture
  fi
  git -C "$path" config user.name "Test User"
  git -C "$path" config user.email "test@example.invalid"
  printf '%s\n' "$path"
}

new_health_vault() {
  local name="$1"
  local path="$TEST_ROOT/$name"

  mkdir -p "$path/Projects/.template" "$path/!1 Work Log"
  printf '# Vault\n' > "$path/VAULT.md"
  printf '# Agents\n' > "$path/AGENTS.md"
  printf '# Now\n' > "$path/NOW.md"
  printf '# Backlog\n' > "$path/Backlog.md"
  printf '# Projects\n' > "$path/Projects/Index.md"
  printf '# Context\n' > "$path/Projects/.template/Context.md"
  printf '# Handoff\n' > "$path/Projects/.template/HANDOFF.md"
  printf '# Work Log Template\n' > "$path/!1 Work Log/template.md"
  printf '%s\n' "$path"
}

test_vault_finish_rejects_pre_staged_changes() {
  local name="vault-finish rejects pre-staged changes"
  local vault
  local before
  local after
  local output
  local status

  vault="$(new_vault vault-finish-pre-staged)"
  printf 'already staged\n' > "$vault/unrelated.txt"
  git -C "$vault" add -- unrelated.txt
  printf 'requested change\n' > "$vault/requested.txt"
  before="$(git -C "$vault" rev-parse HEAD)"

  set +e
  output="$(bash "$vault/scripts/vault-finish.sh" "test: requested only" requested.txt 2>&1)"
  status=$?
  set -e
  after="$(git -C "$vault" rev-parse HEAD)"

  if [[ $status -eq 0 ]]; then
    fail "$name" "command succeeded"
    return
  fi
  if [[ "$before" != "$after" ]]; then
    fail "$name" "created a commit"
    return
  fi
  if [[ "$output" != *"staged changes"* ]]; then
    fail "$name" "missing explicit staged-change error"
    return
  fi

  pass "$name"
}

test_vault_finish_requires_paths() {
  local name="vault-finish requires explicit paths"
  local vault
  local before
  local after
  local output
  local status

  vault="$(new_vault vault-finish-requires-paths)"
  printf 'untracked\n' > "$vault/untracked.txt"
  before="$(git -C "$vault" rev-parse HEAD)"

  set +e
  output="$(bash "$vault/scripts/vault-finish.sh" "test: no paths" 2>&1)"
  status=$?
  set -e
  after="$(git -C "$vault" rev-parse HEAD)"

  if [[ $status -eq 0 ]]; then
    fail "$name" "command succeeded"
    return
  fi
  if [[ "$before" != "$after" ]]; then
    fail "$name" "created a commit"
    return
  fi
  if [[ "$output" != *"at least one path"* ]]; then
    fail "$name" "missing explicit path error"
    return
  fi

  pass "$name"
}

test_vault_finish_does_not_push_by_default() {
  local name="vault-finish does not push by default"
  local vault
  local remote
  local branch
  local remote_before
  local remote_after
  local local_after

  vault="$(new_vault vault-finish-no-push)"
  remote="$TEST_ROOT/vault-finish-no-push-remote.git"
  git clone --quiet --bare "$vault" "$remote"
  git -C "$vault" remote set-url origin "$remote"
  branch="$(git -C "$vault" branch --show-current)"
  git -C "$vault" branch --set-upstream-to="origin/$branch" "$branch" >/dev/null
  remote_before="$(git -C "$remote" rev-parse "refs/heads/$branch")"

  printf 'requested change\n' > "$vault/requested.txt"
  bash "$vault/scripts/vault-finish.sh" "test: local commit" requested.txt >/dev/null

  local_after="$(git -C "$vault" rev-parse HEAD)"
  remote_after="$(git -C "$remote" rev-parse "refs/heads/$branch")"

  if [[ "$local_after" == "$remote_before" ]]; then
    fail "$name" "local commit was not created"
    return
  fi
  if [[ "$remote_after" != "$remote_before" ]]; then
    fail "$name" "remote changed without --push"
    return
  fi

  pass "$name"
}

test_vault_finish_push_requires_upstream_before_commit() {
  local name="vault-finish --push requires upstream before commit"
  local vault
  local before
  local after
  local output
  local status

  vault="$(new_vault vault-finish-push-no-upstream)"
  git -C "$vault" remote remove origin
  printf 'requested change\n' > "$vault/requested.txt"
  before="$(git -C "$vault" rev-parse HEAD)"

  set +e
  output="$(bash "$vault/scripts/vault-finish.sh" --push "test: push" requested.txt 2>&1)"
  status=$?
  set -e
  after="$(git -C "$vault" rev-parse HEAD)"

  if [[ $status -eq 0 ]]; then
    fail "$name" "command succeeded"
    return
  fi
  if [[ "$before" != "$after" ]]; then
    fail "$name" "created a commit before upstream validation"
    return
  fi
  if [[ "$output" != *"no upstream configured"* ]]; then
    fail "$name" "missing upstream error"
    return
  fi

  pass "$name"
}

test_vault_finish_pushes_only_with_flag() {
  local name="vault-finish pushes with --push"
  local vault
  local remote
  local branch
  local local_after
  local remote_after

  vault="$(new_vault vault-finish-push)"
  remote="$TEST_ROOT/vault-finish-push-remote.git"
  git clone --quiet --bare "$vault" "$remote"
  git -C "$vault" remote set-url origin "$remote"
  branch="$(git -C "$vault" branch --show-current)"
  git -C "$vault" branch --set-upstream-to="origin/$branch" "$branch" >/dev/null
  printf 'requested change\n' > "$vault/requested.txt"

  bash "$vault/scripts/vault-finish.sh" --push "test: pushed commit" requested.txt >/dev/null 2>&1
  local_after="$(git -C "$vault" rev-parse HEAD)"
  remote_after="$(git -C "$remote" rev-parse "refs/heads/$branch")"

  if [[ "$local_after" != "$remote_after" ]]; then
    fail "$name" "remote does not match local HEAD"
    return
  fi

  pass "$name"
}

test_vault_finish_retries_a_pending_push() {
  local name="vault-finish retries a pending push"
  local vault
  local remote
  local branch
  local local_after
  local remote_before
  local remote_after

  vault="$(new_vault vault-finish-retry-push)"
  remote="$TEST_ROOT/vault-finish-retry-push-remote.git"
  git clone --quiet --bare "$vault" "$remote"
  git -C "$vault" remote set-url origin "$remote"
  branch="$(git -C "$vault" branch --show-current)"
  git -C "$vault" branch --set-upstream-to="origin/$branch" "$branch" >/dev/null
  remote_before="$(git -C "$remote" rev-parse "refs/heads/$branch")"
  printf 'requested change\n' > "$vault/requested.txt"

  bash "$vault/scripts/vault-finish.sh" "test: pending push" requested.txt >/dev/null
  local_after="$(git -C "$vault" rev-parse HEAD)"
  bash "$vault/scripts/vault-finish.sh" --push "test: retry push" requested.txt >/dev/null 2>&1
  remote_after="$(git -C "$remote" rev-parse "refs/heads/$branch")"

  if [[ "$local_after" == "$remote_before" ]]; then
    fail "$name" "local commit was not created"
    return
  fi
  if [[ "$remote_after" != "$local_after" ]]; then
    fail "$name" "pending commit was not pushed"
    return
  fi

  pass "$name"
}

test_install_skill_writes_actual_vault_path() {
  local name="install-skill writes the actual vault path"
  local destination="$TEST_ROOT/installed-skill"
  local installed="$destination/SKILL.md"
  local placeholder

  printf -v placeholder '%s%s' '~' '/YourVault'

  AGENTS_SKILLS_DIR="$destination" bash "$REPO_ROOT/scripts/install-skill.sh" >/dev/null

  if [[ ! -f "$installed" ]]; then
    fail "$name" "SKILL.md was not installed"
    return
  fi
  if grep -Fq "$placeholder" "$installed"; then
    fail "$name" "placeholder path remains"
    return
  fi
  if ! grep -Fqx "$REPO_ROOT" "$installed"; then
    fail "$name" "actual vault path is missing"
    return
  fi

  pass "$name"
}

test_install_skill_preserves_existing_custom_skill() {
  local name="install-skill preserves an existing custom skill"
  local destination="$TEST_ROOT/custom-skill"
  local installed="$destination/SKILL.md"
  local before
  local after
  local output
  local status

  mkdir -p "$destination"
  printf 'custom skill\n' > "$installed"
  before="$(shasum -a 256 "$installed" | awk '{print $1}')"

  set +e
  output="$(AGENTS_SKILLS_DIR="$destination" bash "$REPO_ROOT/scripts/install-skill.sh" 2>&1)"
  status=$?
  set -e
  after="$(shasum -a 256 "$installed" | awk '{print $1}')"

  if [[ $status -eq 0 ]]; then
    fail "$name" "installer succeeded"
    return
  fi
  if [[ "$before" != "$after" ]]; then
    fail "$name" "existing skill changed"
    return
  fi
  if [[ "$output" != *"already exists and differs"* ]]; then
    fail "$name" "missing collision error"
    return
  fi

  pass "$name"
}

test_install_skill_adds_claude_link_when_skill_is_current() {
  local name="install-skill adds Claude link when the skill is current"
  local test_home="$TEST_ROOT/install-skill-claude-home"
  local claude_link="$test_home/.claude/skills/your-vault"

  HOME="$test_home" bash "$REPO_ROOT/scripts/install-skill.sh" >/dev/null
  HOME="$test_home" bash "$REPO_ROOT/scripts/install-skill.sh" your-vault --claude >/dev/null

  if [[ ! -L "$claude_link" ]]; then
    fail "$name" "Claude link was not created"
    return
  fi
  if [[ "$(readlink "$claude_link")" != "$test_home/.agents/skills/your-vault" ]]; then
    fail "$name" "Claude link points to the wrong destination"
    return
  fi

  pass "$name"
}

test_install_skill_checks_claude_collision_before_installing() {
  local name="install-skill checks Claude collision before installing"
  local test_home="$TEST_ROOT/install-skill-claude-collision-home"
  local claude_path="$test_home/.claude/skills/your-vault"
  local agents_skill="$test_home/.agents/skills/your-vault/SKILL.md"
  local output
  local status

  mkdir -p "$claude_path"
  printf 'keep\n' > "$claude_path/custom.txt"

  set +e
  output="$(HOME="$test_home" bash "$REPO_ROOT/scripts/install-skill.sh" your-vault --claude 2>&1)"
  status=$?
  set -e

  if [[ $status -eq 0 ]]; then
    fail "$name" "installer succeeded"
    return
  fi
  if [[ -e "$agents_skill" ]]; then
    fail "$name" "agent skill was installed before Claude preflight"
    return
  fi
  if [[ "$output" != *"Claude skill path exists and is not a symlink"* ]]; then
    fail "$name" "missing Claude collision error"
    return
  fi

  pass "$name"
}

test_install_skill_preserves_a_foreign_claude_link() {
  local name="install-skill preserves a foreign Claude link"
  local test_home="$TEST_ROOT/install-skill-foreign-claude-link-home"
  local claude_link="$test_home/.claude/skills/your-vault"
  local foreign_target="$test_home/custom-skill"
  local agents_skill="$test_home/.agents/skills/your-vault/SKILL.md"
  local output
  local status

  mkdir -p "$(dirname "$claude_link")" "$foreign_target"
  ln -s "$foreign_target" "$claude_link"

  set +e
  output="$(HOME="$test_home" bash "$REPO_ROOT/scripts/install-skill.sh" your-vault --claude 2>&1)"
  status=$?
  set -e

  if [[ $status -eq 0 ]]; then
    fail "$name" "installer succeeded"
    return
  fi
  if [[ -e "$agents_skill" ]]; then
    fail "$name" "agent skill was installed before Claude preflight"
    return
  fi
  if [[ "$(readlink "$claude_link")" != "$foreign_target" ]]; then
    fail "$name" "foreign Claude link changed"
    return
  fi
  if [[ "$output" != *"points elsewhere"* ]]; then
    fail "$name" "missing foreign-link error"
    return
  fi

  pass "$name"
}

test_vault_health_reports_missing_required_files() {
  local name="vault-health reports missing required files"
  local vault="$TEST_ROOT/health-missing-files"
  local output
  local status

  mkdir -p "$vault"

  set +e
  output="$(bash "$REPO_ROOT/scripts/vault-health.sh" "$vault" 2>&1)"
  status=$?
  set -e

  if [[ $status -eq 0 ]]; then
    fail "$name" "health check succeeded"
    return
  fi
  if [[ "$output" != *"MISSING required file: VAULT.md"* ]]; then
    fail "$name" "missing required-file finding"
    return
  fi
  if [[ "$output" != *"RESULT FAIL"* ]]; then
    fail "$name" "missing fail summary"
    return
  fi

  pass "$name"
}

test_vault_health_reports_unresolved_wikilinks() {
  local name="vault-health reports unresolved wikilinks"
  local vault
  local output
  local status

  vault="$(new_health_vault health-broken-link)"
  printf '# Vault\n\nSee [[Missing Note]].\n' > "$vault/VAULT.md"

  set +e
  output="$(bash "$REPO_ROOT/scripts/vault-health.sh" "$vault" 2>&1)"
  status=$?
  set -e

  if [[ $status -eq 0 ]]; then
    fail "$name" "health check succeeded"
    return
  fi
  if [[ "$output" != *"BROKEN link: VAULT.md -> Missing Note"* ]]; then
    fail "$name" "missing broken-link finding"
    return
  fi

  pass "$name"
}

test_vault_health_accepts_existing_attachments() {
  local name="vault-health accepts existing attachments"
  local vault
  local output

  vault="$(new_health_vault health-existing-attachment)"
  printf 'image bytes\n' > "$vault/diagram.png"
  printf '# Vault\n\n![[diagram.png]]\n' > "$vault/VAULT.md"

  output="$(bash "$REPO_ROOT/scripts/vault-health.sh" "$vault")"
  if [[ "$output" != "RESULT PASS: 0 findings" ]]; then
    fail "$name" "unexpected output: $output"
    return
  fi

  pass "$name"
}

test_vault_health_reports_invalid_project_rows() {
  local name="vault-health reports invalid project rows"
  local vault
  local output
  local status

  vault="$(new_health_vault health-invalid-project-row)"
  printf '%s\n' \
    '# NOW' \
    '' \
    '## Active Projects' \
    '' \
    '| Project | Status | Next Action | Blocker | Last Agent | Updated |' \
    '|---|---|---|---|---|---|' \
    '| [[Projects/Index|Broken Project]] | Active | Do work |' \
    > "$vault/NOW.md"

  set +e
  output="$(bash "$REPO_ROOT/scripts/vault-health.sh" "$vault" 2>&1)"
  status=$?
  set -e

  if [[ $status -eq 0 ]]; then
    fail "$name" "health check succeeded"
    return
  fi
  if [[ "$output" != *"INVALID project row: NOW.md line 7"* ]]; then
    fail "$name" "missing invalid-row finding"
    return
  fi

  pass "$name"
}

test_vault_health_reports_incomplete_project_rows() {
  local name="vault-health reports incomplete project rows"
  local vault
  local output
  local status

  vault="$(new_health_vault health-incomplete-project-row)"
  printf '%s\n' \
    '# NOW' \
    '' \
    '## Active Projects' \
    '' \
    '| Project | Status | Next Action | Blocker | Last Agent | Updated |' \
    '|---|---|---|---|---|---|' \
    '| [[Projects/Index|Broken Project]] | Active | | None | Agent | 2026-09-01 |' \
    > "$vault/NOW.md"

  set +e
  output="$(bash "$REPO_ROOT/scripts/vault-health.sh" "$vault" 2>&1)"
  status=$?
  set -e

  if [[ $status -eq 0 ]]; then
    fail "$name" "health check succeeded"
    return
  fi
  if [[ "$output" != *"INVALID project row: NOW.md line 7 -> missing Next Action"* ]]; then
    fail "$name" "missing incomplete-row finding"
    return
  fi

  pass "$name"
}

test_vault_health_reports_stale_handoffs() {
  local name="vault-health reports stale handoffs"
  local vault
  local output
  local status

  vault="$(new_health_vault health-stale-handoff)"
  mkdir -p "$vault/Projects/Old Project"
  printf '# Old Project\n' > "$vault/Projects/Old Project/Context.md"
  printf '# Handoff\n\n## 2026-07-01 10:00 - Agent\n' > "$vault/Projects/Old Project/HANDOFF.md"

  set +e
  output="$(VAULT_HEALTH_TODAY=2026-09-01 VAULT_HEALTH_STALE_DAYS=30 bash "$REPO_ROOT/scripts/vault-health.sh" "$vault" 2>&1)"
  status=$?
  set -e

  if [[ $status -eq 0 ]]; then
    fail "$name" "health check succeeded"
    return
  fi
  if [[ "$output" != *"STALE handoff: Projects/Old Project/HANDOFF.md -> 62 days old"* ]]; then
    fail "$name" "missing stale-handoff finding"
    return
  fi

  pass "$name"
}

test_vault_health_reports_missing_current_work_log() {
  local name="vault-health reports a missing current work log"
  local vault
  local output
  local status

  vault="$(new_health_vault health-missing-work-log)"
  printf '%s\n' \
    '# NOW' \
    '' \
    '## Active Projects' \
    '' \
    '| Project | Status | Next Action | Blocker | Last Agent | Updated |' \
    '|---|---|---|---|---|---|' \
    '| [[Projects/Index|Active Project]] | Active | Do work | None | Agent | 2026-09-01 |' \
    > "$vault/NOW.md"

  set +e
  output="$(VAULT_HEALTH_TODAY=2026-09-01 bash "$REPO_ROOT/scripts/vault-health.sh" "$vault" 2>&1)"
  status=$?
  set -e

  if [[ $status -eq 0 ]]; then
    fail "$name" "health check succeeded"
    return
  fi
  if [[ "$output" != *"MISSING work log for active date: !1 Work Log/2026-09-01.md"* ]]; then
    fail "$name" "missing work-log finding"
    return
  fi

  pass "$name"
}

test_vault_health_reports_invalid_project_dates() {
  local name="vault-health reports invalid project dates"
  local vault
  local output
  local status

  vault="$(new_health_vault health-invalid-project-date)"
  printf '%s\n' \
    '# NOW' \
    '' \
    '## Active Projects' \
    '' \
    '| Project | Status | Next Action | Blocker | Last Agent | Updated |' \
    '|---|---|---|---|---|---|' \
    '| [[Projects/Index|Active Project]] | Active | Do work | None | Agent | 2026/09/01 |' \
    > "$vault/NOW.md"

  set +e
  output="$(VAULT_HEALTH_TODAY=2026-09-01 bash "$REPO_ROOT/scripts/vault-health.sh" "$vault" 2>&1)"
  status=$?
  set -e

  if [[ $status -eq 0 ]]; then
    fail "$name" "health check succeeded"
    return
  fi
  if [[ "$output" != *"INVALID project row: NOW.md line 7 -> invalid Updated date"* ]]; then
    fail "$name" "missing invalid-date finding"
    return
  fi

  pass "$name"
}

test_vault_health_passes_a_current_vault() {
  local name="vault-health passes a current vault"
  local vault
  local output

  vault="$(new_health_vault health-current-vault)"
  mkdir -p "$vault/Projects/Active Project"
  printf '# Active Project\n' > "$vault/Projects/Active Project/Context.md"
  printf '# Handoff\n\n## 2026-08-31 10:00 - Agent\n' > "$vault/Projects/Active Project/HANDOFF.md"
  printf '# Work Log\n' > "$vault/!1 Work Log/2026-09-01.md"
  printf '%s\n' \
    '# NOW' \
    '' \
    '## Active Projects' \
    '' \
    '| Project | Status | Next Action | Blocker | Last Agent | Updated |' \
    '|---|---|---|---|---|---|' \
    '| [[Projects/Active Project/Context|Active Project]] | Active | Do work | None | Agent | 2026-09-01 |' \
    > "$vault/NOW.md"

  output="$(VAULT_HEALTH_TODAY=2026-09-01 bash "$REPO_ROOT/scripts/vault-health.sh" "$vault")"

  if [[ "$output" != "RESULT PASS: 0 findings" ]]; then
    fail "$name" "unexpected output: $output"
    return
  fi

  pass "$name"
}

test_privacy_check_passes_anonymous_history() {
  local name="privacy check passes anonymous history"
  local repo="$TEST_ROOT/privacy-clean"
  local output

  git init --quiet --initial-branch=main "$repo"
  git -C "$repo" config user.name "khanxxy"
  git -C "$repo" config user.email "khanxxy@users.noreply.github.com"
  printf '# Clean\n' > "$repo/README.md"
  git -C "$repo" add README.md
  git -C "$repo" commit --quiet -m "Initial"

  output="$(bash "$REPO_ROOT/tests/privacy.sh" "$repo")"
  if [[ "$output" != "PRIVACY PASS: 0 findings" ]]; then
    fail "$name" "unexpected output: $output"
    return
  fi

  pass "$name"
}

test_privacy_check_rejects_non_anonymous_history() {
  local name="privacy check rejects non-anonymous history"
  local repo="$TEST_ROOT/privacy-private"
  local output
  local status

  git init --quiet --initial-branch=main "$repo"
  git -C "$repo" config user.name "Test User"
  git -C "$repo" config user.email "test@example.invalid"
  printf '# Private\n' > "$repo/README.md"
  git -C "$repo" add README.md
  git -C "$repo" commit --quiet -m "Initial"

  set +e
  output="$(bash "$REPO_ROOT/tests/privacy.sh" "$repo" 2>&1)"
  status=$?
  set -e

  if [[ $status -eq 0 ]]; then
    fail "$name" "privacy check succeeded"
    return
  fi
  if [[ "$output" != *"PRIVATE commit identity: Test User <test@example.invalid>"* ]]; then
    fail "$name" "missing identity finding"
    return
  fi

  pass "$name"
}

test_privacy_check_rejects_historical_private_content() {
  local name="privacy check rejects historical private content"
  local repo="$TEST_ROOT/privacy-historical-content"
  local private_email
  local output
  local status

  git init --quiet --initial-branch=main "$repo"
  printf -v private_email 'private%sleak.test' '@'
  git -C "$repo" config user.name "khanxxy"
  git -C "$repo" config user.email "khanxxy@users.noreply.github.com"
  printf 'Contact: %s\n' "$private_email" > "$repo/README.md"
  git -C "$repo" add README.md
  git -C "$repo" commit --quiet -m "Add contact"
  printf '# Clean\n' > "$repo/README.md"
  git -C "$repo" commit --quiet -am "Remove contact"

  set +e
  output="$(bash "$REPO_ROOT/tests/privacy.sh" "$repo" 2>&1)"
  status=$?
  set -e

  if [[ $status -eq 0 ]]; then
    fail "$name" "privacy check succeeded"
    return
  fi
  if [[ "$output" != *"PRIVATE historical email: $private_email"* ]]; then
    fail "$name" "missing historical-content finding"
    return
  fi

  pass "$name"
}

test_vault_finish_rejects_pre_staged_changes
test_vault_finish_requires_paths
test_vault_finish_does_not_push_by_default
test_vault_finish_push_requires_upstream_before_commit
test_vault_finish_pushes_only_with_flag
test_vault_finish_retries_a_pending_push
test_install_skill_writes_actual_vault_path
test_install_skill_preserves_existing_custom_skill
test_install_skill_adds_claude_link_when_skill_is_current
test_install_skill_checks_claude_collision_before_installing
test_install_skill_preserves_a_foreign_claude_link
test_vault_health_reports_missing_required_files
test_vault_health_reports_unresolved_wikilinks
test_vault_health_accepts_existing_attachments
test_vault_health_reports_invalid_project_rows
test_vault_health_reports_incomplete_project_rows
test_vault_health_reports_stale_handoffs
test_vault_health_reports_missing_current_work_log
test_vault_health_reports_invalid_project_dates
test_vault_health_passes_a_current_vault
test_privacy_check_passes_anonymous_history
test_privacy_check_rejects_non_anonymous_history
test_privacy_check_rejects_historical_private_content

printf '%s passed, %s failed\n' "$pass_count" "$fail_count"
[[ $fail_count -eq 0 ]]
