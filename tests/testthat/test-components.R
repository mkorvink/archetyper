test_that("components update the manifest and write files", {
  path <- new_path("archetyper-component-")
  quiet_create(path, profile = "minimal")
  suppressMessages(add_component(path, "database"))
  manifest <- jsonlite::read_json(fs::path(path, ".archetyper.json"), simplifyVector = TRUE)
  expect_true("database" %in% unlist(manifest$components))
  expect_true(fs::file_exists(fs::path(path, "R/database.R")))
  expect_true(suppressMessages(validate_project(path))$valid)
})

test_that("adding a component twice is a no-op", {
  path <- new_path()
  quiet_create(path, profile = "minimal")
  suppressMessages(add_component(path, "api"))
  expect_message(add_component(path, "api"), "already present")
})

test_that("conflicting component files are not overwritten by default", {
  path <- new_path()
  quiet_create(path, profile = "minimal")
  fs::dir_create(fs::path(path, "api"))
  writeLines("mine", fs::path(path, "api/plumber.R"))
  expect_error(add_component(path, "api"), class = "archetyper_conflict")
  expect_equal(readLines(fs::path(path, "api/plumber.R")), "mine")
  suppressMessages(add_component(path, "api", overwrite = TRUE))
  expect_false(identical(readLines(fs::path(path, "api/plumber.R")), "mine"))
})

test_that("directories without a manifest are rejected", {
  path <- fs::dir_create(fs::file_temp())
  withr::defer(unlink(path, recursive = TRUE))
  expect_error(add_component(path, "api"), class = "archetyper_no_manifest")
})

test_that("the database component contains no credentials", {
  path <- new_path()
  quiet_create(path, profile = "minimal")
  suppressMessages(add_component(path, "database"))
  text <- paste(readLines(fs::path(path, "R/database.R")), collapse = "\n")
  expect_false(grepl("password\\s*=\\s*['\"]", text, ignore.case = TRUE))
  expect_true(grepl("Sys.getenv", text, fixed = TRUE))
})
