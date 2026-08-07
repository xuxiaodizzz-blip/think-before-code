# Task Structured Template

> Use this template in proportion to task complexity. Simple tasks record only the goal, files, and validation; complex tasks add information that changes the implementation.

---

## Task Card (Required)

```
## Task Goal
[One sentence description]

## Project Type
[Personal local / intended for deployment]

## Module
[model / service / api / frontend / other]

## Change Type
[local_change / cross_module_change / contract_change / new_feature]

## Impact Level
[L1 Local / L2 Module / L3 Cross-Module / L4 Contract]

## Files to Read (for context)
- [file1]
- [file2]

## Existing Capability Inventory
- Existing project dependencies/modules: [what can be reused]
- Locally available runtimes/CLIs/SDKs: [what can be reused]
- Mature product or official pattern: [for non-trivial work; the minimum portion being adopted]

## Files to Change
- [file1]: [what to change]
- [file2]: [what to change]

## Risk Assessment
- Risk level: [Low / Medium / High]
- Worst case: [what happens if there's a bug]
- Git version baseline: [rollback-ready commit / tag]
- Data restore point: [only when deployed persistent data is affected]

## Minimum End-to-End Path
[Input → core processing → output; include only the path genuinely connected in this version]

## Constraint Check (pick applicable items from AGENTS §3)
- [ ] [Constraint 1]: [handling approach]
- [ ] [Constraint 2]: [handling approach]
- [ ] [Constraint 3]: [handling approach]

## Field Gate (if field changes are involved)
[Paste FIELD_GATE_CHECK output]

## Validation Plan (pick applicable items from VALIDATION)
- [ ] [Validation 1]
- [ ] [Validation 2]

## Expected Impact
- For users: [what change will users perceive]
- For system: [what system behavior changes]
- For other modules: [any side effects]
```

---

## Quick Judgment: How Detailed?

| Situation | Template Detail Level |
|---|---|
| Fix a typo / adjust styling | Goal + module + files only |
| Change a function's logic | Goal + module + files + applicable constraints + validation |
| Cross-module change | Fill everything |
| New feature | Fill the minimum end-to-end path + apply PRD_WORKFLOW proportionally |

---

## Completion Confirmation

After task completion, append to the task card:

```
## Completion Confirmation
- [ ] All files that needed changing are changed
- [ ] All validation plan items passed
- [ ] All constraint check items handled
- [ ] All field gates PASS (if applicable)
- [ ] No regressions introduced
- [ ] Replaced implementations, old tests, and unused configuration are deleted
- [ ] No compatibility layers, dual paths, fallbacks, or migration code remains
- [ ] The usable version has a clear Git commit and has been pushed when a remote is available
- [ ] Newly discovered constraints recorded
```
