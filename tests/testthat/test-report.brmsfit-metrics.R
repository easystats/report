test_that("report.brmsfit() has a metrics argument (#191)", {
  expect_identical(eval(formals(report.brmsfit)$metrics), "all")
})

test_that("report.brmsfit() restricts the performance indices (#191)", {
  skip_on_cran()
  skip_if_offline()
  skip_if_not_installed("brms")
  model <- insight::download_model("brms_1")
  skip_if(is.null(model))
  tab_all <- as.data.frame(suppressMessages(report(model, verbose = FALSE)))
  tab_r2 <- as.data.frame(suppressMessages(report(model, metrics = "R2", verbose = FALSE)))
  expect_true("LOOIC" %in% tab_all$Parameter)
  expect_false("LOOIC" %in% tab_r2$Parameter)
  expect_true("R2" %in% tab_r2$Parameter)
})
