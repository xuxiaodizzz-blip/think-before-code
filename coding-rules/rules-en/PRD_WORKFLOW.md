# PRD + Technical Workflow

> All new features must complete this workflow before writing code.
> Goal: Let the agent help you discover boundary problems you haven't thought of.

---

## Step 1: PRD (You describe, agent organizes)

Describe your requirements in natural language. Agent organizes into structured PRD:

- **Goal**: One sentence — what are we building?
- **User Scenarios**: Who uses this, in what situations? (list 2-3)
- **Success Criteria**: What does "done" look like?
- **Out of Scope**: What's explicitly NOT included?

Output: `PRD.md` or task description

---

## Step 2: Module Breakdown

Split by actual project structure. Typical breakdown:

| Layer | Responsibility | Examples |
|---|---|---|
| models | Data structures / Schema | Database models, DTOs |
| engine / services | Business logic | Processing pipelines, calculation rules |
| api / routers | External interfaces | REST API, WebSocket |
| frontend | User interface | Pages, components |

Mark each module: new or modified?

---

## Step 3: Technical Design (Agent-led)

For each affected module, agent must write:

| Item | Content |
|---|---|
| Input | What data, what format |
| Output | What data returned, what format |
| Dependencies | Which other modules / external services |
| State changes | What state changes (database, cache, files) |
| Boundaries & Constraints | See Step 4 |

---

## Step 4: Constraint Review (Core — Agent Multi-Role Review)

Agent must review the technical design from 3 roles:

### Role A: Architect Perspective
- Is module coupling reasonable?
- Is data flow clear?
- Any circular dependencies?

### Role B: Defensive Programming Perspective
- Every input point: null, too long, wrong format, malicious content?
- Every external call: timeout, failure, retry?
- Every state change: concurrency, interruption, rollback?
- Every user action: permissions, frequency, abuse?

### Role C: QA Perspective
- Can the happy path work?
- List at least 5 exception scenarios
- Regression risk: will this change affect existing features?

**Output**: A **constraint-annotated technical design**, format:
```
Feature: [description]
Constraint 1: [boundary scenario] → [handling approach]
Constraint 2: [boundary scenario] → [handling approach]
...
```

---

## Step 5: Design Confirmation

Present Step 3 + Step 4 output to user:
- Brief summary of what will be done
- List key constraints discovered
- Mark risk level (Low / Medium / High)

**Only proceed to implementation after user confirms.**

---

## Step 6: Implementation

Follow AGENTS execution loop:
1. Fill in TASK_TEMPLATE
2. Assess impact per CHANGE_PROTOCOL
3. Write code (including all constraints from Step 4)
4. Validate per VALIDATION

---

## Step 7: Review & Learn

After completion, check:
- [ ] Regressions? Run all existing tests
- [ ] All constraints from Step 4 handled?
- [ ] Any new constraints discovered during implementation?
  - Yes → Record to project memory
  - If it's a general rule → Record to cross-project memory
