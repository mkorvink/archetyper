test_that("the reduced targets pipeline completes", {
  skip_if_not_installed("targets")
  skip_if_not_installed("tarchetypes")
  skip_if(!nzchar(Sys.which("quarto")), "Quarto CLI not available")
  store <- tempfile("targets-store-")
  withr::defer(unlink(store, recursive = TRUE))
  withr::local_dir(project_root)
  # Build and inspect in clean R processes (the default) so hashes are comparable.
  targets::tar_make(names = c("metrics", "calibration"), store = store, reporter = "silent")
  outdated <- targets::tar_outdated(names = c("metrics", "calibration"), store = store)
  expect_length(outdated, 0L)
})
