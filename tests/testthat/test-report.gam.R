skip_if_not_installed("mgcv")

test_that("report.gam reports smooth terms (#255)", {
  m <- mgcv::gam(mpg ~ s(hp) + wt, data = mtcars)
  r <- as.character(report(m))
  expect_no_match(r, "NA", fixed = TRUE)
  expect_match(r, "The effect of Smooth term (hp) is statistically significant (F(3.43) = 6.15, p < .001)", fixed = TRUE)
  expect_match(r, "t(26.57) = -5.18", fixed = TRUE)
})
