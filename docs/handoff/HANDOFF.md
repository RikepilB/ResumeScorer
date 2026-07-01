# HANDOFF — ResumeScorer

**How this works:** append-only tree of session context. This father file holds the rolling
`## Current state` (replaced each session) + an append-only `## Session index` (one line per
session, newest first, never deleted). Each session also has its own immutable folder with a
curated `HANDOFF.md`. To get oriented, run the `catch-up` skill or just read this file.

## Current state
**2026-07-01 — deep-catch-up done (read-only), risk items found — none blocking.** Benchmark still
DONE from prior session: canonical model **`openai/gpt-4o-mini`** via OpenRouter, **17/18 scored**
(`results/openai-gpt-4o-mini/SUMMARY.md`); `Sample_CV-new2` alone fails (deterministic Pydantic
`too_short` on gpt-4o-mini; scored on DeepSeek). **Richard's resumes: 44–59 (gpt-4o-mini); Open
Source = 0/35 on all = the lever.**
**New from deep-catch-up:** `dev/hiring-agent` has the load-bearing OpenRouter/pdf-fallback patches
**still uncommitted** (`git status`: 4 modified + 4 untracked) — loseable. `requirements.txt` missing
`openai`; `.env.example` stale (no OpenRouter/GitHub vars); `CLAUDE.md` "Backend reality" still
describes Ollama-CPU as active though canonical path is now cloud gpt-4o-mini. `.env` `DEFAULT_MODEL`
still `deepseek/...`, not the canonical `gpt-4o-mini`. None of this blocks work — see next steps.
Next: (1) commit hiring-agent patches, (2) sync requirements.txt/.env.example, (3) refresh CLAUDE.md,
(4) run `resume-optimizer` on the FS/SWE_DATA report. Nothing blocked on Richard.

## Session index
- 2026-07-01-deep-catchup — full codebase map + risk audit (read-only); found uncommitted hiring-agent patches (high risk), stale requirements.txt/.env.example, CLAUDE.md doc drift; no code changed.
- 2026-06-30-openrouter-benchmark — added OpenRouter provider; gpt-4o-mini canonical (17/18); DeepSeek+Gemini rejected as flaky/no-quota; leaderboard done; project consolidated.
- 2026-06-30-gemini-switch — gemma3:4b too weak (7/18 fails) → switched .env to Gemini; -Tag per-model folders; ASCII-fix summarizer; interim benchmark. (Renamed → openrouter-benchmark as the session grew.)
- 2026-06-25-setup — clone + Ollama-CPU setup, skill+agent, project scaffold, handoff tree; batch + HTML manual pending

<!-- compact-handoff:auto-snapshot -->
