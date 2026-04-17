# Module Tech Spec Writing Guide

> Agent must read this file before starting Phase 3.

---

## 1. Tech Spec Structure

Every module's Tech Spec must cover these 6 items:

| Item | Content | Why It Matters |
|---|---|---|
| Input | What data received, format, source | Prevent interface mismatch |
| Output | What data returned, format, consumer | Prevent downstream errors |
| Dependencies | Which modules / external services | Control coupling |
| State changes | DB? Cache? Files? | Prevent side effects |
| Coupling points | Data exchange with which modules | See §2 |
| Field risks | Which fields need extra care | See §3 |

---

## 2. Coupling Analysis (Key Focus)

### Coupling Types

| Type | Description | Risk | Handling |
|---|---|---|---|
| Data coupling | Shared database table or field | High | Assign clear ownership: who reads, who writes |
| Interface coupling | Interaction via API / function calls | Medium | Define interface contract, version it |
| Event coupling | Interaction via events / messages | Low | Document event schema |
| Temporal coupling | Must execute in specific order | High | Explicitly annotate execution order |

### Coupling Map

For all modules in the current phase, draw interaction relationships:

```
Format:
[ModuleA] --{coupling type: shared content}--> [ModuleB]

Example:
[UserService] --{data coupling: users table}--> [AuthService]
[OrderService] --{interface coupling: GET /api/users/:id}--> [UserService]
[PaymentService] --{event coupling: order.completed}--> [OrderService]
```

### Coupling Warnings

These situations need special attention (Agent must check):

- 🔴 Two modules writing the same table → must assign write ownership, only one module writes
- 🔴 Circular dependency (A calls B, B calls A) → must refactor, introduce middle layer or events
- 🟡 A field read by 3+ modules → consider distributing via DTO / events
- 🟡 One module's output is another's control signal → check if responsibility boundaries are crossed

### Coupling Resolution Decisions

| Situation | Recommended Approach |
|---|---|
| Two modules need to share data | One module owns data, other reads via interface |
| Two modules need synchronized state | Event-driven: one emits, other subscribes |
| Multiple modules need same config | Extract as independent config module |
| Frontend and backend need same data structure | Define DTO / Schema, each side maps independently |

---

## 3. Field Risk Annotation (Key Focus)

### High-Risk Field Patterns

Most common field design mistakes in new projects:

| Pattern | Description | Common In | Prevention |
|---|---|---|---|
| Dual-identity field | One field is both input and computed result | Prices, quantities, statuses | Split into `input_xxx` and `computed_xxx` |
| Cross-layer shared field | Frontend display and DB storage same name but different meaning | Status values, labels | Layer prefix: `display_status` vs `db_status` |
| Catch-all config | One JSON field for all configuration | Early project shortcuts | Split by responsibility: `auth_config`, `render_config` |
| Amount ambiguity | Unclear units (cents vs dollars vs USD vs credits) | Billing systems | Include unit in name: `price_cents`, `cost_usd` |
| Time ambiguity | Unclear timezone, unclear precision | All time fields | Standardize UTC, name with `_at` or `_date` suffix |
| Catch-all status field | One status carries multiple state dimensions | Orders, tasks | Split into `payment_status`, `delivery_status` |

### Field Review Process

For each field in a module's data model, check one by one:

1. **Classify** — Which responsibility category? (input / control / computation / display / persistence / billing / audit)
2. **Single responsibility** — Does it mix multiple categories?
3. **Naming** — Does the name accurately express the meaning? Avoid `data`, `info`, `config`, `status` generics
4. **Coupling check** — Is it used by other modules with different meanings?

### Pre-run FIELD_GATE_CHECK

For identified high-risk fields, pre-run FIELD_GATE_CHECK in Phase 3 (Agent OS FIELD_RULES §8).

Output must be valid JSON:

```json
{
  "field": "field_name",
  "location": "model | api_response | dto | config",
  "category": "input | control | computation | display | persistence | billing | audit",
  "single_responsibility": true,
  "name_valid": true,
  "coupling_risk": "none",
  "violations": [],
  "verdict": "PASS"
}
```

Any field with verdict = `"REDESIGN"` → that module's Tech Spec pauses, resolve field design first.

### Field Risk Output Format

In the module Tech Spec, field risk section format:

```
| Field | Risk Type | Level | Mitigation |
|---|---|---|---|
| status | Dual-identity | 🔴 High | Split into generation_status (control) + display_status (display) |
| config | Catch-all config | 🟡 Medium | Split into auth_config + render_config |
| amount | Amount ambiguity | 🔴 High | Rename to price_cents, store in cents |
```

---

## 4. Constraint Review (Reuse Agent OS Three-Role Review)

For each module, Agent must review from three roles:

### Role A: Architect
- Is this module's responsibility boundary clear?
- Is the coupling with other modules reasonable?
- Is data flow unidirectional? Any cycles?

### Role B: Defensive Programming
- Every input point: null? too long? wrong format? malicious content?
- Every external call: timeout? failure? retry strategy?
- Every state change: concurrent conflict? interruption recovery? rollback?
- Every user action: permission check? rate limiting?

### Role C: QA
- Can the happy path work?
- List at least 3 exception scenarios
- If this module fails, which other modules are affected?

**Output format:**

```
Module: [name]
Constraint 1: [boundary scenario] → [handling approach]
Constraint 2: [boundary scenario] → [handling approach]
Constraint 3: [boundary scenario] → [handling approach]
```

---

## 5. Tech Spec Quality Check

Self-check after writing all module Tech Specs:

- [ ] All 6 items filled for every module
- [ ] Coupling map covers all inter-module interactions
- [ ] No unresolved 🔴 coupling warnings
- [ ] High-risk fields all ran through FIELD_GATE_CHECK
- [ ] No fields with verdict = REDESIGN remaining
- [ ] Each module lists at least 3 constraints/boundary scenarios
- [ ] All fields in data models have responsibility category annotated
