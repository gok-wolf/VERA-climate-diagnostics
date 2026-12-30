---
title: "Workflow"
subtitle: "From records and climate rasters to maps, one step at a time"
description: "What goes in, which script does the work, what comes out, and why."
image: figures/vera-brand-banner.png
toc: true
toc-depth: 3
page-layout: full
title-block-banner: true
lightbox: true
---

This page follows a Core VERA run from the first file to the last map. The first half is about the files: what we bring, which script does the work, what comes out, and why. The second half looks inside the calculation and goes through it slowly, one small step after another.

The [Tutorial](tutorial.md) makes the same journey with a real bird, so it is a good place to start. It also explains the [words](tutorial.md#words-we-will-use) that we use here, such as *usual value*, *step*, *score* and *cap*.

> **In short.** We clean the records and prepare the climate rasters. One script compares every pixel of the map with the records. It writes 17 maps and 10 tables. A last script draws the pictures.

---

## The whole run in one picture

![From records and climate rasters to maps, tables and pictures.](figures/vera_workflow_path.svg){fig-alt="Flow diagram. The records are cleaned with script 02. The climate rasters are completed with script 01, which is needed only for 36 predictors. One of the run scripts 03 to 06 then compares every pixel with the records. It writes 17 maps and 10 tables. The script core_vera_render.R draws PNG maps and colour keys from them." fig-align="center" width="58%"}

We read the picture from the top to the bottom. The grey boxes are the things that we bring. The blue boxes are the steps that a script does for us. The green boxes are the things that come out.

**Why are there several scripts and not a single one?** Because we want to look at every result before we go on. Are enough records left after the cleaning? Are all the rasters there? If something is wrong, we repeat only this one step, and the others stay as they are.

---

## Stage 1 — The climate rasters

- **What goes in:** climate rasters from [WorldClim](https://worldclim.org/data/worldclim21.html).
- **Script:** none for 19 predictors, and `01_envirem_generation.R` for 36 predictors.
- **What comes out:** one folder with 19 or 36 GeoTIFF files, one file for each predictor.

Core VERA works with one of two sets of predictors:

- **19 predictors.** These are the bioclimatic variables `Bio1` to `Bio19`. They describe temperature and rainfall, and they can be downloaded ready-made.
- **36 predictors.** These are the same 19 plus 17 variables from [ENVIREM](https://doi.org/10.1111/ecog.02880). The new ones describe, for example, how much water the air can draw from soil and plants, and how much warmth adds up during the year. Script `01` makes them from monthly temperature and rainfall rasters.

**Which set is better?** That depends on the question. The small set is quick to prepare, and it is enough for a first look. The large set gives a finer picture, but it needs more preparation.

**Why must all the rasters fit exactly on top of each other?** Because VERA reads 19 or 36 numbers at the same point. If one raster has slipped a little, its number belongs to another place. So all the rasters need the same coordinate system, the same pixel size and the same edges. The run script checks this, and it stops if one of them does not fit.

**Why do the file names matter?** Because the run script finds every raster by its name. It looks for `Bio1.tif` or `AP.tif`, and it does not guess. The [tutorial](tutorial.md#stage-1-preparing-the-climate-predictors) shows all the short names, and it has a few lines of R that rename the files for us.

---

## Stage 2 — The records

- **What goes in:** a table (CSV) with one row for each record. Two of its columns are named `Longitude` and `Latitude`.
- **Script:** `02_occurrence_preparation.R`.
- **What comes out:** a cleaned table, for example `Sitta_krueperi.csv` in the folder `Occurrences/Edited`.

VERA takes everything it knows about the species from this table. A mistake here changes every map. This is why the records go through three rounds before the run:

| Round | What happens | Why |
|:------|:----------------------------|:----------------------------|
| **1** | Points without climate data are removed, for example points in the sea. | There is no climate to read at such a point. |
| **2** | Only one record per pixel is kept. | Ten visits to the same forest would otherwise count ten times. |
| **3** | The 3% of the records that lie furthest from the rest are set aside. | A point far away from all the others can be a mistake. |

The third round is a choice. A remote point can also be a true record at the edge of the range, and then it is valuable. The [tutorial](tutorial.md#stage-2-cleaning-the-occurrence-records) explains when it is better to leave this round out.

---

## Stage 3 — The run

- **What goes in:** the cleaned records and the folder with the rasters.
- **Script:** one of the four run scripts, `03` to `06`. It uses the engine `core_vera_attribution_module.R`.
- **What comes out:** 17 maps, 10 tables and two short text files.

### Which run script is the right one?

Two questions lead us to it. How many predictors do we use? And do the rasters already end where our study area ends?

| Our rasters … | 19 predictors | 36 predictors |
|:-----------------------------------|:-------------|:-------------|
| **already fit the study area** | script `03` | script `04` |
| **are larger than the study area** | script `05` | script `06` |

These are the full names:

- `03_core_vera_single_species_no_shape.R`
- `04_core_vera_single_species_36_no_shape.R`
- `05_core_vera_single_species.R`
- `06_core_vera_single_species_36.R`

The calculation is the same in all four. Scripts `05` and `06` also read the border of the study area from a shapefile (`shape_file`), and they leave out everything outside it.

In every run script, we edit only the block `job_cfg` at the top. It holds the name of the species and the paths to our files. The rest is the calculation, and it stays the same for everybody.

### What does the script do?

1. It checks the files. Is the engine unchanged? Is there a raster for every predictor?
2. It reads the climate at every record. At least 20 records must have a value for all the predictors.
3. It works out what is usual for the species, and how large one step is on each side.
4. It compares every pixel with these numbers and gives the scores.
5. It writes the maps and the tables.
6. It checks that all 17 maps and all 10 tables are there. Only then does it write the file that ends in `RUN_COMPLETE.txt`.

**Why does it check so much?** Because a wrong map can look just as good as a right one. The colours do not tell us that a raster was missing or that the engine had changed. So the script stops early and tells us the reason. The tutorial explains the [most common messages](tutorial.md#when-a-script-stops-with-a-message).

---

## Stage 4 — The pictures

- **What goes in:** the folder of a finished run.
- **Script:** `core_vera_render.R`.
- **What comes out:** a PNG picture of every map, the colour keys, and a map of the records. They are in the folder `renders/core`.

**Why is the drawing a separate step?** Because drawing must never change a result. This script only reads the maps. We can run it as often as we like, and the numbers underneath stay the same.

Every map is saved twice, once with a colour key and once without. The version without a key is handy when we put several maps into one figure.

The script can also draw the border of the study area. For this, we write the path of a shapefile into the line `shape_file` of its `cfg` block.

> **Careful.** Pictures with a border use a map projection with its middle in Türkiye. The line `render_crs` says so: `+lat_0=39` and `+lon_0=35` mean 39° north and 35° east. For another part of the world, we write the middle of our own study area there. Otherwise the shapes look turned and stretched.

---

## Inside the calculation

Now we look at what happens between the records and the maps. There are ten small steps. For each of them we say what happens and why, and we use the invented numbers of the [tutorial](tutorial.md#the-idea-explained-with-small-numbers) as an example.

Steps I to III happen in the run script. Steps IV to IX happen in the engine. Step X is something that we do ourselves after the run.

The grey boxes show the same steps as formulas. They are there for people who like formulas. Everybody else can skip them and will lose nothing.

<details>
<summary><strong>What do the letters in the formulas mean?</strong></summary>

- $i$ is one predictor, and $j$ is one record.
- $N$ is the number of records.
- $x$ is one pixel of the map.
- $V_i(x)$ is the value of predictor $i$ at pixel $x$.
- $\mu_i$ is the usual value of predictor $i$.
- $\tilde{\sigma}_{i,L}$ and $\tilde{\sigma}_{i,U}$ are one step on the low side ($L$) and one step on the high side ($U$).
- $z_i(x)$ is the score of predictor $i$ at pixel $x$.

</details>

### I. Reading the climate at the records

At every record, we read the value of every predictor. We keep a record only if it has a value for all of them.

**Why for all of them?** Because all the usual values should come from the same places. Otherwise the usual rainfall would describe one group of places, and the usual temperature another.

::: {.formula}
$$V_{ij} = V_i(\text{record } j)$$
:::

### II. The usual value

For every predictor, we take the average of all the records. This is its usual value.

> **Example.** The average temperature at the records is 12 °C. So 12 °C is usual for this species.

**Why do we need at least 20 records?** Because an average of only a few points can change a lot when one more point is added.

::: {.formula}
$$\mu_i = \frac{1}{N}\sum_{j=1}^{N} V_{ij}, \qquad N \geq 20$$
:::

### III. One step on each side

Now we ask how far the records typically lie from the usual value. We ask this twice: once for the records below it, and once for the records above it.

To find the typical distance, we multiply every distance by itself. Then we take the average, and then the square root.

> **Example.** Five records are colder than usual, by 1, 1, 1, 1 and 4 °C. Multiplied by themselves, these distances are 1, 1, 1, 1 and 16. Their average is 20 ÷ 5 = 4, and the square root of 4 is 2. So one step to the cold side is **2 °C**.

**Why do we not simply take the average distance?** It would be 1.6 °C here. But then the one record that lies far out would count less. It tells us how far the species reaches, so we give it more weight. The well-known standard deviation works in the same way.

::: {.formula}
$$s_{i,L} = \sqrt{\frac{1}{n_{i,L}}\sum_{V_{ij} < \mu_i}\left(V_{ij}-\mu_i\right)^2}$$

The same for $s_{i,U}$, with the records above $\mu_i$. Here $n_{i,L}$ and $n_{i,U}$ are the numbers of records on the two sides.
:::

**What if there are only a few records on one side?** Then the step is less certain. So we draw it towards the spread of all the records together. The fewer the records, the stronger the pull:

| Records on this side | Its own step counts | The spread of all the records counts |
|--------------------:|-------------------:|-----------------------:|
| 10 | 50% | 50% |
| 90 | 90% | 10% |
| 990 | 99% | 1% |

> **Example.** The step of one side is 2 °C, and the spread of all the records is 3 °C. If this side has 10 records, we use 2.5 °C. If it has 90 records, we use 2.1 °C.

If a side has fewer than 5 records, its own step does not count at all. We then use the spread of all the records.

A step can also never be zero, because the next part divides by it. The smallest possible step is 0.000001.

::: {.formula}
$$\omega = \frac{n_{i,L}}{n_{i,L}+10}$$

$$a = \omega\, s_{i,L} + (1-\omega)\,\sigma_i$$

$$\tilde{\sigma}_{i,L} = \max\left\{a,\ 10^{-6}\right\}$$

The same for the high side. $\sigma_i$ is the standard deviation of all the records.
:::

### IV. The score

At every pixel, we count how many steps its value lies from the usual value. We use the step of the side on which the pixel lies. Then we multiply the number of steps by itself. The result is the score. It cannot go above 16, the cap.

> **Example.** One step to the cold side is 2 °C. A pixel with 8 °C is 4 °C colder than usual. That is 2 steps, and 2 × 2 = **4**. Another pixel is 5 steps away. It would get 25, so it gets the highest score, **16**.

**Why is there a cap?** A score of 16 means four steps, and this is already far beyond most records. Without a cap, one extreme predictor could outweigh all the others in the average.

::: {.formula}
$$d = \frac{V_i(x)-\mu_i}{\tilde{\sigma}_i}$$

$$z_i(x) = \min\left\{16,\ d^{\,2}\right\}$$

$d$ is the number of steps. $\tilde{\sigma}_i$ is $\tilde{\sigma}_{i,L}$ if the pixel lies below the usual value, and $\tilde{\sigma}_{i,U}$ if it lies above.
:::

### V. How different is the pixel as a whole?

First we check that there is enough data. A pixel needs a value for at least half of the predictors, which means 18 of 36 or 10 of 19. Then we work out three numbers:

- **Mean VRS** is the average of all the scores.
- **Maximum VRS** is the highest score.
- **Variable Proximity Index (VPI)** is the average turned around: 1 divided by (1 + Mean VRS). A value of 1 means "exactly as usual". The lowest possible value is 1/17, or about 0.06, because no score is higher than 16.

> **Example.** Five predictors have the scores 9, 4, 1, 1 and 0. The Mean VRS is 15 ÷ 5 = **3**. The Maximum VRS is **9**. The VPI is 1 ÷ (1 + 3) = **0.25**.

::: {.formula}
$$\overline{\mathrm{VRS}}(x) = \frac{1}{m(x)}\sum_{i} z_i(x)$$

$$\mathrm{VRS}_{\max}(x) = \max_i\, z_i(x)$$

$$\mathrm{VPI}(x) = \frac{1}{1+\overline{\mathrm{VRS}}(x)}$$

$m(x)$ is the number of predictors that have a value at the pixel.
:::

### VI. Putting the scores in order

Next we look for the highest score at the pixel, then for the next lower one, and then for the one after that. We call them level 1, level 2 and level 3.

> **Example.** The scores are 9, 4, 1, 1 and 0. Level 1 is 9, level 2 is 4 and level 3 is 1. Two predictors share level 3.

**When are two scores equal?** Computers make tiny rounding errors. So two scores count as equal if they differ by no more than 0.000000000001. This number is so small that it only removes the rounding errors.

::: {.formula}
$$L_1(x) = \max_i\, z_i(x)$$

$L_2(x)$ is the highest score below $L_1(x)$, and $L_3(x)$ is the highest score below $L_2(x)$.
:::

### VII. First place and second place

We can think of a race: the predictor with the highest score comes first. If one predictor stands alone on level 1, it is the **Primary Restrictor**. If two or more share level 1, VERA names none of them. The pixel stays empty, and another map tells us how many share the place.

The **Secondary Restrictor** works in the same way on level 2. We look for it only where the first place is clear.

**Why only there?** Because "second" has a clear meaning only behind a single first.

We also write down how close the race is. The second score is given as a percentage of the first, and the third as a percentage of the second.

> **Example.** Yearly rainfall has a score of 9 and comes first. Temperature seasonality has a score of 4 and comes second. 4 is **44%** of 9. The next score is 1, and 1 is **25%** of 4.

::: {.formula}
$$R_1(x) = 100\,\frac{L_2(x)}{L_1(x)}$$

$$R_2(x) = 100\,\frac{L_3(x)}{L_2(x)}$$
:::

### VIII. The high side and the low side

The same race is run two more times. In the first one, only the predictors that are *higher* than usual take part. The winner is the **TooHigh Restrictor**. In the second one, only the predictors that are *lower* than usual take part. The winner is the **TooLow Restrictor**.

**Why do we do this?** Because a name alone does not tell us the side. "Rainfall leads" can mean much drier or much wetter.

> **Example.** At a very dry pixel with strong seasons, rainfall and seasonality both have a score of 16. The first place is shared, so the Primary Restrictor stays empty. But rainfall is *lower* than usual, and seasonality is *higher*. Each of them is alone on its own side. So the TooLow map says rainfall, and the TooHigh map says seasonality.

::: {.formula}
TooHigh: only the predictors with $V_i(x) > \mu_i$ take part.

TooLow: only the predictors with $V_i(x) < \mu_i$ take part.
:::

### IX. How many predictors reached the cap?

At every pixel, we count the predictors with the highest possible score of 16:

- **None:** the pixel is `below_cap`.
- **Exactly one:** the pixel is `sole_cap`.
- **Two or more:** the pixel is `multi_cap_unresolved`.

**Why do we write this down?** Because the cap is a rule that we made. If two predictors have a score of 16, both are at least four steps away from usual. VERA does not say which of them is further away. Readers should be able to see where this happened.

::: {.formula}
$n_C(x)$ is the number of predictors with $z_i(x) = 16$.
:::

### X. After the run: how much of the area?

When the maps are finished, we often want to say something like "rainfall leads on 12% of the area". There is a small trap here. The pixels of the WorldClim rasters do not all have the same size. Their sides follow the lines of longitude, and these lines come closer together towards the poles.

> **Example.** At 60° north, a pixel is only half as wide as at the equator. Türkiye is much smaller, but we find the same effect there. At its northern edge, a pixel is about 8% narrower than at its southern edge.

So we do not count pixels. We add up their areas.

<details>
<summary><strong>Show the R code for the shares of the area</strong></summary>

```r
library(terra)

folder <- "C:/VERA/Results_Core/Sitta_krueperi_36_outputs/Skr_36/rasters/core"
leader <- rast(file.path(folder, "Skr_36_primary_unique_restrictor.tif"))

# the area of every pixel in square kilometres
area   <- cellSize(leader, mask = TRUE, unit = "km")

# add up the areas for each predictor
shares <- zonal(area, leader, fun = "sum")
shares$percent <- round(100 * shares$area / sum(shares$area), 1)
shares[order(-shares$percent), ]
```

The percentages describe the pixels with one clear leader. Pixels with a tie are not part of them.

The next lines give the index $A$, which is explained below:

```r
high <- rast(file.path(folder, "Skr_36_too_high_unique_restrictor.tif"))
low  <- rast(file.path(folder, "Skr_36_too_low_unique_restrictor.tif"))

A_high <- global(cellSize(high, mask = TRUE, unit = "km"), "sum", na.rm = TRUE)[1, 1]
A_low  <- global(cellSize(low,  mask = TRUE, unit = "km"), "sum", na.rm = TRUE)[1, 1]

(A_high - A_low) / (A_high + A_low)
```

</details>

With the same areas, we can also compare the two sides. On how much land is there a clear leader on the high side ($A_{\text{high}}$), and on how much land on the low side ($A_{\text{low}}$)? The index $A$ puts the two areas into one number between −1 and +1.

> **Example.** There is a clear leader on the high side on 60,000 km², and on the low side on 90,000 km². Then (60 − 90) ÷ (60 + 90) = **−0.2**. The value is below zero, so there is more land with a clear leader on the low side.

The index compares only the size of two areas. It does not tell us how strong the differences are.

::: {.formula}
$$A = \frac{A_{\text{high}} - A_{\text{low}}}{A_{\text{high}} + A_{\text{low}}}$$
:::

---

## The same steps on three sheets

The three sheets show the whole calculation with every rule and every formula. They are made for looking things up. The Roman numbers are the same as above.

**How to read a sheet:**

- The **middle** is the main path. We follow it from the top to the bottom.
- On the **left** are the rules and the ingredients.
- On the **right** are the results that leave the path.
- **Dashed lines** show a check or an example.

The sheets use the technical words. An *occurrence* is a record, the *centre* is the usual value, a *breadth* is a step, a *tail* is one side, and a *departure* is a distance from usual.

The writing on the sheets is small. A click on a sheet opens it in a new tab, where we can zoom in.

### Sheet 1 — From the records to the scores (I to IV)

[![Sheet 1. The usual value, one step on each side, and the score.](figures/vera_formula_path_part1.svg){fig-alt="Core VERA formulas, sheet 1 of 3: reading the climate at the records, the occurrence mean, the two directional breadths and the capped predictor scores." width="100%"}](figures/vera_formula_path_part1.svg){target="_blank"}

### Sheet 2 — The first and the second place (V to VII)

[![Sheet 2. The magnitude maps, the order of the scores, and the Primary and Secondary Restrictors.](figures/vera_formula_path_part2.svg){fig-alt="Core VERA formulas, sheet 2 of 3: valid pixels, mean and maximum VRS, VPI, distinct score levels, Primary and Secondary Restrictors with their resolution classes and runner-up proximity." width="100%"}](figures/vera_formula_path_part2.svg){target="_blank"}

### Sheet 3 — The two sides, the cap and the areas (VIII to X)

[![Sheet 3. The TooHigh and TooLow Restrictors, the cap status, and the shares of the area.](figures/vera_formula_path_part3.svg){fig-alt="Core VERA formulas, sheet 3 of 3: TooHigh and TooLow Restrictors, cap status classes, area-weighted shares and the directional area index." width="100%"}](figures/vera_formula_path_part3.svg){target="_blank"}

---

## Next steps

- The **[Tutorial](tutorial.md)** shows a complete example with Krüper's nuthatch.
- The **[Output guide](outputs.md)** explains every map and every table that a run writes.
- The **[Reproducibility](reproducibility.md)** page explains why the rules are fixed and how others can check a run.
