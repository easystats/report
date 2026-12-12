test_that("text_long() and text_short() return plain character vectors", {
  r <- report(lm(mpg ~ wt, data = mtcars))
  expect_type(text_long(r), "character")
  expect_false(inherits(text_long(r), "report_text"))
  expect_identical(text_long(r), as.character(r))
  expect_identical(text_short(r), as.character(summary(r)))
  expect_false(identical(text_long(r), text_short(r)))
  expect_lt(nchar(paste(text_short(r), collapse = " ")), nchar(paste(text_long(r), collapse = " ")))
})

test_that("text_long() and text_short() work for htest reports", {
  r <- suppressWarnings(report(t.test(mpg ~ am, data = mtcars)))
  expect_identical(text_short(r), as.character(summary(r)))
  expect_match(text_short(r), "t-test", fixed = TRUE)
})

test_that("text_short() returns the long text without a short version", {
  x <- as.report_text("A text without a short version.")
  expect_identical(text_short(x), text_long(x))
  r <- report_parameters(lm(mpg ~ wt, data = mtcars))
  expect_type(text_short(r), "character")
})

test_that("text_long() and text_short() reject tables", {
  tab <- report_table(lm(mpg ~ wt, data = mtcars))
  expect_error(text_long(tab), "contains text")
  expect_error(text_short(tab), "contains text")
  expect_error(text_short(1:3), "contains text")
})

test_that("text_short() returns a plain character vector unchanged", {
  expect_identical(text_short("Some text."), "Some text.")
  expect_identical(text_long("Some text."), "Some text.")
})
