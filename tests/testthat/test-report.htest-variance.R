test_that("variance tests report F and both degrees of freedom", {
  x <- var.test(1:6, c(2, 2, 5, 7, 8), ratio = 2, conf.level = 0.90)
  result <- report(x)
  table <- report_table(x)

  expect_identical(as.report_table(result), table)
  expect_identical(table$F, unname(x$statistic))
  expect_identical(table$df, x$parameter[["num df"]])
  expect_identical(table$df_error, x$parameter[["denom df"]])
  expect_identical(table$p, x$p.value)
  expect_identical(table$Estimate, unname(x$estimate))
  expect_identical(table$CI_low, x$conf.int[[1L]])
  expect_identical(table$CI_high, x$conf.int[[2L]])
  expect_identical(attr(table, "ci"), 0.90)
  expect_match(as.character(result), "F(5, 4) = ", fixed = TRUE)
  expect_match(as.character(result), "variance ratio = ", fixed = TRUE)
  expect_match(as.character(result), "90% CI", fixed = TRUE)
})

test_that("other F tests do not require a variance ratio or its interval", {
  x <- structure(
    list(
      statistic = c(F = 3),
      parameter = c(df1 = 4, df2 = 6),
      p.value = 0.05,
      method = "F test for nested models",
      data.name = "example"
    ),
    class = "htest"
  )
  result <- report(x)
  table <- as.report_table(result)

  expect_named(table, c("F", "df", "df_error", "p"))
  expect_equal(unlist(table, use.names = FALSE), c(3, 4, 6, 0.05))
  expect_match(as.character(result), "F(4, 6) = ", fixed = TRUE)
  expect_no_match(as.character(result), "variance ratio", fixed = TRUE)

  x$parameter <- NULL
  expect_match(as.character(report(x)), "F = ", fixed = TRUE)
})
