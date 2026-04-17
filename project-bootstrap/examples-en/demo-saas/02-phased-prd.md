# Phased PRD: TaskFlow

> Based on Project Brief, split into deliverable phases. Each phase delivers independent value.

---

## Tech Stack

| Dimension | Choice | Rationale |
|---|---|---|
| Language | Python 3.11+ | Team familiarity, mature FastAPI ecosystem |
| Backend framework | FastAPI | Built-in OpenAPI docs, async support, type safety |
| Database | PostgreSQL | Relational data naturally fits task management, supports transactions |
| ORM | SQLAlchemy 2.0 | Mature, type-safe, async support |
| Migration | Alembic | Standard companion to SQLAlchemy |
| Authentication | JWT (python-jose) | Stateless, API-first friendly |
| Deployment | Docker + docker-compose | Solo ops, simple and reliable |

---

## Phase 1: MVP — Users can manage tasks via API and be billed

**Done criteria**: User registers → creates project → creates task → changes status → API calls are billed

### Module List

| Module | Layer | New/Modified | Priority | Hard Deps | Soft Deps |
|---|---|---|---|---|---|
| User | data | New | P0 | — | — |
| Auth | service + api | New | P0 | User | — |
| Project | data + service + api | New | P0 | User | — |
| Task | data + service + api | New | P0 | User, Project | — |
| Billing | data + service | New | P0 | User | — |
| BillingMiddleware | infra | New | P0 | Billing | — |

### Module Dependencies

```
[Auth] --{data coupling: users table}--> [User]
[Project] --{data coupling: users table (owner)}--> [User]
[Task] --{data coupling: projects table}--> [Project]
[Task] --{data coupling: users table (assignee)}--> [User]
[BillingMiddleware] --{interface coupling: check_and_deduct()}--> [Billing]
[Billing] --{data coupling: users table (credit_balance)}--> [User]
```

### Out of Scope (Phase 1 explicit exclusions)

- Team invitations / role-based permissions (all project members have equal permissions)
- Task comments
- API Key authentication (JWT only)
- Credit card payments (manual top-up only)
- Usage statistics dashboard

---

## Phase 2: Enhancement — Team collaboration + real-time notifications

**Done criteria**: Teams can invite members, assign roles; task changes trigger real-time notifications

### Module List

| Module | Layer | New/Modified | Priority | Hard Deps | Soft Deps |
|---|---|---|---|---|---|
| TeamRole | data + service | New | P0 | User, Project | — |
| Notification | service + infra | New | P1 | User, Task | — |
| WebSocket | api | New | P1 | Auth, Notification | — |
| TaskComment | data + api | New | P1 | User, Task | — |

---

## Phase 3+: Future

| Feature | Description | Expected Phase |
|---|---|---|
| API Key Auth | Support API Key in addition to JWT | Phase 3 |
| Stripe Integration | Automatic top-up / subscription | Phase 3 |
| Usage Analytics | Dashboard + export | Phase 3 |
| Webhooks | Event push to external systems | Phase 4 |
| File Attachments | Task attachment uploads | Phase 4 |

---

## Global Constraints

- All APIs require JWT authentication (no anonymous access)
- All write operations must pass through BillingMiddleware for billing
- Database operations must be within transactions
- All monetary amounts stored as **integer cents** to avoid floating-point precision issues
- All times in UTC, fields use `_at` suffix
