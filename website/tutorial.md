---
title: "Core VERA Tutorial"
subtitle: "A step-by-step worked example using Krüper's nuthatch (Sitta krueperi)"
description: "A slow, plain-language guide: what we do, why we do it, and how to read every map."
image: figures/vera-brand-banner.png
toc: true
toc-depth: 3
page-layout: full
title-block-banner: true
lightbox: true
---

This page explains Core VERA slowly, from the first record to the last map. It is written for people who are new to the method. We say what we do and, above all, **why** we do it. There are many small examples and no formulas. (The formulas are drawn one by one on the [Workflow](workflow.md) page, for anyone who wants them.)

![VERA — Variable Ecological Restriction Analysis.](figures/vera-brand-banner.png){fig-alt="VERA project banner." fig-align="center" width="65%"}

---

## What does VERA do?

A species is recorded in some places and not in others. The places where it was recorded have a climate: a certain warmth, a certain amount of rain, a certain difference between summer and winter. **Variable Ecological Restriction Analysis (VERA)** takes the climate of these places as its measure. Then it looks at every other place on the map and asks: *how different is the climate here?*

We all do this when we travel. We know the weather of our home town. In a new place we notice at once that it is much drier, or that the nights are colder. VERA makes the same comparison for a species. The records are the home town, and every pixel of the map is a place to visit.

The basic calculation is called **Core VERA**, and it is what this page explains. For every pixel, it answers four questions:

1. **Magnitude:** How different is the climate here from the climate at the records?
2. **Identity:** Which climate variable differs the most?
3. **Direction:** Is that variable higher (**TooHigh**) or lower (**TooLow**) than at the records?
4. **Resolution:** Is there one clear leader, or do two or more variables share the first place?

**Why four answers and not one?** Because a single number hides too much. "This place is very different" tells us little. "This place is very different, and the winter cold stands out" tells us much more. And sometimes the honest answer is: "Several things are very different here, and we cannot say which one comes first." Four separate answers can say all of this.

> **What VERA does not tell us.** VERA compares climates. It does **not** estimate occurrence probability, habitat suitability, physiological tolerance or causal range limits. The names TooHigh and TooLow only say on which side of the average a value lies. They do not say that it is too much or too little for the species to live.

---

## Words we will use

A few words come back again and again. The last column shows the technical name, because the other pages of this site use it.

| Word | What it means here | Technical name |
|:-------------|:------------------------------------------------|:-------------------------|
| **Raster** | A digital map made of small squares, like a photo. Every square holds one number, for example the yearly rainfall. | raster, GeoTIFF |
| **Pixel** | One of these small squares. | pixel, cell |
| **Record** | One place where the species was seen. | occurrence record |
| **Predictor** | One climate variable, such as the yearly rainfall. Every predictor has its own raster. | predictor |
| **Quarter** | Three months in a row. The *driest quarter* is the driest three months of the year. | quarter |
| **Usual value** | The average of one predictor at all the records. | occurrence mean |
| **Step** | The typical distance between the records and the usual value. We measure it separately on the low side and on the high side. | directional breadth |
| **Score** | A number that shows how far one predictor is from its usual value at one pixel. Zero means no difference. | Variable Restriction Score (VRS) |
| **Cap** | The highest possible score, which is 16. | score cap |
| **Leader** | The predictor with the highest score at a pixel. | Primary Restrictor |
| **Tie** | Two or more predictors share the highest score. | co-dominance |
| **Resolution** | How clear the answer is: one leader, or a tie. (Here it does not mean the pixel size of the map.) | resolution |

The word *restrictor* is only a name for a predictor that leads the comparison. It does not prove that this predictor limits the species.

---

## The idea, explained with small numbers

### What is usual for the species?

We start with a single predictor: the average temperature of the year. The numbers in this example are invented, so that the counting stays easy.

Imagine that we read this temperature at all the places where a bird was recorded. The average is **12 °C**. This is the *usual value* for our bird.

Of course, not every record has exactly 12 °C. Some places are colder and some are warmer. So we also measure how far the records typically lie from the average, and we do it twice:

- The records on the **cold side** are typically **2 °C** colder than the average.
- The records on the **warm side** are typically **4 °C** warmer than the average.

We call such a typical distance one **step**. For this bird, one step to the cold side is 2 °C, and one step to the warm side is 4 °C.

**Why do we measure the two sides separately?** Because species rarely spread evenly around their average. This bird was recorded in places that are quite a bit warmer, but only in places that are a little colder. One common step for both sides would hide this difference.

### From a distance to a score

Now we look at two pixels of the map:

- **Pixel A has 8 °C.** It is 4 degrees colder than usual. One step to the cold side is 2 °C, so pixel A is **2 steps** away.
- **Pixel B has 16 °C.** It is 4 degrees warmer than usual. One step to the warm side is 4 °C, so pixel B is only **1 step** away.

Both pixels differ from the average by 4 degrees. Still, pixel A is further from what we know about the bird.

To get the score, we multiply the number of steps by itself, and we stop at 16:

| Steps away from usual | 0 | 1 | 2 | 3 | 4 | 5 | 6 |
|:----------------------|----:|----:|----:|----:|----:|----:|----:|
| **Score** | 0 | 1 | 4 | 9 | 16 | 16 | 16 |

So pixel A gets a score of 4, and pixel B gets a score of 1.

**Why do we multiply the steps by themselves?** There are two reasons. First, the score is then never negative, so a cold difference and a warm difference cannot cancel each other out in an average. Second, small differences stay small and large differences stand out.

**Why do we stop at 16?** A score of 16 means four steps, and four steps are already far beyond most records. Further out, the records can tell us very little about the difference between five steps and nine. There is also a practical reason. Without a stop, one extreme predictor could outweigh all the others in the average. We call this highest score the **cap**.

### One pixel, five predictors

A real run uses 19 or 36 predictors. Here we take one pixel and only five predictors, so that we can do everything by hand. These numbers are invented too.

| Predictor | Usual | One step | Pixel | Steps away | Score |
|:------------------------------------|---------:|---------:|---------:|----------:|------:|
| Yearly rainfall (`Bio12`) | 700 mm | 100 mm | 400 mm | 3 below | **9** |
| Temperature seasonality (`Bio4`) | 700 | 50 | 800 | 2 above | **4** |
| Lowest winter temperature (`Bio6`) | −2 °C | 3 °C | −5 °C | 1 below | **1** |
| Average temperature (`Bio1`) | 12 °C | 2 °C | 10 °C | 1 below | **1** |
| Daily temperature range (`Bio2`) | 11 °C | 1 °C | 11 °C | 0 | **0** |

: {.sm}

The column *One step* shows the step on the side where the pixel lies. Let us read the first line together. At the records, the yearly rainfall is 700 mm on average. One step to the dry side is 100 mm. Our pixel gets only 400 mm. That is 300 mm less, so it is 3 steps below, and 3 × 3 = 9.

*Temperature seasonality* in the second line shows how much the temperature changes during the year. A high value means a large difference between summer and winter.

From this small table we can already answer all the questions that the maps answer:

| Question | Answer for this pixel | Name of the map |
|:--------------------------------------------|:-------------------------------|:---------------------------|
| How different is the climate on average? | 9 + 4 + 1 + 1 + 0 = 15, and 15 ÷ 5 = **3** | Mean VRS |
| How different is the most different predictor? | **9** | Maximum VRS |
| How close is the pixel to usual, if 1 means "the same as usual"? | 1 ÷ (1 + 3) = **0.25** | Variable Proximity Index (VPI) |
| Did a score reach the cap of 16? | **No** | VRS Cap Status |
| Which predictor comes first? | **Yearly rainfall** | Primary Restrictor |
| Which one comes second? | **Temperature seasonality** | Secondary Restrictor |
| How close is the second to the first? | 4 is **44%** of 9 | Primary Runner-Up Proximity |
| How close is the third to the second? | 1 is **25%** of 4 | Secondary Runner-Up Proximity |
| Which predictor leads on the high side? | **Temperature seasonality** | TooHigh Restrictor |
| Which predictor leads on the low side? | **Yearly rainfall** | TooLow Restrictor |
| Is there one clear leader? | **Yes** | Primary Resolution |

In one sentence: *this pixel is much drier than the places where the bird was recorded, and its seasons differ more.*

### When two predictors share the first place

Now we make the pixel more extreme. Its yearly rainfall is only 200 mm, which is 5 steps below. Its temperature seasonality is 1000, which is 6 steps above. Without the cap, the scores would be 25 and 36. With the cap, both are 16. The first place is shared.

VERA does not choose one of them. The Primary Restrictor stays empty at this pixel (`NA`), and other maps tell us that two predictors share the first place.

**But 36 is more than 25. Is that not a winner?** On paper, yes. But both values lie far outside everything that we know about the bird. We do not want to build a map on a ranking that the records cannot support.

**Then why not simply pick one?** Because the choice would be ours and not the data's. We could take the predictor that comes first in the list, but another order of the list would then give another map. An empty pixel with a clear reason is more honest than a name chosen by chance.

There is one more thing to notice. The rainfall is *lower* than usual, and the seasonality is *higher* than usual. They are on different sides. So the TooLow map still has one clear leader here (rainfall), and the TooHigh map has one too (seasonality). This is why a pixel can be empty on the Primary map and still have a colour on another map. We will meet this again in eastern Türkiye.

---

## What we need

Three things are enough: records, climate rasters and R.

**1. The records of the species.** They come in a CSV file, which is a simple table. Every row is one record, and two columns are named `Longitude` and `Latitude`. It looks like this (the three rows are invented):

```text
Longitude,Latitude
30.52,36.91
31.07,37.35
26.94,39.71
```

The coordinates are in decimal degrees (WGS84), the form that phones and GPS devices use. The two names start with a capital letter because the cleaning script looks for exactly these names. A file from GBIF, for example, calls them `decimalLongitude` and `decimalLatitude`, so we rename these two columns first.

At least **20 records** with a value for every predictor must remain at the end. An average that rests on a handful of points is not reliable.

**2. The climate rasters.** There is one GeoTIFF file for each predictor, 19 or 36 in total. Stage 1 explains them.

**3. R and two packages.** `terra` reads and writes the maps, and `dplyr` works with the tables:

```r
install.packages(c("terra", "dplyr"))
```

The scripts are in the `scripts` folder of the [GitHub repository](https://github.com/gok-wolf/VERA-climate-diagnostics). The green **Code** button there offers **Download ZIP**, which brings all of them at once. The scripts expect these folders on the disk:

- `C:/VERA/scripts` holds the R scripts.
- `C:/VERA/Variables` holds the climate rasters. In our example they are in the subfolder `Turkiye_Current_Bioclimatics_and_Envirems`.
- `C:/VERA/Occurrences/Raw` holds the records as we found them.
- `C:/VERA/Occurrences/Edited` holds the records after cleaning.
- `C:/VERA/Results_Core` is the place where the results will appear.

Other folders work just as well. Then the paths at the top of the scripts change too, because R looks only where we tell it to look.

### The bird in our example

The rest of this page follows a real example: **Krüper's nuthatch** (*Sitta krueperi*), a small bird of pine and other conifer forests. It lives in Türkiye, on the Greek island of Lesbos and in the Caucasus ([BirdLife International](https://datazone.birdlife.org/species/factsheet/kruepers-nuthatch-sitta-krueperi)).

**Why this bird?** Because its records are uneven. In our data there are many records in the west, the south and the north of Türkiye, but hardly any in the east. So the maps show both kinds of places: some that are close to the records, and some that are far from them.

One thing is good to know from the start. Our rasters cover only Türkiye, so the example uses only the records from Türkiye. "Usual" on this page means "usual at the records in Türkiye". The same is true for every species: if a part of the range is missing from the records, VERA cannot know about it.

---

## Stage 1 — Preparing the climate predictors

Core VERA can work with two sets of predictors:

- **19 predictors:** the bioclimatic variables of [WorldClim](https://worldclim.org/data/worldclim21.html) (`Bio1`–`Bio19`). They describe temperature and rainfall: yearly values, the warmest and coldest months, the wettest and driest quarters. They can be downloaded ready-made, so this is the easiest way to start.
- **36 predictors:** the same 19 plus 17 variables from [ENVIREM](https://doi.org/10.1111/ecog.02880). The new ones describe things that the first set shows only indirectly: how much water the air can draw from soil and plants, how moist the climate is as a whole, and how much warmth adds up during the year.

**Why are there two sets?** The small set is quick to prepare and answers simple questions, such as "colder or drier?". The large set gives a finer picture. In this example we use all 36.

**Which years do the climate numbers describe?** They are averages for the years 1970–2000. So "the climate at a record" means the average climate of the place. It does not mean the weather on the day when the bird was seen.

The table shows the short code of every predictor. We will meet these codes again on the maps.

![Predictor inventory for the 36-variable VERA profile: 19 WorldClim bioclimatic variables and 17 retained ENVIREM variables.](figures/vera-predictor-inventory.png){fig-alt="Table listing the 19 WorldClim and 17 ENVIREM variables used in the 36-predictor VERA profile." fig-align="center" width="100%"}

**Why do the file names matter?** Because the run script finds every raster by its name. It looks for `Bio1.tif`, but WorldClim calls this file something like `wc2.1_2.5m_bio_1.tif`. It looks for `AP.tif`, but the `envirem` package calls it `annualPET.tif`. So we put all the rasters into one folder and give them the short codes from the table.

**Where do the 17 ENVIREM rasters come from?** The script `01_envirem_generation.R` makes them from monthly temperature and rainfall rasters. It needs one more package, `envirem`, and it finds the monthly files by the words `prec`, `tmin`, `tmax` and `tavg` in their names. It writes 18 files, and we use 17 of them. We leave out `monthCountByTemp10`, because it only counts months. It can be 7 or 8, but never 7.4. The other predictors change smoothly from place to place, and VERA is built to measure smooth distances.

<details>
<summary><strong>Show the R code that gives the 17 ENVIREM files their short codes</strong></summary>

```r
codes <- c(
  aridityIndexThornthwaite = "AIT",
  annualPET = "AP",
  climaticMoistureIndex = "CMI",
  continentality = "CNT",
  embergerQ = "EQ",
  growingDegDays0 = "GD0",
  growingDegDays5 = "GD5",
  maxTempColdest = "MaTCM",
  meanTempColdest = "MeTCM",
  meanTempWarmest = "MeTWM",
  minTempWarmest = "MiTWM",
  PETColdestQuarter = "PETCoQ",
  PETDriestQuarter = "PETDrQ",
  PETseasonality = "PETs",
  PETWarmestQuarter = "PETWaQ",
  PETWettestQuarter = "PETWeQ",
  thermicityIndex = "TI"
)

# from: the folder that script 01 wrote to
# to:   the folder where Core VERA looks for its predictors
from <- "C:/VERA/Variables/Turkiye_Envirems"
to   <- "C:/VERA/Variables/Turkiye_Current_Bioclimatics_and_Envirems"

file.copy(file.path(from, paste0(names(codes), ".tif")),
          file.path(to,   paste0(codes, ".tif")))
```

R answers with one `TRUE` for every file that it copied. A `FALSE` means that a file was not found, or that a file with this name is already there.

</details>

**Why must all the rasters fit exactly on top of each other?** Imagine 36 transparent sheets in a pile, one for each predictor. VERA pushes a needle through the whole pile and reads 36 numbers at the same point. If one sheet has slipped, the needle reads the rainfall of one valley together with the temperature of the next mountain. So all the rasters need the same coordinate system, the same pixel size and the same edges. The run script checks this. If one sheet does not fit, it stops.

---

## Stage 2 — Cleaning the occurrence records

### Why do we clean the records?

VERA takes the usual values and the steps directly from the records. Nothing in between can repair a mistake. Two small examples show what can go wrong.

> **Example 1: one wrong point.** Ten records all have 12 °C, so the average is 12 °C. Now one wrong record slips in, from a place with 30 °C. The average jumps to 13.6 °C, and the warm side suddenly looks very wide. Nothing has changed for the bird. Only our list has changed, and every map changes with it.

> **Example 2: many people in one place.** A park near a big city has 500 records, because many birdwatchers go there. A quiet mountain forest has only one. If we keep them all, the climate of the park counts 500 times. The average then tells us where *people* like to go, and not where the bird lives.

### What the cleaning script does

The script `02_occurrence_preparation.R` cleans the list in three rounds. It saves the list again after every round and tells us how many records are left. In this way nothing disappears without a trace.

**First, we remove points without climate data.** Some points fall into the sea or outside the map. Often the reason is harmless. Suppose a record from a beach on the south coast, at latitude 36.65, was rounded to 36.6. The new point lies more than 5 km further south, in the sea. Our rasters have no temperature and no rainfall there, so this point can tell us nothing.

**Second, we keep one record per pixel.** When ten people report the bird from the same forest, their records often fall into the same pixel. All ten then have exactly the same climate numbers. They tell us nothing new, but they would count ten times. So we keep only one of them. Now every *place* counts once, no matter how many people visited it.

**Third, we take a second look at the most remote points.** A record far away from all the others can be an exciting discovery. It can also be a typing error, or a bird that escaped from a cage. The script measures how far each record lies from the centre of all the records, and it sets aside the 3% that are furthest away. It also looks at the shape of the whole group. If the records stretch from west to east, a point far to the north is more surprising than a point equally far to the east.

**Is the third round always right?** No, and this is why we treat it as a choice. It can also remove true records at the edge of the range, and these are valuable, because they show how far the species really goes. When we do not know where the records came from, this round protects the average. When we trust our sources, we can leave it out. The list from the second round (`Sitta_krueperi_THINNED.csv`) then goes into the `Edited` folder under the name `Sitta_krueperi.csv`, because the run script looks for it there.

> **Keep the numbers.** It helps to write down how many records were left after each round. Readers can judge the maps better when they know what the average was built from.

### The records on a map

![Records of Krüper's nuthatch kept after cleaning.](figures/occurrence_map.png){fig-alt="Map of 992 records of Sitta krueperi in Türkiye: 892 small pale dots and 100 large dark dots. The dots follow the west, the south coast and the north. Only a few dots lie in the east." fig-align="center" width="85%"}

Every dot is a place where Krüper's nuthatch was recorded and which passed the cleaning. There are **992** of them. The map has no borders, but the dots themselves draw the west, the south coast and the north of Türkiye.

These 992 dots are everything that VERA knows about the bird. It reads the 36 climate numbers at every dot. From these numbers it works out the usual values and the steps.

**Why do the dots have two sizes and two colours?** After the run, every pixel has an average score (Mean VRS), and so the pixels with records have one too. We can then ask: at which of its own places does the bird have an unusual climate?

- The **small pale dots** are the 892 records with the lower values, up to 2.107. The map calls this number *Empirical Q90*. It is simply the border between the lower 90% and the upper 10%.
- The **large dark dots** are the 100 records with the highest values. The bird was recorded there too, but the climate of these places is less typical of the records as a whole.

> **Example.** Look at the inland east, far from the Black Sea coast. There are only four dots, and all four are large and dark. The bird was recorded there, but in a climate that is unusual for it. Now look at the south-west coast, where many dark dots sit close together. A dark dot is not a mistake. It is a true record in a less typical climate.

The two colours are only there for our eyes. In the calculation, every record counts the same.

---

## Stage 3 — Running Core VERA

### Four scripts, one calculation

There are four run scripts. The calculation is the same in all of them. They differ only in two practical points: the number of predictors, and whether the rasters are first cut to a study area.

- `03_core_vera_single_species_no_shape.R` uses 19 predictors and cuts nothing.
- `04_core_vera_single_species_36_no_shape.R` uses 36 predictors and cuts nothing.
- `05_core_vera_single_species.R` uses 19 predictors and cuts the rasters with a polygon.
- `06_core_vera_single_species_36.R` uses 36 predictors and cuts the rasters with a polygon.

For Krüper's nuthatch we use script `04`. We have all 36 predictors, and our rasters already end at the border of Türkiye, so there is nothing left to cut.

Scripts `05` and `06` are for rasters that are larger than the study area. They read the border from a shapefile (`shape_file`) and ignore everything outside it, records included. For rasters that still cover the whole world, the setting `crop_to_mask = TRUE` also cuts the empty space away, which saves time.

**Why does the study area matter?** Because percentages depend on it. "This predictor leads on 12% of the map" means one thing for Türkiye and another thing for the whole of Europe. So when we want to compare two runs, we use the same study area for both.

### What we tell the script

At the top of the script there is a block with the name `job_cfg`. It is the only part that we edit. These lines matter most:

```r
species_code   = "Skr",
species_label  = "Sitta_krueperi",
output_base    = "C:/VERA/Results_Core",
driver_file    = "C:/VERA/scripts/04_core_vera_single_species_36_no_shape.R",
occurrence_dir = "C:/VERA/Occurrences/Edited",
predictor_dir  = "C:/VERA/Variables/Turkiye_Current_Bioclimatics_and_Envirems",
```

- `species_code` is a short nickname. Every result file starts with it, so we can always see which species a file belongs to.
- `species_label` is the full name, with an underscore instead of a space. The script uses it to find the records: here it looks for `Sitta_krueperi.csv`.
- The paths say where the script itself, the records and the rasters are, and where the results should go.

**Why do we leave everything below this block alone?** Because that is the calculation itself. When everybody uses the same calculation, the maps of different people and different species can be compared. The script even protects this. Before it starts, it checks the digital fingerprint (MD5) of two files: the calculation engine `core_vera_attribution_module.R` and the list of predictors `canonical_predictor_dictionary.csv`. If a single letter has changed, it stops.

To start the run, we open the script in RStudio and click **Source**, or we type one line in R:

```r
source("C:/VERA/scripts/04_core_vera_single_species_36_no_shape.R")
```

### The fixed rules, and why they are there

The engine follows a few fixed rules. There is nothing to set here, but it is good to know the reasons.

| Rule | Why |
|:------------------------------|:------------------------------|
| At least 20 records are needed. | An average that rests on fewer records is too uncertain. |
| If one side has fewer than 5 records, it uses the spread of all the records. | Three or four records cannot show us how far the species reaches on that side. |
| A side with few records is drawn a little towards the spread of all the records. | A step that rests on 8 records is less certain than a step that rests on 800. The fewer the records, the stronger the pull. |
| The highest score is 16. | One extreme predictor cannot outweigh all the others. |
| A pixel needs data for at least half of the predictors. | Otherwise its average would rest on too little information. |
| Two scores are equal only if they agree to about twelve decimal places. | Computers make tiny rounding errors. These errors must not decide who shares the first place. |

These numbers are sensible defaults. They are not laws of nature. We keep them fixed so that results stay comparable.

### What comes out

Every run writes into a new, empty folder. **Why?** If the files of two runs were mixed, nobody could say later which map belongs to which run. So the script refuses to write into a folder that already contains files.

For our bird, the folder is `C:/VERA/Results_Core/Sitta_krueperi_36_outputs/Skr_36`. It contains:

- **17 maps** (GeoTIFF files) in `rasters/core/`. These are the results.
- **10 tables** (CSV files) in `csvs/core/`. They hold the usual values and the steps, the records that were used, the settings of the run, and how often each predictor leads.
- **Two short text files.** `Skr_36_sessionInfo.txt` notes the versions of R and its packages. `Skr_36_RUN_COMPLETE.txt` is written last of all. If this file is there, the run reached the end.

### From numbers to pictures

A GeoTIFF is made for computers. It holds numbers and not colours. To get pictures, we run a second script, `core_vera_render.R`. We write the same species code, label and results folder into the `cfg` block at its top. The script then draws every map as a PNG image, together with the colour keys, and puts them into `renders/core/`.

**Why is the drawing a separate script?** Because drawing must never change a result. This script only reads the maps. We can run it as often as we like and change the size of the pictures, and the numbers underneath stay the same.

### When a script stops with a message

A red message can look frightening. But each of these messages protects us from a wrong map.

| The message says … | It means … |
|:------------------------------|:------------------------------|
| `the variable name(s) in argument geom are not in x` | The cleaning script did not find the columns `Longitude` and `Latitude`. |
| `Missing predictor rasters: AIT.tif, AP.tif` | These files are not in `predictor_dir`. Most often they are there under another name. |
| `Skr occurrence file was not found` | There is no file named `Skr.csv` or `Sitta_krueperi.csv` in `occurrence_dir`. |
| `Only 14 complete occurrence rows remain; at least 20 are required` | Too few records are left. Often many points lie outside the rasters. |
| `Production output directory already contains files` | An earlier run is still there, or an earlier run stopped half-way. We move that folder away or choose another `output_base`. |
| `VERA single-species driver not found` | The path in `driver_file` does not lead to the script. |
| `Core module MD5 does not match the frozen production module` | The engine file has changed. A fresh copy from the repository solves it. |

---

## Stage 4 — Reading the Core VERA figures

Now comes the pleasant part. A run makes 17 maps, and the four figures below show 16 of them. (The seventeenth, `valid_mask`, only marks the pixels with enough climate data.) A click brings a figure to the front. A second click makes it larger, and then we can move it with the mouse. On a phone, we use two fingers.

We read the maps in the order of the four questions: first *how different*, then *which predictor and on which side*, and at the end *how clear is the answer*.

### 1. Magnitude: how different is the climate?

![Figure 1. Magnitude, VPI, cap status and runner-up proximity for *Sitta krueperi*.](figures/Figure_1.png){fig-alt="Six maps of Türkiye showing Mean VRS, Maximum VRS, Variable Proximity Index, VRS Cap Status, and Primary and Secondary Runner-Up Proximity."}

**(a) Mean VRS** is the average of all 36 scores. Pale means close to usual, and dark means far from usual. The west and the centre are pale, and the east is darker. This fits the record map: nearly all the records lie in the west, the south and the north.

**(b) Maximum VRS** is only the highest of the 36 scores. Most of the east is very dark here. At least one predictor has reached the cap of 16 there.

**Why do we need both?** Because they tell us different things. In the east, the highest score is 16 in most places, but the average is mostly between 2 and 6. So some predictors are very far from usual there, while many others are not. With the maximum alone, the east would look completely foreign. With the average alone, we would miss how far the leading predictors really are.

**(c) Variable Proximity Index (VPI)** shows the same information as (a), but turned around. A value of 1 would mean "exactly as usual", and values close to 0 mean "far from usual". So on this map the *dark* places are the close ones. Look at the thin dark line along the south coast. These are the Taurus Mountains, where many of the records lie.

**Why do we turn it around?** Because the two maps have different strengths. The VPI map shows small differences near the records more clearly. The Mean VRS map shows differences between far places more clearly.

> **Careful.** A high VPI does not mean "good habitat". It only means that the climate is similar to the climate at the records. A valley can have a very familiar climate and not a single tree, and this bird needs trees.

**(d) VRS Cap Status** shows where scores reached the cap. `Below-cap` means that no predictor reached 16. `Sole-cap` means that exactly one did. `Multi-cap unresolved` means that two or more did, so they share the first place. The west is below the cap almost everywhere, and most of the east is multi-cap.

**Why do we show this?** Because the cap is a rule that we made. Readers should be able to see where it was used.

**(e) and (f) Runner-Up Proximity** show how close the race is. We can think of a race at every pixel: the predictors are the runners, and the one that differs most from usual comes first. Map (e) compares the second predictor with the first, and map (f) compares the third with the second. A value of 95% means that the two are almost level. A value of 25% means that the leader is far ahead. Dark green is a close race, and most of the map is dark green.

**Why is this useful?** Suppose rainfall leads at a pixel. If the second predictor stands at 95%, it is nearly as important as rainfall, and we should not tell a story about rainfall alone. If it stands at 25%, rainfall really stands out.

The white areas in (e) and (f) are places where the first place is shared. Without a single leader, the question "how close is the second?" has no answer.

### 2. Identity and direction: which predictor leads, and on which side?

![Figure 2. Primary, Secondary, TooHigh and TooLow Restrictors for *Sitta krueperi*.](figures/Figure_2.png){fig-alt="Four maps of Türkiye with top-12 predictor legends for Primary, Secondary, TooHigh and TooLow Restrictors."}

On these maps, every colour is one predictor. The key below each map lists the twelve most frequent ones.

- **(a) Primary Restrictor:** the predictor in first place.
- **(b) Secondary Restrictor:** the predictor in second place. It shows what else stands out.
- **(c) TooHigh Restrictor:** the leader among the predictors that are *higher* than usual.
- **(d) TooLow Restrictor:** the leader among the predictors that are *lower* than usual.

> **How to read the key.** The first box of map (a) says `Bio4` and `12.0%`. It means: of all the pixels with one clear leader, 12.0% have `Bio4` as their leader. `Bio4` is temperature seasonality. The white pixels are not part of this percentage. Two colours are easy to mix up: `CMI` is a reddish purple, and `Bio3` is a bluish purple.

**Why do we separate high and low?** Because a name alone is not enough. "Rainfall leads here" can mean that a place is much drier than usual, or much wetter. These are two very different places.

Let us read three regions on map (d), the TooLow map:

- **The middle of the country** is mostly reddish purple (`CMI`, the climatic moisture index) and grey-blue (`Bio12`, the yearly rainfall). A low moisture index means a dry climate. In plain words: this region is drier than the places where the bird was recorded.
- **The north-east around Erzurum** is light blue (`Bio6`, the lowest temperature of the coldest month). In plain words: the winters are colder than at the records.
- **The south-east around Diyarbakır** is red (`Bio17`, the rainfall of the driest quarter). In plain words: the dry season is drier than at the records.

`CMI` and `Bio12` tell almost the same story, because where less rain falls, the moisture index is lower too. This is normal. Many climate variables are related. So it is better to read such neighbours as one theme, here *dryness*, than to worry about which of the two came first.

<details>
<summary><strong>Try it yourself: which colour covers most of the west coast on map (d), and what does it mean?</strong></summary>

It is bright pink: `Bio18`, the rainfall of the warmest quarter. In plain words: summers on the west coast are drier than at the records as a whole.

</details>

**Why are some areas white?** They are not missing data. Two or more predictors share the first place there, and VERA does not pick one. The next two figures show this in detail.

> **Careful.** A restrictor leads a comparison. It is not a cause. "The Primary Restrictor is `Bio4`" means that temperature seasonality differs most from the records. It does not mean that seasonality keeps the bird away. To find causes, we need field studies or experiments. VERA can suggest where to start.

### 3. Resolution: how many share the first place?

![Figure 3. Number of predictors that share the first place (a) and the second place (b) for *Sitta krueperi*.](figures/Figure_3.png){fig-alt="Two maps of Türkiye showing L1 equality-group size on positive Core-signal support and L2 equality-group size where Primary is unique."}

The titles in this figure use technical words. **L1** is the highest score at a pixel, and **L2** is the next score below it. An *equality group* is the group of predictors that have the same score. So the two maps simply count: how many predictors are in first place, and how many are in second place?

- **(a) First place.** `1` means one clear leader. `2` to `5+` mean that two, three, four, or five or more predictors share the first place. The west and the centre are `1`. The ties are in the east.
- **(b) Second place.** VERA looks for a second place only where there is one clear first place. In our example, the second place is clear wherever it exists, so the whole map is `1`. The white areas are the ties from map (a).

**Why do the ties appear almost only in the east?** Because of the cap. Below 16, scores have many decimal places, for example 7.3041 and 7.3056, and two of them are practically never equal. But every score above 16 is cut back to 16, and so different scores become equal. A tie is therefore a message: *here, two or more predictors are at least four steps away from usual.*

### 4. Resolution: one clear leader, or a tie?

![Figure 4. Primary and Secondary Resolution, and the number of leaders on the high side and on the low side, for *Sitta krueperi*.](figures/Figure_4.png){fig-alt="Four maps of Türkiye showing where the Primary and Secondary identities are unique or tied, and how many predictors share the TooHigh and TooLow maximum."}

Figure 3 counts. Figure 4 gives the short answer, and it also looks at the high side and the low side separately.

Let us think of the race again.

- **(a) Primary Resolution:** Is there one clear winner? `Unique` means yes. `Co-dominance` means that two or more finished level, so VERA names none of them.
- **(b) Secondary Resolution:** Is there one clear second? VERA asks this only where there is a clear winner. Everywhere else the map says `Primary-unresolved`.
- **(c) Upper-Tail Resolution Multiplicity:** The same race, but only among the predictors that are *higher* than usual. "Upper tail" is the technical word for this side. The numbers mean the same as in Figure 3. This map belongs to the TooHigh map in Figure 2.
- **(d) Lower-Tail Resolution Multiplicity:** The same race among the predictors that are *lower* than usual. This map belongs to the TooLow map in Figure 2.

**Now look at the east once more.** In Figure 2, the TooHigh map is mostly white there. Map (c) tells us why: two, three or even more predictors share the first place on the high side. The TooLow map, however, has colours almost everywhere. Map (d) tells us why: on the low side there is nearly always one clear leader. Only in the far north-east corner, around Kars and Ardahan, is there a tie on the low side as well.

So a white area does not mean "nothing happens here". It means the opposite: several predictors are very far from usual at the same time.

---

## Two places on all the maps

Now we put everything together and read two places on all the maps. One is near Aksaray, in the middle of the country. The other is near Erzurum, in the north-east. The numbers are read from the figures, so they are approximate.

| Map | Near Aksaray | Near Erzurum |
|:------------------------------------|:-----------------------------|:-----------------------------|
| Mean VRS (Figure 1a) | about 1.7 | about 4 |
| Maximum VRS (Figure 1b) | about 7.5 | 16, the cap |
| VPI (Figure 1c) | about 0.4 | about 0.2 |
| VRS Cap Status (Figure 1d) | below the cap | multi-cap |
| Primary Restrictor (Figure 2a) | climatic moisture index (`CMI`) | none, the first place is shared |
| Predictors in first place (Figure 3a) | 1 | 3 |
| TooHigh Restrictor (Figure 2c) | daily temperature range (`Bio2`) | none, 3 predictors share the place |
| TooLow Restrictor (Figure 2d) | climatic moisture index (`CMI`) | lowest winter temperature (`Bio6`) |

In plain words:

- **Near Aksaray**, the climate is not very far from the climate at the records. Moisture stands out most: it is drier there. On the high side, the difference between day and night leads.
- **Near Erzurum**, the climate is far from the climate at the records. On the high side, three predictors have reached the cap together, so VERA names none of them. On the low side there is one clear leader: the winters are colder.

This is the whole method: *how different, which predictor, on which side, and how clear is the answer.*

---

## Now with your own species

Only a few lines change:

1. In `02_occurrence_preparation.R`, the file names of the records and of the raster that is used for cleaning.
2. In the run script (`03` to `06`), the `job_cfg` block: the species code, the species label, the name of the study area (`continent`) and the paths.
3. In `core_vera_render.R`, the same names in the `cfg` block, and the number of predictors (19 or 36).

It helps to begin with a species that you know well. If a map surprises you, you can then judge whether the surprise comes from the climate, from the records or from a mistake.

---

## Five things to remember

1. VERA compares climates. It does not say where a species can or cannot live.
2. "Usual" means usual *at the records*. The maps are only as good as the records behind them.
3. The leader is not the cause. It is the predictor that differs the most.
4. White areas on the restrictor maps are not missing data. Two or more predictors share the first place there.
5. No single map gives the whole answer. *How different*, *which predictor* and *how clear* belong together.

---

## Next steps

- The **[Output guide](outputs.md)** lists all 17 maps and 10 tables, and it answers common questions.
- The **[Workflow](workflow.md)** page shows the formulas as pictures, one after another.
- The **[Reproducibility](reproducibility.md)** page explains the fixed settings, the checksums and how to archive a run.
- Questions are welcome in the [issue tracker](https://github.com/gok-wolf/VERA-climate-diagnostics/issues) of the repository.
