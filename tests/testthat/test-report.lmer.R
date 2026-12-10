skip_if_not_installed("lme4")
skip_on_cran() # lme4 mixed-effects models can be computationally intensive

test_that("report-lmer", {
  # parameters shows a hint about `ci_method` once per session, so the
  # snapshot would depend on the order of the tests
  old_opts <- options(.suggest_satterthwaite_for_lmerMod = FALSE)
  on.exit(options(old_opts), add = TRUE)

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
