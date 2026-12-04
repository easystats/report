test_that("lower-tail t-tests identify one-sided confidence intervals", {
  test <- t.test(mtcars$wt ~ mtcars$am, alternative = "less", conf.level = 0.90)

  expect_match(
    as.character(report(test)),
    "one-sided 90% CI [-Inf, ",
    fixed = TRUE
  )
  expect_match(
    as.character(report_effectsize(test)),
    "one-sided 90% CI [-Inf, ",
    fixed = TRUE
  )
})

test_that("upper-tail t-tests identify one-sided confidence intervals", {
  test <- t.test(
    mtcars$wt ~ mtcars$am,
    alternative = "greater",
    conf.level = 0.90
  )

  expect_match(
    as.character(report(test)),
    "one-sided 90% CI \\[[0-9.-]+, Inf\\]"
  )
  expect_match(
    as.character(report_effectsize(test)),
    "one-sided 90% CI \\[[0-9.-]+, Inf\\]"
  )
})

test_that("two-sided t-tests retain their ordinary interval label", {
  test <- t.test(mtcars$wt ~ mtcars$am, conf.level = 0.90)

  expect_match(as.character(report(test)), "90% CI [", fixed = TRUE)
  expect_no_match(as.character(report(test)), "one-sided", fixed = TRUE)
  expect_no_match(
    as.character(report_effectsize(test)),
    "one-sided",
    fixed = TRUE
  )
})

test_that("one-sided correlations identify their confidence intervals", {
  test <- cor.test(mtcars$wt, mtcars$mpg, alternative = "less")

  expect_match(
    as.character(report(test)),
    "one-sided 95% CI [-1.00, ",
    fixed = TRUE
  )
  expect_match(
    as.character(report_effectsize(test)),
    "one-sided 95% CI [-1.00, ",
    fixed = TRUE
  )
})

test_that("one-sided Wilcoxon tests identify rank-biserial intervals", {
  test <- wilcox.test(
    mtcars$wt ~ mtcars$am,
    alternative = "less",
    exact = FALSE
  )

  expect_match(
    as.character(report(test)),
    "one-sided 95% CI [-1.00, ",
    fixed = TRUE
  )
  expect_match(
    as.character(report_effectsize(test)),
    "one-sided 95% CI [-1.00, ",
    fixed = TRUE
  )
})
