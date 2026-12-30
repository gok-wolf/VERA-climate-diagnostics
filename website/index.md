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

1. **Prepare your inputs** — A table of occurrence coordinates (with the columns `Longitude` and `Latitude`) and aligned climate rasters (the 19 WorldClim bioclimatic variables or the 36-predictor WorldClim + ENVIREM stack).
2. **Run Core VERA** — Open a single-species driver script (`03_core_vera_single_species_no_shape.R` for 19 predictors or `04_core_vera_single_species_36_no_shape.R` for 36 predictors), set your file paths, and run it.
3. **Explore the outputs** — Inspect the 17 Core GeoTIFF rasters, 10 Core CSV tables, and ready-to-view presentation maps produced by the read-only renderer (`core_vera_render.R`).

## Where to go next

- **[Illustrated Tutorial (*Sitta krueperi*)](tutorial.md)** — The best place to start: a complete example in simple words, from the first record to the last map.
- **[Workflow](workflow.md)** — Every stage and every step of the calculation: what happens, why, and the formula beside it.
- **[Output Guide](outputs.md)** — What each of the 17 maps and 10 tables tells us, and how to read them together.
- **[Reproducibility](reproducibility.md)** — Why the rules are fixed, how a run can be checked, and how to share it.

## Contact

Questions, feedback and reproducibility reports may be submitted through the repository issue tracker.
