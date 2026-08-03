---
name: decode-scientific-methodology
description: Core scientific methodology of DECODE — Q-model framework, Bayesian calibration, temperature sensitivity mechanisms, microbial integration
metadata:
  type: project
---

DECODE's scientific methodology. Part of [[decode-project-overview]] and [[decode-work-plan-phases]].

## The Critical Blind Spot

Earth System Models (ESMs) treat SOC decomposition temperature sensitivity as **constant**, but decades of evidence show this is false. This creates a fundamental problem: **models calibrated under current conditions cannot reliably predict future SOC dynamics when temperatures exceed their calibration range**, directly undermining EU climate mitigation strategies. European forest soils have absorbed 10% of anthropogenic emissions since 1990, yet their carbon sinks are rapidly declining — accurate predictions are essential.

## The Core Scientific Questions

DECODE addresses three interconnected questions:

1. **How does temperature sensitivity vary with substrate quality at field scales?** (Objective 1, Phase 1+2.1)
2. **How do microbial communities modulate temperature sensitivity across continental gradients?** (Objective 2, Phase 2.2)
3. **Can Bayesian inference integrate these mechanisms from laboratory to continental predictions?** (Objective 3, Phase 3)

## The Q-Model Framework (Thermodynamic Foundation)

DECODE uses the **continuous-quality (Q) model framework** (Bosatta & Ågren), mechanistically grounded in thermodynamic enzyme kinetics:

**u(q) = u₀ · e^(ΔG° / (RT · q))**

Where:
- u(q) = decomposer growth rate at quality q
- u₀ = baseline growth rate
- ΔG° = standard free energy change
- R = gas constant
- T = absolute temperature
- q = substrate quality (interpreted as molecular accessibility to decomposers)

**The key insight:** The **1/q term in the exponent** means **lower-quality substrates exhibit stronger temperature sensitivity**. This single continuous function elegantly replaces what conventional compartmental models (e.g., Yasso20) achieve only through multiple discrete pools with different activation energies — reducing model complexity without sacrificing realism, and providing **thermodynamic justification** absent in pool-based models.

### Quality as Continuous Spectrum

The Q model represents SOC as a **continuous distribution over quality** rather than discrete pools. This captures variable temperature sensitivity through a single mechanistically grounded relationship, avoiding arbitrary pool boundaries that create theoretical weaknesses and parameter identifiability challenges.

### Additional Scaling Factors

- **Soil texture:** Modulates decomposer access through reduced pore-space diffusion rates
- **Moisture effects:** Follow established response functions, adapted for continuous quality framework

## Sequential Bayesian Calibration

DECODE uses a **phased approach** where posteriors from each phase become priors for the next, **preserving full distributional information** (not just point estimates):

**Phase 1 → Phase 2.1 → Phase 2.2 → Phase 3**

Each phase constrains different model aspects:
- **Phase 2.1 (LTBF):** Isolates quality effects
- **Phase 2.2 (Holisoils/LUCAS):** Connects temporal dynamics with microbial data
- **Phase 3 (Continental):** Enables validation and upscaling

This sequential data assimilation approach carries information forward with control over each phase, enabling integration of mechanistic constraints from laboratory experiments with field observations and continental spatial patterns within a unified statistical framework.

## Two Complementary Models (Phase 2.2)

### Model A: Mechanistic Microbial-Driven

**E₀(q,M) = E₀(q) · f_M(M)**

- Directly links microbial attributes to temperature sensitivity
- **Microbial attributes:** bacterial richness, fungal biomass, fungi:bacteria ratio
- **Preliminary evidence:** From PI's Holisoils work, these variables explain **38% of temperature sensitivity variance** (cross-validated R²), **surpassing substrate quality indicators**
- Provides **explicit mechanism** for ecological controls on decomposition

### Model B: Biome-Stratified

- Links posteriors to spatial predictors (soil type, elevation, vegetation, climate, productivity)
- Tests whether ecological mechanisms can be captured **implicitly** at continental scale using environmental predictors as high-level proxies
- **Not parallel paths:** Model A provides mechanistic insights that directly inform Model B's construction
- Transforms Model B from purely statistical clustering to **mechanistically-justified upscaling framework**

Both models share the Q-model structure and Phase 2.1 priors. Model comparison uses **leave-one-out cross-validation + WAIC** to select optimal stratification granularity.

## Microbial Ecology Integration

DECODE bridges the **disciplinary disconnect** between biogeochemistry (treats decomposition as abiotic chemical property) and microbial ecology:

- **Microbial communities govern** temperature sensitivity of SOC decomposition
- Yet **field-scale models ignore** these ecological controls
- Microbial communities explain considerable proportion of observed variation in soil functioning
- **Land use changes** (climate or society-driven) will alter communities with consequences for carbon cycling that current models cannot predict

### Bioinformatics Pipeline

Microbial data analysis (Czech Academy visit, Phase 2.2):
- **Taxonomic assignment & quality control:** Raw sequencing (16S rRNA, ITS, functional metagenomes) → DADA2/QIIME2 pipelines
- **Link composition to functional traits:** Identify cellulolytic bacteria and fungal guilds — translating molecular data into predictors for temperature sensitivity
- **Ecologically relevant diversity metrics:** Select and validate metrics beyond Shannon/Simpson that predict temperature sensitivity
- **Interpret multivariate patterns:** Determine which community attributes (richness, biomass, fungi:bacteria ratio) best predict sensitivity using redundancy analysis and compositional regression

## Bayesian Hierarchical Modeling

- Parameters vary at **multiple levels**: plots, sites, biomes
- Estimates for individual locations **benefit from information across entire dataset**
- Different parameters assigned to different hierarchical levels, optimizing balance between local specificity and global constraints
- **Alternative stratifications** compared using leave-one-out cross-validation with WAIC
- Detects overfitting and identifies optimal stratification structure for downstream upscaling

## Uncertainty Quantification

DECODE explicitly quantifies **two types of uncertainty** in continental predictions:

1. **Epistemic uncertainty:** From Bayesian posterior distributions (Monte Carlo ensemble sampling) — reflects calibration error
2. **Structural inadequacy:** Quantified from Phase 2 leave-one-out cross-validation — reflects model limitations

**Pixel-level uncertainty bands** in the final vulnerability maps will reflect combined calibration, stratification, and measurement error.

## Continental Upscaling Framework

Four-stage process:

1. **Clustering:** Calibration sites cluster by environmental covariates (soil type, elevation, climate, vegetation, productivity) using hierarchical clustering; optimal cluster number selected via cross-validation
2. **Posterior pooling:** Posteriors within each cluster pool into aggregated ensembles
3. **Pixel assignment:** Each pixel assigns to nearest cluster and inherits that posterior (pixels near cluster boundaries sample from multiple posteriors weighted by proximity)
4. **Bayesian updating:** LUCAS and ICP Level II SOC measurements refine cluster posteriors through Bayesian updating
   - LUCAS provides dense spatial coverage
   - ICP contributes decades of standardized measurements

**Drivers:** EU carbon input maps (NextGenCarbon HE project: Copernicus High Resolution Vegetation Phenology and Productivity at 10m resolution) + climate scenarios (+2°C warming), calibrated to ICP litterfall measurements and interpolated via remote-sensed productivity patterns.

## Breakthrough Potential

Success can trigger **two groundbreaking advances** in SOC models:

1. **Parsimonious quality-based models with ecological integration outperform complex microbial-explicit approaches**
2. **Microbial communities predictably govern temperature sensitivity at continental scales**, transforming soil ecology from peripheral observation to **essential climate prediction**

This would reveal systematic ESM errors and prove field-scale Bayesian inference can upscale lab insights continentally. Even **negative results** quantify where ecological complexity matters for carbon predictions.

## Computational Infrastructure

- **CSC Roihu:** High-performance computing for parallelized Bayesian calibrations (Finland's national supercomputer, successor to Puhti and Mahti)
- **CSC Allas:** Project data storage (10 TB free quota; verify on Roihu)
- **IDA:** Staging for dataset organization
- **Fairdata PAS/DPS:** Long-term preservation (decades-century, free for LUKE under Ministry of Education agreement)
- **GitHub:** Code development with version control
- **Zenodo:** DOI-minted releases

## Validation Approach

- **Automated validation on Roihu** for input datasets
- **Leave-one-out cross-validation** for model selection
- **Map validation against field observations** for final outputs
- **Independent validation** using Swedish and Finnish NFI datasets (~2,500 combined points)
