# Module Tech Spec: Task

> 所属 Phase: Phase 1 (MVP)
> 所属层: data + service + api

## 职责

任务的 CRUD、状态流转、项目归属和分配管理。

---

## 输入

| 来源 | 数据 | 格式 | 必填 |
|---|---|---|---|
| 客户端 | 创建任务 | `{title, description?, project_id, assignee_id?}` | title + project_id 必填 |
| 客户端 | 更新任务 | `{title?, description?, task_status?, assignee_id?}` | 至少一项 |
| 路由参数 | 任务 ID | UUID | 是 |

## 输出

| 目标 | 数据 | 格式 |
|---|---|---|
| 客户端 | 任务详情 | `{id, title, description, task_status, project_id, assignee_id, created_at, updated_at}` |
| 客户端 | 任务列表 | `{items: Task[], total: int, page: int}` |

## 依赖

| 依赖模块/服务 | 依赖类型 | 交互方式 | 失败时处理 |
|---|---|---|---|
| User (数据模型) | 强 | DB FK (assignee) | assignee_id 无效 → 422 |
| Project (数据模型) | 强 | DB FK (project) | project_id 无效 → 422 |
| Auth | 强 | 依赖注入 current_user | 未认证 → 401 |
| BillingMiddleware | 强 | 中间件自动拦截 | 余额不足 → 402 |

## 状态变化

| 目标 | 操作 | 触发条件 |
|---|---|---|
| tasks 表 | Create | 创建任务 |
| tasks 表 | Update | 更新任务 / 状态变更 |
| tasks 表 | Delete (soft) | 删除任务 |

---

## 数据模型

```
Task
├── id: UUID — [persistence] 主键
├── title: str (max 200) — [input] 任务标题
├── description: str? — [input] 任务描述（可选）
├── task_status: str — [control] 任务状态枚举
├── project_id: UUID (FK→projects) — [persistence] 所属项目
├── creator_id: UUID (FK→users) — [persistence] 创建者
├── assignee_id: UUID? (FK→users) — [input] 受理人（可选）
├── is_deleted: bool — [control] 软删除标记
├── created_at: datetime — [audit] 创建时间 UTC
└── updated_at: datetime — [audit] 最后更新时间 UTC
```

### 状态枚举

```
task_status: "todo" → "in_progress" → "done" | "cancelled"
```

合法流转：
- `todo` → `in_progress`, `cancelled`
- `in_progress` → `done`, `cancelled`, `todo`（退回）
- `done` → `todo`（重开）
- `cancelled` → `todo`（重开）

---

## 耦合分析

### 与其他模块的交互

```
[Task] --{数据耦合: projects 表 (只读 FK)}--> [Project]
[Task] --{数据耦合: users 表 (只读 FK, creator + assignee)}--> [User]
[BillingMiddleware] --{接口耦合: 拦截 POST/PUT/DELETE}--> [Task API]
```

### 耦合风险

| 耦合点 | 风险级别 | 风险描述 | 处理方案 |
|---|---|---|---|
| project_id FK | 🟡 中 | 项目删除后任务孤立 | 项目软删除，任务保留但不允许新建 |
| assignee_id FK | 🟡 中 | 用户停用后任务分配失效 | 不自动清除 assignee，查询时标注用户状态 |
| task_status 状态流转 | 🟡 中 | 非法状态跳转 | 在 service 层校验合法流转，拒绝非法跳转 |

---

## 字段风险

| 字段 | 风险类型 | 级别 | 处理方案 |
|---|---|---|---|
| task_status | 状态万能字段风险 | 🟡 中 | 命名已区分（不用 status），限定为枚举，有合法流转矩阵 |
| is_deleted | 双重控制风险 | 🟡 中 | 仅表示"用户删除"，不复用为其他含义（如归档） |

### FIELD_GATE_CHECK 结果

```json
[
  {
    "field": "task_status",
    "location": "model",
    "category": "control",
    "single_responsibility": true,
    "name_valid": true,
    "coupling_risk": "none",
    "violations": [],
    "verdict": "PASS"
  },
  {
    "field": "is_deleted",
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

| Method | Path | 描述 | 请求体 | 响应 |
|---|---|---|---|---|
| POST | /api/tasks | 创建任务 | `{title, description?, project_id, assignee_id?}` | Task |
| GET | /api/tasks | 列表（分页+筛选） | query: `project_id, status, page, size` | `{items, total, page}` |
| GET | /api/tasks/:id | 详情 | — | Task |
| PUT | /api/tasks/:id | 更新 | `{title?, description?, task_status?, assignee_id?}` | Task |
| DELETE | /api/tasks/:id | 软删除 | — | `{ok: true}` |

---

## 约束 & 边界

| # | 场景 | 处理方式 | 来源 |
|---|---|---|---|
| 1 | title 为空或超 200 字 | 返回 422 | 防御 |
| 2 | project_id 不存在或不属于当前用户 | 返回 404 | 防御 |
| 3 | assignee_id 不是该项目成员 | 返回 422，"assignee must be a project member" | 防御 |
| 4 | 非法状态流转（如 todo → done） | 返回 422，附带合法流转选项 | QA |
| 5 | 删除已删除的任务 | 幂等处理，返回 200 | QA |
| 6 | 大量分页请求 | 限制 page_size ≤ 100 | 架构师 |
