tb <- suppressWarnings(report_table(t.test(mpg ~ am, data = mtcars)))
lm_tb <- report_table(lm(mpg ~ wt + cyl, data = mtcars))

test_that("the default print is the text table", {
  out <- capture.output(print(tb))
  expect_identical(out[1], "Welch Two Sample t-test")
  expect_match(out[3], "^Parameter +\\| Group +\\| Mean_Group1")
  expect_identical(out, capture.output(print(tb, format = "text", layout = "horizontal")))
})

test_that("format = 'markdown' prints one line per table row", {
  out <- capture.output(print(tb, format = "markdown"))
  expect_gt(length(out), 3L)
  expect_identical(out[1], "Table: Welch Two Sample t-test")
  expect_match(out[3], "|Parameter", fixed = TRUE)
  expect_true(any(grepl("Alternative hypothesis: two.sided", out, fixed = TRUE)))
})

test_that("format = 'latex' escapes special characters", {
  skip_if_not_installed("tinytable")
  out <- paste(capture.output(print(tb, format = "latex")), collapse = "\n")
  expect_match(out, "\\begin{talltblr}", fixed = TRUE)
  expect_match(out, "95\\% CI", fixed = TRUE)
  expect_match(out, "Mean\\_Group1", fixed = TRUE)
})

test_that("format = 'html' prints html code", {
  skip_if_not_installed("tinytable")
  out <- paste(capture.output(print(tb, format = "html")), collapse = "\n")
  expect_match(out, "<table", fixed = TRUE)
  expect_match(out, "Welch Two Sample t-test", fixed = TRUE)
})

test_that("layout = 'vertical' has one row per statistic", {
  out <- capture.output(print(tb, layout = "vertical"))
  expect_match(out[3], "^Statistic +\\| +mpg")
  expect_true(any(grepl("^Mean_Group1 +\\|", out)))
  expect_true(any(grepl("^95% CI +\\|", out)))

  out <- capture.output(print(lm_tb, layout = "vertical", format = "markdown"))
  header <- out[grepl("|Statistic", out, fixed = TRUE)]
  expect_length(header, 1L)
  expect_match(header, "(Intercept)", fixed = TRUE)
  expect_false(grepl("NA", header, fixed = TRUE))
})

test_that("print_md(), print_html() and knit_print() work", {
  skip_if_not_installed("knitr")
  expect_s3_class(print_md(tb), "knitr_kable")
  expect_s3_class(knitr::knit_print(tb), "knit_asis")
  skip_if_not_installed("tinytable")
  expect_s4_class(print_html(tb), "tinytable")
})

test_that("tables joined with c() print one caption and footer", {
  joined <- c(tb, report_table(t.test(wt ~ am, data = mtcars)))
  out <- capture.output(print(joined, format = "markdown"))
  expect_identical(out[1], "Table: Welch Two Sample t-test")
  expect_length(grep("Alternative hypothesis: two.sided", out, fixed = TRUE), 1L)

  mixed <- c(tb, report_table(wilcox.test(mtcars$wt ~ mtcars$am, exact = FALSE, alternative = "less")))
  out <- capture.output(print(mixed, format = "markdown"))
  expect_match(out[1], "Welch Two Sample t-test, Wilcoxon rank sum test", fixed = TRUE)
  expect_false(any(grepl("Alternative hypothesis", out, fixed = TRUE)))
})

test_that("knit_print() escapes special characters in LaTeX documents", {
  skip_if_not_installed("knitr")
  skip_if_not_installed("tinytable")
  old <- knitr::opts_knit$get("rmarkdown.pandoc.to")
  on.exit(knitr::opts_knit$set(rmarkdown.pandoc.to = old))
  knitr::opts_knit$set(rmarkdown.pandoc.to = "latex")
  out <- paste(as.character(knitr::knit_print(tb)), collapse = "\n")
  expect_match(out, "95\\% CI", fixed = TRUE)
})

test_that("invalid arguments fail", {
  expect_error(print(tb, format = "pdf"), "should be one of")
  expect_error(print(tb, layout = "diagonal"), "should be one of")
})
