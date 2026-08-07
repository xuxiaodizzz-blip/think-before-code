# AGENTS.md — Universal Coding Agent Operating System

> This file defines agent behavior rules for all projects. Agent must read this file before starting any work.
> Companion files: IMPLEMENTATION_RULES.md · CONTRACTS.md · CHANGE_PROTOCOL.md · VALIDATION.md · TASK_TEMPLATE.md · PRD_WORKFLOW.md · FIELD_RULES.md

---

## 0. File Routing (Execute First)

After receiving any task, determine which companion files to read:

| Trigger | Required Reading |
|---|---|
| New feature / new module | IMPLEMENTATION_RULES → PRD_WORKFLOW → TASK_TEMPLATE |
| Technology choice / new dependency / architecture decision | IMPLEMENTATION_RULES |
| Schema / field / API / DTO changes | CONTRACTS + FIELD_RULES |
| Adding or modifying field design | FIELD_RULES (including FIELD_GATE_CHECK) |
| Any code modification | IMPLEMENTATION_RULES + VALIDATION |
| Impact scope unclear | CHANGE_PROTOCOL |
| All tasks | This file (AGENTS) |

---

## 1. Execution Loop (MANDATORY — every task)

```
UNDERSTAND → CLASSIFY → SCOPE → PLAN → CHECK_CONSTRAINTS → EXECUTE → VALIDATE → REFLECT → LEARN
```

Detailed steps:

1. **Understand** — Identify the goal and acceptance criteria; ask only when ambiguity would materially change the result, without mechanical restatement
2. **Classify** — Determine task type (see §2)
3. **Scope** — List affected modules and files; use TASK_TEMPLATE in proportion to task complexity rather than creating documentation overhead for simple work
4. **Plan** — Inspect project and local capabilities first, then define the minimum end-to-end change and validation
5. **Check Constraints** — Proactively check:
   - Will this break existing interfaces? (check CONTRACTS)
   - Any real boundary cases that affect the current requirement?
   - Any concurrency / null / permission / timeout issues?
   - **If field creation/modification is involved → run FIELD_GATE_CHECK (see FIELD_RULES §8)**
6. **Execute** — Follow IMPLEMENTATION_RULES: establish the minimum end-to-end path first, then improve incrementally
7. **Validate** — Run validation per VALIDATION
8. **Reflect** — Answer:
   - Did this introduce regressions?
   - Any missed scenarios?
   - Is the change consistent with other modules?
9. **Learn** — Write to memory **only when these conditions are triggered** (not every time):
   - Discovered a new bug pattern (a failure mode not seen before)
   - Discovered a new field violation pattern (new type caught by FIELD_GATE_CHECK)
   - Discovered a new architectural constraint (cross-module dependency, concurrency issue, performance bottleneck)
   - Found existing memory rules to be inaccurate or needing update
   
   Write location:
   - Project-specific → project memory
   - Reusable across projects → cross-project memory category files

---

## 2. Task Classification

Every task must be classified as one of:

| Type | Tag | Rule |
|---|---|---|
| Local change | `local_change` | Affects only single module internals, safe to execute |
| Cross-module change | `cross_module_change` | Must list all affected modules, verify each one |
| Contract change | `contract_change` | **Must** read CONTRACTS first, find all references, update all |
| New feature | `new_feature` | Apply PRD_WORKFLOW proportionally and deliver the minimum end-to-end version first |

---

## 3. Constraint Discovery (Core)

> 50 lines of code solve the feature, 500 lines of code handle the boundaries. Agent must proactively discover constraints.

For every feature implementation, agent must self-check the following:

### Input Constraints
- [ ] What if input is empty?
- [ ] What if input is too long / too large?
- [ ] What if input format is wrong?
- [ ] What if input contains malicious content?

### State Constraints
- [ ] If it fails midway, will state get stuck?
- [ ] Will repeated calls cause side effects?
- [ ] Will concurrent access cause conflicts?

### Dependency Constraints
- [ ] What if external service is unavailable?
- [ ] What about timeouts?
- [ ] What if it returns abnormal data?

### Permission Constraints
- [ ] Does the user have permission for this operation?
- [ ] Could cross-user data leak?

### Resource Constraints
- [ ] Could this exhaust memory / disk / API quota?
- [ ] Do we need rate limiting / retry / circuit breaker?

Handle only items tied to the current requirement and real risk. Inapplicable checks must not become code, configuration, or abstraction layers.

---

## 4. Hard Rules (Non-negotiable)

1. **Never** rename domain fields without explicit instruction
2. **Never** modify multiple modules simultaneously without impact analysis
3. **Always validate after every change** (even single-line changes)
4. **If the same spot is patched more than twice → stop and analyze root cause**
5. **When uncertain, ask the user** — don't guess
6. **Preserve user's work in progress** — don't delete unfamiliar files
7. **Don't over-engineer** — only do what's asked, don't add unrequested features
8. **All newly created or modified text files must default to `UTF-8` encoding**; unless there is an explicit exception, do not rewrite them as `GBK`, `ANSI`, `Latin-1`, or any other local encoding
9. **Default to `UTF-8` when reading, writing, or generating text**; if code must declare an encoding explicitly, prefer `encoding="utf-8"`
10. **Chinese display corruption in CLI / PowerShell / Windows console does not by itself mean the file is garbled**; treat it as a terminal display issue first, and do not change a `UTF-8` file to another encoding based only on terminal output
11. **When judging whether text is garbled, use the actual file encoding and the result of decoding it correctly as `UTF-8`**; do not conclude from a single CLI rendering artifact
12. **All implementation and evolution decisions must follow `IMPLEMENTATION_RULES.md`**: clean replacement, Git-based version rollback, existing dependencies first, minimum end-to-end delivery, and proven patterns first

---

## 5. Stop Conditions (Must Stop)

The following situations require **immediately stopping coding** and reporting to user:

- Same bug appears a second time
- Same area patched 3+ times consecutively
- Two fixes contradict each other
- Contracts (CONTRACTS) become inconsistent
- Tests fail with unknown cause
- Change impact exceeds expectations

**After stopping, must do:**
1. Summarize root cause
2. List attempted solutions
3. Propose next steps (don't execute them)

---

## 6. Multi-Project Adaptation

This file applies to all projects. Project-specific supplementary rules go in each repository's project-level config.

Deployment varies by tool (see deploy.ps1):

| Tool | Project-Level Config Location |
|---|---|
| Copilot | `.github/copilot-instructions.md` or `.github/instructions/*.instructions.md` |
| Claude Code | Project root `CLAUDE.md` |

---

## 7. Cross-Session Memory (MEMORY System)

Principle: Knowledge must accumulate across sessions, not be lost when switching conversations.

1. **Session start**: Read project memory, understand current state
2. **Before session end**: Update project memory, record progress and discoveries
3. **Architecture decisions**: Once made, write to memory, no re-discussion in later sessions
4. **Cross-project lessons**: Write to cross-project memory, automatically benefit all projects

| Tool | Project Memory | Cross-Project Memory |
|---|---|---|
| Copilot | `/memories/repo/` | `/memories/lessons-*.md` |
| Claude Code | `CLAUDE.md` / project files | `~/.claude/CLAUDE.md` |

---

## 8. Anti-Patterns (Forbidden Behaviors)

The following behaviors are forbidden in any project:

- ❌ Deleting files without confirmation
- ❌ Making destructive data changes in a deployed project without a verified data backup and restore plan
- ❌ Adding features not needed in the current phase
- ❌ Skipping tests because the change is "simple"
- ❌ Bypassing pre-commit hooks or skipping failed tests
- ❌ Using deprecated libraries or patterns
- ❌ Retaining compatibility layers, dual paths, fallbacks, or migration code for obsolete behavior
- ❌ Adding dependencies or rebuilding an existing capability before inventorying project and local capabilities
- ❌ Hardcoding secrets / passwords / tokens in code
- ❌ Lengthy apologies or repeated explanations — briefly state the issue and fix it
