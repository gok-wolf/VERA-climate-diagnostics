# Changelog

All notable repository changes will be documented here.

## 0.3.2-dev — 2026-12-30

Only words and pictures changed. No script and no result changed.

- The website now explains the method in plain words: the home page, the
  tutorial, the Workflow page, the Output guide and the Reproducibility page.
  It says what we do and why, and it uses small examples.
- The whole website uses Arial in a larger size.
- The home page shows a map as an example. A click now brings the mind map to
  the front, like the other pictures.
- `README.md`, `EXPECTED_OUTPUTS.md`, `CONTRIBUTING.md`,
  `metadata/package_requirements.csv` and this changelog now describe Core VERA.
  Until now, they still described the scripts of August in some places.

## 0.3.1-dev — 2026-12-29

- Corrected `core_vera_render.R`. When some predictors did not appear on a map,
  another predictor could get the wrong colour, and the map did not match its
  colour key. Every colour now belongs to one predictor. Only the pictures were
  affected, and never the results.
- The default settings of the renderer now fit the tutorial (Türkiye).
- Corrected the line `driver_file` in the four run scripts. It now holds the
  real name of each script.
- Added a rule to `.gitattributes` that keeps the same line ends (LF) on every
  computer. Without it, Windows could change the line ends. Then the
  fingerprints would no longer match, and every run would stop.
- Drew three tutorial figures again with the corrected colours, and added a map
  of the records.

## 0.3.0-dev — 2026-12-28

The repository now holds Core VERA, the basic calculation, and nothing else.

- Added four run scripts for one species, `03` to `06`. They work with 19 or 36
  predictors, with or without the border of a study area.
- Added the engine `core_vera_attribution_module.R` and the list of predictors
  `canonical_predictor_dictionary.csv`. Every run checks the fingerprints of
  both files before it starts.
- Added `core_vera_render.R`. It draws the pictures of a finished run and never
  changes its results.
- A run now writes 17 maps, 10 tables and 2 text files. `EXPECTED_OUTPUTS.md`
  lists them.
- **Changed how a tie is shown.** When two or more predictors share the first
  place, no name is written any more, and other maps show the tie. In the
  earlier scripts, the predictor that came first in the list got the name.
- The score of a predictor follows the same formula and uses the same fixed
  numbers as before.
- The leading predictor is now called a *restrictor*. In the earlier files it
  was called a *stressor*.
- Removed the earlier pipeline (`03_vera_19.R`, `04_vera_19_36.R`) and the
  scripts that belonged to it (`05` to `10`): the older renderers, the add-ons,
  the Species Interpreter, the Mahalanobis tiers, the response curves and the
  Top-10 summaries. They are still in the history of the repository, in the
  [state of 23 August 2026](https://github.com/gok-wolf/VERA-climate-diagnostics/tree/6fb7d628fd5c6e931aeecaeab31297219c6afc5a).
- `01_envirem_generation.R` and `02_occurrence_preparation.R` did not change.

## 0.2.1-dev — 2026-08-23

- Replaced historical `v10`/`pilot` reporting labels with neutral
  reporting-audit terminology throughout the canonical 19- and 36-predictor
  scripts, regional batch pipelines, configurations and Supporting Information.
- Renamed the reporting switches to `write_reporting_audit` and
  `reporting_contribution_coverage` without changing any VRS, Mahalanobis,
  attribution, tier or add-on calculation.
- Renamed reporting-only helper functions, intermediate objects and exported
  table-section labels to match the neutral terminology.
- Updated canonical script SHA-256 checksums after the naming-only refactor.

## 0.2.0-dev — 2026-08-22

- Added the evidence-bound VERA Species Interpreter with 19-only, 36-only and
  paired-profile execution modes.
- Reclassified the Mahalanobis tier-calibration figure as an optional renderer
  and extended it to both tutorial profiles.
- Added optional response-curve, Top-10 density and aligned-optimum ridge
  renderers for rapid Sitta tutorial visualisation.
- Renumbered the Species Interpreter as Script 07 and the optional Mahalanobis
  tier-calibration renderer as Script 08.
- Standardised the new graphical outputs and optional Excel table to Arial.
- Updated script checksums, package requirements and the script catalogue.
- Deferred formal Citation File Format metadata until authorship, release and
  DOI details are finalised.
- Added an automatically generated, manifest-tracked README to the paired
  profile-sensitivity output package.
- Added a profile-specific `README_08.txt` guide to each optional Mahalanobis
  tier-calibration figure directory.
- Added profile-specific `README_09.txt` and `README_10.txt` guides to the
  optional response-panel and response-summary directories.
- Corrected Scripts 09 and 10 to resolve the Script 05 Primary-assignment count
  table from the profile-level `Images/core_renderer_plum/` directory, with a
  legacy nested-path fallback.

## 0.1.0-dev — 2026-08-20

- Created the initial repository architecture.
- Added the *Sitta krueperi* data-preparation, dual-profile VERA and renderer
  scripts without modifying their executable contents.
- Added provisional citation, data-governance and reproducibility documents.
- Added the initial Quarto website source structure.
