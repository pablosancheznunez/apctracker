#' Summarise APC spending
#'
#' @param x A data frame of articles with a cost column, such as the
#'   result of [read_openapc()] or [institution_apc()].
#' @param cost Name of the cost column. Default `"euro"` (OpenAPC).
#' @param by Optional grouping columns, such as `"period"`, `"publisher"`
#'   or `c("period", "is_hybrid")`.
#' @return A data frame with one row per group: `articles`, `with_cost`
#'   (articles with a known cost), `total`, `mean`, `median`, `min`, `max`
#'   and, when the data have an `is_hybrid` column, `share_hybrid`; sorted
#'   by decreasing total.
#' @examples
#' x <- read_openapc(system.file("extdata", "openapc_sample.csv", package = "apctracker"))
#' apc_summary(x, by = "period")
#' apc_summary(x, by = c("publisher", "is_hybrid"))
#' @export
apc_summary <- function(x, cost = "euro", by = NULL) {
  if (!is.data.frame(x) || !cost %in% names(x)) stop("`x` must have a column '", cost, "'.", call. = FALSE)
  if (!all(by %in% names(x))) stop("Unknown `by` column(s).", call. = FALSE)
  groups <- if (length(by)) split(x, x[by], drop = TRUE, sep = "\r") else list(all = x)
  rows <- lapply(groups, function(d) {
    v <- as.numeric(d[[cost]]); k <- v[!is.na(v)]
    r <- data.frame(articles = nrow(d), with_cost = length(k), total = sum(k),
                    mean = if (length(k)) mean(k) else NA_real_,
                    median = if (length(k)) stats::median(k) else NA_real_,
                    min = if (length(k)) min(k) else NA_real_, max = if (length(k)) max(k) else NA_real_)
    if ("is_hybrid" %in% names(d)) r$share_hybrid <- mean(as.logical(d$is_hybrid), na.rm = TRUE)
    if (length(by)) r <- cbind(d[1, by, drop = FALSE], r)
    r
  })
  out <- do.call(rbind, rows)
  out <- out[order(-out$total), , drop = FALSE]
  rownames(out) <- NULL
  out
}

#' Compare prices with what other institutions paid
#'
#' For each journal (by ISSN) or publisher in `x`, compares the costs in
#' `x` with the median and quartiles of the APCs that institutions
#' reported to OpenAPC.
#'
#' @param x A data frame with a cost column and the `level` column.
#' @param reference An OpenAPC data frame from [read_openapc()].
#' @param cost Name of the cost column in `x`, in euros. Default `"euro"`.
#' @param level `"issn"` (default; uses the `issn` or `issn_l` column) or
#'   `"publisher"`.
#' @param min_n Minimum number of OpenAPC payments needed for a reference.
#' @return A data frame with one row per journal or publisher: `articles`
#'   and `median` cost in `x`, the reference `ref_n`, `ref_q1`,
#'   `ref_median` and `ref_q3`, and `ratio` (median in `x` divided by the
#'   reference median).
#' @examples
#' ref <- read_openapc(system.file("extdata", "openapc_sample.csv", package = "apctracker"))
#' mine <- ref[ref$institution == "Example University A", ]
#' others <- ref[ref$institution != "Example University A", ]
#' apc_benchmark(mine, others, level = "publisher", min_n = 2)
#' @export
apc_benchmark <- function(x, reference, cost = "euro", level = c("issn", "publisher"), min_n = 5) {
  level <- match.arg(level)
  key_x <- level_key(x, level); key_r <- level_key(reference, level)
  ref <- split(as.numeric(reference$euro), key_r)
  ref <- ref[vapply(ref, function(v) sum(!is.na(v)) >= min_n, TRUE)]
  mine <- split(as.numeric(x[[cost]]), key_x)
  keys <- intersect(names(mine), names(ref))
  if (!length(keys)) return(data.frame())
  out <- do.call(rbind, lapply(keys, function(k) {
    v <- mine[[k]]; r <- ref[[k]]
    q <- stats::quantile(r, c(0.25, 0.5, 0.75), na.rm = TRUE, names = FALSE)
    data.frame(key = k, articles = length(v), median = stats::median(v, na.rm = TRUE), ref_n = sum(!is.na(r)),
               ref_q1 = q[1], ref_median = q[2], ref_q3 = q[3],
               ratio = stats::median(v, na.rm = TRUE) / q[2], stringsAsFactors = FALSE)
  }))
  names(out)[1] <- level
  out[order(-out$articles), , drop = FALSE] |> `rownames<-`(NULL)
}

level_key <- function(x, level) {
  if (level == "publisher") {
    if (!"publisher" %in% names(x)) stop("A 'publisher' column is needed.", call. = FALSE)
    return(normalise_publisher(x$publisher))
  }
  col <- intersect(c("issn_l", "issn"), names(x))[1]
  if (is.na(col)) stop("An 'issn' or 'issn_l' column is needed.", call. = FALSE)
  toupper(x[[col]])
}

normalise_publisher <- function(p) {
  p <- tolower(trimws(p))
  p <- gsub("[.,]", "", p)
  p <- gsub("\\b(?:inc|ltd|llc|gmbh|bv|sa|ag|limited|publishing|publishers|group|media)\\b", "", p, perl = TRUE)
  trimws(gsub("\\s+", " ", p))
}

#' Share of publishing under transformative agreements
#'
#' Measures how many of the articles in `x`, and how much of their cost,
#' were published with publishers that have a transformative agreement.
#'
#' @param x A data frame of articles with `publisher` and a cost column.
#' @param publishers Character vector of publishers with an agreement, or
#'   the result of `read_openapc(dataset = "agreements")`, whose
#'   publishers (optionally filtered by `institution`) are then used.
#' @param cost Name of the cost column. Default `"euro"`.
#' @param institution When `publishers` is an OpenAPC agreements data
#'   frame, only the agreements of these institutions are used.
#' @return A data frame with one row per group (covered or not covered by
#'   an agreement): `articles`, `share_articles`, `cost` and `share_cost`.
#' @examples
#' x <- read_openapc(system.file("extdata", "openapc_sample.csv", package = "apctracker"))
#' agreement_coverage(x, publishers = c("Springer Nature", "Elsevier BV"))
#' @export
agreement_coverage <- function(x, publishers, cost = "euro", institution = NULL) {
  if (is.data.frame(publishers)) {
    if (!is.null(institution)) publishers <- publishers[tolower(publishers$institution) %in% tolower(institution), ]
    publishers <- unique(publishers$publisher)
  }
  covered <- normalise_publisher(x$publisher) %in% normalise_publisher(publishers)
  v <- as.numeric(x[[cost]]); v[is.na(v)] <- 0
  out <- data.frame(agreement = c(TRUE, FALSE), articles = c(sum(covered), sum(!covered)),
                    cost = c(sum(v[covered]), sum(v[!covered])))
  out$share_articles <- out$articles / max(1, sum(out$articles))
  out$share_cost <- if (sum(out$cost) > 0) out$cost / sum(out$cost) else NA_real_
  out[c("agreement", "articles", "share_articles", "cost", "share_cost")]
}
