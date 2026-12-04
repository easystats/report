skip_if_not_installed("ivreg")

test_that("report-survreg", {
  data("CigaretteDemand", package = "ivreg")

  # model
  set.seed(123)
  ivr <-
    ivreg::ivreg(
      log(packs) ~ log(rprice) + log(rincome) | salestax + log(rincome),
      data = ivreg::CigaretteDemand
    )

  expect_snapshot(variant = "windows", report(ivr))

  formula_text <- paste(as.character(report_model(ivr)), collapse = " ")
  expect_match(
    gsub("[[:space:]]+", "", formula_text),
    "(formula:log(packs)~log(rprice)+log(rincome)|salestax+log(rincome))",
    fixed = TRUE
  )
  expect_identical(
    format_formula(ivr, what = "conditional"),
    "formula: log(packs) ~ log(rprice) + log(rincome)"
  )
  expect_identical(
    format_formula(ivr, what = "instruments"),
    "formula: ~salestax + log(rincome)"
  )
  expect_match(
    as.character(report_model(stats::lm(mpg ~ wt, data = mtcars))),
    "(formula: mpg ~ wt)",
    fixed = TRUE
  )
})
