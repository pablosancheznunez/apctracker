% Generated from the roxygen comments in R/sources.R: edit those, not this file.
\name{read_openapc}
\alias{read_openapc}
\title{Read OpenAPC data}
\usage{
read_openapc(
  file = NULL, dataset = c("apc", "agreements"), institution = NULL,
  period = NULL, timeout = 300)
}
\arguments{
\item{file}{A local CSV file in OpenAPC format. When \code{NULL} (default)
  the current file is downloaded, which takes some seconds: save it
  with [utils::write.csv()] if you use it often.}
\item{dataset}{\code{"apc"} for APC payments, \code{"agreements"} for
  transformative agreements. Ignored when \code{file} is given.}
\item{institution}{Optional institution names to keep (as written in
  OpenAPC; matched ignoring case).}
\item{period}{Optional years to keep.}
\item{timeout}{Seconds to wait for the download.}
}
\value{
A data frame with the OpenAPC columns, among them
  \code{institution}, \code{period}, \code{euro}, \code{doi}, \code{is_hybrid}, \code{publisher},
  \code{journal_full_title} and \code{issn}; agreements also have \code{agreement}.
}
\description{
Reads the OpenAPC data set of article processing charges paid by
institutions, or its data set of articles published under
transformative agreements, from the OpenAPC repository or from a local
copy, and optionally keeps some institutions or years.
}
\examples{
x <- read_openapc(system.file("extdata", "openapc_sample.csv", package = "apctracker"))
head(x[, c("institution", "period", "euro", "publisher")])
\donttest{
all <- read_openapc(period = 2023)
}
}
