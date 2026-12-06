sample_apc <- function() read_openapc(system.file("extdata", "openapc_sample.csv", package = "apctracker"))

test_that("OpenAPC files are read and filtered", {
  x <- sample_apc()
  expect_equal(nrow(x), 100)
  expect_type(x$is_hybrid, "logical")
  a <- read_openapc(system.file("extdata", "openapc_sample.csv", package = "apctracker"),
                    institution = "example university a", period = 2023)
  expect_true(all(a$institution == "Example University A" & a$period == 2023))
  f <- tempfile(fileext = ".csv"); utils::write.csv(data.frame(a = 1), f, row.names = FALSE)
  expect_error(read_openapc(f), "OpenAPC format")
  expect_error(read_openapc("nope.csv"), "does not exist")
})

test_that("downloads use the OpenAPC repository", {
  local_mocked_bindings(http_get = function(u, mailto = NULL, timeout = 60, tries = 3L) {
    expect_match(u, "transformative_agreements")
    "institution,period,euro,publisher,agreement\nU1,2023,NA,Springer Nature,DEAL"
  })
  x <- read_openapc(dataset = "agreements")
  expect_equal(x$agreement, "DEAL")
})

test_that("spending summaries are grouped and sorted", {
  x <- sample_apc()
  s <- apc_summary(x, by = "period")
  expect_equal(sort(s$period), 2021:2024)
  expect_equal(sum(s$articles), 100L)
  expect_equal(sum(s$total), sum(x$euro))
  expect_true(all(diff(s$total) <= 0))
  s2 <- apc_summary(x, by = c("publisher", "is_hybrid"))
  expect_true(all(c("publisher", "is_hybrid", "share_hybrid") %in% names(s2)))
  expect_error(apc_summary(x, cost = "usd"), "column")
  expect_error(apc_summary(x, by = "nope"), "Unknown")
})

test_that("benchmarks compare with other institutions", {
  x <- sample_apc()
  mine <- x[x$institution == "Example University A", ]
  b <- apc_benchmark(mine, x[x$institution != "Example University A", ], level = "publisher", min_n = 2)
  expect_true(nrow(b) > 0)
  expect_true(all(b$ratio > 0.5 & b$ratio < 2))
  b2 <- apc_benchmark(mine, x, level = "issn", min_n = 2)
  expect_true(all(grepl("^\\d{4}-\\d{3}[0-9X]$", b2$issn)))
})

test_that("agreement coverage uses publisher names loosely", {
  x <- sample_apc()
  cov <- agreement_coverage(x, c("Springer Nature", "Elsevier B.V."))
  expect_equal(sum(cov$articles), 100L)
  expect_equal(cov$articles[cov$agreement], sum(x$publisher %in% c("Springer Nature", "Elsevier BV")))
  expect_equal(sum(cov$share_cost), 1)
  ta <- data.frame(institution = c("U1", "U2"), publisher = c("Wiley", "MDPI AG"))
  expect_equal(agreement_coverage(x, ta, institution = "U1")$articles[1], sum(x$publisher == "Wiley"))
})

test_that("currencies convert with yearly rates", {
  rates <- data.frame(currency = c("USD", "USD", "GBP", "EUR", "EUR"), year = c(2023, 2024, 2023, 2023, 2024),
                      per_eur = c(1.0813, 1.0824, 0.8698, 1, 1))
  expect_equal(convert_currency(1081.3, "USD", year = 2023, rates = rates), 1000)
  expect_equal(convert_currency(1000, "EUR", to = "GBP", year = 2023, rates = rates), 869.8)
  expect_true(is.na(convert_currency(100, "JPY", year = 2023, rates = rates)))
  local_mocked_bindings(http_get = function(u, mailto = NULL, timeout = 60, tries = 3L) {
    "KEY,CURRENCY,TIME_PERIOD,OBS_VALUE\nx,USD,2023,1.0813\nx,USD,2024,1.0824"
  })
  r <- ecb_rates("USD", 2023, 2024)
  expect_equal(nrow(r), 4)
  expect_equal(r$per_eur[r$currency == "EUR"], c(1, 1))
})

test_that("OpenAlex works and journals are parsed", {
  work <- list(id = "https://openalex.org/W1", doi = "https://doi.org/10.1/ABC", publication_year = 2024,
               apc_list = list(value = 2000, currency = "EUR", value_usd = 2160),
               apc_paid = list(value = 1900, currency = "EUR", value_usd = 2052),
               open_access = list(is_oa = TRUE, oa_status = "gold"),
               primary_location = list(source = list(display_name = "J", issn_l = "1234-5678",
                                                     host_organization_name = "P")),
               authorships = list(list(is_corresponding = TRUE,
                                       institutions = list(list(ror = "https://ror.org/052gg0110")))))
  calls <- 0
  local_mocked_bindings(http_get_json = function(u, mailto = NULL, timeout = 60) {
    calls <<- calls + 1
    if (grepl("/works", u)) {
      if (calls == 1) list(meta = list(count = 1, next_cursor = "abc"), results = list(work))
      else list(meta = list(count = 1, next_cursor = NULL), results = list())
    } else if (grepl("openalex.org/sources", u)) {
      list(display_name = "PLoS ONE", host_organization_name = "PLoS", apc_usd = 2382, is_oa = TRUE, is_in_doaj = TRUE)
    } else {
      list(results = list(list(bibjson = list(title = "PLoS ONE", apc = list(has_apc = TRUE,
        max = list(list(price = 2382, currency = "USD")))))))
    }
  })
  x <- institution_apc("https://ror.org/052gg0110", 2024, progress = FALSE)
  expect_equal(nrow(x), 1)
  expect_equal(x$doi, "10.1/abc")
  expect_true(x$corresponding)
  expect_equal(x$apc_paid_eur, 1900)
  expect_error(institution_apc("bad", 2024), "ROR")
  j <- journal_apc("1932-6203", delay = 0)
  expect_equal(j$apc_usd, 2382)
  expect_equal(j$doaj_currency, "USD")
})

test_that("unreachable services return empty results with a message, not errors", {
  local_mocked_bindings(http_get = function(u, mailto = NULL, timeout = 60, tries = 3L) NULL,
                        http_get_json = function(u, mailto = NULL, timeout = 60) NULL)
  expect_message(x <- read_openapc(), "could not be reached")
  expect_equal(nrow(x), 0)
  expect_message(w <- institution_apc("052gg0110", 2024, progress = FALSE), "could not be reached")
  expect_equal(nrow(w), 0)
  expect_message(r <- ecb_rates("USD", 2023, 2024), "could not be reached")
  expect_equal(unique(r$currency), "EUR")
})
