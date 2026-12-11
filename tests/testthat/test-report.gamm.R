skip_if_not_installed("mgcv")

test_that("report.gamm reports the gam element (#385)", {
  m <- mgcv::gamm(mpg ~ s(hp) + wt, data = mtcars)
  r <- as.character(report(m))
  expect_match(r, "We fitted a linear model", fixed = TRUE)
  expect_match(r, "mpg ~ s(hp) + wt", fixed = TRUE)
  expect_s3_class(report_table(m), "report_table")
  expect_identical(
    as.character(report_text(m)),
    as.character(report_text(report:::.unwrap_gamm(m)))
  )
})
