test_that("the software paper has no empty sections and names existing functions (#47)", {
  skip_on_cran()
  path <- testthat::test_path("..", "..", "paper", "paper.md")
  skip_if_not(file.exists(path), "paper folder not available")
  lines <- readLines(path, encoding = "UTF-8")

  # every section has text
  heading <- grep("^# ", lines)
  for (i in seq_along(heading)) {
    end <- if (i < length(heading)) heading[i + 1] - 1 else length(lines)
    if (lines[heading[i]] != "# References") {
      body <- lines[seq(heading[i] + 1, end)]
      expect_true(any(nzchar(trimws(body))), info = lines[heading[i]])
    }
  }
  # the summary is a complete sentence
  summary_line <- lines[grep("^# Summary", lines) + 2]
  expect_match(summary_line, "[.]$")

  # every function with () in the features section is exported
  txt <- paste(lines, collapse = "\n")
  fns <- unique(regmatches(txt, gregexpr("`[A-Za-z_.]+[(][)]`", txt))[[1]])
  fns <- gsub("[`()]", "", fns)
  fns <- setdiff(fns, c("report.default", "as.data.frame", "summary"))
  expect_gt(length(fns), 10)
  expect_true(all(fns %in% getNamespaceExports("report")), info = toString(setdiff(fns, getNamespaceExports("report"))))
})
