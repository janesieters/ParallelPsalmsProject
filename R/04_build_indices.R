# ==================================================
# Parallel Psalms
# Author: Jane Sieters
# Date created: 08 june 2026
# Version: 1.0
#
# Steps:
#   1. Load project configuration and functions
#   2. Load tokenized corpus
#   3. Build word frequency table (psalm-level)
#   4. Build lexical index (word occurrences)
#   5. Build psalm-pair scaffold (all combinations)
#   6. Save outputs
#   7. Clean memory
#
# ==================================================
# Script: R/04_build_indices
# ==================================================
# ============================================================

source(here::here("R", "packages.R"))
source(here::here("R", "paths.R"))
source(here::here("R", "functions.R"))


# ------------------------------------------------------------
# Load data
# ------------------------------------------------------------

words <- readRDS(
  file.path(paths$interim, "words.rds")
)


# ============================================================
# STEP 1: WORD FREQUENCY (PSALM LEVEL)
# ============================================================

word_freq <- words |>
  dplyr::count(
    psalm,
    word,
    sort = TRUE
  )

save_checkpoint(
  word_freq,
  file.path(paths$processed, "word_freq.rds")
)


# ============================================================
# STEP 2: LEXICAL INDEX
# ============================================================

lexical_index <- words |>
  dplyr::select(
    psalm,
    verse,
    word
  ) |>
  dplyr::arrange(
    word,
    psalm,
    verse
  )

save_checkpoint(
  lexical_index,
  file.path(paths$processed, "lexical_index.rds")
)


# ============================================================
# STEP 3: PSALM PAIR SCAFFOLD
# ============================================================

psalms <- sort(unique(words$psalm))

psalm_pairs <- expand.grid(
  psalm_1 = psalms,
  psalm_2 = psalms
) |>
  dplyr::filter(psalm_1 < psalm_2)

pair_table <- psalm_pairs |>
  dplyr::mutate(
    lexemes = NA_real_,
    morphologies = NA_real_,
    phrases = NA_real_,
    structures = NA_real_,
    themes = NA_real_,
    superscripts = NA_real_
  )

save_checkpoint(
  pair_table,
  file.path(paths$exports, "psalm_pairs_base.rds")
)


# ============================================================
# CLEANUP
# ============================================================

rm(
  words,
  word_freq,
  lexical_index,
  psalms,
  psalm_pairs,
  pair_table
)

gc()