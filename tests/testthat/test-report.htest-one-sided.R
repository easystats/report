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

test_that("descriptive alternatives identify one-sided intervals with a supplied table", {
  for (alternative in c("less", "greater", "two.sided")) {
    test <- t.test(mtcars$wt, alternative = alternative)
    table <- report_table(test)
    test$alternative <- if (alternative == "two.sided") {
      "true mean is not equal to 0"
    } else {
      paste("true mean is", alternative, "than 0")
    }

    text <- as.character(report_statistics(test, table = table))
    expected <- if (alternative == "two.sided") {
      "difference = [^,]+, 95% CI"
    } else {
      "difference = [^,]+, one-sided 95% CI"
    }
    expect_match(text, expected)
  }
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
