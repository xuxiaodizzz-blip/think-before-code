# Coupling Map: TaskFlow Phase 1

> Overview of all Phase 1 module interactions.

---

## Module Interaction Diagram

```
┌──────────┐     ┌──────────────────┐     ┌──────────┐
│  Client  │────▶│ BillingMiddleware │────▶│  Router  │
└──────────┘     └────────┬─────────┘     └────┬─────┘
                          │                     │
                          ▼                     ▼
                   ┌──────────┐          ┌──────────┐
                   │ Billing  │          │ Service  │
                   │ Service  │          │(Task/Proj)│
                   └────┬─────┘          └────┬─────┘
                        │                     │
                        ▼                     ▼
                 ┌────────────────────────────────┐
                 │           Database              │
                 │  users │ projects │ tasks │ txn │
                 └────────────────────────────────┘
```

## Data Ownership

| Table | Owner (Write Access) | Readers |
|---|---|---|
| users (auth fields) | Auth | All modules |
| users.credit_balance_cents | Billing (exclusive) | Auth (read-only, /me endpoint), BillingMiddleware |
| projects | ProjectService | TaskService (read-only FK) |
| tasks | TaskService | — |
| billing_transactions | BillingService (exclusive) | Client (read-only, transaction history API) |

## Coupling List

| Source Module | → | Target Module | Coupling Type | Shared Content | Risk |
|---|---|---|---|---|---|
| Auth | → | User model | Data coupling | users table (read/write auth fields) | 🟢 Low |
| Billing | → | User model | Data coupling | users.credit_balance_cents | 🔴 Requires FOR UPDATE |
| BillingMiddleware | → | Billing | Interface coupling | check_and_deduct() | 🟢 Low |
| Task | → | Project | Data coupling | projects table (read-only FK) | 🟢 Low |
| Task | → | User model | Data coupling | users table (read-only FK) | 🟢 Low |
| Project | → | User model | Data coupling | users table (read-only FK) | 🟢 Low |

## Key Decisions

1. **credit_balance_cents write access belongs to Billing** — Auth registration goes through `BillingService.init_credits()` indirectly, never touches it afterward
2. **Billing at middleware layer** — Business services are billing-unaware, BillingMiddleware intercepts before request reaches router
3. **Soft delete** — Both projects and tasks use `is_deleted` soft delete, no physical deletion
4. **Status transitions validated in service layer** — Router layer does not validate, all legal transition checks unified in TaskService
