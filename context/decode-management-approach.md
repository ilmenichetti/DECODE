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
- **Repo structure**: all planning (plan, tools, figures, logs) under `project_management/`. Research/data-analysis code will live in a separate top-level folder (e.g. `analysis/`).
- R routines STILL TO WRITE: validate() (dependency cycles, dangling refs, date consistency, milestone coverage), status() (milestone state), evm() (PV/EV/AC, CPI/SPI); optional cpm() + overalloc(). Possible Quarto/Rmd dashboard wrapping all views + summary table for RCF reporting.

**Open questions pending user confirmation (flagged in plan/decode.yaml):**
1. The "Researcher" budget line (53,358 €) — who is it? Modeled as 0.10 FTE generic researcher placeholder.
2. Intra-phase WP start dates and overlaps are Claude's estimates, not from the application — need review.
3. PhD mobility visit exact dates are placeholders (app gives only year/duration).
4. Work-package granularity — confirm right altitude (tasks under WPs needed?).

**When building routines:** anchor WBS to the four phases in [[decode-work-plan-phases]]. Budget/resource data in [[decode-datasets-and-budget]]. R is the chosen language.
