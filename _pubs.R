# ---------------------------------------------------------------------------
# _pubs.R — renders publications.yml into HTML.
#
# Sourced by index.qmd (featured only) and research.qmd (everything).
# Nothing here reads the `target:` field: the journal a paper is under review at
# is deliberately never printed. See the header of publications.yml.
# ---------------------------------------------------------------------------

# UTF-8 or nothing: the titles carry "ü", "ğ", "İ" and en dashes, and R will
# silently hand back an empty list if the connection is opened in the wrong
# locale. That failure is invisible in the rendered page, so it is asserted
# against below rather than trusted.
suppressWarnings(Sys.setlocale("LC_CTYPE", "en_US.UTF-8"))

# Bump this if the catalogue legitimately shrinks. It exists so that a parsing
# failure stops the build instead of publishing an empty research page.
PUBS_MIN <- 22L

load_pubs <- function(path = "publications.yml", min_n = PUBS_MIN) {
  con <- file(path, open = "r", encoding = "UTF-8")
  on.exit(close(con), add = TRUE)
  pubs <- yaml::yaml.load(paste(readLines(con, warn = FALSE), collapse = "\n"))

  if (!length(pubs) || length(pubs) < min_n) {
    stop(sprintf(
      "publications.yml parsed to %d entries, expected at least %d. Refusing to build an empty research page.",
      length(pubs), min_n), call. = FALSE)
  }
  ok <- vapply(pubs, function(p) !is.null(p$status) && !is.null(p$title), logical(1))
  if (!all(ok)) {
    stop(sprintf("entries missing title or status: %s",
                 paste(which(!ok), collapse = ", ")), call. = FALSE)
  }
  pubs
}

# minimal markdown emphasis -> html, for the few fields that carry *italics*
.em <- function(x) {
  if (is.null(x) || !nzchar(x)) return("")
  gsub("\\*([^*]+)\\*", "<em>\\1</em>", x)
}

.esc <- function(x) {
  if (is.null(x)) return("")
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  gsub(">", "&gt;", x, fixed = TRUE)
}

.trim <- function(x) {
  if (is.null(x)) return("")
  gsub("\\s+", " ", trimws(x))
}

.authors <- function(x) sub("\\.$", "", .esc(.trim(x)))

# A book chapter carries its own emphasis inside the field, so it is not
# italicised wholesale; a journal name is.
.venue <- function(p) {
  if (!is.null(p$type)) .em(.esc(p$journal))
  else paste0("<span class='pub-venue'>", .em(.esc(p$journal)), "</span>")
}

# The venue line, which is where the disclosure rules live.
.venue_line <- function(p) {
  st <- p$status
  if (identical(st, "published")) {
    bits <- .venue(p)
    tail <- c(p$volume, p$pages, p$note)
    tail <- tail[!vapply(tail, is.null, logical(1))]
    if (length(tail)) bits <- paste0(bits, ", ", paste(unlist(tail), collapse = ", "))
    paste0(bits, ".")
  } else if (identical(st, "forthcoming")) {
    stage <- if (!is.null(p$stage)) paste0(" <span class='pub-stage'>(", .esc(p$stage), ")</span>") else ""
    paste0("Forthcoming, ", .venue(p), ".", stage)
  } else if (identical(st, "randr")) {
    # a `stage` (e.g. a conditional acceptance) replaces the default wording
    lead <- if (!is.null(p$stage)) .esc(p$stage) else "Revise and resubmit"
    paste0(lead, ", ", .venue(p), ".")
  } else if (identical(st, "review")) {
    # journal deliberately withheld
    "Working paper, under review."
  } else {
    "Work in progress."
  }
}

.foot_line <- function(p) {
  bits <- character(0)
  if (!is.null(p$doi)) {
    bits <- c(bits, sprintf("<a href='https://doi.org/%s'>doi:%s</a>", p$doi, p$doi))
  }
  if (!is.null(p$url)) {
    bits <- c(bits, sprintf("<a href='%s'>Journal page</a>", p$url))
  }
  if (!is.null(p$pdf)) {
    bits <- c(bits, sprintf("<a href='%s'>PDF</a>", p$pdf))
  }
  tags <- if (!is.null(p$tags)) {
    sprintf("<span class='pub-tags'>%s</span>", .esc(paste(unlist(p$tags), collapse = " · ")))
  } else NULL
  bits <- c(bits, tags)
  if (!length(bits)) return("")
  paste0("<div class='pub-foot'>", paste(bits, collapse = " &nbsp;·&nbsp; "), "</div>")
}

pub_html <- function(p, show_summary = TRUE) {
  type_note <- if (!is.null(p$type)) paste0(" <span class='pub-stage'>· ", .esc(p$type), "</span>") else ""
  summary <- if (show_summary && !is.null(p$summary)) {
    paste0("<div class='pub-summary'>", .esc(.trim(p$summary)), "</div>")
  } else ""
  paste0(
    "<div class='pub'>",
    "<span class='pub-num'>", .esc(as.character(p$year)), "</span>",
    "<div class='pub-title'>", .esc(.trim(p$title)), "</div>",
    "<div class='pub-meta'>", .authors(p$authors), ". ", .venue_line(p), type_note, "</div>",
    summary,
    .foot_line(p),
    "</div>"
  )
}

# Print every entry with one of `statuses`, in file order.
print_group <- function(pubs, statuses, show_summary = TRUE) {
  sel <- Filter(function(p) p$status %in% statuses, pubs)
  if (!length(sel)) return(invisible(NULL))
  cat(paste(vapply(sel, pub_html, character(1), show_summary = show_summary),
            collapse = "\n"))
  cat("\n")
}

# `featured:` is a rank, not a flag: 1 goes at the top of the home page. The
# order of the shop window is an editorial decision, so it is stated in the data
# rather than inherited from the order the entries happen to sit in the file.
print_featured <- function(pubs, n = 6) {
  sel <- Filter(function(p) !is.null(p$featured), pubs)
  if (!length(sel)) return(invisible(NULL))
  rank <- vapply(sel, function(p) as.numeric(p$featured), numeric(1))
  sel <- sel[order(rank)]
  if (length(sel) > n) sel <- sel[seq_len(n)]
  cat(paste(vapply(sel, pub_html, character(1), show_summary = FALSE),
            collapse = "\n"))
  cat("\n")
}

# Counts used in the prose on the home page, so they can never drift.
pub_counts <- function(pubs) {
  s <- vapply(pubs, function(p) p$status, character(1))
  list(
    total       = length(pubs),
    published   = sum(s == "published"),
    forthcoming = sum(s == "forthcoming"),
    randr       = sum(s == "randr"),
    review      = sum(s == "review"),
    wip         = sum(s == "wip")
  )
}
