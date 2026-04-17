# Brief to Phased PRD Guide

> Agent must read this file before starting Phase 2.

---

## 1. Phase Division Principles

| Phase | Goal | Judgment Criteria |
|---|---|---|
| Phase 1 (MVP) | Minimum viable product | Without it, the product is meaningless |
| Phase 2 (Enhancement) | Core experience improvement | With it, users are more satisfied |
| Phase 3+ (Growth) | Growth / expansion features | With it, more users / more frequent use |

### MVP Scope Determination

Ask three questions:

1. **Can the user complete the core task?** → Yes = MVP is sufficient
2. **Any "without-it-breaks" dependencies?** → Yes = pull into MVP
3. **Can this feature be postponed?** → Yes = push to Phase 2

### Common Mistakes

- ❌ Phase 1 has too much (should cut down to user completing one thing)
- ❌ Mixing "nice to have" with "must have"
- ❌ Not explicitly writing "what's NOT included"
- ❌ No "done criteria" defined for each phase

---

## 2. Module Identification

Methods for extracting modules from the Brief:

### By Layer (Universal)

| Layer | Module Type | Examples |
|---|---|---|
| Data layer | models / schema / migration | User model, Order model |
| Business layer | services / engine / jobs | PaymentService, VideoEngine |
| Interface layer | api / routers / websocket | /api/users, /api/orders |
| Presentation layer | pages / components | Dashboard, VideoPlayer |
| Infrastructure | auth / storage / queue | JWT auth, S3 upload, Redis queue |

### By Domain (DDD style)

For larger projects, divide by business domain first, then by layer within each domain:

```
Domain: User Management
├── Data layer: User, UserProfile
├── Business layer: UserService, AuthService
├── Interface layer: /api/auth/*, /api/users/*
└── Presentation layer: LoginPage, ProfilePage
```

### Module Granularity

- A module should have **a single clear responsibility**
- If describing a module requires connecting two different things with "and" → split into two modules
- If two modules almost always operate together → consider merging

---

## 3. Dependency Annotation

Every module must annotate:

- **Hard dependency**: Without it, this module cannot function (→ must be same phase or earlier)
- **Soft dependency**: Without it, this module can degrade gracefully (→ can be later phase)

Output format:

```
ModuleA → hard dependency → ModuleB (because A needs B's user data)
ModuleA → soft dependency → ModuleC (without C, A uses defaults)
```

### Dependency Ordering Rules

1. Most depended-on → implement first
2. No dependencies → can develop in parallel
3. Circular dependency → 🔴 must redesign, break the cycle

---

## 4. Tech Stack Decision

Tech stack must be determined in Phase 2. Once decided, write to PRD, no revisiting.

### Decision Dimensions

| Dimension | Considerations |
|---|---|
| Language | Team familiarity, ecosystem, performance needs |
| Backend framework | API complexity, ORM needs, community activity |
| Frontend framework | SPA vs SSR, SEO needs, state management complexity |
| Database | Data relationship complexity, read/write ratio, scaling needs |
| Deployment | Cost, ops capability, scaling needs |

### Decision Record Format

```
Decision: [choice]
Reason: [why]
Alternatives: [what was considered, why not chosen]
```

---

## 5. PRD Quality Check

Self-check after writing PRD:

- [ ] Each phase has clear "done criteria"
- [ ] Phase 1 can run independently (doesn't depend on Phase 2 features)
- [ ] Each module is marked "new" or "modified"
- [ ] Each module has priority (P0 = must do, P1 = should do, P2 = can do)
- [ ] Inter-module dependencies are complete and cycle-free
- [ ] "What's NOT included" list is clear
- [ ] Tech stack is decided with recorded rationale
