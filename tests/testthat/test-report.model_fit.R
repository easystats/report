skip_if_not_installed("parsnip")
skip_if_not_installed("workflows")

test_that("report() supports parsnip model_fit objects", {
  model <- parsnip::fit(
    parsnip::set_engine(parsnip::linear_reg(), "lm"),
    mpg ~ wt + hp,
    data = mtcars
  )
  expect_s3_class(model, "model_fit")
  reference <- lm(mpg ~ wt + hp, data = mtcars)

  expect_identical(
    as.character(report(model)),
    as.character(report(reference))
  )
  expect_identical(
    as.data.frame(report_table(model))$Coefficient,
    as.data.frame(report_table(reference))$Coefficient
  )
  expect_match(as.character(report_model(model)), "linear model", fixed = TRUE)
  expect_s3_class(report_performance(model), "report_performance")
  expect_s3_class(report_parameters(model), "report_parameters")
  expect_s3_class(report_info(model), "report_info")
  expect_s3_class(report_text(model), "report_text")
})

test_that("report() supports glm engines of parsnip", {
  model <- parsnip::fit(
    parsnip::set_engine(parsnip::logistic_reg(), "glm"),
    factor(am) ~ wt,
    data = mtcars
  )
  expect_match(as.character(report(model)), "logistic model", fixed = TRUE)
})

test_that("report() supports trained workflows", {
  wf <- workflows::add_model(
    workflows::add_formula(workflows::workflow(), mpg ~ wt + hp),
    parsnip::linear_reg()
  )
  expect_error(report(wf), "not trained", fixed = TRUE)

  wf <- parsnip::fit(wf, data = mtcars)
  # workflows rename the outcome in the engine fit
  expect_match(as.character(report(wf)), "linear model", fixed = TRUE)
  expect_match(as.character(report(wf)), "wt and hp", fixed = TRUE)
  expect_identical(
    as.data.frame(report_table(wf))$Coefficient,
    as.data.frame(report_table(lm(mpg ~ wt + hp, data = mtcars)))$Coefficient
  )
})
