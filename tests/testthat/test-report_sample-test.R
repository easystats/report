test_that("report_sample(test = TRUE) matches the stats tests (#72)", {
  d <- mtcars
  d$am <- factor(d$am)
  d$cyl <- factor(d$cyl)
  d$vs <- factor(d$vs)
  fp <- function(p) insight::format_p(p, name = NULL)
  p_col <- function(out, pattern) out$p[grepl(pattern, out$Variable, fixed = TRUE)]

  # two groups, mean: Welch t-test. Categorical: Fisher (expected < 5), or
  # chi-squared with continuity correction otherwise
  out <- report_sample(d[c("mpg", "cyl", "vs", "am")], by = "am", test = TRUE)
  expect_identical(
    colnames(out),
    c("Variable", "0 (n=19)", "1 (n=13)", "Total (n=32)", "p")
  )
  expect_identical(p_col(out, "mpg"), fp(t.test(mpg ~ am, d)$p.value))
  expect_identical(p_col(out, "cyl [4]"), fp(fisher.test(table(d$cyl, d$am))$p.value))
  tab_vs <- table(d$vs, d$am)
  expect_true(all(chisq.test(tab_vs)$expected >= 5))
  expect_identical(p_col(out, "vs [1]"), fp(chisq.test(tab_vs)$p.value))
  # only the first level of a factor shows the p-value
  expect_identical(p_col(out, "cyl [6]"), "")

  # more than two groups, mean: Welch ANOVA
  out <- report_sample(d[c("mpg", "hp", "am", "cyl")], by = "cyl", test = TRUE)
  expect_identical(p_col(out, "mpg"), fp(oneway.test(mpg ~ cyl, d)$p.value))
  # median: Wilcoxon / Kruskal-Wallis
  out <- report_sample(
    d[c("hp", "am", "cyl")],
    by = "cyl",
    centrality = "median",
    test = TRUE
  )
  expect_identical(p_col(out, "hp"), fp(kruskal.test(hp ~ cyl, d)$p.value))
  out <- suppressWarnings(
    report_sample(d[c("hp", "am")], by = "am", centrality = "median", test = TRUE)
  )
  expect_identical(
    p_col(out, "hp"),
    fp(suppressWarnings(wilcox.test(hp ~ am, d)$p.value))
  )

  # default is unchanged
  expect_false("p" %in% colnames(report_sample(d[c("mpg", "am")], by = "am")))
})

test_that("report_sample(test = TRUE) errors without groups or with weights (#72)", {
  expect_error(report_sample(iris, test = TRUE), "requires the argument `by`")
  expect_error(
    report_sample(iris, by = "Species", weights = "Sepal.Width", test = TRUE),
    "not available for weighted"
  )
})
