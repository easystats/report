test_that("report() of lm does not interpret the magnitude of standardized betas (#97, #204)", {
  r <- as.character(report(lm(mpg ~ wt + hp, data = mtcars)))
  expect_no_match(r, "\\b(very small|small|medium|large|very large)\\b")
  expect_match(r, "Std. beta = -0.63", fixed = TRUE)
})

test_that("report() of lm names factor terms created in the formula in interactions (#166)", {
  skip_if_not_installed("parameters", minimum_version = "0.31.0.7")
  r <- as.character(report(lm(wt ~ as.factor(am) * as.factor(cyl), data = mtcars)))
  expect_match(r, "am [1] \u00d7 cyl [6]", fixed = TRUE)
})

test_that("display() works for report_table objects (#289)", {
  out <- display(report_table(lm(mpg ~ wt, data = mtcars)), format = "markdown")
  expect_s3_class(out, "knitr_kable")
  expect_true(any(grepl("wt", out, fixed = TRUE)))
})

# easystats/report#379: the `data` argument that the `$` warning recommends --

test_that("report() works with the data argument instead of `$`, #379", {
  skip_if_not_installed("performance")
  d_wide <- data.frame(
    group0 = sleep$extra[sleep$group == 1],
    group1 = sleep$extra[sleep$group == 2]
  )
  # `$` in the formula gives a warning that recommends the `data` argument
  expect_warning(
    report(lm(d_wide$group0 - d_wide$group1 ~ 1)),
    "data` argument",
    fixed = TRUE
  )
  # the recommended form runs without warnings or errors
  out <- expect_no_warning(report(lm(group0 - group1 ~ 1, data = d_wide)))
  expect_s3_class(out, "report")
  expect_match(as.character(out), "intercept is at -1.58", fixed = TRUE)
})
