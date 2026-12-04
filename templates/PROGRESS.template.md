# PROGRESS.md — Active Tier 3 Task Tracker

- **Status:** `IN_PROGRESS` *(change to `COMPLETED` once shipped and verified)*
- **Goal:** One-sentence summary of the large feature, migration, or refactor.
- **Branch / Checkpoint Commit:** `main` / `<git-hash>`

## Milestones
- [x] **M1:** Schema & backward-compatible migration (`alembic`) + unit tests passing
- [ ] **M2:** Service layer & API endpoints + RBAC/validation tests
- [ ] **M3:** Frontend UI (all 5 states + mobile/desktop check)
- [ ] **M4:** Production deploy + live HTTP smoke test + mark `COMPLETED`

## Key Decisions & Assumptions
- Keep notes ultra-short (1 line per decision) so a fresh chat can resume instantly.

## Blockers / Next Action
- **Next:** Start M2 in `backend/app/api/...`
