---
title: "Reproducibility"
subtitle: "Frozen parameters, checksums and archiving standards for Core VERA"
toc: true
---

## Release discipline

Every Core VERA run is designed to link one exact version of the analytical code and predictor dictionary to one complete output directory. Changing any analytical rule or default parameter creates a new version rather than silently overwriting earlier results.

Read-only renderers (`core_vera_render.R`) never modify Core GeoTIFF rasters or Core CSV tables.

---

## Frozen engine and fixed defaults

To keep single-species and multi-taxon runs comparable, all production drivers call the same frozen attribution module (`core_vera_attribution_module.R`) and canonical predictor dictionary (`canonical_predictor_dictionary.csv`) with fixed defaults:

- **Minimum tail sample size ($n_{\min}$):** `5` (triggers fallback to global occurrence SD $\sigma_i$ when a tail has fewer than 5 records)
- **Shrinkage constant ($k$):** `10`
- **Score cap ($C$):** `16` (four directional breadths)
- **Equality tolerance ($\tau$):** `10^-12`
- **Signal threshold ($\varepsilon$):** `0`
- **Minimum finite-predictor fraction:** `0.50` (at least 18 finite predictors for the 36-predictor profile, or 10 for the 19-predictor profile)
- **Directional-scale floor:** `10^-6`

If you test alternative values (such as $C \in \{9, 16, 25\}$ or $k \in \{5, 20\}$ for sensitivity checks), always write them to a separate output directory.

---

## Automatic audit trail per run

Every completed Core VERA run writes into a **fresh, empty output directory** and automatically records:

- **`{prefix}_run_settings.csv`** — Active parameters, spatial-domain role, software versions, and MD5 checksums for the driver, attribution module and canonical dictionary (the module and dictionary checksums are verified before attribution starts).
- **`{prefix}_raster_manifest.csv`** — Exact file paths and byte sizes of all 17 written GeoTIFFs.
- **`{prefix}_retained_occurrences.csv`** and **`{prefix}_model_reference.csv`** — Final retained coordinates and predictor-wise reference statistics.
- **`{prefix}_sessionInfo.txt`** — Exact R and package versions (`terra`, `dplyr`).
- **`{prefix}_RUN_COMPLETE.txt`** — Written only after all 17 rasters and 10 CSVs pass existence checks.

---

## Package environment and data sharing

- Record your R version and package versions (`terra`, `dplyr`, and `envirem` if generating ENVIREM predictors) or freeze them with `renv::snapshot()` after a clean run.
- When large climate rasters or sensitive occurrence coordinates cannot be stored directly in Git, archive them in a DOI-bearing repository (such as Dryad or Zenodo) alongside input manifests, licences and checksums.

---

## Repository checks

Whenever scripts are added, renamed or updated in the repository, keep the script manifest (`metadata/script_manifest.csv`), package list (`metadata/package_requirements.csv`), smoke test (`tests/smoke_test.R`) and `CHANGELOG.md` synchronised before tagging a release.