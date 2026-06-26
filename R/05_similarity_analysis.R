# ==================================================
# Parallel Psalms
# Author: Jane Sieters
# Date created: 08 june 2026
# Version: 1.0
#
# Steps:
#   1. Load project configuration and functions
#   2. Load required datasets
#   3. Compute word counts per psalm
#   4. Compute psalm totals
#   5. Compute global corpus frequencies
#   6. Build psalm-pair word intersections
#   7. Compute enrichment scores
#   8. Aggregate to psalm-pair level
#   9. Merge into master pair scaffold
#   10. Save output
#
# ==================================================
# Script: R/05_similarity_analysis_link_type_lexemes
# ==================================================

source(here::here("R", "packages.R"))
source(here::here("R", "paths.R"))
source(here::here("R", "functions.R"))


# ------------------------------------------------------------
# Load data
# ------------------------------------------------------------

words <- readRDS(
  file.path(paths$interim, "words.rds")
)

pair_table <- readRDS(
  file.path(paths$exports, "psalm_pairs_base.rds")
)


# ============================================================
# STEP 1: WORD COUNTS PER PSALM
# ============================================================

psalm_word_counts <- words |>
  dplyr::count(psalm, word, name = "n")


# ============================================================
# STEP 2: PSALM TOTAL WORD COUNTS
# ============================================================

psalm_totals <- words |>
  dplyr::count(psalm, name = "total_words")


# ============================================================
# STEP 3: CORPUS TOTALS
# ============================================================

corpus_total <- nrow(words)

lexeme_global <- words |>
  dplyr::count(word, name = "global_count")


# ============================================================
# STEP 4: BUILD PAIRWISE WORD ALIGNMENT
# ============================================================

pair_words <- psalm_word_counts |>
  dplyr::inner_join(
    psalm_word_counts,
    by = "word",
    suffix = c("_1", "_2")
  ) |>
  dplyr::filter(psalm_1 < psalm_2)


# ============================================================
# STEP 5: ATTACH PSALM TOTALS
# ============================================================

pair_words <- pair_words |>
  dplyr::left_join(
    psalm_totals,
    by = c("psalm_1" = "psalm")
  ) |>
  dplyr::rename(total_1 = total_words)

pair_words <- pair_words |>
  dplyr::left_join(
    psalm_totals,
    by = c("psalm_2" = "psalm")
  ) |>
  dplyr::rename(total_2 = total_words)


# ============================================================
# STEP 6: ATTACH GLOBAL FREQUENCIES
# ============================================================

pair_words <- pair_words |>
  dplyr::left_join(
    lexeme_global,
    by = "word"
  )


# ============================================================
# STEP 7: ENRICHMENT CALCULATION
# ============================================================

pair_words <- pair_words |>
  dplyr::mutate(
    pair_count = n_1 + n_2,
    pair_total_words = total_1 + total_2,
    pair_rate = pair_count / pair_total_words,
    corpus_rate = global_count / corpus_total,
    lexeme_score = pair_rate / corpus_rate
  )


# ============================================================
# STEP 8: FILTER SIGNIFICANT LEXEMES
# ============================================================

significant_lexemes <- pair_words |>
  dplyr::filter(lexeme_score > 2)


# ============================================================
# STEP 9: AGGREGATE TO PAIR LEVEL
# ============================================================

lexeme_summary <- significant_lexemes |>
  dplyr::group_by(psalm_1, psalm_2) |>
  dplyr::summarise(
    lexemes = n(),
    lexeme_score = sum(lexeme_score),
    .groups = "drop"
  )


# ============================================================
# STEP 10: MERGE INTO PAIR TABLE
# ============================================================

pair_table <- pair_table |>
  dplyr::left_join(
    lexeme_summary,
    by = c("psalm_1", "psalm_2")
  ) |>
  dplyr::mutate(
    lexemes = dplyr::if_else(is.na(lexemes), 0, lexemes),
    lexeme_score = dplyr::if_else(is.na(lexeme_score), 0, lexeme_score)
  )


# ============================================================
# SAVE OUTPUT
# ============================================================

saveRDS(
  pair_table,
  file.path(paths$processed, "lexical_summary.rds")
)

log_message("Lexeme similarity analysis completed.")


# ============================================================
# CLEANUP
# ============================================================

rm(
  words,
  pair_table,
  psalm_word_counts,
  psalm_totals,
  corpus_total,
  lexeme_global,
  pair_words,
  significant_lexemes,
  lexeme_summary
)

gc()