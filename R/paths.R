# ==================================================
# Parallel Psalms
# Author: Jane Sieters
# Date created: 08 june 2026
# Version: 1.0
# ==================================================
# Script: paths
# ==================================================

paths <- list(
  raw       = here("data", "raw"),
  interim   = here("data", "interim"),
  processed = here("data", "processed"),
  exports   = here("data", "exports"),
  
  tables    = here("output", "tables"),
  figures   = here("output", "figures"),
  logs      = here("output", "logs")
)

dir.create(paths$raw, recursive = TRUE, showWarnings = FALSE)
dir.create(paths$interim, recursive = TRUE, showWarnings = FALSE)
dir.create(paths$processed, recursive = TRUE, showWarnings = FALSE)
dir.create(paths$exports, recursive = TRUE, showWarnings = FALSE)
dir.create(paths$tables, recursive = TRUE, showWarnings = FALSE)
dir.create(paths$figures, recursive = TRUE, showWarnings = FALSE)
dir.create(paths$logs, recursive = TRUE, showWarnings = FALSE)