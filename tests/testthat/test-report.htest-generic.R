test_that("oneway.test() reports F with both degrees of freedom", {
  x <- oneway.test(mpg ~ cyl, data = mtcars)
  table <- report_table(x)
  expect_identical(table$Statistic, unname(x$statistic))
  expect_identical(table$df, unname(x$parameter[["num df"]]))
  expect_identical(table$df_error, unname(x$parameter[["denom df"]]))
  expect_match(
    as.character(report(x)),
    "F\\(2, 18[.]\\d+\\) = 31[.]\\d+, p < 0?[.]001"
  )
  expect_identical(as.character(report_effectsize(x)), "")
})

test_that("mantelhaen.test() reports the common odds ratio", {
  x <- mantelhaen.test(UCBAdmissions)
  txt <- as.character(report(x))
  expect_match(txt, "chi2\\(1\\) = \\d+[.]\\d+")
  expect_match(txt, "common odds ratio = 0?[.]?\\d+[.]?\\d*, 95% CI \\[")
  expect_match(txt, "p = 0?[.]\\d+")
  table <- report_table(x)
  expect_equal(table$Estimate, unname(x$estimate))
  expect_equal(table$CI_low, x$conf.int[[1]])
  expect_equal(table$CI_high, x$conf.int[[2]])
  expect_equal(table$p, x$p.value)
})

test_that("binom.test() reports successes, trials and the proportion", {
  x <- binom.test(682, 925, p = 0.75)
  txt <- as.character(report(x))
  expect_match(txt, "number of successes = 682", fixed = TRUE)
  expect_match(txt, "number of trials = 925", fixed = TRUE)
  expect_match(txt, "probability of success = 0?[.]\\d+, 95% CI \\[")
  table <- report_table(x)
  expect_identical(table$Estimate, unname(x$estimate))
  expect_identical(attr(table, "ci"), 0.95)
})

test_that("poisson.test() is not reported as a t-test-like effect size", {
  one <- as.character(report(poisson.test(137, 24.19893)))
  expect_match(one, "event rate = \\d+[.]\\d+, 95% CI \\[")
  expect_no_match(one, "very large", fixed = TRUE)
  two <- as.character(report(poisson.test(c(11, 21), c(800, 3011))))
  expect_match(two, "rate ratio = \\d+[.]\\d+")
})

test_that("scale and dispersion tests report statistic and p-value", {
  g1 <- mtcars$mpg[mtcars$am == 0]
  g2 <- mtcars$mpg[mtcars$am == 1]
  x <- ansari.test(g1, g2, exact = FALSE)
  expect_match(
    as.character(report(x)),
    "AB = \\d+, p = 0?[.]\\d+"
  )
  expect_equal(report_table(x)$p, x$p.value)
  x <- mood.test(g1, g2)
  expect_match(
    as.character(report(x)),
    "Z = -?\\d+[.]\\d+, p = 0?[.]\\d+"
  )
  expect_equal(report_table(x)$Statistic, unname(x$statistic))
  x <- fligner.test(mpg ~ cyl, data = mtcars)
  expect_match(
    as.character(report(x)),
    "chi2\\(2\\) = \\d+[.]\\d+, p = 0?[.]\\d+"
  )
  expect_equal(report_table(x)$df, unname(x$parameter))
})

test_that("time series tests report their parameters", {
  x <- Box.test(lh, lag = 5, type = "Ljung")
  expect_match(
    as.character(report(x)),
    "chi2\\(5\\) = \\d+[.]\\d+, p < 0?[.]001"
  )
  expect_equal(report_table(x)$Statistic, unname(x$statistic))
  expect_match(
    as.character(report(PP.test(cumsum(lh)))),
    "Truncation lag parameter = 3",
    fixed = TRUE
  )
})

test_that("ks.test() reports D and the p-value without effect size", {
  x <- ks.test(
    c(1.1, 2.3, 3.7, 4.2, 5.9, 6.4),
    c(2.2, 3.1, 4.8, 5.5, 7.3, 8.9, 9.4)
  )
  table <- report_table(x)
  expect_equal(table$Statistic, unname(x$statistic))
  expect_equal(table$p, x$p.value)
  expect_match(as.character(report(x)), "D = \\d+[.]\\d+, p = 0?[.]\\d+")
  expect_identical(as.character(report_effectsize(x)), "")
})

test_that("quade.test() reports F with both degrees of freedom", {
  m <- matrix(
    c(5, 4, 7, 10, 12, 1, 3, 1, 0, 2, 16, 12, 22, 22, 35, 5, 4, 3, 5, 4,
      10, 9, 7, 13, 10, 6, 7, 6, 4, 4),
    nrow = 10,
    byrow = TRUE
  )
  x <- quade.test(m)
  table <- report_table(x)
  expect_equal(table$Statistic, unname(x$statistic))
  expect_equal(table$df, unname(x$parameter[["num df"]]))
  expect_equal(table$df_error, unname(x$parameter[["denom df"]]))
  expect_equal(table$p, x$p.value)
  expect_match(as.character(report(x)), "F\\(2, 18\\) = \\d+[.]\\d+, p = ")
  expect_identical(as.character(report_effectsize(x)), "")
})

test_that("unnamed parameters get generated names", {
  x <- structure(
    list(
      statistic = c(X = 3.2),
      parameter = c(5, 6),
      p.value = 0.04,
      method = "Fligner-Killeen test of homogeneity of variances",
      data.name = "x"
    ),
    class = "htest"
  )
  table <- report_table(x)
  expect_true(all(nzchar(names(table))))
  expect_true(all(c("parameter_1", "parameter_2") %in% names(table)))
  txt <- as.character(report(x))
  expect_match(txt, "parameter_1 = 5", fixed = TRUE)
  expect_match(txt, "parameter_2 = 6", fixed = TRUE)
})

test_that("generic htest reports have all report components", {
  x <- oneway.test(len ~ supp, data = ToothGrowth)
  r <- report(x)
  expect_s3_class(r, "report")
  expect_s3_class(as.data.frame(r), "report_table")
  expect_s3_class(report_parameters(x), "report_parameters")
  expect_s3_class(report_model(x), "report_model")
})

test_that("mauchly.test() reports W", {
  x <- mauchly.test(lm(cbind(mpg, disp, hp) ~ 1, data = mtcars))
  expect_match(as.character(report(x)), "W = [0-9.e-]+, p < 0?[.]001")
  expect_equal(report_table(x)$Statistic, unname(x$statistic))
})
