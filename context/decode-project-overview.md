---
name: decode-project-overview
description: Core facts about the funded DECODE research grant — scope, funding, timeline, objectives
metadata:
  type: project
---

**DECODE** = "Decoding Ecosystem Carbon and Organic Matter Dynamics as an Ecosystem property". Funded grant, Research Council of Finland, 2026 Academy Project Funding (application 374952, submitted 2025-11-12). PI: Lorenzo Menichetti (LUKE). See [[decode-pi-and-team]] and [[decode-work-plan-phases]].

**Funding decision:** 2026-06-10. (Full DMP due to RCF's online system within 8 weeks, ~2026-08-05, as a precondition for the first payment. Project start may be deferred from the nominal date below — to be confirmed with LUKE grants office.)
**Funding period:** 2026-09-01 to 2030-08-31 (48 months).
**Budget:** Overall cost 761,000 €; RCF funding applied 532,700 € (70%); own-organisation co-funding 228,300 € (30%).
**Host:** Natural Resources Institute Finland (LUKE), Helsinki.

**Scientific aim:** Quantify how temperature sensitivity of soil organic carbon (SOC) decomposition varies with organic matter quality and microbial community composition, from field sites to continental EU predictions, with full Bayesian uncertainty. Addresses critical blind spot in Earth System Models (ESMs) that treat temperature sensitivity as constant — a flaw that undermines EU climate mitigation strategies, as models calibrated under current conditions cannot reliably predict future SOC dynamics when temperatures exceed their calibration range.

European forest soils have absorbed 10% of anthropogenic emissions since 1990, yet their carbon sinks are rapidly declining. DECODE bridges soil biogeochemistry and microbial ecology into an operational prediction framework.

**Core scientific insight:** ESMs assume constant temperature sensitivity, but decades of evidence show SOC decomposition temperature sensitivity is **dynamic** — it varies with substrate quality (thermodynamic controls) and microbial community composition (ecological controls). The project tests three interconnected questions: (1) How does temperature sensitivity vary with substrate quality at field scales? (2) How do microbial communities modulate temperature sensitivity across continental gradients? (3) Can Bayesian inference integrate these mechanisms from laboratory to continental predictions?

**Three objectives:**
1. **Isolate quality–temperature coupling** using the long-term bare fallow (LTBF) network (5 sites, 42–84 years, extreme quality gradients): Establish baseline relationships between organic matter quality and decomposition temperature sensitivity (Objective 1 → Phase 1+2.1).
2. **Integrate microbial ecology into decomposition kinetics** using Holisoils (17 sites, 48,000 respiration measurements + microbial sequencing/PLFA) and LUCAS (885 points, biodiversity data), validated by Swedish/Finnish NFI: Quantify how microbial communities modulate temperature sensitivity at continental scales (Objective 2 → Phase 2.2). Preliminary results show microbial variables (bacterial richness, fungal biomass, fungi:bacteria ratio) explain **38% of temperature sensitivity variance** (cross-validated R²), surpassing substrate quality indicators.
3. **Deliver operational vulnerability predictions** by continental upscaling and Bayesian recalibration on ICP Forests and LUCAS: Generate EU-scale probabilistic SOC vulnerability maps at 100 m resolution under +2°C warming with full uncertainty quantification (Objective 3 → Phase 3).

**Core method:** Continuous-quality (Q) model framework (thermodynamic, Bosatta & Ågren), where decomposition follows enzyme kinetics: **u(q) = u₀ · e^(ΔG°/(RT·q))**. The 1/q term in the exponent means **lower-quality substrates exhibit stronger temperature sensitivity** — a single continuous function elegantly replacing discrete compartment approaches. Sequential Bayesian calibration where each phase's posteriors become the next phase's priors. Computing on CSC Roihu/Allas.

Two complementary models in Phase 2.2:
- **Model A (Mechanistic microbial-driven):** E₀(q,M) = E₀(q) · f_M(M) — directly links microbial attributes to temperature sensitivity
- **Model B (Biome-stratified):** Links posteriors to spatial predictors (soil type, climate, vegetation, productivity), testing whether ecological mechanisms can be captured implicitly at continental scale

**Final deliverables:**
- EU-scale probabilistic SOC vulnerability map at 100 m resolution under +2°C warming with pixel-level uncertainty
- Policy integration package for JRC/ESDAC suitable for UNFCCC LULUCF reporting
- Open-access code and data (GitHub/Zenodo with CSC long-term storage)
- Four peer-reviewed publications: (1) Variable temperature sensitivity, (2) Microbial controls, (3) Bridging scales methodology, (4) Continental vulnerability

**Scientific significance:** Could reveal ESMs systematically misestimate warming-induced carbon losses, triggering EU and UNFCCC-scale recalibration. Bridges persistent lab-to-field gap by showing how mechanistic theory integrates with observational data across scales.

Original application PDF: `Project_documentation/Submitted_grant/application_374952_complete.pdf`.

Original application PDF: `Project_documentation/Submitted_grant/application_374952_complete.pdf`.
