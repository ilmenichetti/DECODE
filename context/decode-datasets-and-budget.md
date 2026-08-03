---
name: decode-datasets-and-budget
description: DECODE datasets (access status) and annual budget breakdown
metadata:
  type: project
---

DECODE datasets and budget. Part of [[decode-project-overview]]; phase usage in [[decode-work-plan-phases]].

**Datasets (Input):**

| Dataset | Sites/Points | Coverage | Data Type | Access | Phase Usage |
|---------|--------------|----------|-----------|--------|-------------|
| **LTBF** | 5 sites | 42–84 yr | Respiration + SOC time series, extreme OM quality gradients | Authorized via Pierre Barré (ENS). Isotopes restricted. | Phase 2.1 |
| **Holisoils** | 17 EU forest sites (+1 Uruguay) | 2022–2025 high-res | ~48,000 respiration measurements + microbial sequencing/PLFA | LUKE coordinator; PI personally involved; public release Nov 2026 | Phase 2.2 |
| **ICP Forests Level II** | 639 plots, 42 countries | 1985–present | Multi-decadal soil characterization, meteorology, litterfall, soil solution chemistry | Upon request (LUKE has access procedure) | Phase 2.2 validation, Phase 3 |
| **LUCAS** | 885 points | 2015/2018/2022 | Bacterial+fungal composition, eukaryotic diversity, PLFA biomass, functional metagenomes | Public (ESDAC) | Phase 2.2, Phase 3 |
| **Swedish NFI** | ~2000 points | Annual 1983–present | Forest soil points | Fee-based via SLU (~€2500–4000 budgeted) | Phase 2.2 validation |
| **Finnish NFI** | ~520 points | 2006 & 2022–23 | Forest soil points | Available via LUKE | Phase 2.2 validation |
| **NextGenC C-inputs** | EU-wide | Due end 2026 | Carbon-input maps from Copernicus HR Vegetation Phenology and Productivity (10m resolution) + European Forest Disturbance Atlas | LUKE-internal | Phase 3 |

**Risk:** If NextGenC delayed past Phase 3, fall back to MODIS NPP / ESDAC lower-res maps. 2–3 year buffer exists.

**Data outputs:**
- **Model code:** ~10 GB (R, documented, version-controlled)
- **Posterior distributions:** ~200 GB (HDF5/NetCDF, full MCMC samples preserved)
- **Vulnerability maps:** ~50 GB (GeoTIFF, 100m resolution, pixel-level uncertainty)
- **Total storage needed:** ~260 GB (well within CSC Allas 10 TB free quota; verify on Roihu)

**Storage & Archiving:**
- **Active computation:** CSC Roihu (successor to Puhti) + Allas for project data
- **Staging:** IDA for dataset organization
- **Long-term preservation:** Fairdata PAS/DPS (decades-century preservation, free for LUKE under Ministry of Education agreement)
- **Code:** GitHub (development) + Zenodo (DOI, release versions)
- **Outputs:** CC BY 4.0 license; archived via Fairdata (Qvain→Etsin, DOI)
- **Ownership:** LUKE owns results (own/co-funded projects) and grants open licences; partners cannot block publication

**Data management plan:** Full operational DMP at `project_management/descriptions/dmp.tex` → `dmp.pdf` (RCF 6-question template). Internal data/compute tools+workflow guide at `descriptions/data-infrastructure.tex` (TikZ workflow schema included).

**Data management plan:** full operational DMP at `project_management/descriptions/dmp.tex` → `dmp.pdf` (RCF 6-question template). Internal data/compute tools+workflow guide at `descriptions/data-infrastructure.tex`. See status in [[decode-management-approach]].

**Budget by year (total project cost, €):** 2026: 58,497 | 2027: 193,986 | 2028: 200,462 | 2029: 194,024 | 2030: 114,031 | **Total 761,000**.
RCF contribution 70%; own org 30%.

**Salaries total 674,000 €** (incl. 52% indirect employee + 93% overheads). PhD student salary 145,720; Researcher 53,358; PI 30,674.
**Other costs total 87,000 €:** Equipment 6,000 (consumables ~2000/yr); Services 16,000 (data extraction/digital); Travel 65,000 (mobility-heavy, PhD long visits + in-person meetings).
