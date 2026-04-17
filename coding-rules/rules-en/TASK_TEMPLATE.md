# Task Structured Template

> Agent must fill in this template before starting every task. This is the "think before you act" mechanism.

---

## Task Card (Required)

```
## Task Goal
[One sentence description]

## Module
[model / service / api / frontend / other]

## Change Type
[local_change / cross_module_change / contract_change / new_feature]

## Impact Level
[L1 Local / L2 Module / L3 Cross-Module / L4 Contract]

## Files to Read (for context)
- [file1]
- [file2]

## Files to Change
- [file1]: [what to change]
- [file2]: [what to change]

## Risk Assessment
- Risk level: [Low / Medium / High]
- Worst case: [what happens if there's a bug]
- Rollback plan: [how to recover]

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
| Change a function's logic | Goal + module + files + constraint check |
| Cross-module change | Fill everything |
| New feature | Fill everything + go through PRD_WORKFLOW first |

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
- [ ] Newly discovered constraints recorded
```
