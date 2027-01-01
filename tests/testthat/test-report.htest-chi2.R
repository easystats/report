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

test_that("report_effectsize() labels the effect sizes for contingency tables", {
  m <- as.table(rbind(c(762, 327), c(484, 239)))
  labels <- c(
    cramers_v = "Cramer's v",
    tschuprows_t = "Tschuprow's t",
    pearsons_c = "Pearson's c",
    cohens_w = "Cohen's w",
    cohens_h = "Cohen's h",
    oddsratio = "Odds ratio",
    riskratio = "Risk ratio"
  )
  for (type in names(labels)) {
    out <- as.character(report_effectsize(chisq.test(m), type = type))
    expect_match(out, paste0("[(](Adjusted )?", labels[[type]], " = [0-9.]+, 95% CI"))
  }
})
