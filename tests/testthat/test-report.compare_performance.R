skip_if_not_installed("performance")
library(performance)

test_that("report.compare_performance", {
  # Create test models
  m1 <- lm(Sepal.Length ~ Petal.Length * Species, data = iris)
  m2 <- lm(Sepal.Length ~ Petal.Length + Species, data = iris)
  m3 <- lm(Sepal.Length ~ Petal.Length, data = iris)

  x <- performance::compare_performance(m1, m2, m3)

  # Test main report function
  r <- report(x)
  expect_s3_class(r, "report")
  expect_s3_class(summary(r), "character")
  expect_s3_class(as.data.frame(r), c("report_table", "data.frame"))

  # Test report_table
  rt <- report_table(x)
  expect_s3_class(rt, c("report_table", "data.frame"))
  expect_identical(nrow(rt), 3L)

  # Test report_statistics
  rs <- report_statistics(x)
  expect_s3_class(rs, "character")
  expect_gt(nchar(rs[[1]]), 0)

  # Test report_parameters
  rp <- report_parameters(x)
  expect_s3_class(rp, "character")
  expect_gt(nchar(rp[[1]]), 0)

  # Test report_text
  rt <- report_text(x)
  expect_s3_class(rt, c("report_text", "character"))
  expect_gt(nchar(rt), 0)
  expect_true(grepl("compared", rt, fixed = TRUE))
})

test_that("report.compare_performance names models and ranks them", {
  m1 <- lm(mpg ~ wt, data = mtcars)
  m2 <- lm(mpg ~ wt + hp, data = mtcars)
  m3 <- lm(mpg ~ wt * hp + qsec, data = mtcars)

  # without ranking, the models are listed with their names
  x <- performance::compare_performance(m1, m2, m3)
  txt <- as.character(report_text(x))
  expect_match(txt, "^We compared three models; m1 \\(R2 = 0\\.75")
  expect_match(txt, "m2 \\(R2")
  expect_match(txt, "m3 \\(R2")
  expect_no_match(txt, "best performance", fixed = TRUE)
  expect_match(as.character(report_parameters(x))[[1]], "m2 \\(R2")

  # with ranking, the best model, the number of indices and differences
  x <- performance::compare_performance(m1, m2, m3, rank = TRUE)
  txt <- as.character(report_text(x))
  expect_match(txt, "^We compared three models\\. m3 \\(R2 = 0\\.89")
  expect_match(
    txt,
    "m3 \\(.*performance score = 1\\.00\\) presented the best performance \\(according to 7/7 indices\\), followed by m2 \\(d_R2 = -0\\.07",
    perl = TRUE
  )
  expect_match(txt, "and m1 \\(d_R2 = -0\\.14")
  expect_match(txt, "performance score = 0\\.29")
  short <- as.character(summary(report_text(x)))
  expect_match(
    short,
    "^We compared three models\\. m3 \\(adj\\. R2 = 0\\.88, BIC weight = 0\\.98"
  )
  expect_match(short, "followed by m2 \\(d_adj\\. R2 = -0\\.06")

  # ranking does not depend on the row order
  x_shuffled <- x[c(3, 1, 2), ]
  expect_identical(
    as.character(report_text(x_shuffled)),
    as.character(report_text(x))
  )

  # the best model is not best on all indices
  x$RMSE[1] <- 5
  txt <- as.character(report_text(x))
  expect_match(txt, "according to 6/7 indices", fixed = TRUE)

  # table and parameters
  expect_identical(report_table(x)$Name, c("m3", "m2", "m1"))
  expect_match(as.character(report_parameters(x))[[1]], "m3 \\(")
  expect_s3_class(report(x), "report")
})

test_that("report.compare_performance with a single ranked metric", {
  m1 <- lm(mpg ~ wt, data = mtcars)
  m2 <- lm(mpg ~ wt + hp, data = mtcars)
  x <- performance::compare_performance(
    m1,
    m2,
    rank = TRUE,
    metrics = "AIC"
  )
  expect_match(
    as.character(report_text(x)),
    "m2 (AIC weight = 0.99, performance score = 1.00) presented the best performance (according to 1/1 indices), followed by m1 (d_AIC weight = -0.98",
    fixed = TRUE
  )
})
