# AGENTS.md - Universal Agent Instructions

If you are an AI agent and this file was loaded automatically, follow it strictly.

Core idea: this vault is the source of truth. Do not let useful context stay only in chat.

---

## New User Onboarding Protocol

If the user asks you to inspect, clone, set up, explain, or "check" this repo for the first time, do this before making edits:

1. Read `README.md`, `START-HERE.md`, `VAULT.md`, and this `AGENTS.md`.
2. Tell the user, in plain language, what this repo is:
   - an Obsidian Second Brain template
   - built for humans and AI agents
   - centered on `NOW.md`, project `HANDOFF.md`, and `!1 Work Log/`
   - designed to prevent context loss between sessions
3. Tell the user the first practical steps:
   - open the folder as an Obsidian vault
   - fill in `People/Me.md`
   - create one project from `Projects/.template/`
   - add that project to `NOW.md`
   - start future sessions from `NOW.md`
4. Ask for the user's first project name and one-sentence goal before creating or editing project files.
5. After the user answers, help set up only that first project:
   - copy `Projects/.template/` to `Projects/<Project Name>/`
   - fill `Context.md` from the user's answers
   - add the project to `NOW.md`
   - add an initial `HANDOFF.md` entry
   - create or update today's `!1 Work Log/YYYY-MM-DD.md`
6. Offer skill installation only after the basic vault is understandable:
   - `bash scripts/install-skill.sh`

Do not silently fill the vault with fake content. Keep the first setup small and real.

Suggested first response:

```text
This is an Obsidian Second Brain template for working with AI agents. The main workflow is: keep a short status board in NOW.md, keep the journal in each project HANDOFF.md, and record session evidence in !1 Work Log. I will first help you set up one real project. What should your first project be called, and what is its one-sentence goal?
```

---

## Reading Order

At the start of a vault-related session, read in this order:

1. `VAULT.md` - map of the vault
2. `AGENTS.md` - rules and protocols
3. `NOW.md` - status board: Top 3, short rows, blockers
4. `!1 Work Log/<today>.md` - session evidence for today, if it exists
5. `AI-Learnings/AI Rules.md` - established agent lessons
6. For project work: `Projects/<Project>/Context.md`
7. For project work: `Projects/<Project>/HANDOFF.md`
8. For knowledge wiki writes: `Knowledge/SCHEMA.md`

Do not answer current-state questions from memory. Read the file.

---

## Navigation

- Start from `VAULT.md`.
- Use `NOW.md` before touching any project.
- Follow wiki-links to the smallest useful context.
- Check `Projects/<Project>/HANDOFF.md` before continuing project work.
- Search before creating new notes.

---

## Editing Rules

- Keep changes surgical.
- Do not create duplicate notes if the topic already exists.
- Update `Changelog.md` when the vault structure changes.
- Use templates from `Projects/.template/`, `!2 Briefings/template.md`, and `Decisions/template.md`.
- Surface conflicts. Do not overwrite them silently.
- Never report success without verification.

---

## Task Start - Definition Of Done

Before building, write one sentence: what done looks like, and how it will be proven (test, screenshot, live run on fresh data).

If that sentence cannot be formed, ask one question instead of guessing.

---

## Done Means Proof

Done means freshly measured proof. A confident summary is not done.

- Numbers, IDs, URLs, and prices are re-measured or labeled unverified. Never from memory.
- Known gates are not silently skipped. Chat approval ("go") does not skip them. Name open gates in 1-2 lines.
- If the prescribed tool is dead, stop and say so. Do not silently swap it.
- Preview or draft is not review. Gates run on the current artifact before you show it as finished.
- Green tests and typecheck are necessary, never sufficient.
- Before claiming done on project work, name applicable quality gates and skipped gates with reasons.
- Project work still needs:
  - correctness vs reality
  - independent review when code changed
  - a UI check if UI was touched
  - a run on fresh real data, not the example used while building

Do not add hook scripts or machine-specific enforcement. Name the gates. Run them. Record the proof.

A short companion note lives at `Agents/Done Means Proof.md`.

---

## Session End - Mandatory Handoff

Before ending any meaningful project session, update these three files. They have different jobs. Do not dump the same text into all three.

### 1. `NOW.md` - status board, not a journal

Keep it small (target under 8 KB). Details never accumulate here.

Refresh only:

- Top 3, if priorities changed
- The project row: Status, Next Action, Blocker, Last Agent, Updated
- Waiting On / Recently Finished, if needed, kept short

Rules:

- Active-project rows: max two short sentences. Full state lives in the project `HANDOFF.md`.
- Do not put a HANDOFF link in every NOW row.
- Mark hard blockers with ⛔ or the word Blocker.
- Do not write session narrative here.

### 2. `Projects/<Project>/HANDOFF.md` - the journal

One entry per meaningful session, newest on top.

```markdown
## YYYY-MM-DD HH:MM - <Agent Name>
**What was done:** ...
**Current state:** ...
**You must do next:** ...
**Watch out:** ...
```

Keep the last 5 entries visible. Move older entries to `## Archive`.

### 3. `!1 Work Log/YYYY-MM-DD.md` - session evidence

If today's file does not exist, copy `!1 Work Log/template.md`.

This is session evidence, not a diary and not a briefing dump. Never put human or agent sessions in `!2 Briefings/`.

Add a session entry under `## Sessions Today`:

```markdown
### HH:MM - <Agent Name>: <Short title>
**What was done:** ...
**Result:** ...
**Files:** path/to/file
```

Without these three updates, the session is not complete.

---

## TODO Routing

When the user says "remember this", "later", "put this on TODO", or when you discover a follow-up task, route it before session end.

| Task type | Destination | Format |
|---|---|---|
| Actionable today/tomorrow | `NOW.md` Top 3 or Active Projects "Next Action" | Inline |
| Planned for later | `Backlog.md` | One row with status, effort, note |
| Belongs to a project | `Projects/<Project>/HANDOFF.md` | In "You must do next" |
| Raw unsorted idea | `Inbox/YYYY-MM-DD-short-title.md` | 3-5 lines |
| Architecture decision | `Decisions/YYYY-MM-DD-topic.md` | ADR format |

Backlog status:

- `Ready` - can start now
- `Open` - idea clear, plan missing
- `Raw` - rough note, may be dropped

Golden rule: if a TODO is mentioned in chat and lands nowhere in the vault, it does not exist.

---

## Work Log vs Briefings

- `!1 Work Log/` is session evidence: human or agent sessions, commits, decisions, and operational notes. If today's file is missing, create it from the template.
- `!2 Briefings/` is bot-output only: automated reports, daily digests, and feeds. Never put human or agent sessions there.
- `Changelog.md` is for structural vault changes: new templates, renamed folders, changed rules.

---

## Git And Vault Sync

This vault is designed to work across devices and agents.

Before edits:

```bash
bash scripts/vault-prep.sh
```

After edits:

```bash
bash scripts/vault-finish.sh "vault: short description" file1 file2
```

Status check:

```bash
bash scripts/vault-status.sh
```

Common failure modes:

| Symptom | Response |
|---|---|
| `dubious ownership in repository` | Add the repo as a safe Git directory. |
| `Permission denied` | Fix file ownership; avoid writing as root in containers. |
| Rebase conflict | Stop, report it, and resolve deliberately. |
| Push rejected | Pull with rebase, then push again. |

Do not use `git reset --hard`, `git clean`, or `push --force` unless the user explicitly asks.

---

## Knowledge Wiki

Use `Knowledge/raw/` for immutable source captures.

Use domain folders for distilled pages:

- `Knowledge/AI/`
- `Knowledge/Business/`
- `Knowledge/Health/`
- `Knowledge/Marketing/`
- `Knowledge/Tools/`
- `Knowledge/Trading/`

Before writing durable knowledge:

1. Read `Knowledge/SCHEMA.md`.
2. Link sources or raw notes.
3. Update `Knowledge/LOG.md`.
4. Prefer small, maintainable concept pages over giant notes.

---

## Skill System

Skill-capable agents can load a compact vault workflow from:

```text
Agents/Skills/your-vault/SKILL.md
```

Install it locally:

```bash
bash scripts/install-skill.sh
```

The skill is not a replacement for this file. `AGENTS.md` remains the source of truth.

---

## Style

- Write in English unless the user prefers another language.
- Use short, clear notes.
- Prefer direct status over narrative.
- Use active voice.
- Keep project docs practical, not decorative.

---

## What Not To Do

- Do not make "while you're at it" changes.
- Do not add frameworks, plugins, or abstractions without a clear need.
- Do not skip hooks or checks.
- Do not treat `NOW.md` as a journal.
- Do not leave TODOs only in chat.
- Do not report success without verification.
- Do not write private data into this public template.

---

## When In Doubt

Ask one clarifying question. If the task is clear, do it and verify it.
