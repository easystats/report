skip_if_not_installed("psych")

test_that("report() supports psych::alpha()", {
  x <- suppressWarnings(psych::alpha(attitude, check.keys = FALSE))
  r <- report(x)
  expect_s3_class(r, "report")
  expect_match(
    paste(as.character(r), collapse = " "),
    "Cronbach's alpha was 0.84 (standardized alpha = 0.84, average inter-item correlation = 0.43, 95% CI [0.74, 0.92] (Feldt)) for 7 items.",
    fixed = TRUE
  )
  expect_s3_class(report_table(x), "report_table")
})

test_that("report() supports psych::corr.test()", {
  x <- psych::corr.test(mtcars[, 1:3])
  txt <- paste(as.character(report(x)), collapse = " ")
  expect_match(txt, "mpg and cyl: r = -0.85, 95% CI [-0.93, -0.72], p < .001, holm-adjusted p < .001, n = 32", fixed = TRUE)
  tab <- report_table(x)
  expect_equal(nrow(tab), 3)
  expect_equal(tab$n, rep(32, 3))
})
