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

test_that("report.art", {
  skip_if_not_installed("ARTool")
  skip_on_cran()
  model <- ARTool::art(Sepal.Length ~ Species, data = iris)
  r <- report(model)
  expect_s3_class(r, "report")
  txt <- paste(as.character(r), collapse = " ")
  expect_match(txt, "ANOVA of aligned rank transformed data", fixed = TRUE)
  expect_match(txt, "main effect of Species is statistically significant", fixed = TRUE)
  expect_match(txt, "F(2, 147) = 136.85", fixed = TRUE)

  # models with Error() terms have numeric row names in anova.art()
  data(Higgins1990Table5, package = "ARTool")
  model <- ARTool::art(
    DryMatter ~ Moisture * Fertilizer + Error(Tray),
    data = Higgins1990Table5
  )
  txt <- as.character(report(model))
  expect_match(txt, "main effect of Moisture", fixed = TRUE)
  expect_match(txt, "F(3, 8) = 23.83", fixed = TRUE)
  expect_match(txt, "F(9, 24) = 5.12", fixed = TRUE)

  # a term that varies between and within subjects is tested in two strata
  set.seed(1)
  dat <- data.frame(S = factor(rep(1:12, each = 2)))
  dat$X <- factor(ifelse(
    as.integer(dat$S) <= 6,
    rep(c("a", "b"), 12),
    rep(c("a", "a", "b", "b", "a", "a"), 2)
  ))
  dat$Y <- rnorm(24) + (dat$X == "b")
  model <- ARTool::art(Y ~ X + Error(S), data = dat)
  an <- stats::anova(model)
  txt <- as.character(report(model))
  # each stratum keeps its own residual df and F value
  expect_match(
    txt,
    paste0(
      "main effect of X \\(S stratum\\) [^(]+\\(F\\(1, 10\\) = ",
      insight::format_value(an[["F value"]][1])
    )
  )
  expect_match(
    txt,
    paste0(
      "main effect of X \\(Within stratum\\) [^(]+\\(F\\(1, 11\\) = ",
      insight::format_value(an[["F value"]][2])
    )
  )

  # anova(all.rows = TRUE) lists each term once per aligned response
  data(Higgins1990Table1, package = "ARTool")
  model <- ARTool::art(Response ~ Row * Column, data = Higgins1990Table1)
  an <- stats::anova(model, all.rows = TRUE)
  txt <- as.character(report(an))
  is_column <- an$Term == "Column" & an[["Aligned By"]] == "Column"
  expect_match(
    txt,
    paste0(
      "main effect of Column \\(aligned for Column\\) [^(]+\\(F\\(2, 27\\) = ",
      insight::format_value(an[["F value"]][is_column])
    )
  )
  expect_match(txt, "main effect of Row (aligned for Row by Column)", fixed = TRUE)
  expect_false(grepl("Column.1", txt, fixed = TRUE))
})

test_that("report.aov names the sums of squares type", {
  model <- lm(Sepal.Length ~ Species, data = iris)
  expect_match(as.character(report_model(aov(model))), "^Type I ANOVA")
  expect_match(as.character(report_model(anova(model))), "^Type I ANOVA")

  skip_if_not_installed("car")
  expect_match(
    as.character(report_model(car::Anova(model, type = 2))),
    "^Type II ANOVA"
  )
  expect_match(
    as.character(suppressMessages(report_model(car::Anova(model, type = 3)))),
    "^Type III ANOVA"
  )
})

test_that("report.aov names the contrast coding with include_contrasts", {
  withr::local_options(contrasts = c("contr.sum", "contr.poly"))
  d <- iris
  d$Cat1 <- rep(c("A", "B"), length.out = nrow(d))
  m <- aov(Sepal.Length ~ Species * Cat1, data = d)
  txt <- as.character(report(m, include_contrasts = TRUE))
  expect_match(txt, "contrasts: Species = contr.sum, Cat1 = contr.sum", fixed = TRUE)
  expect_no_match(as.character(report(m)), "contrasts:", fixed = TRUE)
  m2 <- aov(Sepal.Length ~ Species + Error(Cat1), data = d)
  expect_match(
    as.character(report_model(m2, include_contrasts = TRUE)),
    "contrasts: Species = contr.sum",
    fixed = TRUE
  )
})
