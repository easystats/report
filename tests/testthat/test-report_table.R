test_that("report_table() works with sessionInfo", {
  si <- sessionInfo()

  result <- report_table(si)

  expect_s3_class(result, "report_table")
  expect_s3_class(result, "data.frame")

  # Should have some basic information about the session
  expect_gt(nrow(result), 0)
})

test_that("report_table() works with basic data types", {
  # Numeric vector
  numeric_data <- iris$Sepal.Length
  result1 <- report_table(numeric_data)
  expect_s3_class(result1, "report_table")

  # Character vector
  char_data <- as.character(round(iris$Sepal.Length, 1))
  result2 <- report_table(char_data)
  expect_s3_class(result2, "report_table")
  expect_true("n_Entries" %in% names(result2))

  # Factor
  factor_data <- iris$Species
  result3 <- report_table(factor_data)
  expect_s3_class(result3, "report_table")
  expect_true("Level" %in% names(result3))
})

test_that("report_table() works with data frames", {
  result <- report_table(iris)

  expect_s3_class(result, "report_table")
  expect_s3_class(result, "data.frame")
  expect_gt(nrow(result), 0)
})

test_that("report_table() works with statistical tests", {
  # t-test
  test_result <- t.test(mtcars$mpg ~ mtcars$am)
  result1 <- report_table(test_result)
  expect_s3_class(result1, "report_table")

  # ANOVA
  aov_result <- aov(Sepal.Length ~ Species, data = iris)
  result2 <- report_table(aov_result)
  expect_s3_class(result2, "report_table")
})

test_that("report_table() works with linear models", {
  # Simple linear model
  model1 <- lm(Sepal.Length ~ Petal.Length, data = iris)
  result1 <- report_table(model1)
  expect_s3_class(result1, "report_table")
  expect_true(
    "Parameter" %in% names(result1) || "Coefficient" %in% names(result1)
  )

  # Interaction model
  model2 <- lm(Sepal.Length ~ Petal.Length * Species, data = iris)
  result2 <- report_table(model2)
  expect_s3_class(result2, "report_table")

  # GLM
  model3 <- glm(vs ~ disp, data = mtcars, family = "binomial")
  result3 <- report_table(model3)
  expect_s3_class(result3, "report_table")
})

test_that("as.report_table() works correctly", {
  # Create a data frame to convert
  df <- data.frame(
    Parameter = c("A", "B"),
    Value = c(1, 2),
    stringsAsFactors = FALSE
  )

  result <- as.report_table(df)
  expect_s3_class(result, "report_table")
  expect_s3_class(result, "data.frame")
  expect_identical(nrow(result), 2L)
  expect_identical(result$Parameter, c("A", "B"))
})

test_that("report_table methods work correctly", {
  # Create a simple report table
  df <- data.frame(x = 1:3, y = 4:6)
  result <- as.report_table(df)

  # Test summary
  summ <- summary(result)
  expect_s3_class(summ, "report_table")

  # Test print (should not error)
  expect_output(print(result))
})

test_that("report_table() aligns standardized coefficients of inline factors (#4)", {
  model <- lm(mpg ~ wt + factor(cyl), data = mtcars)
  tab <- as.data.frame(report_table(model))
  idx <- grepl("cyl", tab$Parameter, fixed = TRUE)
  expect_identical(sum(idx), 2L)
  expect_true(all(!is.na(tab$Std_Coefficient[idx])))
  coefs <- coef(lm(mpg ~ wt + factor(cyl), data = datawizard::standardize(mtcars, select = c("mpg", "wt"))))
  expect_equal(
    tab$Std_Coefficient[idx],
    unname(coefs[grepl("cyl", names(coefs), fixed = TRUE)]),
    tolerance = 1e-6
  )
})

test_that("print.report_table styles", {
  skip_if_not_installed("withr")
  table <- report_table(lm(Sepal.Length ~ Petal.Length + Species, data = iris))
  default <- capture.output(print(table))
  apa <- capture.output(print(table, style = "apa"))

  # default output keeps vertical lines
  expect_identical(default, capture.output(print(table, style = "default")))
  expect_true(any(grepl("|", default, fixed = TRUE)))

  # apa output has no vertical lines and a rule above the fit indices
  expect_false(any(grepl("|", apa, fixed = TRUE)))
  fit_rows <- grep("^AIC[[:space:]]", apa)
  expect_gt(length(fit_rows), 0L)
  expect_true(all(grepl("^-+$", apa[fit_rows - 1L])))

  # explicit arguments override the style
  expect_true(any(grepl("|", capture.output(print(table, style = "apa", sep = " | ")), fixed = TRUE)))

  # option sets the default and invalid styles fail
  withr::with_options(
    list(report_table_style = "apa"),
    expect_identical(capture.output(print(table)), apa)
  )
  expect_error(print(table, style = "unknown"))
})

test_that("print.report_table accepts explicit captions and footers", {
  table <- report_table(t.test(mtcars$mpg))
  caption <- capture.output(print(table, caption = "Custom caption"))
  footer <- capture.output(print(table, style = "apa", footer = "Custom footer"))
  no_caption_footer <- capture.output(print(table, style = "apa", caption = NULL, footer = NULL))

  expect_true(any(grepl("Custom caption", caption, fixed = TRUE)))
  expect_true(any(grepl("Alternative hypothesis", caption, fixed = TRUE)))
  expect_true(any(grepl("One Sample t-test", footer, fixed = TRUE)))
  expect_true(any(grepl("Custom footer", footer, fixed = TRUE)))
  expect_false(any(grepl("One Sample t-test|Alternative hypothesis", no_caption_footer)))
})

test_that("print.report_table forwards unnamed formatting arguments", {
  table <- report_table(lm(Sepal.Length ~ Petal.Length, data = iris))
  positional <- capture.output(print(
    table, FALSE, sep = " | ", header = "-", cross = NULL, empty_line = NULL, digits = 2
  ))
  named <- capture.output(print(
    table,
    pretty_names = FALSE,
    protect_integers = FALSE,
    sep = " | ",
    header = "-",
    cross = NULL,
    empty_line = NULL,
    digits = 2
  ))

  expect_identical(positional, named)
})
