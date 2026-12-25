skip_if_not_installed("vegan")

test_that("report() supports vegan::adonis2()", {
  data(dune, dune.env, package = "vegan")
  set.seed(1)
  x <- vegan::adonis2(dune ~ Management, data = dune.env, permutations = 99)
  result <- report(x)
  table <- report_table(x)

  expect_s3_class(result, "report")
  expect_identical(table$Term, "Model")
  expect_identical(table$df, 3)
  expect_equal(table$R2, x$R2[1], tolerance = 1e-8)
  expect_equal(table$F, x$F[1], tolerance = 1e-8)
  expect_equal(table$p, x[["Pr(>F)"]][1], tolerance = 1e-8)
  expect_identical(attr(table, "permutations"), 99L)

  text <- as.character(report_text(x))
  expect_match(text, "PERMANOVA, 99 permutations", fixed = TRUE)
  expect_match(text, "Model explained 34.16% of the variance", fixed = TRUE)
  expect_match(text, "F(3, 16) = 2.77", fixed = TRUE)

  stats <- as.character(report_statistics(x))
  expect_match(stats, "R2 = 0.34, F(3, 16) = 2.77", fixed = TRUE)
})

test_that("report() reports every term of adonis2(by = 'terms')", {
  data(dune, dune.env, package = "vegan")
  set.seed(1)
  x <- vegan::adonis2(dune ~ Management + A1, data = dune.env, permutations = 99, by = "terms")
  table <- report_table(x)
  expect_identical(table$Term, c("Management", "A1"))
  expect_length(as.character(report_statistics(x)), 2L)
})

test_that("report() supports vegan::anosim()", {
  data(dune, dune.env, package = "vegan")
  set.seed(1)
  x <- vegan::anosim(dune, dune.env$Management, permutations = 99)
  table <- report_table(x)

  expect_s3_class(report(x), "report")
  expect_equal(table$R, x$statistic, tolerance = 1e-8)
  expect_equal(table$p, x$signif, tolerance = 1e-8)
  expect_identical(attr(table, "permutations"), 99L)
  expect_match(as.character(report_text(x)), "ANOSIM, 99 permutations", fixed = TRUE)
  expect_match(as.character(report_statistics(x)), "R = 0.", fixed = TRUE)
})
