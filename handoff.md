# Goal
Set up + fully test `interviewstreet/hiring-agent` as a local resume scorer with a Claude
skill/agent ecosystem; benchmark Richard's 4 Toronto resumes + the ScoutLane sample corpus; and
pick an LLM backend that actually works. Project lives at
`…\Vibe projects workspace\PROYECTOS\ResumeScorer`; repo at `C:\Users\a2021\dev\hiring-agent`.

## Current state
Pipeline works end-to-end. Backend **switched from gemma3:4b (local CPU) to Gemini (cloud)** because
gemma3:4b failed **7 of 18** resumes and ran 90–660s each. Gemini is wired in `.env`
(`LLM_PROVIDER=gemini`, `DEFAULT_MODEL=gemini-2.5-flash`; SDK confirmed importing) but the canonical
benchmark is **BLOCKED on Richard's free Gemini API key** (not pasted yet).
All 7 gemma failures were diagnosed: **6** = model too weak to return valid section JSON → abort
(Gemini will fix); **1** (`sanaa_syed`) = `pymupdf_rag.to_markdown` returns 0 chars on that template
despite a 3097-char text layer → a pre-LLM extraction limitation Gemini will NOT fix.
Skills (`score-resume`), agent (`resume-optimizer`), README/CLAUDE.md/AGENTS.md, HTML user manual,
next-steps, and the `docs/handoff/` tree are all built. Interim benchmark at `results/gemma3-4b/`.
**No-key progress (2026-06-30):** patched `dev/hiring-agent/pdf.py` with a `to_markdown`→`get_text`
fallback (fixes the sanaa extraction bug for every model). Re-ran 7 failures on gemma3:4b — confirmed
the 6 JSON-aborts re-fail on the weak model (Data_Analyst re-ran → still 0 bytes), so 4b can't hit
18/18; a stronger model is required.
**OpenRouter added (Richard has a key):** added `OpenRouterProvider` (OpenAI-compatible) to
`models.py` + wired `llm_utils.py`/`prompt.py`; `.env` now `LLM_PROVIDER=openrouter`,
`DEFAULT_MODEL=deepseek/deepseek-chat-v3-0324:free`. `openai` SDK installed in the venv. Wiring
verified (imports + routing → `OpenRouterProvider`); only the real key is missing.
**career-ops** (santifer/career-ops) cloned to `C:\Users\a2021\dev\career-ops` per Richard — a
SEPARATE, complementary tool: a Node+markdown job-search command center (offer eval, ATS CV/cover
PDFs, application tracker, interview prep), LLM-judged 1–5 (NOT a deterministic rubric), with native
OpenRouter support (`npm run or:eval`). Not a replacement for hiring-agent's 0–100 GitHub-verified score.
**UNBLOCKED (2026-06-30):** Richard pasted all 3 keys into `.env` (OpenRouter + Gemini + GitHub PAT;
`.env` is gitignored — safe). The `:free` DeepSeek slug is dead (OpenRouter 404 → "use the paid slug")
so `.env` now uses `deepseek/deepseek-chat-v3-0324` (~pennies, well under the $30 he floated). Single-
resume validation PASSED on OpenRouter: base resume = **51/100** on DeepSeek (stricter than gemma's 68
— OSS 5/35, −3 deduction, bonus 0). **Full 18-resume benchmark now running** (task `bqk7eh83t`).
Scores are per-model (not comparable across models) — that's why each model has its own results folder.

## Files in flight
- **None — benchmark COMPLETE.** Canonical run `openai/gpt-4o-mini` scored **17/18**
  (`results/openai-gpt-4o-mini/SUMMARY.md`); only `Sample_CV-new2` fails (deterministic Pydantic
  `too_short` on gpt-4o-mini; it scored on DeepSeek). Leaderboard written into `docs/next-steps.md`.
  **Model journey (why gpt-4o-mini):** DeepSeek-via-OpenRouter flaky (empty 200s, 14/18 even w/ retry);
  Gemini dead (OpenRouter slug 404; native key 429 `free-tier limit: 0`); gpt-4o-mini reliable (~8s, pennies).
  Result for Richard: his 4 resumes score 44–59 (gpt-4o-mini), **OSS=0/35 on all** = the lever.

## Changed
- `dev/hiring-agent/.env` — `LLM_PROVIDER=openrouter`, `DEFAULT_MODEL=deepseek/deepseek-chat-v3-0324:free`,
  added `OPENROUTER_API_KEY=` (placeholder). Gemini/Ollama documented as alternatives.
- `dev/hiring-agent/models.py` — added `ModelProvider.OPENROUTER` + `OpenRouterProvider`
  (OpenAI-compatible, base_url openrouter.ai, light 429 retry; returns Ollama-shaped dict).
- `dev/hiring-agent/llm_utils.py` + `prompt.py` — route explicit `LLM_PROVIDER=openrouter` →
  `OpenRouterProvider`; exposed `OPENROUTER_API_KEY`. `openai==2.44` pip-installed in the venv.
- `dev/hiring-agent/pdf.py` — `extract_text_from_pdf` falls back to plain `get_text()` when
  `to_markdown()` yields empty (local patch; clone now diverges from upstream — note for any pull).
- `ResumeScorer/scripts/batch_score.ps1` — Ollama probe now skipped for cloud models (id has `/` or `gemini*`).
- `ResumeScorer/scripts/batch_score.ps1` — added `-Tag` (per-model `results/<tag>/`), skips the
  Ollama probe when the model is `gemini*`.
- `ResumeScorer/scripts/summarize_results.ps1` — rewritten ASCII-only (PS 5.1 mis-decoded a UTF-8
  em-dash → parse error) + `-Tag`.
- `ResumeScorer/docs/next-steps.md` — "Gemini now, GPU later" decision + interim benchmark table.
- `ResumeScorer/results/gemma3-4b/` — moved the old run here + `SUMMARY.md` (11 scored / 7 failed).
- `ResumeScorer/docs/handoff/` — new `2026-06-30-gemini-switch/` session + father refreshed.

## Failed attempts
- `gemma3:1b` → all-zeros (too weak for structured eval). Rejected.
- `gemma3:4b` → 7/18 failed: 6 invalid-JSON aborts, 1 (`sanaa_syed`) empty `to_markdown`.
- `summarize_results.ps1` first run → PowerShell 5.1 parse error on a UTF-8 em-dash in a no-BOM
  `.ps1`. Fixed by rewriting ASCII-only.
- Reproduced sanaa: plain `get_text()` = 3097 chars but `to_markdown()` = 0 → converter limitation,
  not OCR. One-line fix available (fall back to `get_text` when `to_markdown` is empty) — not applied
  (don't patch the third-party repo unprompted).

# Next steps
1. **Richard:** paste your OpenRouter key (`sk-or-v1-...`, from <https://openrouter.ai/keys>) into
   `C:\Users\a2021\dev\hiring-agent\.env` at `OPENROUTER_API_KEY=`. ← single next action, unblocks all.
   (Gemini still works too if preferred: set `LLM_PROVIDER=gemini` + paste `GEMINI_API_KEY`.)
2. Validate one resume: from the repo, `.venv\Scripts\python.exe score.py "<a resume>.pdf"`. If the
   `:free` model rate-limits, drop `:free` (≈pennies for 18) or use `google/gemini-2.0-flash-001`.
3. `.\batch_score.ps1 -Model "deepseek/deepseek-chat-v3-0324:free"` →
   `.\summarize_results.ps1 -Tag deepseek-deepseek-chat-v3-0324-free`; replace the interim table.
4. Run the optimize loop (`score-resume` skill → `resume-optimizer` agent) on the strongest resume.
5. (Optional, separate) set up career-ops: `npx @santifer/career-ops init` → add `OPENROUTER_API_KEY`
   to its `.env` → `npm run or:eval`. Adds cover letters / offer eval / tracker (not a rubric score).

<!-- compact-handoff:auto-snapshot -->
