#!/usr/bin/env Rscript
# =============================================================================
# CORE VERA ATTRIBUTION — ORDER-INDEPENDENT ENGINE
# Shared module sourced by the canonical production drivers. Sourcing the
# module writes no analytical output.
# =============================================================================
#
# GOVERNING PRINCIPLE
#   If a predictor cannot be identified clearly and on its own, no identity is
#   assigned; the result is NA / unresolved. No canonical output may depend on
#   the order in which predictors are supplied.
#
# IMPLEMENTATION NOTE
#   Lazy-evaluation expression trees (ifel chains) are replaced by a single
#   terra::app() sweep over the predictor stack, evaluated chunk-by-chunk with
#   base R matrix operations. This is a computational reformulation only: the
#   attribution contract, tolerances and tie-handling rules are unchanged.
#
# SCOPE
#   This file contains the production path and nothing else. The cache
#   fingerprint helpers and the cache-injection entry point used to prove
#   order independence live in core_vera_attribution_testing.R and must never
#   be sourced by a production driver.
#
# PUBLIC API
#   load_canonical_dictionary(path)            dictionary + checksum attributes
#   dictionary_subset(dict, variables)         profile-restricted dictionary
#   dictionary_checksum(dict)                  path and MD5 for provenance
#   calc_attribution(...)                      production entry point
# =============================================================================

suppressPackageStartupMessages({
  library(terra)
})


# -----------------------------------------------------------------------------
# DICTIONARY
# -----------------------------------------------------------------------------
load_canonical_dictionary <- function(path, require_full_schema = TRUE) {
  if (!file.exists(path)) stop("Canonical dictionary not found: ", path, call. = FALSE)
  d <- read.csv(path, stringsAsFactors = FALSE)
  need <- if (require_full_schema)
    c("canonical_index", "variable", "family", "profile_19", "profile_36")
  else c("canonical_index", "variable")
  miss <- setdiff(need, names(d))
  if (length(miss))
    stop("Dictionary is missing required columns: ", paste(miss, collapse = ", "),
         call. = FALSE)
  
  v <- trimws(as.character(d$variable))
  if (any(is.na(v) | v == ""))
    stop("Dictionary contains empty or missing variable names.", call. = FALSE)
  d$variable <- v
  idx <- suppressWarnings(as.numeric(d$canonical_index))
  if (any(!is.finite(idx)) || any(idx < 1) || any(abs(idx - round(idx)) > 0))
    stop("canonical_index must be finite positive whole numbers.", call. = FALSE)
  d$canonical_index <- as.integer(round(idx))
  if (anyDuplicated(d$variable))        stop("Dictionary has duplicate variable names.", call. = FALSE)
  if (anyDuplicated(d$canonical_index)) stop("Dictionary has duplicate canonical_index values.", call. = FALSE)
  
  if (require_full_schema) {
    fam <- trimws(as.character(d$family))
    if (any(is.na(fam) | fam == ""))
      stop("Dictionary contains empty family labels.", call. = FALSE)
    d$family <- fam
    for (col in c("profile_19", "profile_36")) {
      x <- d[[col]]
      if (is.character(x)) {
        raw <- toupper(trimws(x))
        allowed <- c("TRUE", "T", "1", "YES", "FALSE", "F", "0", "NO")
        if (any(!raw %in% allowed))
          stop("Column ", col, " contains unrecognised logical values.", call. = FALSE)
        x <- raw %in% c("TRUE", "T", "1", "YES")
      } else x <- as.logical(x)
      if (any(is.na(x)))
        stop("Column ", col, " must be logical for every row.", call. = FALSE)
      d[[col]] <- x
    }
    if (!any(d$profile_19) || !any(d$profile_36))
      stop("Each profile flag must select at least one predictor.", call. = FALSE)
    if (!all(d$variable[d$profile_19] %in% d$variable[d$profile_36]))
      stop("The 19-profile must be a subset of the 36-profile.", call. = FALSE)
  }
  
  d <- d[order(d$canonical_index), , drop = FALSE]
  attr(d, "dictionary_path") <- normalizePath(path, winslash = "/", mustWork = FALSE)
  attr(d, "dictionary_md5")  <- unname(tools::md5sum(path))
  d
}

dictionary_checksum <- function(dict) {
  c(path = attr(dict, "dictionary_path") %||% NA_character_,
    md5  = attr(dict, "dictionary_md5")  %||% NA_character_)
}
`%||%` <- function(a, b) if (is.null(a)) b else a

dictionary_subset <- function(dict, variables) {
  if (anyDuplicated(variables))
    stop("Requested predictor list contains duplicates.", call. = FALSE)
  miss <- setdiff(variables, dict$variable)
  if (length(miss))
    stop("Predictors absent from the canonical dictionary: ",
         paste(miss, collapse = ", "), call. = FALSE)
  d <- dict[dict$variable %in% variables, , drop = FALSE]
  d <- d[order(d$canonical_index), , drop = FALSE]
  attr(d, "dictionary_path") <- attr(dict, "dictionary_path")
  attr(d, "dictionary_md5")  <- attr(dict, "dictionary_md5")
  d
}


# -----------------------------------------------------------------------------
# HARD-FAIL VALIDATION 
# -----------------------------------------------------------------------------
validate_inputs <- function(r_stack, stats_tbl, dict_sub, cap, tol,
                            signal_epsilon, min_valid_frac) {
  terra_datatype <- terra::terraOptions(print = FALSE)$datatype
  if (!identical(terra_datatype, "FLT8S"))
    stop("VERA attribution requires terraOptions(datatype = 'FLT8S').\n",
         "  FLT4S temporary rasters can erase score differences near the ",
         "equality tolerance.", call. = FALSE)
  if (!is.finite(cap) || cap <= 0)
    stop("cap must be a positive finite number.", call. = FALSE)
  if (!is.finite(tol) || tol < 0)
    stop("equality tolerance must be finite and >= 0.", call. = FALSE)
  if (!is.finite(signal_epsilon) || signal_epsilon < 0)
    stop("signal_epsilon must be finite and >= 0.", call. = FALSE)
  if (!is.finite(min_valid_frac) || min_valid_frac <= 0 || min_valid_frac > 1)
    stop("min_valid_frac must lie in (0, 1].", call. = FALSE)
  
  req <- c("variable", "mu", "sd_lower", "sd_upper")
  if (!all(req %in% names(stats_tbl)))
    stop("stats_tbl must contain: ", paste(req, collapse = ", "), call. = FALSE)
  if (anyDuplicated(stats_tbl$variable))
    stop("stats_tbl contains duplicate predictor rows.", call. = FALSE)
  
  v_dict <- dict_sub$variable; v_stats <- stats_tbl$variable; v_rast <- names(r_stack)
  if (anyDuplicated(v_rast)) stop("Raster stack has duplicate layer names.", call. = FALSE)
  if (!setequal(v_dict, v_stats))
    stop("Dictionary subset and stats_tbl are not the same set.\n  only in dictionary: ",
         paste(setdiff(v_dict, v_stats), collapse = ", "), "\n  only in stats: ",
         paste(setdiff(v_stats, v_dict), collapse = ", "), call. = FALSE)
  if (!setequal(v_dict, v_rast))
    stop("Raster layers and the predictor set are not identical.\n  missing from raster: ",
         paste(setdiff(v_dict, v_rast), collapse = ", "), "\n  extra in raster: ",
         paste(setdiff(v_rast, v_dict), collapse = ", "), call. = FALSE)
  
  s <- stats_tbl[match(v_dict, stats_tbl$variable), , drop = FALSE]
  bad <- s$variable[!is.finite(s$mu)]
  if (length(bad)) stop("Non-finite mu for: ", paste(bad, collapse = ", "), call. = FALSE)
  bad <- s$variable[!is.finite(s$sd_lower) | s$sd_lower <= 0]
  if (length(bad)) stop("Invalid sd_lower for: ", paste(bad, collapse = ", "), call. = FALSE)
  bad <- s$variable[!is.finite(s$sd_upper) | s$sd_upper <= 0]
  if (length(bad)) stop("Invalid sd_upper for: ", paste(bad, collapse = ", "), call. = FALSE)
  
  sub <- r_stack[[v_dict]]
  if (terra::nlyr(sub) > 1) {
    ref <- sub[[1]]
    for (j in 2:terra::nlyr(sub))
      if (!isTRUE(terra::compareGeom(ref, sub[[j]], crs = TRUE, ext = TRUE,
                                     rowcol = TRUE, res = TRUE, stopOnError = FALSE)))
        stop("Raster geometry mismatch at layer: ", names(sub)[j], call. = FALSE)
  }
  # Canonical codes are written straight into the identity rasters and are
  # used as multipliers in the core, so a malformed code becomes a malformed
  # identity rather than an error. The checks are staged: each one runs only
  # once the previous has established the type it depends on, so a character
  # or otherwise corrupt column is rejected cleanly instead of raising a
  # coercion warning.
  ci <- dict_sub$canonical_index
  if (is.null(ci) || !length(ci))
    stop("dict_sub$canonical_index is missing or empty.", call. = FALSE)
  if (!is.numeric(ci))
    stop("dict_sub$canonical_index must be numeric; found ", class(ci)[1],
         ".", call. = FALSE)
  if (any(!is.finite(ci)))
    stop("dict_sub$canonical_index contains non-finite values.", call. = FALSE)
  if (any(ci != trunc(ci)))
    stop("dict_sub$canonical_index must be whole numbers.", call. = FALSE)
  if (any(ci < 1))
    stop("dict_sub$canonical_index must be positive; a code of 0 would be ",
         "written as an identity and could not be told apart from an ",
         "unresolved pixel.", call. = FALSE)
  if (anyDuplicated(ci))
    stop("dict_sub$canonical_index must be unique; duplicated codes would ",
         "collapse two predictors onto one identity.", call. = FALSE)
  invisible(TRUE)
}

# -----------------------------------------------------------------------------
# SCORE CACHE
# -----------------------------------------------------------------------------
build_z_cache <- function(r_stack, stats_tbl, dict_sub, cap) {
  vars <- dict_sub$variable
  s <- stats_tbl[match(vars, stats_tbl$variable), , drop = FALSE]
  z <- vector("list", length(vars))
  for (k in seq_along(vars)) {
    x <- r_stack[[vars[k]]]
    x <- ifel(is.finite(x), x, NA)
    zz <- ifel(x < s$mu[k], ((x - s$mu[k]) / s$sd_lower[k])^2,
               ((x - s$mu[k]) / s$sd_upper[k])^2)
    # The contract defines z = min(C, [...]^2). An overflowing square is
    # therefore capped, not discarded: clamping must come first, because a
    # finiteness test applied to Inf would drop the predictor from the pixel
    # entirely and hand the primary identity to the runner-up.
    zz <- ifel(zz > cap, cap, zz)
    zz <- ifel(is.finite(zz), zz, NA)
    z[[k]] <- zz
  }
  names(z) <- vars
  list(z = z, vars = vars,
       codes = setNames(dict_sub$canonical_index, vars))
}

# -----------------------------------------------------------------------------
# CANONICAL LAYER ORDER
# -----------------------------------------------------------------------------
# The kernel returns a matrix and terra::app() discards its column names, so
# the mapping from column position to layer name is asserted inside the kernel
# instead: the matrix is built with these names, and the construction order is
# compared against this list on every chunk. A column inserted, removed or
# reordered in the matrix therefore stops the run rather than silently
# relabelling every layer after it.
CORE_OUTPUT_NAMES <- c(
  "mean_vrs", "level1_score", "vpi",
  "level2_distinct_score", "level3_distinct_score",
  "primary_gap", "secondary_gap",
  "primary_runner_up_proximity_pct", "secondary_runner_up_proximity_pct",
  "primary_co_dominance_count", "secondary_co_dominance_count",
  "primary_unique_index", "secondary_unique_index",
  "too_high_unique_index", "too_low_unique_index",
  "too_high_co_dominance_count", "too_low_co_dominance_count",
  "primary_resolution", "secondary_resolution",
  "cap_status", "n_predictors_at_cap",
  "valid_var_count", "valid_mask", "no_signal_mask"
)

# -----------------------------------------------------------------------------
# CORE (OPTIMIZED)
# Evaluated chunk-by-chunk via terra::app() using fast matrix sweeps.
# Eliminates lazy-expression tree blowups and scales linearly.
# -----------------------------------------------------------------------------
.attribution_core <- function(r_stack, stats_tbl, dict_sub, cap, tol,
                              signal_epsilon, min_valid_frac, cache) {
  
  vars  <- dict_sub$variable
  codes <- setNames(dict_sub$canonical_index, vars)
  s <- stats_tbl[match(vars, stats_tbl$variable), , drop = FALSE]
  P <- length(vars)
  
  # Combine x (raw predictor) and z (capped score) into a single stack for app()
  xz_stack <- c(r_stack[[vars]], terra::rast(cache$z[vars]))
  
  # Prepare static environment for workers
  app_env <- new.env(parent = emptyenv())
  app_env$mu <- s$mu
  app_env$codes <- unname(codes)
  app_env$cap <- cap
  app_env$tol <- tol
  app_env$signal_epsilon <- signal_epsilon
  app_env$min_valid_frac <- min_valid_frac
  app_env$P <- P
  
  calc_pixels <- local({
    mu_vec <- app_env$mu
    c_vec <- app_env$codes
    cap <- app_env$cap
    tol <- app_env$tol
    sig_eps <- app_env$signal_epsilon
    min_valid_frac <- app_env$min_valid_frac
    P <- app_env$P
    min_valid <- max(1L, ceiling(P * min_valid_frac))
    
    function(mat) {
      N <- nrow(mat)
      x <- mat[, 1:P, drop = FALSE]
      z <- mat[, (P+1):(2*P), drop = FALSE]
      ok <- !is.na(z)
      
      # Fast logical flags using column-wise sweep
      is_hi <- sweep(x, 2, mu_vec, ">")
      is_lo <- sweep(x, 2, mu_vec, "<")
      
      hi <- matrix(0, N, P)
      lo <- matrix(0, N, P)
      hi[ok & is_hi] <- z[ok & is_hi]
      lo[ok & is_lo] <- z[ok & is_lo]
      
      z_ok <- z
      z_ok[!ok] <- 0
      
      valid_count <- rowSums(ok)
      pass <- valid_count >= min_valid
      
      sum_z <- rowSums(z_ok)
      
      # Helper for rapid row-wise maximums using pmax
      pmax_na <- function(m) {
        m[!ok] <- -Inf
        res <- do.call(pmax, c(unname(as.data.frame(m)), list(na.rm = TRUE)))
        res[!is.finite(res)] <- NA
        res
      }
      
      level1 <- pmax_na(z)
      n_at_cap <- rowSums(ok & z >= (cap - tol))
      
      th_max <- pmax_na(replace(hi, hi == 0, -Inf))
      tl_max <- pmax_na(replace(lo, lo == 0, -Inf))
      
      # PASS B
      in1 <- ok & (z >= level1 - tol)
      p_count <- rowSums(in1)
      p_idx <- rowSums(sweep(in1, 2, c_vec, "*"))
      
      z_bel1 <- z
      z_bel1[!(ok & z < level1 - tol)] <- -Inf
      level2 <- pmax_na(z_bel1)
      # STRICT ABSENCE RULE: if no score remains below the L1 equality group,
      # L2 is undefined and must remain NA. Assigning zero here would invent a
      # score level that was not present in the predictor set.
      has_level2 <- is.finite(level2)
      level2[!has_level2] <- NA_real_
      
      inh <- ok & is_hi & (hi > 0) & (hi >= th_max - tol)
      th_count <- rowSums(inh)
      th_idx <- rowSums(sweep(inh, 2, c_vec, "*"))
      
      inl <- ok & is_lo & (lo > 0) & (lo >= tl_max - tol)
      tl_count <- rowSums(inl)
      tl_idx <- rowSums(sweep(inl, 2, c_vec, "*"))
      
      # PASS C
      in2 <- ok & !is.na(level2) & (z < level1 - tol) & (abs(z - level2) <= tol)
      s_count <- rowSums(in2)
      s_idx <- rowSums(sweep(in2, 2, c_vec, "*"))
      
      z_bel2 <- z
      z_bel2[!(ok & !is.na(level2) & z < level2 - tol)] <- -Inf
      level3 <- pmax_na(z_bel2)
      # Apply the same rule below the L2 equality group. An absent L3 is an
      # undefined distinct level, not a zero-valued fallback competitor.
      has_level3 <- is.finite(level3)
      level3[!has_level3] <- NA_real_
      
      # MASKS & DERIVED
      no_signal <- pass & !is.na(level1) & (level1 <= sig_eps)
      resolvable <- pass & !no_signal
      
      mean_vrs <- ifelse(pass, sum_z / valid_count, NA)
      vpi <- ifelse(pass, 1 / (1 + mean_vrs), NA)
      
      L1 <- ifelse(pass, level1, NA)
      L2 <- ifelse(pass & has_level2, level2, NA_real_)
      L3 <- ifelse(pass & has_level3, level3, NA_real_)
      
      pc <- ifelse(resolvable, p_count, NA)
      # Pure L2 multiplicity: defined only after a unique Primary establishes
      # an interpretable second distinct level. Primary-unresolved pixels stay
      # NA here; their L1 group size is already carried by pc.
      sc <- ifelse(resolvable & p_count == 1, s_count, NA)
      
      primary_gap <- ifelse(
        !resolvable, NA_real_,
        ifelse(p_count > 1, 0,
               ifelse(has_level2, L1 - L2, NA_real_))
      )
      
      secondary_gap <- ifelse(
        !resolvable | p_count > 1 | !has_level2, NA_real_,
        ifelse(s_count > 1, 0,
               ifelse(has_level3, L2 - L3, NA_real_))
      )
      
      primary_unique <- ifelse(resolvable & p_count == 1, p_idx, NA)

      # IMPORTANT SECOND-LEVEL TIE RULE
      # A uniquely resolved L1 (Primary) remains valid even when two or more
      # predictors share L2. In that case Primary is written normally, but no
      # Secondary identity is selected: secondary_unique stays NA,
      # secondary_resolution is co_dominant (code 2), and s_count records the
      # number of predictors tied at L2. Thus an L2 tie never invalidates an
      # already unique Primary and is never broken by predictor order.
      secondary_unique <- ifelse(
        resolvable & p_count == 1 & s_count == 1,
        s_idx,
        NA
      )
      
      primary_prox <- ifelse(
        !is.na(primary_unique) & has_level2 & L1 > 0,
        100 * L2 / L1, NA_real_
      )
      secondary_prox <- ifelse(
        !is.na(secondary_unique) & has_level3 & L2 > 0,
        100 * L3 / L2, NA_real_
      )
      
      th_unique <- ifelse(resolvable & th_count == 1, th_idx, NA)
      tl_unique <- ifelse(resolvable & tl_count == 1, tl_idx, NA)
      
      thc <- ifelse(resolvable, th_count, NA)
      tlc <- ifelse(resolvable, tl_count, NA)
      
      
      primary_res <- ifelse(!pass, NA, ifelse(no_signal, 3, ifelse(p_count == 1, 1, 2)))
      secondary_res <- ifelse(
        !pass, NA,
        ifelse(
          no_signal, 5,
          ifelse(
            p_count > 1, 3,
            ifelse(!has_level2, 4, ifelse(s_count == 1, 1, 2))
          )
        )
      )
      cap_status <- ifelse(!pass, NA, ifelse(n_at_cap == 0, 1, ifelse(n_at_cap == 1, 2, 3)))
      n_at_cap_out <- ifelse(pass, n_at_cap, NA)
      
      valid_mask <- ifelse(pass, 1, 0)
      no_signal_mask <- ifelse(no_signal, 1, 0)
      
      # Columns carry their layer names here, at the point of construction, so
      # that the order can be checked against the canonical list rather than
      # assumed. terra::app() drops these names, which is why the check has to
      # happen inside the kernel.
      out <- cbind(
        mean_vrs = mean_vrs,
        level1_score = L1,
        vpi = vpi,
        level2_distinct_score = L2,
        level3_distinct_score = L3,
        primary_gap = primary_gap,
        secondary_gap = secondary_gap,
        primary_runner_up_proximity_pct = primary_prox,
        secondary_runner_up_proximity_pct = secondary_prox,
        primary_co_dominance_count = pc,
        secondary_co_dominance_count = sc,
        primary_unique_index = primary_unique,
        secondary_unique_index = secondary_unique,
        too_high_unique_index = th_unique,
        too_low_unique_index = tl_unique,
        too_high_co_dominance_count = thc,
        too_low_co_dominance_count = tlc,
        primary_resolution = primary_res,
        secondary_resolution = secondary_res,
        cap_status = cap_status,
        n_predictors_at_cap = n_at_cap_out,
        valid_var_count = valid_count,
        valid_mask = valid_mask,
        no_signal_mask = no_signal_mask
      )
      if (!identical(colnames(out), CORE_OUTPUT_NAMES))
        stop("Kernel output columns do not match the canonical layer order.\n",
             "  built   : ", paste(colnames(out), collapse = ", "), "\n",
             "  expected: ", paste(CORE_OUTPUT_NAMES, collapse = ", "),
             call. = FALSE)
      out
    }
  })
  
  # Probe the kernel once, on a single synthetic row, so that a column-order
  # mistake is reported with a message that names the offending layers.
  # terra::app() probes the function too, but replaces any error it raises with
  # a generic "cannot use this function", which would hide the cause.
  probe <- calc_pixels(matrix(0, nrow = 1L, ncol = 2L * P))
  if (!identical(colnames(probe), CORE_OUTPUT_NAMES))
    stop("Kernel output columns do not match the canonical layer order.\n",
         "  built   : ", paste(colnames(probe), collapse = ", "), "\n",
         "  expected: ", paste(CORE_OUTPUT_NAMES, collapse = ", "),
         call. = FALSE)
  rm(probe)

  # Process the combined predictor-score stack in one chunked raster sweep.
  res_stack <- terra::app(xz_stack, fun = calc_pixels)
  if (terra::nlyr(res_stack) != length(CORE_OUTPUT_NAMES))
    stop("Attribution returned ", terra::nlyr(res_stack), " layers; ",
         length(CORE_OUTPUT_NAMES), " were expected.", call. = FALSE)
  names(res_stack) <- CORE_OUTPUT_NAMES
  
  # Standardize the returned object mapping
  list(
    dictionary = dict_sub,
    equality_tolerance = tol, signal_epsilon = signal_epsilon,
    cap = cap, min_valid_frac = min_valid_frac,
    mean_vrs = res_stack[["mean_vrs"]], max_vrs = res_stack[["level1_score"]], vpi = res_stack[["vpi"]],
    level1_score = res_stack[["level1_score"]], level2_distinct_score = res_stack[["level2_distinct_score"]], level3_distinct_score = res_stack[["level3_distinct_score"]],
    primary_gap = res_stack[["primary_gap"]],
    secondary_gap = res_stack[["secondary_gap"]],
    primary_runner_up_proximity_pct = res_stack[["primary_runner_up_proximity_pct"]],
    secondary_runner_up_proximity_pct = res_stack[["secondary_runner_up_proximity_pct"]],
    primary_co_dominance_count = res_stack[["primary_co_dominance_count"]], secondary_co_dominance_count = res_stack[["secondary_co_dominance_count"]],
    primary_unique_index = res_stack[["primary_unique_index"]], secondary_unique_index = res_stack[["secondary_unique_index"]],
    too_high_unique_index = res_stack[["too_high_unique_index"]], too_low_unique_index = res_stack[["too_low_unique_index"]],
    too_high_co_dominance_count = res_stack[["too_high_co_dominance_count"]], too_low_co_dominance_count  = res_stack[["too_low_co_dominance_count"]],
    primary_resolution = res_stack[["primary_resolution"]], secondary_resolution = res_stack[["secondary_resolution"]],
    cap_status = res_stack[["cap_status"]], n_predictors_at_cap = res_stack[["n_predictors_at_cap"]],
    valid_var_count = res_stack[["valid_var_count"]],
    valid_mask = res_stack[["valid_mask"]], no_signal_mask = res_stack[["no_signal_mask"]]
  )
}

# -----------------------------------------------------------------------------
# PRODUCTION ENTRY POINT
calc_attribution <- function(r_stack, stats_tbl, dict_sub, cap, tol,
                             signal_epsilon = 0, min_valid_frac = 0.50) {
  validate_inputs(r_stack, stats_tbl, dict_sub, cap, tol, signal_epsilon, min_valid_frac)
  cache <- build_z_cache(r_stack, stats_tbl, dict_sub, cap)
  .attribution_core(r_stack, stats_tbl, dict_sub, cap, tol,
                    signal_epsilon, min_valid_frac, cache)
}

cat("Core VERA attribution module loaded (production path only).\n")
cat("  calc_attribution(stack, stats, dict_sub, cap, tol, signal_epsilon)\n")
