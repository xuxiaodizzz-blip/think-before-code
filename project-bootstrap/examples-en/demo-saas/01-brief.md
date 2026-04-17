# Project Brief: TaskFlow

## One-Sentence Description

TaskFlow is a task management API with billing capabilities, supporting team collaboration and usage-based pricing.

## Target Users

- **Primary users**: Small development teams (3-10 people) who need a lightweight task management tool that exposes an API
- **Secondary users**: Independent developers integrating via API into their own workflows

## Core Problem

Existing tools (Jira, Trello) are too heavy, have limited APIs, and per-seat pricing doesn't fit API integration scenarios. Users need a lightweight, API-first, usage-based task management service.

## Core Features (MVP Scope)

1. **User Authentication**: Registration / Login / JWT Token management
2. **Task CRUD**: Create, read, update, delete tasks with assignment and status transitions
3. **Project Management**: Organize tasks by project, manage project members
4. **Usage Billing**: API call counting, credit balance system

## Out of Scope (Explicit Boundaries)

- No frontend UI (pure API service)
- No real-time notifications (WebSocket deferred to Phase 2)
- No file attachment uploads
- No third-party OAuth (email registration only)

## Success Criteria

- Users can complete the full task lifecycle through the API
- Billing system correctly deducts credits and rejects requests when credits are exhausted
- API response time < 200ms (p95)

## Technical Preferences

- Language / Framework: Python + FastAPI
- Deployment: Docker + VPS
- Special requirements: No special compliance requirements

## Known Constraints

- Solo developer, need to control complexity
- Initial user base < 100, no need to over-engineer scalability

## Notes

This is a demo project to showcase the complete output of the Project Bootstrap skill workflow.
