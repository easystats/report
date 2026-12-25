test_that("report_ttest_summary() for Welch tests", {
  x <- t.test(mpg ~ am, data = mtcars)
  out <- report_ttest_summary(x, data = mtcars)
  expect_s3_class(out, "report_ttest_summary")
  expect_identical(out$Group, c("0", "1", "combined", "diff"))
  expect_identical(out$Obs, c(19L, 13L, 32L, NA))
  expect_equal(out$Mean[1:2], unname(x$estimate), tolerance = 1e-8)
  expect_equal(out$Mean[3], mean(mtcars$mpg), tolerance = 1e-8)
  expect_equal(out$Mean[4], unname(diff(rev(x$estimate))), tolerance = 1e-8)
  expect_equal(out$SD[1], sd(mtcars$mpg[mtcars$am == 0]), tolerance = 1e-8)
  expect_equal(c(out$CI_low[4], out$CI_high[4]), as.vector(x$conf.int), tolerance = 1e-8)
  expect_equal(attr(out, "p")[["two_sided"]], x$p.value, tolerance = 1e-8)
  expect_equal(attr(out, "statistic"), unname(x$statistic), tolerance = 1e-8)
})

test_that("report_ttest_summary() prints the Stata-style layout", {
  x <- t.test(mpg ~ am, data = mtcars)
  out <- capture.output(print(report_ttest_summary(x, data = mtcars)))
  expect_identical(out[1], "Welch Two Sample t-test")
  expect_match(out[3], "^Group +\\| Obs +\\| +Mean +\\| Std. Err.")
  expect_true(any(startsWith(out, "combined")))
  expect_true(any(startsWith(out, "diff = mean(0) - mean(1)")))
  expect_true(any(startsWith(out, "Ho: diff = 0")))
  expect_true(any(startsWith(out, "Ha: lower")))
})

test_that("report_ttest_summary() retrieves data from the test object", {
  x <- t.test(mtcars$mpg ~ mtcars$am, var.equal = TRUE)
  out <- report_ttest_summary(x)
  expect_equal(out$SE[4], unname(x$stderr), tolerance = 1e-8)
  expect_equal(attr(out, "df"), unname(x$parameter), tolerance = 1e-8)
  expect_error(
    report_ttest_summary(t.test(mpg ~ am, data = mtcars)),
    "data"
  )
})

test_that("report_ttest_summary() for one-sample and paired tests", {
  x <- t.test(mtcars$mpg, mu = 20)
  out <- report_ttest_summary(x)
  expect_identical(nrow(out), 1L)
  expect_equal(c(out$CI_low, out$CI_high), as.vector(x$conf.int), tolerance = 1e-8)
  expect_equal(attr(out, "p")[["two_sided"]], x$p.value, tolerance = 1e-8)

  x <- t.test(sleep$extra[1:10], sleep$extra[11:20], paired = TRUE)
  out <- report_ttest_summary(x)
  expect_identical(out$Group[3], "diff")
  expect_equal(out$Mean[3], mean(sleep$extra[1:10] - sleep$extra[11:20]), tolerance = 1e-8)
  expect_equal(c(out$CI_low[3], out$CI_high[3]), as.vector(x$conf.int), tolerance = 1e-8)
  expect_equal(attr(out, "p")[["two_sided"]], x$p.value, tolerance = 1e-8)
})

test_that("report_ttest_summary() rejects other tests", {
  expect_error(report_ttest_summary(chisq.test(table(mtcars$am, mtcars$vs))), "t.test")
})

test_that("report_ttest_summary() handles transformed formula terms", {
  x <- t.test(log(mpg) ~ am, data = mtcars)
  out <- report_ttest_summary(x, data = mtcars)
  expect_equal(out$Mean[1], mean(log(mtcars$mpg[mtcars$am == 0])), tolerance = 1e-8)
  expect_equal(attr(out, "p")[["two_sided"]], x$p.value, tolerance = 1e-8)
})

test_that("report_ttest_summary() uses two-sided CIs for one-sided tests", {
  x <- t.test(mpg ~ am, data = mtcars, alternative = "less")
  out <- report_ttest_summary(x, data = mtcars)
  two <- t.test(mpg ~ am, data = mtcars)
  expect_equal(c(out$CI_low[4], out$CI_high[4]), as.vector(two$conf.int), tolerance = 1e-8)
  expect_equal(attr(out, "p")[["lower"]], x$p.value, tolerance = 1e-8)
  expect_equal(attr(out, "p")[["two_sided"]], two$p.value, tolerance = 1e-8)
})
