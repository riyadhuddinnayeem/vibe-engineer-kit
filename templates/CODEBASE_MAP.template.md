# CODEBASE_MAP.md — Project Architecture Index
<!-- Keep strictly under 120 lines. No secrets, no .env values, no verbose prose. -->

## 1. Top-Level Layout
- `backend/` — API server (FastAPI / Node / Go) | Entry: `backend/app/main.py`
- `frontend/` — Web client (React / Next.js / Vite) | Entry: `frontend/src/App.tsx`
- `infra/` or `docker-compose.yml` — Container orchestration & reverse proxy config
- `docs/` — Architecture notes, `PLAN.md`, `PROGRESS.md`

## 2. Backend Map (`backend/app/`)
- **Stack:** e.g. FastAPI + SQLAlchemy 2 + Alembic + PostgreSQL + Redis
- **Routers (`api/`):** `auth.py`, `users.py`, `billing.py`, `admin.py`
- **Services (`services/`):** `auth_service.py`, `email_service.py`, `storage.py`
- **Models & Schemas:** `models/*.py`, `schemas/*.py`
- **DB / Auth / Config:** `core/database.py`, `core/security.py`, `core/config.py`

## 3. Frontend Map (`frontend/src/`)
- **Stack:** e.g. React 19 + Vite + TypeScript + Tailwind CSS + Zustand
- **Entry / API / Store:** `App.tsx`, `api/client.ts`, `store/*.ts`, `types/*.ts`
- **Pages (`pages/`):** `HomePage.tsx`, `AuthPage.tsx`, `DashboardPage.tsx`, `AdminPage.tsx`
- **Components (`components/`):** `layout/`, `ui/`, `forms/`, `admin/`

## 4. Deploy & Verification Commands
- **Frontend check:** `cd frontend && npm run typecheck && npm run build`
- **Backend tests:** `cd backend && pytest`
- **Deploy flow:** e.g. `git push origin main` (auto-deploy via Dokploy/Coolify/CI) -> verify `/api/health`
