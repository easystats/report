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

test_that("report_table() omits the SE when it is unavailable", {
  skip_on_cran()
  skip_if_not_installed("rstanarm")
  model <- insight::download_model("stanreg_lm_1")
  skip_if(is.null(model))
  tab <- report_table(model, effectsize_method = "basic")
  expect_false(any(grepl("_SE$", names(tab))))
})
