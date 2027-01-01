skip_if_not_installed("correlation")

test_that("report works for correlation::cor_test() (#248)", {
  fv <- insight::format_value

  # Pearson, compared to stats::cor.test()
  ct <- cor.test(mtcars$mpg, mtcars$wt)
  txt <- as.character(report(correlation::cor_test(mtcars, "mpg", "wt")))
  expect_match(txt, "Pearson's product-moment correlation between mpg and wt is negative", fixed = TRUE)
  expect_match(txt, sprintf("r = %s", fv(unname(ct$estimate))), fixed = TRUE)
  expect_match(txt, insight::format_ci(ct$conf.int[1], ct$conf.int[2], 0.95), fixed = TRUE)
  expect_match(txt, sprintf("t(30) = %s, p < .001, n = 32", fv(unname(ct$statistic))), fixed = TRUE)

  # Spearman
  ct <- suppressWarnings(
    cor.test(mtcars$mpg, mtcars$wt, method = "spearman", exact = FALSE)
  )
  txt <- as.character(report(correlation::cor_test(mtcars, "mpg", "wt", method = "spearman")))
  expect_match(txt, sprintf("rho = %s", fv(unname(ct$estimate))), fixed = TRUE)
  expect_match(txt, sprintf("S = %s, p < .001", fv(unname(ct$statistic))), fixed = TRUE)

  # Kendall
  ct <- suppressWarnings(
    cor.test(mtcars$mpg, mtcars$wt, method = "kendall", exact = FALSE)
  )
  txt <- as.character(report(correlation::cor_test(mtcars, "mpg", "wt", method = "kendall")))
  expect_match(txt, sprintf("tau = %s", fv(unname(ct$estimate))), fixed = TRUE)
  expect_match(txt, sprintf("z = %s, p < .001", fv(unname(ct$statistic))), fixed = TRUE)
})

test_that("report works for correlation::correlation() (#248)", {
  r <- correlation::correlation(mtcars[1:3])
  txt <- as.character(report(r))
  # one sentence per pair
  expect_identical(lengths(regmatches(txt, gregexpr("correlation between", txt, fixed = TRUE))), 3L)
  ct <- cor.test(mtcars$cyl, mtcars$disp)
  expect_match(txt, sprintf("r = %s", insight::format_value(unname(ct$estimate))), fixed = TRUE)
  expect_match(txt, "adjusted using the holm method", fixed = TRUE)
  expect_s3_class(report_table(r), "report_table")

  # a single pair has nothing to adjust
  txt <- as.character(report(correlation::correlation(mtcars[1:2])))
  expect_false(grepl("adjusted", txt, fixed = TRUE))
})

test_that("report names the group of grouped correlations", {
  grouped <- datawizard::data_group(iris[c("Sepal.Length", "Sepal.Width", "Species")], "Species")
  r <- correlation::correlation(grouped)
  txt <- as.character(report(r))
  expect_match(txt, "Sepal.Width in group setosa is positive", fixed = TRUE)
  expect_match(txt, sprintf("r = %s", insight::format_value(r$r[1L])), fixed = TRUE)
})
