# Changelog

Log structural changes to this vault.

Update this when you change folder structure, rename files, add templates, or change agent protocols.

---

## 2026-08-20 - status board and proof

- `NOW.md` is a status board: Top 3 first, short rows, visible blocker marker, no per-row HANDOFF links.
- `HANDOFF.md` is the journal. `!1 Work Log/` is session evidence. `!2 Briefings/` stays bot-output only.
- `AGENTS.md` and the vault skill now include task-start definition of done and Done-means-proof.
- Added slim companion note `Agents/Done Means Proof.md`. No hook scripts.
- Map one-liners in `README.md`, `START-HERE.md`, `VAULT.md`, `Home.md`, and `AI-Learnings/AI Rules.md` now match.

## 2026-05-08 - onboarding guide

- Added `ASK-AI.md` with copy-paste prompts for setup, first project, continuing work, vault summaries, imports, and skill installation.
- Added `START-HERE.md` as the first-time onboarding guide for new users.
- Linked `START-HERE.md` from `README.md`, `Home.md`, and `VAULT.md`.
- Added an explicit AI-agent onboarding protocol so AI coding agents explain the system before editing.

## 2026-05-08 - v3 real-system starter

- Renamed `Work Log/` to `!1 Work Log/`.
- Renamed `Briefings/` to `!2 Briefings/`.
- Renamed `Agent-Learnings/` to `AI-Learnings/`.
- Added `Backlog.md`.
- Added `Knowledge/SCHEMA.md`, `Knowledge/LOG.md`, and `Knowledge/raw/`.
- Replaced the skill guide with installable `Agents/Skills/your-vault/SKILL.md`.
- Added `scripts/install-skill.sh`.
- Reworked `README.md`, `Home.md`, `VAULT.md`, `NOW.md`, and `AGENTS.md` around the real handoff workflow.

## 2026-05-04 - v2 skill pattern

- Expanded `AGENTS.md` with TODO routing, vault-sync failure modes, and skill-system reference.
- Added `Knowledge/AI/Karpathy Autoresearch Loop.md`.
- Added vault-specific skill guidance.
- Updated `Knowledge/Index.md`, `Agents/Index.md`, and `README.md`.

## 2026-04-28

- Translated files to English.
- Added `NOW.md`.
- Added daily session log area.
- Added `Projects/.template/HANDOFF.md`.
- Expanded `AGENTS.md` with handoff protocol and anti-hallucination rules.

## Initial

- Created vault structure: Projects, Knowledge, Decisions, People, Inbox, Briefings, Agents.
- Added `AGENTS.md`, `VAULT.md`, and sync scripts.
