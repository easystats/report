# skip_if_not(getRversion() <= "4.2.1")
# This skip does not seem necessary??
# Readding back because of a .1 decimal difference in snapshots

test_that("report.lm - lm", {
  skip("Skipping because of a .01 decimal difference in snapshots")
  # lm -------

  # simple effect
  set.seed(123)
  expect_snapshot(
    variant = "windows",
    report(lm(Sepal.Width ~ Species, data = iris))
  )

  # interaction effect
  set.seed(123)
  expect_snapshot(
    variant = "windows",
    report(lm(wt ~ as.factor(am) * as.factor(cyl), data = mtcars))
  )
})

test_that("report.lm - glm", {
  # glm ------

  set.seed(123)
  expect_snapshot(
    variant = "windows",
    report(glm(vs ~ disp, data = mtcars, family = binomial(link = "probit")))
  )

  set.seed(123)
  expect_snapshot(
    variant = "windows",
    report(glm(vs ~ mpg, data = mtcars, family = "poisson"))
  )
})

test_that("report_model handles tables without a bootstrap attribute", {
  model <- lm(mpg ~ wt, data = mtcars)
  table <- report_table(model)
  expected <- report_model(model, table = table)

  attr(table, "bootstrap") <- NULL
  expect_identical(report_model(model, table = table), expected)

  attr(table, "bootstrap") <- TRUE
  attr(table, "iterations") <- 20L
  expect_match(
    as.character(report_model(model, table = table)),
    "bootstrapped (20 iterations)",
    fixed = TRUE
  )
})

test_that("model descriptions use the outcome of brms meta-analysis models", {
  skip_if_not_installed("brms")
  data <- data.frame(estimate = c(0.1, 0.2, 0.3), standard_error = c(0.1, 0.2, 0.1))
  model <- brms::brm(estimate | se(standard_error) ~ 1, data = data, empty = TRUE)

  info <- insight::model_info(model)
  expect_identical(.report_model_response(model, info), "estimate")

  fallback <- insight::find_response(model)
  for (response in list(NULL, 1L, character(), "", NA_character_, c("a", "b"))) {
    model$formula$resp <- response
    expect_identical(.report_model_response(model, info), fallback)
  }
})

test_that("report.lm - lm intercept-only", {
  data(sleep)
  d <- datawizard::data_modify(sleep, group = as.integer(group) - 1L)
  d_wide <- datawizard::data_to_wide(
    d,
    names_from = "group",
    values_from = "extra",
    names_prefix = "group"
  )

  model_io <- lm(d_wide$group0 - d_wide$group1 ~ 1)
  out <- suppressWarnings(report(model_io))
  expect_snapshot(variant = "windows", out)

  models <- list(
    lm(group0 - group1 ~ 1, data = d_wide),
    with(d_wide, lm(group0 - group1 ~ 1))
  )
  for (model in models) {
    result <- report(model)
    expect_match(
      as.character(result),
      "The model's intercept is at",
      fixed = TRUE
    )
    expect_no_match(
      as.character(result),
      "Standardized parameters|Within this model:"
    )
    expect_null(attr(as.report_table(result), "effsize", exact = TRUE))
    expect_match(
      as.character(report_info(model)),
      "Wald t-distribution approximation",
      fixed = TRUE
    )
  }

  subclass <- structure(models[[1L]], class = c("derived_lm", "lm"))
  result <- report(subclass)
  table <- as.report_table(result)
  expect_identical(
    table$Coefficient[which(table$Parameter == "(Intercept)")],
    unname(coef(subclass))
  )
  expect_no_match(
    as.character(result),
    "Standardized parameters|Within this model:"
  )
  expect_null(attr(table, "effsize", exact = TRUE))

  expect_match(
    as.character(report(lm(extra ~ 1, data = sleep))),
    "Standardized parameters were obtained",
    fixed = TRUE
  )
  expect_match(
    as.character(report(models[[1L]], effectsize_method = "basic")),
    "Parameters were scaled",
    fixed = TRUE
  )
})

test_that("report.lm - geeglm", {
  skip_if_not_installed("geepack")
  data(dietox, package = "geepack")
  model <- suppressWarnings(geepack::geeglm(
    Weight ~ Time,
    data = dietox,
    id = Pig,
    family = gaussian,
    corstr = "ar1"
  ))
  r <- report(model)
  expect_s3_class(r, "report")
  txt <- paste(as.character(r), collapse = " ")
  expect_match(
    txt,
    "estimated using generalized estimating equations",
    fixed = TRUE
  )
  expect_false(grepl("estimated using ML", txt, fixed = TRUE))
  expect_match(txt, "clustering within Pig", fixed = TRUE)
  expect_match(txt, "working correlation structure: ar1", fixed = TRUE)
  expect_false(grepl("mixed", txt, fixed = TRUE))
})

test_that("report_statistics labels exponentiated coefficients (#182)", {
  m <- glm(vs ~ mpg, data = mtcars, family = "binomial")
  out <- as.character(report_statistics(m, exponentiate = TRUE))
  expect_true(all(startsWith(out, "OR = ")))
  expect_true(all(grepl("Std. OR = ", out, fixed = TRUE)))
  expect_false(any(grepl("beta", out, fixed = TRUE)))
  expect_true(all(startsWith(as.character(report_statistics(m)), "beta = ")))

  m <- glm(carb ~ mpg, data = mtcars, family = "poisson")
  out <- as.character(report_statistics(m, exponentiate = TRUE))
  expect_true(all(startsWith(out, "IRR = ")))
  expect_true(all(grepl("Std. IRR = ", out, fixed = TRUE)))

  # exponentiated coefficients are no risk ratios with a cloglog link
  m <- glm(vs ~ mpg, data = mtcars, family = binomial(link = "cloglog"))
  out <- as.character(report_statistics(m, exponentiate = TRUE))
  expect_true(all(startsWith(out, "beta = ")))
})

test_that("report_statistics labels only conditional components (#182)", {
  skip_if_not_installed("glmmTMB")
  m <- glmmTMB::glmmTMB(
    count ~ mined,
    ziformula = ~mined,
    family = poisson(),
    data = glmmTMB::Salamanders
  )
  out <- report_statistics(m, exponentiate = TRUE)
  component <- attributes(out)$table$Component
  out <- as.character(out)
  expect_true(all(startsWith(out[component == "conditional"], "IRR = ")))
  expect_true(all(startsWith(out[component == "zero_inflated"], "beta = ")))
})

test_that("report.lm - exponentiated estimates use 1 as null value", {
  directions <- function(model, ...) {
    out <- as.character(report_parameters(model, ...))
    out <- strsplit(out, "\n", fixed = TRUE)[[1]]
    regmatches(out, regexpr("(positive|negative)", out))
  }
  m <- glm(am ~ wt + hp, data = mtcars, family = binomial)
  # (Intercept), wt and hp, as on the log-odds scale
  expect_identical(directions(m), c("positive", "negative", "positive"))
  expect_identical(directions(m, exponentiate = TRUE), directions(m))
  expect_identical(directions(m, exponentiate = "nongaussian"), directions(m))

  # effect sizes are interpreted on the log scale
  interpretation <- function(model, ...) {
    attributes(report_effectsize(model, ...))$interpretation
  }
  expect_identical(
    interpretation(m, exponentiate = TRUE),
    interpretation(m)
  )
  m_count <- glm(carb ~ wt, data = mtcars, family = poisson)
  expect_identical(
    interpretation(m_count, exponentiate = "nongaussian"),
    interpretation(m_count)
  )

  # dispersion parameters are not exponentiated
  skip_if_not_installed("glmmTMB")
  set.seed(1)
  d <- data.frame(x = rnorm(200))
  d$y <- rnbinom(200, mu = exp(1 - 0.3 * d$x), size = exp(0.5 + 0.5 * d$x))
  m <- glmmTMB::glmmTMB(
    y ~ x,
    dispformula = ~x,
    data = d,
    family = glmmTMB::nbinom2()
  )
  expect_identical(directions(m, exponentiate = TRUE), directions(m))
  expect_identical(interpretation(m, exponentiate = TRUE), interpretation(m))
})
