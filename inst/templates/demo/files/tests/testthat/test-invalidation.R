# Builds and inspects in clean R processes (targets default) so hashes are
# comparable. Copies the project to a scratch directory, builds the model pipeline, applies a
# controlled change, and asserts which targets become outdated. The assertions
# use targets metadata, not execution timing.

build_scratch_project <- function() {
  project <- tempfile("project-copy-")
  dir.create(project)
  file.copy(
    project_file(c("_targets.R", "R", "config", "reports")),
    project,
    recursive = TRUE
  )
  store <- file.path(project, "_store")
  withr::local_dir(project, .local_envir = parent.frame())
  withr::defer(unlink(project, recursive = TRUE), envir = parent.frame())
  targets::tar_make(
    names = c("metrics", "calibration"),
    store = store,
    reporter = "silent"
  )
  list(project = project, store = store)
}

outdated_after <- function(scratch, file, change) {
  path <- file.path(scratch$project, file)
  text <- paste(readLines(path, warn = FALSE), collapse = "\n")
  changed <- change(text)
  stopifnot(!identical(text, changed))
  writeLines(changed, path)
  targets::tar_outdated(store = scratch$store)
}

test_that("changing the data-generating function invalidates all dependent targets", {
  skip_if_not_installed("targets")
  skip_if_not_installed("tarchetypes")
  skip_on_cran()
  skip_if(!nzchar(Sys.which("quarto")), "Quarto CLI not available")
  scratch <- build_scratch_project()
  outdated <- outdated_after(scratch, "R/data.R", function(x) {
    sub("age <- pmin(pmax(round(stats::rnorm(n, 66, 16)), 18), 95)",
        "age <- pmin(pmax(round(stats::rnorm(n, 67, 16)), 18), 95)",
        x, fixed = TRUE)
  })
  expect_true(all(c(
    "raw_data", "data_contract", "split", "baseline_model",
    "regularized_model", "metrics", "calibration"
  ) %in% outdated))
  expect_false("config" %in% outdated)
})

test_that("changing the model formula leaves data targets current", {
  skip_if_not_installed("targets")
  skip_if_not_installed("tarchetypes")
  skip_on_cran()
  skip_if(!nzchar(Sys.which("quarto")), "Quarto CLI not available")
  scratch <- build_scratch_project()
  outdated <- outdated_after(scratch, "R/model.R", function(x) {
    sub("age + prior_visits", "age + I(age^2) + prior_visits", x, fixed = TRUE)
  })
  expect_true(all(c("baseline_model", "regularized_model", "metrics", "calibration") %in% outdated))
  expect_false(any(c("config", "raw_data", "data_contract", "split") %in% outdated))
})

test_that("editing report prose does not invalidate data or models", {
  skip_if_not_installed("targets")
  skip_if_not_installed("tarchetypes")
  skip_on_cran()
  skip_if(!nzchar(Sys.which("quarto")), "Quarto CLI not available")
  scratch <- build_scratch_project()
  outdated <- outdated_after(
    scratch,
    "reports/analysis.qmd",
    function(x) paste0(x, "\nAdded prose.\n")
  )
  expect_false(any(c(
    "config", "raw_data", "data_contract", "split", "baseline_model",
    "regularized_model", "metrics", "calibration"
  ) %in% outdated))
})
