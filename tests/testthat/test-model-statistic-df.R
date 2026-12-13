test_that("linear-model statistics use exact degrees-of-freedom columns", {
  old_options <- options(warnPartialMatchDollar = TRUE, warn = 2)
  on.exit(options(old_options), add = TRUE)
  model <- lm(mpg ~ wt, data = mtcars)
  table <- report_table(model)

  expect_match(
    as.character(report_statistics(model, table = table)),
    "t(30) = ",
    fixed = TRUE
  )
  expect_no_error(report(model))

  table$df <- table$df_error
  table$df_error <- NULL
  expect_match(
    as.character(report_statistics(model, table = table)),
    "t(30) = ",
    fixed = TRUE
  )

  table$df <- NULL
  expect_match(
    as.character(report_statistics(model, table = table)),
    "t = ",
    fixed = TRUE
  )
})

test_that("survey logistic models retain their t-test degrees of freedom", {
  skip_if_not_installed("survey")
  api <- new.env()
  data("api", package = "survey", envir = api)
  design <- survey::svydesign(
    ids = ~1,
    strata = ~stype,
    weights = ~pw,
    data = api$apistrat
  )
  model <- suppressWarnings(survey::svyglm(
    sch.wide ~ stype * yr.rnd,
    design = design,
    family = binomial()
  ))

  table <- suppressWarnings(report_table(model, effectsize_method = "basic"))
  expected_df <- parameters::model_parameters(model)[["df_error"]]
  expect_identical(table$df_error[!is.na(table$t)], expected_df)
  statistics <- as.character(report_statistics(model, table = table))
  expect_match(statistics, "t(192) = ", fixed = TRUE)
  expect_s3_class(
    suppressWarnings(report(model, effectsize_method = "basic")),
    "report"
  )
})

test_that("performance reports reuse a supplied model table", {
  model <- lm(mpg ~ wt, data = mtcars)
  table <- report_table(model)
  expected <- as.character(report_performance(model))
  local_mocked_bindings(
    report_table = function(...) {
      stop("Unexpected table recomputation", call. = FALSE)
    },
    .package = "report"
  )
  expect_error(
    report_performance(model),
    "Unexpected table recomputation",
    fixed = TRUE
  )

  expect_identical(
    as.character(report_performance(model, table = table)),
    expected
  )
})

test_that("report() works for svyglm with the default effectsize method", {
  skip_if_not_installed("survey")
  api <- new.env()
  data("api", package = "survey", envir = api)
  design <- survey::svydesign(
    id = ~dnum,
    weights = ~pw,
    data = api$apiclus1,
    fpc = ~fpc
  )
  model <- survey::svyglm(api00 ~ ell + meals, design = design)

  out <- report(model)
  expect_s3_class(out, "report")
  expect_true("Std_Coefficient" %in% names(as.data.frame(out)))
  expect_match(
    as.character(report_effectsize(model)),
    "Std. beta",
    fixed = TRUE
  )
})

test_that("svyglm reports use design-based statistics only", {
  skip_if_not_installed("survey")
  api <- new.env()
  data("api", package = "survey", envir = api)
  design <- survey::svydesign(
    id = ~1,
    strata = ~stype,
    weights = ~pw,
    data = api$apistrat,
    fpc = ~fpc
  )
  model <- suppressWarnings(survey::svyglm(api00 ~ ell + meals, design = design))
  out <- suppressWarnings(report(model))
  txt <- as.character(out)

  # design variables are not predictors
  expect_match(txt, "to predict api00 with ell and meals (", fixed = TRUE)
  expect_false(grepl("fpc", txt, fixed = TRUE))
  # wording of the estimation method
  expect_match(
    txt,
    "estimated using survey-weighted estimating equations",
    fixed = TRUE
  )
  expect_false(grepl("estimated using ML", txt, fixed = TRUE))
  # indices that are wrong for survey designs are omitted, with a note
  expect_false(grepl("adj. R2", txt, fixed = TRUE))
  expect_match(txt, "AIC is the design-based AIC", fixed = TRUE)
  expect_match(
    txt,
    "Lumley and Scott (2015). AICc, BIC, sigma and adjusted R2 are not reported",
    fixed = TRUE
  )
  tab <- suppressWarnings(report_table(model))
  expect_false(any(c("AICc", "BIC", "Sigma", "R2 (adj.)") %in% tab$Parameter))
  expect_true(all(c("AIC", "R2") %in% tab$Parameter))
  # AIC is the design-based AIC of survey (Lumley and Scott, 2015)
  aic <- tab$Fit[!is.na(tab$Parameter) & tab$Parameter == "AIC"]
  expect_equal(aic, unname(stats::AIC(model)[["AIC"]]), tolerance = 1e-6)

  # R2 is the weighted proportion of explained variance
  w <- stats::weights(design)
  y <- api$apistrat$api00
  res <- stats::residuals(model, "working")
  r2 <- 1 - sum(w * res^2) / sum(w * (y - sum(w * y) / sum(w))^2)
  expect_match(txt, sprintf("R2 = %.2f", r2), fixed = TRUE)

  # standardized coefficients use design-weighted SDs
  sd_w <- function(f) sqrt(as.numeric(survey::svyvar(f, design)))
  expected <- stats::coef(model)[-1] *
    c(sd_w(~ell), sd_w(~meals)) / sd_w(~api00)
  std <- report_effectsize(model)
  est <- attributes(std)$table$Std_Coefficient[-1]
  expect_equal(unname(est), unname(expected), tolerance = 1e-6)
})

test_that("quasi survey models name their weighted estimating equations", {
  skip_if_not_installed("survey")
  api <- new.env()
  data("api", package = "survey", envir = api)
  design <- survey::svydesign(
    id = ~1,
    strata = ~stype,
    weights = ~pw,
    data = api$apistrat
  )

  binomial <- survey::svyglm(
    sch.wide ~ ell + meals,
    design = design,
    family = quasibinomial()
  )
  poisson <- survey::svyglm(
    enroll ~ ell + meals,
    design = design,
    family = quasipoisson()
  )

  expect_identical(format_algorithm(binomial), "survey-weighted estimating equations")
  expect_identical(format_algorithm(poisson), "survey-weighted estimating equations")
})

test_that("non-survey predictor methods keep their component defaults", {
  model <- lm(mpg ~ wt, data = mtcars)
  local_mocked_bindings(
    find_predictors = function(x, effects, component = "conditional", flatten) {
      if (component == "conditional") "wt" else c("wt", "group_id")
    },
    .package = "insight"
  )

  expect_identical(.find_predictors(model), "wt")
})
