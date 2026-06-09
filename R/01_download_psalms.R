# =========================
# Parallel Psalms
# Author: Jane Sieters
# Date last edited: 08 june 2026
# Version: 1.0
# =========================
# Script: R/01_download_psalms
# =========================

source(here::here("R", "00_config.R"))
source(here::here("R", "utils.R"))

target_file <- file.path(
  paths$raw,
  "psalms_raw.rds"
)

if(file.exists(target_file)) {
  
  log_message("Raw corpus already exists.")
  
} else {
  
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
  
  log_message("Downloading Psalms")
  
  psalms_df <- purrr::map_dfr(
    1:150,
    get_psalm
  )
  
  save_checkpoint(
    psalms_df,
    target_file
  )
  
  rm(psalms_df)
  
  gc()
  
}