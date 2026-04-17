# Module Tech Spec: Billing

> 所属 Phase: Phase 1 (MVP)
> 所属层: data + service + infra (middleware)

## 职责

管理用户信用额度：查询余额、扣减费用、拒绝超额请求。

---

## 输入

| 来源 | 数据 | 格式 | 必填 |
|---|---|---|---|
| BillingMiddleware | 当前用户 + API 路径 | User 对象 + request path | 是 |
| 管理后台 | 充值请求 | `{user_id: UUID, amount_cents: int, reason: str}` | 是 |

## 输出

| 目标 | 数据 | 格式 |
|---|---|---|
| BillingMiddleware | 是否允许 + 剩余额度 | `{allowed: bool, remaining_cents: int}` |
| 客户端（via API） | 余额信息 | `{credit_balance_cents: int}` |

## 依赖

| 依赖模块/服务 | 依赖类型 | 交互方式 | 失败时处理 |
|---|---|---|---|
| User (数据模型) | 强 | DB 读写 credit_balance_cents | 返回 503 |

## 状态变化

| 目标 | 操作 | 触发条件 |
|---|---|---|
| users.credit_balance_cents | Update (扣减) | 每次 API 写操作 |
| billing_transactions 表 | Create | 每次扣减或充值 |

---

## 数据模型

```
BillingTransaction
├── id: UUID — [persistence] 主键
├── user_id: UUID (FK→users) — [persistence] 所属用户
├── amount_cents: int — [billing] 变动金额（正=充值，负=扣减）
├── balance_after_cents: int — [billing] 变动后余额
├── transaction_type: str — [control] "charge" | "topup" | "refund"
├── description: str — [audit] 操作描述（如 "POST /api/tasks"）
├── created_at: datetime — [audit] 交易时间 UTC
```

---

## 耦合分析

### 与其他模块的交互

```
[BillingMiddleware] --{接口耦合: check_and_deduct(user, cost)}--> [Billing]
[Billing] --{数据耦合: users.credit_balance_cents (读写)}--> [User 模型]
[Auth] --{数据耦合: users.credit_balance_cents (只在注册时写初始值)}--> [User 模型]
```

### 耦合风险

| 耦合点 | 风险级别 | 风险描述 | 处理方案 |
|---|---|---|---|
| credit_balance_cents 多模块访问 | 🔴 高 | Auth 注册写初始值、Billing 读写、API 层读 | 写入权只归 Billing（Auth 注册通过 Billing.init_credits() 间接写） |
| 扣费 + 业务操作非原子 | 🔴 高 | 扣了钱但业务操作失败 → 钱扣了事没办 | 同一个数据库事务内完成扣费+业务操作 |
| 并发扣费竞态 | 🟡 中 | 两个请求同时扣费可能导致余额为负 | SELECT ... FOR UPDATE 行锁 |

---

## 字段风险

| 字段 | 风险类型 | 级别 | 处理方案 |
|---|---|---|---|
| amount_cents | 金额歧义 | 🟡 中 | 字段名已带 `_cents` 后缀，明确是分 |
| credit_balance_cents (on User) | 跨模块写入 | 🔴 高 | Billing 独占写权限，通过 FOR UPDATE 保证原子性 |
| transaction_type | 万能状态风险 | 🟡 中 | 限定为枚举 "charge" / "topup" / "refund"，不用 status |

### FIELD_GATE_CHECK 结果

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

## 接口设计

### 内部接口（BillingMiddleware 调用）

```python
class BillingService:
    async def check_and_deduct(self, user_id: UUID, cost_cents: int, description: str) -> BillingResult
    async def init_credits(self, user_id: UUID, initial_cents: int) -> None
    async def get_balance(self, user_id: UUID) -> int
```

### API Endpoints

| Method | Path | 描述 | 请求体 | 响应 |
|---|---|---|---|---|
| GET | /api/billing/balance | 查询余额 | — | `{credit_balance_cents: int}` |
| GET | /api/billing/transactions | 交易记录 | — | `[{id, amount_cents, balance_after_cents, type, description, created_at}]` |
| POST | /api/billing/topup | 充值（管理员） | `{user_id, amount_cents, reason}` | `{new_balance_cents: int}` |

---

## 约束 & 边界

| # | 场景 | 处理方式 | 来源 |
|---|---|---|---|
| 1 | 余额不足 | 返回 402 Payment Required，附带当前余额 | 防御 |
| 2 | 充值金额为负或为零 | 返回 422 | 防御 |
| 3 | 并发扣费导致余额为负 | SELECT FOR UPDATE + CHECK >= cost | 架构师 |
| 4 | 扣费成功但后续业务操作失败 | 同一事务，业务失败则自动回滚扣费 | QA |
| 5 | 交易记录和余额不一致 | balance_after_cents 在扣费时同步计算并记录 | QA |
| 6 | 管理员充值无上限 | 记录审计日志，不限制充值金额 | 防御 |
