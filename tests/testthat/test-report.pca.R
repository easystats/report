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
  expect_match(txt, "PC1 explains 80.76% of the variance (eigenvalue = 4.04)", fixed = TRUE)
  expect_match(txt, "cyl (0.96)", fixed = TRUE)

  # princomp with the correlation matrix gives the same components
  pp <- princomp(d, cor = TRUE)
  expect_equal(
    attributes(report_table(pp))$variance$Variance,
    attributes(tab)$variance$Variance,
    tolerance = 1e-10
  )
  expect_match(as.character(report(pp)), "PC1 explains 80.76%", fixed = TRUE)
})

test_that("report parameters_pca", {
  skip_if_not_installed("parameters")
  pca <- parameters::principal_components(mtcars[, 1:5], n = 2)
  r <- report(pca)
  txt <- as.character(r)
  expect_match(txt, "extracted 2 components that explain 92.00% of the variance", fixed = TRUE)
  expect_match(txt, "PC1 explains 80.76% of the variance (eigenvalue = 4.04) and is defined by", fixed = TRUE)
  expect_false(grepl("No loading of", txt, fixed = TRUE))

  expect_identical(
    as.character(summary(r)),
    "A principal component analysis (PCA) of 5 variables extracted 2 components that explain 92.00% of the variance."
  )
  expect_identical(names(report_table(pca))[1:3], c("Variable", "PC1", "PC2"))

  # the threshold controls the named variables
  high <- as.character(report_text(pca, loading_threshold = 0.95))
  expect_match(high, "No loading of mpg, hp and drat reach 0.95.", fixed = TRUE)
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
})
