# Phased PRD: TaskFlow

> 基于 Project Brief 拆分为可交付阶段。每个 Phase 可独立交付价值。

---

## 技术栈

| 维度 | 选择 | 理由 |
|---|---|---|
| 语言 | Python 3.11+ | 团队熟悉，FastAPI 生态成熟 |
| 后端框架 | FastAPI | 自带 OpenAPI 文档、async 支持、类型安全 |
| 数据库 | PostgreSQL | 关系型数据天然适合任务管理，支持事务 |
| ORM | SQLAlchemy 2.0 | 成熟、类型安全、支持 async |
| Migration | Alembic | SQLAlchemy 标配 |
| 认证 | JWT (python-jose) | 无状态、API-first 友好 |
| 部署 | Docker + docker-compose | 单人运维，简单可靠 |

---

## Phase 1: MVP — 用户可以通过 API 管理任务并被计费

**完成标志**：用户注册 → 创建项目 → 创建任务 → 修改状态 → API 调用被计费

### 模块清单

| 模块 | 层 | 新增/修改 | 优先级 | 强依赖 | 弱依赖 |
|---|---|---|---|---|---|
| User | data | 新增 | P0 | — | — |
| Auth | service + api | 新增 | P0 | User | — |
| Project | data + service + api | 新增 | P0 | User | — |
| Task | data + service + api | 新增 | P0 | User, Project | — |
| Billing | data + service | 新增 | P0 | User | — |
| BillingMiddleware | infra | 新增 | P0 | Billing | — |

### 模块依赖关系

```
[Auth] --{数据耦合: users 表}--> [User]
[Project] --{数据耦合: users 表(owner)}--> [User]
[Task] --{数据耦合: projects 表}--> [Project]
[Task] --{数据耦合: users 表(assignee)}--> [User]
[BillingMiddleware] --{接口耦合: check_and_deduct()}--> [Billing]
[Billing] --{数据耦合: users 表(credit_balance)}--> [User]
```

### 不做什么（Phase 1 明确排除）

- 团队邀请/权限分级（所有项目成员权限相同）
- 任务评论
- API Key 认证（仅 JWT）
- 信用卡支付（手动充值）
- 用量统计仪表盘

---

## Phase 2: Enhancement — 团队协作 + 实时通知

**完成标志**：团队可以邀请成员、分配角色，任务变更有实时通知

### 模块清单

| 模块 | 层 | 新增/修改 | 优先级 | 强依赖 | 弱依赖 |
|---|---|---|---|---|---|
| TeamRole | data + service | 新增 | P0 | User, Project | — |
| Notification | service + infra | 新增 | P1 | User, Task | — |
| WebSocket | api | 新增 | P1 | Auth, Notification | — |
| TaskComment | data + api | 新增 | P1 | User, Task | — |

---

## Phase 3+: Future

| 功能 | 描述 | 预计阶段 |
|---|---|---|
| API Key 认证 | 除 JWT 外支持 API Key | Phase 3 |
| Stripe 集成 | 自动充值 / 订阅 | Phase 3 |
| 用量统计 | 仪表盘 + 导出 | Phase 3 |
| Webhook | 事件推送到外部 | Phase 4 |
| 文件附件 | 任务附件上传 | Phase 4 |

---

## 全局约束

- 所有 API 必须 JWT 认证（无匿名访问）
- 所有写操作必须经过 BillingMiddleware 扣费
- 数据库操作必须在事务中
- 所有金额以 **整数 cents** 存储，避免浮点精度问题
- 时间统一 UTC，字段用 `_at` 后缀
