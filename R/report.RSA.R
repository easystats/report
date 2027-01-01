#' Report response surface analysis (RSA)
#'
#' Report a second-order response surface analysis fitted with
#' [RSA::RSA()]. The report follows the checklist of Humberg et al. (2019,
#' Figure 3) for congruence hypotheses. It tests the full polynomial model,
#' the three necessary conditions of a congruence effect (`p10`, `p11`, `a4`)
#' and the additional conditions of a strict congruence effect (`a1`, `a2`,
#' `a3`) on the parameters of the full polynomial model.
#'
#' The decisions use the 95% confidence intervals and p-values that
#' [RSA::getPar()] stores. The conditions are:
#'
#' - Full model: the \eqn{R^2} of the full polynomial model is significant
#'   (F-test).
#' - `p10`: the confidence interval includes 0 (the first principal axis
#'   passes through the origin).
#' - `p11`: the confidence interval includes 1 (the slope of the first
#'   principal axis is 1).
#' - `a4`: the estimate is significantly negative (the surface curves
#'   downward along the line of incongruence).
#' - `a1`, `a2`, `a3`: not significant. These are required for a strict
#'   congruence effect only.
#'
#' A non-significant test of `a1`, `a2` or `a3` does not establish that the
#' parameter equals zero. The report states the criterion as satisfied when
#' the test is non-significant, as in the checklist.
#'
#' The object must contain the full polynomial model, which [RSA::RSA()]
#' computes with `models = "full"` (the default). Third-order models are
#' not evaluated. The text lists the \eqn{R^2} and AIC of the other fitted
#' models, and the attribute `model_fits` of the table holds their \eqn{R^2},
#' AIC and BIC.
#'
#' @param x An object of class `RSA` from the RSA package.
#' @param table A table from [report_table()] for the same object.
#' @inheritParams report
#' @return `report()` returns a [report()] object. `report_table()` returns a
#'   [report_table()] object with one row per criterion. `report_text()`
#'   returns a [report_text()] object. The attribute `congruence` of the
#'   table is one of `"strict"`, `"broad"` or `"none"`.
#'
#' @references Humberg, S., Nestler, S., & Back, M. D. (2019). Response
#'   surface analysis in personality and social psychology: Checklist and
#'   clarifications for the case of congruence hypotheses. Social
#'   Psychological and Personality Science, 10(3), 409-419.
#'
#' @examplesIf requireNamespace("RSA", quietly = TRUE)
#' set.seed(1)
#' d <- data.frame(x = rnorm(200), y = rnorm(200))
#' d$z <- 0.3 - 0.25 * (d$x - d$y)^2 + rnorm(200)
#' model <- suppressMessages(RSA::RSA(z ~ x * y, d, verbose = FALSE))
#' report(model)
#' @export
report.RSA <- function(x, ...) {
  results_table <- report_table(x, ...)
  results_text <- report_text(x, table = results_table, ...)
  as.report(results_text, table = results_table, ...)
}

#' @rdname report.RSA
#' @export
report_table.RSA <- function(x, ...) {
  insight::check_if_installed("RSA")
  if (is.null(x$models$full)) {
    insight::format_error("The `RSA` object must contain the `full` polynomial model.")
  }
  pars <- RSA::getPar(x, "coef", model = "full")
  get_par <- function(label) pars[pars$label == label, , drop = FALSE]

  # F-test of the R2 of the full second-order polynomial model
  fit <- x$models$full
  r2 <- unname(lavaan::lavInspect(fit, "r2"))
  n <- lavaan::lavInspect(fit, "nobs")
  k <- 5
  f_value <- (n - k - 1) * r2 / (k * (1 - r2))
  p_r2 <- stats::pf(f_value, k, n - k - 1, lower.tail = FALSE)

  make_row <- function(step, par, criterion, est, lo, hi, f, df, df_error, p, ok) {
    data.frame(
      Step = step, Parameter = par, Criterion = criterion, Estimate = est,
      CI_low = lo, CI_high = hi, F = f, df = df, df_error = df_error, p = p,
      Satisfied = ok, stringsAsFactors = FALSE
    )
  }
  rows <- list(make_row(
    "Full model", "R2", "R2 is significant", r2, NA_real_, NA_real_,
    f_value, k, n - k - 1, p_r2, isTRUE(p_r2 < 0.05)
  ))
  criteria <- list(
    p10 = c("Necessary", "CI includes 0"),
    p11 = c("Necessary", "CI includes 1"),
    a4 = c("Necessary", "significantly negative"),
    a1 = c("Strict", "not significant"),
    a2 = c("Strict", "not significant"),
    a3 = c("Strict", "not significant")
  )
  for (label in names(criteria)) {
    p <- get_par(label)
    ok <- switch(label,
      p10 = isTRUE(p$ci.lower <= 0 && p$ci.upper >= 0),
      p11 = isTRUE(p$ci.lower <= 1 && p$ci.upper >= 1),
      a4 = isTRUE(p$pvalue < 0.05 && p$est < 0),
      isTRUE(p$pvalue >= 0.05)
    )
    rows[[label]] <- make_row(
      criteria[[label]][1], label, criteria[[label]][2], p$est, p$ci.lower,
      p$ci.upper, NA_real_, NA_real_, NA_real_, p$pvalue, ok
    )
  }
  results <- do.call(rbind, unname(rows))
  rownames(results) <- NULL

  sat <- stats::setNames(results$Satisfied, results$Parameter)
  congruence <- if (!all(sat[c("R2", "p10", "p11", "a4")])) {
    "none"
  } else if (all(sat[c("a1", "a2", "a3")])) {
    "strict"
  } else {
    "broad"
  }

  models <- names(x$models)[!vapply(x$models, is.null, logical(1))]
  models <- setdiff(models, c("null", "absunc", "absdiff"))
  fits <- do.call(rbind, lapply(models, function(m) {
    mod <- x$models[[m]]
    data.frame(
      Model = m,
      R2 = unname(lavaan::lavInspect(mod, "r2")),
      AIC = unname(lavaan::fitMeasures(mod, "aic")),
      BIC = unname(lavaan::fitMeasures(mod, "bic")),
      stringsAsFactors = FALSE
    )
  }))

  as.report_table(
    results,
    congruence = congruence, model_fits = fits, ci = 0.95,
    variables = c(x$DV, x$IV1, x$IV2)
  )
}

#' @rdname report.RSA
#' @export
report_text.RSA <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  fmt_p <- function(p) insight::format_p(p, stars = FALSE, digits = "apa")
  get_row <- function(label) table[table$Parameter == label, , drop = FALSE]
  describe <- function(label) {
    r <- get_row(label)
    paste0(
      label, " = ", insight::format_value(r$Estimate), ", ",
      insight::format_ci(r$CI_low, r$CI_high, ci = 0.95), ", ", fmt_p(r$p)
    )
  }
  verdict <- function(label) if (get_row(label)$Satisfied) "satisfied" else "not satisfied"

  r2 <- get_row("R2")
  vars <- attr(table, "variables", exact = TRUE)
  intro <- paste0(
    "We fitted a second-order polynomial response surface model with ", vars[1],
    " as outcome and ", vars[2], " and ", vars[3], " as predictors. The full model ",
    if (r2$Satisfied) "explained significant variance" else "did not explain significant variance",
    " (R2 = ", insight::format_value(r2$Estimate),
    ", F(", r2$df, ", ", r2$df_error, ") = ", insight::format_value(r2$F), ", ",
    fmt_p(r2$p), ")."
  )
  necessary <- paste0(
    "The necessary conditions of a congruence effect (Humberg et al., 2019) were evaluated as follows. ",
    "The first principal axis ",
    if (get_row("p10")$Satisfied) "passed" else "did not pass",
    " through the origin (", describe("p10"), "; condition ", verdict("p10"), "). ",
    "Its slope ", if (get_row("p11")$Satisfied) "included" else "excluded", " 1 (",
    describe("p11"), "; condition ", verdict("p11"), "). ",
    "The curvature along the line of incongruence was ",
    if (get_row("a4")$Satisfied) "significantly negative" else "not significantly negative",
    " (", describe("a4"), "; condition ", verdict("a4"), ")."
  )
  strict <- paste0(
    "The additional conditions of a strict congruence effect were ",
    describe("a1"), " (", verdict("a1"), "), ",
    describe("a2"), " (", verdict("a2"), ") and ",
    describe("a3"), " (", verdict("a3"), ")."
  )
  conclusion <- switch(attr(table, "congruence", exact = TRUE),
    strict = "The results support a congruence effect in the strict sense.",
    broad = paste(
      "The results support a congruence effect in the broad sense,",
      "which requires theoretical support for a non-constant level of the",
      "outcome along the line of congruence."
    ),
    none = "The results do not support a congruence effect."
  )
  fits <- attr(table, "model_fits", exact = TRUE)
  fit_text <- if (!is.null(fits) && nrow(fits) > 1) {
    paste0(
      "Fit of the fitted models: ",
      paste0(
        fits$Model, " (R2 = ", insight::format_value(fits$R2),
        ", AIC = ", insight::format_value(fits$AIC), ")",
        collapse = ", "
      ),
      "."
    )
  }
  as.report_text(paste(c(intro, necessary, strict, conclusion, fit_text), collapse = " "))
}
