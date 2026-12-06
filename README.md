# apctracker

Article processing charges and open access publishing costs.

`apctracker` brings together the open sources on what it costs to publish
open access: APCs actually paid by institutions (OpenAPC), articles under
transformative agreements (OpenAPC), journal list prices (OpenAlex, DOAJ)
and an institution's own output (OpenAlex), with euro conversion at ECB
reference rates. It is meant for libraries, research offices and
researchers who study or negotiate open access costs.

## Installation

```r
# install.packages("remotes")
remotes::install_github("pablosancheznunez/apctracker")
```

## Use

```r
library(apctracker)

# What institutions paid (OpenAPC), and transformative agreements
apc <- read_openapc(period = 2020:2024)
ta  <- read_openapc(dataset = "agreements")
apc_summary(apc, by = c("period", "is_hybrid"))

# List prices of journals
journal_apc(c("1932-6203", "2050-084X"))

# An institution's APC exposure (list prices, upper bound)
Sys.setenv(OPENALEX_API_KEY = "...")       # free key, recommended
x <- institution_apc("052gg0110", from = 2022, to = 2024)
apc_summary(x[x$corresponding, ], cost = "apc_list_usd", by = "year")

# Euros at ECB annual rates
rates <- ecb_rates("USD", 2022, 2024)
x$apc_list_eur <- convert_currency(x$apc_list_usd, "USD", year = x$year, rates = rates)

# Compare with what others paid, and coverage by agreements
apc_benchmark(x, apc, cost = "apc_list_eur", level = "publisher")
agreement_coverage(x, ta, cost = "apc_list_eur", institution = "Your University")
```

## Paid, list and estimated costs

OpenAPC records amounts *paid* (euros, VAT included). OpenAlex holds
journals' *list* prices and, for some articles, the amount paid. Estimates
from list prices are an upper bound: they ignore waivers, discounts,
agreements and fees paid by co-authors' institutions. Restricting to
articles with a corresponding author from the institution
(`corresponding`) gives a closer estimate of what the institution itself
pays.

The sample file `openapc_sample.csv` is invented, for the examples only.
