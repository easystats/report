test_that("report.htest-kruskal report", {
  x <- kruskal.test(airquality$Ozone ~ as.factor(airquality$Month))

  set.seed(100)
  expect_snapshot(
    variant = "windows",
    report(x, verbose = FALSE)
  )
})

test_that("Kruskal-Wallis reports omit the grouping factor wrapper", {
  x <- kruskal.test(airquality$Ozone ~ as.factor(airquality$Month))
  result <- as.character(report(x, verbose = FALSE))
  expect_match(
    result,
    "between airquality$Ozone and airquality$Month suggests",
    fixed = TRUE
  )

  x <- kruskal.test(
    airquality$Ozone ~ base::as.factor(cut(
      airquality$Month,
      breaks = c(4, 6, 9)
    ))
  )
  result <- as.character(report(x, verbose = FALSE))
  expect_match(
    result,
    "between airquality$Ozone and cut(airquality$Month, breaks = c(4, 6, 9)) suggests",
    fixed = TRUE
  )
})
