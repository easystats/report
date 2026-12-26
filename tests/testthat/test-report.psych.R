skip_if_not_installed("psych")

test_that("report() supports psych::alpha()", {
  x <- suppressWarnings(psych::alpha(attitude, check.keys = FALSE))
  r <- report(x)
  expect_s3_class(r, "report")
  expect_match(
    paste(as.character(r), collapse = " "),
    paste(
      "Cronbach's alpha was 0.84 (standardized alpha = 0.84, average inter-item correlation = 0.43,",
      "95% CI [0.74, 0.92] (Feldt)) for 7 items."
    ),
    fixed = TRUE
  )
  expect_s3_class(report_table(x), "report_table")
})

test_that("report() supports psych::corr.test()", {
  x <- psych::corr.test(mtcars[, 1:3])
  txt <- paste(as.character(report(x)), collapse = " ")
  expect_match(
    txt,
    "mpg and cyl: r = -0.85, 95% CI [-0.93, -0.72], p < .001, holm-adjusted p < .001, n = 32",
    fixed = TRUE
  )
  tab <- report_table(x)
  expect_identical(tab$n, rep(32, 3))
})

test_that("report_table() keeps names, pairs and adjusted p-values of corr.test()", {
  # psych abbreviates variable names in the row names of its intervals
  dat <- iris[1:4]
  dat[1:5, 1] <- NA
  x <- psych::corr.test(dat, method = "spearman", alpha = 0.1)
  tab <- as.data.frame(report_table(x))
  expect_identical(tab$Parameter1[1:4], rep(c("Sepal.Length", "Sepal.Width"), c(3, 1)))
  for (i in seq_len(nrow(tab))) {
    pair <- c(tab$Parameter1[i], tab$Parameter2[i])
    ct <- suppressWarnings(cor.test(dat[[pair[1]]], dat[[pair[2]]], method = "spearman", exact = FALSE))
    expect_equal(tab$r[i], ct$estimate[[1]], tolerance = 1e-8)
    expect_identical(tab$n[i], sum(stats::complete.cases(dat[pair])) + 0)
  }
  expect_equal(tab$p_adjusted, stats::p.adjust(tab$p, "holm"), tolerance = 1e-8)
  txt <- as.character(report_text(x))
  expect_match(txt, "Spearman correlations gave", fixed = TRUE)
  expect_match(txt, "Sepal.Length and Sepal.Width: rho = ", fixed = TRUE)
  expect_match(txt, "90% CI", fixed = TRUE)
})

test_that("report() supports corr.test() with two sets of variables or without intervals", {
  x <- psych::corr.test(mtcars[1:2], mtcars[3:5])
  tab <- as.data.frame(report_table(x))
  expect_identical(tab$Parameter1, rep(c("mpg", "cyl"), 3))
  expect_identical(tab$Parameter2, rep(c("disp", "hp", "drat"), each = 2))
  expect_equal(tab$r, as.vector(cor(mtcars[1:2], mtcars[3:5])), tolerance = 1e-8)
  expect_equal(tab$p_adjusted, stats::p.adjust(tab$p, "holm"), tolerance = 1e-8)

  txt <- as.character(report(psych::corr.test(mtcars[1:3], ci = FALSE)))
  expect_match(txt, "mpg and cyl: r = -0.85, p < .001", fixed = TRUE)
})
