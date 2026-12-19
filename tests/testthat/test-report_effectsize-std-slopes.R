# Standardized slopes are labelled with r benchmarks for continuous
# predictors and d benchmarks for factor levels (#97, #204).

test_that("report_effectsize.lm labels slopes by predictor type", {
  d <- mtcars
  d$cyl <- factor(d$cyl)
  m <- lm(mpg ~ wt + cyl, data = d)
  r <- suppressWarnings(report_effectsize(m))
  s <- suppressWarnings(effectsize::effectsize(m, method = "refit"))
  est <- s$Std_Coefficient
  lab <- as.character(attributes(r)$interpretation)

  expect_identical(lab[1], "")
  expect_identical(
    lab[2],
    as.character(effectsize::interpret_r(est[2], rules = "funder2019"))
  )
  expect_identical(
    lab[3:4],
    as.character(effectsize::interpret_cohens_d(est[3:4], rules = "cohen1988"))
  )
  expect_true(startsWith(r[1], "(Std. beta"))
  expect_true(startsWith(r[2], paste0(lab[2], " (Std. beta")))
  expect_true(startsWith(r[3], paste0(lab[3], " (Std. beta")))

  txt <- attributes(r)$rules
  expect_match(txt, "Funder's (2019) recommendations for standardized slopes of continuous predictors", fixed = TRUE)
  expect_match(txt, "Cohen's (1988) recommendations for standardized slopes of factor levels", fixed = TRUE)
  expect_match(txt, "partial effect", fixed = TRUE)
  expect_match(txt, "correlations among the predictors", fixed = TRUE)
})

test_that("report_effectsize.lm leaves interactions and transformed terms unlabelled", {
  m <- lm(mpg ~ wt * hp + I(disp^2), data = mtcars)
  r <- suppressWarnings(report_effectsize(m))
  lab <- as.character(attributes(r)$interpretation)
  nm <- attributes(r)$table$Parameter
  expect_identical(nm, c("(Intercept)", "wt", "hp", "I(disp^2)", "wt:hp"))
  expect_identical(lab[nm %in% c("(Intercept)", "I(disp^2)", "wt:hp")], rep("", 3L))
  expect_true(all(nzchar(lab[nm %in% c("wt", "hp")])))
  expect_no_match(attributes(r)$rules, "Cohen")
})

test_that("report_effectsize.lm names only the rule set that is used", {
  m <- lm(mpg ~ wt + hp, data = mtcars)
  txt <- attributes(suppressWarnings(report_effectsize(m)))$rules
  expect_match(txt, "Funder's (2019)", fixed = TRUE)
  expect_no_match(txt, "Cohen's")
  expect_no_match(txt, "standardized slopes of factor levels")
})

test_that("report_effectsize.lm accepts custom rules for both predictor types", {
  d <- mtcars
  d$cyl <- factor(d$cyl)
  m <- lm(mpg ~ wt + cyl, data = d)
  r <- suppressWarnings(report_effectsize(m, rules = "cohen1988"))
  expect_match(
    attributes(r)$rules,
    "Cohen's (1988) recommendations for standardized slopes of continuous predictors and standardized slopes of factor levels",
    fixed = TRUE
  )
})

test_that("report_effectsize.merMod labels slopes by predictor type", {
  skip_if_not_installed("lme4")
  d <- mtcars
  d$cyl <- factor(d$cyl)
  m <- suppressMessages(suppressWarnings(
    lme4::lmer(mpg ~ wt + cyl + (1 | gear), data = d)
  ))
  r <- suppressMessages(suppressWarnings(report_effectsize(m)))
  lab <- as.character(attributes(r)$interpretation)
  expect_identical(lab[1], "")
  expect_true(all(nzchar(lab[2:4])))
  expect_match(attributes(r)$rules, "Funder's (2019)", fixed = TRUE)
  expect_match(attributes(r)$rules, "Cohen's (1988)", fixed = TRUE)
})

test_that("report_effectsize.glm labels slopes of non-logit models by predictor type", {
  d <- mtcars
  d$cyl <- factor(d$cyl)
  m <- glm(carb ~ wt + cyl, data = d, family = poisson())
  r <- suppressWarnings(report_effectsize(m))
  lab <- as.character(attributes(r)$interpretation)
  expect_identical(lab[1], "")
  expect_true(all(nzchar(lab[2:4])))
  expect_match(attributes(r)$rules, "Funder's (2019)", fixed = TRUE)
  expect_match(attributes(r)$rules, "Cohen's (1988)", fixed = TRUE)
})

test_that("report_effectsize.brmsfit labels slopes by predictor type", {
  skip_on_cran()
  skip_if_not_installed("curl")
  skip_if_not_installed("httr2")
  skip_if_offline()
  skip_if_not_installed("brms")
  m <- insight::download_model("brms_1")
  skip_if(is.null(m))
  r <- suppressWarnings(report_effectsize(m))
  lab <- as.character(attributes(r)$interpretation)
  expect_identical(lab[1], "")
  # intercept and sigma stay unlabelled
  expect_identical(!nzchar(lab, keepNA = TRUE), c(TRUE, FALSE, FALSE, TRUE))
  expect_match(attributes(r)$rules, "Funder's (2019)", fixed = TRUE)
  expect_match(attributes(r)$rules, "partial effect", fixed = TRUE)
})
