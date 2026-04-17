# Module Tech Spec: Billing

> Phase: Phase 1 (MVP)
> Layer: data + service + infra (middleware)

## Responsibility

Manage user credit balance: query balance, deduct charges, reject over-limit requests.

---

## Input

| Source | Data | Format | Required |
|---|---|---|---|
| BillingMiddleware | Current user + API path | User object + request path | Yes |
| Admin panel | Top-up request | `{user_id: UUID, amount_cents: int, reason: str}` | Yes |

## Output

| Consumer | Data | Format |
|---|---|---|
| BillingMiddleware | Allow/deny + remaining balance | `{allowed: bool, remaining_cents: int}` |
| Client (via API) | Balance info | `{credit_balance_cents: int}` |

## Dependencies

| Module/Service | Dependency Type | Interaction | Failure Handling |
|---|---|---|---|
| User (data model) | Hard | DB read/write credit_balance_cents | Return 503 |

## State Changes

| Target | Operation | Trigger |
|---|---|---|
| users.credit_balance_cents | Update (deduct) | Each API write operation |
| billing_transactions table | Create | Each deduction or top-up |

---

## Data Model

```
BillingTransaction
├── id: UUID — [persistence] Primary key
├── user_id: UUID (FK→users) — [persistence] Owning user
├── amount_cents: int — [billing] Change amount (positive=top-up, negative=charge)
├── balance_after_cents: int — [billing] Balance after change
├── transaction_type: str — [control] "charge" | "topup" | "refund"
├── description: str — [audit] Operation description (e.g., "POST /api/tasks")
├── created_at: datetime — [audit] Transaction time UTC
```

---

## Coupling Analysis

### Interactions with Other Modules

```
[BillingMiddleware] --{interface coupling: check_and_deduct(user, cost)}--> [Billing]
[Billing] --{data coupling: users.credit_balance_cents (read/write)}--> [User model]
[Auth] --{data coupling: users.credit_balance_cents (writes initial value at registration only)}--> [User model]
```

### Coupling Risks

| Coupling Point | Risk Level | Risk Description | Mitigation |
|---|---|---|---|
| credit_balance_cents multi-module access | 🔴 High | Auth writes initial value at registration, Billing reads/writes, API layer reads | Write access exclusively owned by Billing (Auth registration goes through Billing.init_credits() indirectly) |
| Billing + business operation non-atomic | 🔴 High | Credits deducted but business operation fails → money charged but nothing done | Complete billing + business operation within the same database transaction |
| Concurrent billing race condition | 🟡 Medium | Two requests billing simultaneously may cause negative balance | SELECT ... FOR UPDATE row lock |

---

## Field Risks

| Field | Risk Type | Level | Mitigation |
|---|---|---|---|
| amount_cents | Amount ambiguity | 🟡 Medium | Field name already includes `_cents` suffix, clearly in cents |
| credit_balance_cents (on User) | Cross-module write | 🔴 High | Billing has exclusive write ownership, atomicity guaranteed via FOR UPDATE |
| transaction_type | Catch-all status risk | 🟡 Medium | Restricted to enum "charge" / "topup" / "refund", not using generic status |

### FIELD_GATE_CHECK Results

```json
[
  {
    "field": "amount_cents",
    "location": "model",
    "category": "billing",
    "single_responsibility": true,
    "name_valid": true,
    "coupling_risk": "none",
    "violations": [],
    "verdict": "PASS"
  },
  {
    "field": "balance_after_cents",
    "location": "model",
    "category": "billing",
    "single_responsibility": true,
    "name_valid": true,
    "coupling_risk": "none",
    "violations": [],
    "verdict": "PASS"
  },
  {
    "field": "transaction_type",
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

### Internal Interface (called by BillingMiddleware)

```python
class BillingService:
    async def check_and_deduct(self, user_id: UUID, cost_cents: int, description: str) -> BillingResult
    async def init_credits(self, user_id: UUID, initial_cents: int) -> None
    async def get_balance(self, user_id: UUID) -> int
```

### API Endpoints

| Method | Path | Description | Request Body | Response |
|---|---|---|---|---|
| GET | /api/billing/balance | Query balance | — | `{credit_balance_cents: int}` |
| GET | /api/billing/transactions | Transaction history | — | `[{id, amount_cents, balance_after_cents, type, description, created_at}]` |
| POST | /api/billing/topup | Top-up (admin) | `{user_id, amount_cents, reason}` | `{new_balance_cents: int}` |

---

## Constraints & Boundaries

| # | Scenario | Handling | Source |
|---|---|---|---|
| 1 | Insufficient balance | Return 402 Payment Required with current balance | Defensive |
| 2 | Top-up amount negative or zero | Return 422 | Defensive |
| 3 | Concurrent billing causes negative balance | SELECT FOR UPDATE + CHECK >= cost | Architect |
| 4 | Billing succeeds but subsequent business operation fails | Same transaction, business failure triggers automatic billing rollback | QA |
| 5 | Transaction records and balance inconsistent | balance_after_cents computed and recorded synchronously during billing | QA |
| 6 | Admin top-up with no upper limit | Record audit log, no limit on top-up amount | Defensive |
