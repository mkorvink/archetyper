test_that("profiles are exposed as data", {
  profiles <- list_profiles()
  expect_s3_class(profiles, "data.frame")
  expect_named(profiles, c("profile", "description", "components"))
  expect_true(all(c("analysis", "minimal") %in% profiles$profile))
})

test_that("every profile manifest points at existing template files", {
  for (profile in list_profiles()$profile) {
    manifest <- fs::path(template_root(), "profiles", profile, "manifest.yml")
    entries <- read_manifest_files(manifest)
    expect_true(all(fs::file_exists(fs::path(fs::path_dir(manifest), entries$source))), info = profile)
  }
})

test_that("every component manifest points at existing template files", {
  for (component in c("database", "api", "report", "ci")) {
    manifest <- fs::path(template_root(), "components", component, "manifest.yml")
    entries <- read_manifest_files(manifest)
    expect_true(all(fs::file_exists(fs::path(fs::path_dir(manifest), entries$source))), info = component)
  }
})

test_that("DESCRIPTION lists only generator dependencies", {
  desc <- read.dcf(system.file("DESCRIPTION", package = "archetyper"))
  imports <- desc[1, "Imports"]
  for (pkg in c("log4r", "tidyverse", "stringr", "readr", "dplyr", "targets", "RCurl")) {
    expect_false(grepl(pkg, imports, fixed = TRUE), info = pkg)
  }
})
