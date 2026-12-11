test_that("report.Arima (#413)", {
  m <- arima(lh, order = c(1, 0, 0))
  r <- as.character(report(m))
  expect_match(r, "We fitted an ARIMA(1,0,0) model to a time series of 48 observations", fixed = TRUE)
  expect_match(r, "The coefficient ar1 is statistically significant and positive", fixed = TRUE)
  expect_identical(nrow(as.data.frame(report_table(m))), 2L)

  m <- arima(USAccDeaths, order = c(0, 1, 1), seasonal = list(order = c(0, 1, 1)))
  expect_match(as.character(report(m)), "ARIMA(0,1,1)(0,1,1)[12]", fixed = TRUE)
})
