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

3. Create a clean replacement plan
   → Final contract, change order, obsolete-code deletion scope, Git baseline, and data backup when applicable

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

- Code rollback relies on a validated, pushed Git version; do not write migration/down-migration files or old/new schema compatibility code
- For deployed projects with persistent data, establish and verify data backup and restore steps before the change; Git cannot restore database data
- A development agent must not modify a production database without explicit deployment authorization
- Schema, models, queries, serialization, and tests must switch to the final structure in the same version
- Dropping columns → first confirm no code or running job reads them; destructive data removal requires explicit authorization and a recoverable backup
- Renaming columns → update every reference and delete the old field; do not retain dual writes, shadow fields, or old-name adapters

---

## 4. API Changes (Special Section)

- Adding, removing, renaming, or changing types requires checking every caller, document, and test
- When a new contract replaces an old one, update all controllable callers in the same version and directly delete the old field, endpoint, and implementation
- Do not retain deprecated routes, version-compatibility branches, old response keys, fallbacks, or dual-protocol handling
- If out-of-repository external callers cannot be updated together, report the impact and obtain a version-level decision; do not silently hide the issue with a compatibility layer
