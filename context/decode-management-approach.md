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

**Initiation phase added (2026-06-11):** The plan originally covered only execution (Phases 1–3). Added **Phase 0 — Initiation & Mobilization** (`p0`, 2026-09-01 → 2027-02-28, M1–6) with 6 WPs: PhD recruitment/hiring (`wp0.1`), kick-off & onboarding (`wp0.2`), DMP (`wp0.3`), data-access agreements (`wp0.4`), CSC compute setup (`wp0.5`), financial/admin setup (`wp0.6`). Recruitment realistically starts ~Aug 2026 (Finnish summer freeze before); kept WPs inside the funded period to satisfy project-bounds check. Wired previously-missing dependencies: `wp1.4` (phd-led, CSC) now waits on `wp0.2`+`wp0.5`; `wp2.1.1` and `wp2.2.1` wait on `wp0.4`. Added 5 initiation milestones (`m-phd`, `m-dmp` [deliverable=RCF DMP], `m-csc`, `m-kickoff`, `m-data`).

**Phase gate + compression (2026-06-11):** Phase 0 originally ran parallel to Phase 1 (both started 2026-09-01) — contradictory (can't build the model while still hiring the builder). Fixed by **compressing, not shifting** (grant end 2030-08-31 is fixed): Phase 0 pulled into M1–4 (2026-09-01→2026-12-31, incl. `wp0.4`/`m-data` moved to Dec 31), Phase 1 gated to start after it (2027-01-01→2027-06-30, compressed 10→6 mo). All Phase 2.1+ dates and the D1 milestone (2027-06-30) preserved. The 6-mo Phase 1 is defensible: original 10 mo assumed a no-PhD ramp-up; now team+CSC are ready at Phase 1 day one. Validator: 0 errors, **7** warnings (was 8 — compression incidentally fixed the old `wp1.1→wp1.3` FS overlap).

**DMP session (2026-06-22):**
- **Funding decision issued 2026-06-10.** RCF requires the full DMP submitted to its
  online system within **8 weeks of the decision (~2026-08-05)**, and submission is a
  **precondition for the first payment**. (Correction: an earlier assumption that RCF
  doesn't require submitting the full DMP was WRONG — it does. So the `m-dmp` milestone
  name "...submitted to RCF" is CORRECT; do **not** rename it.)
- **DMP SUBMITTED** (as of 2026-07-01). PI submitted early (summer slowness in approvals). The `m-dmp` milestone date in `plan/decode.yaml:139` should be updated from 2026-11-30 to the actual submission date and marked achieved, then re-run the validator.
- PI can only **attach a file** in the RCF system → `descriptions/dmp.pdf` IS the
  submitted artifact (upload as e.g. `DECODE_DMP_374952.pdf`), not online-form fields.
- **Full DMP built**: `descriptions/dmp.tex` → `dmp.pdf`, on RCF's **6-question** template
  (general description; ethical/legal; documentation+metadata; storage+backup;
  opening/publishing/archiving; responsibilities+resources). Expands the application's
  2500-char brief DMP; adds ICP Forests + NextGenC. Submit-ready, no placeholders.
  Verified green against RCF requirements (FAIR, open-access default, CC BY 4.0 / GPL-MIT,
  GDPR, CSC storage, preservation tiers).
- **GDPR/recruitment** clarified in §2: research data = no personal data; recruitment/
  employment personal data are processed by **LUKE as controller** under LUKE HR privacy
  notices + Finnish Act on Privacy in Working Life (759/2004). Action: confirm a
  recruitment privacy notice is in place before the PhD call opens.
- **LUKE IPR verified online** (luke.fi collaboration-models): results in LUKE's own and
  co-funded projects remain LUKE property; LUKE grants the open licences; a partner can't
  block publication of public-utility results. DECODE is co-funded → covered.
- **Compute platform: Roihu** (CSC's new national supercomputer, successor to Puhti and Mahti, opened June 2026). Verify actual Roihu/Allas quota when finalizing (the "10 TB Allas free" figure predates Roihu).
- **Internal guide built**: `descriptions/data-infrastructure.tex` → pdf — the data/
  compute tools (Roihu, Allas, IDA, Qvain, Etsin, PAS/DPS, GitHub, Zenodo) with summary
  table, per-system notes, and a TikZ workflow schema. Internal — NOT attached to RCF.
- Housekeeping: `descriptions/README.md` index updated; `.gitignore` += `descriptions/*.log`.
- **Project start may be deferred** (~Nov 2026 or later/next year per PI); first payment
  later. Open: confirm with LUKE grants office whether deferring the start moves the
  DMP/payment deadline (default reading: deadline is tied to the 2026-06-10 decision, not
  the start).

**Where we left off (end of session 2026-06-11):**
- Built and committed: YAML plan, R loader + visualizations (Gantt, WBS tree, milestone roadmap, risk matrix), validator, scope PDF. Repo reorganized under `project_management/`. All work committed and pushed to `origin/main` (github.com/ilmenichetti/DECODE).
- Next candidates (user to pick): (a) EVM tracking — `evm()` PV/EV/AC, CPI/SPI; (b) Quarto/Rmd dashboard wrapping all views + summary table for RCF reporting; (c) resolve the 8 `dep-timing` warnings (retype intra-phase FS deps to SS+lag, or adjust dates); (d) push WBS to finer granularity (user will drive / heavily supervise — see top of file).
- Validator is the gate: run `Rscript project_management/tools/validate.R` after any plan edit; it must report 0 errors.

**Open questions pending user confirmation (flagged in plan/decode.yaml):**
1. The "Researcher" budget line (53,358 €) — who is it? Modeled as 0.10 FTE generic researcher placeholder.
2. Intra-phase WP start dates and overlaps are Claude's estimates, not from the application — need review.
3. PhD mobility visit exact dates are placeholders (app gives only year/duration).
4. Work-package granularity — confirm right altitude (tasks under WPs needed?).

**Open items from DMP session (2026-06-22):**
5. **STILL OPEN as of 2026-08-03** — `m-dmp` in `plan/decode.yaml:139` still reads
   2026-11-30, but the DMP was actually submitted **2026-07-01**. Change the date, mark
   achieved, re-run the validator. (Not done in the 2026-08-03 session — plan left
   untouched by deliberate scope choice.)
6. Project start / first-payment deferral (~Nov 2026 or next year): confirm with LUKE
   grants office whether it moves the DMP/payment deadline.
7. Code repo canonical location (GitHub personal vs LUKE org): deferred to team onboarding
   with the PhD/postdoc; DMP §4 records this and will be updated then.
8. Recruitment privacy notice in place before the PhD call (LUKE HR/DPO). **Now on the
   critical path** — the call is with Heli and cannot open until this is confirmed.
9. **PhD call deadline & start date** (new, 2026-08-03): announcement says deadline
   2026-09-30 / start Nov 2026, but the call was still unopened on 2026-08-03. HR to set
   real dates; then update `recruitment/phd-announcement.tex` lines 164–165 and `m-phd`.

**Reporting & agenda session (2026-08-10):**
- Studied the RCF reporting regime from the **Standard Terms for Funding 2025** appended
  to decision 374952 (`Project_documentation/Submitted_grant/decision-374952-v1-5.pdf`).
  Reporting proper is §6, but most of the recurring work comes from §3.6.2 (payment
  applications), §2.2 (open science), §4 (change/deviation notices), §7 (audit, records).
- **Plan §8 `obligations:` added** to `plan/decode.yaml` — 19 entries, each citing its
  clause. Timing is exactly one of `due:` (fixed date), `recur:` (`{month_days, from, to}`)
  or `trigger:` (conditional, never dated). Fields: kind/owner/status/lead_days/evidence/
  submit/milestone/note. Kept SEPARATE from `milestones:` so the Gantt and EVM stay clean.
- **`tools/agenda.R` written** — merges phases, milestones, events and expanded obligation
  instances into one chronological agenda → `project_management/generated/`:
  `agenda-table.tex` (\input by the doc), `agenda.csv`, `decode.ics` (Outlook import,
  alarms from each item's `lead_days`, stable UIDs so re-import updates not duplicates).
  `--next N` prints the rolling window. 49 rows, 2026-08-05 → 2040-11-30.
  Obligations cross-referencing a milestone are merged into that milestone's row.
- **`validate.R` extended**: obligation required fields, controlled vocabularies
  (kind/owner/status), exactly-one-timing rule, MM-DD and from/to sanity, lead_days,
  milestone cross-refs — plus an **overdue check** (dated + still `pending`).
- **Two documents built**: `descriptions/agenda.tex` → `agenda.pdf` (*when* — the generated
  chronological table) and `descriptions/reporting.tex` → `reporting.pdf` (*how* — duties,
  owners, checklists, open items). Deliberately no schedule table in `reporting.tex`; it
  cross-references the agenda so the dates exist in exactly one place.
- **Key dates derived**: 11 recurring payment applications 2027-01-20 → 2030-05-20
  (20 Jan / 20 May / 20 Sep; hours worked are part of each), final payment application
  2030-10-31 (end + 2 mo), **final report 2030-11-30** (end + 3 mo), last date to apply for
  an extension 2030-06-30, records retained to ~2040-11-30.
- **Auditor's report is NOT required**: mandatory only at RCF contribution ≥ €1,000,000;
  DECODE's is €532,700. Advance payment likely unavailable (§3.6.1 excludes government
  research institutes) — `ob-advance` marked `n-a`, to confirm.
- **FLAG — funding confirmation (`ob-confirm`)**: the decision requires PI *and* site to
  confirm it in the RCF online services within 8 weeks (**by 2026-08-05**) before funds may
  be used. The repo has no record of it; the validator now reports it overdue. Note the
  decision carries TWO 8-week duties — confirmation and the DMP — easily conflated. The
  DMP is done; confirmation is not accounted for. **Verify with LUKE.**
- `ob-dmp` set to `status: done, due: 2026-07-01`. Open item #5 (below) is unchanged: the
  `m-dmp` milestone still reads 2026-11-30, and reconciling it needs a decision, because
  the real submission date precedes the modelled project window (start 2026-09-01). The
  agenda therefore still shows the DMP at 2026-11-30, from the milestone.
- Housekeeping: `CLAUDE.md` layout/tools updated (`generated/`, `agenda.R`),
  `descriptions/README.md` index updated, new `context/decode-reporting-obligations.md`.
  All LaTeX in `descriptions/` and `recruitment/` re-rendered. Validator: 0 errors,
  8 warnings (7 pre-existing dep-timing + the ob-confirm overdue flag).

**PhD Recruitment (2026-07-01):**
- DMP submitted, Phase 0 initiated. PhD announcement drafted at `recruitment/phd-announcement.tex` → `phd-announcement.pdf`.
- Announcement emphasizes: thermodynamic Q-model framework (u(q) = u₀·e^(ΔG°/(RT·q))), sequential Bayesian calibration, microbial integration (Model A: E₀(q,M) = E₀(q)·f_M(M)), continental upscaling, policy impact (JRC/ESDAC, UNFCCC).
- Target candidates: Quantitative scientists (applied math, statistics, physics) AND quantitative agronomists/ecologists with strong coding + abstraction skills. Language-agnostic approach.
- Requirements: MSc in quantitative field, demonstrated coding proficiency, strong math foundation, ability to think abstractly about complex systems.
- Application deadline: September 30, 2026. Ideal start: November 2026 (flexible).
- Mobility: Oslo (4 months), ENS Paris (1 week), Czech Academy (1 week) — all funded from travel budget.
- Supervision: Lorenzo Menichetti (main, LUKE), Valeria Vitelli (co, Oslo), Henri Pesonen (co, Tampere). Aki Vehtari (advisor, Aalto).
- Recruitment privacy notice must be in place before call opens (LUKE HR/DPO).
- Contingency: If no suitable PhD candidate within 6 months, hire postdoc (as specified in grant application).

**Announcement revision (2026-07-02):**
- Started from a Mistral-drafted announcement; fact-checked against `context/` and revised. Fixed a real LaTeX bug (literal Markdown `**...**` printing asterisks), added `textcomp`, added in-team applied mathematician **Maisa Damlatzhan** (was missing), softened superlatives. Recompiled cleanly.
- **Framing sharpened** (PI-endorsed direction): position the PhD as an *applied Bayesian / complex-systems modeling* post, not a conventional ecology PhD. Key move — reframe ecology for a hard-science audience as "one of the richest complex adaptive systems we know" (nonlinear, feedback-driven, partially observed, coupled enzyme→continent), i.e. a real-world application of complex-systems/dynamical-systems theory, **not descriptive biology**. Added a top-of-page italic pitch; replaced the intimidating "intersection of five fields" list with **"What you bring"** (stats/math, computation, physical reasoning = the actual gate) vs **"What you grow into"** (complex-systems ecology, microbial ecology, Earth-system/policy — explicitly *not prerequisites*, with domain support). Softened the microbial pillar to "processed sequencing/PLFA data, not the wet lab."
- Distribution note (not in doc): post on stats/physics/CS/scientific-computing boards, not only ecology lists.
- **HR portal fields drafted** (2026-07-02) — LUKE recruitment form needs two ≤1300-char boxes. Delivered as plain ASCII (portal-safe). Added "good written and spoken English" to requirements (flag: remove if LUKE handles language separately). Not saved to a file in that session.

**HR fields finalized (2026-08-03):**
- **Call is NOT yet out.** PI back from holiday; e-mail from **Heli** (LUKE HR/line manager) asking for exactly two blocks before the announcement can move forward: **"Job description"** and **"Our expectations of the applicant"**, ≤1300 characters each, and *only* that information.
- Reference posting Heli pointed to (format model): `valtiolle.fi/en/jobs/research-scientist-postdoc-tropical-ecology-23680/` — prose, second person, no bullets, ~150–200 words per block.
- **Written and saved** to `recruitment/hr-fields.md`: box 1 = **1289** chars, box 2 = **1295** chars, verified pure ASCII (no em dashes / accents / € / ° — portal-safe). Margins are thin (11 and 5 chars) — **re-count after any edit**; the PI's own first revision ran ~265 over on both boxes.
- **Framing revised by the PI (2026-08-03), superseding the 2026-07-02 wording** in the HR boxes: the position is now described as **"an applied ecological modelling PhD, strongly oriented towards Bayesian statistics, but those are just tools"** — i.e. ecology is named up front rather than the "not a conventional ecology PhD / complex-systems" pitch. The abstraction requirement is kept ("reason about ecological systems with a high capacity for abstraction"). Other PI additions kept: the **Q model** described explicitly (first-order, discrete pools → continuous thermodynamically grounded quality spectrum); **self-taught mathematicians explicitly welcome** ("formal training not required if the basics are sound"); the lower-level-language caveat (C++/Fortran carry extra debugging cost); soil science/microbial ecology "an asset but not necessary".
- **Career/network punch added** (PI request, 2026-08-03): the Bayesian environment is named — **Tampere, Oslo and Aalto** (Aalto = Vehtari's group) — plus the pitch that a PhD "on this border between statistics, computation and ecosystem science is fascinating in itself, and builds a rare profile opening careers in academia, climate risk and industry".
- NOTE: `phd-announcement.tex` still carries the older "not a conventional ecology PhD" framing. If the full announcement is published alongside the portal text, align it with the revised framing above.
- **Deliberately omitted** from both boxes: application deadline and start date (announcement still says 2026-09-30 / start Nov 2026, but the call has not opened as of 2026-08-03 — those dates are HR's to set and Heli did not ask for them). Raise separately with Heli.
- Recruitment folder committed to git for the first time this session; LaTeX aux/log artifacts gitignored (`**/descriptions/*.log`, `recruitment/*.log`; the earlier root-anchored `descriptions/*.log` pattern never matched `project_management/descriptions/`).

**Next steps:** Send the two boxes to Heli; ask her in the same reply to (a) set/confirm deadline + start date now that the original 2026-09-30 deadline is <8 weeks out and the call is unopened, and (b) confirm the recruitment privacy notice (open item #8). Update `recruitment/phd-announcement.tex` dates once HR fixes them. Update `m-phd` milestone in `plan/decode.yaml` once hire is confirmed.

**When building routines:** anchor WBS to the four phases in [[decode-work-plan-phases]]. Budget/resource data in [[decode-datasets-and-budget]]. R is the chosen language.
