test_that("report.Arima (#413)", {
  m <- arima(lh, order = c(1, 0, 0))
  r <- as.character(report(m))
  expect_match(r, "We fitted an ARIMA(1,0,0) model to a time series of 48 observations", fixed = TRUE)
  expect_match(r, "The coefficient ar1 is statistically significant and positive", fixed = TRUE)
  expect_identical(report_table(m)$Parameter, names(stats::coef(m)))

  m <- arima(USAccDeaths, order = c(0, 1, 1), seasonal = list(order = c(0, 1, 1)))
  expect_match(as.character(report(m)), "ARIMA(0,1,1)(0,1,1)[12]", fixed = TRUE)
})

test_that("report.Arima states the estimation method", {
  m <- arima(lh, order = c(1, 0, 0))
  expect_match(as.character(report(m)), "conditional sum of squares followed by maximum likelihood", fixed = TRUE)
  m <- arima(lh, order = c(1, 0, 0), method = "ML")
  expect_match(as.character(report(m)), "(estimated using maximum likelihood)", fixed = TRUE)
  m <- arima(lh, order = c(1, 0, 0), method = "CSS")
  expect_match(as.character(report(m)), "(estimated using conditional sum of squares)", fixed = TRUE)
})

test_that("report.Arima works for forecast::Arima", {
  skip_if_not_installed("forecast")
  m <- forecast::Arima(lh, order = c(1, 0, 0))
  r <- as.character(report(m))
  expect_match(r, "We fitted an ARIMA(1,0,0) model to a time series of 48 observations", fixed = TRUE)
  expect_match(r, "The coefficient ar1 is", fixed = TRUE)
  expect_match(r, "t(45) = 4.94", fixed = TRUE)
})

test_that("report.Arima omits intervals when ci is NULL", {
  model <- arima(lh, order = c(1, 0, 0))
  text <- as.character(report_text(model, ci = NULL))
  expect_match(text, "The coefficient ar1", fixed = TRUE)
  expect_no_match(text, "CI", fixed = TRUE)
})

test_that("report.Arima describes the ML fallback when observations are missing", {
  series <- lh
  series[6] <- NA
  model <- arima(series, order = c(1, 0, 0))
  text <- as.character(report_text(model))
  expect_match(text, "(estimated using maximum likelihood)", fixed = TRUE)
})
