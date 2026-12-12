skip_if_not_installed("spgwr")

test_that("report.gwr, fixed bandwidth", {
  data(georgia, package = "spgwr")
  model <- spgwr::gwr(
    PctBach ~ PctEld + PctRural,
    data = gSRDF, bandwidth = 150000, hatmatrix = TRUE
  )
  r <- report(model)
  expect_s3_class(r, "report")
  tab <- report_table(model)
  expect_identical(tab$Parameter, c("(Intercept)", "PctEld", "PctRural"))
  expect_equal(tab$Global, unname(stats::coef(model$lm)), tolerance = 1e-8)
  expect_true(all(tab$Min <= tab$Median & tab$Median <= tab$Max))
  txt <- as.character(report_text(model))
  expect_match(txt, "Gaussian kernel with a fixed bandwidth of 150000", fixed = TRUE)
  expect_match(txt, "159 observations", fixed = TRUE)
  expect_match(txt, "quasi-global R2 of 0.44", fixed = TRUE)
  expect_match(txt, "AICc of 920.01", fixed = TRUE)
  expect_match(txt, "PctEld: min =", fixed = TRUE)
})

test_that("report.gwr, adaptive bandwidth without hat matrix", {
  data(georgia, package = "spgwr")
  model <- spgwr::gwr(
    PctBach ~ PctEld,
    data = gSRDF, adapt = 0.2, gweight = spgwr::gwr.bisquare
  )
  txt <- as.character(report_text(model))
  expect_match(txt, "bisquare kernel with an adaptive bandwidth", fixed = TRUE)
  expect_no_match(txt, "AICc")
})
