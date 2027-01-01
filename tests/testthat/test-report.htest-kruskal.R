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

test_that("Kruskal-Wallis reports for a list of groups name no location", {
  kw_groups <<- split(mtcars$mpg, mtcars$cyl)
  on.exit(rm(kw_groups, envir = globalenv()))
  x <- kruskal.test(list(kw_groups[[1]], kw_groups[[2]], kw_groups[[3]]))
  result <- as.character(report(x, verbose = FALSE))
  expect_match(
    result,
    "between the groups in list(kw_groups[[1]], kw_groups[[2]], kw_groups[[3]])",
    fixed = TRUE
  )
  expect_false(grepl("true location", result, fixed = TRUE))
})

test_that("rank tests without retrievable data fail with an informative error", {
  # the formula interface does not store the data in the htest object
  x <- kruskal.test(mpg ~ cyl, data = mtcars)
  expect_error(report(x), "Unable to retrieve data", fixed = TRUE)
  result <- as.character(report(x, data = mtcars, verbose = FALSE))
  expect_match(result, "Epsilon squared (rank) = 0.83", fixed = TRUE)

  x <- wilcox.test(mpg ~ am, data = mtcars, exact = FALSE)
  expect_error(report(x), "Unable to retrieve data", fixed = TRUE)
  result <- as.character(report(x, data = mtcars, verbose = FALSE))
  expect_match(result, "r (rank biserial) = -0.66", fixed = TRUE)

  d <- data.frame(y = c(1, 3, 2, 4, 6, 5), g = gl(2, 1, 6), b = gl(3, 2))
  x <- friedman.test(y ~ g | b, data = d)
  expect_error(report(x), "Unable to retrieve data", fixed = TRUE)
})
