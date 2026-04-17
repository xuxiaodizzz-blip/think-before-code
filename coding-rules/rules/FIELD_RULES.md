# Domain Field Design Rules

> 字段设计是架构的基石。一个字段混杂多个职责 = 架构错误。
> ⚠️ 本文件不是建议，是门禁。涉及字段操作时必须运行 §8 Gate Check。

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
| UI label + DB value | Display change forces schema migration |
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
  - `plan_max_rounds` (套餐层) vs `discussion_max_rounds` (运行层)
  - `estimated_max_credits` (预估) vs `final_credits_used` (结算)

---

## 5. Anti-Coupling Rules

Fields MUST NOT:

- Be reused across layers with different meanings
- Encode multiple states in one field (use separate boolean/enum fields)
- Act as both identifier and display value
- Carry user intent and system decision in the same field

---

## 6. Exception Handling

Only allowed exceptions:

- **Legacy compatibility** — must be documented with migration plan
- **Third-party adapter fields** — must be isolated in adapter layer, never leak into domain models

---

## 7. Violation Handling (MANDATORY)

If any field violates these rules during implementation:

1. **STOP** implementation
2. **Redesign** the field (split, rename, or relocate)
3. **Do NOT** patch around bad field design
4. **Record** the violation and fix in project memory

---

## 8. FIELD_GATE_CHECK — 字段门禁（代码级强制）

> 这不是可选的审查，这是写字段代码前的**硬性门禁**。

### 触发条件

以下操作必须先通过 Gate Check：

- 新增数据库列 / 模型字段
- 新增 API 响应键
- 新增 DTO / Schema 属性
- 修改已有字段的类型或用途
- 新增配置项 key

**不触发**：纯本地变量、函数参数、临时中间变量。

### 检查流程

对每个涉及的字段，agent **必须输出结构化 JSON**（非 JSON 格式 = 门禁未通过 = 不允许继续）：

```json
{
  "field": "<字段名>",
  "location": "<model | api_response | dto | config>",
  "category": "<input | control | computation | display | persistence | billing | audit>",
  "single_responsibility": true,
  "name_valid": true,
  "coupling_risk": "none",
  "violations": [],
  "verdict": "PASS"
}
```

字段说明：
- `single_responsibility`: `false` 时必须附带 `"mixed_categories": ["category1", "category2"]`
- `name_valid`: `false` 时必须附带 `"suggested_name": "better_name"`
- `coupling_risk`: `"none"` 或具体描述字符串
- `violations`: 空数组 = 无违规；非空 = 列出具体违规条目（如 `"§3 billing+control mixed"`)
- `verdict`: 只能是 `"PASS"` 或 `"REDESIGN"`

### 格式强制

⚠️ **如果 agent 输出的不是合法 JSON → 视为门禁未通过 → 禁止继续写代码。**
Agent 必须重新输出正确格式后才能继续。

### 判定规则

| verdict | 后续动作 |
|---|---|
| `"PASS"` | 继续写代码 |
| `"REDESIGN"` | **立即停止**，提出拆分/重命名方案，等用户确认后再继续 |

### 批量检查

如果一个任务涉及多个字段，输出 JSON 数组，**全部检查完**再写任何代码。
任何一个字段 `"REDESIGN"` → 整个任务暂停。

### 示例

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
  "coupling_risk": "前端用作显示，后端用作扣费上限，含义漂移",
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
