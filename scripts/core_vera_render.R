#!/usr/bin/env Rscript
# =============================================================================
# CORE VERA — STANDALONE SINGLE-RUN RENDERER
# =============================================================================
# READ-ONLY with respect to analytical outputs. This script reads an existing
# single-species Core VERA run and writes publication renders only.
#
# Products:
#   * with-legend and titleless/no-legend PNGs for all 17 Core rasters;
#   * a separate retained-occurrence map with an empirical 90% Core-VRS split;
#   * top-12 conditional pixel percentages for the four unique identities;
#   * compact top-12 colour-key PNGs with slightly reduced boxes;
#   * a render manifest and session information.
# =============================================================================

suppressPackageStartupMessages({
  library(terra)
})

# =============================================================================
# USER CONFIGURATION — edit only this block
# =============================================================================
cfg <- list(
  species_code = "Skr",
  species_label = "Sitta_krueperi",
  predictor_profile = 36L,

  output_root = "C:/VERA/Results_Core",
  fallback_output_roots = NULL,
  run_dir = NULL,
  dictionary_file = "C:/VERA/scripts/canonical_predictor_dictionary.csv",

  shape_file = NULL,
  shape_name_field = NULL,
  focus_names = NULL,
  render_crs = paste(
    "+proj=laea +lat_0=39 +lon_0=35",
    "+x_0=0 +y_0=0 +datum=WGS84 +units=m"
  ),
  camera_padding = c(left = 0.08, right = 0.08, bottom = 0.35, top = 0.08),
  # NULL checks these supported layouts:
  #   canonical single-species:
  #     <output_root>/<species_label>_<profile>_outputs/<species_code>_<profile>
  #   legacy single-species:
  #     <output_root>/<species_code>_<profile>
  # Supply an explicit path only when none of these conventions applies.
  run_dir = NULL,
  dictionary_file =
    "C:/VERA/04_study_codes/canonical_predictor_dictionary.csv",

  # Optional boundary used only for the camera, outline and presentation mask.
  # Set to NULL to render the complete raster extent without a vector boundary.
  shape_file = "C:/VERA/03_shapes/north_america/north_america.shp",
  shape_name_field = "name",
  focus_names = c(
    "Yukon", "British Columbia", "Idaho", "Montana", "Wyoming", "Colorado",
    "Alaska", "Northwest Territories", "Ontario", "Maine", "New Brunswick",
    "Saskatchewan", "Manitoba", "Minnesota", "Wisconsin"
  ),
  render_crs = paste(
    "+proj=laea +lat_0=50 +lon_0=-100",
    "+x_0=0 +y_0=0 +datum=WGS84 +units=m"
  ),
  camera_padding = c(left = 0.10, right = 0.10, bottom = 0.52, top = 0.11),

  # NULL resolves to <run_dir>/renders/core.
  render_dir = NULL,
  render_dpi = 400L,
  render_maxcell = 600000L,
  render_ncol = 1400L,
  render_nrow = 1200L,
  map_width_in = 14,
  map_height_in = 12,
  overwrite = TRUE,

  top_n = 12L,
  legend_columns = 2L,
  # Relative to the former compact-key boxes. Centre spacing is recalculated
  # from these dimensions, so the inter-box gap remains unchanged.
  legend_box_width_scale = 0.95,
  legend_box_height_scale = 0.925, 
  legend_gap = 0.01,  

  # Count-map legends stay at the upper-right and are inset only enough to keep
  # their longer English definitions visible. This affects only the four
  # resolution-multiplicity maps.
  count_legend_inset = c(0.060, 0.02),
  count_legend_cex = 0.72,

  # TRUE automatically uses the retained-occurrences CSV written by this Core
  # run. The separate occurrence map extracts the written mean_vrs raster at
  # those coordinates and divides records at its empirical 90th percentile.
  # It does not restore the removed Mahalanobis add-on.
  use_core_retained_occurrences = TRUE,
  occurrence_file = NULL,
  occurrence_partition_prob = 0.90,
  occurrence_inner_colour = "#F3C4EC",
  occurrence_outer_colour = "#6B285F",
  occurrence_point_cex = 0.55,
  peripheral_point_multiplier = 2
)

# =============================================================================
# VALIDATION AND PATHS
# =============================================================================
cfg$predictor_profile <- as.integer(cfg$predictor_profile)
cfg$top_n <- as.integer(cfg$top_n)
cfg$legend_columns <- as.integer(cfg$legend_columns)
cfg$count_legend_cex <- as.numeric(cfg$count_legend_cex)
cfg$occurrence_partition_prob <- as.numeric(cfg$occurrence_partition_prob)
if (!is.character(cfg$output_root) || length(cfg$output_root) != 1L ||
    is.na(cfg$output_root) || !nzchar(trimws(cfg$output_root)))
  stop("output_root must be one non-empty character path.", call. = FALSE)
if (!is.null(cfg$fallback_output_roots) &&
    (!is.character(cfg$fallback_output_roots) ||
     any(is.na(cfg$fallback_output_roots)) ||
     any(!nzchar(trimws(cfg$fallback_output_roots)))))
  stop("fallback_output_roots must be NULL or non-empty character paths.",
       call. = FALSE)
if (!is.null(cfg$run_dir) &&
    (!is.character(cfg$run_dir) || length(cfg$run_dir) != 1L ||
     is.na(cfg$run_dir) || !nzchar(trimws(cfg$run_dir))))
  stop("run_dir must be NULL or one non-empty character path.", call. = FALSE)
if (is.null(cfg$run_dir)) {
  search_roots <- unique(c(cfg$output_root, cfg$fallback_output_roots))
  run_candidates <- unlist(
    lapply(search_roots, function(root) c(
      file.path(
        root,
        paste0(
          cfg$species_label, "_", cfg$predictor_profile, "_outputs"
        ),
        paste0(cfg$species_code, "_", cfg$predictor_profile)
      ),
      file.path(root, paste0(cfg$species_code, "_", cfg$predictor_profile))
    )),
    use.names = FALSE
  )
  run_candidates <- run_candidates[!duplicated(unname(run_candidates))]
  existing_candidates <- run_candidates[dir.exists(run_candidates)]
  if (length(existing_candidates) > 1L)
    stop(
      "More than one automatic run directory exists; set cfg$run_dir ",
      "explicitly:\n  ", paste(existing_candidates, collapse = "\n  "),
      call. = FALSE
    )
  if (!length(existing_candidates))
    stop(
      "Could not automatically resolve a Core VERA run directory. Checked:\n  ",
      paste(unname(run_candidates), collapse = "\n  "),
      "\nSet cfg$run_dir explicitly if the run uses another layout.",
      call. = FALSE
    )
  cfg$run_dir <- unname(existing_candidates[1])
}
if (is.null(cfg$render_dir))
  cfg$render_dir <- file.path(cfg$run_dir, "renders", "core")
if (!is.character(cfg$render_dir) || length(cfg$render_dir) != 1L ||
    is.na(cfg$render_dir) || !nzchar(trimws(cfg$render_dir)))
  stop("render_dir must be NULL or one non-empty character path.",
       call. = FALSE)
if (!cfg$predictor_profile %in% c(19L, 36L))
  stop("predictor_profile must be 19L or 36L.", call. = FALSE)
if (!is.finite(cfg$top_n) || cfg$top_n < 1L)
  stop("top_n must be a positive integer.", call. = FALSE)
if (!is.finite(cfg$legend_columns) || cfg$legend_columns < 1L)
  stop("legend_columns must be a positive integer.", call. = FALSE)
if (length(cfg$count_legend_inset) != 2L ||
    any(!is.finite(cfg$count_legend_inset)))
  stop("count_legend_inset must contain two finite values.", call. = FALSE)
if (!is.finite(cfg$count_legend_cex) || cfg$count_legend_cex <= 0)
  stop("count_legend_cex must be positive.", call. = FALSE)
if (!is.finite(cfg$occurrence_partition_prob) ||
    cfg$occurrence_partition_prob <= 0 || cfg$occurrence_partition_prob >= 1)
  stop("occurrence_partition_prob must lie strictly between 0 and 1.",
       call. = FALSE)
if (!dir.exists(cfg$run_dir))
  stop("Core VERA run directory not found: ", cfg$run_dir, call. = FALSE)
if (!file.exists(cfg$dictionary_file))
  stop("Canonical dictionary not found: ", cfg$dictionary_file,
       call. = FALSE)
if (!is.null(cfg$shape_file) && !file.exists(cfg$shape_file))
  stop("Render boundary not found: ", cfg$shape_file, call. = FALSE)

paths <- list(
  core = file.path(cfg$run_dir, "rasters", "core"),
  csv = file.path(cfg$run_dir, "csvs", "core"),
  render = cfg$render_dir
)
if (!dir.exists(paths$core))
  stop("Core raster directory not found: ", paths$core, call. = FALSE)
if (!dir.exists(paths$csv))
  stop("Core CSV directory not found: ", paths$csv, call. = FALSE)
dir.create(paths$render, recursive = TRUE, showWarnings = FALSE)

prefix <- paste0(cfg$species_code, "_", cfg$predictor_profile)

if (isTRUE(cfg$use_core_retained_occurrences) &&
    is.null(cfg$occurrence_file)) {
  expected_occurrence_file <- file.path(
    paths$csv, paste0(prefix, "_retained_occurrences.csv")
  )
  if (file.exists(expected_occurrence_file)) {
    cfg$occurrence_file <- expected_occurrence_file
  } else {
    occurrence_candidates <- list.files(
      paths$csv, pattern = "_retained_occurrences\\.csv$", full.names = TRUE
    )
    if (length(occurrence_candidates) != 1L)
      stop(
        "Could not uniquely resolve the retained Core occurrence file in: ",
        paths$csv, call. = FALSE
      )
    cfg$occurrence_file <- occurrence_candidates[1]
  }
}
if (!is.null(cfg$occurrence_file) && !file.exists(cfg$occurrence_file))
  stop("Occurrence file not found: ", cfg$occurrence_file, call. = FALSE)

core_file <- function(stem) {
  file.path(paths$core, paste0(prefix, "_", stem, ".tif"))
}

core_stems <- c(
  "mean_vrs", "max_vrs", "vpi",
  "primary_runner_up_proximity_pct",
  "secondary_runner_up_proximity_pct",
  "primary_unique_restrictor", "secondary_unique_restrictor",
  "too_high_unique_restrictor", "too_low_unique_restrictor",
  "primary_resolution", "secondary_resolution", "cap_status", "valid_mask",
  "primary_resolution_multiplicity_count",
  "secondary_resolution_multiplicity_count",
  "too_high_co_dominance_count", "too_low_co_dominance_count"
)
core_files <- setNames(core_file(core_stems), core_stems)
missing_core <- core_files[!file.exists(core_files)]
if (length(missing_core))
  stop("Missing Core raster(s): ", paste(basename(missing_core), collapse = ", "),
       call. = FALSE)

dict <- read.csv(cfg$dictionary_file, stringsAsFactors = FALSE)
required_dictionary_columns <- c(
  "canonical_index", "variable", paste0("profile_", cfg$predictor_profile)
)
missing_dictionary_columns <-
  setdiff(required_dictionary_columns, names(dict))
if (length(missing_dictionary_columns))
  stop("Dictionary is missing: ",
       paste(missing_dictionary_columns, collapse = ", "), call. = FALSE)
profile_flag <- paste0("profile_", cfg$predictor_profile)
dict_sub <- dict[as.logical(dict[[profile_flag]]), , drop = FALSE]
dict_sub <- dict_sub[order(dict_sub$canonical_index), , drop = FALSE]
if (nrow(dict_sub) != cfg$predictor_profile)
  stop(profile_flag, " does not select exactly ", cfg$predictor_profile,
       " predictors.", call. = FALSE)

# =============================================================================
# COLOURS — SEMANTICALLY SEPARATED CORE FAMILIES
# =============================================================================
# Cap-derived VERA gradient (soft-peak, B palette):
#   light = distribution centre (low restriction), dark = tight restriction.
# The darkest stop stops at #7E3670 so state outlines stay visible.
plum <- c("#FDF0F8", "#EFBEE6", "#D18FC5", "#A85C99", "#7E3670")

# VRS and VPI both use `plum` with high = dark. Because VPI is high exactly
# where VRS is low, the two maps read as visual inverses of each other from the
# data itself: a pixel near the centre is dark on VPI and light on VRS. No
# reversed ramp is needed — reversing the ramp would cancel that natural
# inversion and put high VPI on the light end, which is not intended.

# Runner-up proximity is intentionally green rather than plum: it describes
# closeness of competition, not restriction magnitude.
proximity_green <- c("#F1FAF3", "#C7E9D4", "#74C69D", "#2D8A62", "#145A32")

predictor_colours <- c(
  "PETCoQ" = "#0077FF", "PETDrQ" = "#B2EBF2", "PETWaQ" = "#00C4A7",
  "PETWeQ" = "#FFD700", "PETs" = "#00897B", "AP" = "#9E9D24",
  "AIT" = "#0040FF", "CMI" = "#9C27B0", "CNT" = "#2E7D32",
  "EQ" = "#795548", "GD0" = "#8D6E99", "GD5" = "#FE1111",
  "MaTCM" = "#F9A825", "MeTCM" = "#006064", "MeTWM" = "#1565C0",
  "MiTWM" = "#AD1457", "TI" = "#4E342E", "Bio1" = "#0A237E",
  "Bio2" = "#00C853", "Bio3" = "#7B4FA2", "Bio4" = "#F50059",
  "Bio5" = "#FF4081", "Bio6" = "#80DEEA", "Bio7" = "#558F2F",
  "Bio8" = "#FF9F00", "Bio9" = "#FF6F00", "Bio10" = "#FFAA00",
  "Bio11" = "#FF6D00", "Bio12" = "#607D8B", "Bio13" = "#37474F",
  "Bio14" = "#18FFFF", "Bio15" = "#6200EA", "Bio16" = "#AA00FF",
  "Bio17" = "#E53935", "Bio18" = "#FF00CC", "Bio19" = "#00AFD5"
)

primary_resolution_colours <- c(
  "unique" = "#F3C4EC", "co_dominant" = "#CC7CBF",
  "no_signal" = "#F2F2F2"
)
secondary_resolution_colours <- c(
  "unique" = "#F3C4EC", "co_dominant" = "#CC7CBF",
  "primary_unresolved" = "#8A3D7C", "none" = "#BDBDBD",
  "no_signal" = "#F2F2F2"
)
cap_colours <- c(
  "below_cap" = "#FFF2FA", "sole_cap" = "#D695CC",
  "multi_cap_unresolved" = "#8A3D7C"
)
valid_colours <- c(
  "outside_valid_domain" = "#F2F2F2",
  "valid_analytical_domain" = "#0077FF"
)
count_colours <- c(
  "#D0D0D0", # 0: sinyal veya L2 yok
  "#E6D8F0", # 1: unique
  "#C6A8DC", # 2: unresolved
  "#A47EC4", # 3
  "#7E56A5", # 4
  "#5A3A7A"  # 5+
)

primary_resolution_levels <- data.frame(
  value = 1:3,
  label = c("unique", "co_dominant", "no_signal")
)
secondary_resolution_levels <- data.frame(
  value = 1:5,
  label = c("unique", "co_dominant", "primary_unresolved", "none",
            "no_signal")
)
cap_status_levels <- data.frame(
  value = 1:3,
  label = c("below_cap", "sole_cap", "multi_cap_unresolved")
)

# =============================================================================
# RENDER DOMAIN AND OCCURRENCE CONTEXT
# =============================================================================
reference_raster <- terra::rast(core_files[["valid_mask"]])
boundary <- NULL
render_land_mask <- NULL

if (!is.null(cfg$shape_file)) {
  boundary_all <- terra::project(terra::vect(cfg$shape_file), cfg$render_crs)
  focus <- boundary_all
  if (!is.null(cfg$focus_names) && length(cfg$focus_names) &&
      cfg$shape_name_field %in% names(boundary_all)) {
    shape_names <- as.character(terra::values(boundary_all)[[cfg$shape_name_field]])
    selected <- boundary_all[shape_names %in% cfg$focus_names, ]
    if (nrow(selected)) focus <- selected
  }
  e <- as.vector(terra::ext(focus))
  xr <- e[2] - e[1]
  yr <- e[4] - e[3]
  pad <- cfg$camera_padding
  camera <- terra::ext(
    e[1] - pad[["left"]] * xr, e[2] + pad[["right"]] * xr,
    e[3] - pad[["bottom"]] * yr, e[4] + pad[["top"]] * yr
  )
  boundary <- terra::crop(boundary_all, camera)
  ev <- as.vector(camera)
  render_template <- terra::rast(
    ncols = cfg$render_ncol, nrows = cfg$render_nrow,
    xmin = ev[1], xmax = ev[2], ymin = ev[3], ymax = ev[4],
    crs = cfg$render_crs
  )
  render_land_mask <- terra::rasterize(
    boundary_all, render_template, field = 1, background = NA,
    touches = FALSE
  )
} else {
  ev <- as.vector(terra::ext(reference_raster))
  render_template <- terra::rast(
    ncols = cfg$render_ncol, nrows = cfg$render_nrow,
    xmin = ev[1], xmax = ev[2], ymin = ev[3], ymax = ev[4],
    crs = terra::crs(reference_raster)
  )
}

pick_coordinate_columns <- function(x) {
  lon <- c("decimalLongitude", "Longitude", "longitude", "lon", "x")
  lat <- c("decimalLatitude", "Latitude", "latitude", "lat", "y")
  lon <- lon[lon %in% names(x)][1]
  lat <- lat[lat %in% names(x)][1]
  if (is.na(lon) || is.na(lat)) return(NULL)
  c(lon = lon, lat = lat)
}

load_occurrence_partition <- function(occurrence_file, mean_vrs_file) {
  if (is.null(occurrence_file)) return(NULL)
  occurrence_df <- read.csv(
    occurrence_file, stringsAsFactors = FALSE, check.names = FALSE
  )
  xy <- pick_coordinate_columns(occurrence_df)
  if (is.null(xy))
    stop("Coordinate columns not found in retained occurrence file: ",
         occurrence_file,
         call. = FALSE)
  occurrence_df[[xy[["lon"]]]] <- suppressWarnings(
    as.numeric(occurrence_df[[xy[["lon"]]]])
  )
  occurrence_df[[xy[["lat"]]]] <- suppressWarnings(
    as.numeric(occurrence_df[[xy[["lat"]]]])
  )
  coordinate_ok <- is.finite(occurrence_df[[xy[["lon"]]]]) &
    is.finite(occurrence_df[[xy[["lat"]]]])
  if (!all(coordinate_ok))
    stop("Retained occurrence CSV contains invalid coordinates.",
         call. = FALSE)

  mean_vrs <- terra::rast(mean_vrs_file)
  extraction_points <- terra::vect(
    occurrence_df, geom = unname(xy), crs = "EPSG:4326"
  )
  if (!terra::same.crs(extraction_points, mean_vrs))
    extraction_points <- terra::project(
      extraction_points, terra::crs(mean_vrs)
    )
  extracted <- terra::extract(mean_vrs, extraction_points, ID = FALSE)
  if (ncol(extracted) != 1L)
    stop("Unexpected mean-VRS extraction shape for retained occurrences.",
         call. = FALSE)
  occurrence_df$occurrence_mean_vrs <- suppressWarnings(
    as.numeric(extracted[[1]])
  )
  if (!any(is.finite(occurrence_df$occurrence_mean_vrs)))
    stop("No finite mean-VRS values were extracted at retained occurrences.",
         call. = FALSE)

  threshold <- as.numeric(stats::quantile(
    occurrence_df$occurrence_mean_vrs,
    probs = cfg$occurrence_partition_prob, na.rm = TRUE, names = FALSE
  ))
  occurrence_df$occurrence_vrs_partition <- ifelse(
    occurrence_df$occurrence_mean_vrs <= threshold,
    "inner_90pct", "outer_10pct"
  )
  keep <- is.finite(occurrence_df[[xy[["lon"]]]]) &
    is.finite(occurrence_df[[xy[["lat"]]]]) &
    is.finite(occurrence_df$occurrence_mean_vrs)
  occurrence_df <- occurrence_df[keep, , drop = FALSE]
  points <- terra::vect(
    occurrence_df, geom = unname(xy), crs = "EPSG:4326"
  )
  list(
    data = occurrence_df,
    points = terra::project(points, terra::crs(render_template)),
    threshold = threshold
  )
}

occurrence_partition <- load_occurrence_partition(
  cfg$occurrence_file, core_files[["mean_vrs"]]
)

# =============================================================================
# RENDER HELPERS
# =============================================================================
project_for_render <- function(file, categorical = FALSE,
                               explicit_levels = NULL) {
  source_raster <- terra::rast(file)
  source_levels <- if (terra::is.factor(source_raster))
    levels(source_raster)[[1]] else NULL
  r <- terra::project(
    source_raster, render_template,
    method = if (categorical) "near" else "bilinear"
  )
  if (!is.null(render_land_mask)) r <- terra::mask(r, render_land_mask)
  if (categorical) {
    r <- terra::as.factor(r)
    if (!is.null(explicit_levels)) {
      levels(r) <- explicit_levels
    } else if (!is.null(source_levels) && nrow(source_levels)) {
      levels(r) <- source_levels
    }
  }
  r
}

open_png <- function(file, with_legend) {
  if (file.exists(file) && !isTRUE(cfg$overwrite))
    stop("Render already exists and overwrite is FALSE: ", file,
         call. = FALSE)
  grDevices::png(
    file,
    width = cfg$map_width_in * cfg$render_dpi,
    height = cfg$map_height_in * cfg$render_dpi,
    res = cfg$render_dpi, bg = "white"
  )
  graphics::par(
    mar = if (with_legend) c(1.5, 1.5, 3.5, 7.5)
    else c(0.2, 0.2, 0.2, 0.2),
    family = "sans"
  )
}

finish_map <- function() {
  if (!is.null(boundary)) terra::lines(boundary, col = "grey25", lwd = 0.55)
  grDevices::dev.off()
}

output_pair <- function(file) {
  stem <- tools::file_path_sans_ext(basename(file))
  file.path(paths$render, paste0(stem, c(".png", "_nolegend.png")))
}

render_continuous <- function(file, colours, title, legend_title,
                              fixed_range = NULL) {
  r <- project_for_render(file, categorical = FALSE)
  outputs <- output_pair(file)
  for (i in seq_along(outputs)) {
    with_legend <- i == 1L
    open_png(outputs[i], with_legend)
    args <- list(
      x = r, col = grDevices::colorRampPalette(colours)(120), axes = FALSE,
      main = if (with_legend) title else "", maxcell = cfg$render_maxcell,
      legend = with_legend
    )
    if (!is.null(fixed_range)) args$range <- fixed_range
    if (with_legend)
      args$plg <- list(title = legend_title, cex = 0.82)
    do.call(terra::plot, args)
    finish_map()
  }
  outputs
}

render_categorical <- function(file, colours, title, explicit_levels = NULL,
                               legend_title = NULL) {
  r <- project_for_render(file, categorical = TRUE,
                          explicit_levels = explicit_levels)
  lev <- levels(r)[[1]]
  plot_colours <- colours
  if (!is.null(names(colours)) && !is.null(lev) && ncol(lev) >= 2L) {
    mapped <- unname(colours[as.character(lev[[2]])])
    if (all(!is.na(mapped))) plot_colours <- mapped
  }
  outputs <- output_pair(file)
  for (i in seq_along(outputs)) {
    with_legend <- i == 1L
    open_png(outputs[i], with_legend)
    plg <- list(cex = 0.72)
    if (!is.null(legend_title)) plg$title <- legend_title
    terra::plot(
      r, type = "classes", col = plot_colours, axes = FALSE,
      main = if (with_legend) title else "", maxcell = cfg$render_maxcell,
      legend = with_legend, plg = if (with_legend) plg else NULL
    )
    finish_map()
  }
  outputs
}

render_count <- function(file, title, legend_title, zero_label = NULL,
                         include_zero = TRUE) {
  observed <- terra::freq(terra::rast(file))
  observed_values <- if (!is.null(observed) && nrow(observed) &&
                         "value" %in% names(observed))
    suppressWarnings(as.numeric(observed$value)) else numeric()
  observed_values <- observed_values[is.finite(observed_values)]
  if (any(observed_values < 0 | observed_values != round(observed_values)))
    stop("Multiplicity raster contains a negative or non-integer value: ",
         file, call. = FALSE)
  if (!isTRUE(include_zero) && any(observed_values == 0))
    stop("Primary multiplicity contains 0; the Core contract requires NA ",
         "outside positive-signal support: ", file, call. = FALSE)

  source <- terra::project(
    terra::rast(file), render_template, method = "near"
  )
  if (!is.null(render_land_mask)) source <- terra::mask(source, render_land_mask)
  binned <- terra::ifel(
    source == 0, 0,
    terra::ifel(source == 1, 1,
      terra::ifel(source == 2, 2,
        terra::ifel(source == 3, 3,
          terra::ifel(source == 4, 4, 5))))
  )
  binned_frequency <- terra::freq(binned)
  if (is.null(binned_frequency) || !nrow(binned_frequency) ||
      !"value" %in% names(binned_frequency))
    stop("No renderable multiplicity classes remain after projection: ",
         file, call. = FALSE)
  present_values <- sort(unique(suppressWarnings(
    as.integer(binned_frequency$value)
  )))
  present_values <- present_values[is.finite(present_values)]
  allowed_values <- if (isTRUE(include_zero)) 0:5 else 1:5
  unexpected_values <- setdiff(present_values, allowed_values)
  if (length(unexpected_values))
    stop("Unexpected binned multiplicity class(es): ",
         paste(unexpected_values, collapse = ", "), call. = FALSE)
  present_values <- intersect(allowed_values, present_values)
  if (!length(present_values))
    stop("No expected multiplicity classes remain after projection: ",
         file, call. = FALSE)

  label_lookup <- c(
    "0" = if (is.null(zero_label)) "0 — none" else zero_label,
    "1" = "1 — unique",
    "2" = "2 — two predictors",
    "3" = "3 — three predictors",
    "4" = "4 — four predictors",
    "5" = "5+ — five or more predictors"
  )
  binned <- terra::as.factor(binned)
  levels(binned) <- data.frame(
    value = present_values,
    label = unname(label_lookup[as.character(present_values)])
  )
  plot_colours <- count_colours[present_values + 1L]
  outputs <- output_pair(file)
  for (i in seq_along(outputs)) {
    with_legend <- i == 1L
    open_png(outputs[i], with_legend)
    count_plg <- if (with_legend) list(
      title = legend_title,
      cex = cfg$count_legend_cex,
      x = "topright",
      inset = cfg$count_legend_inset
    ) else NULL
    terra::plot(
      binned, type = "classes", col = plot_colours, axes = FALSE,
      main = if (with_legend) title else "", maxcell = cfg$render_maxcell,
      legend = with_legend,
      plg = count_plg
    )
    finish_map()
  }
  outputs
}

render_occurrence_map <- function() {
  if (is.null(occurrence_partition))
    stop("The retained Core occurrence partition is unavailable.",
         call. = FALSE)

  partition_csv <- file.path(
    paths$render, paste0(prefix, "_occurrence_vrs_partition.csv")
  )
  write.csv(
    occurrence_partition$data, partition_csv,
    row.names = FALSE, fileEncoding = "UTF-8"
  )

  stem <- paste0(prefix, "_retained_occurrence_records")
  outputs <- file.path(
    paths$render, paste0(stem, c(".png", "_nolegend.png"))
  )
  map_extent <- as.vector(terra::ext(render_template))
  point_xy <- terra::crds(occurrence_partition$points)
  point_data <- terra::values(occurrence_partition$points)
  inner <- point_data$occurrence_vrs_partition == "inner_90pct"
  outer <- point_data$occurrence_vrs_partition == "outer_10pct"

  for (i in seq_along(outputs)) {
    with_legend <- i == 1L
    open_png(outputs[i], with_legend)
    graphics::plot.new()
    graphics::plot.window(
      xlim = map_extent[1:2], ylim = map_extent[3:4], asp = 1
    )
    if (!is.null(boundary)) {
      terra::plot(
        boundary, add = TRUE, col = "#FAFAFA", border = "grey25",
        lwd = 0.55, axes = FALSE
      )
    }
    if (any(inner))
      graphics::points(
        point_xy[inner, 1], point_xy[inner, 2], pch = 21,
        bg = cfg$occurrence_inner_colour, col = "#5F284F",
        cex = cfg$occurrence_point_cex, lwd = 0.45
      )
    if (any(outer))
      graphics::points(
        point_xy[outer, 1], point_xy[outer, 2], pch = 21,
        bg = cfg$occurrence_outer_colour, col = "black",
        cex = cfg$occurrence_point_cex * cfg$peripheral_point_multiplier,
        lwd = 0.55
      )
    if (with_legend) {
      graphics::title(main = "Retained Occurrence Records")
      graphics::legend(
        "topright",
        legend = c(
          paste0("Inner 90% occurrence VRS (n = ", sum(inner), ")"),
          paste0("Outer 10% occurrence VRS (n = ", sum(outer), ")")
        ),
        title = paste0(
          "Empirical Q90 = ",
          formatC(occurrence_partition$threshold, format = "f", digits = 3)
        ),
        pch = 21,
        pt.bg = c(cfg$occurrence_inner_colour, cfg$occurrence_outer_colour),
        col = c("#5F284F", "black"),
        pt.cex = c(
          cfg$occurrence_point_cex,
          cfg$occurrence_point_cex * cfg$peripheral_point_multiplier
        ),
        cex = 0.82, bty = "n"
      )
    }
    grDevices::dev.off()
  }

  list(outputs = outputs, partition_csv = partition_csv)
}

# =============================================================================
# TOP-12 RESTRICTOR PERCENTAGES AND COMPACT COLOUR KEYS
# =============================================================================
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
  out$percentage <- 100 * out$pixel_count / sum(out$pixel_count)
  out <- out[order(-out$percentage, out$variable), , drop = FALSE]
  out$rank <- seq_len(nrow(out))
  out[, c("rank", "variable", "pixel_count", "percentage")]
}

draw_compact_restrictor_legend <- function(frequency_df, output_file,
                                           palette) {
  df <- utils::head(frequency_df, cfg$top_n)
  if (!nrow(df)) {
    grDevices::png(output_file, width = 800, height = 480,
                   res = 200, bg = "white")
    graphics::par(mar = c(0, 0, 0, 0))
    graphics::plot.new()
    graphics::text(0.5, 0.5, "No resolved identities", cex = 1.2)
    grDevices::dev.off()
    return(output_file)
  }

  base_half_width <- 0.49 * 0.85
  base_half_height <- 0.28 * 0.85
  half_width <- base_half_width * cfg$legend_box_width_scale
  half_height <- base_half_height * cfg$legend_box_height_scale
  gap <- cfg$legend_gap
  outer_pad <- 0.04
  n_columns <- min(cfg$legend_columns, nrow(df))
  n_rows <- ceiling(nrow(df) / n_columns)
  column_step <- 2 * half_width + gap
  row_step <- 2 * half_height + gap
  column_centres <- 1 + seq.int(0, n_columns - 1L) * column_step
  row_centres <- rev(seq(from = 0, by = row_step, length.out = n_rows))
  df$x <- rep(column_centres, length.out = nrow(df))
  df$y <- rep(row_centres, each = n_columns)[seq_len(nrow(df))]

  x_min <- min(column_centres) - half_width - outer_pad
  x_max <- max(column_centres) + half_width + outer_pad
  y_min <- min(row_centres) - half_height - outer_pad
  y_max <- max(row_centres) + half_height + outer_pad

  grDevices::png(
    output_file, width = 2 * (x_max - x_min) * cfg$render_dpi,
    height = 2 * (y_max - y_min) * cfg$render_dpi,
    res = cfg$render_dpi, bg = "white"
  )
  graphics::par(mar = c(0, 0, 0, 0), xaxs = "i", yaxs = "i")
  graphics::plot.new()
  graphics::plot.window(xlim = c(x_min, x_max), ylim = c(y_min, y_max))

  shadow_text <- function(x, y, labels, colour, cex) {
    for (dx in c(-0.008, 0, 0.008)) for (dy in c(-0.010, 0, 0.010))
      if (dx != 0 || dy != 0)
        graphics::text(x + dx, y + dy, labels, col = "black", cex = cex)
    graphics::text(x, y, labels, col = colour, cex = cex)
  }

  for (i in seq_len(nrow(df))) {
    fill <- unname(palette[df$variable[i]])
    if (is.na(fill)) fill <- "#808080"
    graphics::rect(
      df$x[i] - half_width, df$y[i] - half_height,
      df$x[i] + half_width, df$y[i] + half_height,
      col = fill, border = "black", lwd = 2.4
    )
    shadow_text(df$x[i], df$y[i] + 0.09,
                df$variable[i], "white", 1.75)
    shadow_text(df$x[i], df$y[i] - 0.09,
                sprintf("%.1f%%", df$percentage[i]), "#FFF3A6", 1.65)
  }
  grDevices::dev.off()
  output_file
}

identity_stems <- c(
  primary_unique = "primary_unique_restrictor",
  secondary_unique = "secondary_unique_restrictor",
  too_high_unique = "too_high_unique_restrictor",
  too_low_unique = "too_low_unique_restrictor"
)
legend_log <- list()
for (identity_name in names(identity_stems)) {
  raster_file <- core_files[[identity_stems[[identity_name]]]]
  frequency_df <- extract_restrictor_frequency(raster_file, dict_sub)
  if (is.null(frequency_df))
    frequency_df <- data.frame(
      rank = integer(), variable = character(), pixel_count = numeric(),
      percentage = numeric(), stringsAsFactors = FALSE
    )
  top12 <- utils::head(frequency_df, cfg$top_n)
  top12_csv <- file.path(
    paths$render, paste0(prefix, "_pixel_counts_", identity_name, "_top12.csv")
  )
  legend_png <- file.path(
    paths$render, paste0(prefix, "_legend_", identity_name, "_top12.png")
  )
  write.csv(top12, top12_csv, row.names = FALSE, fileEncoding = "UTF-8")
  draw_compact_restrictor_legend(top12, legend_png, predictor_colours)
  legend_log[[identity_name]] <- data.frame(
    identity_type = identity_name, top12_csv = top12_csv,
    compact_legend_png = legend_png, stringsAsFactors = FALSE
  )
}

# =============================================================================
# ALL 17 CORE MAPS
# =============================================================================
jobs <- list(
  list(type = "continuous", stem = "mean_vrs", colours = plum,
       title = "Mean VRS", legend = "Mean VRS"),
  list(type = "continuous", stem = "max_vrs", colours = plum,
       title = "Maximum VRS", legend = "Maximum VRS"),
  list(type = "continuous", stem = "vpi", colours = plum,
       title = "Variable Proximity Index", legend = "VPI"),
  list(type = "continuous", stem = "primary_runner_up_proximity_pct",
       colours = proximity_green, title = "Primary Runner-Up Proximity",
       legend = "Proximity (%)", range = c(0, 100)),
  list(type = "continuous", stem = "secondary_runner_up_proximity_pct",
       colours = proximity_green, title = "Secondary Runner-Up Proximity",
       legend = "Proximity (%)", range = c(0, 100)),

  list(type = "categorical", stem = "primary_unique_restrictor",
       colours = predictor_colours, title = "Primary Unique Restrictor"),
  list(type = "categorical", stem = "secondary_unique_restrictor",
       colours = predictor_colours, title = "Secondary Unique Restrictor"),
  list(type = "categorical", stem = "too_high_unique_restrictor",
       colours = predictor_colours, title = "Too-High Unique Restrictor"),
  list(type = "categorical", stem = "too_low_unique_restrictor",
       colours = predictor_colours, title = "Too-Low Unique Restrictor"),

  list(type = "categorical", stem = "primary_resolution",
       colours = primary_resolution_colours, title = "Primary Resolution",
       levels = primary_resolution_levels),
  list(type = "categorical", stem = "secondary_resolution",
       colours = secondary_resolution_colours, title = "Secondary Resolution",
       levels = secondary_resolution_levels),
  list(type = "categorical", stem = "cap_status", colours = cap_colours,
       title = "VRS Cap Status", levels = cap_status_levels),
  list(
    type = "categorical", stem = "valid_mask", colours = valid_colours,
    title = "Valid Analytical Domain",
    levels = data.frame(
      value = c(0L, 1L),
      label = c("outside_valid_domain", "valid_analytical_domain")
    )
  ),

  list(
    type = "count", stem = "primary_resolution_multiplicity_count",
    title = "Primary Resolution Multiplicity",
    legend = paste(
      "L1 equality-group size on positive Core-signal support",
      "NA = unavailable; 1 = unique; 2+ = unresolved", sep = "\n"
    ),
    include_zero = FALSE
  ),
  list(
    type = "count", stem = "secondary_resolution_multiplicity_count",
    title = "Secondary (L2) Resolution Multiplicity",
    legend = paste(
      "L2 equality-group size where Primary is unique",
      "NA = unavailable; 0 = no L2; 1 = unique; 2+ = unresolved",
      sep = "\n"
    ),
    zero = "0 — no second distinct score level",
    include_zero = TRUE
  ),
  list(
    type = "count", stem = "too_high_co_dominance_count",
    title = "Upper-Tail Resolution Multiplicity",
    legend = paste(
      "Positive upper-tail maximum-group size",
      "NA = unavailable; 0 = no signal; 1 = unique; 2+ = unresolved",
      sep = "\n"
    ),
    zero = "0 — no positive upper-tail signal",
    include_zero = TRUE
  ),
  list(
    type = "count", stem = "too_low_co_dominance_count",
    title = "Lower-Tail Resolution Multiplicity",
    legend = paste(
      "Positive lower-tail maximum-group size",
      "NA = unavailable; 0 = no signal; 1 = unique; 2+ = unresolved",
      sep = "\n"
    ),
    zero = "0 — no positive lower-tail signal",
    include_zero = TRUE
  )
)

job_stems <- vapply(jobs, `[[`, character(1), "stem")
if (length(jobs) != 17L || anyDuplicated(job_stems) ||
    !identical(job_stems, core_stems))
  stop("Render jobs do not exactly match the canonical 17-raster inventory.",
       call. = FALSE)

render_one <- function(job) {
  file <- core_files[[job$stem]]
  tryCatch({
    outputs <- switch(
      job$type,
      continuous = render_continuous(
        file, job$colours, job$title, job$legend,
        fixed_range = if (!is.null(job$range)) job$range else NULL
      ),
      categorical = render_categorical(
        file, job$colours, job$title,
        explicit_levels = if (!is.null(job$levels)) job$levels else NULL,
        legend_title = if (!is.null(job$legend)) job$legend else NULL
      ),
      count = render_count(
        file, job$title, job$legend,
        zero_label = if (!is.null(job$zero)) job$zero else NULL,
        include_zero = if (!is.null(job$include_zero))
          job$include_zero else TRUE
      ),
      stop("Unknown render type: ", job$type, call. = FALSE)
    )
    data.frame(
      stem = job$stem, type = job$type, source_file = file,
      with_legend_png = outputs[1], nolegend_png = outputs[2],
      rendered = TRUE, detail = "", stringsAsFactors = FALSE
    )
  }, error = function(e) {
    data.frame(
      stem = job$stem, type = job$type, source_file = file,
      with_legend_png = NA_character_, nolegend_png = NA_character_,
      rendered = FALSE, detail = conditionMessage(e), stringsAsFactors = FALSE
    )
  })
}

cat("\n============================================================\n")
cat("CORE VERA STANDALONE RENDER\n")
cat("Run directory: ", cfg$run_dir, "\n", sep = "")
cat("Profile      : ", cfg$predictor_profile, "\n", sep = "")
cat("Render output: ", paths$render, "\n", sep = "")
cat("============================================================\n\n")

raster_render_log <- do.call(rbind, lapply(jobs, render_one))
occurrence_render <- tryCatch(
  {
    occurrence_outputs <- render_occurrence_map()
    data.frame(
      stem = "retained_occurrence_records", type = "occurrence",
      source_file = cfg$occurrence_file,
      with_legend_png = occurrence_outputs$outputs[1],
      nolegend_png = occurrence_outputs$outputs[2],
      rendered = TRUE,
      detail = paste0("Partition CSV: ", occurrence_outputs$partition_csv),
      stringsAsFactors = FALSE
    )
  },
  error = function(e) data.frame(
    stem = "retained_occurrence_records", type = "occurrence",
    source_file = cfg$occurrence_file,
    with_legend_png = NA_character_, nolegend_png = NA_character_,
    rendered = FALSE, detail = conditionMessage(e),
    stringsAsFactors = FALSE
  )
)
render_log <- rbind(raster_render_log, occurrence_render)
write.csv(render_log,
          file.path(paths$render, paste0(prefix, "_render_manifest.csv")),
          row.names = FALSE)
write.csv(do.call(rbind, legend_log),
          file.path(paths$render, paste0(prefix, "_top12_legend_manifest.csv")),
          row.names = FALSE)
capture.output(
  sessionInfo(),
  file = file.path(paths$render, paste0(prefix, "_render_sessionInfo.txt"))
)

if (any(!render_log$rendered))
  stop(
    "Rendering failed for: ",
    paste(render_log$stem[!render_log$rendered], collapse = ", "),
    "\nSee the render manifest for details.", call. = FALSE
  )

cat("Rendered Core rasters: ", sum(raster_render_log$rendered), " / ",
    nrow(raster_render_log), "\n", sep = "")
cat("Retained-occurrence map: ",
    if (occurrence_render$rendered) "SUCCESS" else "FAILED", "\n", sep = "")
cat("Top-", cfg$top_n, " restrictor tables and keys: ",
    length(legend_log), "\n", sep = "")
cat("Occurrence overlays on attribution maps: OFF\n")
cat("Core analytical files modified: NO\n")
cat("============================================================\n")
