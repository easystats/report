skip_if_not_installed("RSA")

make_rsa <- function(congruent = TRUE) {
  set.seed(1)
  d <- data.frame(x = rnorm(300), y = rnorm(300))
  d$z <- if (congruent) {
    0.3 - 0.25 * (d$x - d$y)^2 + rnorm(300)
  } else {
    0.5 * d$x + 0.3 * d$y + rnorm(300)
  }
  suppressMessages(RSA::RSA(
    z ~ x * y, d,
    models = c("full", "SQD", "IA", "additive"), verbose = FALSE
  ))
}

test_that("report.RSA reports a strict congruence effect", {
  model <- make_rsa(TRUE)
  tab <- report_table(model)
  expect_s3_class(tab, "report_table")
  expect_identical(tab$Parameter, c("R2", "p10", "p11", "a4", "a1", "a2", "a3"))
  expect_true(all(tab$Satisfied))
  expect_identical(attr(tab, "congruence"), "strict")
  expect_identical(attr(tab, "model_fits")$Model, c("full", "IA", "additive", "SQD"))

  pars <- RSA::getPar(model, "coef", model = "full")
  expect_equal(tab$Estimate[tab$Parameter == "a4"], pars$est[pars$label == "a4"], tolerance = 1e-8)

  txt <- as.character(report_text(model))
  expect_match(txt, "congruence effect in the strict sense", fixed = TRUE)
  expect_match(txt, "second-order polynomial", fixed = TRUE)
  expect_identical(as.character(report(model)), txt)
  expect_s3_class(report(model), "report")
})

test_that("report.RSA reports the absence of a congruence effect", {
  model <- make_rsa(FALSE)
  tab <- report_table(model)
  expect_identical(attr(tab, "congruence"), "none")
  expect_false(tab$Satisfied[tab$Parameter == "a4"])
  expect_match(
    as.character(report_text(model)),
    "do not support a congruence effect",
    fixed = TRUE
  )
})

test_that("report.RSA requires the full model", {
  model <- make_rsa(TRUE)
  model$models$full <- NULL
  expect_error(report(model), "full")
})
