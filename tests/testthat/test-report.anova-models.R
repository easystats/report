test_that("report.anova works for model comparisons of lm (#53)", {
  m0 <- lm(mpg ~ wt, mtcars)
  m1 <- lm(mpg ~ wt + hp, mtcars)
  m2 <- lm(mpg ~ wt * hp, mtcars)
  a <- anova(m0, m1, m2)
  txt <- as.character(report(a))

  expect_match(txt, "model comparison", fixed = TRUE)
  # F tests use the residual df of the largest model (28)
  expect_match(txt, "Model 2 and the previous model is statistically significant (F(1, 28) = 17.97, p < .001)", fixed = TRUE)
  expect_match(txt, "F(1, 28) = 14.09", fixed = TRUE)
  tab <- as.data.frame(report_table(a))
  expect_equal(tab$Value, a$F[2:3], tolerance = 1e-8)
  expect_equal(tab$p, a[["Pr(>F)"]][2:3], tolerance = 1e-8)
  expect_identical(tab$df_error, c(28, 28))

  statistics <- report_statistics(a)
  expect_length(statistics, nrow(tab))
  expect_identical(as.vector(statistics)[1L], "F(1, 28) = 17.97, p < .001")

  provided <- report_table(a)
  provided$Value[1L] <- 99
  statistics <- report_statistics(a, table = provided)
  expect_identical(attr(statistics, "table"), provided)
  expect_identical(as.vector(statistics)[1L], sprintf("F(1, 28) = %s, p < .001", insight::format_value(99)))

  # with test = "Chisq", the statistic is the sum of squares divided by the
  # residual variance of the largest model, which reproduces the p-values
  a_chi <- anova(m0, m1, m2, test = "Chisq")
  tab_chi <- as.data.frame(report_table(a_chi))
  chi2 <- a_chi[["Sum of Sq"]][2:3] / (a_chi$RSS[3] / a_chi$Res.Df[3])
  expect_equal(tab_chi$Value, chi2, tolerance = 1e-10)
  expect_equal(
    stats::pchisq(tab_chi$Value, 1, lower.tail = FALSE),
    a_chi[["Pr(>Chi)"]][2:3],
    tolerance = 1e-10
  )
})

test_that("report.anova works for glm model comparisons and deviance (#53)", {
  g0 <- glm(vs ~ 1, binomial, mtcars)
  g1 <- glm(vs ~ disp, binomial, mtcars)
  expected <- insight::format_value(g0$deviance - g1$deviance)

  a <- anova(g0, g1, test = "Chisq")
  txt <- as.character(report(a))
  expect_match(txt, sprintf("chi2(1) = %s, p < .001", expected), fixed = TRUE)

  a_seq <- anova(g1, test = "Chisq")
  txt <- as.character(report(a_seq))
  expect_match(txt, "analysis of deviance", fixed = TRUE)
  expect_match(txt, "effect of disp", fixed = TRUE)
  expect_match(txt, sprintf("chi2(1) = %s", expected), fixed = TRUE)

  # F test of a model with unknown dispersion
  a_f <- suppressWarnings(anova(g1, test = "F"))
  txt <- as.character(report(a_f))
  expect_match(txt, "F(1, 30) = 21.16", fixed = TRUE)
})

test_that("report.anova works for anova() of lmer models (#53)", {
  skip_if_not_installed("lme4")
  m <- lme4::lmer(Sepal.Length ~ Petal.Length + (1 | Species), iris)
  a <- anova(m)
  txt <- as.character(report(a))
  expect_match(txt, sprintf("F = %s", insight::format_value(a[["F value"]])), fixed = TRUE)
  expect_match(txt, "not available", fixed = TRUE)

  skip_if_not_installed("lmerTest")
  m <- lmerTest::lmer(Sepal.Length ~ Petal.Length + (1 | Species), iris)
  a <- anova(m)
  txt <- as.character(report(a))
  expect_match(
    txt,
    sprintf(
      "F(1, %s) = %s, p < .001",
      insight::format_value(a$DenDF),
      insight::format_value(a[["F value"]])
    ),
    fixed = TRUE
  )
})

test_that("report.anova works for car::leveneTest() (#53, #257)", {
  skip_if_not_installed("car")
  lt <- car::leveneTest(mpg ~ factor(cyl), mtcars)
  txt <- as.character(report(lt))
  expect_match(
    txt,
    "Levene's test for homogeneity of variance (center = median) is statistically significant",
    fixed = TRUE
  )
  # values of the table: F(2, 29) = 5.51, p = 0.009
  expect_match(
    txt,
    sprintf(
      "F(%s, %s) = %s, p = %s",
      lt$Df[1],
      lt$Df[2],
      insight::format_value(lt[["F value"]][1]),
      insight::format_value(lt[["Pr(>F)"]][1], digits = 3)
    ),
    fixed = TRUE
  )
  tab <- as.data.frame(report_table(lt))
  expect_equal(tab$Value, lt[["F value"]][1], tolerance = 1e-8)
  expect_identical(tab$df_error, 29L)
})

test_that("report.anova derives chi2 from the p-value for estimated dispersion (#53)", {
  # gaussian glm: anova() scales the deviance by the estimated dispersion, so
  # the p-value does not match the deviance and the statistic is taken from p
  g <- glm(mpg ~ wt, gaussian, mtcars)
  a <- anova(g, test = "Chisq")
  tab <- as.data.frame(report_table(a))
  expect_equal(
    tab$Value,
    stats::qchisq(a[["Pr(>Chi)"]][2], 1, lower.tail = FALSE),
    tolerance = 1e-10
  )
  expect_false(isTRUE(all.equal(tab$Value, a$Deviance[2])))
  expect_equal(tab$p, a[["Pr(>Chi)"]][2], tolerance = 1e-8)
  expect_match(
    as.character(report(a)),
    sprintf("chi2(1) = %s", insight::format_value(tab$Value)),
    fixed = TRUE
  )
})

test_that("report_text.anova reuses the table of report() (#53)", {
  a <- anova(lm(mpg ~ wt, mtcars), lm(mpg ~ wt + hp, mtcars))
  tab <- report_table(a)
  expect_identical(
    as.character(report_text(a, table = tab)),
    as.character(report_text(a))
  )
  # the table is used for the text
  tab2 <- tab
  tab2$Value <- 123.45
  expect_match(as.character(report_text(a, table = tab2)), "123.45", fixed = TRUE)
})
