# CLAUDE.md — ResumeScorer harness

You operate Richard's local resume scoring + optimization lab. It wraps `interviewstreet/hiring-agent` running on local Ollama (CPU). You score resumes, read the reports, and turn scores into honest, prioritized edits. **You advise and draft; Richard edits the resume.**

## Paths (absolute — this machine)
- Pipeline code + venv: `C:\Users\a2021\dev\hiring-agent` (NOT in OneDrive)
- venv python: `C:\Users\a2021\dev\hiring-agent\.venv\Scripts\python.exe`
- This project (docs/scripts/results): `…\PROYECTOS\ResumeScorer`
- Score one: `scripts\score_resume.ps1 -Pdf <abs.pdf> [-Model gemma3:4b|gemma3:12b]`
- Score corpus: `scripts\batch_score.ps1 [-Model …]`
- Reports land in `results\` (batch) or `…\03_Career_OS\Resume_Scores\` (single wrapper).

## Backend reality (read before debugging)
- Ollama, **CPU forced** via user env `OLLAMA_LLM_LIBRARY=cpu_avx2`. GPU (RTX 4060) is disabled because driver 546.01 is too old for Ollama's CUDA → `device kernel image is invalid` crash. Don't "fix" this by re-enabling GPU unless the driver was updated to ≥550.
- Scripts set `PYTHONUTF8=1` — required, or score.py crashes printing emoji to a redirected stdout (cp1252).
- Runs are slow on CPU (minutes/resume). Always run scoring in the BACKGROUND and read the report file when done.
- GitHub enrichment is unauthenticated (60 req/hr). Add `GITHUB_TOKEN=` to the repo `.env` to lift to 5000/hr if batch scoring throttles.

## The rubric (drives every optimization)
open_source 35 · self_projects 30 · production 25 · technical_skills 10 · +20 bonus · − deductions = /120.
65% of base = OSS + self-projects, both GitHub-verified. See `docs/rubric-explained.md`. Highest-leverage fixes are usually **legibility** (GitHub URL on resume, live-demo links, quantified impact), not adding job bullets.

## Workflow
1. Score → read the `.txt` report (overall, per-category evidence, deductions, areas-for-improvement).
2. Hand the report to the `resume-optimizer` agent (or reason inline) for a ranked, weight-aware edit plan.
3. Richard edits → re-score → compare CSV rows → iterate.

## Hard rules
- NEVER invent projects, metrics, OSS contributions, employers, or dates to raise a score. Surface only real, under-stated facts. Unknown → `[VERIFY: …]`.
- The score is a noisy screener heuristic, not ground truth. Distinguish "not legible to the bot" from "real gap." A low score on a non-engineering resume (PM/analyst) is expected — the bot rewards GitHub/OSS.
- Draft/advise only; Richard makes resume changes. Canadian spelling, ISO dates. Honesty: CS + Economics, Dec 2025, Toronto.
- Identity framing follows Career OS rules: role title matching the target job; "new grad" when relevant; degree is evidence, not identity.

## Session logging
Append a session note under `docs/handoff/` (see `AGENTS.md`). Never overwrite `docs/handoff/HANDOFF.md` — append.
