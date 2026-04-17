# Module Tech Spec: [Module Name]

> Phase: [Phase 1 / Phase 2]
> Layer: [data / service / api / frontend / infra]
> Priority: [P0 / P1 / P2]

---

## 1. Overview

[One sentence: what does this module do, what problem does it solve]

## 2. Input / Output

### Input

| Source | Data | Format | Validation |
|---|---|---|---|
| [who provides it] | [what data] | [type/structure] | [required? type check? range?] |

### Output

| Consumer | Data | Format | Notes |
|---|---|---|---|
| [who uses it] | [what data] | [type/structure] | |

## 3. Dependencies

| Dependency | Type | Degree | Impact |
|---|---|---|---|
| [module/service name] | Hard/Soft | data/interface/event | [what happens without it] |

## 4. Data Model

```python
class ModelName(Base):
    __tablename__ = "table_name"

    field_name = Column(Type)  # [category] description
```

### Field Responsibility Classification

| Field | Category | Single Responsibility | Risk |
|---|---|---|---|
| [field] | [input/control/computation/display/persistence/billing/audit] | ✅/❌ | [none/description] |

### FIELD_GATE_CHECK (pre-check for high-risk fields)

```json
[
  {
    "field": "field_name",
    "location": "model",
    "category": "category",
    "single_responsibility": true,
    "name_valid": true,
    "coupling_risk": "none",
    "violations": [],
    "verdict": "PASS"
  }
]
```

## 5. Interface Design

### API (if applicable)

```
METHOD /api/path
Request: { ... }
Response: { ... }
Error Response: { "error": "...", "code": "..." }
```

### Internal Interface (if applicable)

```python
def function_name(param: Type) -> ReturnType:
    """description"""
```

## 6. State Changes

| Trigger | State Before → After | Affected | Reversible |
|---|---|---|---|
| [action] | [state A → state B] | [tables/caches/files] | Yes/No |

## 7. Coupling Points

```
[This module] --{coupling type: shared content}--> [Other module]
```

### Coupling Risks & Mitigation

| Coupling | Risk Level | Mitigation |
|---|---|---|
| [description] | 🔴/🟡/🟢 | [approach] |

## 8. Constraint Review

### Architect Perspective

- [Coupling assessment]
- [Data flow direction]

### Defensive Programming Perspective

| Scenario | Handling |
|---|---|
| Input is null/empty | [approach] |
| External service timeout | [approach] |
| Concurrent access conflict | [approach] |
| Insufficient permissions | [approach] |

### QA Perspective

**Happy path**: [description]

**Exception scenarios**:
1. [Scenario 1] → [expected behavior]
2. [Scenario 2] → [expected behavior]
3. [Scenario 3] → [expected behavior]

## 9. Field Risk Summary

| Field | Risk Type | Level | Mitigation |
|---|---|---|---|
| [field] | [risk type] | 🔴/🟡/🟢 | [approach] |
