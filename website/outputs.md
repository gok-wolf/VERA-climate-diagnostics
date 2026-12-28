---
title: "Output guide"
subtitle: "How to read Core VERA's 17 rasters and 10 CSV tables"
toc: true
---

## Read outputs jointly

No single VERA layer tells the whole story on its own. Core VERA separates **magnitude**, **identity**, **direction** and **resolution** into distinct map layers so that an unresolved tie is never disguised as a confident single winner.

> **Key rule:** An `NA` pixel in an identity map (`primary_unique_restrictor`, `secondary_unique_restrictor`, `too_high_unique_restrictor`, `too_low_unique_restrictor`) does **not** mean "zero restriction". It means either no unique predictor won at that pixel (co-dominance) or there was no positive departure signal in that category. Always check the resolution and cap-status maps alongside identity maps.

---

## Quick lookup: which map answers which question?

| Question | Check these Core rasters | What to look for |
|:---------|:-------------------------|:-----------------|
| **1. How strongly does climate depart?** | `mean_vrs`, `max_vrs`, `vpi` | Average departure across predictors (`mean_vrs`), strongest single-predictor departure (`max_vrs`), and proximity to the occupied reference (`vpi`). |
| **2. Which predictor leads?** | `primary_unique_restrictor`, `secondary_unique_restrictor`, `primary_runner_up_proximity_pct` | The leading predictor (when unique), the next distinct predictor behind it, and how closely the runner-up trails (`100 * L2 / L1`). |
| **3. Is departure above or below the mean?** | `too_high_unique_restrictor`, `too_low_unique_restrictor` | Leading predictor above (`TooHigh`) or below (`TooLow`) the occurrence mean; both can coexist at the same pixel for different predictors. |
| **4. Is the lead unique or tied?** | `primary_resolution`, `secondary_resolution`, `cap_status` | Whether Primary/Secondary identities are `unique`, `co_dominant`, or `no_signal`, and whether ties occur at the score ceiling (`multi_cap_unresolved`). |

---

## The 17 Core rasters

Every successful Core VERA run writes 17 GeoTIFF files under `rasters/core/`. All continuous scores are calculated in double precision and saved as `FLT4S`; identities, counts and status classes are saved as integer rasters.

### Magnitude and proximity (5 continuous rasters)

- **`mean_vrs`** — Average capped squared departure across all finite predictors at each valid pixel.
- **`max_vrs`** — Highest single-predictor score ($L_1$) at each valid pixel (bounded by the cap $C = 16$).
- **`vpi`** — Variable Proximity Index, $1 / (1 + \overline{\mathrm{VRS}})$. Higher values indicate closer climatic proximity to the occurrence reference—**not** habitat suitability, habitat quality or occurrence probability.
- **`primary_runner_up_proximity_pct`** — Percentage $100 \times L_2 / L_1$, defined where Primary is unique and a lower distinct score level $L_2$ exists. Higher percentages mean closer competition from the second-ranked predictor.
- **`secondary_runner_up_proximity_pct`** — Percentage $100 \times L_3 / L_2$, defined where Secondary is unique and a third distinct score level $L_3$ exists.

### Restrictor identities (4 factor rasters)

- **`primary_unique_restrictor`** — Canonical predictor holding the unique maximum score ($L_1 > 0$).
- **`secondary_unique_restrictor`** — Canonical predictor holding the unique second-highest distinct score level ($L_2$), defined only where Primary is also unique.
- **`too_high_unique_restrictor`** — Unique predictor with the highest positive score above its occurrence mean.
- **`too_low_unique_restrictor`** — Unique predictor with the highest positive score below its occurrence mean.

### Resolution, cap status and valid domain (4 status/mask rasters)

- **`primary_resolution`** — `unique`, `co_dominant`, or `no_signal` across the valid domain.
- **`secondary_resolution`** — `unique`, `co_dominant`, `primary_unresolved`, `none`, or `no_signal`.
- **`cap_status`** — `below_cap`, `sole_cap` (one predictor at $C = 16$), or `multi_cap_unresolved` (two or more predictors tied at the cap).
- **`valid_mask`** — Binary mask (`1` where at least 50% of active predictors are finite, `0` otherwise).

### Multiplicity counts (4 count rasters)

- **`primary_resolution_multiplicity_count`** — Number of predictors ($n_1$) sharing the $L_1$ equality group (`1` = unique).
- **`secondary_resolution_multiplicity_count`** — Number of predictors ($n_2$) sharing the $L_2$ equality group where Primary is unique (`0` if no $L_2$ exists).
- **`too_high_co_dominance_count`** — Number of predictors ($n_H$) sharing the positive TooHigh maximum (`0` = no positive TooHigh signal; `1` = unique).
- **`too_low_co_dominance_count`** — Number of predictors ($n_L$) sharing the positive TooLow maximum (`0` = no positive TooLow signal; `1` = unique).

---

## The 10 Core CSV tables and run records

Under `csvs/core/`, each run writes 10 tables documenting inputs, calibration, settings and pixel frequencies:

- **`{prefix}_retained_occurrences.csv`** — Final occurrence records retained after coordinate checks and complete-case filtering.
- **`{prefix}_model_reference.csv`** — Predictor-wise occurrence means ($\mu_i$), global SDs ($\sigma_i$), raw and regularised directional breadths ($\widetilde{\sigma}_{i,L}, \widetilde{\sigma}_{i,U}$), tail sample sizes, shrinkage weights and fallback flags.
- **`{prefix}_resolution_multiplicity_definition.csv`** — Machine-readable definitions of the four multiplicity rasters.
- **`{prefix}_raster_manifest.csv`** — File paths and byte sizes of all 17 Core GeoTIFFs.
- **`{prefix}_canonical_dictionary.csv`** — Fixed integer codes and names for the active predictor profile (19 or 36).
- **`{prefix}_run_settings.csv`** — Fixed Core parameters, spatial-domain role, software versions, and MD5 checksums for the driver, module and dictionary.
- **`{prefix}_pixel_counts_{identity}_all.csv`** (4 files) — Unweighted pixel counts and conditional percentages for `primary_unique`, `secondary_unique`, `too_high_unique` and `too_low_unique`.

Two plain-text files at the run root—**`{prefix}_sessionInfo.txt`** and **`{prefix}_RUN_COMPLETE.txt`**—confirm that all 17 rasters and 10 CSVs were written and verified.

---

## Frequently asked questions

**1. Should I use VERA instead of a Species Distribution Model (SDM)?**
No—VERA complements SDMs rather than replacing them. SDMs estimate habitat suitability or relative occurrence probability, whereas VERA diagnoses *how strongly*, *in which direction*, and *along which predictor* local climate departs from a species' occupied records.

**2. How many occurrence records do I need?**
Core VERA requires at least **20 complete-case occurrence records** to run. When either directional tail has fewer than 5 occurrences, VERA automatically falls back to the global occurrence standard deviation ($\sigma_i$) for that tail to keep scaling stable.

**3. Should I run the 19-predictor or 36-predictor profile?**
Use the 19-predictor profile (`core_vera_single_species.R`) if you only have standard WorldClim bioclimatic layers, or the 36-predictor profile (`core_vera_single_species_36.R`) when you also want moisture, solar and thermal-extremes context from the 17 ENVIREM predictors.

**4. Why are large areas `NA` in `primary_unique_restrictor`?**
When two or more predictors reach the score cap ($C = 16$) at the same pixel, Core VERA intentionally leaves the Primary identity unresolved (`NA`) rather than picking an arbitrary tie-breaker. Check `cap_status` and `primary_resolution` to confirm these are `multi_cap_unresolved` / `co_dominant` cells.

**5. Are `pixel_counts_*.csv` percentages area-weighted?**
No. The Core CSV frequency tables report unweighted pixel counts on the analysis grid, conditioned on the resolved support of each identity. For latitude-fair area shares (as in the manuscript), weight raster cells by area using `terra::cellSize()`.