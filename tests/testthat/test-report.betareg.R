test_that("report.betareg (#386)", {
  skip_if_not_installed("betareg")
  d <- mtcars
  d$mpg <- d$mpg / 100
  d$cyl <- factor(d$cyl)
  model <- betareg::betareg(mpg ~ cyl, data = d)
  out <- suppressWarnings(as.character(report(model)))
  expect_match(out, "We fitted a beta model", fixed = TRUE)
  expect_false(grepl("logistic", out, fixed = TRUE))
  expect_match(
    out,
    "The effect of cyl [6] is statistically significant and negative",
    fixed = TRUE
  )
  # estimates and pseudo R2 match betareg's own output
  expect_match(
    out,
    paste0("beta = ", insight::format_value(coef(model)[["cyl6"]])),
    fixed = TRUE
  )
  expect_match(
    out,
    paste0(
      "(Ferrari's R2 = ",
      insight::format_value(model$pseudo.r.squared),
      ")"
    ),
    fixed = TRUE
  )
  expect_s3_class(suppressWarnings(report_table(model)), "report_table")
  expect_identical(format_model(model), "beta model")
})

test_that("report.betareg notes that the precision submodel is not reported", {
  skip_if_not_installed("betareg")
  data("GasolineYield", package = "betareg", envir = environment())
  model <- betareg::betareg(yield ~ batch + temp | temp, data = GasolineYield)
  out <- suppressWarnings(as.character(report(model)))
  expect_match(out, "The precision submodel (phi) is not reported.", fixed = TRUE)
  expect_s3_class(suppressWarnings(report_table(model)), "report_table")

  # models without a precision formula have no note
  model2 <- betareg::betareg(yield ~ batch + temp, data = GasolineYield)
  expect_false(grepl(
    "precision submodel",
    suppressWarnings(as.character(report(model2))),
    fixed = TRUE
  ))
})
