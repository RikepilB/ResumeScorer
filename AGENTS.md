# AGENTS.md — running agent sessions against ResumeScorer

How to drive this system with Claude Code (or any agent runtime). This is the operator's manual for the **skill + agent ecosystem**; for the rubric see `docs/rubric-explained.md`, for the human walkthrough open `docs/user-manual.html`.

## The ecosystem at a glance

```
                 you / Claude Code
                        │
        ┌───────────────┴───────────────┐
        │  skill: score-resume          │   "score my resume", "optimize my resume",
        │  (~/.claude/skills/…)         │   "how would a hiring bot rate this"
        └───────────────┬───────────────┘
                        │ runs
        ┌───────────────▼───────────────┐        ┌────────────────────────────┐
        │  scripts/score_resume.ps1     │        │  agent: resume-optimizer   │
        │  scripts/batch_score.ps1      │───────▶│  (~/.claude/agents/…)      │
        │   → venv python score.py      │ report │  ranks edits by weight,    │
        │   → local Ollama (CPU)        │        │  legibility vs substance,  │
        └───────────────┬───────────────┘        │  never invents             │
                        │                        └────────────────────────────┘
                results/*.txt + resume_evaluations.csv
```

- **`score-resume` skill** — the entry point. Knows the paths, the rubric, how to run, how to read the report, and the honesty rules. Invoked by intent ("score / rate / evaluate / optimize my resume") or by name.
- **`resume-optimizer` agent** — a read-only analyst subagent. Give it a score report; it returns a ranked, weight-aware, honest edit plan. Spawn it after a baseline score.

## Session recipes

### A. Score + optimize Richard's resume (the main loop)
1. Run `score_resume.ps1 -Pdf <resume.pdf>` in the **background**. Read the report `.txt` when it finishes.
2. Spawn `resume-optimizer` with the report path. It returns ranked edits (legibility = free points first).
3. Present edits to Richard. He edits the PDF. **Re-score** the new version. Compare the new CSV row to the old. Iterate until the curve flattens.

### B. Benchmark / compare many resumes
1. `batch_score.ps1` → scores the corpus into `results\`.
2. Read `results\_batch_runlog.csv` (per-run status/timing) + `results\resume_evaluations.csv` (scores).
3. Summarize: rank by total, note category patterns, call out legibility gaps. Write findings to `docs/next-steps.md`.

### C. Try a stronger model on finalists
Re-run a finalist with `-Model gemma3:12b` (pull it first: `ollama pull gemma3:12b`) for a steadier score. Use the small model to find gaps cheaply, the big model to confirm.

## Operating rules for any agent here
- **Background everything** that calls the LLM — CPU runs take minutes. Never block the session waiting inline.
- **Read reports from files**, not stdout streams.
- **Honesty is absolute**: surface real, under-stated facts; never fabricate projects/metrics/OSS. Unknown → `[VERIFY: …]`.
- **Advise, don't apply**: propose resume edits; Richard changes the resume.
- **Score = noisy heuristic**: trust gaps + reasons over the absolute number; distinguish legibility from substance.
- **Don't re-enable GPU** unless the NVIDIA driver was updated (see `CLAUDE.md` → Backend reality).

## Session logging (handoff)
At the end of a working session, append a note to the handoff tree — never overwrite `docs/handoff/HANDOFF.md`:
- What you scored / changed, key scores, decisions, and the single best next action.
- New session folder: `docs/handoff/<ISO-date>_<slug>/` with a `SESSION.md`; add a one-line pointer to `HANDOFF.md`.
This mirrors the global handoff convention so the Stop/PreCompact hooks stay satisfied.
