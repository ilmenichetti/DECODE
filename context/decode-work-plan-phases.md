---
name: decode-work-plan-phases
description: DECODE three-phase work plan with month ranges, deliverables, and datasets per phase
metadata:
  type: project
---

DECODE work plan (months counted from 2026-09; Month 1 = Sep 2026). Phases overlap to enable parallel work. Part of [[decode-project-overview]].

**Phase 1 (Months 1–10): Model Development.** Implement Q model with temperature, soil texture, moisture scaling; develop microbial-effects framework; modify for scalable daily/annual time steps; set up Bayesian calibration infra on CSC. Deliverable: functional model implementation with documented code + parameter framework.

**Phase 2.1 (Months 10–19): LTBF Calibration.** Calibrate Q model on 5 LTBF sites (respiration + SOC time series, extreme OM quality gradients) to isolate how temperature sensitivity changes as quality evolves. Deliverables: recalibrated quality-dependent temperature sensitivity model; posteriors across LTBF sites; Publication 1.

**Phase 2.2 (Months 19–36): Hierarchical Calibration & Model Comparison.** Calibrate on Holisoils + LUCAS using Phase 2.1 posteriors as priors. Two critically-linked models:
- Model A (mechanistic microbial-driven): links microbial attributes (bacterial richness, fungal biomass, fungi:bacteria ratio) to temperature sensitivity via E0(q,M)=E0(q)·fM(M). Preliminary: microbial vars explain 38% of variance.
- Model B (biome-stratified): links posteriors to spatial predictors for upscaling.
LOO cross-validation + WAIC to select stratification granularity. Refine against Swedish/Finnish NFI. Deliverables: both models; Publications 2 & 3; comparative analysis.

**Phase 3 (Months 36–48): Continental Upscaling & Vulnerability Mapping.** Drive Q model with EU carbon-input maps + climate scenarios (+2°C), refined with LUCAS and ICP Level II, generate probabilistic vulnerability maps. Deliverables: EU SOC vulnerability map (100 m, pixel-level uncertainty); JRC/ESDAC policy integration package; Publication 4 + final PhD thesis chapter.

**Dissemination timeline:** Conferences from Y2; first publications Y3; final publications/data Y4; policy engagement intensifies Y3–4.
