test_that("report_sample() returns a table with one column per group (#61)", {
  r <- report_sample(iris, by = "Species")
  expect_s3_class(r, "report_sample")
  expect_s3_class(r, "data.frame")
  expect_true(all(
    c("setosa (n=50)", "versicolor (n=50)", "virginica (n=50)", "Total (n=150)") %in%
      names(r)
  ))
  expect_gt(nrow(r), 1)
})

test_that("report_statistics() returns only the test statistics (#86)", {
  s <- report_statistics(cor.test(mtcars$mpg, mtcars$wt))
  expect_s3_class(s, "report_statistics")
  expect_match(s, "t(30) = ", fixed = TRUE)
  expect_match(s, "p < .001|p < 0.001")
  expect_no_match(s, "suggests|effect is")
})
