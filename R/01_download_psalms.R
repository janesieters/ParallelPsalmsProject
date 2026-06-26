# ==================================================
# Parallel Psalms
# Author: Jane Sieters
# Date created: 08 june 2026
# Version: 1.0
#
# Steps:
#   1. Load project configuration and functions
#   2. Check if raw corpus already exists
#   3. Query Sefaria API per psalm
#   4. Build structured dataframe
#   5. Save raw corpus
#
# ==================================================
# Script: R/01_download_psalms
# ==================================================

source(here::here("R", "packages.R"))
source(here::here("R", "paths.R"))
source(here::here("R", "functions.R"))


target_file <- file.path(
  paths$raw,
  "psalms_raw.rds"
)


# ------------------------------------------------------------
# Stop if already exists
# ------------------------------------------------------------

if(file.exists(target_file)) {
  
  log_message("Raw corpus already exists.")
  
} else {
  
  
  # ----------------------------------------------------------
  # Fetch single psalm from Sefaria API
  # ----------------------------------------------------------
  
  get_psalm <- function(psalm_number) {
    
    url <- paste0(
      "https://www.sefaria.org/api/texts/Psalms.",
      psalm_number,
      "?lang=he"
    )
    
    x <- jsonlite::fromJSON(url)
    
    data.frame(
      psalm = psalm_number,
      verse = seq_along(x$he),
      text_he = x$he,
      stringsAsFactors = FALSE
    )
  }
  
  
  # ----------------------------------------------------------
  # Download full Psalter (1–150)
  # ----------------------------------------------------------
  
  log_message("Downloading Psalms from Sefaria")
  
  psalms_raw <- purrr::map_dfr(
    1:150,
    get_psalm
  )
  
  
  # ----------------------------------------------------------
  # Save raw corpus
  # ----------------------------------------------------------
  
  save_checkpoint(
    psalms_raw,
    target_file
  )
  
  
  # ----------------------------------------------------------
  # Cleanup
  # ----------------------------------------------------------
  
  rm(psalms_raw)
  gc()
  
}