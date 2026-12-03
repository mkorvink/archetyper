test_that("every profile can be generated and validated", {
  for (profile in list_profiles()$profile) {
    path <- new_path(paste0("archetyper-", profile, "-"))
    quiet_create(path, profile = profile)
    result <- suppressMessages(validate_project(path))
    expect_true(result$valid, info = profile)
  }
})

test_that("generation refuses an existing non-empty directory and leaves it untouched", {
  path <- fs::dir_create(fs::file_temp())
  withr::defer(unlink(path, recursive = TRUE))
  writeLines("important", fs::path(path, "keep.txt"))
  expect_error(quiet_create(path), class = "archetyper_conflict")
  expect_equal(readLines(fs::path(path, "keep.txt")), "important")
  expect_equal(as.character(fs::path_file(fs::dir_ls(path, all = TRUE))), "keep.txt")
})

test_that("missing parent directories are created recursively", {
  root <- new_path("nested-")
  path <- fs::path(root, "a", "b", "project")
  quiet_create(path, profile = "minimal")
  expect_true(fs::file_exists(fs::path(path, "_targets.R")))
})

test_that("generation does not change the working directory and returns the path", {
  before <- getwd()
  path <- new_path()
  result <- quiet_create(path, profile = "minimal")
  expect_identical(getwd(), before)
  expect_equal(as.character(result), as.character(fs::path_abs(path)))
})

test_that("relative and Unicode paths work", {
  base <- new_path("relative-")
  fs::dir_create(base)
  withr::local_dir(base)
  quiet_create("rel-project", profile = "minimal")
  quiet_create("projet-\u00e9t\u00e9", profile = "minimal")
  expect_true(fs::dir_exists(fs::path(base, "rel-project")))
  expect_true(fs::dir_exists(fs::path(base, "projet-\u00e9t\u00e9")))
})

test_that("unknown profiles fail with the available profiles listed", {
  expect_error(quiet_create(new_path(), profile = "nope"), "Available profiles")
})

test_that("overwrite = TRUE replaces content after creating a backup", {
  path <- new_path("overwrite-")
  quiet_create(path, profile = "minimal")
  withr::defer(unlink(Sys.glob(paste0(path, ".backup-*")), recursive = TRUE))
  writeLines("edited", fs::path(path, "README.md"))
  quiet_create(path, profile = "minimal", overwrite = TRUE)
  expect_length(Sys.glob(paste0(path, ".backup-*")), 1L)
  expect_true(suppressMessages(validate_project(path))$valid)
})

test_that("renv = TRUE fails before writing anything when renv is unavailable", {
  local_mocked_bindings(has_package = function(package) FALSE)
  path <- new_path()
  expect_error(quiet_create(path, renv = TRUE), class = "archetyper_missing_dependency")
  expect_false(fs::dir_exists(path))
})

test_that("a failed renv initialization warns and keeps the project", {
  skip_if_not_installed("renv")
  local_mocked_bindings(initialize_renv = function(path) {
    cli::cli_warn("`renv` initialization failed; the project was created without it.")
    invisible(FALSE)
  })
  path <- new_path()
  expect_warning(quiet_create(path, profile = "minimal", renv = TRUE), "renv")
  expect_true(fs::file_exists(fs::path(path, "_targets.R")))
})

test_that("generated .gitignore excludes secrets, target stores, and OS files", {
  path <- new_path()
  quiet_create(path, profile = "analysis")
  ignore <- readLines(fs::path(path, ".gitignore"))
  expect_true(all(c(".Renviron", ".env", "_targets/", ".DS_Store") %in% ignore))
  minimal <- new_path()
  quiet_create(minimal, profile = "minimal")
  ignore <- readLines(fs::path(minimal, ".gitignore"))
  expect_true(all(c(".Renviron", ".env", "_targets/", ".DS_Store") %in% ignore))
})

test_that("generated projects declare no archetyper dependency and no credentials", {
  path <- new_path()
  quiet_create(path, profile = "analysis")
  files <- fs::dir_ls(path, recurse = TRUE, type = "file", all = TRUE)
  files <- files[!grepl("\\.archetyper\\.json$", files)]
  text <- vapply(files, function(f) paste(readLines(f, warn = FALSE), collapse = "\n"), "")
  expect_false(any(grepl("library\\(archetyper\\)|archetyper::", text)))
  expect_false(any(grepl("password\\s*[:=]\\s*['\"][^'\"]+['\"]", text, ignore.case = TRUE)))
})

test_that("README of generated project does not reference removed scripts", {
  path <- new_path()
  quiet_create(path, profile = "analysis")
  readme <- paste(readLines(fs::path(path, "README.md")), collapse = "\n")
  expect_false(grepl("mediator|0_orchestrate", readme))
  expect_true(grepl("tar_make", readme))
})

test_that("generated analysis code does not use T or F", {
  path <- new_path()
  quiet_create(path, profile = "analysis")
  files <- fs::dir_ls(path, recurse = TRUE, regexp = "\\.R$", type = "file")
  for (f in files) {
    expect_false(any(grepl("(^|[^A-Za-z0-9_.])[TF]([^A-Za-z0-9_.(]|$)", readLines(f))), info = f)
  }
})
