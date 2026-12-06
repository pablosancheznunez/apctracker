#' apctracker: article processing charges and open access publishing costs
#'
#' * [read_openapc()]: APCs paid by institutions, and articles published
#'   under transformative agreements, from OpenAPC;
#' * [journal_apc()]: list prices of journals in OpenAlex and DOAJ;
#' * [institution_apc()]: the articles of an institution in OpenAlex with
#'   their list and paid APCs;
#' * [ecb_rates()] and [convert_currency()]: annual reference exchange
#'   rates of the European Central Bank;
#' * [apc_summary()], [apc_benchmark()] and [agreement_coverage()]:
#'   spending summaries, price comparisons and the share of spending under
#'   transformative agreements.
#'
#' # Paid, list and estimated costs
#'
#' OpenAPC records what institutions report having *paid*, in euros
#' including VAT. OpenAlex holds journals' *list* prices (`apc_list`) and,
#' for some articles, the amount *paid* (`apc_paid`), mostly from OpenAPC.
#' Estimates built on list prices are an upper bound of exposure: they
#' ignore waivers, discounts, agreements and costs paid by co-authors'
#' institutions. Report which kind of figure you use.
#'
#' @references
#' Jahn, N. and Tullney, M. (2016). A study of institutional spending on
#' open access publication fees in Germany. *PeerJ*, 4, e2323.
#' \doi{10.7717/peerj.2323}
#'
#' @keywords internal
"_PACKAGE"

`%||%` <- function(a, b) if (is.null(a) || length(a) == 0L || (length(a) == 1L && is.na(a))) b else a

user_agent <- function(mailto = NULL) {
  paste0("apctracker R package (https://github.com/pablosancheznunez/apctracker",
         if (!is.null(mailto) && nzchar(mailto)) paste0("; mailto:", mailto), ")")
}

http_get <- function(u, mailto = NULL, timeout = 60, tries = 3L) {
  old <- options(timeout = timeout)
  on.exit(options(old))
  for (k in seq_len(tries)) {
    con <- url(u, headers = c(`User-Agent` = user_agent(mailto)))
    txt <- suppressWarnings(tryCatch(readLines(con, warn = FALSE, encoding = "UTF-8"),
                                     error = function(e) NULL))
    try(close(con), silent = TRUE)
    if (!is.null(txt)) return(paste(txt, collapse = "\n"))
    if (k < tries) Sys.sleep(1)
  }
  NULL
}

http_get_json <- function(u, mailto = NULL, timeout = 60) {
  txt <- http_get(u, mailto, timeout)
  if (is.null(txt)) return(NULL)
  tryCatch(jsonlite::fromJSON(txt, simplifyVector = FALSE), error = function(e) NULL)
}

enc <- function(x) utils::URLencode(x, reserved = TRUE)

num <- function(x) suppressWarnings(as.numeric(x %||% NA))
