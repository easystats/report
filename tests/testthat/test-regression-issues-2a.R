test_that("report_table() has standardized coefficients with CI (#94)", {
  tab <- as.data.frame(report_table(lm(mpg ~ wt + hp, data = mtcars)))
  tab <- tab[!is.na(tab$Std_Coefficient), ]
  expect_true(all(
    c("Std_Coefficient", "Std_Coefficient_CI_low", "Std_Coefficient_CI_high") %in%
      names(tab)
  ))
  expect_true(all(is.finite(tab$Std_Coefficient_CI_low)))
  expect_true(all(
    tab$Std_Coefficient_CI_low < tab$Std_Coefficient &
      tab$Std_Coefficient < tab$Std_Coefficient_CI_high
  ))
})

test_that("report() of a brms model gives no warnings (#320)", {
  skip_on_cran()
  skip_if_offline()
  skip_if_not_installed("brms")
  model <- insight::download_model("brms_1")
  skip_if(is.null(model))
  expect_no_warning(suppressMessages(report(model, verbose = FALSE)))
})

test_that("kable() works on report objects (#190)", {
  skip_if_not_installed("knitr")
  model <- lm(Sepal.Length ~ Species, data = iris)
  expect_no_error(tab <- knitr::kable(report(model)))
  expect_s3_class(tab, "knitr_kable")
  expect_no_error(knitr::kable(report_table(model)))
})
