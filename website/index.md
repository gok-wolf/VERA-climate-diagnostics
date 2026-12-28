---
title: "Variable Ecological Restriction Analysis (VERA)"
subtitle: "Magnitude, identity, direction and resolution of asymmetric climatic departure"
description: "Core VERA documentation, illustrated tutorial and practical guide to reading climatic-departure outputs."
image: figures/vera-brand-banner.png
toc: false
page-layout: full
title-block-banner: true
lightbox: true
---

## What is Core VERA?

**Variable Ecological Restriction Analysis (VERA)** is an occurrence-calibrated diagnostic tool for exploring climatic departure across a landscape. Using only a species' occurrence records and gridded climate predictors, Core VERA answers four separate questions at every pixel:

1. **Magnitude** — How strongly do local conditions depart from the species' occupied climatic reference?
2. **Identity** — Which single predictor carries the strongest departure signal?
3. **Direction** — Does the departure lie above (**TooHigh**) or below (**TooLow**) the occurrence mean?
4. **Resolution** — Is that leading predictor uniquely resolved, or do multiple predictors tie (co-dominance)?

Instead of forcing ties into an arbitrary winner or collapsing everything into a single suitability score, Core VERA keeps magnitude, identity, direction and resolution as separate, transparent map layers.

> **Interpretive boundary:** VERA maps empirical climatic departure from an occurrence-derived reference. It does **not** estimate occurrence probability, habitat suitability, physiological tolerance, demographic performance or causal range limits.

![VERA — Variable Ecological Restriction Analysis.](figures/vera-brand-banner.png){fig-alt="VERA project banner showing the full name Variable Ecological Restriction Analysis." fig-align="center" width="70%"}

::: {.text-center}
[Open the *Sitta krueperi* Tutorial](tutorial.md){.btn .btn-primary .btn-lg}
:::

## VERA at a glance

The diagram below summarises how Core VERA moves from occurrence records and climate rasters to its four output dimensions and interpretation boundaries.

[![Core VERA mind map: how it is built, the four diagnostic questions, and interpretation boundaries.](figures/vera_mind_map.svg){fig-alt="Core VERA mind map summarising workflow, outputs and interpretation boundaries." width="100%"}](workflow.md)

## Quick start: three steps

You do not need complex modelling pipelines to run Core VERA on your own species:

1. **Prepare your inputs** — A table of occurrence coordinates (`longitude`, `latitude`) and aligned climate rasters (the 19 WorldClim bioclimatic variables or the 36-predictor WorldClim + ENVIREM stack).
2. **Run Core VERA** — Open a single-species driver script (`03_core_vera_single_species_no_shape.R` for 19 predictors or `04_core_vera_single_species_36_no_shape.R` for 36 predictors), set your file paths, and run it.
3. **Explore the outputs** — Inspect the 17 Core GeoTIFF rasters, 10 Core CSV tables, and ready-to-view presentation maps produced by the read-only renderer (`core_vera_render.R`).

## Where to go next

- **[Workflow & Step-by-Step Formula Path](workflow.md)** — How inputs flow through Core VERA, including the three-part visual formula guide.
- **[Illustrated Tutorial (*Sitta krueperi*)](tutorial.md)** — A complete worked example from raw occurrences to mapped results.
- **[Output Guide](outputs.md)** — What each Core raster and CSV table means and how to read them together.
- **[Reproducibility](reproducibility.md)** — Frozen parameters, checksums and archiving standards.

## Contact

Questions, feedback and reproducibility reports may be submitted through the repository issue tracker.