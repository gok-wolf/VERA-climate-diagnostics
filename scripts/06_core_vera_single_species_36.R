#!/usr/bin/env Rscript
# =============================================================================
# VERA SINGLE-SPECIES CORE PRODUCTION RUN (36-PREDICTOR BIOCLIMATIC PROFILE)
# =============================================================================
# CORE SCOPE:
#   * optimized VERA attribution;
#   * 36-predictor bioclimatic execution;
#   * mandatory core rasters and CSV tables.
#
# The same continent shapefile mask used by the continental runner is applied
# before occurrence extraction and raster attribution. This makes a single-run
# result directly comparable, cell for cell, with its continental counterpart.
# No map rendering is performed here.
#
# This script produces the canonical VERA core product set and nothing else.
# Every run is written to a fresh, self-contained directory tree and is
# accompanied by the settings, manifest and checksum records needed to
# reproduce it.
# =============================================================================

suppressPackageStartupMessages({
  library(terra)
  library(dplyr)
})

# =============================================================================
# USER CONFIGURATION — edit only this block for another species
# =============================================================================
job_cfg <- list(
  species_code = "Skr",
  species_label = "Sitta_krueperi",
  continent = "turkiye",
  # This build is fixed to the 36-predictor bioclimatic profile.
  predictor_profiles = 36L,
  output_base = "C:/VERA/Results_Core",
  driver_file = "C:/VERA/scripts/06_core_vera_single_species_36.R",
  module_file = "C:/VERA/scripts/core_vera_attribution_module.R",
  dictionary_file = "C:/VERA/scripts/canonical_predictor_dictionary.csv",

  # Frozen production fingerprints. Only the analytical module and canonical
  # dictionary are gated; driver_md5 remains provenance-only because legitimate
  # edits to species and output paths change it between runs.
  expected_module_md5 = "f748f84dcb6d347a3d8a56c1fbd8cdd1",
  expected_dictionary_md5 = "7be933e7cf54f627246dbfc532cdbfb8",
  occurrence_dir = "C:/VERA/Occurrences/Edited",
  predictor_dir = "C:/VERA/Variables/Turkiye_Current_Bioclimatics_and_Envirems",
  # REQUIRED: enter the full path to your study-area shapefile (.shp) below.
  # Example: shape_file = "C:/VERA/Shapes/turkiye.shp",
  shape_file = "",
  crop_to_mask = FALSE
)

job_cfg$predictor_profiles <- unique(as.integer(job_cfg$predictor_profiles))
if (!identical(job_cfg$predictor_profiles, 36L))
  stop("This build supports the 36-predictor profile only.", call. = FALSE)

# -----------------------------------------------------------------------------
# PUBLICATION OUTPUT TREE
#   <output_base>/<species_label>_<profile_tag>_outputs/
#   ├── <species_code>_<profile>/
#   │   ├── rasters/core/   core GeoTIFFs
#   │   └── csvs/core/      canonical core tables
#   └── temp_vera_<species_code>_<profile>/   terra scratch, emptied on exit
# -----------------------------------------------------------------------------

job_cfg$profile_tag <- paste(job_cfg$predictor_profiles, collapse = "_")
job_cfg$output_root <- file.path(
  job_cfg$output_base,
  paste0(job_cfg$species_label, "_", job_cfg$profile_tag, "_outputs")
)

run_vera_profile <- function(active_profile) {
active_profile <- as.integer(active_profile)
if (!identical(active_profile, 36L))
  stop("active_profile must be 36.", call. = FALSE)

cfg <- list(
  species_code = job_cfg$species_code,
  species_label = job_cfg$species_label,
  continent = job_cfg$continent,
  predictor_profile = active_profile,
  
  driver_file = job_cfg$driver_file,
  module_file = job_cfg$module_file,
  dictionary_file = job_cfg$dictionary_file,
  expected_module_md5 = job_cfg$expected_module_md5,
  expected_dictionary_md5 = job_cfg$expected_dictionary_md5,
  occurrence_dir = job_cfg$occurrence_dir,
  predictor_dir = job_cfg$predictor_dir,
  shape_file = job_cfg$shape_file,
  crop_to_mask = isTRUE(job_cfg$crop_to_mask),
  occurrence_candidates = c(
    file.path(job_cfg$occurrence_dir, paste0(job_cfg$species_code, ".csv")),
    file.path(job_cfg$occurrence_dir, paste0(job_cfg$species_label, ".csv"))
  ),
  
  output_dir = file.path(
    job_cfg$output_root,
    paste0(job_cfg$species_code, "_", active_profile)
  ),
  temp_dir = file.path(
    job_cfg$output_root,
    paste0("temp_vera_", tolower(job_cfg$species_code), "_", active_profile)
  ),
  
  min_tail_n = 5L,
  shrinkage_k = 10,
  directional_scale_floor = 1e-6,
  cap = 16,
  equality_tolerance = 1e-12,
  signal_epsilon = 0,
  min_valid_frac = 0.50,
  
  memfrac = 0.70,
  force_todisk = FALSE,
  working_datatype = "FLT8S",
  output_float_datatype = "FLT4S",
  overwrite = FALSE,
  
  # OPTIMIZATION: Switched to ZSTD for significantly faster raster write times
  gdal = c(
    "COMPRESS=ZSTD", "ZSTD_LEVEL=1", "PREDICTOR=2", "TILED=YES",
    "BLOCKXSIZE=256", "BLOCKYSIZE=256", "NUM_THREADS=ALL_CPUS",
    "BIGTIFF=IF_SAFER"
  )
)

# Total occurrence support is declared independently of predictor dimension.
# Four times the per-tail minimum gives 20 records under the canonical setting;
# this is a run-admission rule, not a guarantee that both strict tails contain
# at least min_tail_n records.
cfg$min_occurrence_n <- 4L * cfg$min_tail_n

prefix <- paste0(cfg$species_code, "_", cfg$predictor_profile)
paths <- list(
  core = file.path(cfg$output_dir, "rasters", "core"),
  csv = file.path(cfg$output_dir, "csvs", "core")
)

assert_file <- function(path, label) {
  if (!file.exists(path)) stop(label, " not found: ", path, call. = FALSE)
}

resolve_occurrence_file <- function(candidates) {
  found <- candidates[file.exists(candidates)]
  if (!length(found))
    stop(cfg$species_code, " occurrence file was not found. Checked:\n  ",
         paste(candidates, collapse = "\n  "), call. = FALSE)
  normalizePath(found[1], winslash = "/", mustWork = TRUE)
}

prepare_fresh_output <- function() {
  existing <- if (dir.exists(cfg$output_dir))
    list.files(cfg$output_dir, recursive = TRUE, include.dirs = FALSE,
               all.files = TRUE, no.. = TRUE, full.names = TRUE)
  else character(0)
  if (length(existing) && !isTRUE(cfg$overwrite))
    stop("Production output directory already contains files: ", cfg$output_dir,
         "\nChoose a new output directory; do not mix independent runs.",
         call. = FALSE)
  for (p in paths) dir.create(p, recursive = TRUE, showWarnings = FALSE)
}

clean_temp <- function(path, attempts = 5L, wait_seconds = 0.2,
                       strict = TRUE) {
  p <- normalizePath(path, winslash = "/", mustWork = FALSE)
  if (!grepl("^temp_vera", tolower(basename(p))))
    stop("Refusing to clean a non-VERA temp directory: ", p, call. = FALSE)
  dir.create(p, recursive = TRUE, showWarnings = FALSE)
  attempts <- max(1L, as.integer(attempts))
  for (attempt in seq_len(attempts)) {
    old <- list.files(p, full.names = TRUE, all.files = TRUE, no.. = TRUE)
    if (!length(old)) return(invisible(TRUE))
    unlink(old, recursive = TRUE, force = TRUE)
    gc(FALSE)
    remaining <- list.files(
      p, full.names = TRUE, all.files = TRUE, no.. = TRUE
    )
    if (!length(remaining)) return(invisible(TRUE))
    if (attempt < attempts) Sys.sleep(wait_seconds)
  }
  message_text <- paste0(
    "Could not completely clean the VERA temp directory after ", attempts,
    " attempts: ", p, "\nClose applications using its files and retry."
  )
  if (isTRUE(strict)) stop(message_text, call. = FALSE)
  warning(message_text, call. = FALSE)
  invisible(FALSE)
}

contains_spat_object <- function(x, depth = 0L) {
  if (inherits(x, c("SpatRaster", "SpatVector"))) return(TRUE)
  if (depth >= 4L || !is.list(x) || !length(x)) return(FALSE)
  any(vapply(x, contains_spat_object, logical(1), depth = depth + 1L))
}

release_single_spat_objects <- function(target_env, strict = TRUE) {
  object_names <- ls(envir = target_env, all.names = TRUE)
  release <- object_names[vapply(object_names, function(nm) {
    obj <- tryCatch(get(nm, envir = target_env, inherits = FALSE),
                    error = function(e) NULL)
    contains_spat_object(obj)
  }, logical(1))]
  if (length(release)) rm(list = release, envir = target_env)
  gc(FALSE)
  try(terra::tmpFiles(remove = TRUE), silent = TRUE)
  gc(FALSE)
  clean_temp(cfg$temp_dir, strict = strict)
  invisible(TRUE)
}

write_raster <- function(r, file, datatype) {
  terra::writeRaster(
    r, file, overwrite = cfg$overwrite,
    wopt = list(datatype = datatype, gdal = cfg$gdal)
  )
  invisible(file)
}

pick_col <- function(nms, candidates, label) {
  hit <- candidates[candidates %in% nms][1]
  if (is.na(hit)) stop("Could not find ", label, " column in ",
                       cfg$species_code, ".csv.",
                       call. = FALSE)
  hit
}

if (is.null(cfg$shape_file) || length(cfg$shape_file) != 1L ||
    is.na(cfg$shape_file) || !nzchar(trimws(cfg$shape_file)))
  stop(
    "shape_file is empty. Edit job_cfg$shape_file in the USER CONFIGURATION ",
    "block with a valid shapefile path (e.g., \"C:/VERA/Shapes/turkiye.shp\").",
    call. = FALSE
  )
cfg$shape_file <- trimws(cfg$shape_file)

occurrence_file <- resolve_occurrence_file(cfg$occurrence_candidates)
prepare_fresh_output()
clean_temp(cfg$temp_dir)
previous_terra_tempdir <- terra::terraOptions(print = FALSE)$tempdir
terra::terraOptions(
  memfrac = cfg$memfrac, todisk = cfg$force_todisk,
  datatype = cfg$working_datatype,
  tempdir = cfg$temp_dir, progress = 1
)
on.exit({
  try(release_single_spat_objects(environment(), strict = FALSE),
      silent = TRUE)
  if (length(previous_terra_tempdir) &&
      !is.na(previous_terra_tempdir[1]) &&
      nzchar(previous_terra_tempdir[1]))
    try(terra::terraOptions(tempdir = previous_terra_tempdir[1]), silent = TRUE)
}, add = TRUE)

assert_file(cfg$driver_file, "VERA single-species driver")
assert_file(cfg$module_file, "Core VERA attribution module")
assert_file(cfg$dictionary_file, "Canonical dictionary")
assert_file(cfg$shape_file, paste0(cfg$continent, " land-domain shape"))
if (!dir.exists(cfg$predictor_dir))
  stop("Predictor directory not found: ", cfg$predictor_dir, call. = FALSE)

driver_md5 <- unname(tools::md5sum(cfg$driver_file))
module_md5 <- unname(tools::md5sum(cfg$module_file))
dictionary_md5 <- unname(tools::md5sum(cfg$dictionary_file))

# --- FROZEN-ARTIFACT GATE (module + dictionary) -----------------------------
# This runs before source() and before the dictionary is loaded, so a mismatched
# analytical artefact cannot silently enter production. The driver checksum is
# deliberately recorded for provenance rather than gated.
if (!identical(module_md5, cfg$expected_module_md5))
  stop("Core module MD5 does not match the frozen production module.\n",
       "  expected: ", cfg$expected_module_md5, "\n",
       "  observed: ", module_md5, call. = FALSE)
if (!identical(dictionary_md5, cfg$expected_dictionary_md5))
  stop("Canonical dictionary MD5 does not match the frozen dictionary.\n",
       "  expected: ", cfg$expected_dictionary_md5, "\n",
       "  observed: ", dictionary_md5, call. = FALSE)
# ----------------------------------------------------------------------------

source(cfg$module_file)
if (!exists("calc_attribution", mode = "function"))
  stop(
    "The loaded file is not a valid optimized VERA module: ",
    cfg$module_file,
    "\nReplace core_vera_attribution_module.R and restart R.",
    call. = FALSE
  )
cat(">>> Single-species driver        | MD5: ", driver_md5, "\n", sep = "")
cat(">>> Loaded optimized VERA module | MD5: ", module_md5, "\n", sep = "")
cat(">>> Canonical predictor dictionary | MD5: ", dictionary_md5, "\n",
    sep = "")
dict <- load_canonical_dictionary(cfg$dictionary_file)
profile_flag <- paste0("profile_", cfg$predictor_profile)
if (!profile_flag %in% names(dict))
  stop("Canonical dictionary is missing profile column: ", profile_flag,
       call. = FALSE)
profile_n <- suppressWarnings(as.integer(sub("^profile_", "", profile_flag)))
if (is.na(profile_n) || !identical(profile_flag, paste0("profile_", profile_n)))
  stop("Invalid canonical profile column name: ", profile_flag, call. = FALSE)
vars <- dict$variable[dict[[profile_flag]]]
dict_sub <- dictionary_subset(dict, vars)
if (length(vars) != profile_n)
  stop(profile_flag, " must select exactly ", profile_n,
       " predictors; selected ", length(vars), ".", call. = FALSE)
if (!identical(dict_sub$canonical_index, seq_len(profile_n)))
  stop(profile_flag, " must use canonical indices 1..", profile_n, ".",
       call. = FALSE)

tifs <- file.path(cfg$predictor_dir, paste0(vars, ".tif"))
missing <- tifs[!file.exists(tifs)]
if (length(missing))
  stop("Missing predictor rasters: ", paste(basename(missing), collapse = ", "),
       call. = FALSE)
stack <- terra::rast(tifs)
names(stack) <- vars

cat(">>> Applying the ", cfg$continent, " land-domain mask...\n", sep = "")
domain_vect <- terra::makeValid(terra::vect(cfg$shape_file))
if (!terra::same.crs(domain_vect, stack))
  domain_vect <- terra::project(domain_vect, terra::crs(stack))
if (isTRUE(cfg$crop_to_mask))
  stack <- terra::crop(stack, domain_vect, snap = "out")
land_mask <- terra::rasterize(
  domain_vect, stack[[1]], field = 1, background = NA, touches = FALSE
)
stack <- terra::mask(stack, land_mask)
names(stack) <- vars
cat("    Mask applied | crop_to_mask: ", cfg$crop_to_mask, "\n", sep = "")

# =============================================================================
# 1. OCCURRENCE EXTRACTION AND ASYMMETRIC REFERENCE
# =============================================================================

cat(">>> Reading ", cfg$species_code, " occurrences: ", occurrence_file,
    "\n", sep = "")
occ <- read.csv(occurrence_file, stringsAsFactors = FALSE)
lon_col <- pick_col(names(occ),
                    c("decimalLongitude", "Longitude", "longitude", "lon", "x"),
                    "longitude")
lat_col <- pick_col(names(occ),
                    c("decimalLatitude", "Latitude", "latitude", "lat", "y"),
                    "latitude")
occ[[lon_col]] <- suppressWarnings(as.numeric(occ[[lon_col]]))
occ[[lat_col]] <- suppressWarnings(as.numeric(occ[[lat_col]]))
xy_ok <- is.finite(occ[[lon_col]]) & is.finite(occ[[lat_col]]) &
  occ[[lon_col]] >= -180 & occ[[lon_col]] <= 180 &
  occ[[lat_col]] >= -90 & occ[[lat_col]] <= 90
if (!all(xy_ok))
  stop(cfg$species_code, ".csv contains ", sum(!xy_ok),
       " invalid coordinate row(s).",
       call. = FALSE)

pts <- terra::vect(occ, geom = c(lon_col, lat_col), crs = "EPSG:4326")
if (!terra::same.crs(pts, stack)) pts <- terra::project(pts, terra::crs(stack))
env <- as.data.frame(terra::extract(stack, pts, ID = FALSE))
finite_row <- apply(env[, vars, drop = FALSE], 1, function(x) all(is.finite(x)))
occ_env <- env[finite_row, vars, drop = FALSE]
occ_retained <- occ[finite_row, , drop = FALSE]
if (nrow(occ_env) < cfg$min_occurrence_n)
  stop("Only ", nrow(occ_env),
       " complete occurrence rows remain; at least ", cfg$min_occurrence_n,
       " are required for profile ", cfg$predictor_profile, ".", call. = FALSE)
cat(sprintf("    Occurrences retained: %d | excluded: %d\n",
            nrow(occ_env), sum(!finite_row)))
write.csv(
  occ_retained,
  file.path(paths$csv, paste0(prefix, "_retained_occurrences.csv")),
  row.names = FALSE
)

tail_scale <- function(x, mu) {
  x <- x[is.finite(x)]
  if (length(x) < 2L) return(NA_real_)
  sqrt(mean((x - mu)^2))
}

build_fresh_stats <- function(env_tbl) {
  bind_rows(lapply(vars, function(v) {
    x <- env_tbl[[v]]
    mu <- mean(x)
    global_sd <- stats::sd(x)
    if (!is.finite(global_sd) || global_sd <= 0)
      stop("Invalid occurrence SD for ", v, call. = FALSE)
    lower <- x[x < mu]
    upper <- x[x > mu]
    raw_lower <- tail_scale(lower, mu)
    raw_upper <- tail_scale(upper, mu)
    
    shrink <- function(raw, n_tail) {
      fallback <- n_tail < cfg$min_tail_n || !is.finite(raw) || raw <= 0
      if (fallback) return(c(sd = global_sd, weight = 0, fallback = 1))
      w <- n_tail / (n_tail + cfg$shrinkage_k)
      c(sd = max(w * raw + (1 - w) * global_sd,
                 cfg$directional_scale_floor),
        weight = w, fallback = 0)
    }
    sl <- shrink(raw_lower, length(lower))
    su <- shrink(raw_upper, length(upper))
    tibble(
      variable = v, mu = mu,
      tail_scale_lower = unname(sl["sd"]),
      tail_scale_upper = unname(su["sd"]),
      sd_lower = unname(sl["sd"]), sd_upper = unname(su["sd"]),
      sigma_global = global_sd,
      n = length(x), n_lower = length(lower), n_upper = length(upper),
      raw_tail_scale_lower = raw_lower, raw_tail_scale_upper = raw_upper,
      shrink_weight_lower = unname(sl["weight"]),
      shrink_weight_upper = unname(su["weight"]),
      fallback_lower = as.logical(sl["fallback"]),
      fallback_upper = as.logical(su["fallback"]),
      tail_scale_center = "global_mu_rms",
      shrinkage_method = "n_over_n_plus_k"
    )
  }))
}

stats_tbl <- build_fresh_stats(occ_env)
write.csv(stats_tbl,
          file.path(paths$csv, paste0(prefix, "_model_reference.csv")),
          row.names = FALSE)

# =============================================================================
# 2. CORE VERA ATTRIBUTION
# =============================================================================

cat(">>> Computing optimized Core VERA attribution...\n")
res <- calc_attribution(
  stack, stats_tbl[, c("variable", "mu", "sd_lower", "sd_upper")], dict_sub,
  cap = cfg$cap,
  tol = cfg$equality_tolerance,
  signal_epsilon = cfg$signal_epsilon,
  min_valid_frac = cfg$min_valid_frac
)

core_path <- function(stem) file.path(paths$core, paste0(prefix, "_", stem, ".tif"))

float_outputs <- c(
  mean_vrs = "mean_vrs",
  max_vrs = "max_vrs",
  vpi = "vpi",
  primary_runner_up_proximity_pct = "primary_runner_up_proximity_pct",
  secondary_runner_up_proximity_pct = "secondary_runner_up_proximity_pct"
)
for (nm in names(float_outputs))
  write_raster(res[[nm]], core_path(float_outputs[[nm]]),
               cfg$output_float_datatype)

identity_outputs <- c(
  primary_unique_index = "primary_unique_restrictor",
  secondary_unique_index = "secondary_unique_restrictor",
  too_high_unique_index = "too_high_unique_restrictor",
  too_low_unique_index = "too_low_unique_restrictor"
)
for (nm in names(identity_outputs)) {
  f <- terra::as.factor(res[[nm]])
  levels(f) <- data.frame(value = dict_sub$canonical_index,
                          label = dict_sub$variable)
  write_raster(f, core_path(identity_outputs[[nm]]), "INT2U")
}

status_labels <- list(
  primary_resolution = c("unique", "co_dominant", "no_signal"),
  secondary_resolution = c("unique", "co_dominant", "primary_unresolved",
                           "none", "no_signal"),
  cap_status = c("below_cap", "sole_cap", "multi_cap_unresolved")
)
for (nm in names(status_labels)) {
  f <- terra::as.factor(res[[nm]])
  levels(f) <- data.frame(value = seq_along(status_labels[[nm]]),
                          label = status_labels[[nm]])
  write_raster(f, core_path(nm), "INT1U")
}
write_raster(res$valid_mask, core_path("valid_mask"), "INT1U")

write_raster(res$primary_co_dominance_count,
             core_path("primary_resolution_multiplicity_count"), "INT2U")
write_raster(
  res$secondary_co_dominance_count,
  core_path("secondary_resolution_multiplicity_count"),
  "INT2U"
)
write_raster(res$too_high_co_dominance_count,
             core_path("too_high_co_dominance_count"), "INT2U")
write_raster(res$too_low_co_dominance_count,
             core_path("too_low_co_dominance_count"), "INT2U")
write.csv(data.frame(
  raster = c("primary_resolution_multiplicity_count",
             "secondary_resolution_multiplicity_count",
             "too_high_co_dominance_count",
             "too_low_co_dominance_count"),
  definition = c(
    paste("Size of the L1 equality group, n1, on positive Core-signal",
          "support; 1 means the Primary identity is uniquely resolved and",
          "values above 1 mean it is co-dominant. NA outside that support."),
    paste("Pure L2 diagnostic (Appendix S2.29): the size of the L2 equality",
          "group, n2, where Primary is unique; 0 where Primary is unique but",
          "no L2 exists; NA where Primary is unresolved or no positive Core",
          "signal exists. It does not repeat the unresolved L1 group size,",
          "which is carried by primary_resolution_multiplicity_count."),
    paste("Size of the positive upper-tail maximum group, nH, on",
          "positive Core-signal support; 0 means no positive upper-tail",
          "signal, 1 means uniquely resolved, above 1 means unresolved.",
          "NA outside that support."),
    paste("Size of the positive lower-tail maximum group, nL, on",
          "positive Core-signal support; 0 means no positive lower-tail",
          "signal, 1 means uniquely resolved, above 1 means unresolved.",
          "NA outside that support.")
  )
), file.path(paths$csv, paste0(prefix, "_resolution_multiplicity_definition.csv")),
row.names = FALSE)

# =============================================================================
# 3. RESTRICTOR FREQUENCY TABLES
# =============================================================================

safe_percentage <- function(numerator, denominator) {
  result <- 100 * numerator / denominator
  invalid <- !is.finite(numerator) | !is.finite(denominator) | denominator <= 0
  result[invalid] <- NA_real_
  result
}

# Accept either a GeoTIFF path or an in-memory SpatRaster.
extract_restrictor_frequency <- function(raster_input, dictionary) {
  f <- terra::freq(terra::rast(raster_input))
  if (is.null(f) || !nrow(f)) return(NULL)
  if (!"count" %in% names(f))
    stop("terra::freq() returned no count column for ", raster_input,
         call. = FALSE)
  if ("label" %in% names(f)) {
    variable <- as.character(f$label)
  } else if ("value" %in% names(f) &&
             (is.character(f$value) || is.factor(f$value))) {
    variable <- as.character(f$value)
  } else if ("value" %in% names(f)) {
    variable <- dictionary$variable[
      match(suppressWarnings(as.integer(f$value)), dictionary$canonical_index)
    ]
  } else {
    stop("terra::freq() returned no value or label column for ", raster_input,
         call. = FALSE)
  }
  out <- data.frame(
    variable = variable,
    pixel_count = as.numeric(f$count),
    stringsAsFactors = FALSE
  )
  out <- out[!is.na(out$variable) & is.finite(out$pixel_count), , drop = FALSE]
  if (!nrow(out)) return(NULL)
  out$percentage <- safe_percentage(out$pixel_count, sum(out$pixel_count))
  out <- out[order(-out$percentage, out$variable), , drop = FALSE]
  out$rank <- seq_len(nrow(out))
  out[, c("rank", "variable", "pixel_count", "percentage")]
}

cat(">>> Writing restrictor frequency tables...\n")
restrictor_identity_manifest <- c(
  primary_unique = core_path("primary_unique_restrictor"),
  secondary_unique = core_path("secondary_unique_restrictor"),
  too_high_unique = core_path("too_high_unique_restrictor"),
  too_low_unique = core_path("too_low_unique_restrictor")
)
for (identity_name in names(restrictor_identity_manifest)) {
  frequency_df <- extract_restrictor_frequency(
    restrictor_identity_manifest[[identity_name]], dict_sub
  )
  if (is.null(frequency_df))
    frequency_df <- data.frame(
      rank = integer(), variable = character(), pixel_count = numeric(),
      percentage = numeric(), stringsAsFactors = FALSE
    )
  write.csv(
    frequency_df,
    file.path(paths$csv,
              paste0(prefix, "_pixel_counts_", identity_name, "_all.csv")),
    row.names = FALSE
  )
}

# =============================================================================
# 4. MANIFEST AND COMPLETION
# =============================================================================

raster_files <- sort(list.files(file.path(cfg$output_dir, "rasters"),
                                pattern = "\\.tif$", recursive = TRUE,
                                full.names = TRUE, ignore.case = TRUE))
expected_rasters <- core_path(c(
  "mean_vrs", "max_vrs", "vpi",
  "primary_runner_up_proximity_pct", "secondary_runner_up_proximity_pct",
  "primary_unique_restrictor", "secondary_unique_restrictor",
  "too_high_unique_restrictor", "too_low_unique_restrictor",
  "primary_resolution", "secondary_resolution", "cap_status", "valid_mask",
  "primary_resolution_multiplicity_count",
  "secondary_resolution_multiplicity_count",
  "too_high_co_dominance_count", "too_low_co_dominance_count"
))
missing_rasters <- expected_rasters[!file.exists(expected_rasters)]
if (length(missing_rasters))
  stop("Mandatory core rasters were not created: ",
       paste(basename(missing_rasters), collapse = ", "), call. = FALSE)
if (length(raster_files) != length(expected_rasters))
  stop("Core raster inventory contains ", length(raster_files),
       " files; exactly ", length(expected_rasters), " were expected.",
       call. = FALSE)
write.csv(data.frame(
  file = normalizePath(raster_files, winslash = "/", mustWork = FALSE),
  bytes = file.size(raster_files)
), file.path(paths$csv, paste0(prefix, "_raster_manifest.csv")),
row.names = FALSE)
write.csv(dict_sub,
          file.path(paths$csv, paste0(prefix, "_canonical_dictionary.csv")),
          row.names = FALSE)
write.csv(data.frame(
  setting = c(
    "run_mode", "continent", "species_code", "species_label",
    "occurrence_file", "predictor_profile", "n_predictors",
    "n_occurrences_retained", "min_occurrence_n", "min_tail_n",
    "directional_scale_floor", "cap",
    "equality_tolerance", "signal_epsilon", "min_valid_frac",
    "tail_scale_center", "shrinkage_method", "shrinkage_k",
    "memfrac", "force_todisk", "attribution_engine",
    "working_datatype", "output_float_datatype", "identity_term",
    "vpi_long_name", "cap_status_policy", "shape_role", "shape_file",
    "crop_to_mask",
    "secondary_multiplicity_policy",
    "driver_file", "driver_md5",
    "module_file", "module_md5",
    "dictionary_file", "dictionary_md5",
    "r_version", "terra_version", "gdal_version",
    "completed_utc"
  ),
  value = as.character(c(
    "pure_vera_core_production", cfg$continent,
    cfg$species_code, cfg$species_label,
    occurrence_file, cfg$predictor_profile, length(vars),
    nrow(occ_env), cfg$min_occurrence_n, cfg$min_tail_n,
    cfg$directional_scale_floor, cfg$cap, cfg$equality_tolerance,
    cfg$signal_epsilon, cfg$min_valid_frac,
    "global_mu_rms", "n_over_n_plus_k", cfg$shrinkage_k,
    cfg$memfrac, cfg$force_todisk, "optimized_matrix_sweeps",
    cfg$working_datatype, cfg$output_float_datatype,
    "restrictor", "Variable Proximity Index",
    "raster retained as an audit product",
    "land-domain mask for analysis and counts",
    normalizePath(cfg$shape_file, winslash = "/", mustWork = FALSE),
    cfg$crop_to_mask,
    "pure_L2_on_primary_unique_support",
    normalizePath(cfg$driver_file, winslash = "/", mustWork = FALSE),
    driver_md5,
    normalizePath(cfg$module_file, winslash = "/", mustWork = FALSE),
    module_md5,
    unname(dictionary_checksum(dict)["path"]),
    unname(dictionary_checksum(dict)["md5"]),
    paste(R.version$major, R.version$minor, sep = "."),
    as.character(utils::packageVersion("terra")),
    paste(as.character(terra::gdal()), collapse = "|"),
    format(Sys.time(), tz = "UTC", usetz = TRUE)
  ))
), file.path(paths$csv, paste0(prefix, "_run_settings.csv")),
row.names = FALSE)
capture.output(sessionInfo(),
               file = file.path(cfg$output_dir, paste0(prefix, "_sessionInfo.txt")))

release_single_spat_objects(environment(), strict = TRUE)

mandatory_csvs <- c(
  file.path(paths$csv, paste0(prefix, c(
    "_retained_occurrences.csv", "_model_reference.csv",
    "_resolution_multiplicity_definition.csv",
    "_raster_manifest.csv", "_canonical_dictionary.csv",
    "_run_settings.csv"
  ))),
  file.path(paths$csv,
            paste0(prefix, "_pixel_counts_",
                   names(restrictor_identity_manifest), "_all.csv"))
)
missing_csvs <- mandatory_csvs[!file.exists(mandatory_csvs)]
if (length(missing_csvs))
  stop("Mandatory CSV files were not created: ",
       paste(basename(missing_csvs), collapse = ", "), call. = FALSE)
core_csv_files <- list.files(paths$csv, pattern = "\\.csv$", full.names = TRUE)
if (length(core_csv_files) != length(mandatory_csvs))
  stop("Core CSV inventory contains ", length(core_csv_files),
       " files; exactly ", length(mandatory_csvs), " were expected.",
       call. = FALSE)

writeLines(c(
  paste("VERA", cfg$species_code, "profile", cfg$predictor_profile,
        "production run completed."),
  paste("continent:", cfg$continent),
  "previous analytical outputs reused: FALSE",
  paste("occurrence_file:", occurrence_file),
  paste("raster_count:", length(raster_files)),
  paste("core_csv_count:", length(core_csv_files)),
  paste("driver_md5:", driver_md5),
  paste("module_md5:", module_md5),
  paste("dictionary_md5:", dictionary_md5),
  paste("completed_utc:", format(Sys.time(), tz = "UTC", usetz = TRUE))
), file.path(cfg$output_dir, paste0(prefix, "_RUN_COMPLETE.txt")))

cat("\n============================================================\n")
cat(cfg$species_code, " VERA CORE profile ", cfg$predictor_profile,
    " production run completed.\n", sep = "")
cat("Previous analytical outputs reused: NO\n")
cat("Occurrence source: ", occurrence_file, "\n", sep = "")
cat("Raster outputs: ", length(raster_files), "\n", sep = "")
cat("Core CSV outputs: ", length(core_csv_files), "\n", sep = "")
cat("Driver MD5: ", driver_md5, "\n", sep = "")
cat("Module MD5: ", module_md5, "\n", sep = "")
cat("Dictionary MD5: ", dictionary_md5, "\n", sep = "")
cat("Output: ", cfg$output_dir, "\n", sep = "")
cat("============================================================\n")

invisible(cfg$output_dir)
}

invisible(lapply(job_cfg$predictor_profiles, function(profile) {
  cat("\n############################################################\n")
  cat("Starting ", job_cfg$species_code, " profile ", profile, "\n", sep = "")
  cat("############################################################\n")
  run_vera_profile(profile)
}))

cat("\nAll requested CORE profiles completed: ",
    paste(job_cfg$predictor_profiles, collapse = ", "), "\n", sep = "")
cat("Output root: ", job_cfg$output_root, "\n", sep = "")
