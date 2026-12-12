skip_if_not_installed("mgcv")

test_that("report.gam reports smooth terms (#255)", {
  m <- mgcv::gam(mpg ~ s(hp) + wt, data = mtcars)
  r <- as.character(report(m))
  expect_no_match(r, "NA", fixed = TRUE)
  expect_match(r, "The effect of Smooth term (hp)", fixed = TRUE)
  expect_match(r, "F\\([^)]+\\) = ")
  expect_match(r, "t\\([^)]+\\) = ")

  tab <- report_table(m, include_effectsize = FALSE)
  smooth_rows <- !is.na(tab$Component) & tab$Component == "smooth_terms"
  reference <- summary(m)$s.table
  expect_equal(tab[["t / F"]][smooth_rows], unname(reference[, "F"]), tolerance = 1e-10)
  expect_equal(tab$df[smooth_rows], unname(reference[, "edf"]), tolerance = 1e-10)
})

test_that("GAM reports preserve test statistics when degree columns are absent", {
  m <- mgcv::gam(mpg ~ s(hp) + wt, data = mtcars)
  tab <- report_table(m, include_effectsize = FALSE)

  without_error_df <- tab
  without_error_df$df_error <- NULL
  r <- as.character(report_statistics(m, table = without_error_df))
  expect_match(r, "t = ", fixed = TRUE, all = FALSE)
  expect_match(r, "F(", fixed = TRUE, all = FALSE)

  tab$df <- NULL
  r <- as.character(report_statistics(m, table = tab))
  expect_match(r, "t(", fixed = TRUE, all = FALSE)
  expect_match(r, "F = ", fixed = TRUE, all = FALSE)

  tab$df_error <- NULL
  r <- as.character(report_statistics(m, table = tab))
  expect_match(r, "t = ", fixed = TRUE, all = FALSE)
  expect_match(r, "F = ", fixed = TRUE, all = FALSE)
})

test_that("GAM reports recognize smooth terms in a mixed-case factor", {
  m <- mgcv::gam(mpg ~ s(hp) + wt, data = mtcars)
  tab <- report_table(m, include_effectsize = FALSE)
  reference <- as.character(report_statistics(m, table = tab))
  component <- as.character(tab$Component)
  component[!is.na(component) & component == "smooth_terms"] <- "Smooth Terms"
  tab$Component <- factor(component)

  expect_identical(as.character(report_statistics(m, table = tab)), reference)
})
