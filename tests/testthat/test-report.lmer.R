skip_if_not_installed("lme4")
skip_on_cran() # lme4 mixed-effects models can be computationally intensive

test_that("report-lmer", {
  df <- lme4::sleepstudy
  set.seed(123)
  df$mygrp <- sample.int(5, size = 180, replace = TRUE)
  df$mysubgrp <- NA
  for (i in 1:5) {
    filter_group <- df$mygrp == i
    df$mysubgrp[filter_group] <-
      sample.int(30, size = sum(filter_group), replace = TRUE)
  }

  set.seed(123)
  m1 <- lme4::lmer(Reaction ~ Days + (1 + Days | Subject), data = df)

  set.seed(123)
  m2 <- lme4::lmer(
    Reaction ~ Days + (1 | mygrp / mysubgrp) + (1 | Subject),
    data = df
  )

  expect_snapshot(variant = "windows", report(m1))

  expect_snapshot(variant = "windows", report(m2))
})

test_that("report-lmer include_icc", {
  m <- lme4::lmer(Reaction ~ Days + (1 | Subject), data = lme4::sleepstudy)

  expect_no_match(as.character(report(m)), "ICC", fixed = TRUE)
  expect_no_match(as.character(report_performance(m)), "ICC", fixed = TRUE)

  icc <- performance::icc(m)$ICC_adjusted
  sentence <- paste0(
    insight::format_value(icc * 100, digits = 0),
    "% of the variance can be explained by the model's grouping structure ",
    "(random effects; ICC = ",
    insight::format_value(icc),
    ")"
  )
  r <- report(m, include_icc = TRUE)
  expect_match(as.character(r), sentence, fixed = TRUE)
  expect_match(as.character(summary(r)), sentence, fixed = TRUE)
  expect_match(as.character(report_text(m, include_icc = TRUE)), sentence, fixed = TRUE)
  expect_match(
    as.character(report_performance(m, include_icc = TRUE)),
    sentence,
    fixed = TRUE
  )

  # intercept-only models have no R2, but an ICC
  null_model <- lme4::lmer(Reaction ~ 1 + (1 | Subject), data = lme4::sleepstudy)
  expect_identical(as.character(report_performance(null_model)), "")
  expect_match(
    as.character(report(null_model, include_icc = TRUE)),
    paste0("ICC = ", insight::format_value(performance::icc(null_model)$ICC_adjusted), ")"),
    fixed = TRUE
  )

  ordinary <- lm(mpg ~ wt, data = mtcars)
  expect_identical(
    as.character(report(ordinary, include_icc = TRUE)),
    as.character(report(ordinary))
  )
})

test_that("report_performance keeps its text when adjusted ICC is unavailable", {
  model <- lme4::lmer(Reaction ~ Days + (1 | Subject), data = lme4::sleepstudy)
  table <- report_table(model)
  expected <- report_performance(model, table = table)
  local_mocked_bindings(
    icc = function(...) {
      if (inherits(result, "error")) {
        stop(result)
      }
      result
    },
    .package = "performance"
  )

  for (result in list(
    simpleError("ICC unavailable"),
    NULL,
    list(ICC_unadjusted = 0.2),
    list(ICC_adjusted = numeric()),
    list(ICC_adjusted = NA_real_)
  )) {
    expect_identical(report_performance(model, table = table, include_icc = TRUE), expected)
  }

  result <- list(ICC_adjusted = 0.03)
  expect_match(
    as.character(report_performance(model, table = table, include_icc = TRUE)),
    "The ICC is low, indicating little variation in the outcome between the groups",
    fixed = TRUE
  )
})

test_that("ICC text respects sentence punctuation", {
  sentence <- "ICC sentence"
  expect_identical(.append_icc_sentence("", sentence), sentence)
  expect_identical(.append_icc_sentence("Model fit", sentence), "Model fit. ICC sentence")
  expect_identical(.append_icc_sentence("Model fit.", sentence), "Model fit. ICC sentence")
  expect_identical(.append_icc_sentence("Model fit!", sentence), "Model fit! ICC sentence")
  expect_identical(.append_icc_sentence("Model fit? ", sentence), "Model fit? ICC sentence")
  expect_identical(.append_icc_sentence("Model fit.", ""), "Model fit.")
  expect_named(
    formals(report.lm),
    c("x", "include_effectsize", "effectsize_method", "...", "include_icc")
  )
})
