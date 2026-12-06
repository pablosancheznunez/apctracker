% Generated from the roxygen comments in R/sources.R: edit those, not this file.
\name{journal_apc}
\alias{journal_apc}
\title{Journal APC list prices}
\usage{
journal_apc(
  issn, api_key = Sys.getenv("OPENALEX_API_KEY"), mailto = NULL, delay = 0.1)
}
\arguments{
\item{issn}{Character vector of ISSNs.}
\item{api_key}{An OpenAlex API key (free, recommended); defaults to the
  \code{OPENALEX_API_KEY} environment variable.}
\item{mailto}{An e-mail address to identify yourself to the services.}
\item{delay}{Seconds to wait between journals.}
}
\value{
A data frame with one row per ISSN: \code{issn}, \code{journal},
  \code{publisher}, \code{is_oa}, \code{in_doaj}, \code{apc_usd} (OpenAlex, in US dollars),
  \code{doaj_has_apc}, \code{doaj_price} and \code{doaj_currency} (the highest price
  listed in DOAJ, in its currency).
}
\description{
Looks up each journal by ISSN in OpenAlex and in DOAJ and returns its
listed article processing charge.
}
\examples{
\donttest{
journal_apc(c("1932-6203", "2050-084X"))
}
}
