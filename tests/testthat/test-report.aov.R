test_that("report.aov", {
  model <- anova(lm(Sepal.Width ~ Species, data = iris))
  r1 <- report(model)
  expect_equal(
    c(
      ncol(as.report_table(r1, summary = TRUE)),
      nrow(as.report_table(r1, summary = TRUE))
    ),
    c(7, 2),
    ignore_attr = FALSE
  )
  expect_equal(
    as.report_table(r1, summary = TRUE)$Mean_Square[1],
    5.6724,
    tolerance = 0.01
  )

  model <- aov(Sepal.Width ~ Species, data = iris)
  r2 <- report(model)
  expect_equal(
    c(
      ncol(as.report_table(r2, summary = TRUE)),
      nrow(as.report_table(r2, summary = TRUE))
    ),
    c(7, 2),
    ignore_attr = FALSE
  )
  expect_equal(
    as.report_table(r2, summary = TRUE)$Mean_Square[1],
    5.6724,
    tolerance = 0.01
  )

  r3 <- report(model)
  expect_equal(
    c(
      ncol(as.report_table(r3, summary = TRUE)),
      nrow(as.report_table(r3, summary = TRUE))
    ),
    c(7, 2),
    ignore_attr = FALSE
  )
  expect_equal(
    sum(as.report_table(r3, summary = TRUE)$Mean_Square),
    5.787854,
    tolerance = 0.01
  )

  data <- iris
  data$Cat1 <- rep_len(c("X", "X", "Y"), nrow(data))
  data$Cat2 <- rep_len(c("A", "B"), nrow(data))

  model <- aov(Sepal.Length ~ Species * Cat1 * Cat2, data = data)
  r4 <- report(model)
  expect_equal(
    c(
      ncol(as.report_table(r4, summary = TRUE)),
      nrow(as.report_table(r4, summary = TRUE))
    ),
    c(7, 8),
    ignore_attr = FALSE
  )
  expect_equal(
    as.report_table(r4, summary = TRUE)$Mean_Square[1],
    31.6060,
    tolerance = 0.01
  )

  model <- aov(Sepal.Length ~ Species * Cat1 + Error(Cat2), data = data)
  r5 <- report(model, verbose = FALSE)
  expect_warning(report(model), "non-finite")
  expect_equal(
    c(
      ncol(as.report_table(r5, summary = TRUE)),
      nrow(as.report_table(r5, summary = TRUE))
    ),
    c(8, 5),
    ignore_attr = FALSE
  )
  expect_equal(
    as.report_table(r5, summary = TRUE)$Mean_Square[1],
    31.60607,
    tolerance = 0.01
  )

  # snapshot tests -----

  set.seed(123)
  expect_snapshot(
    variant = "windows",
    suppressWarnings(report(anova(lm(Sepal.Width ~ Species, data = iris))))
  )

  set.seed(123)
  expect_snapshot(
    variant = "windows",
    suppressWarnings(report(anova(lm(
      wt ~ as.factor(am) * as.factor(cyl),
      data = mtcars
    ))))
  )

  set.seed(123)
  expect_snapshot(
    variant = "windows",
    suppressWarnings(report(aov(wt ~ cyl + Error(gear), data = mtcars)))
  )
})

test_that("report.aov takes effect sizes from parameters and supports es_type (#108)", {
  model <- aov(Sepal.Length ~ Species * Petal.Width, data = iris)
  es <- effectsize::omega_squared(model, partial = FALSE)
  r <- report(model, es_type = "omega", partial = FALSE)
  tab <- as.data.frame(r)
  expect_equal(tab$Omega2[1:3], es$Omega2, tolerance = 1e-6)
  expect_match(as.character(r), "Omega2 =", fixed = TRUE)
  expect_no_match(as.character(r), "Epsilon2", fixed = TRUE)
  expect_match(
    as.character(report(model, es_type = "epsilon")),
    "Epsilon2 (partial) =",
    fixed = TRUE
  )
  # legacy `type` selects the effect size and is not passed on twice
  expect_match(
    as.character(report(model, type = "omega", partial = FALSE)),
    "Omega2 =",
    fixed = TRUE
  )
  model_strata <- aov(yield ~ N * P + Error(block), npk)
  expect_match(
    as.character(report(model_strata, type = "omega")),
    "Omega2",
    fixed = TRUE
  )
  # default output is unchanged
  expect_match(as.character(report(model)), "Eta2 (partial) =", fixed = TRUE)
})
