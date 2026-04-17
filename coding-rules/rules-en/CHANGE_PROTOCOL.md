# Change Impact Assessment Protocol

> Before any code modification, assess impact scope per this file. Read this file when impact scope is unclear.

---

## 1. Pre-Change Checklist

1. **Locate module** — Which module does this change belong to?
2. **Search references** — Who's using this code / interface / field?
3. **Classify impact** — Determine the level (see table below)
4. **Assess risk** — Fill in risk assessment

---

## 2. Impact Grading

| Level | Tag | Condition | Action |
|---|---|---|---|
| **L1 Local** | `local` | Affects only current file / function internals | ✅ Safe to execute |
| **L2 Module** | `module` | Affects other files in same module | ⚠️ List affected files, check each one |
| **L3 Cross-Module** | `cross_module` | Affects other modules | 🔴 List all affected modules, verify each |
| **L4 Contract** | `contract` | Involves content protected by CONTRACTS | 🛑 **Stop**, read CONTRACTS, full reference update |

---

## 3. Risk Assessment Template

For every L2+ change, agent must answer:

```
Change: [description]
Impact Level: L?
Affected modules/files: [list]
Rollback plan: [how to recover if things go wrong]
Worst case: [what happens if there's a bug]
```

---

## 4. Cross-Module Change Rules

When impact level is L3 or L4:

1. **Change interface definitions first** (schema / type / API spec)
2. **Then change implementations** (service / engine)
3. **Then change callers** (caller / consumer)
4. **Finally change tests** (ensure both old and new are covered)
5. Validate after each step — don't change everything at once

---

## 5. Rollback Strategy

- **L1/L2**: git revert is sufficient
- **L3**: Record change order, reverse rollback
- **L4 (Contract changes)**: Must have migration plan, cannot directly revert
  - Database changes → prepare down migration
  - API changes → consider version compatibility
