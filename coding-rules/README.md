# Coding Rules

Structured behavior rules for AI coding agents working on existing projects.

## Install

### VS Code Copilot (global — applies to all projects)

```powershell
# Chinese (default)
.\deploy.ps1 -Target copilot

# English
.\deploy.ps1 -Target copilot -Lang en
```

Deploys 8 `.instructions.md` files to `%APPDATA%\Code\User\prompts\`.

### Claude Code (per-project)

```powershell
# Chinese (default)
.\deploy.ps1 -Target claude -Project D:\my-project

# English
.\deploy.ps1 -Target claude -Project D:\my-project -Lang en
```

Merges all rules into a single `CLAUDE.md` at the project root.

### Both

```powershell
.\deploy.ps1 -Target all -Project D:\my-project -Lang en
```

## Languages

| Language | Source Directory |
|---|---|
| Chinese (default) | `rules/` |
| English | `rules-en/` |

## What It Does

Every code change follows a 9-step execution loop:

```
UNDERSTAND → CLASSIFY → SCOPE → PLAN → CHECK_CONSTRAINTS → EXECUTE → VALIDATE → REFLECT → LEARN
```

The agent is forced to:
- **Inspect existing capabilities first** (project dependencies, local runtimes, repository implementations)
- **Reuse mature products and proven official patterns** for non-trivial work
- **Deliver the minimum end-to-end slice first**, then evolve from real evidence
- **Replace cleanly** (delete obsolete behavior; no compatibility layer, fallback, or migration code)
- **Version accepted builds in Git** and push when a remote is available; persistent data uses separate backup/restore
- **Classify** the change (local / cross-module / contract / new feature)
- **Assess impact** before touching code (L1-L4 grading)
- **Run FIELD_GATE_CHECK** on any new/modified field (mandatory JSON output)
- **Validate** after every change (auto-fail on compile error, test regression, etc.)
- **Stop** when things go wrong (circuit breaker, not "push through")

## Files

| File | Purpose |
|---|---|
| `rules/AGENTS.md` | Core: execution loop, task types, constraint checklist, hard rules, stop conditions |
| `rules/IMPLEMENTATION_RULES.md` | Implementation strategy: clean replacement, Git rollback, dependency-first development, minimum end-to-end delivery, project-specific evolution |
| `rules/FIELD_RULES.md` | Field design: single responsibility, 7 categories, FIELD_GATE_CHECK gate |
| `rules/CONTRACTS.md` | Protected contracts: what must not change without full impact analysis |
| `rules/CHANGE_PROTOCOL.md` | Impact grading L1-L4, risk template, rollback strategy |
| `rules/VALIDATION.md` | Verification matrix, auto-fail conditions, circuit breaker |
| `rules/TASK_TEMPLATE.md` | Structured task card template |
| `rules/PRD_WORKFLOW.md` | New feature workflow with 3-role constraint review |
| `hooks.json` | Claude Code hooks (blocks .env, .git, and migration-code writes; package-manager lockfile updates remain allowed) |

## Editing Rules

1. Edit files in `rules/` (Chinese) or `rules-en/` (English) — these are the canonical sources
2. Re-run `.\deploy.ps1` (with `-Lang en` for English) to push changes
3. Never edit the deployed files directly — they get overwritten on next deploy
