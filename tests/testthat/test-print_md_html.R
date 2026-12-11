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

test_that("empty report text gives an empty string, not NA", {
  expect_identical(report:::.report_text_markdown(character(0)), "")
  expect_identical(report:::.report_text_markdown(c("", "  ")), "")
  expect_identical(report:::.report_text_html(report:::.report_text_markdown("")), "")
})
