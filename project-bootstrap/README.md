# Project Bootstrap

A Copilot skill that guides AI agents from zero to a structured, validated project scaffold.

## Install

```powershell
# Chinese (default)
.\deploy.ps1 -Project D:\my-new-project

# English
.\deploy.ps1 -Project D:\my-new-project -Lang en
```

This copies the skill to `.github/skills/project-bootstrap/` in your project.

## Languages

| Language | Skill Source | Examples |
|---|---|---|
| Chinese (default) | `skill/` | `examples/demo-saas/` |
| English | `skill-en/` | `examples-en/demo-saas/` |

## Usage

In Copilot Chat:

```
#project-bootstrap I want to build a task management API with billing
```

The agent will walk you through 6 phases:

| Phase | What Happens | Output |
|---|---|---|
| 1. Brief | Agent interviews you, structures your idea | Project Brief |
| 2. Phased PRD | Split into MVP → V2 → Future, with modules and dependencies | Phased PRD |
| 3. Module Tech Specs | Per-module specs with coupling analysis + field risk + 3-role review | Tech Specs |
| 4. Scaffold | Create project skeleton (no business logic) | Runnable empty project |
| 5. Agent Config | Generate project-level agent rules | copilot-instructions.md |
| 6. Handoff | Transfer to coding-rules execution loop | — |

**Every phase requires your confirmation before proceeding.**

## Why This Exists

AI agents are great at writing code but terrible at planning projects. They:
- Jump straight to code without understanding the full picture
- Design fields that mix responsibilities (input + billing in one field)
- Create modules with hidden coupling that breaks later
- Skip constraint analysis ("what if this fails?")

This skill forces the agent to think through architecture, coupling, and field design **before writing a single line of code**.

## Key Features

### Coupling Analysis
Every module must declare:
- What it reads from / writes to other modules
- Coupling type (data / interface / event / temporal)
- Risk level and mitigation

### Field Risk Detection
Catches common field design mistakes early:
- Dual-identity fields (input + computation)
- Cross-layer naming conflicts
- Catch-all config/status fields
- Ambiguous amounts (no unit) and times (no timezone)

### FIELD_GATE_CHECK
High-risk fields are pre-validated using structured JSON checks from the coding-rules framework.

## Example

See [examples/demo-saas/](./examples/demo-saas/) (Chinese) or [examples-en/demo-saas/](./examples-en/demo-saas/) (English) for a complete walkthrough:

```
examples/demo-saas/
├── 01-brief.md                    # Phase 1: Structured brief
├── 02-phased-prd.md               # Phase 2: Phased PRD with tech stack
├── 03-module-specs/               # Phase 3: Per-module tech specs
│   ├── auth-service.md            #   With FIELD_GATE_CHECK results
│   ├── billing-service.md         #   With coupling risk analysis
│   ├── task-service.md            #   With state machine design
│   └── coupling-map.md            #   Full system coupling overview
└── 04-scaffold-preview.md         # Phase 4: Directory structure
```

## Editing

1. Edit files in `skill/` (Chinese) or `skill-en/` (English) — these are the canonical sources
2. Re-run `.\deploy.ps1 -Project <path>` (with `-Lang en` for English) to push changes
3. Never edit the deployed copy in `.github/skills/` directly
