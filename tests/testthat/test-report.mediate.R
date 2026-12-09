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

test_that("report.mediate uses the confidence level of the model", {
  data(jobs, package = "mediation")
  b <- lm(job_seek ~ treat + econ_hard + sex + age, data = jobs)
  c <- lm(depress2 ~ treat + job_seek + econ_hard + sex + age, data = jobs)
  set.seed(123)
  model <- suppressMessages(mediation::mediate(
    b,
    c,
    sims = 50,
    treat = "treat",
    mediator = "job_seek",
    conf.level = 0.9
  ))
  tab <- report_table(model)
  expect_equal(
    c(tab$CI_low[tab$Parameter == "ADE"], tab$CI_high[tab$Parameter == "ADE"]),
    unname(model$z.avg.ci),
    tolerance = 1e-10
  )
  txt <- as.character(report(model))
  expect_match(
    txt,
    insight::format_ci(model$z.avg.ci[[1]], model$z.avg.ci[[2]], ci = 0.9),
    fixed = TRUE
  )
})

test_that("report.mediate averages effects of nonlinear outcome models", {
  data(jobs, package = "mediation")
  b <- lm(job_seek ~ treat + econ_hard + sex + age, data = jobs)
  c <- glm(
    work1 ~ treat + job_seek + econ_hard + sex + age,
    family = binomial(link = "probit"),
    data = jobs
  )
  set.seed(123)
  model <- suppressMessages(mediation::mediate(
    b,
    c,
    sims = 50,
    treat = "treat",
    mediator = "job_seek"
  ))
  txt <- as.character(report(model))
  expect_match(txt, "averaged over the control and treated conditions", fixed = TRUE)
  expect_match(
    txt,
    paste0("estimate = ", insight::format_value(model$d.avg), ", "),
    fixed = TRUE
  )
  expect_match(
    txt,
    paste0("estimate = ", insight::format_value(model$z.avg), ", "),
    fixed = TRUE
  )
  expect_match(
    txt,
    paste0("proportion mediated is ", insight::format_value(model$n.avg), " ("),
    fixed = TRUE
  )
})
