---
title: "Reproducibility"
subtitle: "How the same data give the same maps again, and how others can check it"
description: "What VERA writes down by itself, what is left for us, and why it is worth the effort."
image: figures/vera-brand-banner.png
toc: true
toc-depth: 3
page-layout: full
title-block-banner: true
lightbox: true
---

*Reproducible* means: another person takes the same records, the same rasters and the same scripts, and gets the same maps. This page explains what VERA does for this by itself, and what is left for us.

**Why does this matter?** Imagine that a reader writes to us two years from now and asks: "How did you make this map?" Without notes, we have to guess. Which records did we use? Which version of the rasters? Was the cap 16 or 25? A map without this information is like a cake without its recipe. It may be very good, but nobody can bake it again.

> **In short.** The rules of the calculation are fixed. Every run checks its files, writes into its own folder and keeps a diary. Our part is to note where the records and the rasters came from, and to keep everything together.

---

## What VERA does by itself

### 1. The rules are the same for everybody

The calculation uses seven fixed numbers. They stand in the run script, below the block that we edit.

| Setting | Value | What it does |
|:----------------------|:---------|:-----------------------------------------|
| `min_tail_n` | 5 | If one side of the usual value has fewer records than this, it uses the spread of all the records. A whole run needs four times as many, which is 20. |
| `shrinkage_k` | 10 | It decides how strongly a side with few records is drawn towards the spread of all the records. With 10 records on a side, both count half. |
| `cap` | 16 | The highest score. It stands for four steps. |
| `equality_tolerance` | 1e-12 | Two scores that differ by no more than this count as equal. (1e-12 means 0.000000000001.) |
| `signal_epsilon` | 0 | A pixel has a leader only if its highest score is above this value. |
| `min_valid_frac` | 0.50 | A pixel needs data for at least half of the predictors: 18 of 36, or 10 of 19. |
| `directional_scale_floor` | 1e-6 | The smallest possible step. A step can never be zero, because the calculation divides by it. (1e-6 means 0.000001.) |

**Are these the only right numbers?** No. They are sensible defaults and not laws of nature. What matters is that they stay the same. If one person used a cap of 16 and another person a cap of 25, nobody could say why their maps differ. Is it the species, or is it the rule?

### 2. Nothing is left to chance

Some methods use random numbers, so every run gives a slightly different result. VERA uses none. With the same files, every run gives the same maps, however often we repeat it.

### 3. Important files have a fingerprint

A fingerprint is a short code that the computer works out from the content of a file. The technical name is *checksum*, and VERA uses the kind that is called MD5. The same content always gives the same code. The smallest change gives a completely different one:

| Content of the file | Fingerprint (MD5) |
|:--------------------|:---------------------------------------------|
| `VERA` | `5a1186a3379b3559920ecf7bafd3a084` |
| `Vera` | `74fdd90e54461399c878caeb90b3d2e2` |

Before a run begins, the run script takes the fingerprint of two files: the engine `core_vera_attribution_module.R` and the list of predictors `canonical_predictor_dictionary.csv`. It compares them with the right ones. If only one letter has changed, the run stops.

**Why does it not check the run script as well?** Because the run script is meant to change. We write our own paths into it, so its fingerprint is different on every computer. The run only writes this fingerprint down. In this way we can still find out later which script was used.

**Can a fingerprint change although we have changed nothing?** Yes. Some editors change invisible characters when they save a file, for example at the end of every line. We do not see this, but the fingerprint does. A fresh copy from the repository solves the problem.

<details>
<summary><strong>Show how to check the two fingerprints in R</strong></summary>

```r
tools::md5sum("C:/VERA/scripts/core_vera_attribution_module.R")
tools::md5sum("C:/VERA/scripts/canonical_predictor_dictionary.csv")
```

The right answers for the current version are:

- engine: `f748f84dcb6d347a3d8a56c1fbd8cdd1`
- list of predictors: `7be933e7cf54f627246dbfc532cdbfb8`

</details>

### 4. Every run gets its own folder

VERA writes only into a new, empty folder. If there are already files in it, the script stops.

**Why is it so strict?** Imagine that ten maps in a folder come from today and seven from last week. All the names look right, but the maps do not belong together, and nobody can see it. An empty folder makes this mistake impossible.

### 5. Every run keeps a diary

We do not have to remember what we did, because the run writes it down:

| Question | Where the answer is |
|:------------------------------------------|:-----------------------------|
| Which rules, files, fingerprints and versions were used? | `run_settings.csv` |
| Which records were left at the end? | `retained_occurrences.csv` |
| What was usual, and how large were the steps? | `model_reference.csv` |
| Which maps were written, and how large are the files? | `raster_manifest.csv` |
| Which version of R and which packages were loaded? | `sessionInfo.txt` |
| Did the run reach the end? | `RUN_COMPLETE.txt` |

(All of these names begin with the code of the run, for example `Skr_36_`.)

The last file is the most important one. The script writes it only after it has found all 17 maps and all 10 tables. If it is missing, the run stopped on the way. Then we do not use its maps, even if some of them look finished.

The drawing script `core_vera_render.R` never touches any of these files. It only reads the maps and puts its pictures into a folder of their own.

---

## Trying other values

How much does a result depend on the fixed numbers? This is a good question, and we can test it. We change one number, run the script again and compare the two results. If both tell the same story, the result is solid. If they do not, our readers should know.

1. **We copy the run script and give the copy a new name**, for example `04_test_cap_9.R`. The original stays as it is, and nobody will mistake the test for the normal run.
2. **We write this new name into `driver_file`.** Then the run notes the fingerprint of the right script.
3. **We choose a new results folder in `output_base`**, for example `C:/VERA/Results_test_cap_9`. The test and the normal run stay apart.
4. **We change one number in the list `cfg`**, for example `cap = 9`. Only one, because with two changes we could not say which of them moved the map.

Useful values for a test are a cap of 9 or 25, which means three or five steps, and a `shrinkage_k` of 5 or 20, which means a weaker or a stronger pull.

The run writes the changed number into `run_settings.csv`. So we can still recognise the test years later.

---

## Are two results really the same?

Two people run the same files on two computers. How can they compare their maps?

It is not enough to compare the fingerprints of the map files. A GeoTIFF also holds technical details, for example how it was compressed. These details can differ between two computers although every number on the map is the same. So we compare the numbers. In this example, the second run was written into `C:/VERA/Results_check`:

```r
library(terra)

first  <- "C:/VERA/Results_Core/Sitta_krueperi_36_outputs/Skr_36/rasters/core"
second <- "C:/VERA/Results_check/Sitta_krueperi_36_outputs/Skr_36/rasters/core"

for (f in list.files(first, pattern = "\\.tif$")) {
  a <- values(rast(file.path(first, f)))
  b <- values(rast(file.path(second, f)))
  cat(f, ":", isTRUE(all.equal(a, b)), "\n")
}
```

R writes `TRUE` for every map that holds the same numbers. A `FALSE` means that something was different: the records, the rasters or one of the rules. Then the two `run_settings.csv` files are a good place to look first.

---

## What is left for us

VERA writes down which files it used. But it cannot know where these files came from. This part is our job.

- **The records.** Where did they come from, and on which day did we download them? GBIF gives every download its own DOI, and we keep it. We also note how many records were left after each round of cleaning.
- **The rasters.** Which source, which version, which pixel size and which years? For example: WorldClim 2.1, 2.5 minutes, averages for 1970–2000.
- **The scripts.** We keep our own copy of the run script, with our paths in it. We keep the cleaning script as well, because the list of records depends on it.
- **The packages.** The file `sessionInfo.txt` lists their versions. The package `renv` goes one step further. Its command `renv::snapshot()` writes all the versions into a small file. With this file, another computer can install exactly the same versions.

### Where can we keep everything?

Climate rasters are often too large for GitHub. Archives such as [Zenodo](https://zenodo.org) and [Dryad](https://datadryad.org) are made for data. They give every data set a DOI.

**Why is a DOI better than a link?** Because web pages move and disappear. A DOI is a permanent address, and it still leads to the data when the web page is long gone.

### When the places must stay secret

Some species are in danger if people know exactly where they live. Rare orchids and birds of prey are examples. For such species, we do not publish the exact coordinates.

Three files of a run show them, so we leave these files out:

- the table `retained_occurrences.csv`,
- the table `occurrence_vrs_partition.csv`, which the drawing script writes,
- the picture `retained_occurrence_records.png`, and its version without a key.

There is good news too. From the records, the calculation needs only the usual values and the steps. They are in `model_reference.csv`, and this table contains no places. So others can still calculate all the maps again, without knowing where the species lives.

<details>
<summary><strong>Show the R code that calculates the maps from the table alone</strong></summary>

```r
library(terra)
terraOptions(datatype = "FLT8S")

source("C:/VERA/scripts/core_vera_attribution_module.R")

# the table with the usual values and the steps
steps <- read.csv("C:/VERA/Results_Core/Sitta_krueperi_36_outputs/Skr_36/csvs/core/Skr_36_model_reference.csv")

# the list of predictors, and the climate rasters in the same order
list_all <- load_canonical_dictionary("C:/VERA/scripts/canonical_predictor_dictionary.csv")
list_run <- dictionary_subset(list_all, steps$variable)

folder  <- "C:/VERA/Variables/Turkiye_Current_Bioclimatics_and_Envirems"
climate <- rast(file.path(folder, paste0(steps$variable, ".tif")))
names(climate) <- steps$variable

# the same calculation as in the run
maps <- calc_attribution(climate, steps, list_run, cap = 16, tol = 1e-12)
plot(maps$mean_vrs)
```

</details>

---

## A short list before we share a run

- [ ] The file `RUN_COMPLETE.txt` is there.
- [ ] We have noted the source, the date and the DOI of the records.
- [ ] We have noted how many records were left after each round of cleaning.
- [ ] We have noted the source, the version and the years of the climate rasters.
- [ ] Our copies of the cleaning script and of the run script are in the archive.
- [ ] The tables `run_settings.csv` and `model_reference.csv` are in the archive.
- [ ] No file shows a place that must stay secret.

---

## For people who work on the repository

Every time somebody uploads a change, GitHub makes two checks by itself:

1. **Are the scripts the ones on our list?** GitHub takes the fingerprint of every script (here of the longer kind SHA-256) and compares it with `metadata/script_manifest.csv`.
2. **Can R read the scripts?** R does not run them here. It only looks for mistakes such as a missing bracket.

So a script never changes alone. Some other files change with it:

| What changes | What we update with it |
|:---------------------------------|:------------------------------------------|
| Any script | Its fingerprint in `metadata/script_manifest.csv`, and a line in `CHANGELOG.md`. |
| The engine or the list of predictors | The same two files, and the fingerprints in the run scripts (`expected_module_md5` and `expected_dictionary_md5`) and on this page. |
| A script gets a new name, or a new one is added | The same two files, the list in `tests/smoke_test.R`, and the names on this website. |
| A script needs a new package | The same two files, and `metadata/package_requirements.csv`. |

**Why so much care?** Because a new rule makes a new version. It is never a quiet repair. Old results keep their old version, and so everybody can see which rule belongs to which map.

---

## Next steps

- The **[Tutorial](tutorial.md)** goes through a complete run with a real bird.
- The **[Workflow](workflow.md)** page shows every step of the calculation.
- The **[Output guide](outputs.md)** explains the files that are named here.
- Reports of a run that gave a different result are very welcome in the [issue tracker](https://github.com/gok-wolf/VERA-climate-diagnostics/issues).
