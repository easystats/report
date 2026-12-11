test_that("report_interpret_p = FALSE removes the significance wording (#73)", {
  withr::local_options(report_interpret_p = FALSE)

  model <- lm(mpg ~ wt, data = mtcars)
  txt <- as.character(report_text(model))
  expect_no_match(txt, "significan", fixed = TRUE)
  expect_match(
    txt,
    "The effect of wt is negative (beta = -5.34, 95% CI [-6.49, -4.20], t(30) = -9.56, p < .001",
    fixed = TRUE
  )
  expect_match(
    as.character(report_performance(model)),
    "The model explains a substantial proportion of variance (R2 = 0.75",
    fixed = TRUE
  )

  txt <- as.character(report_text(t.test(mpg ~ am, data = mtcars)))
  expect_no_match(txt, "significan", fixed = TRUE)
  expect_match(txt, "suggests that the effect is negative and large (", fixed = TRUE)

  txt <- as.character(report_text(cor.test(mtcars$mpg, mtcars$wt)))
  expect_no_match(txt, "significan", fixed = TRUE)
  expect_match(txt, "is negative and very large (r = -0.87", fixed = TRUE)

  txt <- suppressWarnings(as.character(report_text(
    chisq.test(table(mtcars$cyl, mtcars$am))
  )))
  expect_no_match(txt, "significan", fixed = TRUE)
  expect_match(txt, "the effect is very large (chi2 = 8.74, p = 0.013", fixed = TRUE)

  txt <- as.character(report_text(aov(mpg ~ factor(cyl), data = mtcars)))
  expect_no_match(txt, "significan", fixed = TRUE)
  expect_match(txt, "is large (F(2, 29) = 39.70, p < .001", fixed = TRUE)
})

test_that("the significance wording is the default (#73)", {
  expect_match(
    as.character(report_text(lm(mpg ~ wt, data = mtcars))),
    "is statistically significant and negative",
    fixed = TRUE
  )
  expect_match(
    as.character(report_text(cor.test(mtcars$mpg, mtcars$wt))),
    "is negative, statistically significant, and very large",
    fixed = TRUE
  )
})

test_that("report_interpret_p = FALSE works for lavaan performance (#73)", {
  skip_if_not_installed("lavaan")
  model <- suppressWarnings(lavaan::sem(
    "ind60 =~ x1 + x2 + x3
     dem60 =~ y1 + y2 + y3
     dem60 ~ ind60",
    data = lavaan::PoliticalDemocracy
  ))
  expect_match(
    as.character(suppressWarnings(report_performance(model))),
    "different from a baseline model",
    fixed = TRUE
  )
  withr::local_options(report_interpret_p = FALSE)
  txt <- as.character(suppressWarnings(report_performance(model)))
  expect_no_match(txt, "significantly", fixed = TRUE)
  expect_match(txt, "The model was compared with a baseline model (Chi2(", fixed = TRUE)
})

test_that("report_interpret_p = FALSE works for Friedman tests (#73)", {
  wb <<- aggregate(
    warpbreaks$breaks,
    by = list(w = warpbreaks$wool, t = warpbreaks$tension),
    FUN = mean
  )
  x <- friedman.test(wb$x, wb$w, wb$t)
  txt <- function() as.character(suppressWarnings(report_text(x)))
  expect_match(txt(), "statistically ", fixed = TRUE)
  withr::local_options(report_interpret_p = FALSE)
  expect_no_match(txt(), "significan", fixed = TRUE)
  expect_match(txt(), "suggests that the effect is in ", fixed = TRUE)
})
