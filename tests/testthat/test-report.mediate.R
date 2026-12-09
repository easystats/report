skip_if_not_installed("mediation")
skip_on_cran()

test_that("report.mediate", {
  data(jobs, package = "mediation")
  b <- lm(job_seek ~ treat + econ_hard + sex + age, data = jobs)
  c <- lm(depress2 ~ treat + job_seek + econ_hard + sex + age, data = jobs)
  set.seed(123)
  model <- suppressMessages(mediation::mediate(
    b,
    c,
    sims = 50,
    treat = "treat",
    mediator = "job_seek"
  ))
  r <- report(model)
  expect_s3_class(r, "report")
  txt <- paste(as.character(r), collapse = " ")
  expect_match(txt, "statistically non-significant", fixed = TRUE)
  expect_match(txt, "effect of treat on depress2 through the mediator job_seek", fixed = TRUE)
  expect_match(txt, "average causal mediation effect (ACME)", fixed = TRUE)
  expect_match(
    txt,
    paste0("estimate = ", insight::format_value(model$d.avg)),
    fixed = TRUE
  )
  expect_match(
    txt,
    paste0("estimate = ", insight::format_value(model$tau.coef)),
    fixed = TRUE
  )

  tab <- report_table(model)
  expect_identical(
    tab$Parameter,
    c("ACME", "ADE", "Total Effect", "Prop. Mediated")
  )
})
