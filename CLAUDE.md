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

## What we are building

A lightweight, PMI-aligned project-management toolkit — chosen over MS Project so the
plan stays plain-text, git-versioned, and collaboratively editable with Claude.

- **Plan**: `plan/decode.yaml` — single annotated YAML; its comments are the schema spec.
  Sections: charter, resources, budget, wbs (phases → work packages, PMI FS/SS/FF/SF
  dependencies + lag), milestones (deliverables flagged), events (mobility), risks.
- **Routines** (to be written, in **R** — user preference): validate, gantt, milestone
  status, EVM (PV/EV/AC, CPI/SPI); optionally critical-path + resource over-allocation.

## Conventions

- All dates ISO `YYYY-MM-DD`. Project Month 1 = 2026-09.
- Routines and analysis in **R**, not Python.
- IDs in `plan/decode.yaml` are stable — never reuse or renumber.
- Commit/push only when the user asks. `.DS_Store` is gitignored.
- Keep `context/decode-management-approach.md` current with status + open questions.
