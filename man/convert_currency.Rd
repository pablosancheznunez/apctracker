% Generated from the roxygen comments in R/sources.R: edit those, not this file.
\name{convert_currency}
\alias{convert_currency}
\title{Convert amounts between currencies}
\usage{
convert_currency(amount, from, to = "EUR", year, rates)
}
\arguments{
\item{amount}{Numeric vector of amounts.}
\item{from}{Currency of each amount (recycled).}
\item{to}{Target currency. Default \code{"EUR"}.}
\item{year}{Year of each amount (recycled), to use that year's rate.}
\item{rates}{A data frame from \code{\link[=ecb_rates]{ecb_rates()}}, or with the same columns.}
}
\value{
A numeric vector of converted amounts, \code{NA} when a rate is
  missing.
}
\description{
Convert amounts between currencies
}
\examples{
rates <- data.frame(currency = c("USD", "USD", "EUR", "EUR"), year = c(2023, 2024, 2023, 2024),
                    per_eur = c(1.0813, 1.0824, 1, 1))
convert_currency(c(3000, 2500), from = "USD", year = c(2023, 2024), rates = rates)
}
