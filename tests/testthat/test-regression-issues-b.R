test_that("report_sample() returns a table with one column per group (#61)", {
  r <- report_sample(iris, by = "Species")
  expect_s3_class(r, "report_sample")
  expect_s3_class(r, "data.frame")
  groups <- levels(iris$Species)
  cols <- names(r)
  expect_true(any(startsWith(cols, "Total")))
  for (g in groups) {
    expect_true(any(startsWith(cols, g)))
  }
  expect_gte(sum(grepl("n=", cols, fixed = TRUE)), length(groups) + 1)
  expect_gt(nrow(r), 1)
})

test_that("report_statistics() returns only the test statistics (#86)", {
  s <- report_statistics(cor.test(mtcars$mpg, mtcars$wt))
  expect_s3_class(s, "report_statistics")
  expect_match(s, "t(30) = ", fixed = TRUE)
  expect_match(s, "p < 0?[.]001")
  expect_no_match(s, "suggests|effect is")
})
