# Next steps

Grounded in the 2026-06-25 setup + the first real score (Richard's base resume, `gemma3:4b`).

## Backend decision (2026-06-30): Gemini now, GPU later
`gemma3:4b` on CPU was too weak + slow — **7 of 18 resumes returned 0 bytes** (failed; see `results/gemma3-4b/SUMMARY.md`). Two-track fix:
- **Now (active path):** `.env` switched to `LLM_PROVIDER=gemini`, `DEFAULT_MODEL=gemini-2.5-flash` (free tier). Fast + reliable, best for scoring **your own** resume. **Blocked on one step →** paste a free key from <https://aistudio.google.com/apikey> into `C:\Users\a2021\dev\hiring-agent\.env` at `GEMINI_API_KEY=`. (Fallback model if the old SDK 404s: `gemini-2.0-flash`.)
- **Later (private path):** the GPU fix in §A.1. Once the NVIDIA driver is updated, local `gemma3:12b` is the choice for scoring **other people's** resumes — their PII never leaves the PC (cloud Gemini would send it to Google).

## A. Make the tool fast + complete (infrastructure)
1. **Update the NVIDIA driver to ≥ 550, re-enable GPU.** Current driver 546.01 forces CPU (10–20× slower). After updating: remove the user env var `OLLAMA_LLM_LIBRARY` (`[Environment]::SetEnvironmentVariable("OLLAMA_LLM_LIBRARY",$null,"User")`), restart Ollama, confirm a score runs in seconds. Then `gemma3:12b` becomes practical for higher-fidelity scoring.
2. **Add a `GITHUB_TOKEN`** to `C:\Users\a2021\dev\hiring-agent\.env` (classic PAT, no scopes). Unauthenticated GitHub is 60 req/hr and throttles mid-batch; a token lifts it to 5000/hr so every resume gets full GitHub enrichment.
3. **Re-score finalists on `gemini-2.5-flash` / `gemma3:12b`.** The interim corpus benchmark ran on `gemma3:4b` (noisy, 7 fails); treat as rough. Anything you act on, re-run on Gemini or a bigger local model.

## B. Richard's resume — what the bot saw (base resume, gemma3:4b, 68.0/100)

| Category | Score | Read |
|---|---|---|
| Open Source | **10 / 35** | Biggest gap. "24–43 public repos, all self-projects, no contributions to other projects or community." This is a **substance gap**, not just legibility — the points need real external contributions. |
| Self Projects | 25 / 30 | Strong. ScoutLane, Portlio, Bike-Share Optimization recognized. Closeable last 5 pts via live-demo links. |
| Production | 20 / 25 | Strong. BrainTrainr / Karac / UBC, signup-time reduction, CI/CD all landed. |
| Technical Skills | 8 / 10 | Broad stack recognized. |
| Bonus | +5 | GSoC participation. |
| Areas flagged | — | 1) Limited open-source contributions  2) No portfolio website. |

**The 68→higher plan (ranked by leverage):**
1. **Open source (25 pts of headroom, weight 35) — substance.** The profile is all personal repos. To move this honestly: land 2–3 *merged* PRs to established projects (docs/tests/small fixes count) and surface them on the resume with links. This is the single highest-ceiling move, but it's real work, not a wording change. `[VERIFY: any existing external contributions/PRs not yet on the resume?]`
2. **Self projects (5 pts, weight 30) — legibility.** Add live-demo URLs + GitHub links next to ScoutLane, Portlio, the Bike-Share analysis. Free points; do this today.
3. **Portfolio website (bonus + legibility).** The bot explicitly flagged its absence. Portlio appears to be exactly this — if it's live, put the URL in the header. `[VERIFY: is Portlio deployed at a public URL?]`
4. **GitHub URL in the header** — confirm it's present and prominent (the bot found `RikepilB`, so it's there; keep it above the fold).

> Honesty gate: none of the above invents anything. OSS contributions must be actually made before they go on the resume. Everything else is surfacing real work the screener couldn't see.

## C. Run the optimize loop
Use the `score-resume` skill → `resume-optimizer` agent on your strongest target-role resume (QA / SWE_DATA / FS), act on the legibility gaps, re-score, compare CSV rows. Repeat until the curve flattens.

## D. Benchmark across the corpus
> **Canonical run — `openai/gpt-4o-mini` via OpenRouter, 2026-06-30.** 17/18 scored; `Sample_CV-new2`
> hits a deterministic Pydantic `too_short` validation quirk on this model (it scored fine on DeepSeek).
> Single reliable model → rows are comparable. Full table: `results/openai-gpt-4o-mini/SUMMARY.md`.
> **Model journey:** gemma3:4b (local CPU, too weak, 7 fails) → DeepSeek V3 (flaky: empty 200s, only
> 14/18 even with empty-retry) → **gpt-4o-mini** (reliable, ~8 s/resume, pennies). Gemini unusable
> (OpenRouter slug `google/gemini-2.0-flash-001` 404s; native Gemini key = 429 `free-tier limit: 0`).
> Secondary runs: `results/deepseek-deepseek-chat-v3-0324/` (14/18), `results/gemma3-4b/` (11/18).

<!-- BENCHMARK_RESULTS -->
| Rank | Resume | Overall /100 | OpenSrc /35 | SelfProj /30 | Prod /25 | Tech /10 | Bonus |
|--:|---|--:|--:|--:|--:|--:|--:|
| 1 | jhosimar_resume | 65 | **10** | 20 | 20 | 10 | **5** |
| 2 | sanaa_syed_resume | 60 | 0 | 25 | 25 | 10 | 0 |
| 3 | RichardPillaca_RESUME (4) [old] | 59 | 0 | 26 | 23 | 10 | 0 |
| 4 | **Richard — SWE_DATA** | 55 | 0 | 25 | 20 | 10 | 0 |
| 4 | **Richard — FS** | 55 | 0 | 25 | 20 | 10 | 0 |
| 6 | Data_Scientist | 53 | 0 | 20 | 25 | 8 | 0 |
| 7 | Software_Engineer | 51 | 0 | 20 | 25 | 6 | 0 |
| 8 | **Richard — QA** | 48 | 0 | 20 | 20 | 8 | 0 |
| 9 | Data_Analyst | 46 | 0 | 18 | 20 | 8 | 0 |
| 10 | **Richard — base** | 44 | 0 | 20 | 20 | 9 | 0 |
| 11 | Web_Developer | 43 | 0 | 15 | 20 | 8 | 0 |
| 12 | IT_And_Developer | 33 | 0 | 0 | 25 | 8 | 0 |
| 13 | Product_Manager | 30 | 0 | 0 | 25 | 5 | 0 |
| 14 | Java_Developer | 28 | 0 | 0 | 20 | 8 | 0 |
| 15 | Business_Analyst | 25 | 0 | 0 | 20 | 5 | 0 |
| 15 | Operations_Manager | 25 | 0 | 0 | 20 | 5 | 0 |
| 17 | Front_End_Developer | 23 | 0 | 0 | 20 | 8 | 0 |
| — | Sample_CV-new2 | (model validation edge case; DeepSeek scored it) | — | — | — | — | — |

**Reading (the structural lesson):**
- **Open Source = 0/35 for nearly everyone.** Only `jhosimar` (10) scored it — and that's *why* it's #1. The rubric pays only for *merged external contributions*; almost no resume has them. **35% of the score, untapped — Richard's single highest-leverage move.**
- **Richard's resumes (44–59) cluster mid-pack.** Best: old RESUME (4) (59), SWE_DATA/FS (55); worst: base (44), QA (48). The 11-pt spread is entirely in **Self-Projects framing** — FS/SWE_DATA present projects more completely. Converge base/QA on what those two do.
- **Bonus = 0 on every Richard resume** — gpt-4o-mini won't credit GSoC/startup without verifiable links. Add them.
- **Role-template samples (23–33) crater on Self-Projects = 0** — generic resumes, no real projects. Confirms the rubric rewards GitHub-verified work over listed skills.
- Scores are model-specific (gpt-4o-mini is harsher on OSS/bonus than gemma3:4b). Read the **pattern** — OSS gap + project framing — not the absolute numbers.
