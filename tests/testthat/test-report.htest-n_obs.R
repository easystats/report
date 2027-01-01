test_that("report_table.htest adds n_Obs where degrees of freedom determine it", {
  n_obs <- function(test) suppressWarnings(report_table(test))$n_Obs
  x <- mtcars$mpg
  y <- mtcars$qsec
  x[1] <- NA
  y[2] <- NA

  expect_identical(n_obs(t.test(x, mu = 20)), 31)
  expect_identical(n_obs(t.test(x, y, paired = TRUE)), 30)
  expect_identical(n_obs(t.test(x, y, var.equal = TRUE)), 62)
  expect_identical(n_obs(cor.test(x, y)), 30)
})

test_that("report_table.htest uses the test result for a formula subset", {
  welch <- t.test(mpg ~ am, data = mtcars, subset = mpg > 17)
  pooled <- t.test(mpg ~ am, data = mtcars, subset = mpg > 17, var.equal = TRUE)
  subset_size <- as.numeric(sum(mtcars$mpg > 17))

  expect_null(report_table(welch, data = mtcars)$n_Obs)
  out <- report_table(pooled, data = mtcars)
  expect_identical(out$n_Obs, subset_size)
  expect_identical(summary(out)$n_Obs, subset_size)
})

test_that("report_table.htest preserves the counts recorded by chi-squared tests", {
  tab <- table(mtcars$am, mtcars$cyl)
  independence <- suppressWarnings(chisq.test(tab))
  goodness_of_fit <- chisq.test(table(mtcars$cyl))

  for (test in list(independence, goodness_of_fit)) {
    out <- suppressWarnings(report_table(test))
    expect_identical(out$n_Obs, 32)
    expect_identical(attr(out, "observed"), test$observed)
    expect_identical(attr(out, "expected"), test$expected)
    expect_false(any(c("observed", "expected") %in% names(out)))
  }
})

test_that("report_table.htest omits counts that the test result cannot supply", {
  fisher <- fisher.test(table(mtcars$am, mtcars$cyl))
  out <- suppressWarnings(report_table(fisher))
  expect_null(out$n_Obs)
  expect_null(attr(out, "observed"))
  expect_null(attr(out, "expected"))

  rank_test <- wilcox.test(mtcars$mpg, mu = 20, exact = FALSE)
  expect_null(suppressWarnings(report_table(rank_test))$n_Obs)
  rank_correlation <- cor.test(mtcars$mpg, mtcars$wt, method = "spearman", exact = FALSE)
  expect_null(suppressWarnings(report_table(rank_correlation))$n_Obs)
})
