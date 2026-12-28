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
3. **A single-species driver script** — open `core_vera_single_species.R` (19 predictors) or `core_vera_single_species_36.R` (36 predictors), edit the input/output paths at the top, and run it in R (`terra` and `dplyr` packages required).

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

---

## Stage 3 — Running Core VERA

Open the single-species driver for your chosen profile:

- `scripts/core_vera_single_species.R` (19 predictors)
- `scripts/core_vera_single_species_36.R` (36 predictors)

Both scripts call the same frozen attribution engine (`core_vera_attribution_module.R`) and canonical predictor dictionary (`canonical_predictor_dictionary.csv`) with fixed defaults ($n_{\min} = 5$, $k = 10$, cap $C = 16$, tolerance $\tau = 10^{-12}$, minimum valid fraction $0.50$).

Each run writes into a **fresh, empty directory** and produces:

- **17 Core GeoTIFF rasters** under `rasters/core/`
- **10 Core CSV tables** under `csvs/core/`
- **`{prefix}_sessionInfo.txt`** and **`{prefix}_RUN_COMPLETE.txt`**

To generate ready-to-view PNG maps and top-12 predictor legends without touching any analytical output, run `scripts/core_vera_render.R` on the completed folder.

---

## Stage 4 — Reading the Core VERA figures

The three figures below walk through the Core VERA outputs for *Sitta krueperi*: departure magnitude and runner-up proximity (`Figure_1.png`), unique restrictor identities (`Figure_2.png`), and tie multiplicity (`Figure_3.png`).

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

### 1. Asymmetric calibration and capped scores

![Conceptual illustration of asymmetric occupied climatic breadth and capped VRS transformation.](figures/Figure_1.png){fig-alt="Panel (a) shows occurrence and domain distributions around the mean with asymmetric lower and upper breadths; Panel (b) shows the resulting capped squared VRS curve."}

Panel (a) compares values at retained occurrences (blue) against the surrounding landscape (pale yellow) around the occurrence mean $\mu$. Because the lower tail ($\widetilde{\sigma}_L$) and upper tail ($\widetilde{\sigma}_U$) can have different widths, Panel (b) scales departures differently on each side of $\mu$ and caps each predictor's squared score at **$C = 16$** (four directional breadths) so extreme values do not overwhelm the rest of the predictors.

### 2. Magnitude, cap status and runner-up proximity

![Core VERA magnitude, cap status and runner-up proximity surfaces.](figures/Figure_2.png){fig-alt="Maps of mean VRS, maximum VRS, VPI, cap status, and Primary and Secondary runner-up proximity."}

Read these continuous and status maps together:

- **Mean VRS** — Average departure across all valid predictors at each pixel.
- **Maximum VRS** — Strongest single-predictor score ($L_1$).
- **VPI** — Variable Proximity Index, $1 / (1 + \overline{\mathrm{VRS}})$; values closer to 1 mean climate is closer to the occurrence reference (not higher habitat suitability).
- **Cap status** — Distinguishes `below_cap`, `sole_cap` (one predictor at 16) and `multi_cap_unresolved` (multiple predictors tied at 16).
- **Primary & Secondary runner-up proximity** — Shows how closely the next distinct score trails behind the leader ($100 \times L_2 / L_1$ and $100 \times L_3 / L_2$).

### 3. Unique restrictor identities and resolution

![Unique Primary, Secondary, TooHigh and TooLow restrictor identities and resolution classes.](figures/Figure_3.png){fig-alt="Maps of uniquely resolved Primary, Secondary, TooHigh and TooLow restrictors alongside Primary and Secondary resolution status."}

Core VERA never breaks ties arbitrarily:

- **Primary & Secondary Restrictors** are mapped **only** where a single predictor uniquely holds the highest ($L_1$) or second-highest ($L_2$) distinct score.
- **Resolution maps** show explicitly where identities are `unique`, `co_dominant` (tied) or `no_signal`.
- **TooHigh & TooLow Restrictors** identify the unique leader above and below the occurrence mean, respectively.

### 4. Directional resolution and composition

![Directional multiplicity and area composition of TooHigh and TooLow restrictors.](figures/Figure_4.png){fig-alt="Maps of TooHigh and TooLow multiplicity alongside top-predictor shares and directional asymmetry."}

Directional multiplicity maps distinguish `0` (no positive signal in that direction), `1` (unique directional leader) and `> 1` (unresolved tie). Comparing the area where TooHigh is unique against the area where TooLow is unique reveals whether departures above or below the species' occurrence mean are more often uniquely resolved across the landscape.

---

## Next steps

- Check the **[Output guide](outputs.md)** for the full list of all 17 Core rasters, 10 CSVs and answers to common questions.
- Check **[Reproducibility](reproducibility.md)** for frozen defaults, MD5 verification and archiving rules.