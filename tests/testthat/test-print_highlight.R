test_that("print.report_text output is unchanged by default", {
  x <- report_text(t.test(mtcars$mpg ~ mtcars$am))
  plain <- capture.output(print(x))
  expect_identical(capture.output(print(x, highlight = FALSE)), plain)
  expect_false(any(grepl("\033[", plain, fixed = TRUE)))
})

test_that("print.report_text forwards positional formatting arguments", {
  x <- as.report_text(c("First", "Second", "Third"))
  expected <- capture.output(print(x, width = 40, sep = " | ", last = " then "))
  expect_identical(capture.output(print(x, 40, " | ", " then ")), expected)
})

test_that("print.report_text highlights statistics when colours are supported", {
  withr::local_options(crayon.enabled = TRUE)
  x <- report_text(t.test(mtcars$mpg ~ mtcars$am))
  plain <- capture.output(print(x))
  coloured <- capture.output(print(x, highlight = TRUE))
  expect_true(any(grepl("\033[", coloured, fixed = TRUE)))
  expect_identical(gsub("\033\\[[0-9;]*m", "", coloured), plain)
  red <- capture.output(print(x, highlight = "red"))
  expect_true(any(grepl("\033[", red, fixed = TRUE)))
  expect_false(identical(red, coloured))

  withr::local_options(report_highlight = TRUE)
  expect_true(any(grepl("\033[", capture.output(print(x)), fixed = TRUE)))
})

test_that("print.report_text highlight falls back to plain text without colour support", {
  withr::local_options(crayon.enabled = FALSE)
  x <- report_text(t.test(mtcars$mpg ~ mtcars$am))
  expect_identical(capture.output(print(x, highlight = TRUE)), capture.output(print(x)))
})

test_that("print.report_text highlights only statistics and keeps line wrapping", {
  withr::local_options(crayon.enabled = TRUE)
  x <- as.report_text(paste(
    "Effects (formula: y ~ x) were large",
    "(beta = 0.50, 95% CI [0.20, 0.80], t(147) = 5.2, p < .001) and stable."
  ))
  out <- capture.output(print(x, highlight = TRUE, width = 40))
  expect_identical(
    gsub("\033\\[[0-9;]*m", "", out),
    capture.output(print(x, width = 40))
  )
  styled_text <- "\033\\[[0-9;]*m[^\033]+\033\\[[0-9;]*m"
  coloured_parts <- unlist(regmatches(out, gregexpr(styled_text, out)))
  expect_gt(length(coloured_parts), 0L)
  expect_false(any(grepl("formula", coloured_parts, fixed = TRUE)))
  expect_error(print(x, highlight = 1:2), "highlight")
})
