# Scaffold Preview: TaskFlow Phase 1

> Phase 4 output — Project directory structure preview.

---

## Directory Structure

```
taskflow/
├── docker-compose.yml
├── Dockerfile
├── requirements.txt
├── alembic.ini
├── .github/
│   ├── copilot-instructions.md       # Project-level agent rules
│   └── skills/
│       └── project-bootstrap/        # Bootstrap skill (mission complete)
├── alembic/
│   ├── env.py
│   └── versions/
│       └── 001_initial_schema.py     # users + projects + tasks + billing_transactions
├── app/
│   ├── __init__.py
│   ├── main.py                       # FastAPI app entry point
│   ├── config.py                     # Environment variable configuration
│   ├── database.py                   # SQLAlchemy engine + session
│   ├── models/
│   │   ├── __init__.py
│   │   ├── user.py                   # User model
│   │   ├── project.py                # Project model
│   │   ├── task.py                   # Task model
│   │   └── billing.py                # BillingTransaction model
│   ├── schemas/
│   │   ├── __init__.py
│   │   ├── auth.py                   # RegisterRequest, LoginRequest, TokenResponse
│   │   ├── project.py                # ProjectCreate, ProjectResponse
│   │   ├── task.py                   # TaskCreate, TaskUpdate, TaskResponse
│   │   └── billing.py                # BalanceResponse, TransactionResponse
│   ├── services/
│   │   ├── __init__.py
│   │   ├── auth_service.py           # Registration, login, JWT
│   │   ├── project_service.py        # Project CRUD
│   │   ├── task_service.py           # Task CRUD + status transitions
│   │   └── billing_service.py        # Billing, top-up, balance query
│   ├── routers/
│   │   ├── __init__.py
│   │   ├── auth.py                   # /api/auth/*
│   │   ├── projects.py               # /api/projects/*
│   │   ├── tasks.py                  # /api/tasks/*
│   │   └── billing.py                # /api/billing/*
│   ├── middleware/
│   │   └── billing_middleware.py      # Write operation billing intercept
│   └── deps.py                       # Dependency injection (get_db, get_current_user)
└── tests/
    ├── __init__.py
    ├── conftest.py                   # Test fixtures
    ├── test_auth.py
    ├── test_tasks.py
    ├── test_projects.py
    └── test_billing.py
```

## Key Configuration Files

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
httpx>=0.27       # For testing
pytest>=8.0
pytest-asyncio>=0.23
```

### docker-compose.yml (core section)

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

## Post-Scaffold Validation

- [ ] `docker-compose up` starts successfully
- [ ] `alembic upgrade head` creates tables
- [ ] `pytest` framework runs (empty tests pass)
- [ ] `GET /docs` returns OpenAPI page
