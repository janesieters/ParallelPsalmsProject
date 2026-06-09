# =========================
# Parallel Psalms
# Author: Jane Sieters
# Date last edited: 08 june 2026
# Version: 1.0
# =========================
# Script: Psalms Cohesion Analysis
# =========================
library(dplyr)
library(tidyr)
library(stringr)
library(tidytext)

# ----------------------------
# Clean Hebrew text
# ----------------------------

clean_hebrew <- function(text) {
  
  text |>
    str_remove_all("<[^>]+>") |>
    stringi::stri_trans_general("NFD; [:Nonspacing Mark:] Remove; NFC") |>
    str_replace_all("[^א-ת ]", " ") |>
    str_squish()
}

psalms_df <- psalms_df %>%
  mutate(text_clean = clean_hebrew(text_he))

# ----------------------------
# STEP 4: Word-level dataset
# ----------------------------

words_df <- psalms_df %>%
  mutate(word = strsplit(text_clean, " ")) %>%
  unnest(word) %>%
  filter(word != "") %>%
  mutate(word = str_squish(word))

# ----------------------------
# STEP 5: Stem (root proxy)
# ----------------------------
# crude approximation: remove last character
# (used as proxy for shared lexical root)

words_df <- words_df %>%
  mutate(stem = substr(word, 1, pmax(nchar(word) - 1, 1)))

# ----------------------------
# STEP 6: Lexical links
# (stem repetition across psalms)
# ----------------------------

lexical_links <- words_df %>%
  distinct(psalm, stem) %>%
  count(stem, name = "n_psalms") %>%
  filter(n_psalms > 1) %>%
  arrange(desc(n_psalms))

# ----------------------------
# STEP 7: Morphological links
# (exact word repetition across psalms)
# ----------------------------

morph_links <- words_df %>%
  distinct(psalm, word) %>%
  count(word, name = "n_psalms") %>%
  filter(n_psalms > 1) %>%
  arrange(desc(n_psalms))

# ----------------------------
# STEP 8: Phrasal links (bigrams)
# ----------------------------

phrases_df <- psalms_df %>%
  mutate(text_clean = clean_hebrew(text_he)) %>%
  unnest_tokens(phrase, text_clean, token = "ngrams", n = 2) %>%
  filter(!is.na(phrase)) %>%
  count(psalm, phrase) %>%
  filter(n > 1) %>%
  arrange(desc(n))

# ----------------------------
# STEP 9: Psalm × Stem matrix
# (for similarity / clustering)
# ----------------------------

psalm_stem_matrix <- words_df %>%
  count(psalm, stem) %>%
  pivot_wider(
    names_from = stem,
    values_from = n,
    values_fill = 0
  )

# ----------------------------
# STEP 10: Psalm similarity (cosine proxy)
# ----------------------------

library(proxy)

mat <- psalm_stem_matrix %>%
  select(-psalm) %>%
  as.matrix()

rownames(mat) <- psalm_stem_matrix$psalm

similarity <- simil(mat, method = "cosine")

similarity_matrix <- as.matrix(similarity)

# ----------------------------
# OUTPUT SUMMARY
# ----------------------------

cat("\n--- SUMMARY ---\n")
cat("Words:", nrow(words_df), "\n")
cat("Unique stems:", length(unique(words_df$stem)), "\n")
cat("Lexical links:", nrow(lexical_links), "\n")
cat("Morph links:", nrow(morph_links), "\n")
cat("Phrasal links:", nrow(phrases_df), "\n")

cat("\nTop lexical stems:\n")
print(head(lexical_links, 10))