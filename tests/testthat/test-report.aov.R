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

test_that("report.afex_aov", {
  skip_if_not_installed("afex")
  skip_on_cran()
  data(obk.long, package = "afex")
  # F and sphericity-corrected df match the ANOVA table that afex prints
  expect_afex_table <- function(model, correction) {
    r <- suppressMessages(report(model))
    expect_s3_class(r, "report")
    an <- as.data.frame(model$anova_table)
    txt <- paste(as.character(r), collapse = " ")
    expect_match(txt, paste0("ANOVA with ", correction), fixed = TRUE)
    expect_match(txt, "main effect of phase is statistically significant", fixed = TRUE)
    for (i in seq_len(nrow(an))) {
      expect_match(
        txt,
        paste0(
          "F(",
          insight::format_value(an[["num Df"]][i]),
          ", ",
          insight::format_value(an[["den Df"]][i]),
          ") = ",
          insight::format_value(an$F[i])
        ),
        fixed = TRUE
      )
    }
  }
  model <- suppressWarnings(suppressMessages(afex::aov_ez(
    "id",
    "value",
    obk.long,
    between = "treatment",
    within = "phase"
  )))
  expect_afex_table(model, "Greenhouse-Geisser correction")

  model <- suppressWarnings(suppressMessages(afex::aov_ez(
    "id",
    "value",
    obk.long,
    between = "treatment",
    within = "phase",
    anova_table = list(correction = "HF")
  )))
  expect_afex_table(model, "Huynh-Feldt correction")

  model$anova_table <- NULL
  expect_error(report(model), "anova_table")
})

test_that("report.aov reports denominator df for lmerTest anova", {
  skip_if_not_installed("lmerTest")
  skip_if_not_installed("lme4")
  m <- lmerTest::lmer(Reaction ~ Days + (Days | Subject), data = lme4::sleepstudy)
  expect_match(
    as.character(report_statistics(anova(m))),
    "F(1, 17.00) = 45.85",
    fixed = TRUE
  )
})
