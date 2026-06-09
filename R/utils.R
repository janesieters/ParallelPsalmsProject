# =========================
# Parallel Psalms
# Author: Jane Sieters
# Date last edited: 08 june 2026
# Version: 1.0
# =========================
# Script: utils
# =========================

log_message <- function(msg) {
  
  cat(
    format(Sys.time()),
    "-",
    msg,
    "\n"
  )
  
}

save_checkpoint <- function(object, path) {
  
  saveRDS(object, path)
  
  log_message(
    paste("Saved:", basename(path))
  )
  
}