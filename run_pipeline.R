# =========================
# Parallel Psalms
# Author: Jane Sieters
# Date last edited: 08 june 2026
# Version: 1.0
# =========================
# Script: run_pipeline
# =========================

source("R/00_config.R")

source("R/01_download_psalms.R")
source("R/02_clean_psalms.R")
source("R/03_tokenize_words.R")
source("R/04_build_indices.R")
source("R/05_similarity_analysis.R")

# psalms-project/
#   
#   ├── data/
#   │   ├── raw/
#   │   ├── interim/
#   │   ├── processed/
#   │   └── exports/
#   │
# ├── R/
#   │   ├── 00_config.R
#   │   ├── 01_download_psalms.R
#   │   ├── 02_clean_psalms.R
#   │   ├── 03_tokenize_words.R
#   │   ├── 04_build_indices.R
#   │   ├── 05_similarity_analysis.R
#   │   └── utils.R
#   │
# ├── output/
#   │   ├── tables/
#   │   ├── figures/
#   │   └── logs/
#   │
# ├── run_pipeline.R
# │
# └── README.md