test_that("report.htest-chi2 report", {
  m <- as.table(rbind(c(762, 327, 468), c(484, 239, 477)))
  dimnames(m) <- list(
    gender = c("F", "M"),
    party = c("Democrat", "Independent", "Republican")
  )
  x <- chisq.test(m)

  expect_snapshot(
    variant = "windows",
    report(x)
  )

  # Rules
  expect_snapshot(
    variant = "windows",
    report(x, rules = "funder2019")
  )

  expect_snapshot(
    variant = "windows",
    report(x, rules = "gignac2016")
  )

  expect_snapshot(
    variant = "windows",
    report(x, rules = "cohen1988")
  )

  expect_snapshot(
    variant = "windows",
    report(x, rules = "evans1996")
  )

  expect_snapshot(
    variant = "windows",
    report(x, rules = "lovakov2021")
  )

  # Types
  expect_snapshot(
    variant = "windows",
    report(x, type = "cramers_v")
  )

  expect_snapshot(
    variant = "windows",
    report(x, type = "pearsons_c")
  )

  expect_snapshot(
    variant = "windows",
    report(x, type = "tschuprows_t", adjust = FALSE)
  )

  expect_snapshot(
    variant = "windows",
    report(x, type = "tschuprows_t")
  )

  expect_snapshot(
    variant = "windows",
    report(x, type = "cohens_w")
  )

  # Change dataset for "Error: Phi is not appropriate for non-2x2 tables."
  dat <- structure(
    c(71, 50, 30, 100),
    dim = c(2L, 2L),
    dimnames = list(
      Diagnosis = c("Sick", "Recovered"),
      Group = c("Treatment", "Control")
    ),
    class = "table"
  )
  x <- chisq.test(dat)

  expect_snapshot(
    variant = "windows",
    report(x, type = "phi")
  )

  expect_snapshot(
    variant = "windows",
    report(x, type = "cohens_h", rules = "sawilowsky2009")
  )

  expect_snapshot(
    variant = "windows",
    report(x, type = "riskratio")
  ) # riskratio has no interpretation in effectsize
  # Watch carefully in case effectsize adds support

  # Mattan example comparison
  x <- suppressWarnings(chisq.test(mtcars$cyl, mtcars$am))

  expect_snapshot(
    variant = "windows",
    report(x)
  )
})

test_that("report.htest-chi2 for given probabilities", {
  # Mattan example comparison
  x <- suppressWarnings(chisq.test(table(mtcars$cyl), p = c(0.1, 0.3, 0.6)))

  expect_snapshot(
    variant = "windows",
    report(x)
  )
})

test_that("report.htest chi2 - tables and vectors without names", {
  model_text <- function(x) as.character(report_model(x))

  x <- suppressWarnings(chisq.test(table(mtcars$am, mtcars$cyl)))
  expect_identical(
    model_text(x),
    paste(
      "Pearson's Chi-squared test of independence in",
      "table(mtcars$am, mtcars$cyl)"
    )
  )

  # one dimension without a name
  x <- suppressWarnings(chisq.test(table(am = mtcars$am, mtcars$cyl)))
  expect_match(
    model_text(x),
    "independence in table(am = mtcars$am, mtcars$cyl)",
    fixed = TRUE
  )

  # the data name of a long call is deparsed into several strings
  x <- suppressWarnings(chisq.test(
    matrix(c(12, 5, 7, 9), 2, dimnames = list(c("a", "b"), c("c", "d")))
  ))
  expect_length(model_text(x), 1L)

  # goodness of fit for a vector without names
  x <- chisq.test(c(10, 20, 30), p = c(0.2, 0.3, 0.5))
  expect_match(
    model_text(x),
    "to a distribution of [n=12, n=18, n=30]",
    fixed = TRUE
  )

  # partially named vectors keep the existing names
  x <- chisq.test(c(a = 10, 20, c = 30), p = c(0.2, 0.3, 0.5))
  expect_match(
    model_text(x),
    "to a distribution of [a: n=12, n=18, c: n=30]",
    fixed = TRUE
  )

  # simulated p-values add a line break to the method
  set.seed(1)
  x <- chisq.test(
    table(am = mtcars$am, cyl = mtcars$cyl),
    simulate.p.value = TRUE,
    B = 100
  )
  expect_match(
    model_text(x),
    "simulated p-value (based on 100 replicates) of independence between am",
    fixed = TRUE
  )
})


test_that("report.htest - unsupported tests raise an informative error", {
  tests <- list(
    oneway.test(count ~ spray, data = InsectSprays),
    prop.trend.test(c(83, 90, 129, 70), c(86, 93, 136, 82)),
    fligner.test(count ~ spray, data = InsectSprays),
    mantelhaen.test(UCBAdmissions)
  )
  for (x in tests) {
    err <- tryCatch(suppressMessages(report(x)), error = conditionMessage)
    expect_match(
      gsub("[[:space:]]+", " ", err),
      paste0("The test `", x$method, "` is not yet supported"),
      fixed = TRUE
    )
  }
})
