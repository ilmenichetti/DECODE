# DECODE — project repository

This repo manages **DECODE** ("Decoding Ecosystem Carbon and Organic Matter Dynamics
as an Ecosystem property"), a Research Council of Finland Academy Project (application
374952), PI Lorenzo Menichetti (LUKE), 2026-09-01 → 2030-08-31, 761,000 € total.

## Read this first, every session

Project context lives **in this repo**, not in the Claude memory store. At the start of
a session, read the files under `context/`:

- `context/user-lorenzo-menichetti.md` — who the user (PI) is
- `context/decode-project-overview.md` — scope, funding, objectives
- `context/decode-work-plan-phases.md` — 4 phases, dates, deliverables
- `context/decode-pi-and-team.md` — personnel & collaborators
- `context/decode-datasets-and-budget.md` — datasets & budget
- `context/decode-management-approach.md` — how the project is managed + **current status / open questions**

The Claude memory-store `MEMORY.md` is only a pointer back here. **`context/` is the source of truth** — keep it updated when project facts or decisions change.

## Repository layout

Planning and the future research/data-analysis code are kept strictly separate:

- `project_management/` — **all** PMI planning lives here (plans, tools, docs, outputs, logs):
  - `plan/decode.yaml` — the plan source (single annotated YAML; comments are the schema)
  - `tools/` — R routines: `plan_io.R` (loader), `visualize.R`, `validate.R`, `agenda.R`; later EVM
  - `descriptions/` — narrative docs (LaTeX → PDF), e.g. `scope.tex` scope statement
  - `figures/` — rendered visualizations (gitignored; regenerated)
  - `generated/` — machine-generated artifacts from the plan (`agenda-table.tex`
    `\input` by `agenda.tex`, `agenda.csv`, `decode.ics`); regenerated, never hand-edited
  - `logs/` — run logs (gitignored; regenerated)
- `context/` — general project knowledge (source of truth; see above)
- `Project_documentation/` — the grant application
- Research / data-analysis code will live in its **own** top-level folder (e.g.
  `analysis/`), NOT inside `project_management/`.

## What we are building

A lightweight, PMI-aligned project-management toolkit — chosen over MS Project so the
plan stays plain-text, git-versioned, and collaboratively editable with Claude.

- **Plan** `project_management/plan/decode.yaml`: charter, resources, budget, wbs
  (phases → work packages, PMI FS/SS/FF/SF dependencies + lag via `pred:`), milestones
  (deliverables flagged, attached via `wp:`), events (mobility), risks, obligations
  (RCF administrative duties; `due:` | `recur:` | `trigger:`, exactly one).
- **Tools** (R, self-locating; run from anywhere):
  - `visualize.R` — Gantt, WBS tree, milestone roadmap, risk matrix → `figures/`.
  - `validate.R` — integrity/consistency checks (unique ids, dangling refs, dependency
    cycles, date & dependency-timing consistency, phase/project bounds, milestone
    coverage, obligation fields/vocabularies/timing, overdue obligations, budget
    arithmetic, value ranges). Severity ERROR/WARNING/INFO; exits 1 if
    any ERROR (CI-gating). Override the plan path with env var `DECODE_PLAN`.
  - `agenda.R` — merges every dated item (phases, milestones, events, expanded
    obligations) into one chronological agenda → `generated/`; `--next N` prints the
    rolling window. Run it before rendering `descriptions/agenda.tex`.
  - To write: EVM (PV/EV/AC, CPI/SPI); optionally critical-path + resource over-allocation;
    a Quarto/Rmd dashboard wrapping all views.

## Conventions

- All dates ISO `YYYY-MM-DD`. Project Month 1 = 2026-09.
- Routines and analysis in **R**, not Python.
- IDs in the plan are stable — never reuse or renumber.
- YAML gotcha: never use `on:` as a key (parsed as boolean). Use `pred:` / `wp:`.
- Commit/push only when the user asks. The whole `project_management/` folder is
  tracked, including rendered `figures/` and run `logs/` (re-render before committing
  so tracked figures stay current; logs accumulate with timestamped names).
- Keep `context/decode-management-approach.md` current with status + open questions.
