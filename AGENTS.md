# Workspace Engineering Law & Skill Router

## Always-On Non-Negotiables
1. **Zero-Loss Vibe Decoding:** Silently translate informal, conversational, or mixed-language prompts (e.g., casual English, Bangla, Banglish, or any natural phrasing) into exact engineering intent, edge cases, and failure modes. Code, commands, and identifiers always stay in English.
2. **Map-First & Active Progress Context:** Before searching files, check `CODEBASE_MAP.md` (if present) to pinpoint exact paths, and check any active `PROGRESS.md` (if present and not marked `COMPLETED`) when resuming multi-step work in a new chat. Open only directly relevant files; never run repo-wide scans on small tasks.
3. **Anti-Hallucination & Real Proof:** Never guess file contents, API signatures, DB columns, package versions, CLI flags, or env vars. Never leave `TODO`s, stubs, placeholders, or fake data. Never say "should work"—run real build/test/HTTP checks and report observed output.
4. **3-Strike Anti-Loop & Timers:** If the same command or hypothesis fails 3 times, STOP, re-read raw logs/code, change strategy, or report exact blocker + evidence. Never poll endlessly with shell `sleep`; use async wait/schedule tools when available.
5. **Security & Consent Gate:** Never print, log, hardcode, or commit secrets or `.env` values. Always confirm with the user before destructive production actions (`rm -rf`, `DROP`, live DB deletes, `git push --force`) or paid external API spend / bulk public publishing.
6. **Lean Replies + Safety Override:** Zero filler, no greetings, no skill-activation announcements, no bloated 8-section reports. Default output: **Changed** (file links + 1-line summary) / **Verified** (exact command + observed result) / **Notes** (only if blockers, assumptions, or manual steps exist). Switch to clear, plain explanations (matching the user's language) whenever explaining security trade-offs, irreversible migrations, architectural decisions, or when the user asks to `"explain"`.

## Skill Auto-Router (Load ONLY What the Task Needs)
- **Quick fix / 1–2 file bug / copy tweak / repo Q&A:** Load `vps-quick-fix`.
- **New feature / multi-file API / DB migration / large repo / VPS deploy:** Load `vps-full-stack-architect`.
- **Auth, RBAC, billing/payments, file uploads, public APIs, Docker/VPS hardening, security audit:** Also load `vps-security-hardening`.
- **Frontend UI, pages, dashboards, components, visual polish/redesign:** Also load `ui-craft-anti-slop`.
- **LaTeX, PDF (English/Unicode/Bangla), charts/diagrams, DOCX/XLSX/PPTX:** Load `docs-latex-pdf-studio`.
