### dataset
# -------------------------
# install packages 
# -------------------------
install.packages(c(
  "tidytext",
  "dplyr",
  "stringr",
  "stringi",
  "jsonlite",
  "purrr",
  "xml2"
), repos = "https://cloud.r-project.org")

# -------------------------
# load libraries
# -------------------------
library(tidytext)
library(dplyr)
library(stringr)
library(stringi)
library(jsonlite)
library(purrr)

# -------------------------
# Function: get one psalm
# -------------------------
get_psalm <- function(psalm_number) {
  
  url <- paste0(
    "https://www.sefaria.org/api/texts/Psalms.",
    psalm_number,
    "?lang=he"
  )
  
  # Read JSON from API
  x <- fromJSON(url)
  
  # Build verse-level dataframe
  data.frame(
    psalm = psalm_number,
    verse = seq_along(x$he),
    text_he = x$he,
    stringsAsFactors = FALSE
  )
}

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
# Save dataset
# -------------------------
# 
# # CSV (portable, good for Excel etc.)
# write.csv(
#   psalms_df,
#   "psalms_hebrew_verses.csv",
#   row.names = FALSE,
#   fileEncoding = "UTF-8"
# )
# 
# # RDS (recommended for R workflows)
# saveRDS(
#   psalms_df,
#   "psalms_hebrew_verses.rds"
# )
# 
# # Done message
# cat("Psalms dataset created successfully.\n")


### psalms in dataset per word, also grammatical pre- and suffixes apart?

# -------------------------
# Remove niqqud + cantillation
# -------------------------

clean_hebrew <- function(text) {
  
  text |>
    stringr::str_remove_all("<[^>]+>") |>   # remove all HTML tags
    stringr::str_replace_all("&\\w+;", " ") |>
    stringi::stri_trans_general("NFD; [:Nonspacing Mark:] Remove; NFC") |>
    stringr::str_replace_all("[[:punct:]]", " ") |>
    stringr::str_squish()
}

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
# remove ultra-common Hebrew function words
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
# Save both datasets
# -------------------------
write.csv(psalms_df, "psalms_hebrew_verses.csv", row.names = FALSE, fileEncoding = "UTF-8")
write.csv(words_df, "psalms_words_hebrew.csv", row.names = FALSE, fileEncoding = "UTF-8")
write.csv(word_freq, "psalms_word_frequencies.csv", row.names = FALSE, fileEncoding = "UTF-8")

saveRDS(psalms_df, "psalms_hebrew_verses.rds")
saveRDS(words_df, "psalms_words_hebrew.rds")
saveRDS(word_freq, "psalms_word_frequencies.rds")

### calculation: for x in y look for exact matches
### calculation: for x in y look for approximate matches
