skip_if_not_installed("mice")

test_that("report.mira pools models of imputed data (#494)", {
  imp <- mice::mice(mice::nhanes, m = 3, printFlag = FALSE, seed = 1)
  fit <- with(imp, lm(chl ~ age + bmi))
  r <- report(fit)
  expect_s3_class(r, "report")
  txt <- as.character(r)
  expect_match(txt, "to each of 3 imputed datasets", fixed = TRUE)
  expect_match(txt, "formula: chl ~ age + bmi", fixed = TRUE)
  expect_match(txt, "The effect of bmi is", fixed = TRUE)
  tab <- report_table(fit)
  expect_s3_class(tab, "report_table")
  expect_identical(nrow(as.data.frame(tab)), 3L)
})

test_that("report.mira reports the CI level, df and statistic (#494)", {
  imp <- mice::mice(mice::nhanes, m = 3, printFlag = FALSE, seed = 1)
  fit <- with(imp, lm(chl ~ age + bmi))
  txt <- as.character(report_text(fit, ci = 0.9))
  expect_match(txt, "90% CI", fixed = TRUE)
  expect_false(grepl("95% CI", txt, fixed = TRUE))
  expect_match(txt, "t\\(\\d+\\.\\d+\\) = ")
})
