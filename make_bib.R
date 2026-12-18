# ---------------------------------------------------------------------------
# make_bib.R — writes files/publications.bib from publications.yml.
#
# Runs as a Quarto pre-render step, so the .bib on the site can never drift
# from the research page: both come from the same file.
#
# The point of this file is that the publication list should be typed once.
# ORCID, ResearchGate, Google Scholar, Zotero and Mendeley all import BibTeX.
# ---------------------------------------------------------------------------

suppressWarnings(Sys.setlocale("LC_CTYPE", "en_US.UTF-8"))
source("_pubs.R")

# The display strings in publications.yml are abbreviated for the page; BibTeX
# wants full names. Only four distinct author lists exist, so they are mapped
# explicitly rather than guessed at.
AUTHORS <- c(
  "Baykal, T. O."                  = "Baykal, Tuğba Ortay",
  "Baykal, T. O. and E. G. Genç"   = "Baykal, Tuğba Ortay and Genç, Elif Güneren",
  "Baykal, T. O. and M. Baykal"    = "Baykal, Tuğba Ortay and Baykal, Melikşah",
  "Ortay Gökçe, T."                = "Ortay Gökçe, Tuğba"
)

.authors_bib <- function(x) {
  hit <- AUTHORS[[x]]
  if (is.null(hit)) {
    warning("no BibTeX author mapping for: ", x, " (using the display string)")
    return(x)
  }
  hit
}

# ASCII, lower case, no punctuation: a citation key has to survive every
# reference manager that will ever read it.
.slug <- function(x, n = 1) {
  x <- iconv(x, to = "ASCII//TRANSLIT", sub = "")
  x <- tolower(gsub("[^A-Za-z ]", " ", x))
  w <- Filter(nzchar, strsplit(x, "\\s+")[[1]])
  stop_words <- c("the","a","an","of","in","on","and","for","from","to","is",
                  "are","does","did","what","which","with","under","through","no")
  w <- w[!(w %in% stop_words)]
  paste(head(w, n), collapse = "")
}

`%||%` <- function(a, b) if (is.null(a)) b else a

.field <- function(name, value) {
  if (is.null(value) || !nzchar(as.character(value))) return(NULL)
  v <- gsub("\\s+", " ", trimws(as.character(value)))
  # protect capitals in titles, and escape the characters BibTeX reads as syntax
  v <- gsub("([&%#$])", "\\\\\\1", v)
  sprintf("  %-12s = {%s},", name, v)
}

entry_bib <- function(p) {
  key <- sprintf("%s%s%s",
                 if (grepl("Gökçe", p$authors)) "ortaygokce" else "baykal",
                 p$year, .slug(p$title))

  type <- if (!is.null(p$type)) "incollection"
          else if (p$status %in% c("published", "forthcoming")) "article"
          else "unpublished"

  note <- switch(p$status,
    published   = p$note,
    forthcoming = if (!is.null(p$stage)) paste0("Forthcoming (", p$stage, ")") else "Forthcoming",
    randr       = paste0(p$stage %||% "Revise and resubmit", ", ", p$journal),
    review      = "Working paper, under review",
    wip         = "Work in progress",
    NULL)

  lines <- c(
    sprintf("@%s{%s,", type, key),
    .field("author",    .authors_bib(p$authors)),
    .field("title",     .trim(p$title)),
    .field("year",      p$year),
    # a journal name is printed only where the page prints one
    if (p$status %in% c("published", "forthcoming") && is.null(p$type))
      .field("journal", p$journal),
    if (!is.null(p$type)) .field("booktitle", p$booktitle),
    if (!is.null(p$type)) .field("editor",    p$editor),
    if (!is.null(p$type)) .field("publisher", p$publisher),
    # "14(9)" is how a citation reads, but BibTeX wants volume and number apart
    .field("volume",    sub("^([^(]+)\\(.*$", "\\1", p$volume %||% "")),
    .field("number",    if (grepl("\\(", p$volume %||% "")) sub("^[^(]*\\(([^)]*)\\).*$", "\\1", p$volume)),
    .field("pages",     p$pages),
    .field("doi",       p$doi),
    .field("abstract",  .trim(p$summary)),
    .field("keywords",  if (!is.null(p$tags)) paste(unlist(p$tags), collapse = ", ")),
    .field("note",      note),
    "}"
  )
  paste(Filter(Negate(is.null), lines), collapse = "\n")
}

pubs <- load_pubs()

header <- c(
  "% Publications of Tuğba Ortay Baykal, Ph.D.",
  "% https://tugbaortaybaykal.github.io",
  "%",
  "% Generated from publications.yml. Do not edit by hand: edit that file and",
  "% re-render, or the .bib and the website will disagree.",
  "%",
  "% Encoding is UTF-8. In LaTeX use biblatex with biber, or add",
  "% \\usepackage[utf8]{inputenc} for the Turkish characters.",
  sprintf("%% %d entries.", length(pubs)),
  ""
)

entries <- vapply(pubs, entry_bib, character(1))

# Citation keys must be unique or reference managers silently drop entries.
keys <- sub("^@[a-z]+\\{([^,]+),.*$", "\\1", entries)
dup <- keys[duplicated(keys)]
if (length(dup)) {
  stop("duplicate citation keys: ", paste(unique(dup), collapse = ", "), call. = FALSE)
}

dir.create("files", showWarnings = FALSE)
writeLines(c(header, paste(entries, collapse = "\n\n")),
           "files/publications.bib", useBytes = TRUE)

message(sprintf("make_bib.R: wrote files/publications.bib (%d entries, all keys unique)",
                length(pubs)))
