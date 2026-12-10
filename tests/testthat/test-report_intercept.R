set.seed(123)
response <- rnorm(30)

data1 <- data.frame(
  y = response,
  f = factor(rep(c(1, 2, 3), 10)),
  stringsAsFactors = FALSE
)

data2 <- data.frame(
  y = response,
  f = factor(rep(c(1, 2, 3), 10)),
  stringsAsFactors = FALSE
)

data3 <- data.frame(
  y = response,
  f = factor(rep(c(1, 2, 3), 10)),
  stringsAsFactors = FALSE
)

contrasts(data1$f) <- cbind(c(1, 0, 0), c(0, 1, 0))
data2$f <- relevel(data2$f, 3)

# insight::get_data needs access to data in global environment
data1 <<- data1 # nolint
data2 <<- data2 # nolint
data3 <<- data3 # nolint

# contrasts, ref. level = category 3
m1 <- lm(y ~ f, data = data1)

# relevel, ref. level = category 3
m2 <- lm(y ~ f, data = data2)

# default ref. level = category 1
m3 <- lm(y ~ f, data = data3)

test_that("reflevel", {
  expect_identical(
    as.character(report_intercept(m1)),
    "The model's intercept, corresponding to f = 3, is at 0.07 (95% CI [-0.57, 0.71], t(27) = 0.23, p = 0.819)."
  )
  expect_identical(
    as.character(report_intercept(m2)),
    "The model's intercept, corresponding to f = 3, is at 0.07 (95% CI [-0.57, 0.71], t(27) = 0.23, p = 0.819)."
  )
  expect_identical(
    as.character(report_intercept(m3)),
    "The model's intercept, corresponding to f = 1, is at 0.17 (95% CI [-0.47, 0.81], t(27) = 0.55, p = 0.584)."
  )

  # Logical predictor
  on.exit(data("mtcars"), add = TRUE)

  mtcars$more_than_4_cyl <- as.logical(mtcars$cyl > 4)
  m4 <- lm(mpg ~ more_than_4_cyl, data = mtcars)
  expect_identical(
    as.character(report_intercept(m4)),
    paste0(
      "The model's intercept, corresponding to more_than_4_cyl = FALSE, is at 26.66 ",
      "(95% CI [24.41, 28.92], t(30) = 24.16, p < .001)."
    )
  )
})

test_that("reports omit the intercept for models without one", {
  model <- lm(mpg ~ 0 + wt, data = mtcars)
  out <- report(model)

  expect_null(report_intercept(model))
  expect_length(as.character(out), 1L)
  expect_length(as.character(summary(out)), 1L)
  expect_match(as.character(out), "Within this model", fixed = TRUE)
  expect_no_match(as.character(out), "model's intercept", fixed = TRUE)
  expect_no_match(as.character(summary(out)), "model's intercept", fixed = TRUE)
})

test_that("reports name a reference level only for a unique zero contrast row", {
  data <- mtcars
  data$cyl <- factor(data$cyl)

  # Sum coding has no reference level.
  contrasts(data$cyl) <- contr.sum(3L)
  model <- lm(mpg ~ cyl, data = data)
  text <- as.character(report_intercept(model))
  expect_match(text, "The model's intercept is at", fixed = TRUE)

  # A row that sums to zero can still have nonzero contrast coefficients.
  contrasts(data$cyl) <- rbind(c(1, -1), c(0, 0), c(1, 1))
  model <- lm(mpg ~ cyl, data = data)
  text <- as.character(report_intercept(model))
  expect_length(text, 1L)
  expect_match(text, "corresponding to cyl = 6", fixed = TRUE)
})

test_that("an ambiguous fitted factor does not hide other intercept references", {
  data <- transform(mtcars, gear = factor(gear), cyl = factor(cyl))
  model <- lm(
    mpg ~ gear + cyl + wt,
    data = data,
    contrasts = list(cyl = contr.sum)
  )
  text <- as.character(report_intercept(model))

  expect_match(text, "corresponding to gear = 3 and wt = 0", fixed = TRUE)
  expect_no_match(text, "cyl =", fixed = TRUE)
})

test_that("variables converted to factors in the formula name a reference level", {
  text <- as.character(report_intercept(lm(mpg ~ as.factor(cyl), data = mtcars)))
  expect_match(text, "corresponding to cyl = 4", fixed = TRUE)

  text <- as.character(report_intercept(lm(mpg ~ factor(cyl) + wt, data = mtcars)))
  expect_match(text, "corresponding to cyl = 4 and wt = 0", fixed = TRUE)

  # Sum coding has no reference level.
  model <- lm(
    mpg ~ factor(cyl),
    data = mtcars,
    contrasts = list(`factor(cyl)` = contr.sum)
  )
  text <- as.character(report_intercept(model))
  expect_no_match(text, "cyl =", fixed = TRUE)
})

test_that("a contrast matrix that does not match the factor names no reference level", {
  # Dimensions of the contrast do not match the three levels of `cyl`.
  expect_identical(
    report:::.find_reference_level(factor(mtcars$cyl), matrix(0, 2, 2)),
    integer(0)
  )
})
