test_that("report() of lm does not interpret the magnitude of standardized betas (#97, #204)", {
  r <- as.character(report(lm(mpg ~ wt + hp, data = mtcars)))
  expect_no_match(r, "\b(very small|small|medium|large|very large)\b")
  expect_match(r, "Std. beta = -0.63", fixed = TRUE)
})

test_that("report() of lm names factor terms created in the formula in interactions (#166)", {
  r <- as.character(report(lm(mpg ~ as.factor(cyl) * wt, data = mtcars)))
  expect_no_match(r, "effect of [^(]*as.factor")
  expect_match(r, "cyl [6] \u00d7 wt", fixed = TRUE)
})

test_that("display() works for report_table objects (#289)", {
  out <- display(report_table(lm(mpg ~ wt, data = mtcars)), format = "markdown")
  expect_s3_class(out, "knitr_kable")
  expect_true(any(grepl("wt", out, fixed = TRUE)))
})
