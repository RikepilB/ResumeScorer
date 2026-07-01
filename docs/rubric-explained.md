# The Scoring Rubric — what the bot rewards and why

`interviewstreet/hiring-agent` (by HackerRank) scores a resume out of **100 base + 20 bonus = 120 max**. The weights are the whole story — they tell you where points actually live.

## Categories

| Category | Max | What earns points | What loses points |
|---|---:|---|---|
| **Open source** | 35 | Real OSS: public repos with traction (stars/forks), merged PRs to known projects, sustained contribution history. GitHub-verified via the profile URL on the resume. | No GitHub link on resume → near-zero. Toy repos, no contributions. |
| **Self projects** | 30 | Substantial personal projects with **depth + verifiable evidence**: live demo links, GitHub repos, real tech stack, a problem actually solved. | Listed project names with no link, no stack, no outcome. |
| **Production experience** | 25 | Shipped work at companies, scale, measurable impact, ownership. | Vague duties ("worked on the team"), no scope, no metrics. |
| **Technical skills** | 10 | Breadth + relevance of stack to the target role. | Padding / irrelevant lists. |
| **Bonus** | +20 | Standout signals the evaluator flags (awards, notable scale, unusual depth). | — |
| **Deductions** | − | — | Unevidenced claims, padding, inconsistency, fluff. |

## The economic read (cost / leverage)

- **65% of the base score = Open source (35) + Self projects (30).** Both are GitHub-verified. For a new grad with limited production history, this is the bulk of the addressable score.
- **Production caps at 25** — diminishing returns. You can't out-experience a senior here, and you don't need to.
- **Two failure modes, very different fixes:**
  - **Legibility gap** — you did the work but the bot can't see it. *Missing GitHub URL on the resume is the single most expensive omission* — it zeroes the 35-point category and starves project verification. Adding a link, a live demo URL, a tech stack, or a quantified outcome are **free points**. Fix these first.
  - **Substance gap** — the achievement isn't there yet (no OSS contributions, thin projects). No resume edit fixes this; it's a do-the-work item (ship a project, land a merged PR).

## How the score is produced (so you trust/distrust it correctly)

1. `pymupdf_rag.py` → PDF to Markdown text.
2. `pdf.py` → LLM extracts each section (basics, work, education, skills, projects, awards) into JSON. **If the `basics` section fails to extract, the whole run aborts** (by design, to avoid garbage scores).
3. `github.py` → if a GitHub URL is in `basics.profiles`, fetch profile + repos, classify projects, LLM picks the top 7.
4. `evaluator.py` → one strict-scored evaluation pass with fairness constraints; emits category scores + evidence, bonus, deductions, strengths, areas-for-improvement.
5. `score.py` → prints the report and appends a row to `resume_evaluations.csv`.

**Caveats — this is a heuristic, not truth:**
- It's a local ~4B model. Scores vary run-to-run (temperature 0.1). Treat a single number as noisy; trust **gaps and reasons** over the absolute total.
- It rewards GitHub-legible, OSS-heavy profiles. That's HackerRank's lens on *engineering* candidates — it under-weights design, PM, analyst, and non-code impact. A low score for a Product Manager resume means "not legible to *this* bot," not "bad resume."
- A bigger model (`gemma3:12b`, or Gemini) gives steadier, more discerning scores. Use the small model to find legibility gaps cheaply; re-run finalists on a bigger model.

## Turning a report into edits
That's the `resume-optimizer` agent's job: rank gaps by `(points_recoverable × weight) / effort`, separate legibility from substance, and never invent. See `agents/resume-optimizer.md`.
