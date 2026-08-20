---
name: your-vault
description: Use when working with this Obsidian vault. Enforces startup reading order, NOW.md as a status board, HANDOFF.md as the journal, !1 Work Log as session evidence, Done-means-proof, TODO routing, vault sync workflow, Knowledge wiki rules, and agent operating conventions. Trigger on tasks involving the vault, Obsidian, Projects, NOW.md, HANDOFF.md, Work Log, Briefings, Backlog, Knowledge, or TODO routing.
---

# Your Vault Skill

Source of truth: `AGENTS.md` in the vault root. This skill is the compact operating guide, not a replacement.

## Vault Path

Set this after installation:

```text
~/YourVault
```

If the vault also runs in a container or remote host, document that path in `Agents/Vault Sync.md`.

## Session Start

For vault-related work, read in order:

1. `VAULT.md`
2. `AGENTS.md`
3. `NOW.md`
4. `!1 Work Log/<today>.md`, if it exists
5. `AI-Learnings/AI Rules.md`
6. For project work: `Projects/<Project>/Context.md`
7. For project work: `Projects/<Project>/HANDOFF.md`
8. For Knowledge writes: `Knowledge/SCHEMA.md`

Answer current-state questions from files, not memory.

## Task Start

Before building, write one sentence: what done looks like, and how it will be proven (test, screenshot, live run on fresh data).

If that sentence cannot be formed, ask one question instead of guessing.

## File Jobs

These three files have different jobs. Do not dump the same text into all three.

- `NOW.md` is a status board, not a journal.
- `Projects/<Project>/HANDOFF.md` is the journal.
- `!1 Work Log/YYYY-MM-DD.md` is session evidence.

## NOW.md - Status Board

Keep it small (target under 8 KB). Details never accumulate here.

- Top 3 first.
- Active-project rows: max two short sentences. Full state lives in the project `HANDOFF.md`.
- Do not put a HANDOFF link in every NOW row.
- Mark hard blockers with ⛔ or the word Blocker.
- Waiting On / Recently Finished stay, but they stay short.
- Do not write session narrative here.

At session end, refresh only Status, Next Action, Blocker, Last Agent, and Updated.

## HANDOFF.md - Journal

One entry per meaningful session, newest on top.

Keep the last 5 entries visible. Move older entries to `## Archive`.

```markdown
## YYYY-MM-DD HH:MM - <Agent Name>
**What was done:** ...
**Current state:** ...
**You must do next:** ...
**Watch out:** ...
```

## Work Log - Session Evidence

If today's `!1 Work Log/YYYY-MM-DD.md` does not exist, copy `!1 Work Log/template.md`.

This is session evidence, not a diary and not a briefing dump.

```markdown
### HH:MM - <Agent Name>: <Short title>
**What was done:** ...
**Result:** ...
**Files:** path/to/file
```

## Session End

Before ending a meaningful project session, update:

1. `NOW.md` - short status-board row only
2. `Projects/<Project>/HANDOFF.md` - journal entry
3. `!1 Work Log/YYYY-MM-DD.md` - session evidence

If these files were not updated, the session is not complete.

## Done Means Proof

Done means freshly measured proof. A confident summary is not done.

- Numbers, IDs, URLs, and prices are re-measured or labeled unverified. Never from memory.
- Known gates are not silently skipped. Chat approval ("go") does not skip them. Name open gates in 1-2 lines.
- If the prescribed tool is dead, stop and say so. Do not silently swap it.
- Preview or draft is not review. Gates run on the current artifact before you show it as finished.
- Green tests and typecheck are necessary, never sufficient.
- Before claiming done on project work, name applicable quality gates and skipped gates with reasons.
- Project work still needs correctness vs reality, independent review when code changed, a UI check if UI was touched, and a run on fresh real data (not the example used while building).

See `Agents/Done Means Proof.md` for the short quality law. Do not add hook scripts.

## TODO Routing

| Task type | Destination |
|---|---|
| Actionable now | `NOW.md` Top 3 or Active Projects "Next Action" |
| Later | `Backlog.md` |
| Project-specific | Project `HANDOFF.md` |
| Raw unsorted idea | `Inbox/YYYY-MM-DD-short-title.md` |
| Architecture decision | `Decisions/YYYY-MM-DD-topic.md` |

Never leave real TODOs only in chat.

## Work Log vs Briefings

- `!1 Work Log/` is for human and agent sessions.
- `!2 Briefings/` is bot-output only. Never put human or agent sessions there.
- `Changelog.md` is for structural vault changes.

## Vault Sync

Before edits:

```bash
bash scripts/vault-prep.sh
```

After edits:

```bash
bash scripts/vault-finish.sh "vault: short description" file1 file2
```

If Git has a conflict, stop and report it. Do not overwrite user work.

## Knowledge

Before writing in `Knowledge/`, read `Knowledge/SCHEMA.md`.

Use:

- `Knowledge/raw/` for immutable sources
- domain folders for distilled concept pages
- `Knowledge/LOG.md` for meaningful ingest or maintenance work

## Style

- Use the user's language unless project docs establish another language.
- Keep notes short and operational.
- Prefer concrete next actions over summaries.
- Verify before reporting success.

## User Profile

Do not hardcode private user details into this skill. Read `People/Me.md` when user-specific context matters.

## Anti-Patterns

- Do not create duplicate notes without searching.
- Do not write private data into public templates.
- Do not treat `NOW.md` as a journal.
- Do not put session summaries into `!2 Briefings/`.
- Do not use destructive Git commands without explicit user approval.
- Do not skip handoff files at session end.
- Do not skip known gates because chat said "go".
- Do not silently swap a dead prescribed tool.
