skip_if_not_installed("lavaan")
skip_on_cran() # lavaan SEM models can be computationally intensive

structure <- " ind60 =~ x1 + x2 + x3
  dem60 =~ y1 + y2 + y3
  dem60 ~ ind60 "

set.seed(123)
model <- lavaan::sem(structure, data = lavaan::PoliticalDemocracy)

# Specific reports
test_that("model-lavaan detailed report", {
  expect_snapshot(variant = "windows", report(model))
})

test_that("model-lavaan detailed table", {
  table <- report_table(model)
  expect_equal(
    table$Fit[table$Parameter == "GFI" & !is.na(table$Parameter)],
    as.numeric(lavaan::fitMeasures(model, "gfi")),
    tolerance = 1e-12
  )

  # GFI varies across supported lavaan versions. Compare it to the fitted model
  # above, then normalize only that value in the printed-table snapshot.
  expect_snapshot(
    variant = "windows",
    print(table),
    transform = function(lines) {
      sub(
        "^(\\s*GFI\\s+\\|.*\\|\\s*)[-0-9.]+\\s*$",
        "\\1<GFI>",
        lines,
        perl = TRUE
      )
    }
  )
})

test_that("model-lavaan detailed performance", {
  performance <- report_performance(model)
  gfi_text <- grep(
    "\\bGFI \\(",
    as.character(performance),
    value = TRUE,
    perl = TRUE
  )
  expect_length(gfi_text, 1)
  gfi <- sub(".*\\bGFI \\(([-0-9.]+).*", "\\1", gfi_text, perl = TRUE)
  expect_equal(
    as.numeric(gfi),
    round(as.numeric(lavaan::fitMeasures(model, "gfi")), 2),
    tolerance = 1e-12
  )

  expect_snapshot(
    variant = "windows",
    print(performance),
    transform = function(lines) {
      sub("\\bGFI \\([-0-9.]+", "GFI (<GFI>", lines, perl = TRUE)
    }
  )
})

test_that("report_modification_indices", {
  m <- lavaan::sem(
    "ind60 =~ x1 + x2 + x3
     dem60 =~ y1 + y2 + y3 + y4
     dem60 ~ ind60",
    data = lavaan::PoliticalDemocracy
  )
  mi <- lavaan::modindices(m, sort. = TRUE)

  r <- report_modification_indices(m, threshold = 5)
  expect_s3_class(r, "report_text")
  expect_shape(attributes(r)$table, nrow = sum(mi$mi >= 5))
  expect_match(as.character(r), "3 modification indices are larger than 5", fixed = TRUE)
  expect_match(as.character(r), "y1 ~~ y3 (MI = 9.99", fixed = TRUE)
  expect_match(as.character(summary(r)), "y1 ~~ y3 (MI = 9.99", fixed = TRUE)

  # n_max limits the named parameters
  r1 <- report_modification_indices(m, threshold = 5, n_max = 1)
  expect_match(as.character(r1), "The largest is y1 ~~ y3", fixed = TRUE)
  expect_false(grepl("y2 ~~ y4", as.character(r1), fixed = TRUE))

  expect_error(report_modification_indices(m, n_max = 0), "at least 1", fixed = TRUE)

  # nothing above the threshold
  expect_identical(
    as.character(report_modification_indices(m, threshold = 100)),
    "No modification index is larger than 100."
  )
})
