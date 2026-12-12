skip_if_not_installed("mgcv")

test_that("report.gamm reports the gam element (#385)", {
  m <- mgcv::gamm(mpg ~ s(hp) + wt, data = mtcars)
  r <- as.character(report(m))
  expect_match(r, "We fitted a linear model", fixed = TRUE)
  expect_match(r, "mpg ~ s(hp) + wt", fixed = TRUE)
  expect_s3_class(report_table(m), "report_table")
  expect_identical(
    as.character(report_text(m)),
    as.character(report_text(report:::.unwrap_gamm(m)))
  )
})

test_that("all report_* methods work for gamm objects", {
  m <- mgcv::gamm(mpg ~ s(hp) + wt, data = mtcars)
  expect_s3_class(report(m), "report")
  for (fun in list(
    report_statistics, report_parameters, report_intercept, report_model,
    report_info, report_performance, report_effectsize
  )) {
    out <- suppressWarnings(fun(m))
    expect_true(inherits(out, "report_text") || inherits(out, "report_table") || is.character(out) || is.data.frame(out))
  }
})

test_that("report.gamm does not modify the input object", {
  m <- mgcv::gamm(mpg ~ s(hp) + wt, data = mtcars)
  before <- m
  invisible(report(m))
  expect_identical(class(m$gam), class(before$gam))
  expect_null(m$gam$call)
})
