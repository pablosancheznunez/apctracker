% Generated from the roxygen comments in R/sources.R: edit those, not this file.
\name{institution_apc}
\alias{institution_apc}
\title{APC exposure of an institution from OpenAlex}
\usage{
institution_apc(
  ror, from, to = from, type = "article",
  api_key = Sys.getenv("OPENALEX_API_KEY"), mailto = NULL, max_works = 10000,
  progress = interactive())
}
\arguments{
\item{ror}{The institution's ROR identifier, such as \code{"052gg0110"} or
  \code{"https://ror.org/052gg0110"}.}
\item{from,to}{First and last publication years.}
\item{type}{OpenAlex work types to keep. Default \code{"article"}.}
\item{api_key}{An OpenAlex API key (free, recommended); defaults to the
  \code{OPENALEX_API_KEY} environment variable.}
\item{mailto}{An e-mail address to identify yourself to OpenAlex.}
\item{max_works}{Maximum number of works to retrieve.}
\item{progress}{Show progress messages.}
}
\value{
A data frame with one row per work: \code{openalex_id}, \code{doi},
  \code{year}, \code{journal}, \code{issn_l}, \code{publisher}, \code{oa_status}, \code{is_oa},
  \code{apc_list_usd}, \code{apc_paid_usd}, \code{apc_paid_eur} (when paid in euros),
  and \code{corresponding}.
}
\description{
Retrieves the articles of an institution in OpenAlex for a range of
years, with the list APC of their journal, the APC paid when known,
their open access status and whether an author from the institution
is a corresponding author (the usual case in which the institution
pays).
}
\examples{
\donttest{
x <- institution_apc("052gg0110", from = 2023, to = 2023, max_works = 200)
apc_summary(x, cost = "apc_list_usd", by = "oa_status")
}
}
