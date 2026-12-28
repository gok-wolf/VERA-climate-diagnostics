#!/usr/bin/env Rscript

# Parse-only smoke test. Confirms that Core VERA repository scripts are present
# and syntactically readable without executing analyses or requiring input data.

expected_scripts <- c(
  "scripts/01_envirem_generation.R",
  "scripts/02_occurrence_preparation.R",
  "scripts/03_core_vera_single_species_no_shape.R",
  "scripts/04_core_vera_single_species_36_no_shape.R",
  "scripts/05_core_vera_single_species.R",
  "scripts/06_core_vera_single_species_36.R",
  "scripts/core_vera_attribution_module.R",
  "scripts/core_vera_render.R"
)

missing_scripts <- expected_scripts[!file.exists(expected_scripts)]
if (length(missing_scripts)) {
  stop("Missing repository scripts: ", paste(missing_scripts, collapse = ", "))
}

for (script in expected_scripts) {
  parse(file = script, keep.source = TRUE)
  message("PARSE PASS: ", script)
}

required_repository_files <- c(
  "README.md",
  "REPRODUCIBILITY.md",
  "scripts/canonical_predictor_dictionary.csv",
  "metadata/script_manifest.csv",
  "metadata/data_manifest.csv",
  "website/_quarto.yml"
)

missing_repository_files <- required_repository_files[
  !file.exists(required_repository_files)
]
if (length(missing_repository_files)) {
  stop("Missing repository files: ",
       paste(missing_repository_files, collapse = ", "))
}

message("Repository smoke test completed successfully.")