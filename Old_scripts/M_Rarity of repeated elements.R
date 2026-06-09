# =========================
# Parallel Psalms
# Author: Jane Sieters
# Date last edited: 08 june 2026
# Version: 1.0
# =========================
# Script: Rarity of repeated elements
# =========================

library(dplyr)

words_df <- readRDS("words_df.rds")

# Ensure clean stem exists (from previous script)
words_df <- words_df %>%
  mutate(stem = substr(word, 1, pmax(nchar(word) - 1, 1)))

# -----------------------------------------
# STEP 1: Define a function for a psalm pair
# -----------------------------------------

compute_enrichment <- function(p1, p2, df) {
  
  pair_df <- df %>%
    filter(psalm %in% c(p1, p2))
  
  pair_size <- nrow(pair_df)
  
  corpus_size <- nrow(df)
  
  pair_counts <- pair_df %>%
    count(stem, name = "pair_count")
  
  corpus_counts <- df %>%
    count(stem, name = "corpus_count")
  
  merged <- pair_counts %>%
    left_join(corpus_counts, by = "stem") %>%
    mutate(
      pair_rate = pair_count / pair_size,
      corpus_rate = corpus_count / corpus_size,
      enrichment = pair_rate / corpus_rate
    )
  
  merged %>%
    mutate(psalm1 = p1, psalm2 = p2)
}

# -----------------------------------------
# STEP 2: Get psalm pairs
# -----------------------------------------

psalms <- unique(words_df$psalm)

pairs <- expand.grid(psalm1 = psalms, psalm2 = psalms) %>%
  filter(psalm1 < psalm2)

# -----------------------------------------
# STEP 3: Run enrichment calculation
# -----------------------------------------

library(purrr)

enrichment_results <- pmap_dfr(pairs, function(psalm1, psalm2) {
  compute_enrichment(psalm1, psalm2, words_df)
})

# -----------------------------------------
# STEP 4: Filter meaningful signals
# -----------------------------------------

strong_enrichment <- enrichment_results %>%
  filter(enrichment > 2) %>%   # at least 2x over baseline
  arrange(desc(enrichment))

# -----------------------------------------
# STEP 5: Save outputs
# -----------------------------------------

saveRDS(enrichment_results, "enrichment_results.rds")
saveRDS(strong_enrichment, "strong_enrichment.rds")

# -----------------------------------------
# STEP 6: Quick inspection
# -----------------------------------------

cat("\nTop enriched lexeme links:\n")
print(head(strong_enrichment, 20))