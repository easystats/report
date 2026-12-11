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

  # default output is unchanged
  expect_false(grepl("ICC", as.character(report(m)), fixed = TRUE))
  expect_false(grepl("ICC", as.character(report_performance(m)), fixed = TRUE))

  icc <- performance::icc(m)$ICC_adjusted
  r <- report(m, include_icc = TRUE)
  expect_match(as.character(r), "variance can be explained by the model's grouping structure", fixed = TRUE)
  expect_match(as.character(r), paste0("ICC = ", insight::format_value(icc)), fixed = TRUE)
  expect_match(as.character(summary(r)), "ICC = ", fixed = TRUE)
  expect_match(
    as.character(report_performance(m, include_icc = TRUE)),
    "ICC = ",
    fixed = TRUE
  )

  # ignored for models without random effects
  expect_identical(
    as.character(report(lm(mpg ~ wt, data = mtcars), include_icc = TRUE)),
    as.character(report(lm(mpg ~ wt, data = mtcars)))
  )
})
