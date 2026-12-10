test_that("report_table.htest adds n_Obs where it is well defined", {
  n_obs <- function(x) suppressWarnings(report_table(x))$n_Obs

  expect_identical(n_obs(t.test(mtcars$mpg, mu = 20)), 32)
  expect_identical(n_obs(t.test(mtcars$mpg, mtcars$qsec, paired = TRUE)), 32)
  expect_identical(
    n_obs(t.test(mtcars$mpg, mtcars$qsec, var.equal = TRUE)),
    64
  )
  expect_identical(n_obs(cor.test(mtcars$mpg, mtcars$wt)), 32)
  expect_identical(n_obs(chisq.test(table(mtcars$am, mtcars$cyl))), 32)
  expect_identical(n_obs(chisq.test(table(mtcars$cyl))), 32)

  # the sample size cannot be derived from the test object
  expect_null(n_obs(t.test(mtcars$mpg, mtcars$qsec)))
  expect_null(n_obs(wilcox.test(mtcars$mpg, mu = 20, exact = FALSE)))
  expect_null(n_obs(cor.test(mtcars$mpg, mtcars$wt, method = "spearman", exact = FALSE)))
})
