test_that("the demo is generated with demo files recorded in the manifest", {
  path <- new_path("archetyper-demo-")
  suppressMessages(create_demo(path))
  expect_true(fs::file_exists(fs::path(path, "DATA_GENERATING_MECHANISM.md")))
  expect_true(fs::file_exists(fs::path(path, "tests/testthat/test-invalidation.R")))
  expect_true(fs::file_exists(fs::path(path, "tests/testthat/test-data-contract.R")))
  result <- suppressMessages(validate_project(path))
  expect_true(result$valid)
  expect_true("tests/testthat/test-invalidation.R" %in% result$status$path)
})

test_that("run = TRUE fails early when a required package is missing", {
  local_mocked_bindings(has_package = function(package) FALSE)
  path <- new_path()
  expect_error(create_demo(path, run = TRUE), class = "archetyper_missing_dependency")
  expect_false(fs::dir_exists(path))
})

test_that("the generated demo passes its own tests and linter", {
  skip_on_cran()
  for (pkg in c(
    "callr", "targets", "tarchetypes", "lintr", "dplyr", "tibble", "rsample",
    "yardstick", "glmnet", "ggplot2"
  )) {
    skip_if_not_installed(pkg)
  }
  path <- new_path("archetyper-demo-run-")
  suppressMessages(create_demo(path))
  result <- callr::r(
    function(project) {
      setwd(project)
      tests <- as.data.frame(
        testthat::test_dir("tests/testthat", reporter = "silent", stop_on_failure = FALSE)
      )
      list(
        problems = sum(tests$failed) + sum(tests$error),
        lints = sum(vapply(c("R", "tests"), function(d) length(lintr::lint_dir(d)), integer(1)))
      )
    },
    args = list(project = as.character(path))
  )
  expect_equal(result$problems, 0L)
  expect_equal(result$lints, 0L)
})
