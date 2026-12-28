# VERA Scripts

This directory contains the **Core VERA** analytical pipeline, preprocessing helpers, canonical predictor dictionary and read-only map renderer.

## Execution order

| Step / File | Role | Profile |
|:------------|:-----|:--------|
| `01_envirem_generation.R` | Generate 17 continuous ENVIREM predictors from monthly climate rasters | Preprocessing (optional, for 36 predictors) |
| `02_occurrence_preparation.R` | Domain cleaning, pixel-level thinning and geographic-isolation screen | Preprocessing |
| `03_core_vera_single_species_no_shape.R` | Single-species Core VERA run without a polygon mask | 19 predictors (full extent) |
| `04_core_vera_single_species_36_no_shape.R` | Single-species Core VERA run without a polygon mask | 36 predictors (full extent) |
| `05_core_vera_single_species.R` | Single-species Core VERA run with a study-area shapefile mask | 19 predictors (masked) |
| `06_core_vera_single_species_36.R` | Single-species Core VERA run with a study-area shapefile mask | 36 predictors (masked) |
| `core_vera_attribution_module.R` | Frozen pixel-level Core VERA attribution engine (MD5-verified by drivers) | Shared engine |
| `canonical_predictor_dictionary.csv` | Fixed integer codes and names for the 19- and 36-predictor sets | Shared dictionary |
| `core_vera_render.R` | Read-only renderer creating PNG maps and top-12 colour keys under `renders/core/` | Post-run renderer |

## Notes

- **Do not edit `core_vera_attribution_module.R` or `canonical_predictor_dictionary.csv`.** Drivers verify their MD5 checksums before running attribution.
- For the *Sitta krueperi* tutorial (whose Türkiye rasters are already clipped), use **`03_core_vera_single_species_no_shape.R`** or **`04_core_vera_single_species_36_no_shape.R`**.
- Edit only the `job_cfg` (or `cfg`) block at the top of the driver or renderer script to point to your own occurrence CSV, predictor raster folder and output folder.