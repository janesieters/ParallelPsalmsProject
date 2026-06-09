# =========================
# Parallel Psalms
# Author: Jane Sieters
# Date last edited: 08 june 2026
# Version: 1.0
# =========================
# Script: Lexical index
# =========================

# -------------------------
# Load word-level dataset
# -------------------------

words_df <- readRDS("words_df.rds")

# Expected columns:
# psalm
# verse
# word

# -------------------------
# Create lexical index
# -------------------------

lexical_index <- words_df %>%
  select(psalm, verse, word) %>%
  arrange(word, psalm, verse)

# -------------------------
# Word distribution
# Number of psalms per word
# -------------------------

word_psalm_distribution <- lexical_index %>%
  distinct(word, psalm) %>%
  count(word, name = "n_psalms") %>%
  arrange(desc(n_psalms))

# -------------------------
# Word occurrence counts
# Total occurrences in corpus
# -------------------------

word_frequency <- lexical_index %>%
  count(word, name = "n_occurrences") %>%
  arrange(desc(n_occurrences))

# -------------------------
# Psalm × Word Matrix
# -------------------------

psalm_word_matrix <- lexical_index %>%
  count(psalm, word) %>%
  pivot_wider(
    names_from = word,
    values_from = n,
    values_fill = 0
  )

# -------------------------
# Save outputs
# -------------------------

saveRDS(
  lexical_index,
  "lexical_index.rds"
)

saveRDS(
  word_psalm_distribution,
  "word_psalm_distribution.rds"
)

saveRDS(
  word_frequency,
  "word_frequency.rds"
)

saveRDS(
  psalm_word_matrix,
  "psalm_word_matrix.rds"
)

# -------------------------
# Basic summaries
# -------------------------

cat("\n")
cat("Lexical index rows:", nrow(lexical_index), "\n")
cat("Unique words:", length(unique(lexical_index$word)), "\n")
cat("Psalms:", length(unique(lexical_index$psalm)), "\n")
cat("\n")

cat("Top 20 most frequent words:\n")
print(head(word_frequency, 20))

cat("\nFinished.\n")