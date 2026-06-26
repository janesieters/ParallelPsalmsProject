# ==================================================
# Parallel Psalms
# Author: Jane Sieters
# Date created: 08 june 2026
# Version: 1.0
#
# Steps:
#   1. Load project configuration and functions
#   2. Check if outputs already exist
#   3. Load cleaned corpus
#   4. Tokenize verses into words
#   5. Build full word dataset
#   6. Build content-word dataset (stopwords removed)
#   7. Save outputs
#
# ==================================================
# Script: R/03_tokenize_words
# ==================================================

source(here::here("R", "packages.R"))
source(here::here("R", "paths.R"))
source(here::here("R", "functions.R"))


# ------------------------------------------------------------
# File paths
# ------------------------------------------------------------

words_file <- file.path(
  paths$interim,
  "words.rds"
)

content_words_file <- file.path(
  paths$interim,
  "content_words.rds"
)


# ============================================================
# STEP 1: TOKENIZE WORDS
# ============================================================

if(file.exists(words_file)) {
  
  log_message("Words dataset already exists.")
  
} else {
  
  # -------------------------
  # Load cleaned corpus
  # -------------------------
  
  psalms_clean <- readRDS(
    file.path(
      paths$interim,
      "psalms_clean.rds"
    )
  )
  
  # -------------------------
  # Tokenize into words
  # -------------------------
  
  words <- psalms_clean |>
    tidyr::separate_longer_delim(
      text_clean,
      delim = " "
    ) |>
    dplyr::rename(word = text_clean) |>
    dplyr::filter(word != "")
  
  # -------------------------
  # Save tokenized corpus
  # -------------------------
  
  save_checkpoint(
    words,
    words_file
  )
  
  rm(psalms_clean)
  gc()
}


# ============================================================
# STEP 2: BUILD CONTENT WORDS
# ============================================================

if(file.exists(content_words_file)) {
  
  log_message("Content words dataset already exists.")
  
} else {
  
  # -------------------------
  # Load tokenized corpus
  # -------------------------
  
  words <- readRDS(
    file.path(
      paths$interim,
      "words.rds"
    )
  )
  
  # -------------------------
  # Filter stopwords + artifacts
  # (defined in functions.R)
  # -------------------------
  
  content_words <- make_content_words(words)
  
  # -------------------------
  # Save content words
  # -------------------------
  
  save_checkpoint(
    content_words,
    content_words_file
  )
  
  rm(words, content_words)
  gc()
}