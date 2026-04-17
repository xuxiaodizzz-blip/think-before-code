---
name: project-bootstrap
description: "New project from zero: brief intake → phased PRD → per-module tech specs (coupling + field risk) → scaffold → agent config. Use when starting a brand new project and need structured planning before writing any code."
---

# Project Bootstrap Skill

A complete workflow for starting new projects from zero. From idea to executable project, every step is structured.

This skill handles the phase **before** the Agent OS execution loop: when a project doesn't exist yet, you need to complete Brief → PRD → Tech Spec → Scaffold before entering the AGENTS.md UNDERSTAND → CLASSIFY → EXECUTE loop.

---

## Workflow (Strict order, no skipping)

```
BRIEF → PHASED_PRD → MODULE_TECH_SPECS → SCAFFOLD → AGENT_CONFIG → HANDOFF
```

Each phase must end with user confirmation. No confirmation → no next step.

---

### Phase 1: Brief Intake

User describes their idea in natural language. Agent organizes it into a structured Brief.

**Agent must do:**

1. Restate the user's idea in your own words, confirm understanding
2. Ask clarifying questions for unclear parts (at minimum cover: target users, core problem, MVP scope)
3. Output structured Brief (use `templates/project-brief.md`)

**Output:** Project Brief document

**Gate:** User confirms Brief is accurate before entering Phase 2.

---

### Phase 2: Phased PRD

Break down the Brief into deliverable phases, each phase broken into modules.

**Agent must do:**

1. Split features into MVP → V2 → Future phases (reference `references/brief-to-prd-guide.md`)
2. List modules included in each phase
3. Mark each module: new / modified, priority, dependencies
4. Draw inter-module dependency map (coupling map)
5. Define Phase 1 (MVP) boundaries: what to do, **what NOT to do**
6. Determine tech stack (language, framework, database, deployment)

**Output:** Phased PRD document (use `templates/phased-prd.md`)

**Gate:** User confirms phase breakdown, MVP scope, and tech stack before entering Phase 3.

---

### Phase 3: Module Tech Specs

For the current phase to implement (usually Phase 1 MVP), write technical documentation **per module**.

This is the core phase of the skill. Reference `references/module-tech-spec-guide.md`.

**Agent must do:**

1. Write tech spec for each module (use `templates/module-tech-spec.md`), including:
   - Input, output, dependencies, state changes
   - Data model (with field responsibility classification)
   - Interface design (if applicable)

2. **Coupling analysis** (required for every module):
   - Mark which modules it interacts with
   - Interaction type: data coupling / interface coupling / event coupling / temporal coupling
   - Mark coupling risk and mitigation
   - Two modules writing the same table → 🔴 must explicitly assign write ownership
   - Circular dependency → 🔴 must refactor

3. **Field risk annotation** (required for every module):
   - Identify high-risk field design patterns:
     - Dual-identity fields (both input and computed result)
     - Cross-layer shared fields (different meanings in frontend vs database)
     - Catch-all config fields (one JSON for everything)
     - Amount ambiguity (unclear units)
     - Time ambiguity (unclear timezone)
   - Pre-run **FIELD_GATE_CHECK** for high-risk fields (Agent OS FIELD_RULES §8, JSON format)

4. **Constraint review** (reuse PRD_WORKFLOW Step 4 three-role review):
   - Architect perspective: coupling reasonable? data flow clear?
   - Defensive programming perspective: null? timeout? concurrency? permissions?
   - QA perspective: exception scenario enumeration

**Output:** One Tech Spec per module + overall coupling map

**Gate:** User confirms technical design and field design before entering Phase 4.

---

### Phase 4: Scaffold

Create project skeleton.

**Agent must do:**

1. Create project directory structure (based on Phase 2 module breakdown)
2. Initialize config files (package.json / requirements.txt / pyproject.toml / docker-compose etc.)
3. Create base data models / schemas (based on Phase 3 field design)
4. Create placeholder routes / pages
5. Configure dev tools (linter, formatter, git hooks)
6. Ensure project can start (compilation passes / service runs)

**Do NOT:** Write business logic in this phase. Only create skeleton and interface placeholders.

**Validation:** Project can start, test framework runs, lint passes.

---

### Phase 5: Agent Config

Generate agent configuration for the project so subsequent development follows Agent OS rules.

**Agent must do:**

1. Generate `.github/copilot-instructions.md` (project-level Copilot rules), including:
   - Project overview (one sentence)
   - Tech stack and key dependencies
   - Directory structure explanation
   - Module boundary definitions (which modules, their responsibilities)
   - Naming conventions (database fields, API routes, frontend components)
   - Field risk points identified in Phase 3 (as persistent reminders)
   - Run / test / deploy commands
2. If using Claude Code → generate project-level `CLAUDE.md` (same content)
3. Deploy Agent OS rules to the project (invoke `deploy.ps1`)

**Output:** Project-level agent configuration files

---

### Phase 6: Handoff → Agent OS

Project skeleton is ready, officially hand off to Agent OS execution loop.

From this point, all development tasks follow:
- `AGENTS.md` 9-step execution loop
- `TASK_TEMPLATE` task card
- `CHANGE_PROTOCOL` impact assessment
- `VALIDATION` change verification

**First task suggestion:** Pick the most core / least-dependent module from PRD Phase 1, complete it using the AGENTS.md execution loop.

---

## Key Rules

1. **Every phase must have user confirmation** — no confirmation, no next step
2. **Field design is reviewed in Phase 3** — don't wait until coding to discover field conflicts
3. **Phase 4 is skeleton only** — resist the urge to write business logic during scaffold
4. **Module coupling must be explicitly annotated** — "what data will these two modules share" must be written out
5. **PRD phasing is for scope control** — Phase 1 must be small enough to deliver in reasonable time
6. **Tech stack decision is final once confirmed** — write to project memory, no re-discussion later

---

## Reference Loading

Load on demand (Agent reads before corresponding phase):

1. Before Phase 2: `references/brief-to-prd-guide.md`
2. Before Phase 3: `references/module-tech-spec-guide.md`

## Templates

Use on demand (Agent uses for corresponding phase output):

1. Phase 1 output: `templates/project-brief.md`
2. Phase 2 output: `templates/phased-prd.md`
3. Phase 3 output: `templates/module-tech-spec.md`
