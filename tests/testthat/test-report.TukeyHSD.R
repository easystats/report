test_that("Tukey HSD reports preserve terms, contrasts, and adjusted results", {
  model <- aov(breaks ~ wool + tension, data = warpbreaks)
  x <- TukeyHSD(model, ordered = TRUE, conf.level = 0.90)
  expected <- do.call(rbind, unname(x))
  result <- report(x)
  table <- report_table(x)

  expect_identical(as.report_table(result), table)
  expect_identical(table$Term, rep(names(x), vapply(x, nrow, integer(1))))
  expect_identical(table$Contrast, rownames(expected))
  expect_identical(table$Coefficient, unname(expected[, "diff"]))
  expect_identical(table$CI_low, unname(expected[, "lwr"]))
  expect_identical(table$CI_high, unname(expected[, "upr"]))
  expect_identical(table$p, unname(expected[, "p adj"]))
  expect_identical(table$CI, rep(0.90, nrow(expected)))
  expect_identical(attr(table, "ci"), 0.90)
  expect_identical(attr(table, "p_adjust"), "tukey")
  expect_named(
    format(table),
    c("Term", "Contrast", "Coefficient", "90% CI", "p")
  )
  expect_identical(as.report_table(result, summary = TRUE), table)
  expect_match(
    paste(capture.output(print(table)), collapse = "\n"),
    "90% CI",
    fixed = TRUE
  )
  expect_match(
    paste(
      capture.output(print(as.report_table(result, summary = TRUE))),
      collapse = "\n"
    ),
    "90% CI",
    fixed = TRUE
  )

  text <- as.character(result)
  expect_identical(as.character(report_text(x)), text)
  expect_identical(as.character(report_text(x, table = table)), text)
  expect_match(text, "Tukey-adjusted p", fixed = TRUE)
  expect_match(text, "90% CI", fixed = TRUE)
  expect_match(text, "wool: A-B", fixed = TRUE)
  expect_match(text, "tension: M-H", fixed = TRUE)
})

test_that("Tukey HSD text uses the confidence level of a supplied table", {
  model <- aov(breaks ~ wool + tension, data = warpbreaks)
  x <- TukeyHSD(model, conf.level = 0.90)
  x_other_ci <- TukeyHSD(model, conf.level = 0.85)
  table <- report_table(x_other_ci)

  expect_identical(
    as.character(report_text(x, table = table)),
    as.character(report_text(x_other_ci))
  )

  table <- report_table(x)
  attr(table, "ci") <- NULL
  expect_identical(
    as.character(report_text(x, table = table)),
    as.character(report_text(x))
  )
})
