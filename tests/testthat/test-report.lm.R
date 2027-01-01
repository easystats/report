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

test_that(".estimate_label() ignores a Component column that is all NA (#182)", {
  expect_identical(
    report:::.estimate_label("Odds Ratio", "logit", c(NA_character_, NA_character_)),
    c("OR", "OR")
  )
  expect_identical(
    report:::.estimate_label("Risk Ratio", "log", c(NA_character_, NA_character_)),
    c("RR", "RR")
  )
  expect_identical(
    report:::.estimate_label("IRR", "log", c(NA_character_, NA_character_)),
    c("IRR", "IRR")
  )
  expect_identical(
    report:::.estimate_label("IRR", "log", c("conditional", "zero_inflated", NA)),
    c("IRR", "beta", "beta")
  )
  expect_identical(
    report:::.estimate_label("Odds Ratio", "probit", c(NA_character_, NA_character_)),
    c("beta", "beta")
  )
  expect_identical(
    report:::.estimate_label("Odds Ratio", "logit", character(0)),
    character(0)
  )
})

test_that("report_statistics labels odds ratios with only missing components (#182)", {
  model <- glm(vs ~ wt, data = mtcars, family = binomial())
  table <- report_table(model, exponentiate = TRUE)
  table$Component <- NA_character_

  result <- as.character(report_statistics(model, table = table, exponentiate = TRUE))
  expect_length(result, length(stats::coef(model)))
  expect_true(all(startsWith(result, "OR = ")))
  expect_true(all(grepl("Std. OR = ", result, fixed = TRUE)))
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

test_that("report() describes standardization for Poisson GLMs (#403)", {
  set.seed(123)
  d <- data.frame(
    y = rpois(100, 3),
    w = factor(sample(c("a", "b", "c"), 100, TRUE)),
    x = rnorm(100)
  )
  m <- glm(y ~ w + x, data = d, family = "poisson")
  for (method in c("basic", "smart", "posthoc")) {
    txt <- as.character(report(m, effectsize_method = method))
    expect_match(txt, "The response was not standardized.", fixed = TRUE)
    expect_no_match(txt, "of the response variable", fixed = TRUE)
  }
  # Gaussian models keep the description of the response.
  txt_lm <- as.character(report(lm(mpg ~ wt, mtcars), effectsize_method = "basic"))
  expect_match(txt_lm, "of the response variable", fixed = TRUE)
  m_gauss <- glm(mpg ~ wt, data = mtcars, family = gaussian())
  txt_gauss <- as.character(report(m_gauss, effectsize_method = "basic"))
  expect_match(txt_gauss, "of the response variable", fixed = TRUE)
  expect_no_match(txt_gauss, "The response was not standardized.", fixed = TRUE)
})

test_that("ci = NULL omits confidence intervals (easystats/easystats#328)", {
  model <- lm(mpg ~ wt, data = mtcars)
  tab <- report_table(model, ci = NULL)
  expect_false(any(grepl("CI", names(tab), fixed = TRUE)))
  expect_true("Std_Coefficient" %in% names(tab))

  txt <- as.character(report(model, ci = NULL))
  expect_false(grepl("CI", sub("Std\\. beta.*", "", txt), fixed = TRUE))
  expect_match(txt, "beta = ", fixed = TRUE)
  expect_match(txt, "t(30) = ", fixed = TRUE)
  expect_match(
    txt,
    "P-values were computed using a Wald t-distribution",
    fixed = TRUE
  )

  model <- glm(vs ~ disp, data = mtcars, family = "binomial")
  txt <- as.character(report(model, ci = NULL))
  expect_false(grepl("95% CI", txt, fixed = TRUE))
  expect_match(txt, "P-values were computed", fixed = TRUE)

  # default is unchanged
  expect_match(
    as.character(report(lm(mpg ~ wt, data = mtcars))),
    "95% CI [-6.49, -4.20]",
    fixed = TRUE
  )
})

test_that("report.lm writes 'not statistically significant' (#158)", {
  d <- data.frame(x = 1:10, y = rep(c(1, 2), 5))
  r <- as.character(report(lm(y ~ x, data = d)))
  expect_match(r, "is not statistically significant and", fixed = TRUE)
  expect_no_match(r, "non-significant", fixed = TRUE)
})
