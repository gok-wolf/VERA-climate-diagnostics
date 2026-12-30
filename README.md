# VERA: Variable Ecological Restriction Analysis

**Variable Ecological Restriction Analysis (VERA)** is an occurrence-calibrated diagnostic tool that maps how strongly local climate departs from a species' occupied reference. Using only occurrence records and gridded climate predictors, Core VERA answers four separate questions at every pixel:

1. **Magnitude** — How strongly do local conditions depart from the species' occupied climatic reference (`mean_vrs`, `max_vrs`, `vpi`)?
2. **Identity** — Which predictor carries the leading signal (`primary_unique_restrictor`, `secondary_unique_restrictor`)?
3. **Direction** — Does the departure lie above (**TooHigh**) or below (**TooLow**) the occurrence mean?
4. **Resolution** — Is that leading predictor uniquely resolved, or do multiple predictors tie at the score cap (`primary_resolution`, `cap_status`)?

> **Interpretive boundary:** VERA maps empirical climatic departure from an occurrence-derived reference. It does **not** estimate occurrence probability, habitat suitability, physiological tolerance, demographic performance or causal range limits.

---

## Documentation & tutorial website

| Resource | Link |
|:---------|:-----|
| **Documentation home** | [Open the VERA website](https://gok-wolf.github.io/VERA-climate-diagnostics/) |
| **Illustrated tutorial (*Sitta krueperi*)** | [Open the Core VERA tutorial](https://gok-wolf.github.io/VERA-climate-diagnostics/tutorial.html) |
| **Workflow** (every step, with the formulas) | [Open the Workflow page](https://gok-wolf.github.io/VERA-climate-diagnostics/workflow.html) |
| **Output guide** (17 maps and 10 tables) | [Open the Output guide](https://gok-wolf.github.io/VERA-climate-diagnostics/outputs.html) |
| **Reproducibility** (fixed settings, checksums, sharing a run) | [Open the Reproducibility page](https://gok-wolf.github.io/VERA-climate-diagnostics/reproducibility.html) |

---

## Repository structure (Core VERA)

- `scripts/01_envirem_generation.R` — Generates 17 continuous ENVIREM predictors from monthly climate rasters (optional, for the 36-predictor profile).
- `scripts/02_occurrence_preparation.R` — Cleans occurrence coordinates (domain check, pixel-level thinning, optional spatial-outlier screen).
- `scripts/03_core_vera_single_species_no_shape.R` — Single-species Core VERA driver (**19 predictors**, full raster extent, no polygon mask).
- `scripts/04_core_vera_single_species_36_no_shape.R` — Single-species Core VERA driver (**36 predictors**, full raster extent, no polygon mask; used for the *Sitta krueperi* tutorial).
- `scripts/05_core_vera_single_species.R` — Single-species Core VERA driver (**19 predictors**, masked to a study-area shapefile).
- `scripts/06_core_vera_single_species_36.R` — Single-species Core VERA driver (**36 predictors**, masked to a study-area shapefile).
- `scripts/core_vera_attribution_module.R` — Frozen pixel-level Core VERA attribution engine.
- `scripts/canonical_predictor_dictionary.csv` — Fixed predictor codes for the 19- and 36-predictor profiles.
- `scripts/core_vera_render.R` — Read-only renderer creating PNG maps and top-12 predictor legends from completed Core outputs.
- `website/` — Quarto source files and figures for the documentation website.
- `EXPECTED_OUTPUTS.md` — The files that a complete run writes.
- `CHANGELOG.md` — What changed, and when.

---

## Quick start

1. Prepare a cleaned occurrence CSV (columns `Longitude` and `Latitude` in WGS84; minimum 20 complete-case records) and aligned predictor GeoTIFFs (`Bio1`–`Bio19`, plus 17 ENVIREM rasters for the 36-predictor profile).
2. Install the required R packages: `terra` and `dplyr` (plus `envirem` if you generate the ENVIREM layers). The map renderer needs only `terra`.
3. Open `scripts/03_core_vera_single_species_no_shape.R` (19 predictors) or `scripts/04_core_vera_single_species_36_no_shape.R` (36 predictors), update the input/output paths, and run:

```r
source("scripts/04_core_vera_single_species_36_no_shape.R")
```

4. Optionally render ready-to-view PNG maps under `renders/core/`:

```r
source("scripts/core_vera_render.R")
```

---

## Reproducibility and status

Each Core VERA run writes to a fresh, empty output directory and produces **17 Core GeoTIFF rasters**, **10 Core CSV tables**, `sessionInfo.txt`, and `RUN_COMPLETE.txt`, together with MD5 checksums for the driver, frozen attribution module and canonical predictor dictionary. See the [Reproducibility page](https://gok-wolf.github.io/VERA-climate-diagnostics/reproducibility.html) for full details.

---

## Contact

Questions, feedback and reproducibility reports may be submitted through the GitHub issue tracker or by email at [botanical24@gmail.com](mailto:botanical24@gmail.com).
