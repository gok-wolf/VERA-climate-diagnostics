---
title: "Output guide"
subtitle: "What the 17 maps and 10 tables tell us, and how to read them together"
description: "Every map and every table in plain words: which question it answers, how to read its numbers, and why it is there."
image: figures/vera-brand-banner.png
toc: true
toc-depth: 3
page-layout: full
title-block-banner: true
lightbox: true
---

A Core VERA run writes 17 maps and 10 tables. This page goes through all of them. For each one we say which question it answers, how to read its numbers, and why it is there. The [Tutorial](tutorial.md#stage-4-reading-the-core-vera-figures) shows the same maps as pictures, with a real bird.

> **In short.** Some maps tell us *how different* the climate is. Some tell us *which predictor* leads, and *on which side*. Some tell us *how clear* the answer is. We always read them together.

---

## Two things to know before we start

### No single map is enough

One map answers one question. If we look at only one map, we can easily tell the wrong story.

> **Example 1.** A map says that rainfall leads at a pixel. This sounds important. But the average score there is only 0.3. So the climate as a whole is close to usual, and rainfall is only the largest of many small differences.

> **Example 2.** At another pixel, the average score is 5. The climate there is very different from usual. But the map of the leading predictor is empty at this pixel. The reason is on a third map: three predictors share the first place.

This is why we always ask the questions in the same order: *how different*, then *which predictor and on which side*, and then *how clear is the answer*.

### Empty does not mean zero

On the maps that name a predictor, some pixels are empty (`NA`). This does **not** mean "nothing happens here". In most cases it means the opposite: two or more predictors are equally far from usual, so VERA names none of them.

**Why does VERA not simply choose one?** Because the choice would be ours and not the data's. An empty pixel with a clear reason is more honest than a name chosen by chance. The maps that show [how clear the answer is](#how-clear-is-the-answer) and [how many predictors share a place](#how-many-predictors-share-a-place) give the reason for every pixel.

---

## How the files are named

Every file name begins with the code of the species and the number of predictors. For our bird with 36 predictors, this is `Skr_36_`. So the map of the average score is `Skr_36_mean_vrs.tif`.

On this page we leave out this beginning, so that the names stay short.

- The 17 maps are GeoTIFF files (`.tif`) in the folder `rasters/core`. Five of them hold decimal numbers: the two score maps, the VPI and the two percentages. The other twelve hold whole numbers.
- The 10 tables are CSV files (`.csv`) in the folder `csvs/core`.

---

## Which map answers which question?

| Question | Maps |
|:----------------------------|:----------------------------------------------------|
| How different is the climate here? | `mean_vrs`<br>`max_vrs`<br>`vpi` |
| Which predictor comes first, and which one second? | `primary_unique_restrictor`<br>`secondary_unique_restrictor` |
| Which predictor leads on the high side, and which one on the low side? | `too_high_unique_restrictor`<br>`too_low_unique_restrictor` |
| How close is the race? | `primary_runner_up_proximity_pct`<br>`secondary_runner_up_proximity_pct` |
| Is there one clear leader, or a tie? | `primary_resolution`<br>`secondary_resolution`<br>`cap_status` |
| How many predictors share a place? | `primary_resolution_multiplicity_count`<br>`secondary_resolution_multiplicity_count`<br>`too_high_co_dominance_count`<br>`too_low_co_dominance_count` |
| Is there enough climate data? | `valid_mask` |

---

## Two pixels on all 17 maps

A small example shows how the maps work together. We take the two invented pixels from the [tutorial](tutorial.md#one-pixel-five-predictors), because we already know their scores.

- **Pixel 1 is drier than usual.** Yearly rainfall (`Bio12`) lies 3 steps below usual, and temperature seasonality (`Bio4`) lies 2 steps above. The five scores are 9, 4, 1, 1 and 0.
- **Pixel 2 is extreme.** Yearly rainfall lies 5 steps below usual, and temperature seasonality lies 6 steps above. Both reach the cap. The five scores are 16, 16, 1, 1 and 0.

| Map | Pixel 1 | Pixel 2 |
|:----------------------------|:-----------|:---------------------|
| `mean_vrs` | 3 | 6.8 |
| `max_vrs` | 9 | 16 |
| `vpi` | 0.25 | 0.13 |
| `primary_unique_restrictor` | `Bio12` | empty |
| `secondary_unique_restrictor` | `Bio4` | empty |
| `too_high_unique_restrictor` | `Bio4` | `Bio4` |
| `too_low_unique_restrictor` | `Bio12` | `Bio12` |
| `primary_runner_up_proximity_pct` | 44.4 | empty |
| `secondary_runner_up_proximity_pct` | 25 | empty |
| `primary_resolution` | `unique` | `co_dominant` |
| `secondary_resolution` | `unique` | `primary_unresolved` |
| `cap_status` | `below_cap` | `multi_cap_unresolved` |
| `primary_resolution_multiplicity_count` | 1 | 2 |
| `secondary_resolution_multiplicity_count` | 1 | empty |
| `too_high_co_dominance_count` | 1 | 1 |
| `too_low_co_dominance_count` | 1 | 1 |
| `valid_mask` | 1 | 1 |

In plain words:

- **Pixel 1** is moderately different from usual. Rainfall leads clearly, and it is lower than usual.
- **Pixel 2** is very different from usual. Two predictors share the first place, so nobody is named there. But on each side there is one clear leader: rainfall on the low side, and seasonality on the high side.

If we had only the map of the leading predictor, pixel 2 would look like missing data. All the maps together tell us what really happens there.

---

## The 17 maps, one by one

### How different is the climate?

**`mean_vrs` is the average score.** All the scores at a pixel are added up and divided by their number. The value 0 would mean "exactly as usual in every predictor". The highest possible value is 16, but then every single predictor would have to be extreme. *Why do we need it?* It describes the climate as a whole.

**`max_vrs` is the highest score.** One predictor alone is enough for a high value. It also runs from 0 to 16. *Why do we need it?* A single predictor can be very far from usual while all the others are not. The average hides this, and the maximum shows it.

**`vpi` is the closeness to usual.** The full name is Variable Proximity Index. It holds the same information as `mean_vrs`, but turned around: 1 would mean "exactly as usual", and small values mean "far from usual". It cannot fall below about 0.06. *Why do we need it?* It shows small differences near the records more clearly.

> **Careful.** A high VPI does not mean "good habitat". It only means that the climate is similar to the climate at the records.

### Which predictor leads?

**`primary_unique_restrictor` is the predictor in first place.** It has the highest score at the pixel, and no other predictor has the same score.

**`secondary_unique_restrictor` is the predictor in second place.** It is filled only where the first place and the second place are both clear.

**`too_high_unique_restrictor` is the leader on the high side.** Only the predictors that are higher than usual take part.

**`too_low_unique_restrictor` is the leader on the low side.** Only the predictors that are lower than usual take part.

**Why do we need the two sides?** Because a name alone is not enough. "Rainfall leads" can mean that a place is much drier than usual, or much wetter.

> **Careful.** The word *restrictor* is only a name for the leader of the comparison. It does not prove that this predictor keeps the species away.

**How are the names stored?** A GeoTIFF holds numbers and no words. So every predictor has its own number: `Bio1` to `Bio19` are 1 to 19, and the 17 ENVIREM predictors are 20 to 36. The names are in a small second file with the ending `.tif.aux.xml`. It lies next to the map.

> **Keep the two files together.** If we copy only the `.tif` file, R shows 12 and not `Bio12`. Nothing is lost, because the table `canonical_dictionary` lists every number with its name. But it is easier to copy both files.

### How close is the race?

**`primary_runner_up_proximity_pct` compares the second score with the first.** The value is a percentage. At 95, the first two are almost level. At 25, the first one is far ahead. The map is filled only where the first place is clear.

**`secondary_runner_up_proximity_pct` compares the third score with the second.** It is read in the same way. The map is filled only where the second place is clear.

**Why do we need these two maps?** Because "first" can mean two very different things. A leader that is far ahead really stands out. A leader that is only just ahead should not be the hero of our story.

> **Careful.** A high percentage does not mean a large difference from usual. The scores 0.20 and 0.19 also give 95%, and both are close to zero. So we look at `mean_vrs` and `max_vrs` as well.

### How clear is the answer?

These three maps also hold numbers, and every number has a name. For example, 1 stands for `unique`.

**`primary_resolution` asks: is there one clear leader?**

| Value | Meaning |
|:------------------------------|:------------------------------------------|
| 1 = `unique` | One predictor stands alone in first place. |
| 2 = `co_dominant` | Two or more predictors share the first place. |
| 3 = `no_signal` | Every predictor is exactly as usual. This hardly ever happens. |

**`secondary_resolution` asks: is there one clear second?**

| Value | Meaning |
|:------------------------------|:------------------------------------------|
| 1 = `unique` | One predictor stands alone in second place. |
| 2 = `co_dominant` | Two or more predictors share the second place. |
| 3 = `primary_unresolved` | The first place is shared, so we do not look for a second one. |
| 4 = `none` | There is no second score. This cannot happen with 19 or 36 predictors. |
| 5 = `no_signal` | Every predictor is exactly as usual. |

**`cap_status` asks: did a score reach the cap of 16?**

| Value | Meaning |
|:------------------------------|:------------------------------------------|
| 1 = `below_cap` | No score reached 16. |
| 2 = `sole_cap` | Exactly one score reached 16. This predictor is the clear leader. |
| 3 = `multi_cap_unresolved` | Two or more scores reached 16. These predictors share the first place. |

**Why do we need all three?** The first map tells us **that** there is a tie. The cap map tells us **why**: in nearly every case, the tied predictors have all reached the cap.

### How many predictors share a place?

These four maps count. The value `1` means one clear answer. The value `2` or more means a tie, and the number says how many predictors take part in it.

- **`primary_resolution_multiplicity_count`** counts the predictors in first place.
- **`secondary_resolution_multiplicity_count`** counts the predictors in second place. It is filled only where the first place is clear.
- **`too_high_co_dominance_count`** counts the predictors in first place on the high side.
- **`too_low_co_dominance_count`** counts the predictors in first place on the low side.

On the last two maps, `0` is possible too. It means that no predictor lies on this side of usual.

**Why do we need these counts?** A tie of two predictors is easy to describe in a sentence. A tie of nine predictors means that the climate is extreme in many ways at once.

**Is something wrong if the count for the second place is 1 everywhere?** No, this is normal. Below the cap, scores have many decimal places, and two of them are practically never equal.

### Is there enough climate data?

**`valid_mask` marks the pixels that take part.** The value `1` means that at least half of the predictors have a number there. The value `0` means that too few of them do, and then the pixel is empty on all the other maps.

**Why do we need it?** An average of 5 predictors cannot be compared with an average of 36.

---

## The 10 tables

The maps show *where*. The tables answer the questions that a map cannot answer.

| Table | Question |
|:----------------------------------|:-----------------------------------|
| `retained_occurrences` | Which records were used in the end? |
| `model_reference` | What is usual for the species, and how large is one step? |
| `pixel_counts_primary_unique_all`<br>`pixel_counts_secondary_unique_all`<br>`pixel_counts_too_high_unique_all`<br>`pixel_counts_too_low_unique_all` | How often does each predictor lead? (one table for each of the four maps) |
| `run_settings` | Which rules, files and versions were used? |
| `raster_manifest` | Which maps were written, and how large are the files? |
| `canonical_dictionary` | Which number belongs to which predictor? |
| `resolution_multiplicity_definition` | What exactly do the four counting maps count? |

### What is usual for the species: `model_reference`

This table is the heart of the run. It has one row for each predictor. All the maps follow from this table and the climate rasters.

| Column | What it holds |
|:--------------------------------|:-------------------------------------|
| `mu` | The usual value. |
| `sd_lower`<br>`sd_upper` | One step on the low side, and one step on the high side. |
| `n_lower`<br>`n_upper` | The number of records on each side. |
| `sigma_global` | The spread of all the records together. |
| `raw_tail_scale_lower`<br>`raw_tail_scale_upper` | The two steps before they were drawn towards the spread of all the records. |
| `shrink_weight_lower`<br>`shrink_weight_upper` | How much the own step of a side counts. The value 0.9 means 90%. |
| `fallback_lower`<br>`fallback_upper` | `TRUE` if a side had fewer than 5 records and uses the spread of all the records. |

The other columns repeat the steps under their technical name (`tail_scale_lower`, `tail_scale_upper`), give the number of records (`n`) and name the method.

> **Example.** In the row of `Bio1`, `mu` is 12, `sd_lower` is 2 and `sd_upper` is 4. So the usual temperature is 12 °C. One step to the cold side is 2 °C, and one step to the warm side is 4 °C.

**Why is it good to open this table first?** Because it shows at once whether the records make sense. If the usual temperature of a mountain bird is 25 °C, something has gone wrong with the records or with the rasters. Then it is too early to look at the maps.

### How often each predictor leads: `pixel_counts_…`

There are four of these tables, one for each map that names a predictor. Every row is one predictor, and the most frequent one comes first. `pixel_count` is the number of pixels where it leads, and `percentage` is its share.

Two things are good to know:

- The percentages describe only the pixels with a clear answer. Pixels with a tie are not part of them. If half of the map is tied, 12% means "12% of the other half".
- They are shares of the *pixels*, and not of the *area*. Pixels in the north are a little smaller than pixels in the south. The [Workflow](workflow.md#x.-after-the-run-how-much-of-the-area) page explains this and shows how to work out shares of the area.

### How the run was made: `run_settings`

This table writes down every rule, the paths and fingerprints of the files, and the versions of R and `terra`. It answers the question "how did we make this map?", even years later. The [Reproducibility](reproducibility.md) page explains it.

### Two short text files

Next to the two folders, there are two text files:

- The file that ends in `sessionInfo.txt` lists R and all the packages with their versions.
- The file that ends in `RUN_COMPLETE.txt` is written last of all. If it is there, the run reached the end, and all the maps and tables are complete.

---

## Opening the results in R

The maps open in QGIS and in other map programs. In R, a few lines are enough:

```r
library(terra)

folder <- "C:/VERA/Results_Core/Sitta_krueperi_36_outputs/Skr_36/rasters/core"

mean_vrs <- rast(file.path(folder, "Skr_36_mean_vrs.tif"))
plot(mean_vrs)
```

**What do all 17 maps say about one place?** This is often the best way to understand a result. The next lines ask for Erzurum (longitude 41.28, latitude 39.91). For another place, we only change the two numbers.

```r
files <- list.files(folder, pattern = "\\.tif$", full.names = TRUE)
place <- vect(cbind(41.28, 39.91), crs = "EPSG:4326")

for (f in files) {
  answer <- extract(rast(f), place, ID = FALSE)[1, 1]
  cat(basename(f), ":", as.character(answer), "\n")
}
```

R writes one line for each map. `NA` means that the map is empty at this place.

---

## Questions that often come up

**1. Is VERA a species distribution model?**

No. A species distribution model estimates where a species may occur. VERA asks another question: how, and in which direction, does the climate of a place differ from the climate at the records? The two go well together. A model may say that a region is unsuitable. VERA can then show which climate variables stand out there.

**2. How many records do we need?**

At least 20 must be left after the cleaning, each with a value for every predictor. Otherwise the script stops. But 20 is a lower limit and not a goal. It also matters that there are records on both sides of the usual value. A side with fewer than 5 records cannot have its own step.

**3. Should we use 19 or 36 predictors?**

The 19 predictors (scripts `03` and `05`) are ready to download and enough for a first look. The 36 predictors (scripts `04` and `06`) also describe moisture, evaporation and warmth in more detail. If we compare several species, we use the same set for all of them.

**4. Why are large areas empty on the map of the leading predictor?**

Two or more predictors share the first place there. Usually all of them have reached the cap of 16. The map `cap_status` shows these pixels as `multi_cap_unresolved`, and the counting map says how many predictors take part.

**5. Does a high score mean that the species cannot live there?**

No. It means that the climate is different from the climate *at the records*. The species may live there without anybody having recorded it. Or it could live there, but it has never reached the place.

**6. Two related predictors lead side by side. Which one is right?**

Both. `Bio12` (yearly rainfall) and `CMI` (climatic moisture index) are a good example. Where less rain falls, the moisture index is lower too. It is better to read such neighbours as one theme, here *dryness*, than to ask which of them came first.

**7. Can we compare two species?**

Yes, if both runs use the same predictors and the same study area. But one thing is important. A step belongs to one species. If all the records of a species lie in a very similar climate, one step is small. Then the same place can get a high score for this species and a low score for another one. This is not a mistake. It shows that the two species were recorded under different ranges of climate.

**8. Why did the maps change when we added new records?**

Because the usual values and the steps come from the records. New records from a new kind of climate move the average, and they usually make the steps wider. So we always say which records a map was made from.

---

## Next steps

- The **[Tutorial](tutorial.md)** reads these maps slowly, with a real bird.
- The **[Workflow](workflow.md#inside-the-calculation)** page shows how every number is calculated.
- The **[Reproducibility](reproducibility.md)** page explains how to keep and share a run.
- Questions are welcome in the [issue tracker](https://github.com/gok-wolf/VERA-climate-diagnostics/issues) of the repository.
