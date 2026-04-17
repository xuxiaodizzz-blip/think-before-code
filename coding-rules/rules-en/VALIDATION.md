# Validation Matrix & Review Checklist

> Validate after every code change per this file. No validation = not complete.

---

## 1. Change Type → Validation Items (Quick Lookup)

| Change Type | Required Validation |
|---|---|
| Model / Schema change | Unit tests + serialization check + migration verification |
| Engine / Service change | Integration tests + event compatibility + state consistency |
| API change | Request validation + response schema + documentation sync |
| Frontend change | Compilation pass + responsive check + loading/error states |
| Cross-module change | End-to-end test + independent module verification |
| Config / Environment variable | Deploy script verification + per-environment check |

---

## 2. Universal Review Checklist (Required for every change)

### Code Quality & Security
- [ ] Compilation / type check passes, no errors
- [ ] Lint passes (or equivalent format check)
- [ ] Did not modify protected files (see CONTRACTS)
- [ ] Did not delete or skip existing tests
- [ ] No hardcoded secrets / passwords / tokens introduced
- [ ] Functions have single responsibility, no architectural boundary violations

### Functional Validation
- [ ] Happy path works
- [ ] At least 2 error paths tested (null, invalid input, timeout, etc.)
- [ ] Related unit / integration tests pass
- [ ] If UI involved → checked on both desktop and mobile

### Regression Check
- [ ] All existing tests pass (not just new ones)
- [ ] Manual check: did this change affect adjacent functionality?
- [ ] If shared code was changed → check all callers

---

## 3. Deep Validation (Required for L3/L4 changes)

### Data Layer Validation
- [ ] Migration executes forward successfully
- [ ] Migration can be rolled back
- [ ] Existing data not lost or corrupted
- [ ] New fields have default values or allow NULL

### API Layer Validation
- [ ] Request parameter validation (type, range, required)
- [ ] Response format matches schema
- [ ] Error responses have correct HTTP status codes and messages
- [ ] Authentication / authorization correct

### Concurrency & Performance Validation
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
5. **Re-validate after fix** — run the entire checklist from scratch, not just the fixed item

### Auto-Fail Conditions (any one triggers = immediate stop)

- Compilation / type check errors
- Existing tests fail (not newly added tests)
- FIELD_GATE_CHECK output is not valid JSON or verdict = REDESIGN
- Protected contract modified without L4 process
- Hardcoded secrets/passwords in code

---

## 5. Verification Echo (Confirm Understanding)

Before executing any complex task, agent must do a Verification Echo:

```
"Let me confirm my understanding:
- Task: [one sentence]
- Modules involved: [list]
- Impact scope: [L1-L4]
- Key constraints: [list]
- Validation plan: [list]

Is this correct?"
```

Only proceed after user confirms.

---

## 6. Completion Criteria

A task is only complete when ALL of the following are met:

```
✅ §2 Universal review checklist all checked
✅ Change-type-specific validations pass (§1 + §3)
✅ All validation items in TASK_TEMPLATE executed
✅ No outstanding validation failures
✅ Newly discovered issues recorded
```
