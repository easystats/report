test_that("report.htest-fisher report", {
  TeaTasting <<-
    matrix(
      c(3, 1, 1, 3),
      nrow = 2,
      dimnames = list(
        Guess = c("Milk", "Tea"),
        Truth = c("Milk", "Tea")
      )
    )
  x <- fisher.test(TeaTasting, alternative = "greater")

  expect_snapshot(
    variant = "windows",
    report(x)
  )
})

test_that("report_effectsize() labels the effect sizes for Fisher's exact test", {
  TeaTasting <<- matrix(c(3, 1, 1, 3), nrow = 2)
  x <- fisher.test(TeaTasting)

  labels <- c(cohens_w = "Cohen's w", oddsratio = "Odds ratio", riskratio = "Risk ratio")
  for (type in names(labels)) {
    out <- as.character(report_effectsize(x, type = type))
    expect_match(out, paste0("[(](Adjusted )?", labels[[type]], " = [0-9.]+, 95% CI"))
  }
})
