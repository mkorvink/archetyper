#' Create a reproducible analysis project
#'
#' Creates a new project directory from a named profile (see
#' [list_profiles()]). The generated project contains ordinary R code, a
#' `targets` pipeline, tests, configuration, and documentation, plus a manifest
#' (`.archetyper.json`) recording the template version and a checksum of every
#' generated file. The generated project does not require archetyper to run.
#'
#' @details
#' Safety behavior:
#'
#' * `path` is expanded (`~`), made absolute, and missing parent directories
#'   are created recursively. The caller's working directory is never changed.
#' * An existing non-empty directory is never modified unless `overwrite = TRUE`.
#'   With `overwrite = TRUE` the existing directory is first copied to a sibling
#'   directory named `<path>.backup-<timestamp>`.
#' * Failures are signaled with classed errors (`archetyper_invalid_path`,
#'   `archetyper_conflict`, `archetyper_missing_dependency`) that identify the
#'   offending path or package.
#' * No packages are installed. `renv = TRUE` is the only option that touches
#'   package state; it creates a bare project library via `renv::init()` and
#'   requires `renv` to be installed. If initialization fails, the project is
#'   kept and a warning is issued.
#'
#' @param path Destination project directory. The final component is the
#'   project name and must be portable across operating systems.
#' @param profile Project profile returned by [list_profiles()].
#' @param renv Whether to initialize a project-local package library. This is an
#'   explicit side effect and requires the `renv` package.
#' @param git Whether to run `git init` when Git is available.
#' @param open Whether to open the project in RStudio when available.
#' @param overwrite Whether to back up and replace a non-empty destination.
#' @return The normalized project path, invisibly.
#' @seealso [list_profiles()], [add_component()], [validate_project()],
#'   [create_demo()]
#' @examples
#' path <- file.path(tempdir(), "my-analysis")
#' create_project(path, profile = "minimal", git = FALSE, open = FALSE)
#' validate_project(path)
#' unlink(path, recursive = TRUE)
#' @export
create_project <- function(path,
                           profile = "analysis",
                           renv = FALSE,
                           git = TRUE,
                           open = interactive(),
                           overwrite = FALSE) {
  spec <- get_profile(profile)
  if (isTRUE(renv) && !has_package("renv")) {
    abort_missing_dependency("renv", "`renv = TRUE`")
  }
  path <- normalize_project_path(path)
  prepare_destination(path, overwrite = overwrite)

  data <- template_data(path, profile)
  manifests <- template_manifest(profile, spec$components)
  files <- copy_manifest_files(path, manifests, data)
  write_project_manifest(path, profile, spec$components, files)

  if (isTRUE(git)) initialize_git(path)
  if (isTRUE(renv)) initialize_renv(path)
  if (isTRUE(open)) open_project(path)

  cli::cli_inform(c(
    "v" = "Created {.strong {profile}} project at {.path {path}}.",
    "i" = "Run {.code targets::tar_make()} from the project directory.",
    "i" = "Run generated tests with {.code testthat::test_dir('tests/testthat')}."
  ))
  invisible(path)
}

#' Values substituted into mustache templates
#' @noRd
template_data <- function(path, profile) {
  list(
    project_name = fs::path_file(path),
    profile = profile,
    archetyper_version = as.character(utils::packageVersion("archetyper")),
    generated_date = format(Sys.Date(), "%Y-%m-%d")
  )
}

#' Initialize a Git repository (warns instead of failing)
#' @noRd
initialize_git <- function(path) {
  git <- Sys.which("git")
  if (!nzchar(git)) {
    cli::cli_warn("Git was requested but no Git executable was found.")
    return(invisible(FALSE))
  }
  result <- suppressWarnings(
    system2(git, c("-C", shQuote(path), "init"), stdout = TRUE, stderr = TRUE)
  )
  status <- attr(result, "status") %||% 0L
  if (!identical(status, 0L)) {
    cli::cli_warn(c("Git initialization failed.", "x" = paste(result, collapse = "\n")))
    return(invisible(FALSE))
  }
  invisible(TRUE)
}

#' Initialize a bare renv library (warns instead of failing)
#' @noRd
initialize_renv <- function(path) {
  ok <- tryCatch(
    {
      old <- setwd(path)
      on.exit(setwd(old), add = TRUE)
      renv::init(bare = TRUE, restart = FALSE)
      TRUE
    },
    error = function(e) {
      cli::cli_warn(c(
        "`renv` initialization failed; the project was created without it.",
        "x" = conditionMessage(e)
      ))
      FALSE
    }
  )
  invisible(ok)
}

#' Open a project in RStudio when possible
#' @noRd
open_project <- function(path) {
  if (!has_package("rstudioapi") || !rstudioapi::isAvailable()) {
    cli::cli_warn("`open = TRUE` was requested, but RStudio is not available.")
    return(invisible(FALSE))
  }
  rstudioapi::openProject(path, newSession = TRUE)
  invisible(TRUE)
}
