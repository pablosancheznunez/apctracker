% Generated from the roxygen comments in R/apctracker-package.R: edit those, not this file.
\docType{package}
\name{apctracker-package}
\alias{apctracker}
\alias{apctracker-package}
\title{apctracker: article processing charges and open access publishing costs}
\description{
\itemize{
\item \code{\link[=read_openapc]{read_openapc()}}: APCs paid by institutions, and articles published under transformative agreements, from OpenAPC;
\item \code{\link[=journal_apc]{journal_apc()}}: list prices of journals in OpenAlex and DOAJ;
\item \code{\link[=institution_apc]{institution_apc()}}: the articles of an institution in OpenAlex with their list and paid APCs;
\item \code{\link[=ecb_rates]{ecb_rates()}} and \code{\link[=convert_currency]{convert_currency()}}: annual reference exchange rates of the European Central Bank;
\item \code{\link[=apc_summary]{apc_summary()}}, \code{\link[=apc_benchmark]{apc_benchmark()}} and \code{\link[=agreement_coverage]{agreement_coverage()}}: spending summaries, price comparisons and the share of spending under transformative agreements.
}
}
\section{Paid, list and estimated costs}{
OpenAPC records what institutions report having \emph{paid}, in euros
including VAT. OpenAlex holds journals' \emph{list} prices (\code{apc_list}) and,
for some articles, the amount \emph{paid} (\code{apc_paid}), mostly from OpenAPC.
Estimates built on list prices are an upper bound of exposure: they
ignore waivers, discounts, agreements and costs paid by co-authors'
institutions. Report which kind of figure you use.
}
\references{
Jahn, N. and Tullney, M. (2016). A study of institutional spending on
open access publication fees in Germany. \emph{PeerJ}, 4, e2323.
\doi{10.7717/peerj.2323}
}
\keyword{internal}
