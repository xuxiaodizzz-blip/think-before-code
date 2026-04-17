# Protected Contracts

> The following are the project's "public API" — changing them affects multiple modules or even external systems.
> Without explicit task requirement, **modification is forbidden**.

---

## 1. Protected Contracts

| Category | Specifics | Impact Scope |
|---|---|---|
| Domain Model field names | Database model field names, types | ORM, API, frontend, tests |
| API response keys | JSON response key names | All frontends + all external callers |
| API route paths | URL path + HTTP method | Frontend routes, external integrations, docs |
| Event names | Event name / message type | All subscribers, Workers |
| Database schema | Table names, column names, constraints, indexes | Global |
| Shared DTO / Types | Cross-module data structures | All referencing modules |
| Environment variable names | Keys in .env | Deploy scripts, Docker, CI |
| Config file keys | YAML / JSON config keys | All code that reads config |

---

## 2. Contract Change Process (When task explicitly requires changes)

```
1. Search all references
   → grep / find usages / global search

2. List complete impact inventory
   → Which files, which modules, which tests

3. Create change plan
   → Change order, need for migration, version compatibility

4. Execute changes
   → Follow CHANGE_PROTOCOL L4 rules, change step by step
   → Validate after each step

5. Update tests
   → All affected tests must be updated and passing

6. Report
   → Report all affected modules and files to user
```

---

## 3. Database Schema Changes (Special Section)

Database changes are the most dangerous contract changes:

- **Must** use migrations (e.g., Alembic / Prisma Migrate)
- **Must** have down migration (rollback capable)
- **Forbidden** to modify production database directly
- Adding columns → must have default value or allow NULL
- Dropping columns → must confirm no code is reading them first
- Renaming columns → equivalent to "drop old, create new", must go through full process

---

## 4. API Changes (Special Section)

- Adding fields → Safe (backward compatible)
- Removing fields → 🔴 Breaking change, needs versioning strategy
- Renaming fields → 🔴 Breaking change
- Changing field types → 🔴 Breaking change
- Adding endpoints → Safe
- Removing endpoints → 🔴 Must confirm no callers

Breaking changes must: Add new first → Mark old as deprecated → Confirm no callers → Then remove
