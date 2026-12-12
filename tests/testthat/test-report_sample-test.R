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
  # tables larger than 2x2 always use the chi-squared test
  expect_identical(
    p_col(out, "cyl [4]"),
    fp(suppressWarnings(chisq.test(table(d$cyl, d$am))$p.value))
  )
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

test_that("report_sample(test = TRUE) uses Fisher's test for sparse 2x2 tables (#72)", {
  d <- data.frame(
    g = factor(rep(c("a", "b"), each = 8)),
    f = factor(c(rep("x", 7), "y", "x", rep("y", 7)))
  )
  tab <- table(d$f, d$g)
  expect_true(any(suppressWarnings(chisq.test(tab))$expected < 5))
  out <- report_sample(d, by = "g", test = TRUE)
  expect_identical(
    out$p[grepl("f [y]", out$Variable, fixed = TRUE)],
    insight::format_p(fisher.test(tab)$p.value, name = NULL)
  )
})

test_that("report_sample(test = TRUE) handles non-factor categorical and date columns (#72)", {
  d <- data.frame(
    g = rep(c("a", "b"), each = 6),
    l = c(TRUE, TRUE, FALSE, TRUE, FALSE, FALSE, FALSE, FALSE, TRUE, FALSE, TRUE, TRUE),
    s = rep(c("u", "v", "w"), 4),
    day = as.Date("2026-01-01") + c(0:5, 3:8),
    stringsAsFactors = FALSE
  )
  g <- factor(d$g)
  fp <- function(p) insight::format_p(p, name = NULL)
  # logical and character columns are tested as factors, dates as numeric
  p_l <- report:::.report_sample_test(report:::.report_sample_test_input(d$l), g, "mean")
  expect_identical(p_l, suppressWarnings(chisq.test(table(d$l, d$g))$p.value))
  p_day <- report:::.report_sample_test(report:::.report_sample_test_input(d$day), g, "mean")
  expect_identical(p_day, t.test(as.numeric(d$day) ~ g)$p.value)
  # the number of rows is at least one for every input type
  p <- report:::.report_sample_pvalues(d, c("l", "s", "day"), data.frame(g = g), "mean")
  expect_length(p, 1L + 3L + 1L)
  expect_identical(p[3:4], c("", ""))
  # a character column goes through report_sample()
  out <- report_sample(d[c("g", "s")], by = "g", test = TRUE)
  expect_identical(
    out$p[1],
    fp(suppressWarnings(chisq.test(table(d$s, d$g))$p.value))
  )
})

test_that("report_sample() summarizes logical columns as binary factors (#72)", {
  d <- data.frame(
    g = rep(c("a", "b"), each = 8L),
    flag = c(rep(TRUE, 9L), rep(FALSE, 7L)),
    stringsAsFactors = FALSE
  )
  d_factor <- transform(d, flag = factor(flag, levels = c(FALSE, TRUE)))
  out <- report_sample(d, by = "g", test = TRUE)
  expected_p <- stats::fisher.test(table(d$flag, d$g))$p.value

  expect_identical(out, report_sample(d_factor, by = "g", test = TRUE))
  expect_identical(out$p, insight::format_p(expected_p, name = NULL))
  expect_identical(report_sample(d, by = "g"), report_sample(d_factor, by = "g"))
})

test_that("report_sample(test = TRUE) warns with the variable name if a test fails (#72)", {
  d <- data.frame(g = rep(c("a", "b"), each = 5), x = 1, stringsAsFactors = FALSE)
  expect_warning(
    report_sample(d, by = "g", test = TRUE),
    "Could not compute the test for `x`"
  )
  out <- suppressWarnings(report_sample(d, by = "g", test = TRUE))
  expect_identical(out$p, "")
})
