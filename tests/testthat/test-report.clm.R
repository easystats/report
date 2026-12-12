skip_if_not_installed("ordinal")

test_that("report.clm and report.clmm (#267)", {
  m <- ordinal::clm(rating ~ temp, data = ordinal::wine)
  r <- as.character(report(m))
  expect_match(r, "ordinal logistic model", fixed = TRUE)
  expect_match(r, "temp", fixed = TRUE)
  expect_match(r, "warm", fixed = TRUE)
  expect_match(r, "statistically significant", fixed = TRUE)

  m <- ordinal::clmm(rating ~ temp + (1 | judge), data = ordinal::wine)
  r <- as.character(report(m))
  expect_match(r, "ordinal logistic mixed model", fixed = TRUE)
  expect_match(r, "judge as random effect", fixed = TRUE)
  expect_s3_class(report_table(m), "report_table")
})
