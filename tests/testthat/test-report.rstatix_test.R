skip_if_not_installed("rstatix")

test_that("report() supports rstatix t_test and wilcox_test", {
  x <- rstatix::t_test(ToothGrowth, len ~ supp)
  r <- report(x)
  expect_s3_class(r, "report")
  txt <- paste(as.character(r), collapse = " ")
  expect_match(txt, "The t-test gave the following comparisons", fixed = TRUE)
  expect_match(txt, "OJ vs. VC (t(55.31) = 1.92, p = 0.061", fixed = TRUE)
  expect_s3_class(report_table(x), "report_table")

  w <- rstatix::wilcox_test(ToothGrowth, len ~ supp, detailed = TRUE)
  txt <- paste(as.character(report(w)), collapse = " ")
  expect_match(txt, "Wilcoxon test", fixed = TRUE)
  expect_match(txt, "W = 575.50", fixed = TRUE)
  expect_match(txt, "difference = 4.00, 95% CI [-0.10, 8.50]", fixed = TRUE)
})

test_that("report() supports rstatix pairwise tests", {
  x <- rstatix::pairwise_t_test(ToothGrowth, len ~ dose)
  txt <- paste(as.character(report(x)), collapse = " ")
  expect_match(txt, "pairwise t-test", fixed = TRUE)
  expect_match(txt, "0.5 vs. 2 (p < .001, holm-adjusted p < .001", fixed = TRUE)
})

test_that("report() keeps the data frame report for other rstatix tests", {
  x <- rstatix::kruskal_test(ToothGrowth, len ~ dose)
  expect_match(
    paste(as.character(report(x)), collapse = " "),
    "The data contains 1 observations",
    fixed = TRUE
  )
})
