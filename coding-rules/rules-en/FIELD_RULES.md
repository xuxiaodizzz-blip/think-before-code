# Domain Field Design Rules

> Field design is the foundation of architecture. A field mixing multiple responsibilities = architecture error.
> ⚠️ This file is not a suggestion — it's a gate. Any field operation must run §8 Gate Check.

---

## 1. Core Principle

Each field MUST represent ONE and ONLY ONE domain meaning.

Violation = Architecture Error

---

## 2. Responsibility Classification

Each field MUST belong to exactly ONE of the following categories:

| Category | Meaning | Example |
|---|---|---|
| `input` | User provided data | `selected_model`, `persona_ids`, `question` |
| `control` | State / flow control | `execution_token_cap`, `max_rounds`, `is_locked` |
| `computation` | Derived values | `total_cost_usd`, `compressed_token_count` |
| `display` | UI / presentation only | `status_label`, `badge_text`, `formatted_date` |
| `persistence` | Stored business data | `verdict`, `discussion_id`, `created_at` |
| `billing` | Financial settlement | `reserved_credits`, `final_credits_used` |
| `audit` | Post-hoc inspection | `input_tokens`, `models_touched`, `termination_reason` |

---

## 3. Forbidden Patterns (CRITICAL)

A field MUST NOT mix multiple responsibilities.

❌ Forbidden examples:

| Pattern | Why it breaks |
|---|---|
| input + computation | User choice gets overwritten by derived value |
| control + business data | Runtime flag contaminates persisted record |
| UI label + DB value | A display change forces a persistent-contract change |
| API adapter field reused as domain field | Third-party format change breaks core logic |
| billing + control | Budget cap confused with actual charge |

---

## 4. Field Naming Rules

- Names must reflect domain meaning, NOT UI or API shortcuts
- Avoid generic names:
  - ❌ `data`, `info`, `content` (unless strictly defined)
  - ❌ `status` (must be specific: `billing_status`, `generation_status`)
  - ❌ `config`, `settings`, `metadata` (high-risk "bag" fields)
- Use layer prefix when the same concept exists in multiple layers:
  - `plan_max_rounds` (plan tier) vs `discussion_max_rounds` (runtime)
  - `estimated_max_credits` (estimate) vs `final_credits_used` (settlement)

---

## 5. Anti-Coupling Rules

Fields MUST NOT:

- Be reused across layers with different meanings
- Encode multiple states in one field (use separate boolean/enum fields)
- Act as both identifier and display value
- Carry user intent and system decision in the same field

---

## 6. Exception Handling

The only allowed boundary exception:

- **Third-party adapter fields** — must be isolated in the adapter layer and never leak into domain models

Legacy compatibility is not an exception. When a field is replaced, switch every controllable reference to the final field in the same version and delete the old field; do not retain old-name adapters, dual writes, fallbacks, or migration code.

---

## 7. Violation Handling (MANDATORY)

If any field violates these rules during implementation:

1. **STOP** implementation
2. **Redesign** the field (split, rename, or relocate)
3. **Do NOT** patch around bad field design
4. **Record** the violation and fix in project memory

---

## 8. FIELD_GATE_CHECK — Mandatory Field Gate (Code-Level Enforcement)

> This is not an optional review — it's a hard gate before writing any field code.

### Trigger Conditions

The following operations must pass Gate Check first:

- Adding a database column / model field
- Adding an API response key
- Adding a DTO / Schema property
- Modifying an existing field's type or purpose
- Adding a config key

**Does NOT trigger**: Pure local variables, function parameters, temporary intermediates.

### Check Process

For each field involved, agent **must output structured JSON** (non-JSON format = gate failed = cannot proceed):

```json
{
  "field": "<field_name>",
  "location": "<model | api_response | dto | config>",
  "category": "<input | control | computation | display | persistence | billing | audit>",
  "single_responsibility": true,
  "name_valid": true,
  "coupling_risk": "none",
  "violations": [],
  "verdict": "PASS"
}
```

Field descriptions:
- `single_responsibility`: when `false`, must include `"mixed_categories": ["category1", "category2"]`
- `name_valid`: when `false`, must include `"suggested_name": "better_name"`
- `coupling_risk`: `"none"` or a specific description string
- `violations`: empty array = no violations; non-empty = list specific violations (e.g., `"§3 billing+control mixed"`)
- `verdict`: can only be `"PASS"` or `"REDESIGN"`

### Format Enforcement

⚠️ **If agent output is not valid JSON → gate is failed → cannot proceed with code.**
Agent must re-output in correct format before continuing.

### Judgment Rules

| verdict | Next Action |
|---|---|
| `"PASS"` | Proceed with code |
| `"REDESIGN"` | **Stop immediately**, propose split/rename plan, wait for user confirmation |

### Batch Check

If a task involves multiple fields, output a JSON array, **check all fields** before writing any code.
Any single field with `"REDESIGN"` → entire task pauses.

### Examples

❌ REDESIGN:
```json
{
  "field": "max_credits",
  "location": "model",
  "category": "billing",
  "single_responsibility": false,
  "mixed_categories": ["control", "billing"],
  "name_valid": false,
  "suggested_name": "plan_credit_limit (control) + final_credits_used (billing)",
  "coupling_risk": "Frontend uses for display, backend uses as billing cap, meaning drifts",
  "violations": ["§3 billing+control mixed", "§5 cross-layer reuse"],
  "verdict": "REDESIGN"
}
```

✅ PASS:
```json
{
  "field": "generation_status",
  "location": "model",
  "category": "control",
  "single_responsibility": true,
  "name_valid": true,
  "coupling_risk": "none",
  "violations": [],
  "verdict": "PASS"
}
```
