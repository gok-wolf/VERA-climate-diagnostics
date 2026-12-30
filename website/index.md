---
title: "Variable Ecological Restriction Analysis (VERA)"
subtitle: "How different is the climate of a place from the climate where a species was recorded?"
description: "A method, its R scripts and a step-by-step guide, explained in plain words."
image: figures/vera-brand-banner.png
toc: false
page-layout: full
title-block-banner: true
lightbox: true
---

## What is VERA?

When we know where a species was recorded, we can also find out what the climate is like there: how warm it is, how much rain falls, how cold the winters are. **Variable Ecological Restriction Analysis (VERA)** takes the climate of these places as its measure. Then it goes over the whole map, pixel by pixel, and asks: *how different is the climate here, and in what way?*

It needs only two things: the records of the species, and a set of climate maps.

![How different is the climate from the climate at the records? Pale means close, dark means far. The bar shows the average score (Mean VRS).](figures/home_mean_vrs.png){fig-alt="Map of Türkiye for Krüper's nuthatch. The west and the centre are pale, which means that the climate is close to the climate at the records. The east and the south-east are darker, which means that it is further away." fig-align="center" width="72%"}

> **Example.** This map belongs to Krüper's nuthatch, a small bird of conifer forests. Nearly all of its records in Türkiye lie in the west, the south and the north. The map is pale in the west and in the centre: the climate there is close to what is usual for the bird. The east is darker, because its climate is further from usual. Other maps then show *what* is different. Around Erzurum, for example, the winters are colder than at the records.

---

## Why do we do this?

People who study or protect a species often ask the same questions. Why has nobody recorded it in that valley? What is different there? Is it drier? Are the winters colder? Or are several things different at the same time?

Many methods answer with a single number, for example with a score for the suitability of a place. Such a number is useful. But it does not tell us *what* is different. VERA was made for this second question. It takes the climate apart and shows the differences one by one.

**What can we do with the answer?**

- **Look in the right place.** The maps show where the climate begins to differ from the known places, and in which variable. This helps us to choose where a visit in the field is worthwhile.
- **Ask a better question.** If the winter cold stands out in a region, then the winter cold is a good first idea to test there.
- **Explain it to others.** "This region is much drier than the places where the species was recorded" is a sentence that everybody understands.

We hope that this also helps to protect living things, because people who protect a species have to know where to look first. But VERA gives us hints and not proofs. The proof has to come from the field, from experiments and from other data.

---

## Four answers for every pixel

1. **Magnitude:** How different is the climate here?
2. **Identity:** Which climate variable differs the most?
3. **Direction:** Is this variable higher (**TooHigh**) or lower (**TooLow**) than at the records?
4. **Resolution:** Is there one clear leader, or do two or more variables share the first place?

**Why four answers and not one number?** Because a single number hides too much. "Very different" is one thing. "Much drier, and nothing else" is another. The fourth answer is just as important. If two variables are equally far from usual, VERA says so openly. It does not choose a winner by chance.

> **What VERA does not tell us.** VERA compares climates. It does **not** estimate occurrence probability, habitat suitability, physiological tolerance, demographic performance or causal range limits. A dark place on the map means "different from the records". It does not mean "the species cannot live here".

**In technical words:** Core VERA, the basic calculation, is an occurrence-calibrated diagnostic of climatic departure. It measures every predictor from the occurrence mean, with separate breadths below and above it. It keeps ties visible and does not break them.

![VERA — Variable Ecological Restriction Analysis.](figures/vera-brand-banner.png){fig-alt="VERA project banner showing the full name Variable Ecological Restriction Analysis." fig-align="center" width="70%"}

::: {.text-center}
[Open the *Sitta krueperi* Tutorial](tutorial.md){.btn .btn-primary .btn-lg}
:::

---

## VERA at a glance

The mind map shows the whole method on one page. On the left, we see how VERA works. On the right, we see what it reports. The lower part shows how to read the results, and what they do not prove. The map uses the technical words, and the [tutorial](tutorial.md#words-we-will-use) explains them.

![Core VERA mind map: how it is built, the four diagnostic questions, and interpretation boundaries.](figures/vera_mind_map.svg){fig-alt="Core VERA mind map summarising workflow, outputs and interpretation boundaries." width="100%"}

A click brings the map to the front. A second click makes it larger, and then we can move it with the mouse. On a phone, we use two fingers.

---

## Quick start: three steps

1. **Prepare the data.** We need a table with the places where the species was recorded, with the columns `Longitude` and `Latitude`. We also need a folder with climate rasters. The 19 rasters of [WorldClim](https://worldclim.org/data/worldclim21.html) are enough to begin.
2. **Run one script.** `03_core_vera_single_species_no_shape.R` works with 19 predictors, and `04_core_vera_single_species_36_no_shape.R` works with 36. We write the name of the species and our paths at the top, and we start it.
3. **Look at the maps.** The run writes 17 maps and 10 tables. The script `core_vera_render.R` then draws pictures from them.

The scripts are in the [GitHub repository](https://github.com/gok-wolf/VERA-climate-diagnostics). The [tutorial](tutorial.md) goes through all of this slowly and gives the reasons for every step.

---

## Where to go next

- **[Illustrated Tutorial (*Sitta krueperi*)](tutorial.md)** — The best place to start: a complete example in simple words, from the first record to the last map.
- **[Workflow](workflow.md)** — Every stage and every step of the calculation: what happens, why, and the formula beside it.
- **[Output Guide](outputs.md)** — What each of the 17 maps and 10 tables tells us, and how to read them together.
- **[Reproducibility](reproducibility.md)** — Why the rules are fixed, how a run can be checked, and how to share it.

## Contact

Questions, ideas and reports of problems are welcome in the [issue tracker](https://github.com/gok-wolf/VERA-climate-diagnostics/issues) of the repository.
