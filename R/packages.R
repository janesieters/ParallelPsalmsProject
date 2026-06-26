# ==================================================
# Parallel Psalms
# Author: Jane Sieters
# Date created: 08 june 2026
# Version: 1.0
# ==================================================
# Script: packages
# ==================================================

required_packages <- c(
  "here",
  "jsonlite",
  "dplyr",
  "tidyr",
  "stringr",
  "stringi",
  "purrr",
  "here"
)

missing <- required_packages[
  !required_packages %in%
    installed.packages()[, "Package"]
]

if(length(missing) > 0) {
  install.packages(missing)
}

invisible(
  lapply(required_packages,
         library,
         character.only = TRUE)
)