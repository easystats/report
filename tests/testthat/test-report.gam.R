skip_if_not_installed("mgcv")

test_that("report.gam reports smooth terms (#255)", {
  m <- mgcv::gam(mpg ~ s(hp) + wt, data = mtcars)
  r <- as.character(report(m))
  expect_no_match(r, "NA", fixed = TRUE)
  expect_match(r, "The effect of Smooth term (hp)", fixed = TRUE)
  expect_match(r, "t\\([^)]+\\) = ")

  tab <- report_table(m, include_effectsize = FALSE)
  smooth_rows <- !is.na(tab$Component) & tab$Component == "smooth_terms"
  reference <- summary(m)$s.table
  expect_match(r, paste0("F = ", insight::format_value(reference[, "F"])), fixed = TRUE)
  expect_match(r, paste0("edf = ", insight::format_value(reference[, "edf"])), fixed = TRUE)
  expect_no_match(r, "F(", fixed = TRUE)
  expect_equal(tab[["t / F"]][smooth_rows], unname(reference[, "F"]), tolerance = 1e-10)
  expect_equal(tab$df[smooth_rows], unname(reference[, "edf"]), tolerance = 1e-10)
})

test_that("GAM reports preserve statistics when optional columns are absent", {
  m <- mgcv::gam(mpg ~ s(hp) + wt, data = mtcars)
  tab <- report_table(m, include_effectsize = FALSE)

  without_error_df <- tab
  without_error_df$df_error <- NULL
  r <- as.character(report_statistics(m, table = without_error_df))
  expect_match(r, "t = ", fixed = TRUE, all = FALSE)
  expect_match(r, "F = ", fixed = TRUE, all = FALSE)
  expect_match(r, "edf = ", fixed = TRUE, all = FALSE)

  without_statistic <- tab
  without_statistic[["t / F"]] <- NULL
  r <- as.character(report_statistics(m, table = without_statistic))
  expect_length(r, 3L)
  expect_match(r, "edf = ", fixed = TRUE, all = FALSE)
  expect_no_match(r, "F = ", fixed = TRUE)

  tab$df <- NULL
  r <- as.character(report_statistics(m, table = tab))
  expect_match(r, "t(", fixed = TRUE, all = FALSE)
  expect_match(r, "F = ", fixed = TRUE, all = FALSE)

  expect_no_match(r, "edf = ", fixed = TRUE)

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

test_that("binomial GAMs report smooth chi-squared and parametric z statistics", {
  m <- mgcv::gam(am ~ s(hp) + wt, data = mtcars, family = binomial())
  reference <- summary(m)
  r <- as.character(report_parameters(m, include_effectsize = FALSE))
  expect_match(
    r,
    paste0("Chi2 = ", insight::format_value(reference$s.table[, "Chi.sq"])),
    fixed = TRUE,
    all = FALSE
  )
  expect_match(
    r,
    paste0("edf = ", insight::format_value(reference$s.table[, "edf"])),
    fixed = TRUE,
    all = FALSE
  )
  expect_match(
    r,
    paste0("z = ", insight::format_value(reference$p.table["wt", "z value"])),
    fixed = TRUE,
    all = FALSE
  )
  expect_no_match(r, "F =", fixed = TRUE)
})

test_that("a GAM without smooth terms preserves shorter precomputed effect sizes", {
  m <- mgcv::gam(mpg ~ wt + hp, data = mtcars)
  tab <- report_table(m, include_effectsize = FALSE)
  attr(tab, "effsize") <- structure("", statistics = "Std. beta = 0", main = "Std. beta = 0")
  r <- as.character(report_statistics(m, table = tab))
  expect_length(r, 1L)
  expect_match(r, "Std. beta = 0", fixed = TRUE)
})
