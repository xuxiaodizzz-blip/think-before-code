# PRD + Minimum End-to-End Workflow

> Apply this workflow in proportion to new-feature complexity. The goal is not to finish a large design first, but to identify the real requirement, existing capabilities, and the minimum runnable path.

---

## Step 1: Define the Minimum Outcome

Capture only what is necessary:

- **Goal**: The problem being solved in one sentence
- **First user path**: Who provides what input, what core processing occurs, and what result they receive
- **Success criteria**: What the minimum version must do to be testable
- **Not in this version**: Explicit exclusions
- **Project type**: Personal local project / project intended for deployment

For simple, low-risk work with clear context, keep this in the task description; creating `PRD.md` is not mandatory.

---

## Step 2: Inspect the Current Environment and Proven Patterns First

Before designing, inspect:

1. Project manifests, lockfiles, build scripts, existing modules, and wrappers.
2. Runtimes, CLIs, SDKs, and libraries available locally.
3. Whether the repository already provides the same capability or a reusable component.
4. For non-trivial features, how mature products handle the interaction/data flow and the relevant official recommended patterns.

The output only needs to state what can be reused, what is missing, and why new dependencies or code are necessary.

---

## Step 3: Define the Thinnest End-to-End Slice

The first version connects one real path:

```
Input → required validation → core processing → persistence (if required) → output
```

- Reuse existing modules and mature libraries first.
- Do not create disconnected general frameworks, configuration systems, plugin mechanisms, or empty modules.
- Add only fields, interfaces, and state required by the current success criteria.
- Make the happy path runnable and testable first, then add failure handling triggered by real risk.

---

## Step 4: Keep Only Necessary Module Boundaries

Separate only stable responsibilities:

| Boundary | Responsibility |
|---|---|
| domain / service | Core business rules |
| adapter / infrastructure | External details such as third-party services, files, and databases |
| api / interface | Input/output contracts |
| ui | Presentation and interaction |

A small cohesive implementation may remain in one module. Split only when responsibilities or reasons to change differ; do not manufacture layers from a template.

---

## Step 5: Review Only Constraints That Change the Implementation

Check the items that genuinely apply to the current version:

- Input, authorization, and data security
- State consistency after partial failure
- Backup and restore for deployed persistent data
- Known concurrency or load requirements
- Explicit timeout/failure behavior for external services
- Whether every controllable caller can switch contract in the same version

Inapplicable items must not generate code, configuration, fallbacks, or abstraction layers. Ask the user only when a choice cannot be resolved from the project and would materially change the result.

---

## Step 6: Implement and Evolve Incrementally

1. Record only task information proportional to complexity in TASK_TEMPLATE.
2. Use CHANGE_PROTOCOL to search the impact scope and establish the Git version baseline.
3. Implement and validate the minimum end-to-end slice.
4. Delete replaced implementations, old tests, and unused configuration; leave no compatibility layer, fallback, or migration code.
5. Keep the current slice runnable while adding the next real requirement.

Personal local projects may adopt a durable long-term architecture up front when the cost is proportionate. Projects intended for deployment must meet the current release baseline first and then evolve from real user and runtime evidence.

---

## Step 7: Validate and Version

- Validate the current change and minimum end-to-end path per VALIDATION.
- Confirm no unrelated unfinished user work is mixed into the version.
- After acceptance, create a clear Git commit and push when a remote is available.
- For deployed data changes, separately confirm backup and restore points; Git is not a data backup.
