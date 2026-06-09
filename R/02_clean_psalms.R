# =========================
# Parallel Psalms
# Author: Jane Sieters
# Date last edited: 08 june 2026
# Version: 1.0
# =========================
# Script: R/02_clean_psalms
# =========================

source(here::here("R", "00_config.R"))
source(here::here("R", "utils.R"))

clean_file <- file.path(
  paths$interim,
  "psalms_clean.rds"
)

if(file.exists(clean_file)) {
  
  log_message("Clean corpus already exists.")
  
} else {
  
  psalms_df <- readRDS(
    file.path(
      paths$raw,
      "psalms_raw.rds"
    )
  )
  
  clean_hebrew <- function(text) {
    
    text |>
      stringr::str_remove_all("<[^>]+>") |>
      stringi::stri_trans_general(
        "NFD; [:Nonspacing Mark:] Remove; NFC"
      ) |>
      stringr::str_replace_all(
        "[^א-ת ]",
        " "
      ) |>
      stringr::str_squish()
    
  }
  
  psalms_df <- psalms_df |>
    mutate(
      text_clean =
        clean_hebrew(text_he)
    )
  
  save_checkpoint(
    psalms_df,
    clean_file
  )
  
  rm(psalms_df)
  
  gc()
  
}