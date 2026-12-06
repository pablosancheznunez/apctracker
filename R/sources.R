openapc_urls <- c(
  apc = "https://raw.githubusercontent.com/OpenAPC/openapc-de/master/data/apc_de.csv",
  agreements = "https://raw.githubusercontent.com/OpenAPC/openapc-de/master/data/transformative_agreements/transformative_agreements.csv"
)

#' Read OpenAPC data
#'
#' Reads the OpenAPC data set of article processing charges paid by
#' institutions, or its data set of articles published under
#' transformative agreements, from the OpenAPC repository or from a local
#' copy, and optionally keeps some institutions or years.
#'
#' @param file A local CSV file in OpenAPC format. When `NULL` (default)
#'   the current file is downloaded, which takes some seconds: save it
#'   with [utils::write.csv()] if you use it often.
#' @param dataset `"apc"` for APC payments, `"agreements"` for
#'   transformative agreements. Ignored when `file` is given.
#' @param institution Optional institution names to keep (as written in
#'   OpenAPC; matched ignoring case).
#' @param period Optional years to keep.
#' @param timeout Seconds to wait for the download.
#' @return A data frame with the OpenAPC columns, among them
#'   `institution`, `period`, `euro`, `doi`, `is_hybrid`, `publisher`,
#'   `journal_full_title` and `issn`; agreements also have `agreement`.
#' @examples
#' x <- read_openapc(system.file("extdata", "openapc_sample.csv", package = "apctracker"))
#' head(x[, c("institution", "period", "euro", "publisher")])
#' \donttest{
#' all <- read_openapc(period = 2023)
#' }
#' @export
read_openapc <- function(file = NULL, dataset = c("apc", "agreements"), institution = NULL, period = NULL,
                         timeout = 300) {
  dataset <- match.arg(dataset)
  src <- if (is.null(file)) {
    txt <- http_get(openapc_urls[[dataset]], timeout = timeout)
    if (is.null(txt)) {
      message("OpenAPC could not be reached; returning no rows.")
      return(data.frame(institution = character(), period = integer(), euro = numeric(), doi = character(),
                        is_hybrid = logical(), publisher = character(), journal_full_title = character(),
                        issn = character(), stringsAsFactors = FALSE))
    }
    textConnection(txt)
  } else {
    if (!file.exists(file)) stop("`file` does not exist.", call. = FALSE)
    file
  }
  x <- utils::read.csv(src, stringsAsFactors = FALSE, encoding = "UTF-8", na.strings = c("NA", ""))
  if (inherits(src, "connection")) close(src)
  if (!all(c("institution", "period", "euro") %in% names(x))) {
    stop("The file is not in OpenAPC format.", call. = FALSE)
  }
  if (!is.null(institution)) x <- x[tolower(x$institution) %in% tolower(institution), , drop = FALSE]
  if (!is.null(period)) x <- x[x$period %in% period, , drop = FALSE]
  if ("is_hybrid" %in% names(x)) x$is_hybrid <- as.logical(x$is_hybrid)
  x$euro <- as.numeric(x$euro)
  rownames(x) <- NULL
  x
}

#' Journal APC list prices
#'
#' Looks up each journal by ISSN in OpenAlex and in DOAJ and returns its
#' listed article processing charge.
#'
#' @param issn Character vector of ISSNs.
#' @param api_key An OpenAlex API key (free, recommended); defaults to the
#'   `OPENALEX_API_KEY` environment variable.
#' @param mailto An e-mail address to identify yourself to the services.
#' @param delay Seconds to wait between journals.
#' @return A data frame with one row per ISSN: `issn`, `journal`,
#'   `publisher`, `is_oa`, `in_doaj`, `apc_usd` (OpenAlex, in US dollars),
#'   `doaj_has_apc`, `doaj_price` and `doaj_currency` (the highest price
#'   listed in DOAJ, in its currency).
#' @examples
#' \donttest{
#' journal_apc(c("1932-6203", "2050-084X"))
#' }
#' @export
journal_apc <- function(issn, api_key = Sys.getenv("OPENALEX_API_KEY"), mailto = NULL, delay = 0.1) {
  rows <- lapply(seq_along(issn), function(i) {
    s <- trimws(issn[i])
    oa <- http_get_json(paste0("https://api.openalex.org/sources/issn:", enc(s),
                               "?select=display_name,host_organization_name,apc_usd,is_oa,is_in_doaj",
                               key_param(api_key), mail_param(mailto)), mailto)
    dj <- http_get_json(paste0("https://doaj.org/api/search/journals/", enc(paste0("issn:", s))), mailto)
    apc <- if (length(dj$results)) dj$results[[1]]$bibjson$apc else NULL
    top <- if (length(apc$max)) apc$max[[which.max(vapply(apc$max, function(p) num(p$price), 1))]] else NULL
    if (delay > 0 && i < length(issn)) Sys.sleep(delay)
    data.frame(issn = s, journal = oa$display_name %||% (if (length(dj$results)) dj$results[[1]]$bibjson$title) %||% NA_character_,
               publisher = oa$host_organization_name %||% NA_character_,
               is_oa = oa$is_oa %||% NA, in_doaj = oa$is_in_doaj %||% (length(dj$results) > 0),
               apc_usd = num(oa$apc_usd), doaj_has_apc = apc$has_apc %||% NA,
               doaj_price = num(top$price), doaj_currency = top$currency %||% NA_character_,
               stringsAsFactors = FALSE)
  })
  do.call(rbind, rows)
}

key_param <- function(api_key) if (!is.null(api_key) && nzchar(api_key)) paste0("&api_key=", enc(api_key)) else ""
mail_param <- function(mailto) if (!is.null(mailto) && nzchar(mailto)) paste0("&mailto=", enc(mailto)) else ""

#' APC exposure of an institution from OpenAlex
#'
#' Retrieves the articles of an institution in OpenAlex for a range of
#' years, with the list APC of their journal, the APC paid when known,
#' their open access status and whether an author from the institution
#' is a corresponding author (the usual case in which the institution
#' pays).
#'
#' @param ror The institution's ROR identifier, such as `"052gg0110"` or
#'   `"https://ror.org/052gg0110"`.
#' @param from,to First and last publication years.
#' @param type OpenAlex work types to keep. Default `"article"`.
#' @param api_key An OpenAlex API key (free, recommended); defaults to the
#'   `OPENALEX_API_KEY` environment variable.
#' @param mailto An e-mail address to identify yourself to OpenAlex.
#' @param max_works Maximum number of works to retrieve.
#' @param progress Show progress messages.
#' @return A data frame with one row per work: `openalex_id`, `doi`,
#'   `year`, `journal`, `issn_l`, `publisher`, `oa_status`, `is_oa`,
#'   `apc_list_usd`, `apc_paid_usd`, `apc_paid_eur` (when paid in euros),
#'   and `corresponding`.
#' @examples
#' \donttest{
#' x <- institution_apc("052gg0110", from = 2023, to = 2023, max_works = 200)
#' apc_summary(x, cost = "apc_list_usd", by = "oa_status")
#' }
#' @export
institution_apc <- function(ror, from, to = from, type = "article", api_key = Sys.getenv("OPENALEX_API_KEY"),
                            mailto = NULL, max_works = 10000, progress = interactive()) {
  ror <- sub("^https?://ror\\.org/", "", trimws(ror))
  if (!grepl("^0[a-z0-9]{8}$", ror)) stop("`ror` must be a ROR identifier such as '052gg0110'.", call. = FALSE)
  filter <- paste0("authorships.institutions.ror:", ror, ",publication_year:", from, "-", to,
                   if (length(type)) paste0(",type:", paste(type, collapse = "|")))
  select <- "id,doi,publication_year,apc_list,apc_paid,open_access,primary_location,authorships"
  cursor <- "*"; out <- list(); n <- 0L
  repeat {
    u <- paste0("https://api.openalex.org/works?filter=", enc(filter), "&select=", select,
                "&per_page=200&cursor=", enc(cursor), key_param(api_key), mail_param(mailto))
    j <- http_get_json(u, mailto)
    if (is.null(j)) {
      message("OpenAlex could not be reached; returning the works retrieved so far.")
      break
    }
    res <- j$results
    if (!length(res)) break
    out[[length(out) + 1L]] <- do.call(rbind, lapply(res, work_row, ror = ror))
    n <- n + length(res)
    if (progress) message(sprintf("%d of %d works", n, j$meta$count %||% n))
    cursor <- j$meta$next_cursor
    if (is.null(cursor) || n >= max_works) break
  }
  x <- if (length(out)) do.call(rbind, out) else work_row(NULL, ror)[0, ]
  x <- x[seq_len(min(nrow(x), max_works)), , drop = FALSE]
  rownames(x) <- NULL
  x
}

work_row <- function(w, ror) {
  if (is.null(w)) w <- list()
  src <- w$primary_location$source %||% list()
  corr <- FALSE
  for (a in w$authorships %||% list()) {
    if (isTRUE(a$is_corresponding)) {
  rors <- vapply(a$institutions %||% list(), function(i) sub("^https?://ror\\.org/", "", i$ror %||% ""), "")
      if (ror %in% rors) corr <- TRUE
    }
  }
  paid <- w$apc_paid %||% list()
  data.frame(openalex_id = sub("^https://openalex.org/", "", w$id %||% NA_character_),
             doi = tolower(sub("^https://doi.org/", "", w$doi %||% NA_character_)),
             year = as.integer(w$publication_year %||% NA),
             journal = src$display_name %||% NA_character_, issn_l = src$issn_l %||% NA_character_,
             publisher = src$host_organization_name %||% NA_character_,
             oa_status = w$open_access$oa_status %||% NA_character_, is_oa = w$open_access$is_oa %||% NA,
             apc_list_usd = num(w$apc_list$value_usd), apc_paid_usd = num(paid$value_usd),
             apc_paid_eur = if (identical(paid$currency, "EUR")) num(paid$value) else NA_real_,
             corresponding = corr, stringsAsFactors = FALSE)
}

#' Annual exchange rates of the European Central Bank
#'
#' @param currencies Currency codes, such as `c("USD", "GBP")`.
#' @param from,to First and last years.
#' @param timeout Seconds to wait for the request.
#' @return A data frame with `currency`, `year` and `per_eur`, the annual
#'   average of the ECB reference rate (units of the currency per euro).
#'   Euros are added with rate 1.
#' @examples
#' \donttest{
#' ecb_rates(c("USD", "GBP"), 2020, 2024)
#' }
#' @export
ecb_rates <- function(currencies = c("USD", "GBP", "CHF"), from = 2010, to = as.integer(format(Sys.Date(), "%Y")),
                      timeout = 60) {
  cur <- setdiff(toupper(currencies), "EUR")
  u <- paste0("https://data-api.ecb.europa.eu/service/data/EXR/A.", paste(cur, collapse = "+"),
              ".EUR.SP00.A?format=csvdata&startPeriod=", from, "&endPeriod=", to)
  txt <- if (length(cur)) http_get(u, timeout = timeout) else ""
  if (is.null(txt)) {
    message("The ECB data service could not be reached; only euros are returned.")
    txt <- ""; cur <- character()
  }
  r <- if (length(cur)) utils::read.csv(text = txt, stringsAsFactors = FALSE) else data.frame()
  r <- if (nrow(r)) data.frame(currency = r$CURRENCY, year = as.integer(r$TIME_PERIOD),
                               per_eur = as.numeric(r$OBS_VALUE), stringsAsFactors = FALSE) else
    data.frame(currency = character(), year = integer(), per_eur = numeric())
  rbind(r, data.frame(currency = "EUR", year = seq.int(from, to), per_eur = 1))
}

#' Convert amounts between currencies
#'
#' @param amount Numeric vector of amounts.
#' @param from Currency of each amount (recycled).
#' @param to Target currency. Default `"EUR"`.
#' @param year Year of each amount (recycled), to use that year's rate.
#' @param rates A data frame from [ecb_rates()], or with the same columns.
#' @return A numeric vector of converted amounts, `NA` when a rate is
#'   missing.
#' @examples
#' rates <- data.frame(currency = c("USD", "USD", "EUR", "EUR"), year = c(2023, 2024, 2023, 2024),
#'                     per_eur = c(1.0813, 1.0824, 1, 1))
#' convert_currency(c(3000, 2500), from = "USD", year = c(2023, 2024), rates = rates)
#' @export
convert_currency <- function(amount, from, to = "EUR", year, rates) {
  n <- length(amount)
  from <- rep_len(toupper(from), n); year <- rep_len(as.integer(year), n)
  key <- paste(rates$currency, rates$year)
  r_from <- ifelse(from == "EUR", 1, rates$per_eur[match(paste(from, year), key)])
  r_to <- if (toupper(to) == "EUR") rep(1, n) else rates$per_eur[match(paste(toupper(to), year), key)]
  amount / r_from * r_to
}
