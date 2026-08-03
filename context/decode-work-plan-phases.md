---
name: decode-work-plan-phases
description: DECODE three-phase work plan with month ranges, deliverables, and datasets per phase
metadata:
  type: project
---

DECODE work plan (months counted from 2026-09; Month 1 = Sep 2026). Phases overlap to enable parallel work. Uses **sequential Bayesian calibration** where posteriors from each phase become priors for the next, preserving full distributional information. Part of [[decode-project-overview]].

**Phase 0 (Months 1–4): Initiation & Mobilization.** PhD recruitment & hiring; project kick-off & onboarding; DMP completion; secure data-access agreements (Holisoils, LUCAS, LTBF/ENS, SE+FI NFI); CSC compute setup (project allocation, accounts, storage); financial/admin setup. Gates Phase 1 start. Deliverables: PhD researcher hired; DMP submitted to RCF; CSC environment operational; core data access secured.

**Phase 1 (Months 5–10, compressed from original 10 months): Model Development.** Implement Q model framework with thermodynamic temperature dependence: **u(q) = u₀ · e^(ΔG°/(RT·q))**, where the 1/q exponent means lower-quality substrates exhibit stronger temperature sensitivity. Add soil texture scaling (reduced pore-space diffusion rates) and moisture effects (established response functions adapted for continuous quality framework). Develop theoretical framework for microbial community effects on decomposition with multiple approaches for testing in Phase 2.2. Modify model for scalable implementation at daily/annual time steps. Establish Bayesian calibration infrastructure on CSC Roihu/Allas (MCMC sampling, hierarchical structures). Deliverable: Functional model implementation with documented code and parameter framework.

**Phase 2.1 (Months 11–19): LTBF Calibration.** Calibrate Q model on 5 LTBF sites (42–84 years, respiration + SOC time series, extreme organic matter quality gradients) to **isolate how temperature sensitivity changes as quality evolves** under field conditions. LTBF represents unique scientific resource: multi-decadal experiments with minimal disturbance testing SOC decomposition theory under extreme quality gradients. Deliverables: (1) Model with recalibrated quality-dependent temperature sensitivity; (2) Posterior distributions across LTBF sites; (3) Publication 1 on quality-dependent decomposition kinetics.

**Phase 2.2 (Months 20–36): Hierarchical Calibration & Model Comparison.** Calibrate on Holisoils (17 sites, 48,000 respiration measurements + microbial sequencing/PLFA) and LUCAS (885 points, bacterial+fungal composition) using Phase 2.1 posteriors as priors. Two **critically-linked** models:
- **Model A (Mechanistic microbial-driven):** **E₀(q,M) = E₀(q) · f_M(M)** — directly links microbial attributes (bacterial richness, fungal biomass, fungi:bacteria ratio) to temperature sensitivity. Preliminary results from PI's Holisoils work show microbial variables explain **38% of temperature sensitivity variance** (cross-validated R²), surpassing substrate quality indicators.
- **Model B (Biome-stratified):** Links posteriors to spatial predictors (soil type, elevation, vegetation, climate, productivity) to identify combinations explaining posterior variation, enabling continental upscaling. Model B transforms from purely statistical clustering to mechanistically-justified framework through insights from Model A.

Both models share Q model structure and Phase 2.1 priors. Use **leave-one-out cross-validation + WAIC** to select optimal stratification granularity. Refine against Swedish and Finnish NFI (~2,500 combined points) for independent validation. Deliverables: (1) Mechanistic microbial-driven model with Publication 2; (2) Biome-stratified posteriors with Publication 3; (3) Comparative analysis demonstrating model trade-offs and selection rationale.

**Phase 3 (Months 37–48): Continental Upscaling & Vulnerability Mapping.** Apply biome-stratified posteriors across EU forest soils using spatial predictors. Drive Q model with EU carbon-input maps (NextGenCarbon HE project: Copernicus High Resolution Vegetation Phenology and Productivity at 10m resolution) + climate scenarios (+2°C warming) within Bayesian framework. Refine with LUCAS and ICP Level II SOC measurements (639 plots, 42 countries, multi-decadal coverage). Uncertainty quantification integrates: (1) **Epistemic uncertainty** from Bayesian posterior distributions (Monte Carlo ensemble sampling); (2) **Structural inadequacy** quantified from Phase 2 leave-one-out cross-validation. Deliverables: (1) EU-scale probabilistic SOC vulnerability map at 100 m resolution with pixel-level uncertainty bands; (2) Policy integration package for JRC European Soil Data Centre suitable for UNFCCC LULUCF reporting; (3) Publication 4 and final PhD thesis chapter synthesizing all results with decomposed uncertainty sources.

**Dissemination timeline:** Conferences from Y2 (EGU, AGU, etc., PhD presents 3+ times); first publications Y3; final publications/data Y4; policy engagement intensifies Y3–4 (briefs for EEA, ministries, forest agencies; presentations at forest policy forums).

**Mobility (critical for PhD training):**
- **PhD student:** Oslo (4 months total: 1 month Y2 for hierarchical modeling, 3 months Y3 for upscaling); ENS Paris (1 week Y2 for LTBF data interpretation); Czech Academy (1 week Y3 for bioinformatics/microbial analysis)
- **PI:** Stockholm Univ. (1 week Y1 for framework benchmarking); SLU Uppsala (1-2 weeks Y1 for Q-model implementation); JRC Ispra (3-4 days/year Y2-4 for policy coordination)
