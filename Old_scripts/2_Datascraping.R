# =========================
# Parallel Psalms
# Author: Jane Sieters
# Date last edited: 08 june 2026
# Version: 1.0
# =========================
# Script: Datascraping
# =========================

# -------------------------
# Download all 150 Psalms
# -------------------------
psalms_df <- map_dfr(1:150, get_psalm)

# -------------------------
# Add stable ID (useful later)
# -------------------------
psalms_df <- psalms_df %>%
  mutate(
    id = paste(psalm, verse, sep = ":")
  )

# -------------------------
# Quick checks
# -------------------------
head(psalms_df)
str(psalms_df)

# -------------------------
# Apply cleaning to verse dataset
# -------------------------
psalms_df <- psalms_df %>%
  mutate(text_clean = clean_hebrew(text_he))

# -------------------------
# Tokenize into words and remove empty tokens
# -------------------------
words_df <- psalms_df %>%
  unnest_tokens(
    word,
    text_clean,
    token = "words"
  )
words_df <- words_df %>%
  filter(word != "")

# -------------------------
# remove ultra-common Hebrew function words (later)
# -------------------------
# stop_words_hebrew <- c(
#   "ו", "ה", "ל", "ב", "כ", "מן", "על", "אל", "את", "של"
# )
# 
# words_df <- words_df %>%
#   filter(!word %in% stop_words_hebrew)

# -------------------------
# Create lexeme-ready frequency table
# -------------------------
word_freq <- words_df %>%
  count(psalm, word, sort = TRUE)

# -------------------------
# Save datasets
# -------------------------
saveRDS(psalms_df, "psalms_df.rds")
saveRDS(words_df, "words_df.rds")
saveRDS(word_freq, "word_freq.rds")