# Module Tech Spec: Auth

> Phase: Phase 1 (MVP)
> Layer: service + api

## Responsibility

Handle user registration, login, JWT token issuance and verification.

---

## Input

| Source | Data | Format | Required |
|---|---|---|---|
| Client | Registration info | `{email: str, password: str, name: str}` | Yes |
| Client | Login info | `{email: str, password: str}` | Yes |
| Request header | JWT Token | `Authorization: Bearer <token>` | Yes (except register/login) |

## Output

| Consumer | Data | Format |
|---|---|---|
| Client | Login success | `{access_token: str, token_type: "bearer"}` |
| Other modules | Current user | `User` object (via dependency injection) |

## Dependencies

| Module/Service | Dependency Type | Interaction | Failure Handling |
|---|---|---|---|
| User (data model) | Hard | DB query | Return 401 |

## State Changes

| Target | Operation | Trigger |
|---|---|---|
| users table | Create | Register new user |

---

## Data Model

```
User
├── id: UUID — [persistence] Primary key
├── email: str (unique) — [input] User email, used for login
├── hashed_password: str — [persistence] bcrypt hashed password
├── display_name: str — [input] Display name
├── is_active: bool — [control] Whether account is active
├── credit_balance_cents: int — [billing] Credit balance (cents)
├── created_at: datetime — [audit] Creation time UTC
└── updated_at: datetime — [audit] Last update time UTC
```

---

## Coupling Analysis

### Interactions with Other Modules

```
[Auth] --{data coupling: users table (read/write)}--> [User model]
[Project] --{data coupling: users.id (read-only)}--> [Auth-provided current_user]
[Task] --{data coupling: users.id (read-only)}--> [Auth-provided current_user]
[Billing] --{data coupling: users.credit_balance_cents (read/write)}--> [User model]
```

### Coupling Risks

| Coupling Point | Risk Level | Risk Description | Mitigation |
|---|---|---|---|
| Auth + Billing both write users table | 🔴 High | credit_balance_cents written by Billing, Auth should not touch it | Auth only writes auth-related fields, Billing has exclusive ownership of credit_balance_cents |

---

## Field Risks

| Field | Risk Type | Level | Mitigation |
|---|---|---|---|
| credit_balance_cents | Cross-module write | 🔴 High | Only Billing module can write; Auth sets default at registration then never touches it again |
| is_active | Dual-identity risk | 🟡 Medium | Clarify: only Auth controls this; Billing overdue does NOT modify this field (use billing_status instead) |

### FIELD_GATE_CHECK Results

```json
[
  {
    "field": "credit_balance_cents",
    "location": "model",
    "category": "billing",
    "single_responsibility": true,
    "name_valid": true,
    "coupling_risk": "Auth writes initial value at registration, afterward only Billing module reads/writes",
    "violations": [],
    "verdict": "PASS"
  },
  {
    "field": "is_active",
    "location": "model",
    "category": "control",
    "single_responsibility": true,
    "name_valid": true,
    "coupling_risk": "Must ensure Billing does not reuse this field to represent overdue status",
    "violations": [],
    "verdict": "PASS"
  }
]
```

---

## Interface Design

| Method | Path | Description | Request Body | Response |
|---|---|---|---|---|
| POST | /api/auth/register | Register | `{email, password, name}` | `{id, email, name}` |
| POST | /api/auth/login | Login | `{email, password}` | `{access_token, token_type}` |
| GET | /api/auth/me | Current user | — | `{id, email, name, credit_balance_cents}` |

---

## Constraints & Boundaries

| # | Scenario | Handling | Source |
|---|---|---|---|
| 1 | Duplicate email registration | Return 409 Conflict | Defensive |
| 2 | Empty or too-short password | Return 422, minimum 8 characters | Defensive |
| 3 | JWT expired | Return 401, client re-authenticates | Defensive |
| 4 | Brute-force login attempts | Same IP, 10 failures within 5 min → Return 429 | QA |
| 5 | Concurrent registration with same email | DB unique constraint as safety net, catch IntegrityError → 409 | Architect |
