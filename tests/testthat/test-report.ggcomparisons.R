skip_if_not_installed("ggeffects")

test_that("report.ggcomparisons (#429)", {
  d <- mtcars
  d$cyl <- factor(d$cyl)
  m <- lm(mpg ~ cyl + wt, data = d)
  x <- ggeffects::test_predictions(m, "cyl")
  r <- as.character(report(x))
  expect_match(r, "cyl = 4-6: Contrast = 4.26, 95% CI [1.42, 7.09], p = 0.005", fixed = TRUE)
  expect_match(r, "without p-value adjustment", fixed = TRUE)
  tab <- report_table(x)
  expect_s3_class(tab, "report_table")
  expect_identical(nrow(as.data.frame(tab)), 3L)
})
