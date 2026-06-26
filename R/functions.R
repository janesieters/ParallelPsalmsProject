# ==================================================
# Parallel Psalms
# Author: Jane Sieters
# Date created: 08 june 2026
# Version: 1.0
# ==================================================
# Script: functions
# ==================================================


# -------------------------
# Log
# -------------------------
log_message <- function(msg) {
  
  cat(
    format(Sys.time()),
    "-",
    msg,
    "\n"
  )
  
}

# -------------------------
# Save file
# -------------------------
save_checkpoint <- function(object, path) {
  
  saveRDS(object, path)
  
  log_message(
    paste("Saved:", basename(path))
  )
  
}

# -------------------------
# Datascraping psalms
# -------------------------
get_psalm <- function(psalm_number) {
  
  url <- paste0(
    "https://www.sefaria.org/api/texts/Psalms.",
    psalm_number,
    "?lang=he"
  )
  
  x <- jsonlite::fromJSON(url)
  
  data.frame(
    psalm = psalm_number,
    verse = seq_along(x$he),
    text_he = x$he,
    stringsAsFactors = FALSE
  )
  
}

# -------------------------
# Clean to consonant only
# -------------------------
clean_hebrew <- function(text) {
  
  text |>
    stringr::str_remove_all("<[^>]+>") |>
    stringi::stri_trans_general(
      "NFD; [:Nonspacing Mark:] Remove; NFC"
    ) |>
    stringr::str_replace_all(
      "[^א-ת ]",
      " "
    ) |>
    stringr::str_squish()
  
}

# =========================
# Hebrew STOPWORD SYSTEM
#     for lexical analysis exclude: conjunctions, prepositions, particles, negative adverbs, pronouns
# =========================

# -------------------------
# 1. Grammatical particles (core function words)
# These drive syntax but not lexical meaning
# -------------------------
function_words <- c(
  "כי",   # for / because
  "לא",   # not
  "על",   # on / upon / about
  "את",   # direct object marker (no English equivalent)
  "כל",   # all / every
  "מן",   # from
  "אל",   # to / toward
  "אם",   # if
  "גם",   # also / even
  "או",   # or
  "אך",   # but / only
  "מה",   # what
  "מי",   # who
  "כן"    # thus / so
)

# -------------------------
# 2. Prepositions + bound forms
# Often attached semantically but functionally grammatical
# -------------------------
prepositions <- c(
  "ב",    # in / with / by
  "ל",    # to / for
  "כ",    # like / as
  "מ",    # from
  "ו",    # and
  "ש"     # that / which
)

# -------------------------
# 3. Pronouns (high-frequency discourse glue)
# -------------------------
pronouns <- c(
  "אני",   # I
  "אתה",   # you (masc)
  "הוא",   # he
  "היא",   # she
  "לי",    # to me
  "לך",    # to you
  "לו",    # to him
  "להם",   # to them
  "לנו",   # to us
  "בו",    # in him/it
  "בך"     # in you
)

# -------------------------
# 4. Negation + discourse particles
# -------------------------
discourse <- c(
  "לא",   # not (kept also in function words, but listed for clarity)
  "אין",  # there is not
  "עוד",  # still / anymore
  "גם"    # also (duplicate in function words; OK conceptually)
)

# -------------------------
# 5. Psalm superscrips (STRUCTURAL, not lexical)
# THESE ARE CRUCIAL FOR "structural links" later
# -------------------------
superscripts <- c(
  "לדוד",     # of David
  "למנצח",    # to the choirmaster
  "מזמור",    # psalm
  "שיר",      # song
  "סלה"       # selah (liturgical marker)
)

# -------------------------
# 6. Named theological anchors (OPTIONAL: depends on research goal)
# These can distort lexical significance if left in
# -------------------------
divine_names <- c(
  "יהוה",     # YHWH
  "אלהים",    # God
  "אלהי",     # my God
  "אלהינו",   # our God
  "אדני",     # Lord
  "יה"        # Yah
)

# -------------------------
# 7. Combine (MASTER STOPLIST)
# -------------------------
stopwords_he <- unique(c(
  function_words,
  prepositions,
  pronouns,
  discourse,
  superscripts
  # stop_named_theology  # <- enable ONLY if testing theological-neutral model
))

# -------------------------
# Content word filter
# -------------------------
make_content_words <- function(words) {
  
  words |>
    dplyr::filter(
      !word %in% stopwords_he
    ) |>
    dplyr::filter(
      !word %in% artifact_words
    ) |>
    dplyr::filter(
      stringr::str_length(word) > 1
    )
  
}