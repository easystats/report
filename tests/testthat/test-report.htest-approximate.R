test_that("approximate t-test effect sizes are labelled", {
  fit_in_function <- function(data) t.test(mpg ~ am, data = data)
  x <- fit_in_function(mtcars)

  result <- suppressWarnings(report(x))
  expect_match(as.character(result), "Cohen's d \\(approximate\\) = -?[0-9]+\\.[0-9]+")
  effsize <- suppressWarnings(report_effectsize(x))
  expect_true(attr(effsize, "approximate"))
  expect_match(attr(effsize, "main"), "Cohen's d (approximate)", fixed = TRUE)
})

test_that("exact t-test effect sizes are not labelled as approximate", {
  x <- t.test(mtcars$mpg[mtcars$am == 0], mtcars$mpg[mtcars$am == 1])
  expect_no_match(as.character(report(x)), "approximate", fixed = TRUE)
  expect_false(attr(report_effectsize(x), "approximate"))
})

test_that("the data argument gives the exact effect size", {
  fit_in_function <- function(data) t.test(mpg ~ am, data = data)
  x <- fit_in_function(mtcars)
  expect_no_match(
    as.character(report(x, data = mtcars)),
    "approximate",
    fixed = TRUE
  )
})
