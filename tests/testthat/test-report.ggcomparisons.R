skip_if_not_installed("ggeffects")

test_that("report.ggcomparisons (#429)", {
  d <- mtcars
  d$cyl <- factor(d$cyl)
  m <- lm(mpg ~ cyl + wt, data = d)
  x <- ggeffects::test_predictions(m, "cyl")
  r <- as.character(report(x))
  expect_match(r, "cyl = 4-6: Contrast = ", fixed = TRUE)
  expect_match(r, "CI [", fixed = TRUE)
  expect_match(r, "p = ", fixed = TRUE)
  expect_match(r, "without p-value adjustment", fixed = TRUE)
  tab <- report_table(x)
  expect_s3_class(tab, "report_table")
  expect_length(tab$Contrast, 3L)
  expect_identical(tab$Contrast, x$Contrast)
  expect_identical(tab$conf.low, x$conf.low)
  expect_identical(tab$conf.high, x$conf.high)
  expect_identical(tab$p.value, x$p.value)
})

test_that("precomputed comparison tables can have adjusted p-values and no label columns", {
  d <- transform(mtcars, cyl = factor(cyl))
  m <- stats::lm(mpg ~ cyl + wt, data = d)
  x <- ggeffects::test_predictions(m, "cyl", p_adjust = "holm")
  tab <- report_table(x)
  tab$cyl <- NULL
  text <- as.character(report_text(x, table = tab))

  expect_match(text, "with holm p-value adjustment", fixed = TRUE)
  expect_match(text, "Overall: Contrast = ", fixed = TRUE)
})

test_that("report_text() diagnoses incomplete comparison tables", {
  d <- transform(mtcars, cyl = factor(cyl))
  m <- stats::lm(mpg ~ cyl + wt, data = d)
  x <- ggeffects::test_predictions(m, "cyl")
  tab <- report_table(x)

  for (column in c("conf.low", "conf.high", "p.value")) {
    incomplete <- tab
    incomplete[[column]] <- NULL
    expect_error(report_text(x, table = incomplete), "must contain an estimate column")
  }

  misplaced <- tab[c("conf.low", setdiff(names(tab), "conf.low"))]
  expect_error(report_text(x, table = misplaced), "must contain an estimate column")
})
