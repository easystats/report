skip_if_not_installed("withr")

test_that("no translation option leaves output unchanged", {
  withr::local_options(report_language = NULL, report_translations = NULL)
  r <- report(lm(mpg ~ wt, data = mtcars))
  expect_match(as.character(r), "statistically significant", fixed = TRUE)
  expect_match(as.character(r), "The effect of wt", fixed = TRUE)
})

test_that("report_translations option translates lm and t-test text", {
  withr::local_options(report_language = NULL)
  withr::local_options(report_translations = c("statistically significant" = "statistisch signifikant"))
  r <- report(lm(mpg ~ wt, data = mtcars))
  expect_match(as.character(r), "statistisch signifikant", fixed = TRUE)
  expect_no_match(as.character(r), "statistically significant", fixed = TRUE)
  expect_match(as.character(summary(r)), "statistisch signifikant", fixed = TRUE)
  expect_match(as.character(report_text(lm(mpg ~ wt, data = mtcars))), "statistisch signifikant", fixed = TRUE)
  r <- suppressWarnings(report(t.test(mpg ~ am, data = mtcars)))
  expect_match(as.character(r), "statistisch signifikant", fixed = TRUE)
})

test_that("longest phrase is replaced first", {
  withr::local_options(report_language = NULL)
  withr::local_options(report_translations = c(
    statistically = "X",
    "statistically significant" = "Y"
  ))
  expect_identical(.translate_report_text("is statistically significant"), "is Y")
})

test_that("report_language = 'de' uses the built-in dictionary", {
  withr::local_options(report_translations = NULL, report_language = "de")
  r <- report(lm(mpg ~ wt, data = mtcars))
  expect_match(as.character(r), "Der Effekt von wt ist statistisch signifikant und negativ (", fixed = TRUE)
  expect_match(as.character(r), "Innerhalb dieses Modells:", fixed = TRUE)
  expect_match(as.character(summary(r)), "Der Effekt von wt", fixed = TRUE)
})

test_that("unsupported language errors and report_translations() returns the dictionary", {
  withr::local_options(report_translations = NULL, report_language = "xx")
  expect_error(report(lm(mpg ~ wt, data = mtcars)), "Unsupported")
  expect_type(report_translations("de"), "character")
  expect_true("The effect of" %in% names(report_translations("de")))
})

test_that("invalid report_translations option errors", {
  withr::local_options(report_language = NULL)
  withr::local_options(report_translations = c("a", "b"))
  expect_error(.translate_report_text("a"), "named character vector")
  withr::local_options(report_translations = stats::setNames(c("x", "y"), c("a", "a")))
  expect_error(.translate_report_text("a"), "unique names")
  withr::local_options(report_translations = list(a = "x"))
  expect_error(.translate_report_text("a"), "named character vector")
})
