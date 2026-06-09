# =========================
# Parallel Psalms
# Author: Jane Sieters
# Date last edited: 08 june 2026
# Version: 1.0
# =========================
# Script: Settings and functions
# =========================

# -------------------------
# Install packages 
# -------------------------
install.packages(c(
  "tidytext",
  "dplyr",
  "stringr",
  "stringi",
  "jsonlite",
  "purrr",
  "xml2",
  "tidyr",
  "proxy"
), repos = "https://cloud.r-project.org")

missing <- packages[!packages %in% installed.packages()[,"Package"]]

if(length(missing) > 0) {
  install.packages(missing)
}

# -------------------------
# Load libraries
# -------------------------
library(tidytext)
library(dplyr)
library(stringr)
library(stringi)
library(jsonlite)
library(purrr)
library(xml2)
library(tidyr)

# -------------------------
# Functions
# -------------------------

# get one psalm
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

# clean hebrew text (remove niqqud and cantillation)
clean_hebrew <- function(text) {
  
  text |>
    stringr::str_remove_all("<[^>]+>") |>
    stringi::stri_trans_general("NFD; [:Nonspacing Mark:] Remove; NFC") |>
    stringr::str_replace_all("[^א-ת ]", " ") |>
    stringr::str_squish()
}
