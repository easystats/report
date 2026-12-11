# skip for now
test_that("report.htest-wilcox", {
  # paired wilcox test ---------------------

  x <<- c(1.83, 0.50, 1.62, 2.48, 1.68, 1.88, 1.55, 3.06, 1.30)
  y <<- c(0.878, 0.647, 0.598, 2.05, 1.06, 1.29, 1.06, 3.14, 1.29)
  expect_snapshot(
    variant = "windows",
    report(wilcox.test(x, y, paired = TRUE, data = mtcars))
  )

  expect_snapshot(
    variant = "windows",
    report(wilcox.test(x, y, paired = TRUE, data = mtcars, alternative = "l"))
  )

  expect_snapshot(
    variant = "windows",
    report(wilcox.test(x, y, paired = TRUE, data = mtcars, alternative = "g"))
  )

  # unpaired wilcox test ---------------------

  expect_snapshot(
    variant = "windows",
    report(wilcox.test(mtcars$am, mtcars$wt, exact = FALSE))
  )

  expect_snapshot(
    variant = "windows",
    report(wilcox.test(mtcars$am, mtcars$wt, alternative = "l", exact = FALSE))
  )

  expect_snapshot(
    variant = "windows",
    report(wilcox.test(mtcars$am, mtcars$mpg, exact = FALSE, correct = FALSE))
  )

  # one-sample wilcox test ---------------------

  depression <<- data.frame(first = x, second = y, change = y - x)
  expect_snapshot(
    variant = "windows",
    report(wilcox.test(depression$change, mu = 1))
  )
})

test_that("report.htest-wilcox works with conf.int = TRUE", {
  # global, so that the effect size can retrieve the data
  x <<- c(1.83, 0.50, 1.62, 2.48, 1.68, 1.88, 1.55, 3.06, 1.30)
  y <<- c(0.878, 0.647, 0.598, 2.05, 1.06, 1.29, 1.06, 3.14, 1.29)

  # Same report as without conf.int. Exact tests store the achieved
  # confidence level of the Hodges-Lehmann interval (0.961 for the
  # one-sample test, 0.911 for conf.level = 0.9), which must not change
  # the rank-biserial CI.
  pairs <- list(
    list(wilcox.test(x, mu = 1, conf.int = TRUE), wilcox.test(x, mu = 1)),
    list(wilcox.test(x, conf.int = TRUE), wilcox.test(x)),
    list(
      wilcox.test(x, y, paired = TRUE, conf.int = TRUE),
      wilcox.test(x, y, paired = TRUE)
    ),
    list(
      wilcox.test(x, y, conf.int = TRUE, alternative = "greater"),
      wilcox.test(x, y, alternative = "greater")
    ),
    list(
      wilcox.test(x, y, conf.int = TRUE, conf.level = 0.9),
      wilcox.test(x, y)
    )
  )
  for (tests in pairs) {
    expect_identical(
      as.character(report(tests[[1]], verbose = FALSE)),
      as.character(report(tests[[2]], verbose = FALSE))
    )
  }

  # the 95% CI of the rank-biserial correlation
  rb <- effectsize::rank_biserial(x, mu = 1)
  result <- as.character(report(wilcox.test(x, mu = 1, conf.int = TRUE)))
  expect_match(
    result,
    paste0(
      "r (rank biserial) = 0.91, ",
      insight::format_ci(rb$CI_low, rb$CI_high, ci = 0.95)
    ),
    fixed = TRUE
  )
})
