# Validation Matrix & Review Checklist

> Validate after every code change per this file. No validation = not complete.

---

## 1. Change Type → Validation Items (Quick Lookup)

| Change Type | Required Validation |
|---|---|
| Model / Schema change | Unit tests + serialization check + final schema consistency; deployed data also requires backup/restore checks |
| Engine / Service change | Integration tests + final event behavior + state consistency |
| API change | Request validation + response schema + documentation sync |
| Frontend change | Compilation pass + responsive check + loading/error states |
| Cross-module change | End-to-end test + independent module verification |
| Config / Environment variable | Deploy script verification + per-environment check |

---

## 2. Universal Review Checklist (Required for every change)

### Code Quality & Security
- [ ] Compilation / type check passes, no errors
- [ ] Lint passes (or equivalent format check)
- [ ] If a protected contract changed, every reference, document, and test now uses the final version
- [ ] Did not delete or skip tests that remain valid; only old tests for obsolete behavior were removed
- [ ] No hardcoded secrets / passwords / tokens introduced
- [ ] Functions have single responsibility, no architectural boundary violations
- [ ] Replaced implementations are deleted; no compatibility layer, dual path, fallback, or migration code remains
- [ ] Project and local capabilities were checked before adding dependencies; dependencies are maintained by the project package manager
- [ ] Non-trivial work uses an applicable mature library or proven pattern; custom work has a documented capability gap

### Functional Validation
- [ ] Happy path works
- [ ] Error paths tied to the current requirement and real risk are verified
- [ ] Related unit / integration tests pass
- [ ] If UI is involved → only the viewports and interaction states explicitly supported by this task are checked
- [ ] A new feature's minimum end-to-end path is genuinely connected, with no empty modules or placeholder configuration

### Regression Check
- [ ] All existing tests pass (not just new ones)
- [ ] Manual check: did this change affect adjacent functionality?
- [ ] If shared code was changed → check all callers

---

## 3. Deep Validation (Required for L3/L4 changes)

### Data Layer Validation
- [ ] Schema, models, queries, and serialization use the same final structure
- [ ] No migration/down-migration, dual-write, or old-schema compatibility path remains
- [ ] Existing data not lost or corrupted
- [ ] Backup and restore steps are verified when deployed persistent data is affected
- [ ] Removed fields have no remaining references, and destructive data removal was explicitly authorized

### API Layer Validation
- [ ] Request parameter validation (type, range, required)
- [ ] Response format matches schema
- [ ] Error responses have correct HTTP status codes and messages
- [ ] Authentication / authorization correct

### Concurrency & Performance Validation (only when current requirements or measured risk make it applicable)
- [ ] Concurrent access doesn't cause data races
- [ ] No N+1 query problems
- [ ] External service calls have timeout settings
- [ ] Large data volumes won't cause OOM

---

## 4. Validation Failure Handling (Auto Circuit-Breaker)

**Hard rule: ANY validation item fails → STOP execution → Fix before proceeding.**

There is no option to "mark as known issue and continue".

When validation fails:

1. **Stop immediately** — don't write another line of code
2. **Locate cause** — is it caused by this change, or a pre-existing issue?
3. **If pre-existing** — record in memory, don't fix in this task (unless related), but **must report to user before continuing**
4. **If caused by this change** — must fix before continuing
5. **Re-validate after fix** — rerun all affected validation items without mechanically executing inapplicable checks

### Auto-Fail Conditions (any one triggers = immediate stop)

- Compilation / type check errors
- Existing tests fail (not newly added tests)
- FIELD_GATE_CHECK output is not valid JSON or verdict = REDESIGN
- Protected contract modified without L4 process
- Hardcoded secrets/passwords in code

---

## 5. Execution Summary

Before complex work, keep a concise execution summary internally or in the task record:

```
"Let me confirm my understanding:
- Task: [one sentence]
- Modules involved: [list]
- Impact scope: [L1-L4]
- Key constraints: [list]
- Validation plan: [list]

Is there any ambiguity that would materially change the result and cannot be resolved from the repository?"
```

Ask the user only when the last answer is “yes”; otherwise execute directly without mechanically restating the task or waiting for confirmation.

---

## 6. Completion Criteria

A task is only complete when ALL of the following are met:

```
✅ §2 Universal review checklist all checked
✅ Change-type-specific validations pass (§1 + §3)
✅ All validation items in TASK_TEMPLATE executed
✅ No outstanding validation failures
✅ Replaced implementations are deleted and the minimum end-to-end path runs
✅ Newly discovered issues recorded
```
