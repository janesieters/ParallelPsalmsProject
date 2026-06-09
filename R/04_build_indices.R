# =========================
# Parallel Psalms
# Author: Jane Sieters
# Date last edited: 08 june 2026
# Version: 1.0
# =========================
# Script: R/04_build_indices
# =========================

source(here::here("R", "00_config.R"))
source(here::here("R", "utils.R"))

words_df <- readRDS(
  file.path(
    paths$interim,
    "words.rds"
  )
)

word_freq <- words_df |>
  count(
    psalm,
    word,
    sort = TRUE
  )

save_checkpoint(
  word_freq,
  file.path(
    paths$processed,
    "word_freq.rds"
  )
)

lexical_index <- words_df |>
  select(
    psalm,
    verse,
    word
  ) |>
  arrange(
    word,
    psalm,
    verse
  )

save_checkpoint(
  lexical_index,
  file.path(
    paths$processed,
    "lexical_index.rds"
  )
)

rm(
  words_df,
  word_freq,
  lexical_index
)

gc()