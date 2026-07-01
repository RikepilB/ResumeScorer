# Session 2026-06-30 — OpenRouter benchmark (backend fixed, all 18 scored)

## Goal
Get a reliable full 18-resume benchmark after `gemma3:4b` (CPU) proved too weak; pick a working
LLM backend and finish the "fully test the repo + resumes + capabilities" ask.

## Arc (how the backend was chosen)
1. gemma3:4b CPU: 11/18 scored, 7 failed (weak model). Diagnosed all 7.
2. Tried **Gemini** — dead: the pinned `google.generativeai==0.4.0` + native key returned 429
   `free-tier limit: 0` (Richard's Gemini project has NO quota); OpenRouter slug
   `google/gemini-2.0-flash-001` 404s ("no endpoints").
3. Tried **DeepSeek V3** via OpenRouter — flaky: empty 200 responses on 10/18. Added empty-retry →
   recovered to 14/18, but 4 stayed deterministically empty.
4. **`openai/gpt-4o-mini`** via OpenRouter — reliable, ~8s/resume, pennies. **17/18 scored**
   (`Sample_CV-new2` hits a deterministic Pydantic `too_short` on this model; it scored on DeepSeek).
   → **Canonical benchmark.**

## What was done
- Added **`OpenRouterProvider`** (OpenAI-compatible) to `dev/hiring-agent/models.py` + `ModelProvider.OPENROUTER`;
  routed via `llm_utils.py`/`prompt.py` (explicit `LLM_PROVIDER=openrouter` wins). `openai==2.44` pip-installed.
- Provider hardened: retry on empty 200s + `max_tokens=8192` (fixed 6 of the 10 DeepSeek failures).
- Fixed `pdf.py` `extract_text_from_pdf`: fall back to `get_text()` when `to_markdown()` empty (fixes sanaa).
- `batch_score.ps1`: `-Tag` per-model folders; Ollama probe skipped for cloud ids (`/` or `gemini*`).
- Ran 3 benchmarks: `results/openai-gpt-4o-mini/` (17/18, CANONICAL), `results/deepseek-deepseek-chat-v3-0324/`
  (14/18), `results/gemma3-4b/` (11/18). Built `SUMMARY.md` for each; filled the canonical leaderboard
  into `docs/next-steps.md §D`.
- Consolidated the project: moved stray `handoff.md` + `resume_evaluations.csv` + early `score_*` runs
  out of `03_Career_OS/Resume_Scores` into this project (`handoff.md` at root; data in
  `results/legacy-single-runs/`). Saved `openrouter-backend-preference` memory.

## Result for Richard (gpt-4o-mini)
His 4 resumes score 44–59 (FS/SWE_DATA 55 best, base 44 worst). **Open Source = 0/35 on ALL** — the
single highest-leverage gap (35% of score). Bonus 0 (no verifiable GSoC/startup links). Self-projects
+ production + tech are solid. Role-template samples (23–33) crater on self-projects=0.

## Files changed
- `dev/hiring-agent/`: `.env`, `models.py`, `llm_utils.py`, `prompt.py`, `pdf.py`
- `ResumeScorer/`: `scripts/batch_score.ps1`, `scripts/summarize_results.ps1`, `docs/next-steps.md`,
  `handoff.md` (moved in), `results/{openai-gpt-4o-mini,deepseek-...,gemma3-4b,legacy-single-runs}/`

## Failed attempts
- Gemini (both paths): OpenRouter slug 404; native key 429 `limit: 0` (no quota).
- DeepSeek `:free` slug dead (paid slug required); DeepSeek paid flaky (empty 200s, 4/18 deterministic).
- `Sample_CV-new2`: deterministic Pydantic `too_short` on gpt-4o-mini (scored on DeepSeek instead).
- `summarize_results.ps1` first run: PS 5.1 em-dash parse error → rewritten ASCII-only.

## Next steps
1. Run `resume-optimizer` agent on the FS or SWE_DATA report → ranked, honest edit plan.
2. Highest-leverage resume move: real merged OSS contributions (OSS 0→ up, weight 35).
3. Optional: pin OpenRouter provider routing to dodge DeepSeek empties; re-run `Sample_CV-new2`.
4. `DEFAULT_MODEL` in `.env` is still `deepseek/deepseek-chat-v3-0324` — switch to `openai/gpt-4o-mini`
   (the reliable one) if running single scores directly.

## Files in this folder
- HANDOFF.md (this) · transcript.md (after `/export`)
