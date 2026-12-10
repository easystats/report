test_that("print_md() and print_html() work for report text", {
  model <- lm(Sepal.Length ~ Petal.Length + Species, data = iris)
  r <- report(model)

  md <- print_md(r)
  expect_type(unclass(md), "character")
  expect_match(md, "We fitted a linear model", fixed = TRUE)
  # parameters are Markdown list items after a blank line
  expect_match(md, "Within this model:\n\n  - The effect of Petal Length", fixed = TRUE)
  expect_match(md, "p < .001", fixed = TRUE)
  expect_s3_class(md, "knit_asis")

  html <- print_html(r)
  expect_match(html, "<p>We fitted a linear model", fixed = TRUE)
  expect_match(html, "<ul>\n<li>The effect of Petal Length", fixed = TRUE)
  expect_match(html, "p &lt; .001", fixed = TRUE)
  expect_s3_class(html, "knit_asis")

  # elements of a report are available too
  expect_match(
    print_md(report_parameters(model)),
    "  - The effect of Species [versicolor]",
    fixed = TRUE
  )
  expect_match(
    print_html(report_performance(model)),
    "<p>The model explains",
    fixed = TRUE
  )
  expect_output(print(md), "We fitted a linear model", fixed = TRUE)
})

test_that("print_md() and print_html() work for report tables", {
  model <- lm(Sepal.Length ~ Petal.Length, data = iris)
  tab <- report_table(model)

  md <- print_md(tab)
  expect_match(md, "|Parameter", fixed = TRUE, all = FALSE)
  # the table is formatted like the output of format()
  expect_match(md, "Std. Coef. 95% CI", fixed = TRUE, all = FALSE)

  tab_htest <- report_table(t.test(mtcars$mpg ~ mtcars$am))
  md_htest <- print_md(tab_htest)
  expect_match(md_htest, "Table: Welch Two Sample t-test", fixed = TRUE, all = FALSE)
  expect_match(md_htest, "Alternative hypothesis: two.sided", fixed = TRUE, all = FALSE)

  skip_if_not_installed("tinytable")
  expect_s4_class(print_html(tab, backend = "tt"), "tinytable")
})
