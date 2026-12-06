% Generated from the roxygen comments in R/analysis.R: edit those, not this file.
\name{apc_benchmark}
\alias{apc_benchmark}
\title{Compare prices with what other institutions paid}
\usage{
apc_benchmark(
  x, reference, cost = "euro", level = c("issn", "publisher"), min_n = 5)
}
\arguments{
\item{x}{A data frame with a cost column and the \code{level} column.}
\item{reference}{An OpenAPC data frame from \code{\link[=read_openapc]{read_openapc()}}.}
\item{cost}{Name of the cost column in \code{x}, in euros. Default \code{"euro"}.}
\item{level}{\code{"issn"} (default; uses the \code{issn} or \code{issn_l} column) or
  \code{"publisher"}.}
\item{min_n}{Minimum number of OpenAPC payments needed for a reference.}
}
\value{
A data frame with one row per journal or publisher: \code{articles}
  and \code{median} cost in \code{x}, the reference \code{ref_n}, \code{ref_q1},
  \code{ref_median} and \code{ref_q3}, and \code{ratio} (median in \code{x} divided by the
  reference median).
}
\description{
For each journal (by ISSN) or publisher in \code{x}, compares the costs in
\code{x} with the median and quartiles of the APCs that institutions
reported to OpenAPC.
}
\examples{
ref <- read_openapc(system.file("extdata", "openapc_sample.csv", package = "apctracker"))
mine <- ref[ref$institution == "Example University A", ]
others <- ref[ref$institution != "Example University A", ]
apc_benchmark(mine, others, level = "publisher", min_n = 2)
}
