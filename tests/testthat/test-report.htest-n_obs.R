test_that("report_table.htest adds n_Obs where it is well defined", {
  n_obs <- function(test) suppressWarnings(report_table(test))$n_Obs

  expect_identical(n_obs(t.test(mtcars$mpg, mu = 20)), 32)
  expect_identical(n_obs(t.test(mtcars$mpg, mtcars$qsec, paired = TRUE)), 32)
  expect_identical(
    n_obs(t.test(mtcars$mpg, mtcars$qsec, var.equal = TRUE)),
    64
  )
  expect_identical(n_obs(cor.test(mtcars$mpg, mtcars$wt)), 32)
  expect_identical(n_obs(chisq.test(table(mtcars$am, mtcars$cyl))), 32)
  expect_identical(n_obs(chisq.test(table(mtcars$cyl))), 32)

  # the sample size is counted in the data
  expect_identical(n_obs(t.test(mtcars$mpg, mtcars$qsec)), 64)
  expect_identical(n_obs(wilcox.test(mtcars$mpg, mu = 20, exact = FALSE)), 32)
  expect_identical(
    n_obs(cor.test(mtcars$mpg, mtcars$wt, method = "spearman", exact = FALSE)),
    32
  )
})

test_that("report_table.htest counts observations in the data", {
  n_obs <- function(test, ...) suppressWarnings(report_table(test, ...))$n_Obs

  # the tests retrieve their data from the global environment
  x <<- mtcars$mpg
  y <<- mtcars$qsec
  x[1] <<- NA
  y[2] <<- NA
  d <<- mtcars
  d$mpg[1] <<- NA

  # Welch t-test: all non-missing values of both samples
  expect_identical(n_obs(t.test(x, y)), 62)
  expect_identical(
    n_obs(t.test(mpg ~ am, data = d), data = d),
    as.numeric(sum(!is.na(d$mpg)))
  )

  # rank tests
  expect_identical(n_obs(wilcox.test(x, y, exact = FALSE)), 62)
  expect_identical(n_obs(wilcox.test(x, mu = 20, exact = FALSE)), 31)
  expect_identical(
    n_obs(wilcox.test(mpg ~ am, data = d, exact = FALSE), data = d),
    as.numeric(sum(!is.na(d$mpg)))
  )
  expect_identical(
    n_obs(kruskal.test(mpg ~ cyl, data = d), data = d),
    as.numeric(sum(!is.na(d$mpg)))
  )

  # paired tests count complete pairs
  expect_identical(n_obs(wilcox.test(x, y, paired = TRUE, exact = FALSE)), 30)
  expect_identical(n_obs(t.test(x, y, paired = TRUE)), 30)

  # correlations
  expect_identical(
    n_obs(cor.test(x, y, method = "spearman", exact = FALSE)),
    as.numeric(sum(stats::complete.cases(x, y)))
  )
  expect_identical(
    n_obs(cor.test(x, y, method = "kendall", exact = FALSE)),
    as.numeric(sum(stats::complete.cases(x, y)))
  )

  # Friedman test counts blocks
  wb <<- aggregate(
    warpbreaks$breaks,
    by = list(w = warpbreaks$wool, t = warpbreaks$tension),
    FUN = mean
  )
  expect_identical(n_obs(friedman.test(wb$x, wb$w, wb$t)), 3)

  # Fisher's exact test counts the cases of the table
  expect_identical(n_obs(fisher.test(table(mtcars$am, mtcars$cyl))), 32)
})

test_that("report_table.htest stores observed and expected counts", {
  tab <- table(mtcars$am, mtcars$cyl)
  x <- chisq.test(table(mtcars$am, mtcars$cyl))
  out <- suppressWarnings(report_table(x))
  expect_identical(attr(out, "observed"), x$observed)
  expect_identical(
    attr(out, "expected"),
    outer(rowSums(tab), colSums(tab)) / sum(tab),
    ignore_attr = TRUE
  )
  expect_false(any(c("observed", "expected") %in% names(out)))

  out <- suppressWarnings(report_table(fisher.test(table(mtcars$am, mtcars$cyl))))
  expect_equal(attr(out, "observed"), tab, ignore_attr = TRUE)
  expect_null(attr(out, "expected"))

  out <- suppressWarnings(report_table(chisq.test(table(mtcars$cyl))))
  expect_identical(as.numeric(attr(out, "observed")), c(11, 7, 14))

  expect_null(attr(suppressWarnings(report_table(t.test(mtcars$mpg))), "observed"))
})
