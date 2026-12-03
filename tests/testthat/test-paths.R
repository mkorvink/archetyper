test_that("project names reject nonportable values", {
  bad <- c("bad:name", "CON", "nul.txt", "trailing.", "trailing ", "a|b")
  for (name in bad) {
    expect_error(
      validate_project_name(fs::path(tempdir(), name)),
      class = "archetyper_invalid_path",
      info = name
    )
  }
})

test_that("Windows-style paths are rejected as names on POSIX systems", {
  skip_on_os("windows")
  expect_error(
    validate_project_name("C:\\Users\\me\\proj"),
    class = "archetyper_invalid_path"
  )
})

test_that("Unicode project names are accepted", {
  expect_no_error(validate_project_name(fs::path(tempdir(), "projet-\u00e9t\u00e9")))
})

test_that("paths are normalized and tilde is expanded", {
  expect_true(fs::is_absolute_path(normalize_project_path("relative/dir")))
  expect_false(grepl("^~", normalize_project_path("~/archetyper-tilde-test")))
})

test_that("invalid path arguments fail with a classed error", {
  for (bad in list(NA_character_, "", character(), c("a", "b"), 1)) {
    expect_error(normalize_project_path(bad), class = "archetyper_invalid_path")
  }
})

test_that("a parent that is a file is rejected", {
  file <- fs::file_temp()
  writeLines("x", file)
  withr::defer(unlink(file))
  expect_error(normalize_project_path(fs::path(file, "child")), class = "archetyper_invalid_path")
})

test_that("destination conflicts are structured and name the conflicting entries", {
  path <- fs::dir_create(fs::file_temp())
  withr::defer(unlink(path, recursive = TRUE))
  writeLines("keep", fs::path(path, "existing.txt"))
  err <- expect_error(prepare_destination(path, FALSE), class = "archetyper_conflict")
  expect_equal(err$conflicts, "existing.txt")
})

test_that("an existing file as destination is rejected", {
  file <- fs::file_temp()
  writeLines("x", file)
  withr::defer(unlink(file))
  expect_error(prepare_destination(file, FALSE), class = "archetyper_invalid_path")
})

test_that("overwrite = TRUE backs up the existing directory", {
  path <- fs::dir_create(fs::file_temp("replace-"))
  writeLines("keep", fs::path(path, "existing.txt"))
  backups <- paste0(path, "*")
  withr::defer(unlink(Sys.glob(backups), recursive = TRUE))
  suppressMessages(prepare_destination(path, TRUE))
  backup <- Sys.glob(paste0(path, ".backup-*"))
  expect_length(backup, 1L)
  expect_true(file.exists(file.path(backup, "existing.txt")))
  expect_length(fs::dir_ls(path, all = TRUE), 0L)
})

test_that("read-only parents are rejected", {
  skip_on_os("windows")
  parent <- fs::dir_create(fs::file_temp("readonly-"))
  Sys.chmod(parent, "555")
  withr::defer({
    Sys.chmod(parent, "755")
    unlink(parent, recursive = TRUE)
  })
  skip_if(file.access(parent, 2L) == 0L, "running with privileges that ignore permissions")
  expect_error(
    prepare_destination(fs::path(parent, "proj"), FALSE),
    class = "archetyper_invalid_path"
  )
})
