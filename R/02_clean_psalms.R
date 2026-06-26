# ==================================================
# Parallel Psalms
# Author: Jane Sieters
# Date created: 08 june 2026
# Version: 1.0
#
# Steps:
#   1. Load project configuration and functions
#   2. Check if cleaned corpus already exists
#   3. Load raw Sefaria data
#   4. Remove HTML markup
#   5. Remove cantillation/vowel marks
#   6. Remove non-Hebrew artifacts
#   7. Save cleaned corpus
#
# ==================================================
# Script: R/02_clean_psalms
# ==================================================

source(here::here("R", "packages.R"))
source(here::here("R", "paths.R"))
source(here::here("R", "functions.R"))


clean_file <- file.path(
  paths$interim,
  "psalms_clean.rds"
)


# ------------------------------------------------------------
# Stop if already created
# ------------------------------------------------------------

if(file.exists(clean_file)) {
  
  log_message("Clean corpus already exists.")
  
} else {
  
  
  # ----------------------------------------------------------
  # Load raw corpus
  # ----------------------------------------------------------
  
  psalms_df <- readRDS(
    file.path(
      paths$raw,
      "psalms_raw.rds"
    )
  )
  
  
  # ----------------------------------------------------------
  # Clean Hebrew text
  # Function defined in functions.R
  #
  # Removes:
  # - HTML tags from Sefaria
  # - vowel points
  # - cantillation marks
  # - punctuation
  # - non Hebrew characters
  # ----------------------------------------------------------
  
  psalms_clean <- psalms_df |>
    dplyr::mutate(
      text_clean = clean_hebrew(text_he)
    ) |>
    dplyr::select(
      psalm,
      verse,
      text_clean
    )
  
  
  # ----------------------------------------------------------
  # Save cleaned corpus
  # ----------------------------------------------------------
  
  save_checkpoint(
    psalms_clean,
    clean_file
  )
  
  
  # ----------------------------------------------------------
  # Memory cleanup
  # ----------------------------------------------------------
  
  rm(
    psalms_df,
    psalms_clean
  )
  
  gc()
  
}