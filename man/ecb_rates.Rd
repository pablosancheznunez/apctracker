% Generated from the roxygen comments in R/sources.R: edit those, not this file.
\name{ecb_rates}
\alias{ecb_rates}
\title{Annual exchange rates of the European Central Bank}
\usage{
ecb_rates(
  currencies = c("USD", "GBP", "CHF"), from = 2010,
  to = as.integer(format(Sys.Date(), "\%Y")), timeout = 60)
}
\arguments{
\item{currencies}{Currency codes, such as \code{c("USD", "GBP")}.}
\item{from,to}{First and last years.}
\item{timeout}{Seconds to wait for the request.}
}
\value{
A data frame with \code{currency}, \code{year} and \code{per_eur}, the annual
  average of the ECB reference rate (units of the currency per euro).
  Euros are added with rate 1.
}
\description{
Annual exchange rates of the European Central Bank
}
\examples{
\donttest{
ecb_rates(c("USD", "GBP"), 2020, 2024)
}
}
