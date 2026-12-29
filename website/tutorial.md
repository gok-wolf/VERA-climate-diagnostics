---
title: "Core VERA Tutorial"
subtitle: "A step-by-step worked example using Krüper's nuthatch (Sitta krueperi)"
description: "Prepare occurrences, run Core VERA, and read magnitude, restrictor identity, direction and resolution maps."
image: figures/vera-brand-banner.png
toc: true
toc-depth: 3
page-layout: full
title-block-banner: true
lightbox: true
---

**Variable Ecological Restriction Analysis (VERA)** maps how strongly local climate departs from a species' occupied records. Using only occurrence coordinates and climate rasters, Core VERA answers four practical questions at every pixel:

1. **Magnitude** — How far do local conditions depart from the species' occupied climate?
2. **Identity** — Which single predictor leads that departure?
3. **Direction** — Is that predictor higher (**TooHigh**) or lower (**TooLow**) than the occurrence mean?
4. **Resolution** — Is there a single clear leader, or do multiple predictors tie at the score cap?

> **Interpretive boundary:** VERA maps climatic departure from an empirical occurrence reference. It does **not** estimate occurrence probability, habitat suitability, physiological tolerance or causal range limits.

![VERA — Variable Ecological Restriction Analysis.](figures/vera-brand-banner.png){fig-alt="VERA project banner." fig-align="center" width="65%"}

---

## Run Core VERA on your own species in 5 minutes

You can adapt this tutorial to any species with three simple ingredients:

1. **An occurrence CSV** with at least `longitude` and `latitude` columns (WGS84, decimal degrees) and at least **20 complete-case records**.
2. **Aligned climate rasters** — either the **19 WorldClim bioclimatic GeoTIFFs** (`Bio1`–`Bio19`) or the **36-predictor stack** (19 WorldClim + 17 ENVIREM GeoTIFFs).
3. **A single-species driver script** — open `03_core_vera_single_species_no_shape.R` (19 predictors) or `04_core_vera_single_species_36_no_shape.R` (36 predictors), edit the input/output paths at the top, and run it in R (`terra` and `dplyr` packages required). To clip the rasters to a study-area polygon, use `05_core_vera_single_species.R` or `06_core_vera_single_species_36.R` and set `shape_file`.

The rest of this tutorial walks through a complete worked example for *Sitta krueperi* (Krüper's Nuthatch) so you can see every step and learn how to read the resulting maps.

---

## Before any code runs: why occurrence quality matters

Because Core VERA estimates its reference directly from your retained occurrence records—without fitting a regression or machine-learning model—each predictor's calibration rests on three numbers:

- **μ** — the occurrence mean (reference centre)
- **σ_L** — the lower-tail directional breadth (spread below μ)
- **σ_U** — the upper-tail directional breadth (spread above μ)

An erroneous coordinate or heavily clustered sampling effort shifts **μ** and stretches **σ_L** or **σ_U**, changing scores across the entire map. Before running Core VERA, always check your coordinates, thin duplicate records within the same grid cell, and screen obvious spatial outliers.

---

## Stage 1 — Preparing the climate predictors

Core VERA supports two predefined profiles:

- **19 predictors:** standard WorldClim v2.1 bioclimatic variables (`Bio1`–`Bio19`).
- **36 predictors:** `Bio1`–`Bio19` plus 17 continuous ENVIREM variables generated from monthly precipitation and temperature rasters with `01_envirem_generation.R` (the discrete count `monthCountByTemp10` is excluded).

All rasters must share the exact same CRS, pixel size, extent and grid alignment.

![Predictor inventory for the 36-variable VERA profile: 19 WorldClim bioclimatic variables and 17 retained ENVIREM variables.](figures/vera-predictor-inventory.png){fig-alt="Table listing the 19 WorldClim and 17 ENVIREM variables used in the 36-predictor VERA profile." fig-align="center" width="100%"}

---

## Stage 2 — Cleaning the occurrence records

`02_occurrence_preparation.R` prepares the cleaned occurrence CSV in three transparent steps:

1. **Domain cleaning** — Drops any point falling outside valid raster cells (e.g. sea or `NA` pixels).
2. **Pixel-level thinning** — Keeps at most **one occurrence per raster cell** so densely sampled sites do not receive extra weight.
3. **Geographic-isolation screen** — Optionally flags and removes the most spatially distant records (e.g. top 3% by geographic Mahalanobis distance) when provenance is uncertain.

> **Keep an audit trail:** Record how many points remain after each step so readers know how your empirical reference was built.

![Records of Krüper's nuthatch kept after cleaning.](figures/occurrence_map.png){fig-alt="Map of Türkiye with dots showing the retained Sitta krueperi records." fig-align="center" width="85%"}

**In plain words:** every dot is a place where the bird was recorded and kept after cleaning. These dots are all VERA knows about the species. It reads the climate at each dot, works out what is usual for the bird, and then measures how far every other pixel is from that.

The larger, darker dots are the 10% of records with the highest Mean VRS: the bird was found there, but in a climate that is less typical for it. The colours are for display only; every record counts equally.
---

## Stage 3 — Running Core VERA

Open the single-species driver for your chosen profile:

- `scripts/03_core_vera_single_species_no_shape.R` (19 predictors)
- `scripts/04_core_vera_single_species_36_no_shape.R` (36 predictors)

The Türkiye rasters are already clipped, so this example needs no polygon mask. To clip the rasters to a study-area polygon, use `05_core_vera_single_species.R` or `06_core_vera_single_species_36.R` and set `shape_file`.

All four drivers call the same frozen attribution engine (`core_vera_attribution_module.R`) and canonical predictor dictionary (`canonical_predictor_dictionary.csv`) with fixed defaults ($n_{\min} = 5$, $k = 10$, cap $C = 16$, tolerance $\tau = 10^{-12}$, minimum valid fraction $0.50$).

Each run writes into a **fresh, empty directory** and produces:

- **17 Core GeoTIFF rasters** under `rasters/core/`
- **10 Core CSV tables** under `csvs/core/`
- **`{prefix}_sessionInfo.txt`** and **`{prefix}_RUN_COMPLETE.txt`**

To generate ready-to-view PNG maps and top-12 predictor legends without touching any analytical output, run `scripts/core_vera_render.R` on the completed folder.

---

## Stage 4 — Reading the Core VERA figures

The four figures below walk through the Core VERA outputs for *Sitta krueperi*: departure magnitude and runner-up proximity (`Figure_1.png`), unique restrictor identities (`Figure_2.png`), and tie multiplicity (`Figure_3.png`).

### 1. Magnitude, cap status and runner-up proximity

![Core VERA magnitude, VPI, cap status and runner-up proximity surfaces for Sitta krueperi.](figures/Figure_1.png){fig-alt="Six maps of Türkiye showing Mean VRS, Maximum VRS, Variable Proximity Index, VRS Cap Status, and Primary and Secondary Runner-Up Proximity."}

Read these six panels together:

- **(a) Mean VRS & (b) Maximum VRS** — Average departure across valid predictors versus the strongest single-predictor score ($L_1$, capped at $C = 16$).
- **(c) Variable Proximity Index (VPI)** — $1 / (1 + \overline{\mathrm{VRS}})$; higher values indicate closer climatic proximity to the occurrence reference (not higher habitat suitability).
- **(d) VRS Cap Status** — Separates `Below-cap` pixels from `Sole-cap` (one predictor at 16) and `Multi-cap unresolved` (eastern high-departure zones where multiple predictors simultaneously hit the cap).
- **(e) Primary & (f) Secondary Runner-Up Proximity** — Shows how closely the next distinct score level trails the leader ($100 \times L_2 / L_1$ and $100 \times L_3 / L_2$).

### 2. Unique restrictor identities

![Unique Primary, Secondary, TooHigh and TooLow restrictor identities for Sitta krueperi.](figures/Figure_2.png){fig-alt="Four maps of Türkiye with top-12 predictor legends for Primary, Secondary, TooHigh and TooLow Restrictors."}

Core VERA maps a predictor identity **only** where a single predictor uniquely holds the leading score:

- **(a) Primary Restrictor & (b) Secondary Restrictor** — Leading ($L_1$) and second-ranked ($L_2$) unique predictors across the landscape (with top-12 conditional shares in the colour keys). Notice how eastern `Multi-cap unresolved` pixels remain blank (`NA`) in Primary Restrictor rather than being assigned an arbitrary tie-breaker.
- **(c) TooHigh & (d) TooLow Restrictors** — Unique leading predictor above ($\mu_i$ exceeded) or below ($\mu_i$ undershot) the occurrence mean, respectively.

### 3. Primary and Secondary multiplicity

![Primary (L1) and Secondary (L2) equality-group sizes showing where identities are unique or tied.](figures/Figure_3.png){fig-alt="Two maps of Türkiye showing L1 equality-group size on positive Core-signal support and L2 equality-group size where Primary is unique."}

Multiplicity maps explain *why* blank (`NA`) areas appear in Figure 2:

- **(a) $L_1$ equality-group size** — `1` marks pixels with a single unique Primary Restrictor; `2` to `5+` mark eastern areas where two or more predictors tie for the maximum score.
- **(b) $L_2$ equality-group size** — Evaluated only where Primary is unique (`1 = unique`, `0 = no L2`, `2+ = unresolved`, `NA = unavailable` where Primary itself is tied).

### 4. One clear leader, or a tie?

![Primary and Secondary resolution, and TooHigh and TooLow multiplicity, for Sitta krueperi.](figures/Figure_4.png){fig-alt="Four maps of Türkiye showing where the Primary and Secondary identities are unique or tied, and how many predictors share the TooHigh and TooLow maximum."}

**In plain words:** imagine a race at every pixel. The predictors are the runners, and the one that departs most from the species' usual climate finishes first.

- **(a) Primary Resolution** — Is there one clear winner? `Unique` means yes. `Co-dominant` means two or more predictors finished level, so VERA names none of them.
- **(b) Secondary Resolution** — Is there one clear runner-up? VERA asks this only where there is a clear winner; elsewhere the map shows `Primary unresolved`.
- **(c) TooHigh multiplicity** — The same race, but only among predictors that are *higher* than usual for the species. `1` is a single leader, `2` to `5+` is a tie, and `0` means that nothing is higher than usual.
- **(d) TooLow multiplicity** — The same race among predictors that are *lower* than usual.

**Look at the east:** the TooHigh map in Figure 2 is mostly blank there because several predictors tie, not because the climate is typical for the species. The TooLow map still shows a single leader.
---

## Next steps

- Check the **[Output guide](outputs.md)** for the full list of all 17 Core rasters, 10 CSVs and answers to common questions.
- Check **[Reproducibility](reproducibility.md)** for frozen defaults, MD5 verification and archiving rules.