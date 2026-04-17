# Scaffold Preview: TaskFlow Phase 1

> Phase 4 产出 — 项目目录结构预览。

---

## 目录结构

```
taskflow/
├── docker-compose.yml
├── Dockerfile
├── requirements.txt
├── alembic.ini
├── .github/
│   ├── copilot-instructions.md       # 项目级 Agent 规则
│   └── skills/
│       └── project-bootstrap/        # Bootstrap skill (已完成使命)
├── alembic/
│   ├── env.py
│   └── versions/
│       └── 001_initial_schema.py     # users + projects + tasks + billing_transactions
├── app/
│   ├── __init__.py
│   ├── main.py                       # FastAPI app 入口
│   ├── config.py                     # 环境变量配置
│   ├── database.py                   # SQLAlchemy engine + session
│   ├── models/
│   │   ├── __init__.py
│   │   ├── user.py                   # User 模型
│   │   ├── project.py                # Project 模型
│   │   ├── task.py                   # Task 模型
│   │   └── billing.py                # BillingTransaction 模型
│   ├── schemas/
│   │   ├── __init__.py
│   │   ├── auth.py                   # RegisterRequest, LoginRequest, TokenResponse
│   │   ├── project.py                # ProjectCreate, ProjectResponse
│   │   ├── task.py                   # TaskCreate, TaskUpdate, TaskResponse
│   │   └── billing.py                # BalanceResponse, TransactionResponse
│   ├── services/
│   │   ├── __init__.py
│   │   ├── auth_service.py           # 注册、登录、JWT
│   │   ├── project_service.py        # 项目 CRUD
│   │   ├── task_service.py           # 任务 CRUD + 状态流转
│   │   └── billing_service.py        # 扣费、充值、余额查询
│   ├── routers/
│   │   ├── __init__.py
│   │   ├── auth.py                   # /api/auth/*
│   │   ├── projects.py               # /api/projects/*
│   │   ├── tasks.py                  # /api/tasks/*
│   │   └── billing.py                # /api/billing/*
│   ├── middleware/
│   │   └── billing_middleware.py      # 写操作计费拦截
│   └── deps.py                       # 依赖注入 (get_db, get_current_user)
└── tests/
    ├── __init__.py
    ├── conftest.py                   # 测试 fixtures
    ├── test_auth.py
    ├── test_tasks.py
    ├── test_projects.py
    └── test_billing.py
```

## 关键配置文件

### requirements.txt

```
fastapi>=0.110
uvicorn[standard]>=0.29
sqlalchemy>=2.0
alembic>=1.13
asyncpg>=0.29
python-jose[cryptography]>=3.3
passlib[bcrypt]>=1.7
pydantic>=2.0
pydantic-settings>=2.0
httpx>=0.27       # 测试用
pytest>=8.0
pytest-asyncio>=0.23
```

### docker-compose.yml (核心部分)

```yaml
services:
  db:
    image: postgres:16-alpine
    environment:
      POSTGRES_DB: taskflow
      POSTGRES_USER: taskflow
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - pgdata:/var/lib/postgresql/data
    ports:
      - "5432:5432"

  api:
    build: .
    depends_on:
      - db
    environment:
      DATABASE_URL: postgresql+asyncpg://taskflow:${DB_PASSWORD}@db:5432/taskflow
      JWT_SECRET: ${JWT_SECRET}
    ports:
      - "8000:8000"

volumes:
  pgdata:
```

## Scaffold 后验证

- [ ] `docker-compose up` 可启动
- [ ] `alembic upgrade head` 创建表
- [ ] `pytest` 框架可运行（空测试通过）
- [ ] `GET /docs` 返回 OpenAPI 页面
