test_that(".text_effectsize names published rules", {
  expect_identical(
    report:::.text_effectsize("cohen1988"),
    "Effect sizes were labelled following Cohen's (1988) recommendations."
  )
  expect_identical(
    report:::.text_effectsize("cohen1992"),
    "Effect sizes were labelled following Cohen's (1992) recommendations."
  )
  expect_identical(
    report:::.text_effectsize("sawilowsky2009"),
    "Effect sizes were labelled following Sawilowsky's (2009) recommendations."
  )
  expect_identical(report:::.text_effectsize(NULL), "")
})

test_that(".text_effectsize reports custom rules as such, #458", {
  custom <- "Effect sizes were labelled following a custom set of rules."
  expect_identical(report:::.text_effectsize("Unknown"), custom)
  expect_identical(report:::.text_effectsize("Custom"), custom)
  expect_identical(report:::.text_effectsize(NA_character_), custom)
})

test_that("report() reports custom rules of t-tests as such, #458", {
  skip_if_not_installed("effectsize")
  out <- report(
    t.test(formula = extra ~ group, data = sleep),
    rules = effectsize::rules(1, c("tiny", "yeah okay"), name = "Unknown")
  )
  text <- paste(as.character(out), collapse = " ")
  expect_match(text, "a custom set of rules", fixed = TRUE)
  expect_false(grepl("following  recommendations", text, fixed = TRUE))
})

test_that("report() names Cohen's (1992) rules for Kruskal-Wallis tests", {
  skip_if_not_installed("effectsize")
  d <- mtcars
  d$cyl <- factor(d$cyl)
  x <- kruskal.test(mpg ~ cyl, data = d)
  out <- report(x, data = d, rules = "cohen1992", verbose = FALSE)
  text <- paste(as.character(out), collapse = " ")
  expect_match(text, "Cohen's (1992) recommendations", fixed = TRUE)
})
