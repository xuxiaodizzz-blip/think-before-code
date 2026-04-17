# Module Tech Spec: Task

> Phase: Phase 1 (MVP)
> Layer: data + service + api

## Responsibility

Task CRUD, status transitions, project membership, and assignment management.

---

## Input

| Source | Data | Format | Required |
|---|---|---|---|
| Client | Create task | `{title, description?, project_id, assignee_id?}` | title + project_id required |
| Client | Update task | `{title?, description?, task_status?, assignee_id?}` | At least one field |
| Route param | Task ID | UUID | Yes |

## Output

| Consumer | Data | Format |
|---|---|---|
| Client | Task detail | `{id, title, description, task_status, project_id, assignee_id, created_at, updated_at}` |
| Client | Task list | `{items: Task[], total: int, page: int}` |

## Dependencies

| Module/Service | Dependency Type | Interaction | Failure Handling |
|---|---|---|---|
| User (data model) | Hard | DB FK (assignee) | Invalid assignee_id → 422 |
| Project (data model) | Hard | DB FK (project) | Invalid project_id → 422 |
| Auth | Hard | Dependency injection current_user | Unauthenticated → 401 |
| BillingMiddleware | Hard | Middleware auto-intercept | Insufficient balance → 402 |

## State Changes

| Target | Operation | Trigger |
|---|---|---|
| tasks table | Create | Create task |
| tasks table | Update | Update task / status change |
| tasks table | Delete (soft) | Delete task |

---

## Data Model

```
Task
├── id: UUID — [persistence] Primary key
├── title: str (max 200) — [input] Task title
├── description: str? — [input] Task description (optional)
├── task_status: str — [control] Task status enum
├── project_id: UUID (FK→projects) — [persistence] Owning project
├── creator_id: UUID (FK→users) — [persistence] Creator
├── assignee_id: UUID? (FK→users) — [input] Assignee (optional)
├── is_deleted: bool — [control] Soft delete flag
├── created_at: datetime — [audit] Creation time UTC
└── updated_at: datetime — [audit] Last update time UTC
```

### Status Enum

```
task_status: "todo" → "in_progress" → "done" | "cancelled"
```

Valid transitions:
- `todo` → `in_progress`, `cancelled`
- `in_progress` → `done`, `cancelled`, `todo` (revert)
- `done` → `todo` (reopen)
- `cancelled` → `todo` (reopen)

---

## Coupling Analysis

### Interactions with Other Modules

```
[Task] --{data coupling: projects table (read-only FK)}--> [Project]
[Task] --{data coupling: users table (read-only FK, creator + assignee)}--> [User]
[BillingMiddleware] --{interface coupling: intercepts POST/PUT/DELETE}--> [Task API]
```

### Coupling Risks

| Coupling Point | Risk Level | Risk Description | Mitigation |
|---|---|---|---|
| project_id FK | 🟡 Medium | Tasks orphaned after project deletion | Project uses soft delete, tasks preserved but no new tasks allowed |
| assignee_id FK | 🟡 Medium | Task assignment invalid after user deactivation | Don't auto-clear assignee, annotate user status on query |
| task_status transitions | 🟡 Medium | Illegal status jumps | Validate legal transitions in service layer, reject illegal jumps |

---

## Field Risks

| Field | Risk Type | Level | Mitigation |
|---|---|---|---|
| task_status | Catch-all status risk | 🟡 Medium | Named specifically (not generic `status`), restricted to enum with legal transition matrix |
| is_deleted | Dual control risk | 🟡 Medium | Only represents "user deleted", not reused for other meanings (e.g., archived) |

### FIELD_GATE_CHECK Results

```json
[
  {
    "field": "task_status",
    "location": "model",
    "category": "control",
    "single_responsibility": true,
    "name_valid": true,
    "coupling_risk": "none",
    "violations": [],
    "verdict": "PASS"
  },
  {
    "field": "is_deleted",
    "location": "model",
    "category": "control",
    "single_responsibility": true,
    "name_valid": true,
    "coupling_risk": "none",
    "violations": [],
    "verdict": "PASS"
  }
]
```

---

## Interface Design

| Method | Path | Description | Request Body | Response |
|---|---|---|---|---|
| POST | /api/tasks | Create task | `{title, description?, project_id, assignee_id?}` | Task |
| GET | /api/tasks | List (paginated + filtered) | query: `project_id, status, page, size` | `{items, total, page}` |
| GET | /api/tasks/:id | Detail | — | Task |
| PUT | /api/tasks/:id | Update | `{title?, description?, task_status?, assignee_id?}` | Task |
| DELETE | /api/tasks/:id | Soft delete | — | `{ok: true}` |

---

## Constraints & Boundaries

| # | Scenario | Handling | Source |
|---|---|---|---|
| 1 | Title empty or exceeds 200 chars | Return 422 | Defensive |
| 2 | project_id doesn't exist or doesn't belong to current user | Return 404 | Defensive |
| 3 | assignee_id is not a project member | Return 422, "assignee must be a project member" | Defensive |
| 4 | Illegal status transition (e.g., todo → done) | Return 422 with valid transition options | QA |
| 5 | Delete an already-deleted task | Idempotent handling, return 200 | QA |
| 6 | Large pagination requests | Limit page_size ≤ 100 | Architect |
