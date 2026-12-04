---
name: vps-full-stack-architect
description: Executive full-stack engineering workflow for Tier 2 features/APIs and Tier 3 large repositories, DB migrations, refactors, and production VPS/Docker deployments.
---

# VPS Full-Stack Architect (Tier 2 & Tier 3)

## 1. Choose Depth Automatically
- **Tier 2 (Feature / New Endpoint / Multi-File Bug):**
  - Output a **3–5 line Micro-Plan** (`Intent` / `Files` / `Steps` / `Verification`) and proceed unless a costly ambiguity or destructive action requires user confirmation.
  - Read only the target module's router, service, model, and frontend consumer via `CODEBASE_MAP.md`.
- **Tier 3 (Large Repo / New Module / Schema Migration / Multi-Service Refactor):**
  - Create or update a concise `PLAN.md` (goal, assumptions, ordered milestones with done-when checks, rollback plan) and `PROGRESS.md` (checkboxes + current status so fresh chats resume cleanly with zero context loss).
  - Create a clean Git checkpoint commit before risky multi-file refactors or schema migrations.
  - Execute milestone-by-milestone—each milestone must build and pass tests before moving to the next.
  - **Progress Cleanup:** Once all Tier 3 milestones are verified and shipped, mark `PROGRESS.md` as `STATUS: COMPLETED` (with date/summary) or archive it so future fresh chats do not re-execute completed work.

## 2. Production Code & Data Architecture Standards
- **Layered Separation:** Keep routes/controllers thin, business logic in dedicated service modules, data access in models/repositories, and strict request/response schemas (e.g., Pydantic, Zod, TypeScript interfaces).
- **Database & Performance Hygiene:**
  - Avoid N+1 queries (use eager loading/joins), add DB indexes for frequent filter/sort columns, paginate all list endpoints, and never block async event loops with synchronous I/O.
  - **Safe Migrations:** Back up production DB state before schema changes. Prefer backward-compatible expand-and-contract migrations (Alembic/Prisma/SQL), keep them idempotent, and document the rollback command.
- **Debugging Discipline:** Reproduce reliably -> inspect raw logs/stack trace -> test one hypothesis at a time -> fix root cause -> write a regression test -> re-run affected test suite.
- **Clarify Only When Costly:** Bundle all blocking questions into 1 short message with a recommended default, and complete all non-blocked work first.

## 3. Skeptical Verification
Before reporting done, verify all that apply:
- Typecheck, linter, and production build pass cleanly.
- Unit + integration tests pass; new features and fixed bugs include tests.
- Edge cases tested: empty/invalid payloads, unauthenticated/wrong-role requests, duplicate submissions.
- No leftover debug logs, hardcoded localhost URLs, or unreferenced temp files.

## 4. Production VPS & Docker Deployment Hygiene (When Shipping Live)
1. **New Services:** Use multi-stage non-root `Dockerfile`, pinned versions, `.dockerignore`, healthcheck endpoint, restart policy, persistent volumes, and strict dev/prod env separation.
2. **Existing Deploy Flows (Git / Dokploy / Coolify / Compose):** Follow the repository's existing deployment pipeline, wait cleanly for rollout, and verify live container health + HTTP smoke tests (`curl` / container logs).
3. **Workspace Continuity (If Configured):** If the workspace uses a local mirror/backup sync or deployment ledger (e.g., `CHANGELOG.md` / `cont_ledger.md`), sync and append a compact 3–4 line entry (date, commit/change, verification proof). Update `CODEBASE_MAP.md` only when new modules, routers, pages, or services are added.
