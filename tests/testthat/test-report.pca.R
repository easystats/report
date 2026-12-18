test_that("report prcomp and princomp", {
  d <- mtcars[, 1:5]
  pc <- prcomp(d, scale. = TRUE)
  r <- report(pc)
  tab <- report_table(pc)

  expect_s3_class(r, "report")
  expect_identical(as.report_table(r), tab)
  expect_equal(
    attributes(tab)$variance$Eigenvalues,
    unname(pc$sdev^2),
    tolerance = 1e-12
  )
  expect_equal(
    abs(tab$PC1),
    abs(unname(cor(d, pc$x[, 1]))[, 1]),
    tolerance = 1e-10
  )
  txt <- as.character(r)
  expect_match(txt, "principal component analysis (PCA) of 5 variables extracted 5 components", fixed = TRUE)
  expect_match(txt, "PC1 explains ", fixed = TRUE)
  expect_match(txt, "of the variance (eigenvalue = ", fixed = TRUE)
  expect_match(txt, "and is defined by cyl", fixed = TRUE)

  # princomp with the correlation matrix gives the same components
  pp <- princomp(d, cor = TRUE)
  expect_equal(
    attributes(report_table(pp))$variance$Variance,
    attributes(tab)$variance$Variance,
    tolerance = 1e-10
  )
  expect_match(as.character(report(pp)), "PC1 explains ", fixed = TRUE)
})

test_that("PCA reports reuse a supplied table", {
  pca <- stats::prcomp(mtcars[, 1:5], scale. = TRUE)
  tab <- report_table(pca)
  variance <- attr(tab, "variance")
  variance$Eigenvalues[1L] <- 2
  tab$PC1 <- -tab$PC1
  tab <- tab[c("Variable", "PC2", "PC1", "PC3", "PC4", "PC5")]
  attr(tab, "variance") <- variance
  r <- report(pca, table = tab, loading_threshold = 0.95)

  expect_identical(as.report_table(r), tab)
  loading <- insight::format_value(tab$PC1[tab$Variable == "cyl"])
  expect_match(as.character(r), paste0("cyl (", loading, ")"), fixed = TRUE)
  pct <- insight::format_value(variance$Variance[variance$Component == "PC2"] * 100)
  expect_match(as.character(r), paste0("PC2 explains ", pct, "%"), fixed = TRUE)
  expect_identical(
    as.character(r),
    as.character(report_text(pca, table = tab, loading_threshold = 0.95))
  )
  expect_false(identical(
    as.character(r),
    as.character(report(pca, loading_threshold = 0.95))
  ))
  expect_identical(report(pca), report(pca, table = NULL))
  expect_identical(
    as.character(report(pca, 0.95)),
    as.character(report(pca, loading_threshold = 0.95))
  )
})

test_that("PCA reports label variables in unnamed matrices", {
  named <- as.matrix(mtcars[, 1:5])
  unnamed <- unname(named)
  fitters <- list(
    function(x) prcomp(x, scale. = TRUE),
    function(x) princomp(x, cor = TRUE)
  )

  for (fit in fitters) {
    pca <- fit(unnamed)
    tab <- report_table(pca)
    named_tab <- report_table(fit(named))

    expect_identical(tab$Variable, c("Var 1", "Var 2", "Var 3", "Var 4", "Var 5"))
    expect_identical(named_tab$Variable, colnames(named))
    expect_equal(tab[-1], named_tab[-1], tolerance = 1e-12)
    expect_match(as.character(report_text(pca)), "Var 1", fixed = TRUE)
  }
})

test_that("report parameters_pca", {
  skip_if_not_installed("parameters")
  pca <- parameters::principal_components(mtcars[, 1:5], n = 2)
  r <- report(pca)
  txt <- as.character(r)
  expect_match(txt, "extracted 2 components that explain ", fixed = TRUE)
  expect_match(txt, "PC1 explains ", fixed = TRUE)
  expect_false(grepl("No loading of", txt, fixed = TRUE))

  expect_match(
    as.character(summary(r)),
    "A principal component analysis (PCA) of 5 variables extracted 2 components that explain ",
    fixed = TRUE
  )
  tab <- report_table(pca)
  variance <- attr(tab, "variance")
  reference <- attr(pca, "summary")
  expect_identical(names(tab)[1:3], c("Variable", "PC1", "PC2"))
  expect_identical(variance$Eigenvalues, reference$Eigenvalues)
  expect_identical(variance$Variance, reference$Variance)
  expect_identical(variance$Variance_Cumulative, cumsum(reference$Variance))

  # the threshold controls the named variables
  high <- as.character(report_text(pca, loading_threshold = 0.95))
  expect_match(high, "No loading of mpg, hp and drat reach ", fixed = TRUE)
})

test_that("report psych::principal with rotation", {
  skip_if_not_installed("psych")
  skip_if_not_installed("GPArotation")
  pca <- parameters::model_parameters(
    psych::principal(mtcars[, 1:5], nfactors = 2, rotate = "varimax")
  )
  txt <- as.character(report(pca))
  expect_match(txt, "PCA) with varimax rotation of 5 variables", fixed = TRUE)
  expect_match(txt, "RC1 explains", fixed = TRUE)
  expect_no_match(txt, "eigenvalue =", fixed = TRUE)
})
