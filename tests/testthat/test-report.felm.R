skip_if_not_installed("lfe")

test_that("report() supports felm models", {
  m <- lfe::felm(mpg ~ wt + hp | cyl | 0 | gear, data = mtcars)
  r <- report(m)
  expect_s3_class(r, "report")
  txt <- paste(as.character(r), collapse = " ")
  expect_match(txt, "linear model to predict mpg with wt and hp, with absorbed fixed effects for cyl", fixed = TRUE)
  expect_false(grepl("gear|mixed", txt))
  expect_match(txt, "The effect of wt is statistically significant", fixed = TRUE)
  expect_s3_class(report_table(m), "report_table")

  no_fe <- lfe::felm(mpg ~ wt, data = mtcars)
  expect_false(grepl("fixed effects", as.character(report_model(no_fe)), fixed = TRUE))
})
