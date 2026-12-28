---
title: "Workflow"
subtitle: "From climate rasters and occurrence records to Core VERA outputs"
toc: true
lightbox: true
---

## Overview

Running Core VERA on a species requires three simple stages:

1. **Prepare inputs** — Align your climate rasters (19 or 36 predictors) and clean your occurrence coordinates (`longitude`, `latitude`).
2. **Run Core VERA** — Execute a single-species driver script to compute all 17 Core rasters and summary CSV tables.
3. **Render maps (optional)** — Run the read-only renderer to produce ready-to-view PNG maps and colour keys without modifying any analytical output.

```text
Monthly climate data  ──► 01_envirem_generation.R (optional, for 36 predictors)
Occurrence records    ──► 02_occurrence_preparation.R
                                │
                                ▼
             Core VERA (19 or 36 predictors)
             single-species driver (scripts 03–06)
             + core_vera_attribution_module.R
                                │
                                ▼
             17 Core rasters + 10 Core CSV tables
                                │
                                ▼
             core_vera_render.R (read-only PNG maps)
```

---

## Stage 1 — Climate predictors

Core VERA supports two predefined predictor profiles:

- **19-predictor profile (`Bio1`–`Bio19`):** Uses the standard 19 WorldClim bioclimatic variables.
- **36-predictor profile (`Bio1`–`Bio19` + 17 ENVIREM):** Adds 17 continuous ENVIREM climatic variables generated from monthly precipitation and temperature rasters with `01_envirem_generation.R` (omitting `monthCountByTemp10`).

All predictor rasters must share the exact same coordinate reference system (CRS), spatial resolution, extent and pixel alignment.

---

## Stage 2 — Occurrence preparation

Because Core VERA builds its climatic reference directly from your retained occurrence records, data quality matters. `02_occurrence_preparation.R` applies three transparent cleaning steps:

1. **Domain cleaning** — Removes points falling outside valid raster cells (e.g. sea or `NA` pixels).
2. **Spatial thinning** — Reduces sampling clustering so densely surveyed sites do not dominate the reference statistics.
3. **Geographic-isolation screen** — Optionally flags and removes extreme spatial outliers (for example, the most distant 3% in geographic space) when enough records remain.

---

## Stage 3 — Running Core VERA

Choose the driver that matches your predictor set:

- **`03_core_vera_single_species_no_shape.R`** — Runs Core VERA with the **19-predictor** profile.
- **`04_core_vera_single_species_36_no_shape.R`** — Runs Core VERA with the **36-predictor** profile.

*(To clip the rasters to a study-area polygon, use `05_core_vera_single_species.R` or `06_core_vera_single_species_36.R` and set `shape_file`.)*

Open the script, update the input paths (your occurrence CSV, predictor raster folder, and output folder), and run it. All four drivers call the same frozen attribution engine (`core_vera_attribution_module.R`) and fixed parameter set, writing 17 Core GeoTIFF rasters, 10 Core CSV tables and two run records.

---

## Stage 4 — Read-only map rendering

Once Core VERA finishes, **`core_vera_render.R`** reads the completed output directory and creates presentation-ready PNG maps, top-12 predictor legends and occurrence partition plots under `renders/core/`. It never alters the underlying analytical GeoTIFFs.

---

## Under the hood: step-by-step formula path

If you want to see exactly how occurrence values become VRS scores, distinct levels, restrictor identities and resolution classes, click any panel below to enlarge it.

### Part 1 — Inputs, asymmetric reference scales and predictor scores

![Core VERA formula path — Part 1: inputs, directional breadths and capped predictor scores.](figures/vera_formula_path_part1.svg){fig-alt="Step-by-step Core VERA mathematical workflow, Part 1: occurrence reference, directional breadths and asymmetric squared scores." width="100%"}

### Part 2 — Valid pixels, magnitude and distinct score levels

![Core VERA formula path — Part 2: valid-pixel coverage, VRS/VPI magnitude and distinct score levels.](figures/vera_formula_path_part2.svg){fig-alt="Step-by-step Core VERA mathematical workflow, Part 2: valid analytical domain, mean/max VRS, VPI and distinct score levels L1-L3." width="100%"}

### Part 3 — Restrictor attribution, direction, resolution and Core outputs

![Core VERA formula path — Part 3: Primary, Secondary, TooHigh/TooLow attribution, runner-up proximity and the 17 Core outputs.](figures/vera_formula_path_part3.svg){fig-alt="Step-by-step Core VERA mathematical workflow, Part 3: tie-aware attribution, resolution classes, cap status and final 17 Core rasters." width="100%"}
