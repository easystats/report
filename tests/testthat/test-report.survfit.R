skip_if_not_installed("survival")

test_that("report.survfit, one curve", {
  model <- survival::survfit(survival::Surv(time, status) ~ 1, data = survival::lung)
  r <- report(model)
  expect_s3_class(r, "report")
  txt <- paste(as.character(r), collapse = " ")
  expect_match(txt, "Kaplan-Meier", fixed = TRUE)
  expect_match(txt, "228 observations with 165 events (72.4%)", fixed = TRUE)
  expect_match(txt, "median survival time was 310 (95% CI [285, 363])", fixed = TRUE)
  tab <- report_table(model)
  expect_identical(tab$Median, 310)
  expect_identical(tab$Events, 165)
})

test_that("report.survfit, strata and confidence level", {
  model <- survival::survfit(
    survival::Surv(time, status) ~ sex,
    data = survival::lung,
    conf.int = 0.9
  )
  tab <- report_table(model)
  expect_identical(tab$Group, c("sex=1", "sex=2"))
  expect_identical(tab$Median, c(270, 426))
  txt <- paste(as.character(report(model)), collapse = " ")
  expect_match(txt, "in 2 groups", fixed = TRUE)
  expect_match(txt, "sex=2: 90 observations with 53 events", fixed = TRUE)
  expect_match(txt, "(90% CI [222, 306])", fixed = TRUE)
})

test_that("report.survfit, median not reached", {
  data <- data.frame(time = 1:10, status = c(1, rep(0, 9)))
  model <- survival::survfit(survival::Surv(time, status) ~ 1, data = data)
  txt <- paste(as.character(report(model)), collapse = " ")
  expect_match(txt, "median survival time was not reached", fixed = TRUE)
})

test_that("report.survfit, curves of Cox models and multi-state curves", {
  cox <- survival::coxph(survival::Surv(time, status) ~ age, data = survival::lung)
  txt <- paste(as.character(report(survival::survfit(cox))), collapse = " ")
  expect_match(txt, "from a Cox proportional hazards model", fixed = TRUE)

  data <- survival::lung
  data$state <- factor(ifelse(data$status == 2, "death", "censor"), levels = c("censor", "death"))
  ms <- survival::survfit(survival::Surv(time, state) ~ 1, data = data)
  expect_error(report(ms), "multi-state")
})
