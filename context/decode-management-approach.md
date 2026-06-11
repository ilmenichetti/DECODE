---
name: decode-management-approach
description: How the user wants DECODE managed — PMI standards, YAML plans, automated checks (still to be built)
metadata:
  type: project
---

The user wants to manage [[decode-project-overview]] using **PMI standards** (he knows the method — see [[user-lorenzo-menichetti]]).

**Requested approach:**
- Project plans authored in **YAML**.
- **Programmed routines in R** (user preference, confirmed 2026-06-11) to check: task dependencies, consistency, milestones, and progress.
- All project content — including these context files — lives **inside the git repo** (`context/`), not in the Claude memory store. The memory store keeps only a slim pointer index.

**Status as of 2026-06-11:**
- Decided to build a custom lightweight R toolkit rather than buy MS Project (PMI is methodology-not-product; project is small in PM terms; building with Claude enables collaborative planning + git versioning).
- Scope of R routines: deferred until schema reviewed ("decide after seeing schema").
- **Schema + populated plan drafted** at `project_management/plan/decode.yaml` — single annotated YAML, comments serve as the schema spec. 7 sections: charter, resources, budget, wbs (4 phases → work packages w/ FS/SS/FF/SF dependencies via `pred:` + lag), milestones (deliverables flagged, attached via `wp:`), events (mobility), risks. Phase months converted to absolute dates (M1 = 2026-09). NOTE: never use `on:` as a YAML key (parsed as boolean true).
- **Visualizations built**: `project_management/tools/visualize.R` renders Gantt, WBS tree (Graphviz, WBS-Chart-Pro style), milestone roadmap, risk matrix → `project_management/figures/`, logging to `project_management/logs/`. Loader `tools/plan_io.R` parses YAML into tidy frames (reused by all routines). Self-locating; run `Rscript project_management/tools/visualize.R` from anywhere.
- **Validator built**: `project_management/tools/validate.R` — checks unique ids, dangling refs (dependency/milestone/lead/pi/event), dependency cycles (igraph), date validity, dependency-timing vs declared FS/SS/FF/SF + lag, phase/project bounds, milestone-vs-wp timing, milestone coverage, budget arithmetic, capacity/risk ranges. Severity ERROR/WARNING/INFO; exits 1 on any ERROR (CI-gating). Plan path overridable via `DECODE_PLAN` env var. On the current plan: 0 errors, 8 warnings (all dep-timing — the intra-phase FS overlaps from open question #2; fix by retyping to SS+lag or adjusting dates).
- **Scope doc**: `project_management/descriptions/scope.tex` → `scope.pdf` (PMI Project Scope Statement). `descriptions/` holds narrative LaTeX docs; `.tex`+`.pdf` tracked, aux gitignored.
- **Repo structure**: all planning (plan, tools, descriptions, figures, logs) under `project_management/`. Research/data-analysis code will live in a separate top-level folder (e.g. `analysis/`).
- R routines STILL TO WRITE: status() (milestone state), evm() (PV/EV/AC, CPI/SPI); optional cpm() + overalloc(). Possible Quarto/Rmd dashboard wrapping all views + summary table for RCF reporting.

**Where we left off (end of session 2026-06-11):**
- Built and committed: YAML plan, R loader + visualizations (Gantt, WBS tree, milestone roadmap, risk matrix), validator, scope PDF. Repo reorganized under `project_management/`. All work committed and pushed to `origin/main` (github.com/ilmenichetti/DECODE).
- Next candidates (user to pick): (a) EVM tracking — `evm()` PV/EV/AC, CPI/SPI; (b) Quarto/Rmd dashboard wrapping all views + summary table for RCF reporting; (c) resolve the 8 `dep-timing` warnings (retype intra-phase FS deps to SS+lag, or adjust dates); (d) push WBS to finer granularity (user will drive / heavily supervise — see top of file).
- Validator is the gate: run `Rscript project_management/tools/validate.R` after any plan edit; it must report 0 errors.

**Open questions pending user confirmation (flagged in plan/decode.yaml):**
1. The "Researcher" budget line (53,358 €) — who is it? Modeled as 0.10 FTE generic researcher placeholder.
2. Intra-phase WP start dates and overlaps are Claude's estimates, not from the application — need review.
3. PhD mobility visit exact dates are placeholders (app gives only year/duration).
4. Work-package granularity — confirm right altitude (tasks under WPs needed?).

**When building routines:** anchor WBS to the four phases in [[decode-work-plan-phases]]. Budget/resource data in [[decode-datasets-and-budget]]. R is the chosen language.
