test_that("oneway.test() reports F with both degrees of freedom", {
  x <- oneway.test(mpg ~ cyl, data = mtcars)
  table <- report_table(x)
  expect_identical(table$Statistic, unname(x$statistic))
  expect_identical(table$df, unname(x$parameter[["num df"]]))
  expect_identical(table$df_error, unname(x$parameter[["denom df"]]))
  expect_match(as.character(report(x)), "F(2, 18.03) = 31.62, p < .001", fixed = TRUE)
  expect_identical(as.character(report_effectsize(x)), "")
})

test_that("mantelhaen.test() reports the common odds ratio", {
  x <- mantelhaen.test(UCBAdmissions)
  txt <- as.character(report(x))
  expect_match(txt, "chi2(1) = 1.43", fixed = TRUE)
  expect_match(txt, "common odds ratio = 0.90, 95% CI [0.77, 1.06]", fixed = TRUE)
  expect_match(txt, "p = 0.232", fixed = TRUE)
})

test_that("binom.test() reports successes, trials and the proportion", {
  x <- binom.test(682, 925, p = 0.75)
  txt <- as.character(report(x))
  expect_match(txt, "number of successes = 682", fixed = TRUE)
  expect_match(txt, "number of trials = 925", fixed = TRUE)
  expect_match(txt, "probability of success = 0.74, 95% CI [0.71, 0.77]", fixed = TRUE)
  table <- report_table(x)
  expect_identical(table$Estimate, unname(x$estimate))
  expect_identical(attr(table, "ci"), 0.95)
})

test_that("poisson.test() is not reported as a t-test-like effect size", {
  one <- as.character(report(poisson.test(137, 24.19893)))
  expect_match(one, "event rate = 5.66, 95% CI [4.75, 6.69]", fixed = TRUE)
  expect_no_match(one, "very large", fixed = TRUE)
  two <- as.character(report(poisson.test(c(11, 21), c(800, 3011))))
  expect_match(two, "rate ratio = 1.97", fixed = TRUE)
})

test_that("scale and dispersion tests report statistic and p-value", {
  g1 <- mtcars$mpg[mtcars$am == 0]
  g2 <- mtcars$mpg[mtcars$am == 1]
  expect_match(
    as.character(report(ansari.test(g1, g2, exact = FALSE))),
    "AB = 174, p = 0.365",
    fixed = TRUE
  )
  expect_match(
    as.character(report(mood.test(g1, g2))),
    "Z = -0.87, p = 0.385",
    fixed = TRUE
  )
  expect_match(
    as.character(report(fligner.test(mpg ~ cyl, data = mtcars))),
    "chi2(2) = 6.81, p = 0.033",
    fixed = TRUE
  )
})

test_that("time series tests report their parameters", {
  expect_match(
    as.character(report(Box.test(lh, lag = 5, type = "Ljung"))),
    "chi2(5) = 22.67, p < .001",
    fixed = TRUE
  )
  expect_match(
    as.character(report(PP.test(cumsum(lh)))),
    "Truncation lag parameter = 3",
    fixed = TRUE
  )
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
  expect_match(as.character(report(x)), "W = 8.22e-04, p < .001", fixed = TRUE)
})
