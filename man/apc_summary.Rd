% Generated from the roxygen comments in R/analysis.R: edit those, not this file.
\name{apc_summary}
\alias{apc_summary}
\title{Summarise APC spending}
\usage{
apc_summary(x, cost = "euro", by = NULL)
}
\arguments{
\item{x}{A data frame of articles with a cost column, such as the
  result of \code{\link[=read_openapc]{read_openapc()}} or \code{\link[=institution_apc]{institution_apc()}}.}
\item{cost}{Name of the cost column. Default \code{"euro"} (OpenAPC).}
\item{by}{Optional grouping columns, such as \code{"period"}, \code{"publisher"}
  or \code{c("period", "is_hybrid")}.}
}
\value{
A data frame with one row per group: \code{articles}, \code{with_cost}
  (articles with a known cost), \code{total}, \code{mean}, \code{median}, \code{min}, \code{max}
  and, when the data have an \code{is_hybrid} column, \code{share_hybrid}; sorted
  by decreasing total.
}
\description{
Summarise APC spending
}
\examples{
x <- read_openapc(system.file("extdata", "openapc_sample.csv", package = "apctracker"))
apc_summary(x, by = "period")
apc_summary(x, by = c("publisher", "is_hybrid"))
}
