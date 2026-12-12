test_that("report.multinom (#298)", {
  skip_if_not_installed("nnet")
  model <- nnet::multinom(factor(cyl) ~ factor(am) + mpg, data = mtcars, trace = FALSE)
  out <- suppressWarnings(report(model))
  txt <- as.character(out)

  expect_match(txt, "We fitted a multinomial logistic model", fixed = TRUE)
  # one coefficient per predictor and response level, versus the first level
  expect_match(txt, "(log odds of cyl = 6 versus cyl = 4)", fixed = TRUE)
  expect_match(txt, "(log odds of cyl = 8 versus cyl = 4)", fixed = TRUE)
  expect_identical(lengths(regmatches(txt, gregexpr("The effect of ", txt, fixed = TRUE))), 4L)

  # estimates, CIs and p-values match summary()
  smry <- summary(model)
  est <- smry$coefficients[, "mpg"]
  se <- smry$standard.errors[, "mpg"]
  p <- 2 * stats::pnorm(-abs(est / se))
  for (lev in c("6", "8")) {
    expect_match(
      txt,
      sprintf(
        "mpg (log odds of cyl = %s versus cyl = 4) is statistically non-significant and negative (beta = %s, 95%% CI [%s, %s], %s)",
        lev,
        insight::format_value(est[[lev]]),
        insight::format_value(est[[lev]] - stats::qnorm(0.975) * se[[lev]]),
        insight::format_value(est[[lev]] + stats::qnorm(0.975) * se[[lev]]),
        insight::format_p(p[[lev]], stars = FALSE, digits = "apa")
      ),
      fixed = TRUE
    )
  }

  # McFadden's R2 and omitted elements
  null <- nnet::multinom(factor(cyl) ~ 1, data = mtcars, trace = FALSE)
  r2 <- 1 - model$deviance / null$deviance
  expect_match(
    txt,
    sprintf("(McFadden's R2 = %s)", insight::format_value(r2)),
    fixed = TRUE
  )
  expect_false(grepl("Std. beta|adj. R2", txt))
  expect_match(txt, "Standardized parameters are not reported", fixed = TRUE)

  tab <- suppressWarnings(report_table(model))
  expect_s3_class(tab, "report_table")
  expect_false("Std_Coefficient" %in% names(tab))
  expect_identical(sum(tab$Parameter == "mpg", na.rm = TRUE), 2L)
  expect_equal(tab$Fit[tab$Parameter == "AIC" & !is.na(tab$Parameter)], stats::AIC(model), tolerance = 1e-8)
})

test_that("report.multinom accepts include_effectsize", {
  skip_if_not_installed("nnet")
  model <- nnet::multinom(factor(cyl) ~ factor(am) + mpg, data = mtcars, trace = FALSE)
  expect_no_error(suppressWarnings(report(model, include_effectsize = FALSE)))
  out <- suppressWarnings(report(model, include_effectsize = FALSE))
  expect_identical(
    as.character(out),
    as.character(suppressWarnings(report(model)))
  )
})
