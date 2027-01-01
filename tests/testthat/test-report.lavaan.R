skip_if_not_installed("lavaan")
skip_on_cran() # lavaan SEM models can be computationally intensive

structure <- " ind60 =~ x1 + x2 + x3
  dem60 =~ y1 + y2 + y3
  dem60 ~ ind60 "

set.seed(123)
model <- lavaan::sem(structure, data = lavaan::PoliticalDemocracy)

# Specific reports
test_that("model-lavaan detailed report", {
  r <- report(model)
  expect_s3_class(r, "report")
  txt <- paste(as.character(r), collapse = " ")
  expect_match(
    txt,
    "We fitted a structural equation model (estimator = ML) to 75 observations.",
    fixed = TRUE
  )
  expect_match(txt, "2 latent variables (ind60, dem60)", fixed = TRUE)
  expect_match(txt, "6 factor loadings and 1 regression path", fixed = TRUE)
  expect_match(txt, "The loading of x1 on the latent variable ind60 is fixed to 1.00", fixed = TRUE)
  expect_match(
    txt,
    "The effect of ind60 on dem60 is statistically significant and positive (b = 1.37",
    fixed = TRUE
  )
  expect_match(txt, "The model is not significantly different from a baseline model", fixed = TRUE)
})

test_that("model-lavaan report_model, report_parameters and report_text", {
  expect_match(as.character(summary(report_model(model))), "N = 75", fixed = TRUE)
  params <- report_parameters(model)
  expect_length(params, 7)
  expect_match(
    as.character(params),
    "The loading of y2 on the latent variable dem60 is statistically significant and positive",
    fixed = TRUE
  )
  expect_match(as.character(report_text(model)), "Within this model:", fixed = TRUE)
})

test_that("model-lavaan performance text combines indices", {
  txt <- paste(as.character(report_performance(model)), collapse = " ")
  expect_length(gregexpr("baseline model", txt)[[1]], 1)
  expect_match(txt, "suggest a satisfactory fit", fixed = TRUE)
})

test_that("model-lavaan reports covariances and saturated models", {
  fit <- lavaan::sem(
    "ind60 =~ x1 + x2 + x3
     dem60 =~ y1 + y2 + y3
     dem60 ~ ind60
     y1 ~~ y2",
    data = lavaan::PoliticalDemocracy
  )
  expect_match(
    as.character(report_parameters(fit)),
    "The covariance between y1 and y2 is statistically non-significant and positive",
    fixed = TRUE
  )
  saturated <- lavaan::cfa("f =~ x1 + x2 + x3", data = lavaan::PoliticalDemocracy)
  expect_no_error(report(saturated))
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
