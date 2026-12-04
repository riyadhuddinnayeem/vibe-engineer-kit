# Architecture & Token-Efficiency Overview

## The Problem With Monolithic AI Prompts
Most AI coding setups burn **50%–75% of their token quota on invisible overhead** before writing a single line of code:

1. **Monolithic Mega-Skills:** Packing every rule (security, LaTeX, deployment, debugging, UI design) into one 20 KB `SKILL.md` forces the model to pay that token tax on every single turn — even for a 1-line button color fix.
2. **Blind Repo Scanning:** Without an architectural map, agents run 15–25 `find`/`grep` tool calls just to discover where routers, models, and pages live.
3. **One-Size-Fits-All Effort:** Treating a typo fix with the same heavy planning loop as a database migration wastes 5–10 extra tool turns.
4. **Chatty Output Bloat:** Output tokens typically weigh **3×–5× more** than input tokens in LLM quota calculations. Pleasantries, narration, and 8-section reports burn quota fast.
5. **Context Snowballing:** Working inside one endless chat thread re-sends tens of thousands of stale tokens (and sometimes leaked secrets) on every turn.

---

## How Vibe Engineer Kit Solves It (4-Pillar Design)

```mermaid
flowchart TD
    Prompt["Casual User Prompt (English / Bangla / Banglish)"] --> Router["AGENTS.md (~300 tokens Core Law + Auto-Router)"]
    Router --> Map["Read CODEBASE_MAP.md (< 120 lines) + active PROGRESS.md"]
    Map --> T1["Tier 1: vps-quick-fix (1-2 file bug / Q&A)"]
    Map --> T2["Tier 2 & 3: vps-full-stack-architect (Features / Migrations / Deploy)"]
    Map --> Docs["On-Demand: docs-latex-pdf-studio (LaTeX / PDF / Office)"]
    T2 -.-> Sec["+ vps-security-hardening (Auth / API / Payments / Docker)"]
    T2 -.-> UI["+ ui-craft-anti-slop (Pages / Dashboards / UI Polish)"]
    T1 --> Out["Lean Verified Output (Changed / Verified / Notes)"]
    T2 --> Out
    Docs --> Out
```

### 1. Core Law + Auto-Router (`AGENTS.md`, ~300 tokens)
Only the universal non-negotiables live in `AGENTS.md`:
- **Zero-Loss Vibe Decoding:** Write casually in English, Bangla, or Banglish -> the agent silently extracts senior-level engineering requirements, edge cases, and failure modes.
- **Map-First Reading:** Always check `CODEBASE_MAP.md` + any active `PROGRESS.md` before searching files.
- **Anti-Hallucination & Verification:** Real build/test/HTTP proof, 3-strike anti-loop, and zero-secrets policy.
- **Lean Replies + Safety Override:** Terse, zero-filler replies by default, switching automatically to clear, plain explanations for security trade-offs, irreversible migrations, architectural decisions, or when you ask to `"explain"`.

### 2. Progressive Skill Loading (5 Modular Specialists)
Instead of loading everything at once, the agent loads **only the skills relevant to your current prompt**:

| Task Type | Skills Loaded | Overhead |
| :--- | :--- | :---: |
| Typo / 1–2 file bug / quick Q&A | `vps-quick-fix` | Ultra-low |
| New API endpoint or React feature | `vps-full-stack-architect` (+ `ui-craft-anti-slop` if UI) | Medium |
| Auth, payments, uploads, security audit | `vps-full-stack-architect` + `vps-security-hardening` | Targeted |
| Large repo migration / multi-service refactor | `vps-full-stack-architect` (`PLAN.md` + `PROGRESS.md`) | Controlled |
| Bangla/English LaTeX, PDFs, Office docs | `docs-latex-pdf-studio` (0 tokens during normal coding!) | On-demand |

### 3. Map-First Context (`CODEBASE_MAP.md` < 120 lines)
A compact ~1,500-token index of your workspace lets the agent jump straight to exact routers, services, models, and UI components in **1 read** instead of 20 searches.

### 4. Stateless Fresh Chats + `PROGRESS.md` Continuity
For quick and medium tasks, finish and start a fresh chat (`+`). For multi-day Tier 3 builds, `vps-full-stack-architect` maintains `PROGRESS.md` with checkboxes and marks it `COMPLETED` when shipped — giving you full cross-chat memory without carrying 100k tokens of old chat history.

---

## Estimated Token Savings vs. Typical Bloated Setup

| Workload | Unoptimized Setup | Vibe Engineer Kit | Why |
| :--- | :---: | :---: | :--- |
| **Tier 1 (Quick Fix / UI tweak)** | 100% (baseline) | **~20%–30%** | 2–3 tool calls instead of 8–10; lean 3-bullet reply |
| **Tier 2 (Feature / API)** | 100% (baseline) | **~35%–45%** | `CODEBASE_MAP.md` direct lookup; no unused skills |
| **Tier 3 (Large Refactor / Migration)** | 100% (baseline) | **~50%–65%** | Per-turn prompt tax cut across 20–40 tool calls |
| **Fresh Chat vs. Giant Thread** | 100% (baseline) | **~15%–25%** | Eliminates stale conversation history snowballing |
