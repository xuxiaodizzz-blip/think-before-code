# Agent OS

A structured behavior framework for AI coding agents. Makes AI agents think before they code.

## Two Products, One Goal

| Product | Purpose | When to Use |
|---|---|---|
| **[coding-rules](./coding-rules/)** | Day-to-day development rules | Modifying an existing project |
| **[project-bootstrap](./project-bootstrap/)** | New project startup flow | Starting a project from zero |

They work together: **project-bootstrap** gets you from idea to scaffold, then **coding-rules** takes over for all subsequent development.

```
Idea → [project-bootstrap] → Scaffold → [coding-rules] → Production
```

## Quick Start

### For existing projects (coding-rules)

```powershell
cd d:\agent_os\coding-rules

# Chinese (default)
.\deploy.ps1 -Target copilot
.\deploy.ps1 -Target claude -Project D:\my-project

# English
.\deploy.ps1 -Target copilot -Lang en
.\deploy.ps1 -Target claude -Project D:\my-project -Lang en
```

### For new projects (project-bootstrap)

```powershell
cd d:\agent_os\project-bootstrap

# Chinese (default)
.\deploy.ps1 -Project D:\my-new-project

# English
.\deploy.ps1 -Project D:\my-new-project -Lang en
```

Then in Copilot Chat: `#project-bootstrap I want to build a ...`

## What's Inside

### coding-rules/

7 rule files that form an execution framework for AI agents:

| File | Role |
|---|---|
| `AGENTS.md` | Core execution loop (9 steps), task classification, constraint discovery |
| `FIELD_RULES.md` | Field design rules + mandatory FIELD_GATE_CHECK (JSON format) |
| `CONTRACTS.md` | Protected contracts — what agents must never change without explicit approval |
| `CHANGE_PROTOCOL.md` | Impact grading (L1-L4), risk assessment, rollback strategy |
| `VALIDATION.md` | Verification matrix, auto-fail conditions, circuit breaker |
| `TASK_TEMPLATE.md` | Structured task card — think before you code |
| `PRD_WORKFLOW.md` | PRD + 3-role constraint review for new features |

### project-bootstrap/

A Copilot skill that guides agents through 6 phases:

```
Brief → Phased PRD → Module Tech Specs → Scaffold → Agent Config → Handoff
```

Key differentiators:
- **Coupling analysis** per module — who reads, who writes, where conflicts hide
- **Field risk detection** — catches dual-identity fields, ambiguous amounts, catch-all configs
- **Pre-run FIELD_GATE_CHECK** — validates field design before any code is written
- **3-role review** — architect, defensive programming, QA perspectives on every module

See [examples/demo-saas/](./project-bootstrap/examples/demo-saas/) (Chinese) or [examples-en/demo-saas/](./project-bootstrap/examples-en/demo-saas/) (English) for a complete walkthrough.

## Languages

Both products ship in Chinese (default) and English:

| | Chinese | English |
|---|---|---|
| coding-rules | `rules/` | `rules-en/` |
| project-bootstrap | `skill/` + `examples/` | `skill-en/` + `examples-en/` |

Add `-Lang en` to any deploy command to use the English version.

## Design Principles

1. **Think before code** — every task starts with understanding, not typing
2. **Fields are architecture** — a bad field design costs more than bad logic
3. **Coupling is risk** — make it visible, make it explicit
4. **Validate or it didn't happen** — no skip, no "known issue", fix then proceed
5. **Accumulate knowledge** — lessons persist across sessions via memory system
