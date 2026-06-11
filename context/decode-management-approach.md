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
- **Schema + populated plan drafted** at `plan/decode.yaml` — single annotated YAML, comments serve as the schema spec. 7 sections: charter, resources, budget, wbs (4 phases → work packages w/ FS/SS/FF/SF dependencies + lag), milestones (deliverables flagged), events (mobility), risks. Phase months converted to absolute dates (M1 = 2026-09).
- R routines NOT yet written. Candidate set: validate() (dependency cycles, dangling refs, date consistency, milestone coverage), gantt(), status() (milestone state), evm() (PV/EV/AC, CPI/SPI); optional cpm() + overalloc().

**Open questions pending user confirmation (flagged in plan/decode.yaml):**
1. The "Researcher" budget line (53,358 €) — who is it? Modeled as 0.10 FTE generic researcher placeholder.
2. Intra-phase WP start dates and overlaps are Claude's estimates, not from the application — need review.
3. PhD mobility visit exact dates are placeholders (app gives only year/duration).
4. Work-package granularity — confirm right altitude (tasks under WPs needed?).

**When building routines:** anchor WBS to the four phases in [[decode-work-plan-phases]]. Budget/resource data in [[decode-datasets-and-budget]]. R is the chosen language.
