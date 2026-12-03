test_that("validation detects missing and modified files", {
  path <- new_path()
  quiet_create(path, profile = "minimal")
  expect_true(suppressMessages(validate_project(path))$valid)

  writeLines("edited", fs::path(path, "R/functions.R"))
  expect_warning(strict <- validate_project(path), "not satisfied")
  expect_false(strict$valid)
  expect_equal(strict$status$status[strict$status$path == "R/functions.R"], "modified")
  expect_true(suppressMessages(validate_project(path, strict = FALSE))$valid)

  unlink(fs::path(path, "_targets.R"))
  expect_warning(missing <- validate_project(path, strict = FALSE), "_targets.R")
  expect_false(missing$valid)
})

test_that("validation never rewrites project files", {
  path <- new_path()
  quiet_create(path, profile = "minimal")
  writeLines("edited", fs::path(path, "R/functions.R"))
  before <- tools::md5sum(fs::dir_ls(path, recurse = TRUE, type = "file", all = TRUE))
  suppressWarnings(validate_project(path))
  after <- tools::md5sum(fs::dir_ls(path, recurse = TRUE, type = "file", all = TRUE))
  expect_identical(before, after)
})

test_that("the manifest records the template version and stale templates are reported", {
  path <- new_path()
  quiet_create(path, profile = "minimal")
  manifest_path <- fs::path(path, ".archetyper.json")
  manifest <- jsonlite::read_json(manifest_path)
  expect_equal(manifest$template_version, as.character(utils::packageVersion("archetyper")))
  manifest$template_version <- "0.0.1"
  jsonlite::write_json(manifest, manifest_path, auto_unbox = TRUE)
  expect_message(result <- validate_project(path), "older than")
  expect_true(result$template_stale)
  expect_true(result$valid)
})

test_that("the print method summarizes the result", {
  path <- new_path()
  quiet_create(path, profile = "minimal")
  result <- suppressMessages(validate_project(path))
  expect_output(print(result), "Valid archetyper project")
})
