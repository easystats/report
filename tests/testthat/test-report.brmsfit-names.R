skip_on_cran()
skip_if_not_installed("curl")
skip_if_not_installed("httr2")
skip_if_offline()
skip_if_not_installed("brms")

test_that("report() describes the intercept and terms of brms models", {
  model <- insight::download_model("brms_1")
  skip_if(is.null(model))

  out <- as.character(suppressMessages(report(model, verbose = FALSE)))
  expect_match(
    out,
    "The model's intercept, corresponding to wt = 0 and cyl = 0, is at 39.68",
    fixed = TRUE
  )
  expect_match(out, "The effect of wt (Median", fixed = TRUE)
  expect_match(out, "The effect of cyl (Median", fixed = TRUE)
  expect_no_match(out, "b Intercept", fixed = TRUE)

  priors <- as.character(report_priors(model))
  expect_match(
    priors,
    "Priors were: Intercept (centered predictors) ~ Student-t(",
    fixed = TRUE
  )
  expect_no_match(priors, "Slopes", fixed = TRUE)
})

test_that("report_priors() names all SDs that share a prior in brms models", {
  model <- insight::download_model("brms_mixed_1")
  skip_if(is.null(model))

  priors <- as.character(report_priors(model))
  expect_match(
    priors,
    "sd_cyl__Intercept, sd_gear__Intercept, sd_gear__wt and σ ~ Student-t",
    fixed = TRUE
  )
  expect_no_match(priors, "Residual SD", fixed = TRUE)
})

test_that("report_priors() lists terms of distributional parameters by name", {
  model <- insight::download_model("brms_sigma_1")
  skip_if(is.null(model))

  priors <- as.character(report_priors(model))
  expect_match(
    priors,
    "Intercept (centered predictors) ~ Student-t(",
    fixed = TRUE
  )
  expect_match(priors, "b_sigma_Intercept ~ Student-t(", fixed = TRUE)
  expect_no_match(priors, "Slopes", fixed = TRUE)
})

test_that("report_priors() describes thresholds of ordinal brms models as intercepts", {
  model <- insight::download_model("brms_ordinal_1")
  skip_if(is.null(model))

  priors <- as.character(report_priors(model))
  expect_identical(
    priors,
    paste(
      "Priors were: Intercepts (centered predictors) ~",
      "Student-t(df = 3.00, μ = 0.00, σ = 2.50)"
    )
  )
})
