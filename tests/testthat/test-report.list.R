test_that("report.list reports each element (#295)", {
  tests <- lapply(
    iris[2:4],
    function(y) t.test(y, iris$Sepal.Length, paired = TRUE)
  )
  r <- report(tests)
  expect_named(r, c("Sepal.Width", "Petal.Length", "Petal.Width"))
  expect_s3_class(r$Petal.Width, "report")
  expect_match(as.character(r$Petal.Length), "Paired t-test", fixed = TRUE)

  expect_error(report(list()), "not supported")
})
