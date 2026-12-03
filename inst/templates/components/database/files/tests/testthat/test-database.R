test_that("database component does not embed credentials", {
  path <- file.path(testthat::test_path(), "..", "..", "R", "database.R")
  text <- paste(readLines(path, warn = FALSE), collapse = "\n")
  expect_false(grepl("password\\s*=\\s*['\"]", text, ignore.case = TRUE))
  expect_false(grepl("pwd\\s*=\\s*['\"]", text, ignore.case = TRUE))
})
