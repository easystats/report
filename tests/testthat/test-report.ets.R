skip_if_not_installed("forecast")

test_that("ETS parameter and fit summaries reproduce the fitted object", {
  model <- forecast::ets(AirPassengers, model = "AAA", damped = TRUE)
  tab <- report_table(model)
  expect_s3_class(tab, "report_table")
  expect_named(tab, c("Parameter", "Value", "Component"))

  smoothing <- tab[tab$Component == "Smoothing parameter", ]
  expect_equal(
    stats::setNames(smoothing$Value, smoothing$Parameter), model$par[smoothing$Parameter]
  )
  initial <- tab[tab$Component == "Initial state", ]
  expect_equal(stats::setNames(initial$Value, initial$Parameter), model$initstate)
  expect_identical(sum(grepl("^s", initial$Parameter)), 12L)
  expect_identical(
    tab$Parameter[tab$Component == "Smoothing parameter"],
    c("alpha", "beta", "gamma", "phi")
  )
  expect_true(length(tab$Parameter[tab$Component == "Initial state"]) > 0)
  measures <- tab[tab$Component == "Model fit", ]
  expect_equal(
    stats::setNames(measures$Value, measures$Parameter),
    c(AIC = model$aic, AICc = model$aicc, BIC = model$bic, Sigma2 = model$sigma2)
  )
  expect_false(any(c("CI_low", "CI_high", "SE") %in% names(tab)))

  r <- report(model)
  expect_s3_class(r, "report")
  expect_equal(as.report_table(r), tab)
  expect_equal(as.data.frame(r)$Value, tab$Value)
  txt <- paste(as.character(r), collapse = " ")
  expect_match(txt, model$method, fixed = TRUE)
  expect_match(txt, "144 observed values", fixed = TRUE)
  expect_match(txt, "damped additive trend", fixed = TRUE)
  expect_match(txt, "additive seasonality (period = 12)", fixed = TRUE)
  expect_match(txt, "smoothing parameters", fixed = TRUE)
  expect_match(txt, "initial states", fixed = TRUE)
  expect_match(txt, "Ljung-Box", fixed = TRUE)
  expect_s3_class(report_text(model, table = tab), "report_text")
})

test_that("ETS innovation diagnostics match an independent Box.test calculation", {
  for (model in list(
    forecast::ets(Nile, model = "ANN"),
    forecast::ets(AirPassengers, model = "MAM")
  )) {
    tab <- report_table(model)
    n <- length(model$residuals)
    period <- stats::frequency(model$x)
    lag <- min(if (period > 1) 2 * period else 10, round(n / 5))
    test <- stats::Box.test(model$residuals, lag = lag, type = "Ljung-Box", fitdf = 0)
    diag <- tab[tab$Component == "Residual diagnostic", ]
    expect_equal(diag$Value, c(unname(test$statistic), unname(test$parameter), test$p.value))
    expect_match(
      as.character(report_text(model)),
      "model-scale innovation residuals",
      fixed = TRUE
    )
    no_diag <- report_table(model, include_diagnostic = FALSE)
    expect_false(any(no_diag$Component == "Residual diagnostic"))
    expect_false(grepl("Ljung-Box", as.character(report_text(model, include_diagnostic = FALSE))))
  }
})

test_that("ETS forecast wrappers describe the fitted model, not forecast intervals", {
  for (fc in list(
    forecast::ses(Nile, alpha = 0.4, h = 5),
    forecast::holt(Nile, damped = TRUE, h = 5),
    forecast::hw(AirPassengers, seasonal = "multiplicative", h = 12),
    forecast::forecast(forecast::ets(AirPassengers), h = 24)
  )) {
    expect_equal(report_table(fc), report_table(fc$model))
    expect_equal(as.character(report_text(fc)), as.character(report_text(fc$model)))
    expect_equal(as.character(report(fc)), as.character(report(fc$model)))
  }
  model <- forecast::ses(Nile, alpha = 0.4, h = 5)
  tab <- report_table(model)
  expect_equal(tab$Value[tab$Parameter == "alpha"], 0.4)
  expect_false(any(c("beta", "gamma", "phi") %in% tab$Parameter))
  expect_match(as.character(report(model)), "no trend and no seasonality", fixed = TRUE)
  expect_error(report(forecast::naive(Nile, h = 5)))
})

test_that("ETS transformations and unavailable diagnostics are handled explicitly", {
  mult <- forecast::ets(AirPassengers, model = "MAM")
  expect_match(as.character(report(mult)), "Multiplicative-error innovations are relative errors", fixed = TRUE)
  model <- forecast::ets(AirPassengers, model = "AAA", lambda = 0)
  expect_match(as.character(report_text(model)), "Box-Cox transformation", fixed = TRUE)

  # Test unsupported diagnostic conditions without changing the fitted model
  # parameters or substituting imputed residuals.
  for (residuals in list(c(1, NA, 2, 3, 4, 5), rep(0, 12), c(1, 2))) {
    incomplete <- model
    incomplete$residuals <- residuals
    expect_false(any(report_table(incomplete)$Component == "Residual diagnostic"))
    expect_false(grepl("Ljung-Box", as.character(report_text(incomplete))))
  }
  model$aicc <- NA_real_
  model$bic <- Inf
  expect_false(any(c("AICc", "BIC") %in% report_table(model)$Parameter))
})

test_that("simple initialization reports only available fit measures", {
  model <- forecast::ses(Nile, initial = "simple")$model
  tab <- report_table(model)
  expect_true("Sigma2" %in% tab$Parameter)
  expect_false(any(c("AIC", "AICc", "BIC") %in% tab$Parameter))
  expect_match(as.character(report(model)), model$method, fixed = TRUE)

  constant <- forecast::ets(stats::ts(rep(2, 20)))
  expect_false(any(report_table(constant)$Component == "Residual diagnostic"))
  expect_match(as.character(report(constant)), "20 observed values", fixed = TRUE)
})
