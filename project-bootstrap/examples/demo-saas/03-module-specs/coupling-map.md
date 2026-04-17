# Coupling Map: TaskFlow Phase 1

> 所有 Phase 1 模块的交互关系总览。

---

## 模块交互图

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

## 数据所有权

| 表 | 所有者（写权限） | 读取者 |
|---|---|---|
| users (认证字段) | Auth | 所有模块 |
| users.credit_balance_cents | Billing (独占) | Auth (只读, /me 接口), BillingMiddleware |
| projects | ProjectService | TaskService (只读 FK) |
| tasks | TaskService | — |
| billing_transactions | BillingService (独占) | 客户端 (只读, 交易记录 API) |

## 耦合清单

| 源模块 | → | 目标模块 | 耦合类型 | 共享内容 | 风险 |
|---|---|---|---|---|---|
| Auth | → | User 模型 | 数据耦合 | users 表 (读写认证字段) | 🟢 低 |
| Billing | → | User 模型 | 数据耦合 | users.credit_balance_cents | 🔴 需要 FOR UPDATE |
| BillingMiddleware | → | Billing | 接口耦合 | check_and_deduct() | 🟢 低 |
| Task | → | Project | 数据耦合 | projects 表 (只读 FK) | 🟢 低 |
| Task | → | User 模型 | 数据耦合 | users 表 (只读 FK) | 🟢 低 |
| Project | → | User 模型 | 数据耦合 | users 表 (只读 FK) | 🟢 低 |

## 关键决定

1. **credit_balance_cents 写权限归 Billing** — Auth 注册时通过 `BillingService.init_credits()` 间接写，之后不再碰
2. **扣费在中间件层** — 业务 service 不感知计费，BillingMiddleware 在请求进入 router 前拦截
3. **软删除** — projects 和 tasks 都用 `is_deleted` 软删除，不物理删除
4. **状态流转在 service 层校验** — router 层不做，统一在 TaskService 中校验合法流转
