# Vibe Engineer Kit

**Executive-grade, token-efficient AI engineering skills for Google Antigravity IDE** (and any `AGENTS.md` / `.agents/skills/` compatible coding agent).

Built for **vibe coders and full-stack builders** who prompt casually (in English, Bangla, Banglish, or mixed language) yet demand **production-level architecture, zero-doubt public-VPS security, anti-AI-slop UI design, and verified LaTeX/PDF deliverables**—while cutting token consumption by **50%–75%**.

---

## Why Use This Kit?

- **50%–75% Lower Token Burn:** Replaces giant monolithic prompts with a ~300-token router (`AGENTS.md`), Map-First context (`CODEBASE_MAP.md`), tiered effort control, and terse, zero-filler replies.
- **Zero-Loss Vibe Decoding:** Write naturally in informal English, Bangla, or Banglish—the agent silently translates your prompt into strict engineering requirements, edge cases, and tests.
- **5 Modular Specialist Skills:** Only loads the exact expertise needed for the task at hand (so LaTeX rules never waste tokens during a React bug fix, and vice versa).
- **Zero-Doubt Production Safety:** Enforces parameterized SQL, RBAC/IDOR checks, secret protection, 3-strike anti-loop, real build/test proof ("should work" is forbidden), and explicit confirmation before destructive production actions.
- **Anti-AI-Slop UI Craft:** Bans cliché neon gradients, repetitive icon-card grids, and badge soup; enforces real design systems, all 5 UX states, and mobile + desktop verification.

---

## What's Inside

| File / Skill | Role | When It Activates |
| :--- | :--- | :--- |
| [`AGENTS.md`](./AGENTS.md) | Always-On Core Law & Auto-Router | Every turn (~300 tokens) |
| [`vps-quick-fix`](./.agents/skills/vps-quick-fix/SKILL.md) | **Tier 1:** Surgical fixes & repo Q&A | 1–2 file bug fixes, copy/style tweaks |
| [`vps-full-stack-architect`](./.agents/skills/vps-full-stack-architect/SKILL.md) | **Tier 2 & 3:** Full-stack features, DB migrations, `PLAN.md`/`PROGRESS.md`, Docker/VPS deploy | New features, APIs, large repos, deployments |
| [`vps-security-hardening`](./.agents/skills/vps-security-hardening/SKILL.md) | **Security:** Public-VPS & OWASP baseline | Auth, RBAC, payments, uploads, APIs, Docker, audits |
| [`ui-craft-anti-slop`](./.agents/skills/ui-craft-anti-slop/SKILL.md) | **Frontend:** Executive UI/UX design craft | New pages, dashboards, components, visual polish |
| [`docs-latex-pdf-studio`](./.agents/skills/docs-latex-pdf-studio/SKILL.md) | **Docs:** English/Bangla LaTeX, PDF, charts, Office | Academic docs, PDFs, `.docx`/`.xlsx`/`.pptx` |
| [`templates/`](./templates/) | Starter templates & helper prompts | `CODEBASE_MAP.template.md`, `PROGRESS.template.md`, `PROMPTS.md` |
| [`cursor-rules/`](./cursor-rules/) | Optional Cursor global rule | [`caveman.mdc`](./cursor-rules/caveman.mdc) — terse communication mode |
| [`scripts/`](./scripts/) | Safe 1-command installers (with auto-backup) | `install.sh` (macOS/Linux), `install.ps1` (Windows), `uninstall.sh` |

Read [`OVERVIEW.md`](./OVERVIEW.md) for the full architecture diagram and token-savings breakdown.

---

## Repository Structure

```text
vibe-engineer-kit/
├── AGENTS.md                                      # ~300-token core law & skill auto-router
├── OVERVIEW.md                                    # Architecture & token-efficiency deep dive
├── CHANGELOG.md                                   # Release history
├── LICENSE                                        # MIT License
├── .agents/
│   └── skills/
│       ├── vps-quick-fix/SKILL.md                 # Tier 1: ultra-lean surgical fixes
│       ├── vps-full-stack-architect/SKILL.md      # Tier 2 & 3: features, migrations, VPS deploy
│       ├── vps-security-hardening/SKILL.md        # Public-VPS & OWASP security baseline
│       ├── ui-craft-anti-slop/SKILL.md            # Executive frontend craft & anti-slop rules
│       └── docs-latex-pdf-studio/SKILL.md         # English/Bangla LaTeX, PDF, charts, Office
├── cursor-rules/
│   └── caveman.mdc                                # Optional Cursor global terse-communication rule
├── templates/
│   ├── CODEBASE_MAP.template.md                   # Compact <120-line workspace index template
│   ├── PROGRESS.template.md                       # Cross-chat milestone memory template
│   └── PROMPTS.md                                 # Copy-paste setup, audit & handoff prompts
└── scripts/
    ├── install.sh                                 # Safe macOS/Linux installer (auto-backup)
    ├── install.ps1                                # Safe Windows PowerShell installer (auto-backup)
    └── uninstall.sh                               # Clean uninstaller
```

---

## Quick Installation

### Option 1: Download ZIP (Easiest)
1. Download and unzip `vibe-engineer-kit.zip`.
2. Open Terminal (macOS/Linux) or PowerShell (Windows) inside the unzipped `vibe-engineer-kit` folder.
3. Run the safe installer pointing to your project/workspace directory:

**macOS / Linux:**
```bash
chmod +x scripts/install.sh
./scripts/install.sh /path/to/your/workspace
```

**Windows (PowerShell):**
```powershell
.\scripts\install.ps1 -TargetDir "C:\path\to\your\workspace"
```

> **Safe by default:** If your workspace already has an `AGENTS.md` or matching skill folders, the installer automatically moves them to `.agents/.backup-vibe-kit-<timestamp>/` before installing—nothing is ever permanently deleted.

### Option 2: Git Clone
```bash
git clone git@github.com:riyadhuddinnayeem/vibe-engineer-kit.git
cd vibe-engineer-kit
chmod +x scripts/install.sh
./scripts/install.sh /path/to/your/workspace
```

### Option 3: Manual Drag & Drop (No Terminal Needed)
Copy just these two items from the unzipped folder directly into the root of your Antigravity workspace:
- `AGENTS.md`
- `.agents/` *(contains all 5 skills inside `.agents/skills/`)*

### Optional: Cursor Global Rule
```bash
mkdir -p ~/.cursor/rules
cp cursor-rules/caveman.mdc ~/.cursor/rules/
```

---

## Post-Install Setup (Takes 2 Minutes)

1. **Open a brand-new chat (`+`)** inside Antigravity IDE so the new `AGENTS.md` and 5 skills register cleanly.
2. **Generate your `CODEBASE_MAP.md` once:** Paste the generator prompt from [`templates/PROMPTS.md`](./templates/PROMPTS.md). This unlocks Map-First context lookup and cuts repo-scanning tokens dramatically.
3. **Disable unused IDE plugins & MCP servers:** Run the read-only audit prompt in [`templates/PROMPTS.md`](./templates/PROMPTS.md) and turn off unused plugins/MCPs in Antigravity Settings—unused MCP tool definitions are often the single biggest hidden token drain.

---

## Daily Workflow Habits for Lowest Token Burn

- **One task, one fresh chat (`+`):** Once a feature or fix is deployed, start a fresh chat instead of reusing a giant thread.
- **Let `PROGRESS.md` carry multi-day memory:** On large Tier 3 refactors, the agent tracks milestones in `PROGRESS.md`. Open a fresh chat the next day and simply say *"Continue from `PROGRESS.md`"*.
- **Never paste raw secrets in chat:** Keep API keys and passwords in `.env` (gitignored) and reference them by variable name only.
- **Ask for plain explanations anytime:** Replies stay terse by default to save output tokens—just add `"explain"` (or `"বুঝায় বলো"`) whenever you want a detailed breakdown.

---

## Customization

- **Project-specific deploy hooks:** Edit Step 4 of `.agents/skills/vps-full-stack-architect/SKILL.md` to add your specific Git branch, Dokploy/Coolify flow, or changelog file.
- **Design system rules:** Add your brand palette or font tokens to `.agents/skills/ui-craft-anti-slop/SKILL.md`.
- **Keep `CODEBASE_MAP.md` private if needed:** If your map includes internal hostnames or private infrastructure details, add `CODEBASE_MAP.md` to `.gitignore`.

---

## License

MIT License — free to use, modify, and share. See [`LICENSE`](./LICENSE).
