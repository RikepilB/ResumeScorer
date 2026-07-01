# Session: 2026-06-25 — setup

## Goal
Set up `interviewstreet/hiring-agent` locally on Ollama, wrap it as a Claude skill+agent ecosystem, fully test it against Richard's 4 resumes + the ScoutLane sample corpus, and build a project (docs + HTML manual + handoff tree) in PROYECTOS.

## What was done
- Cloned repo → `C:\Users\a2021\dev\hiring-agent` (outside OneDrive so venv/cache don't sync).
- Created py3.11 venv (`py -3.11`); `pip install -r requirements.txt` (PyMuPDF, ollama, pydantic, google-generativeai, …) — exit 0.
- Installed Ollama via winget (v0.30.9); pulled `gemma3:4b` (3.3 GB).
- Wrote `.env`: `LLM_PROVIDER=ollama`, `DEFAULT_MODEL=gemma3:4b`, GITHUB_TOKEN placeholder.
- Forced CPU mode (user env `OLLAMA_LLM_LIBRARY=cpu_avx2` + `OLLAMA_KEEP_ALIVE=30m`) after GPU path crashed.
- Authored skill `~/.claude/skills/score-resume/SKILL.md` + agent `~/.claude/agents/resume-optimizer.md`; copied both into the project.
- Wrote `scripts/score_resume.ps1` (single) + `scripts/batch_score.ps1` (corpus) with PATH refresh, `PYTHONUTF8=1`, Start-Process redirect, output routing.
- Validated full pipeline on CPU (RichardPillaca_Resume.pdf): extraction → GitHub fetch → evaluation all run without crash.
- Built project docs: README.md, CLAUDE.md, AGENTS.md, docs/rubric-explained.md, and this handoff tree.

## Files changed
- `C:\Users\a2021\dev\hiring-agent\` — clone + `.venv` + `.env` + `score_resume.ps1` + serve logs
- `~/.claude/skills/score-resume/SKILL.md`, `~/.claude/agents/resume-optimizer.md`
- `…\PROYECTOS\ResumeScorer\` — README.md, CLAUDE.md, AGENTS.md, docs/, skills/, agents/, scripts/, results/
- User env vars: `OLLAMA_LLM_LIBRARY=cpu_avx2`, `OLLAMA_KEEP_ALIVE=30m`

## Failed attempts
- **GPU/CUDA**: `ollama` GPU path crashes `exit 0xc0000409 … CUDA error: device kernel image is invalid`. Cause: NVIDIA driver 546.01 too old for Ollama 0.30.9 CUDA. Fix: force CPU. `CUDA_VISIBLE_DEVICES=-1` did NOT work (tray-app GPU server kept serving); `OLLAMA_LLM_LIBRARY=cpu_avx2` did.
- **PowerShell NativeCommandError**: `& python … 2> log` under `-ErrorAction Stop` aborts when python writes to stderr. Fix: `Start-Process -RedirectStandardError`.
- **UnicodeEncodeError cp1252**: score.py prints emoji; redirected stdout on Windows defaults to cp1252 → crash. Fix: `PYTHONUTF8=1`.

## Next steps
- Launch `batch_score.ps1` over the 19-resume corpus; pick model by measured per-resume time (4b reliable but slow on CPU for big-GitHub resumes; consider gemma3:1b for the broad benchmark).
- Build the HTML user manual (`docs/user-manual.html`) via /learn and grounded `docs/next-steps.md` from real scores.
- Recommend: update NVIDIA driver → re-enable GPU (10–20× faster); add `GITHUB_TOKEN` to `.env` (60→5000 req/hr) before batch to avoid throttling; re-score Richard's finalists on `gemma3:12b`.

## Files in this folder
- HANDOFF.md — this digest
- transcript.md — full /export (capture with `/export` if wanted)
