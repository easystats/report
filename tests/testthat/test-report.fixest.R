test_that("report.fixest (#477)", {
  skip_if_not_installed("fixest")
  d <- mtcars
  d$cyl <- factor(d$cyl)
  model <- fixest::feols(mpg ~ wt + hp | cyl, data = d)
  out <- suppressWarnings(report(model))
  txt <- as.character(out)

  # absorbed fixed effects are not predictors and the model has no intercept
  expect_match(txt, "to predict mpg with wt and hp and absorbed fixed effects for cyl", fixed = TRUE)
  expect_false(grepl("intercept", txt, fixed = TRUE))

  # estimates, t values and p-values match fixest (iid standard errors)
  ct <- fixest::coeftable(model)
  expect_match(
    txt,
    sprintf(
      "The effect of wt is statistically significant and negative (beta = %s, 95%% CI [%s, %s], t(27) = %s, p < .001)",
      insight::format_value(ct["wt", "Estimate"]),
      insight::format_value(ct["wt", "Estimate"] - stats::qt(0.975, 27) * ct["wt", "Std. Error"]),
      insight::format_value(ct["wt", "Estimate"] + stats::qt(0.975, 27) * ct["wt", "Std. Error"]),
      insight::format_value(ct["wt", "t value"])
    ),
    fixed = TRUE
  )

  # R2, within R2 and adjusted R2 match fixest
  r2 <- fixest::r2(model, c("r2", "wr2", "ar2"))
  expect_match(
    txt,
    sprintf(
      "(R2 = %s, within R2 = %s, adj. R2 = %s)",
      insight::format_value(r2[["r2"]]),
      insight::format_value(r2[["wr2"]]),
      insight::format_value(r2[["ar2"]])
    ),
    fixed = TRUE
  )

  # the type of the standard errors is stated, standardization is omitted
  expect_match(txt, "The standard errors are of type \"IID\"", fixed = TRUE)
  expect_false(grepl("Std. beta", txt, fixed = TRUE))
  expect_match(txt, "Standardized parameters are not reported", fixed = TRUE)

  # clustered standard errors: df and p-values follow fixest
  d$gear <- factor(d$gear)
  clustered <- fixest::feols(mpg ~ wt + hp | cyl, data = d, vcov = ~gear)
  txt <- as.character(suppressWarnings(report(clustered)))
  ct <- fixest::coeftable(clustered)
  expect_match(txt, "t(2) = ", fixed = TRUE)
  expect_match(txt, sprintf("p = %s", insight::format_value(ct["wt", "Pr(>|t|)"], digits = 3)), fixed = TRUE)
  expect_match(txt, "of type \"Clustered (gear)\"", fixed = TRUE)

  tab <- suppressWarnings(report_table(model))
  expect_s3_class(tab, "report_table")
  expect_true(all(c("R2 (within)", "AIC") %in% tab$Parameter))

  # without fixed effects, the intercept is reported
  plain <- suppressWarnings(report(fixest::feols(mpg ~ wt, data = d)))
  expect_match(as.character(plain), "The model's intercept", fixed = TRUE)

  # non-linear estimators are not supported
  expect_error(
    report(fixest::fepois(carb ~ wt | cyl, data = d)),
    "only linear"
  )
})

test_that("report.fixest accepts include_effectsize", {
  skip_if_not_installed("fixest")
  model <- fixest::feols(mpg ~ wt + hp | cyl, data = mtcars)
  expect_no_error(suppressWarnings(report(model, include_effectsize = FALSE)))
  out <- suppressWarnings(report(model, include_effectsize = FALSE))
  expect_identical(
    as.character(out),
    as.character(suppressWarnings(report(model)))
  )
})
