test_that("report_table markdown output escapes $", {
  skip_if_not_installed("parameters")
  r <- report_table(cor.test(mtcars$mpg, mtcars$wt))
  out <- display(r, format = "markdown")
  expect_true(grepl("mtcars\\$mpg", out[3], fixed = TRUE))
  expect_true(grepl("mtcars\\$wt", out[3], fixed = TRUE))
  expect_false(grepl("[^\\]\\$", out[3]))
})

test_that("report_table text output is not escaped", {
  r <- report_table(cor.test(mtcars$mpg, mtcars$wt))
  out <- capture.output(print(r))
  expect_true(any(grepl("mtcars$mpg", out, fixed = TRUE)))
  expect_false(any(grepl("\\$", out, fixed = TRUE)))
})

test_that("format.report_table escapes pipes in markdown cells only", {
  x <- report_table(cor.test(mtcars$mpg, mtcars$wt))
  x$Parameter1 <- "a | b"
  expect_identical(format(x, format = "markdown")$Parameter1, "a \\| b")
  expect_identical(format(x)$Parameter1, "a | b")
})
