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
Version baseline: [rollback-ready Git commit / tag before the change]
Data restore point: [only when deployed persistent data is affected]
Worst case: [what happens if there's a bug]
```

---

## 4. Cross-Module Change Rules

When impact level is L3 or L4:

1. **Change interface definitions first** (schema / type / API spec)
2. **Then change implementations** (service / engine)
3. **Then change callers** (caller / consumer)
4. **Finally change tests** (validate only the final behavior; do not retain old-behavior tests)
5. Validate after each step — don't change everything at once
6. After every caller is switched, delete old interfaces, implementations, and unused configuration in the same version

---

## 5. Version and Rollback Strategy

- Before starting a new version, confirm the previous usable version has a clear commit and has been pushed when a remote is available
- **L1/L2**: Restore code with Git revert or by returning to a validated commit
- **L3/L4**: Roll back at a complete version commit/tag boundary; do not preserve old behavior with compatibility layers, fallbacks, or migration code
- API / DTO / configuration contract changes: update every controllable reference in the same version and delete the old contract
- Deployed persistent-data changes: Git rolls back code, while the verified pre-change backup restores data; prepare both separately
- Commit and push only after the version passes validation; never mix unrelated unfinished user work into the version
