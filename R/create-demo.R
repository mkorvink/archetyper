#' Create the executable demonstration project
#'
#' Creates a complete analysis project using the `"analysis"` profile and adds
#' demonstration-only files: a written data-generating mechanism and an
#' integration test that checks which targets become outdated after controlled
#' changes. The demo analyses 1,000 deterministic synthetic hospital encounters
#' and compares a baseline logistic model with a lasso-regularized alternative.
#' No data are downloaded and no protected health information is used.
#'
#' The generated tests, linter configuration, and a reduced `targets` run are
#' expected to pass without manual edits. Running the full pipeline (including
#' the Quarto report) additionally requires the Quarto command-line tool.
#'
#' @param path Destination directory.
#' @param overwrite Whether to back up and replace a non-empty destination.
#' @param run Whether to execute the generated `targets` pipeline. This requires
#'   `callr` and every package declared by the analysis profile (see the
#'   generated `README.md`); missing packages are reported before anything is
#'   created. The full pipeline also needs the Quarto command-line tool.
#' @return The normalized project path, invisibly.
#' @seealso [create_project()], [validate_project()]
#' @examples
#' path <- file.path(tempdir(), "archetyper-demo")
#' create_demo(path)
#' list.files(path)
#' unlink(path, recursive = TRUE)
#' @export
create_demo <- function(path, overwrite = FALSE, run = FALSE) {
  if (isTRUE(run)) {
    needed <- unique(c("callr", get_profile("analysis")$required_packages))
    absent <- needed[!vapply(needed, has_package, logical(1))]
    if (length(absent)) abort_missing_dependency(absent, "`run = TRUE`")
  }
  path <- create_project(
    path = path,
    profile = "analysis",
    renv = FALSE,
    git = FALSE,
    open = FALSE,
    overwrite = overwrite
  )
  demo_manifest <- fs::path(template_root(), "demo", "manifest.yml")
  new_files <- copy_manifest_files(path, demo_manifest, template_data(path, "analysis"))
  append_to_manifest(path, new_files, component = "demo")
  if (isTRUE(run)) run_demo(path)
  invisible(path)
}

#' Run the demo pipeline in a clean R process
#' @noRd
run_demo <- function(path) {
  callr::r(
    function(project) {
      setwd(project)
      targets::tar_make(callr_function = NULL)
    },
    args = list(project = as.character(path)),
    show = TRUE
  )
  invisible(TRUE)
}
