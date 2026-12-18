test_that("report_table() has SE of standardized coefficients (refit)", {
  skip_if_not_installed("parameters")
  model <- lm(Sepal.Length ~ Petal.Length + Species, data = iris)
  tab <- report_table(model)
  expect_true("Std_Coefficient_SE" %in% names(tab))
  ref <- as.data.frame(parameters::model_parameters(
    model,
    standardize = "refit"
  ))
  se <- tab$Std_Coefficient_SE[seq_len(nrow(ref))]
  expect_equal(se, ref$SE, tolerance = 1e-6)
  # SE columns are not part of the summary table
  expect_false("Std_Coefficient_SE" %in% names(summary(tab)))
})

test_that("report_table() has SE of standardized coefficients (basic)", {
  model <- lm(Sepal.Length ~ Petal.Length + Species, data = iris)
  tab <- report_table(model, effectsize_method = "basic")
  ref <- as.data.frame(parameters::model_parameters(
    model,
    standardize = "basic"
  ))
  se <- tab$Std_Coefficient_SE[seq_len(nrow(ref))]
  expect_equal(se, ref$SE, tolerance = 1e-6)
  expect_true(is.na(se[1]))
})

test_that("report_table() has SE of standardized coefficients (glm, lmer)", {
  skip_if_not_installed("lme4")
  glm_tab <- report_table(glm(vs ~ disp, data = mtcars, family = "binomial"))
  expect_true("Std_Coefficient_SE" %in% names(glm_tab))
  expect_equal(glm_tab$Std_Coefficient_SE[1:2], c(0.6449198, 0.8838038), tolerance = 1e-5)

  lmm <- lme4::lmer(Sepal.Length ~ Petal.Length + (1 | Species), data = iris)
  lmm_tab <- suppressMessages(report_table(lmm))
  expect_true("Std_Coefficient_SE" %in% names(lmm_tab))
  expect_equal(lmm_tab$Std_Coefficient_SE[2], 0.1360, tolerance = 0.01)
})

test_that("report_table() prints a labelled SE of standardized coefficients", {
  model <- lm(Sepal.Length ~ Petal.Length + Species, data = iris)
  out <- paste(utils::capture.output(print(report_table(model))), collapse = "\n")
  expect_match(out, "Std. Coef. SE", fixed = TRUE)
  expect_match(out, "Std. Coef. 95% CI", fixed = TRUE)
  expect_no_match(out, "Std_Coefficient", fixed = TRUE)
})

test_that("report_table() uses the odds-ratio scale for standardized SEs", {
  model <- glm(vs ~ disp, data = mtcars, family = binomial())
  scaled_data <- transform(mtcars, disp = as.numeric(scale(disp)))
  refit <- update(model, data = scaled_data)
  refit_se <- sqrt(diag(vcov(refit))) * exp(coef(refit))
  predictor_scale <- stats::sd(mtcars$disp)
  scaled_slope <- coef(model)[["disp"]] * predictor_scale
  scaled_se <- sqrt(vcov(model)["disp", "disp"]) * predictor_scale
  non_refit_se <- c(`(Intercept)` = NA_real_, disp = scaled_se * exp(scaled_slope))

  for (method in c("refit", "basic", "posthoc")) {
    tab <- report_table(model, effectsize_method = method, ci = 0.8, exponentiate = TRUE)
    expected <- if (method == "refit") refit_se else non_refit_se
    rows <- match(names(expected), tab$Parameter)
    expect_equal(tab$Std_Odds_Ratio_SE[rows], unname(expected), info = method)
  }
})

test_that("report_table() omits the SE when it is unavailable", {
  original_effectsize <- effectsize::effectsize
  local_mocked_bindings(
    effectsize = function(...) {
      standardized <- original_effectsize(...)
      attr(standardized, "standard_error") <- NULL
      standardized
    },
    .package = "effectsize"
  )
  model <- lm(Sepal.Length ~ Petal.Length + Species, data = iris)
  tab <- report_table(model, effectsize_method = "basic")

  expect_true(all(c("Std_Coefficient", "Std_Coefficient_CI_low", "Std_Coefficient_CI_high") %in% names(tab)))
  expect_false("Std_Coefficient_SE" %in% names(tab))
})

test_that("standardization preserves a zero standard error for a zero slope", {
  data <- data.frame(y = c(1, 0, 0, 0), x = c(0, 1, 0, 0), z = c(1, 0, 0, 0))
  model <- lm(y ~ x + z - 1, data = data)
  tab <- suppressWarnings(report_table(model, effectsize_method = "basic"))
  row <- match("x", tab$Parameter)
  expect_identical(tab$Std_Coefficient[row], 0)
  expect_identical(tab$Std_Coefficient_SE[row], 0)
})
