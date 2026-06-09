# =========================
# Parallel Psalms
# Author: Jane Sieters
# Date last edited: 08 june 2026
# Version: 1.0
# =========================
# Script: R/03_tokenize_words
# =========================

source(here::here("R", "00_config.R"))
source(here::here("R", "utils.R"))

words_file <- file.path(
  paths$interim,
  "words.rds"
)

if(file.exists(words_file)) {
  
  log_message("Words dataset already exists.")
  
} else {
  
  psalms_df <- readRDS(
    file.path(
      paths$interim,
      "psalms_clean.rds"
    )
  )
  
  words_df <- psalms_df |>
    tidyr::separate_longer_delim(
      text_clean,
      delim = " "
    ) |>
    rename(
      word = text_clean
    ) |>
    filter(word != "")
  
  save_checkpoint(
    words_df,
    words_file
  )
  
  rm(psalms_df, words_df)
  
  gc()
  
}