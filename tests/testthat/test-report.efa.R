test_that("report.factanal reports varimax ML factor analysis accurately", {
  d <- mtcars[, c("mpg", "disp", "hp", "drat", "wt", "qsec")]
  model <- stats::factanal(d, factors = 2, rotation = "varimax")

  r <- report(model)
  expect_s3_class(r, "report")
  expect_s3_class(r, "report_text")

  txt <- as.character(r)
  expect_match(txt, "exploratory factor analysis (maximum likelihood extraction with varimax rotation)", fixed = TRUE)
  expect_match(txt, "on 6 variables (n = 32), extracting 2 factors", fixed = TRUE)
  expect_match(txt, "accounted for 83.99% of the total variance (Factor1 = 55.29%, Factor2 = 28.71%)", fixed = TRUE)
  expect_match(
    txt,
    "did not reject the hypothesis that 2 factors are sufficient (Chi2(4) = 5.56, p = 0.234)",
    fixed = TRUE
  )
  expect_match(txt, "Loadings with an absolute value >= 0.30 were:", fixed = TRUE)
  expect_match(txt, "Factor1 (SS loadings = 3.32, 55.29% of total variance): wt (0.97)", fixed = TRUE)
  expect_match(txt, "Factor2 (SS loadings = 1.72, 28.71% of total variance): qsec (0.96)", fixed = TRUE)

  # Summary omits loading bullet list
  s <- as.character(summary(r))
  expect_match(s, "exploratory factor analysis on 6 variables (n = 32), extracting 2 factors", fixed = TRUE)
  expect_match(s, "83.99% of the total variance", fixed = TRUE)
  expect_false(grepl("Loadings with an absolute value", s, fixed = TRUE))

  # Table and summary table values match base R formulas
  tab <- as.data.frame(r)
  expect_s3_class(tab, "report_table")
  expect_named(tab, c("Variable", "Factor1", "Factor2", "Complexity", "Uniqueness"))
  expect_identical(tab$Variable, colnames(d))

  load_mat <- unclass(model$loadings)
  expected_complexity <- rowSums(load_mat^2)^2 / rowSums(load_mat^4)
  expect_equal(tab$Factor1, as.numeric(load_mat[, 1L]), tolerance = 1e-12)
  expect_equal(tab$Factor2, as.numeric(load_mat[, 2L]), tolerance = 1e-12)
  expect_equal(tab$Complexity, as.numeric(expected_complexity), tolerance = 1e-12)
  expect_equal(tab$Uniqueness, as.numeric(model$uniquenesses), tolerance = 1e-12)

  sum_tab <- summary(tab)
  expect_s3_class(sum_tab, "report_table")
  expect_identical(sum_tab$Component, c("Factor1", "Factor2"))
  expect_equal(sum_tab$SS_Loadings, as.numeric(colSums(load_mat^2)), tolerance = 1e-12)
  expect_equal(sum(sum_tab$SS_Loadings), sum(1 - model$uniquenesses), tolerance = 1e-5)
  expect_equal(sum_tab$Variance, as.numeric(colSums(load_mat^2)) / ncol(d), tolerance = 1e-12)
  expect_equal(sum_tab$Variance_Cumulative[2L], sum(sum_tab$SS_Loadings) / ncol(d), tolerance = 1e-12)

  # Component methods and markdown / HTML rendering
  expect_s3_class(report_model(model), "report_model")
  expect_s3_class(report_performance(model), "report_performance")
  expect_s3_class(report_parameters(model), "report_parameters")
  expect_match(as.character(print_md(r)), "exploratory factor analysis", fixed = TRUE)
  expect_match(as.character(print_html(r)), "<ul>", fixed = TRUE)
})

test_that("report.factanal handles oblique promax and unrotated solutions", {
  d <- mtcars[, c("mpg", "disp", "hp", "drat", "wt", "qsec")]

  f_none <- stats::factanal(d, factors = 2, rotation = "none")
  expect_match(as.character(report_model(f_none)), "maximum likelihood extraction, unrotated", fixed = TRUE)
  sum_none <- summary(report_table(f_none))
  expect_equal(sum(sum_none$SS_Loadings), sum(1 - f_none$uniquenesses), tolerance = 1e-5)

  f_pro <- stats::factanal(d, factors = 2, rotation = "promax")
  txt_pro <- as.character(report(f_pro))
  expect_match(txt_pro, "with promax rotation", fixed = TRUE)
  expect_match(txt_pro, "accounted for 83.99% of the total variance (Factor1 = 58.65%, Factor2 = 25.35%)", fixed = TRUE)

  # Oblique SS loadings diag(Phi L^T L) preserve total extracted variance exactly
  phi <- solve(crossprod(f_pro$rotmat))
  expected_ss <- as.numeric(diag(phi %*% crossprod(unclass(f_pro$loadings))))
  sum_pro <- summary(report_table(f_pro))
  expect_equal(sum_pro$SS_Loadings, expected_ss, tolerance = 1e-12)
  expect_equal(sum(sum_pro$SS_Loadings), sum(sum_none$SS_Loadings), tolerance = 1e-12)
  expect_equal(sum(sum_pro$SS_Loadings), sum(1 - f_pro$uniquenesses), tolerance = 1e-5)

  # Variable-held rotation argument does not print symbol name as rotation
  rot_var <- "promax"
  f_varrot <- stats::factanal(d, factors = 2, rotation = rot_var)
  expect_match(as.character(report_model(f_varrot)), "with oblique rotation", fixed = TRUE)
  expect_false(grepl("rot_var", as.character(report_model(f_varrot)), fixed = TRUE))
})

test_that("report.factanal handles GPArotation oblique rotation", {
  skip_if_not_installed("GPArotation")
  d <- mtcars[, c("mpg", "disp", "hp", "drat", "wt", "qsec")]
  f_obl <- stats::factanal(d, factors = 2, rotation = GPArotation::oblimin)

  txt <- as.character(report(f_obl))
  expect_match(txt, "with oblimin rotation", fixed = TRUE)
  expect_match(txt, "accounted for 83.99% of the total variance", fixed = TRUE)

  phi <- attr(f_obl$loadings, "covariance")
  expected_ss <- as.numeric(diag(phi %*% crossprod(unclass(f_obl$loadings))))
  sum_obl <- summary(report_table(f_obl))
  expect_equal(sum_obl$SS_Loadings, expected_ss, tolerance = 1e-12)
  expect_equal(sum(sum_obl$SS_Loadings), sum(1 - f_obl$uniquenesses), tolerance = 1e-5)
})

test_that("report.factanal handles 1-factor, saturated, covmat, unnamed, formula, and convergence edge cases", {
  d <- mtcars[, c("mpg", "disp", "hp", "drat", "wt", "qsec")]

  # 1 factor (singular wording + rejected chi-square test)
  f1 <- stats::factanal(d, factors = 1)
  txt1 <- as.character(report(f1))
  expect_match(txt1, "maximum likelihood extraction, unrotated", fixed = TRUE)
  expect_match(txt1, "extracting 1 factor. The factor accounted for 65.74% of the total variance.", fixed = TRUE)
  expect_match(txt1, "rejected the hypothesis that 1 factor is sufficient (Chi2(9) = 42.58, p < .001)", fixed = TRUE)

  # Saturated model (dof = 0)
  fsat <- stats::factanal(d[, 1:3], factors = 1)
  expect_match(as.character(report_performance(fsat)), "saturated (df = 0)", fixed = TRUE)

  # Covariance/correlation matrix without n.obs
  fcov <- stats::factanal(covmat = stats::cor(d), factors = 2)
  txt_cov <- as.character(report(fcov))
  expect_false(grepl("n = NA", txt_cov, fixed = TRUE))
  expect_match(txt_cov, "on 6 variables, extracting 2 factors", fixed = TRUE)
  expect_match(txt_cov, "sample size was not supplied (df = 4)", fixed = TRUE)

  # Unnamed matrix falls back to Var 1..6
  f_un <- stats::factanal(unname(as.matrix(d)), factors = 2)
  expect_identical(report_table(f_un)$Variable, paste("Var", seq_len(6L)))
  expect_match(as.character(report(f_un)), "Var 5 (0.97)", fixed = TRUE)

  # Formula interface
  f_form <- stats::factanal(~ mpg + disp + hp + drat + wt + qsec, data = mtcars, factors = 2)
  expect_identical(report_table(f_form)$Variable, colnames(d))

  # Non-converged flag
  f_nc <- f1
  f_nc$converged <- FALSE
  expect_match(as.character(report(f_nc)), "The estimation did not converge.", fixed = TRUE)
})

test_that("report.factanal threshold options and custom table handling work", {
  d <- mtcars[, c("mpg", "disp", "hp", "drat", "wt", "qsec")]
  model <- stats::factanal(d, factors = 2, rotation = "varimax")

  # threshold = "max" assigns each variable to its strongest factor only
  txt_max <- as.character(report(model, threshold = "max"))
  expect_match(txt_max, "Strongest loadings by factor were:", fixed = TRUE)
  expect_match(
    txt_max,
    paste0(
      "Factor1 (SS loadings = 3.32, 55.29% of total variance): ",
      "wt (0.97), disp (0.86), mpg (-0.84), drat (-0.75)"
    ),
    fixed = TRUE
  )
  expect_match(txt_max, "Factor2 (SS loadings = 1.72, 28.71% of total variance): qsec (0.96), hp (-0.70)", fixed = TRUE)

  # High threshold produces explicit message instead of empty entry
  txt_hi <- as.character(report(model, threshold = 0.99))
  expect_match(txt_hi, "no loadings >= 0.99", fixed = TRUE)

  # Threshold 0 lists all variables
  txt_zero <- as.character(report(model, threshold = 0))
  expect_match(txt_zero, "Factor loadings were:", fixed = TRUE)
  expect_match(txt_zero, "qsec (-0.07)", fixed = TRUE)

  # Invalid threshold errors clearly
  expect_error(report(model, threshold = -0.1), "threshold")
  expect_error(report(model, threshold = 1.5), "threshold")
  expect_error(report(model, threshold = "invalid"), "threshold")

  # Reordered custom table drives factor order in report_text
  tab <- report_table(model)
  tab_reordered <- tab[, c("Variable", "Factor2", "Factor1", "Complexity", "Uniqueness")]
  txt_reordered <- as.character(report_text(model, table = tab_reordered))
  expect_match(txt_reordered, "(Factor2 = 28.71%, Factor1 = 55.29%)", fixed = TRUE)
  pos_f2 <- regexpr("- Factor2", txt_reordered, fixed = TRUE)[1L]
  pos_f1 <- regexpr("- Factor1", txt_reordered, fixed = TRUE)[1L]
  expect_lt(pos_f2, pos_f1)
})

test_that("report.fa supports psych::fa models across extraction methods and edge cases", {
  skip_if_not_installed("psych")
  d <- mtcars[, c("mpg", "disp", "hp", "drat", "wt", "qsec")]

  # ML extraction matches stats::factanal chi-square test
  fa_ml <- psych::fa(d, nfactors = 2, fm = "ml", rotate = "varimax")
  r_ml <- report(fa_ml)
  expect_s3_class(r_ml, "report")
  txt_ml <- as.character(r_ml)
  expect_match(
    txt_ml,
    "exploratory factor analysis (maximum likelihood extraction with varimax rotation)",
    fixed = TRUE
  )
  expect_match(txt_ml, "Chi2(4) = 5.56, p = 0.234", fixed = TRUE)
  expect_match(txt_ml, "TLI = 0.96 (satisfactory)", fixed = TRUE)
  expect_match(txt_ml, "RMSEA = 0.11 (90% CI [0.00, 0.31]; poor)", fixed = TRUE)
  expect_match(txt_ml, "RMSR = 0.02", fixed = TRUE)
  expect_match(txt_ml, "BIC = -8.30", fixed = TRUE)

  # Principal axis extraction
  fa_pa <- suppressWarnings(psych::fa(d, nfactors = 2, fm = "pa", rotate = "varimax"))
  expect_match(as.character(report_model(fa_pa)), "principal axis extraction with varimax rotation", fixed = TRUE)

  # 1-factor minres model
  fa1 <- psych::fa(d, nfactors = 1, rotate = "none")
  txt1 <- as.character(report(fa1))
  expect_match(txt1, "minimum residual extraction, unrotated", fixed = TRUE)
  expect_match(txt1, "extracting 1 factor. The factor accounted for 65.61% of the total variance.", fixed = TRUE)
  expect_match(txt1, "rejected the hypothesis that 1 factor is sufficient (Chi2(9) = 47.34, p < .001)", fixed = TRUE)

  # Correlation matrix without n.obs still reports RMSR cleanly
  fa_cor <- psych::fa(stats::cor(d), nfactors = 2, rotate = "varimax")
  txt_cor <- as.character(report(fa_cor))
  expect_false(grepl("n = NA", txt_cor, fixed = TRUE))
  expect_match(txt_cor, "sample size was not supplied (df = 4)", fixed = TRUE)
  expect_match(txt_cor, "RMSR = 0.01", fixed = TRUE)

  # Unnamed matrix uses Var 1..6 labels
  fa_un <- psych::fa(unname(as.matrix(d)), nfactors = 2, rotate = "varimax")
  expect_identical(report_table(fa_un)$Variable, paste("Var", seq_len(6L)))

  # psych::principal is not captured by report.fa()
  pc <- psych::principal(d, nfactors = 2, rotate = "none")
  expect_false(inherits(pc, "fa"))
})

test_that("report.fa supports oblique oblimin rotation via GPArotation", {
  skip_if_not_installed("psych")
  skip_if_not_installed("GPArotation")
  d <- mtcars[, c("mpg", "disp", "hp", "drat", "wt", "qsec")]
  set.seed(123)
  fa_obl <- psych::fa(d, nfactors = 2, rotate = "oblimin")

  r <- report(fa_obl)
  txt <- as.character(r)
  expect_match(txt, "minimum residual extraction with oblimin rotation", fixed = TRUE)
  expect_match(txt, "accounted for 83.74% of the total variance", fixed = TRUE)

  sum_tab <- summary(as.data.frame(r))
  expect_identical(sum_tab$Component, colnames(fa_obl$Vaccounted))
  expect_equal(sum_tab$SS_Loadings, as.numeric(fa_obl$Vaccounted["SS loadings", ]), tolerance = 1e-12)
  expect_equal(sum(sum_tab$SS_Loadings), sum(1 - fa_obl$uniquenesses), tolerance = 1e-10)
})

test_that("report.parameters_efa reports parameters::factor_analysis() rather than data.frame", {
  skip_if_not_installed("psych")
  d <- mtcars[, c("mpg", "disp", "hp", "drat", "wt", "qsec")]

  efa <- parameters::factor_analysis(d, n = 2, rotation = "varimax", sort = TRUE, threshold = "max")
  r <- report(efa)
  txt <- as.character(r)
  expect_match(txt, "exploratory factor analysis (minimum residual extraction with varimax rotation)", fixed = TRUE)
  expect_match(txt, "Strongest loadings by factor were:", fixed = TRUE)
  expect_false(grepl("The data contains", txt, fixed = TRUE))

  # Explicit threshold overrides attribute threshold
  txt_override <- as.character(report(efa, threshold = 0.5))
  expect_match(txt_override, "Loadings with an absolute value >= 0.50 were:", fixed = TRUE)

  # Stripped attributes still produce a valid EFA report
  efa_bare <- efa
  attr(efa_bare, "model") <- NULL
  attr(efa_bare, "summary") <- NULL
  txt_bare <- as.character(report(efa_bare))
  expect_match(
    txt_bare,
    "exploratory factor analysis (varimax rotation) on 6 variables, extracting 2 factors",
    fixed = TRUE
  )
  expect_identical(as.character(report_performance(efa_bare)), "")

  # Plain data.frame reporting is unchanged
  df_txt <- as.character(report(d))
  expect_match(df_txt, "The data contains 32 observations of the following 6 variables:", fixed = TRUE)
})
