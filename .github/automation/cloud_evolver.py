#!/usr/bin/env python3
"""
Vibe Kit Cloud Evolver — 4-Stage Isolated RSI Pipeline for GitHub Actions.
Runs: Thinker -> Evaluator -> Implementer -> Independent Auditor.
Uses Python 3 stdlib only (zero pip dependencies) + Gemini REST API + gh CLI.
"""

from __future__ import annotations

import datetime as dt
import json
import os
import re
import subprocess
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
STATE_FILE = REPO_ROOT / ".github" / "automation" / "rsi-state.json"

GIT_AUTHOR_NAME = "Riyadh Uddin Nayeem"
GIT_AUTHOR_EMAIL = "271965992+riyadhuddinnayeem@users.noreply.github.com"

ALLOWED_PREFIXES = (
    ".agents/skills/",
    "templates/",
    "cursor-rules/",
    "scripts/",
)
ALLOWED_ROOT_FILES = {"README.md", "CHANGELOG.md", "OVERVIEW.md", "AGENTS.md"}
FORBIDDEN_PREFIXES = (".github/", ".git/")

SECRET_PATTERNS = [
    ("AWS_KEY", re.compile(r"AKIA[0-9A-Z]{16}")),
    ("OPENAI_KEY", re.compile(r"sk-[A-Za-z0-9]{20,}")),
    ("GITHUB_PAT", re.compile(r"ghp_[A-Za-z0-9]{20,}")),
    ("PRIVATE_KEY", re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----")),
    ("DB_CRED", re.compile(r"(postgres|mysql|mongodb|redis)://[^/\s]+:[^@\s]+@")),
    ("LOCAL_PATH", re.compile(r"/Users/[A-Za-z0-9._-]+/")),
    ("PERSONAL_EMAIL", re.compile(r"[A-Za-z0-9._%+-]+@gmail\.com", re.IGNORECASE)),
]


def run(cmd: list[str], check: bool = True) -> subprocess.CompletedProcess[str]:
    return subprocess.run(cmd, cwd=REPO_ROOT, text=True, capture_output=True, check=check)


def call_gemini(system_prompt: str, user_prompt: str, expect_json: bool = True) -> dict | str:
    api_key = os.environ.get("GEMINI_API_KEY", "").strip()
    if not api_key:
        raise RuntimeError("GEMINI_API_KEY environment variable is not set.")
    model = os.environ.get("GEMINI_MODEL", "gemini-3.5-flash-lite").strip() or "gemini-3.5-flash-lite"
    url = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent?key={api_key}"

    payload: dict = {
        "systemInstruction": {"parts": [{"text": system_prompt}]},
        "contents": [{"role": "user", "parts": [{"text": user_prompt}]}],
        "generationConfig": {"temperature": 0.4},
    }
    if expect_json:
        payload["generationConfig"]["responseMimeType"] = "application/json"

    last_err = None
    body = None
    for attempt in range(4):
        req = urllib.request.Request(
            url,
            data=json.dumps(payload).encode("utf-8"),
            headers={"Content-Type": "application/json"},
            method="POST",
        )
        try:
            with urllib.request.urlopen(req, timeout=120) as resp:
                body = json.loads(resp.read().decode("utf-8"))
                break
        except urllib.error.HTTPError as exc:
            err_body = exc.read().decode("utf-8", errors="replace")[:500]
            last_err = RuntimeError(f"Gemini API HTTP {exc.code}: {err_body}")
            if exc.code in (429, 500, 502, 503, 504) and attempt < 3:
                wait_s = [5, 15, 30][attempt]
                print(f"Transient Gemini HTTP {exc.code}; retrying in {wait_s}s (attempt {attempt + 1}/4)...")
                time.sleep(wait_s)
                continue
            raise last_err from exc
        except urllib.error.URLError as exc:
            last_err = RuntimeError(f"Gemini API network error: {exc}")
            if attempt < 3:
                wait_s = [5, 15, 30][attempt]
                print(f"Transient network error; retrying in {wait_s}s (attempt {attempt + 1}/4)...")
                time.sleep(wait_s)
                continue
            raise last_err from exc
    if body is None:
        raise last_err or RuntimeError("Gemini API call failed after retries.")

    text = body["candidates"][0]["content"]["parts"][0]["text"]
    if not expect_json:
        return text
    cleaned = text.strip()
    if cleaned.startswith("```"):
        cleaned = re.sub(r"^```(?:json)?\s*|\s*```$", "", cleaned, flags=re.DOTALL)
    return json.loads(cleaned)


def count_modular_features() -> tuple[int, list[str]]:
    skills = sorted(p.parent.name for p in (REPO_ROOT / ".agents" / "skills").glob("*/SKILL.md"))
    base_scripts = {"install.sh", "install.ps1", "uninstall.sh"}
    extra_scripts = sorted(
        p.name for p in (REPO_ROOT / "scripts").glob("*")
        if p.is_file() and p.name not in base_scripts
    )
    items = [f"skill:{s}" for s in skills] + [f"script:{s}" for s in extra_scripts]
    return len(items), items


def collect_repo_snapshot() -> str:
    parts: list[str] = []
    for rel in ["AGENTS.md", "README.md", "CHANGELOG.md"]:
        p = REPO_ROOT / rel
        if p.exists():
            parts.append(f"=== {rel} ===\n{p.read_text(encoding='utf-8')[:4000]}")
    for p in sorted((REPO_ROOT / ".agents" / "skills").glob("*/SKILL.md")):
        rel = p.relative_to(REPO_ROOT).as_posix()
        parts.append(f"=== {rel} ===\n{p.read_text(encoding='utf-8')[:2500]}")
    for p in sorted((REPO_ROOT / "scripts").glob("*")):
        if p.is_file():
            rel = p.relative_to(REPO_ROOT).as_posix()
            parts.append(f"=== {rel} (first 80 lines) ===\n" + "\n".join(p.read_text(encoding="utf-8").splitlines()[:80]))
    return "\n\n".join(parts)


def is_path_allowed(rel_path: str) -> bool:
    norm = Path(rel_path).as_posix().lstrip("./")
    if ".." in Path(norm).parts or norm.startswith("/"):
        return False
    if any(norm.startswith(p) for p in FORBIDDEN_PREFIXES):
        return False
    if norm in ALLOWED_ROOT_FILES:
        return True
    return any(norm.startswith(p) for p in ALLOWED_PREFIXES)


def check_deterministic_guardrails(state: dict, diff_text: str, touched_files: list[str]) -> list[str]:
    errors: list[str] = []
    agents_md = REPO_ROOT / "AGENTS.md"
    if agents_md.exists():
        raw = agents_md.read_bytes()
        words = len(raw.decode("utf-8", errors="replace").split())
        if words > state["max_agents_md_words"] or len(raw) > state["max_agents_md_bytes"]:
            errors.append(
                f"AGENTS.md exceeds budget: {words} words / {len(raw)} bytes "
                f"(cap: {state['max_agents_md_words']}w / {state['max_agents_md_bytes']}B)"
            )

    feat_count, feat_list = count_modular_features()
    if feat_count > state["max_features"]:
        errors.append(f"Feature cap exceeded: {feat_count} > {state['max_features']} ({feat_list})")

    for rel in touched_files:
        if not is_path_allowed(rel):
            errors.append(f"Forbidden file path touched: {rel}")
        if rel.endswith(".sh"):
            p = REPO_ROOT / rel
            if p.exists():
                chk = run(["bash", "-n", rel], check=False)
                if chk.returncode != 0:
                    errors.append(f"bash -n failed on {rel}: {chk.stderr.strip()}")

    for label, pattern in SECRET_PATTERNS:
        if pattern.search(diff_text):
            errors.append(f"Hygiene/security violation in diff: matched {label}")

    return errors


def main() -> int:
    state = json.loads(STATE_FILE.read_text(encoding="utf-8"))
    feat_count, feat_list = count_modular_features()
    snapshot = collect_repo_snapshot()
    today = dt.datetime.now(dt.timezone(dt.timedelta(hours=6))).strftime("%Y-%m-%d")

    # Skip if an open auto/* PR already exists to prevent PR pileup
    open_prs = json.loads(run(["gh", "pr", "list", "--state", "open", "--json", "number,headRefName"]).stdout or "[]")
    auto_prs = [p for p in open_prs if p.get("headRefName", "").startswith("auto/")]
    if len(auto_prs) >= 2:
        print(f"Skipping evolution: {len(auto_prs)} auto/* PRs already pending review.")
        return 0

    # --- Role 1 & 2: Thinker -> Evaluator (max 1 retry) ---
    proposal = None
    evaluation = None
    feedback = ""

    for attempt in (1, 2):
        thinker_sys = (
            "You are Role 1: Kit Evolution Thinker for vibe-engineer-kit. "
            "Propose ONE high-leverage, zero-bloat improvement. "
            "RSI-FIRST RULE: Prefer sharpening/upgrading an existing skill, template, or script over adding a new one. "
            f"HARD CAP: Maximum {state['max_features']} total modular features (currently {feat_count}: {feat_list}). "
            "If currently at cap, you MUST propose an RSI improvement to an existing feature, NOT a new feature. "
            "NEVER touch .github/ files. Return strict JSON with keys: "
            "slug (kebab-case 3-5 words), title, category (skill|rule|template|script|docs), "
            "mode (rsi_upgrade|new_feature), problem, solution, target_files (list of relative paths), token_impact."
        )
        thinker_user = (
            f"RSI State:\n{json.dumps(state, indent=2)}\n\n"
            f"Previous Evaluator Feedback (if retry): {feedback or 'None'}\n\n"
            f"Repository Snapshot:\n{snapshot}"
        )
        proposal = call_gemini(thinker_sys, thinker_user, expect_json=True)

        eval_sys = (
            "You are Role 2: Independent Kit Proposal Evaluator. "
            "Score the proposal strictly on 5 axes (1-10 each): real_world_utility, token_efficiency, "
            "architectural_fit, originality, verifiability. "
            "PASS only if average >= 7.5, no single score < 6, AGENTS.md budget respected, "
            f"and total features stay <= {state['max_features']} (currently {feat_count}). "
            "Return strict JSON with keys: scores (object), average (float), verdict (PASS|REJECT), "
            "refinements (list of strings), feedback (string)."
        )
        eval_user = f"Proposal:\n{json.dumps(proposal, indent=2)}\n\nRSI State:\n{json.dumps(state, indent=2)}"
        evaluation = call_gemini(eval_sys, eval_user, expect_json=True)
        print(f"[Attempt {attempt}] Thinker slug={proposal.get('slug')} | Evaluator={evaluation.get('verdict')} ({evaluation.get('average')})")

        if evaluation.get("verdict") == "PASS" and float(evaluation.get("average", 0)) >= 7.5:
            break
        feedback = evaluation.get("feedback", "Needs stronger practicality and zero-bloat proof.")
    else:
        print("Evaluator rejected both attempts. Exiting cleanly without PR.")
        return 0

    slug = re.sub(r"[^a-z0-9-]+", "-", str(proposal["slug"]).lower()).strip("-")[:40]
    branch = f"auto/{today}-{slug}"

    # Create feature branch
    run(["git", "config", "user.name", GIT_AUTHOR_NAME])
    run(["git", "config", "user.email", GIT_AUTHOR_EMAIL])
    run(["git", "checkout", "-b", branch])

    # --- Role 3 & 4: Implementer -> Independent Auditor (max 1 revision) ---
    audit_feedback = ""
    audit = None
    touched: list[str] = []

    for attempt in (1, 2):
        impl_sys = (
            "You are Role 3: Kit Feature Implementer. "
            "Implement the approved proposal completely with ZERO TODOs, ZERO placeholders, ZERO personal emails, "
            "and ZERO /Users/ local paths. Keep AGENTS.md <= 400 words and <= 2,800 bytes. "
            "NEVER modify .github/ files. For shell scripts, ensure macOS Bash 3.2 / BSD portability. "
            "Return strict JSON with keys: summary (string), files (list of objects with {path, content, executable})."
        )
        impl_user = (
            f"Approved Proposal:\n{json.dumps(proposal, indent=2)}\n\n"
            f"Evaluator Refinements:\n{json.dumps(evaluation.get('refinements', []), indent=2)}\n\n"
            f"Previous Auditor Feedback (if revision): {audit_feedback or 'None'}\n\n"
            f"Repository Snapshot:\n{snapshot}"
        )
        impl = call_gemini(impl_sys, impl_user, expect_json=True)

        # Reset branch before applying attempt cleanly
        run(["git", "reset", "--hard", "HEAD"])
        run(["git", "clean", "-fd"])
        touched = []

        for f in impl.get("files", []):
            rel = str(f["path"]).lstrip("./")
            if not is_path_allowed(rel):
                raise RuntimeError(f"Implementer attempted forbidden path: {rel}")
            target = REPO_ROOT / rel
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(str(f["content"]), encoding="utf-8")
            if f.get("executable") or rel.endswith(".sh"):
                os.chmod(target, 0o755)
            touched.append(rel)

        run(["git", "add", "-A"])
        diff_text = run(["git", "diff", "--cached"]).stdout
        det_errors = check_deterministic_guardrails(state, diff_text, touched)

        if det_errors:
            audit_feedback = "Deterministic guardrail failures: " + "; ".join(det_errors)
            print(f"[Impl Attempt {attempt}] Deterministic check failed: {audit_feedback}")
            continue

        audit_sys = (
            "You are Role 4: Independent Read-Only Kit Auditor. "
            "Audit the git diff for: token budget, scope discipline, script portability, zero hygiene/secret leaks, "
            "docs/changelog sync, and genuine practical value. "
            "Return strict JSON with keys: verdict (PASS|REVISE), defects (list of strings), summary (string)."
        )
        audit_user = (
            f"Proposal:\n{json.dumps(proposal, indent=2)}\n\n"
            f"Git Diff:\n{diff_text[:18000]}"
        )
        audit = call_gemini(audit_sys, audit_user, expect_json=True)
        print(f"[Audit Attempt {attempt}] Verdict={audit.get('verdict')} | Defects={audit.get('defects')}")

        if audit.get("verdict") == "PASS":
            break
        audit_feedback = "; ".join(audit.get("defects", ["Needs refinement."]))
    else:
        print("Auditor rejected both attempts. Cleaning up without pushing.")
        return 0

    # Commit & push feature branch ONLY (never main)
    title = f"feat({proposal['category']}): {proposal['title']}"
    run(["git", "commit", "-m", title])
    run(["git", "push", "-u", "origin", branch])

    pr_body = (
        f"## Vibe Kit Cloud Evolver — Automated Proposal\n\n"
        f"- **Mode:** `{proposal.get('mode', 'rsi_upgrade')}`\n"
        f"- **Category:** `{proposal['category']}`\n"
        f"- **Evaluator Score:** `{evaluation['average']} / 10` (`PASS`)\n"
        f"- **Independent Auditor:** `PASS` — {audit.get('summary', '')}\n\n"
        f"### Problem\n{proposal['problem']}\n\n"
        f"### Solution\n{proposal['solution']}\n\n"
        f"### Token & Capability Impact\n{proposal['token_impact']}\n\n"
        f"> *Queued for the 3:00 PM Asia/Dhaka Security & Quality Auto-Merger.*"
    )
    pr_res = run(["gh", "pr", "create", "--base", "main", "--head", branch, "--title", title, "--body", pr_body])
    print("Opened PR:", pr_res.stdout.strip())
    return 0


if __name__ == "__main__":
    sys.exit(main())
