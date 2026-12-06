% Generated from the roxygen comments in R/analysis.R: edit those, not this file.
\name{agreement_coverage}
\alias{agreement_coverage}
\title{Share of publishing under transformative agreements}
\usage{
agreement_coverage(x, publishers, cost = "euro", institution = NULL)
}
\arguments{
\item{x}{A data frame of articles with \code{publisher} and a cost column.}
\item{publishers}{Character vector of publishers with an agreement, or
  the result of \code{read_openapc(dataset = "agreements")}, whose
  publishers (optionally filtered by \code{institution}) are then used.}
\item{cost}{Name of the cost column. Default \code{"euro"}.}
\item{institution}{When \code{publishers} is an OpenAPC agreements data
  frame, only the agreements of these institutions are used.}
}
\value{
A data frame with one row per group (covered or not covered by
  an agreement): \code{articles}, \code{share_articles}, \code{cost} and \code{share_cost}.
}
\description{
Measures how many of the articles in \code{x}, and how much of their cost,
were published with publishers that have a transformative agreement.
}
\examples{
x <- read_openapc(system.file("extdata", "openapc_sample.csv", package = "apctracker"))
agreement_coverage(x, publishers = c("Springer Nature", "Elsevier BV"))
}
