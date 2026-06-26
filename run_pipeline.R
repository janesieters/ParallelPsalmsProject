# =========================
# Parallel Psalms
# Author: Jane Sieters
# Date created: 08 june 2026
# Version: 1.0
# =========================
# Script: run_pipeline
# =========================

source("R/01_download_psalms.R")
source("R/02_clean_psalms.R")
source("R/03_tokenize_words.R")
source("R/04_build_indices.R")
source("R/05_similarity_analysis.R")


# Parking spot

# -------------------------
# Build pair scaffold
# -------------------------
words <- readRDS("./data/interim/words.rds")
psalms <- sort(unique(words$psalm))

psalm_pairs <- expand.grid(
  psalm_1 = psalms,
  psalm_2 = psalms
) |>
  dplyr::filter(psalm_1 < psalm_2)

pair_table <- psalm_pairs |>
  mutate(
    lexemes = NA_real_,
    morphologies = NA_real_,
    phrases = NA_real_,
    structures = NA_real_,
    themes = NA_real_,
    superscripts = NA_real_
  )

save_checkpoint(
  pair_table,
  file.path(
    paths$exports,
    "psalm_pairs_base.rds"
  )
)

rm(
  words,
  word_freq,
  lexical_index
)

gc()