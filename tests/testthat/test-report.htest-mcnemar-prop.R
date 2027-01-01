test_that("report.htest works for mcnemar.test() (#257)", {
  tab <- matrix(
    c(794, 86, 150, 570),
    nrow = 2,
    dimnames = list("1st" = c("Approve", "Disapprove"), "2nd" = c("Approve", "Disapprove"))
  )
  test <- mcnemar.test(tab)
  txt <- as.character(report(test))

  expect_match(txt, "McNemar's Chi-squared test with continuity correction", fixed = TRUE)
  # statistic and p-value of the test object
  expect_match(txt, sprintf("chi2 = %s", insight::format_value(unname(test$statistic))), fixed = TRUE)
  expect_match(txt, "p < .001", fixed = TRUE)
  # without the table, the effect size is omitted
  expect_false(grepl("Cohen's g", txt, fixed = TRUE))
  expect_s3_class(report_table(test), "report_table")

  # Cohen's g = |b / (b + c) - 0.5| with b = 86 and c = 150. The table must
  # be found by the data name.
  assign("tab", tab, envir = globalenv())
  withr::defer(rm("tab", envir = globalenv()))
  txt <- as.character(report(test))
  g <- abs(86 / (86 + 150) - 0.5)
  expect_match(txt, sprintf("Cohen's g = %s", insight::format_value(g)), fixed = TRUE)
  expect_match(txt, "Cohen's (1988)", fixed = TRUE)
  expect_s3_class(report_table(test), "report_table")
})

test_that("report.htest works for prop.test() with two groups (#257)", {
  test <- prop.test(c(15, 25), c(50, 50))
  txt <- as.character(report(test))

  expect_match(txt, "2-sample test for equality of proportions", fixed = TRUE)
  expect_match(txt, "proportions = 0.300 and 0.500", fixed = TRUE)
  # difference of the proportions, with the CI of the test
  expect_match(txt, "difference = -0.200, 95% CI [-0.408, 0.008]", fixed = TRUE)
  expect_match(
    txt,
    sprintf(
      "chi2(1) = %s, p = %s",
      insight::format_value(unname(test$statistic)),
      insight::format_value(test$p.value, digits = 3)
    ),
    fixed = TRUE
  )
  # Cohen's h = 2 asin(sqrt(p1)) - 2 asin(sqrt(p2)) and CI from effectsize
  h <- 2 * asin(sqrt(0.3)) - 2 * asin(sqrt(0.5))
  expect_match(txt, sprintf("Cohen's h = %s", insight::format_value(h)), fixed = TRUE)
  es <- effectsize::cohens_h(rbind(c(15, 25), c(35, 25)))
  expect_match(
    txt,
    insight::format_ci(es$CI_low, es$CI_high, 0.95),
    fixed = TRUE
  )

  # the difference in the table has the sign of the CI
  tab <- report_table(test)
  expect_equal(tab$Difference, -0.2)
})

test_that("report.htest works for prop.test() with one group (#257)", {
  test <- prop.test(30, 100, p = 0.4)
  txt <- as.character(report(test))
  expect_match(txt, "1-sample proportions test", fixed = TRUE)
  expect_match(txt, "proportion = 0.300, 95% CI [0.215, 0.401]", fixed = TRUE)
  expect_match(
    txt,
    sprintf("chi2(1) = %s, p = 0.052", insight::format_value(unname(test$statistic))),
    fixed = TRUE
  )
  expect_false(grepl("Cohen's h", txt, fixed = TRUE))
})

test_that("report.htest for prop.test() on a table omits the effect size", {
  test <- prop.test(matrix(c(15, 35, 25, 25), ncol = 2, byrow = TRUE))
  txt <- as.character(suppressWarnings(report(test)))
  expect_match(txt, "chi2(1) = 3.38", fixed = TRUE)
  expect_false(grepl("Cohen's h", txt, fixed = TRUE))
})

test_that(".parse_counts() parses numbers without evaluating the string", {
  expect_identical(report:::.parse_counts("c(15, 25)"), c(15, 25))
  expect_identical(report:::.parse_counts("15, 25"), c(15, 25))
  expect_identical(report:::.parse_counts("30"), 30)
  expect_null(report:::.parse_counts("x"))
  expect_null(report:::.parse_counts("c(15, )"))
  expect_null(report:::.parse_counts("1.2.3"))
  expect_null(report:::.prop_counts(list(data.name = "c(15, 25) out of 50")))
})
