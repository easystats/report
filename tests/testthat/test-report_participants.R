test_that("report_participants, argument gender works", {
  # Works when capitalized
  data <- data.frame(
    Age = c(22, 22, 54, 54, 8, 8, 42, 42),
    Gender = c("N", "N", "W", "M", "M", "M", "Non-Binary", "Non-Binary"),
    Condition = c("A", "A", "A", "A", "B", "B", "B", "B"),
    stringsAsFactors = FALSE
  )
  out <- report_participants(data)
  expect_identical(
    out,
    paste(
      "8 participants (Mean age = 31.5, SD = 19.0, range: [8, 54];",
      "Gender: 12.5% women, 37.5% men, 50.00% non-binary)"
    )
  )
  out <- report_participants(data, by = "Condition")
  expect_identical(
    out,
    paste(
      "For the 'Condition - A' group: 4 participants (Mean age = 38.0,",
      "SD = 18.5, range: [22, 54]; Gender: 25.0% women, 25.0% men,",
      "50.00% non-binary) and for the 'Condition - B' group: 4 participants",
      "(Mean age = 25.0, SD = 19.6, range: [8, 42]; Gender: 0.0% women,",
      "50.0% men, 50.00% non-binary)"
    )
  )
  # works when lowercase
  out <- report_participants(data, by = "Condition")
  expect_identical(
    out,
    paste(
      "For the 'Condition - A' group: 4 participants (Mean age = 38.0,",
      "SD = 18.5, range: [22, 54]; Gender: 25.0% women, 25.0% men,",
      "50.00% non-binary) and for the 'Condition - B' group: 4 participants",
      "(Mean age = 25.0, SD = 19.6, range: [8, 42]; Gender: 0.0% women,",
      "50.0% men, 50.00% non-binary)"
    )
  )
})

test_that("report_participants", {
  data <- data.frame(
    Age = c(22, 22, 54, 54, 8, 8),
    Sex = c("F", "F", "M", "M", "I", "I"),
    Gender = c("W", "W", "M", "M", "N", "N"),
    Participant = c("S1", "S1", "s2", "s2", "s3", "s3"),
    stringsAsFactors = FALSE
  )

  expect_snapshot(
    variant = "windows",
    report_participants(
      data,
      age = "Age",
      sex = "Sex",
      participant = "Participant"
    )
  )
  expect_snapshot(
    variant = "windows",
    report_participants(data, participant = "Participant", spell_n = TRUE)
  )

  expect_equal(
    nchar(report_participants(
      data,
      participant = "Participant",
      spell_n = TRUE
    )),
    160,
    ignore_attr = TRUE
  )

  data2 <- data.frame(
    Age = c(22, 22, 54, 54, 8, 8),
    Sex = c("F", "F", "M", "O", "F", "O"),
    Gender = c("W", "W", "M", "O", "W", "O"),
    stringsAsFactors = FALSE
  )

  expect_snapshot(
    variant = "windows",
    report_participants(data2)
  )

  data3 <- data.frame(
    Age = c(22, 82, NA, NA, NA, NA),
    Sex = c("F", "F", "", "", "NA", NA),
    Gender = c("W", "W", "", "", "NA", NA),
    stringsAsFactors = FALSE
  )

  expect_snapshot(
    variant = "windows",
    report_participants(data3)
  )

  # Add tests for education, country, race
  data4 <- data.frame(
    Education = c(0, 8, -3, -5, 3, 5, NA),
    Education2 = c(
      "Bachelor",
      "PhD",
      "Highschool",
      "Highschool",
      "Bachelor",
      "Bachelor",
      NA
    ),
    Country = c("USA", "Canada", "Canada", "India", "Germany", "USA", NA),
    Race = c("Black", NA, "White", "Asian", "Black", "Black", "White"),
    stringsAsFactors = FALSE
  )

  expect_snapshot(
    variant = "windows",
    report_participants(data4)
  )
  expect_snapshot(
    variant = "windows",
    report_participants(data4, education = "Education2")
  )
  expect_snapshot(
    variant = "windows",
    report_participants(data4, threshold = 15)
  )
})

test_that("report_participants test NAs no warning", {
  data <- data.frame(
    Age = c(22, 23, 54, 21, 8, 42),
    Sex = (c("Intersex", "F", "M", "M", "NA", NA)),
    Gender = (c("N", "W", "W", "M", "NA", NA)),
    Country = (c("USA", NA, "Canada", "Canada", "India", "Germany")),
    Education = factor(c(0, 8, -3, -5, 3, 5)),
    Race = c(LETTERS[1:5], NA)
  )
  expect_snapshot(
    variant = "windows",
    report_participants(data)
  )

  data <- data.frame(
    Age = factor(c(22, 23, 54, 21, 8, 42)),
    Sex = factor(c("Intersex", "F", "M", "M", "NA", NA)),
    Gender = factor(c("N", "W", "W", "M", "NA", NA)),
    Country = factor(c("USA", NA, "Canada", "Canada", "India", "Germany")),
    Education = factor(c(0, 8, -3, -5, 3, 5)),
    Race = factor(c(LETTERS[1:5], NA))
  )
  expect_snapshot(
    variant = "windows",
    report_participants(data, age = "Age", sex = "Sex")
  )
})

test_that("report_participants age as character", {
  data <- data.frame(
    Age = as.character(c(22, 22, 28, 11, 42, 52), stringsAsFactors = FALSE),
    stringsAsFactors = FALSE
  )
  expect_snapshot(
    variant = "windows",
    report_participants(data)
  )
})

test_that("report_participants different gender spellings", {
  data <- data.frame(
    Gender = c(
      "Man",
      "M",
      "Male",
      "Men",
      "Boy",
      "Guy",
      "Dude",
      "Lad",
      "Sir",
      "Woman",
      "W",
      "Female",
      "Women",
      "Girl",
      "Lady",
      "Miss",
      "Madam",
      "Dame",
      "Lass",
      NA
    ),
    stringsAsFactors = FALSE
  )
  expect_snapshot(
    variant = "windows",
    report_participants(data)
  )
})

test_that("report_participants, table output", {
  data <- data.frame(
    Age = c(22, 23, 54, 21, 8, NA),
    Sex = c("Intersex", "F", "M", "M", "F", NA),
    Gender = c("N", "W", "W", "M", "M", "M"),
    Country = c("USA", "USA", "USA", "Canada", "India", "USA"),
    stringsAsFactors = FALSE
  )
  # text output is unchanged
  expect_type(report_participants(data), "character")
  expect_length(report_participants(data), 1L)
  expect_null(attributes(report_participants(data)))

  rep <- report_participants(data, output = "table")
  expect_s3_class(rep, "report")
  # the text is the same as for the default output
  expect_identical(as.character(rep), report_participants(data))
  out <- as.data.frame(rep)
  expect_s3_class(out, "data.frame")
  expect_named(out, c("Variable", "Level", "Summary"))
  expect_identical(out$Summary[out$Variable == "Participants"], "6")
  expect_identical(
    out$Summary[out$Variable == "Age" & out$Level == "Mean (SD)"],
    "25.6 (17.0)"
  )
  expect_identical(
    out$Summary[out$Variable == "Age" & out$Level == "missing"],
    "1 (16.7%)"
  )
  expect_identical(
    out$Summary[out$Variable == "Sex"],
    c("2 (33.3%)", "2 (33.3%)", "1 (16.7%)", "1 (16.7%)")
  )
  expect_identical(
    out$Level[out$Variable == "Sex"],
    c("female", "male", "other", "missing")
  )
  expect_identical(
    out$Level[out$Variable == "Gender"],
    c("women", "men", "non-binary")
  )
  expect_identical(
    out$Level[out$Variable == "Country"],
    c("USA", "Canada", "India")
  )
  # rare countries are combined
  out2 <- as.data.frame(
    report_participants(data, threshold = 20, output = "table")
  )
  expect_identical(
    out2$Level[out2$Variable == "Country"],
    c("USA", "other")
  )
  expect_identical(
    out2$Summary[out2$Level == "other" & out2$Variable == "Country"],
    "2 (33.3%)"
  )
})

test_that("report_participants, table output with by and participants", {
  data <- data.frame(
    Age = c(22, 22, 54, 54, 8, 8, 42, 42),
    Sex = c("I", "I", "M", "M", "F", "F", "F", "F"),
    Participant = c("S1", "S1", "s2", "s2", "s3", "s3", "s4", "s4"),
    Condition = c("A", "A", "A", "A", "B", "B", "B", "B"),
    stringsAsFactors = FALSE
  )
  rep <- report_participants(
    data,
    participants = "Participant",
    by = "Condition",
    output = "table"
  )
  expect_s3_class(rep, "report")
  expect_identical(
    as.character(rep),
    report_participants(data, participants = "Participant", by = "Condition")
  )
  out <- as.data.frame(rep)
  expect_named(out, c("Group", "Variable", "Level", "Summary"))
  expect_identical(unique(out$Group), c("Condition - A", "Condition - B"))
  expect_identical(
    out$Summary[out$Variable == "Participants"],
    c("2", "2")
  )
  expect_identical(
    out$Summary[out$Variable == "Age" & out$Level == "Mean (SD)"],
    c("38.0 (22.6)", "25.0 (24.0)")
  )
  expect_error(report_participants(data, output = "html"))
})

test_that("report_participants, table output keeps missing values", {
  data <- data.frame(
    Age = c(22, NA, 54, NA),
    Sex = c("F", NA, "M", "M"),
    stringsAsFactors = FALSE
  )
  out <- as.data.frame(report_participants(data, output = "table"))
  expect_identical(
    out$Summary[out$Variable == "Age" & out$Level == "missing"],
    "2 (50.0%)"
  )
  expect_identical(
    out$Summary[out$Variable == "Sex" & out$Level == "missing"],
    "1 (25.0%)"
  )
})

test_that("report_participants, singular for one participant", {
  d <- data.frame(Age = c(20, 30, 40), Sex = c("F", "M", "F"), stringsAsFactors = FALSE)
  expect_match(
    suppressWarnings(report_participants(d[1, ], age = "Age", sex = "Sex")),
    "1 participant (",
    fixed = TRUE
  )
  expect_match(
    suppressWarnings(report_participants(d[1, ], age = "Age", sex = "Sex", spell_n = TRUE)),
    "One participant (",
    fixed = TRUE
  )
  expect_match(
    report_participants(d, age = "Age", sex = "Sex"),
    "3 participants (",
    fixed = TRUE
  )
})
