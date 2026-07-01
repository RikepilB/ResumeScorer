---
name: score-resume
description: Use when the user wants a resume scored, rated, or evaluated the way an automated hiring agent / ATS-style screener would — "score my resume", "how would a hiring bot rate this", "evaluate this resume PDF", "rank these candidates", "optimize my resume to score higher", "what's dragging my resume down". Wraps the local interviewstreet/hiring-agent pipeline (PDF -> JSON -> GitHub enrichment -> rubric score) running on local Ollama. Drafting/advice only — never edits a resume without showing the change.
---

# Score Resume (hiring-agent wrapper)

Runs Richard's local clone of `interviewstreet/hiring-agent` — a resume-to-score pipeline — and turns the raw score into action. Primary use: **optimize Richard's own resume** (reverse-engineer what automated screeners reward). Also: score other candidates, or study the pipeline.

## Where things live (this machine)
- Repo (code + venv): `C:\Users\a2021\dev\hiring-agent` — OUTSIDE OneDrive on purpose (venv/cache must not sync).
- Wrapper: `C:\Users\a2021\dev\hiring-agent\score_resume.ps1`
- Results (synced): `...\03_Career_OS\Resume_Scores\` — timestamped report `.txt`, stderr `.log`, running `resume_evaluations.csv`.
- Backend: local Ollama, `gemma3:4b` default (set in repo `.env`). `gemma3:12b` available for higher quality.

## The rubric (know it cold — it dictates every optimization)
Total 100 + up to 20 bonus = 120 max. Weights reveal what the screener cares about:
| Category | Max | What moves it |
|---|---|---|
| **Open source** | 35 | Real OSS contributions/repos, stars, merged PRs to known projects |
| **Self projects** | 30 | Substantial personal projects with depth + evidence (live links, GitHub) |
| Production experience | 25 | Shipped work at companies, scale, impact |
| Technical skills | 10 | Breadth/relevance of stack |
| Bonus | +20 | Standout signals |
| Deductions | − | Vague claims, no evidence, padding |

Takeaway for Richard: **65% of the score is OSS + self-projects**, and both are GitHub-verified. Production caps at 25. So for a new grad, the highest-leverage moves are surfacing GitHub OSS contributions and giving self-projects verifiable evidence — not adding more job bullets. The pipeline pulls his GitHub repos automatically **only if the resume PDF contains his GitHub URL** — if it's missing, that's an instant fix worth points.

## How to run
One command (refreshes PATH for Ollama, uses venv, routes output):
```powershell
& "C:\Users\a2021\dev\hiring-agent\score_resume.ps1" -Pdf "<absolute path to resume.pdf>"
# higher quality (slower, may spill to RAM): add  -Model gemma3:12b
```
It's slow (LLM runs per resume section, then a scoring pass). Run it in the BACKGROUND and read the report file when done — don't block. First run on a given PDF caches extraction to `cache/`, so re-runs are faster.

Find Richard's resumes with Glob `**/*.pdf` under Career OS. Base = `RichardPillaca_Resume.pdf`; tailored variants exist (`_Scotiabank`, `_TD`, `_AnthropicFellows_*`, etc.).

## Reading the output
The report prints: OVERALL SCORE, per-category score + **evidence** (the model's justification), bonus breakdown, deductions + reasons, KEY STRENGTHS, AREAS FOR IMPROVEMENT. The `.csv` accumulates one row per run for cross-resume / cross-version comparison.

## Optimize loop (the main job)
1. Score the current resume → baseline.
2. Read each category's **evidence** + **areas_for_improvement** + **deductions** — these are the model's literal reasons.
3. Hand the baseline report to the `resume-optimizer` agent (or do it inline) to produce a prioritized, weight-aware edit list. Prioritize the heaviest under-scoring categories (open_source/self_projects first).
4. Richard edits the resume PDF. **Re-score the new version** → measure the delta in the CSV. Iterate.
5. Tailored versions (per company) can each be scored; compare rows.

## Hard rules (inherit Career OS honesty rules)
- This is a screener's heuristic, NOT ground truth — a low OSS score means "not legible to the bot," not "worthless." Say so.
- NEVER invent projects, metrics, OSS contributions, or experience to game the score. Only surface things Richard actually did but under-stated. Missing fact = `[VERIFY: ...]`.
- Advice/draft only. Show every proposed resume edit; Richard makes the change.
- Canadian spelling, ISO dates.

## Switching backend
Edit repo `.env`: `gemma3:12b` (pull first) for quality, or `LLM_PROVIDER=gemini` + `GEMINI_API_KEY=...` + `DEFAULT_MODEL=gemini-2.5-pro` for hosted. `gemma3:4b` is the validated default.

## Troubleshooting
- "could not connect to ollama" → server down. Run `ollama serve` (or relaunch the Ollama app), retry.
- GitHub rate-limit / empty GitHub section → add `GITHUB_TOKEN=` to `.env` (classic PAT, no scopes).
- Score looks wrong/empty → delete `cache\resumecache_<name>.json` + `cache\githubcache_<name>.json` in the repo and re-run (stale cache).
