skip_if_not_installed("BayesFactor")
skip_on_cran() # BayesFactor tests can be computationally intensive

test_that("report.BFBayesFactor - t-test", {
  # Test BFBayesFactor objects from BayesFactor package
  set.seed(123)
  rez <- BayesFactor::ttestBF(iris$Sepal.Width, iris$Sepal.Length)

  r <- report(rez)
  expect_type(r, "character")
  expect_true(nzchar(r))
  expect_true(grepl("There is", r, fixed = TRUE))

  # Test report_statistics
  stats <- report_statistics(rez)
  expect_type(stats, "character")
  expect_true(grepl("BF", stats, fixed = TRUE))
})

test_that("report.BFBayesFactor - correlation", {
  skip_if_not_installed("BayesFactor")

  set.seed(123)
  rez <- BayesFactor::correlationBF(iris$Sepal.Width, iris$Sepal.Length)

  r <- report(rez)
  expect_type(r, "character")
  expect_true(nzchar(r))
  expect_true(grepl("There is", r, fixed = TRUE))

  # Test report_statistics
  stats <- report_statistics(rez)
  expect_type(stats, "character")
  expect_true(grepl("BF", stats, fixed = TRUE))
})

test_that("report.BFBayesFactor - custom hypotheses names", {
  skip_if_not_installed("BayesFactor")

  set.seed(123)
  rez <- BayesFactor::ttestBF(iris$Sepal.Width, iris$Sepal.Length)

  r <- report(rez, h0 = "the null hypothesis", h1 = "the alternative")
  expect_type(r, "character")
  expect_true(
    grepl("the null hypothesis", r, fixed = TRUE) ||
      grepl("the alternative", r, fixed = TRUE)
  )
})

test_that("report.BFBayesFactor - linear models (#410)", {
  set.seed(123)
  d <- data.frame(
    y = rnorm(20),
    cond = factor(rep(c("a", "b"), 10)),
    id = factor(rep(1:10, each = 2))
  )
  rez <- BayesFactor::anovaBF(y ~ cond + id, data = d, whichRandom = "id", progress = FALSE)
  r <- expect_no_error(report(rez))
  expect_match(r, "evidence", fixed = TRUE)
  expect_match(r, "cond + id model", fixed = TRUE)

  rez <- BayesFactor::lmBF(y ~ cond, data = d, progress = FALSE)
  r <- expect_no_error(report(rez))
  expect_match(r, "evidence", fixed = TRUE)
  expect_match(r, "cond model", fixed = TRUE)
})

test_that("report.BFBayesFactor - one-sample t-tests keep hypothesis labels", {
  rez <- BayesFactor::ttestBF(mtcars$mpg, mu = 20)
  result <- report(rez, h0 = "baseline mean", h1 = "alternative mean")
  expect_match(result, "There is", fixed = TRUE)
  expect_match(result, "baseline mean", fixed = TRUE)
  expect_match(result, "alternative mean", fixed = TRUE)
})
