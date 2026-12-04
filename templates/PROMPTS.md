# Companion Prompts for Maximum Token Efficiency

Copy-paste these prompts inside your Antigravity IDE chat to get the most out of **Vibe Engineer Kit**.

---

## 1. Generate Your Project's `CODEBASE_MAP.md` (Run Once per Workspace)

```markdown
Create a concise `CODEBASE_MAP.md` in the workspace root (strictly under 120 lines) covering my active apps/projects in this workspace.

Include only:
1. Top-level directory layout & where each app's source code + Docker/deploy configs live.
2. Per active app: tech stack, backend entrypoints/routers/models/services paths, frontend pages/components/API-client paths, and database/storage/auth touchpoints.
3. Build, test, and deployment commands.

Rules: No verbose prose, no helper function dumps, no secrets, IPs, or `.env` values. Use compact bullet lists and exact relative paths so future sessions can jump straight to target files without repo-wide searches.
```

---

## 2. Audit Token Bloat in Your IDE Setup (Read-Only)

```markdown
Perform a read-only audit of all currently loaded `<user_rules>`, `<skills>`, and `<mcp_servers>` in your system context. Do NOT modify any files.

List:
1. Exact count and names of injected `<user_rules>`, `<skills>`, and `<mcp_servers>`.
2. Any duplicate rules/skills or unused plugins/MCPs inflating per-turn input tokens.
3. Recommendations to trim unused context.
```

---

## 3. Cleanly Handoff a Long Chat to a Fresh Chat (`+`)

When a chat gets long and starts burning extra quota, run this before opening a new chat:

```markdown
Update `PROGRESS.md` with only: current status (`IN_PROGRESS`), completed checkboxes, exact next step with file paths, and key architectural decisions. Exclude all secrets, passwords, or `.env` values. Keep it under 40 lines.
```

Then open a brand-new chat (`+`) and say:
> `Check PROGRESS.md and continue from the next milestone.`
