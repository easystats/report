test_that("APA-style htest statistics use only the stored test results", {
  test <- t.test(mtcars$mpg ~ mtcars$am, var.equal = TRUE)
  compact <- report_statistics(test, style = "apa")

  expect_s3_class(compact, "report_statistics")
  expect_identical(as.character(compact), "t(30) = -4.11, p < .001")
  expect_identical(as.character(summary(compact)), as.character(compact))
  expect_identical(
    report_statistics(test),
    report_statistics(test, style = "full")
  )

  parameters <- report_parameters(test, style = "apa")
  expect_identical(as.character(parameters), as.character(report_parameters(test)))
  expect_identical(attr(parameters, "style"), "apa")

  variance <- var.test(mtcars$mpg ~ mtcars$am)
  expect_identical(
    as.character(report_statistics(variance, style = "apa")),
    "F(18, 12) = 0.39, p = .067"
  )

  normality <- shapiro.test(mtcars$mpg)
  expect_identical(
    as.character(report_statistics(normality, style = "apa")),
    "W = 0.95, p = .123"
  )

  exact <- fisher.test(matrix(c(20, 10, 15, 44), 2))
  expect_identical(as.character(report_statistics(exact, style = "apa")), "p < .001")

  binomial <- binom.test(5, 20)
  expect_identical(
    as.character(report_statistics(binomial, style = "apa")),
    "number of successes = 5, p = .041"
  )
})
