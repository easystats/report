test_that("report.rq (#412, #157)", {
  skip_if_not_installed("quantreg")
  model <- suppressWarnings(
    quantreg::rq(mpg ~ wt + hp, tau = 0.25, data = mtcars)
  )
  out <- suppressWarnings(report(model))
  txt <- as.character(out)

  expect_match(txt, "We fitted a quantile regression model for tau = 0.25", fixed = TRUE)
  expect_match(txt, "Barrodale-Roberts", fixed = TRUE)
  expect_false(grepl("linear model", txt, fixed = TRUE))
  expect_match(txt, "Standard errors were estimated using the sandwich estimator", fixed = TRUE)

  # estimates, SEs and p-values match summary(se = "nid")
  smry <- suppressWarnings(summary(model, se = "nid"))$coefficients
  expect_match(
    txt,
    sprintf(
      "The effect of wt is statistically significant and negative (beta = %s, 95%% CI [%s, %s], t(29) = %s",
      insight::format_value(smry["wt", "Value"]),
      insight::format_value(smry["wt", "Value"] - stats::qt(0.975, 29) * smry["wt", "Std. Error"]),
      insight::format_value(smry["wt", "Value"] + stats::qt(0.975, 29) * smry["wt", "Std. Error"]),
      insight::format_value(smry["wt", "t value"])
    ),
    fixed = TRUE
  )

  # pseudo R2 of Koenker and Machado (1999) from the check-function losses
  rho <- function(u, tau) sum(u * (tau - (u < 0)))
  null <- suppressWarnings(quantreg::rq(mpg ~ 1, tau = 0.25, data = mtcars))
  r1 <- 1 - rho(stats::resid(model), 0.25) / rho(stats::resid(null), 0.25)
  expect_match(
    txt,
    sprintf("(pseudo R2 = %s)", insight::format_value(r1)),
    fixed = TRUE
  )

  # standardized coefficients equal the coefficients of the model fitted on
  # standardized data
  std <- mtcars[c("mpg", "wt", "hp")]
  std[] <- lapply(std, function(i) as.numeric(scale(i)))
  std_model <- suppressWarnings(quantreg::rq(mpg ~ wt + hp, tau = 0.25, data = std))
  expect_match(
    txt,
    paste0("Std. beta = ", insight::format_value(stats::coef(std_model)[["wt"]])),
    fixed = TRUE
  )

  tab <- suppressWarnings(report_table(model))
  expect_s3_class(tab, "report_table")
  expect_false(any(c("RMSE", "Sigma") %in% tab$Parameter))
  expect_equal(tab$Fit[tab$Parameter == "AIC" & !is.na(tab$Parameter)], as.numeric(stats::AIC(model)), tolerance = 1e-8)
})
