# Module Tech Spec: Auth

> 所属 Phase: Phase 1 (MVP)
> 所属层: service + api

## 职责

处理用户注册、登录、JWT Token 签发和验证。

---

## 输入

| 来源 | 数据 | 格式 | 必填 |
|---|---|---|---|
| 客户端 | 注册信息 | `{email: str, password: str, name: str}` | 是 |
| 客户端 | 登录信息 | `{email: str, password: str}` | 是 |
| 请求头 | JWT Token | `Authorization: Bearer <token>` | 是（除注册/登录外） |

## 输出

| 目标 | 数据 | 格式 |
|---|---|---|
| 客户端 | 登录成功 | `{access_token: str, token_type: "bearer"}` |
| 其他模块 | 当前用户 | `User` 对象（通过依赖注入） |

## 依赖

| 依赖模块/服务 | 依赖类型 | 交互方式 | 失败时处理 |
|---|---|---|---|
| User (数据模型) | 强 | DB 查询 | 返回 401 |

## 状态变化

| 目标 | 操作 | 触发条件 |
|---|---|---|
| users 表 | Create | 注册新用户 |

---

## 数据模型

```
User
├── id: UUID — [persistence] 主键
├── email: str (unique) — [input] 用户邮箱，用于登录
├── hashed_password: str — [persistence] bcrypt 哈希后的密码
├── display_name: str — [input] 显示名称
├── is_active: bool — [control] 账户是否激活
├── credit_balance_cents: int — [billing] 信用余额（分）
├── created_at: datetime — [audit] 创建时间 UTC
└── updated_at: datetime — [audit] 最后更新时间 UTC
```

---

## 耦合分析

### 与其他模块的交互

```
[Auth] --{数据耦合: users 表 (读写)}--> [User 模型]
[Project] --{数据耦合: users.id (只读)}--> [Auth 提供的 current_user]
[Task] --{数据耦合: users.id (只读)}--> [Auth 提供的 current_user]
[Billing] --{数据耦合: users.credit_balance_cents (读写)}--> [User 模型]
```

### 耦合风险

| 耦合点 | 风险级别 | 风险描述 | 处理方案 |
|---|---|---|---|
| Auth + Billing 都写 users 表 | 🔴 高 | credit_balance_cents 由 Billing 写，Auth 不应碰 | Auth 只写认证相关字段，Billing 独占 credit_balance_cents |

---

## 字段风险

| 字段 | 风险类型 | 级别 | 处理方案 |
|---|---|---|---|
| credit_balance_cents | 跨模块写入 | 🔴 高 | 只有 Billing 模块可写，Auth 注册时设默认值后不再碰 |
| is_active | 双重身份风险 | 🟡 中 | 明确：仅 Auth 控制，Billing 欠费不改此字段（用 billing_status 控制） |

### FIELD_GATE_CHECK 结果

```json
[
  {
    "field": "credit_balance_cents",
    "location": "model",
    "category": "billing",
    "single_responsibility": true,
    "name_valid": true,
    "coupling_risk": "Auth 注册时写初始值，之后只有 Billing 模块读写",
    "violations": [],
    "verdict": "PASS"
  },
  {
    "field": "is_active",
    "location": "model",
    "category": "control",
    "single_responsibility": true,
    "name_valid": true,
    "coupling_risk": "需确保 Billing 不复用此字段表示欠费状态",
    "violations": [],
    "verdict": "PASS"
  }
]
```

---

## 接口设计

| Method | Path | 描述 | 请求体 | 响应 |
|---|---|---|---|---|
| POST | /api/auth/register | 注册 | `{email, password, name}` | `{id, email, name}` |
| POST | /api/auth/login | 登录 | `{email, password}` | `{access_token, token_type}` |
| GET | /api/auth/me | 当前用户 | — | `{id, email, name, credit_balance_cents}` |

---

## 约束 & 边界

| # | 场景 | 处理方式 | 来源 |
|---|---|---|---|
| 1 | 重复邮箱注册 | 返回 409 Conflict | 防御 |
| 2 | 密码为空或过短 | 返回 422，最少 8 位 | 防御 |
| 3 | JWT 过期 | 返回 401，客户端重新登录 | 防御 |
| 4 | 暴力破解登录 | 同一 IP 5分钟内失败 10 次 → 返回 429 | QA |
| 5 | 并发注册相同邮箱 | DB unique 约束兜底，捕获 IntegrityError → 409 | 架构师 |
