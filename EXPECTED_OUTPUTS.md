# Expected outputs of a Core VERA run

This page lists the files that a complete run writes. The names below belong to
the tutorial species, Krüper's nuthatch (`Skr`), with 36 predictors. For another
species or for 19 predictors, only the beginning of the names changes, for
example `Skr_19_`.

The [Output guide](https://gok-wolf.github.io/VERA-climate-diagnostics/outputs.html)
explains every map and every table.

## The run itself

One of the run scripts `03` to `06` writes 17 maps, 10 tables and 2 text files:

```text
Results_Core/
└── Sitta_krueperi_36_outputs/
    ├── Skr_36/
    │   ├── Skr_36_RUN_COMPLETE.txt
    │   ├── Skr_36_sessionInfo.txt
    │   ├── rasters/core/
    │   │   ├── Skr_36_mean_vrs.tif
    │   │   ├── Skr_36_max_vrs.tif
    │   │   ├── Skr_36_vpi.tif
    │   │   ├── Skr_36_primary_runner_up_proximity_pct.tif
    │   │   ├── Skr_36_secondary_runner_up_proximity_pct.tif
    │   │   ├── Skr_36_primary_unique_restrictor.tif                  *
    │   │   ├── Skr_36_secondary_unique_restrictor.tif                *
    │   │   ├── Skr_36_too_high_unique_restrictor.tif                 *
    │   │   ├── Skr_36_too_low_unique_restrictor.tif                  *
    │   │   ├── Skr_36_primary_resolution.tif                         *
    │   │   ├── Skr_36_secondary_resolution.tif                       *
    │   │   ├── Skr_36_cap_status.tif                                 *
    │   │   ├── Skr_36_valid_mask.tif
    │   │   ├── Skr_36_primary_resolution_multiplicity_count.tif
    │   │   ├── Skr_36_secondary_resolution_multiplicity_count.tif
    │   │   ├── Skr_36_too_high_co_dominance_count.tif
    │   │   └── Skr_36_too_low_co_dominance_count.tif
    │   └── csvs/core/
    │       ├── Skr_36_retained_occurrences.csv
    │       ├── Skr_36_model_reference.csv
    │       ├── Skr_36_pixel_counts_primary_unique_all.csv
    │       ├── Skr_36_pixel_counts_secondary_unique_all.csv
    │       ├── Skr_36_pixel_counts_too_high_unique_all.csv
    │       ├── Skr_36_pixel_counts_too_low_unique_all.csv
    │       ├── Skr_36_resolution_multiplicity_definition.csv
    │       ├── Skr_36_raster_manifest.csv
    │       ├── Skr_36_canonical_dictionary.csv
    │       └── Skr_36_run_settings.csv
    └── temp_vera_skr_36/
```

- The seven maps with a star (`*`) have a small second file with the ending
  `.tif.aux.xml`. It holds the names that belong to the numbers on the map. The
  two files should stay together.
- `temp_vera_skr_36/` is a work folder. The script empties it at the end, and it
  can be deleted.

## The pictures

The script `core_vera_render.R` reads a finished run and adds one more folder,
`Skr_36/renders/core/`. The run itself stays as it is. The folder holds:

- every map as a PNG picture, once with a colour key and once without
  (`..._nolegend.png`);
- a map of the records (`Skr_36_retained_occurrence_records.png`), also in two
  versions, and the table behind it (`Skr_36_occurrence_vrs_partition.csv`);
- four colour keys with the twelve most frequent predictors
  (`Skr_36_legend_..._top12.png`), and the tables behind them;
- two lists and one text file about the drawing itself
  (`Skr_36_render_manifest.csv`, `Skr_36_top12_legend_manifest.csv` and
  `Skr_36_render_sessionInfo.txt`).

## How to check a run

1. Is `Skr_36_RUN_COMPLETE.txt` there? The script writes it last of all, after it
   has found all 17 maps and all 10 tables. If it is missing, the run stopped on
   the way, and its files should not be used.
2. `Skr_36_raster_manifest.csv` lists all 17 maps with their file sizes.
3. `Skr_36_run_settings.csv` holds the rules, the paths, the versions and the
   fingerprints (MD5) of the run.

If a script ever writes other files on purpose, this page has to change with it.
