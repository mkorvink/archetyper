#' Add an optional component to an existing project
#'
#' Adds an optional module to a project created by [create_project()]. The
#' component's files are rendered, written, and recorded in the project
#' manifest. Components are not part of the default profile:
#'
#' * `"database"`: a connection factory that reads credentials from environment
#'   variables, a non-secret example configuration, a `sql/` directory, and a
#'   test that checks no credentials are embedded.
#' * `"api"`: a minimal `plumber` health-check endpoint.
#' * `"report"`: a Quarto report skeleton (already part of the `"analysis"`
#'   profile).
#' * `"ci"`: a GitHub Actions workflow that runs tests, linting, and a reduced
#'   pipeline on Linux, macOS, and Windows.
#'
#' If the component is already recorded in the manifest, nothing is changed. If
#' any destination file already exists, the call fails with an
#' `archetyper_conflict` error unless `overwrite = TRUE`.
#'
#' @param path Existing archetyper project.
#' @param component One of `"database"`, `"api"`, `"report"`, or `"ci"`.
#' @param overwrite Whether existing files at the component's destinations may
#'   be replaced. No backup is made; use version control.
#' @return The normalized project path, invisibly.
#' @seealso [create_project()], [validate_project()]
#' @examples
#' path <- file.path(tempdir(), "component-example")
#' create_project(path, profile = "minimal", git = FALSE, open = FALSE)
#' add_component(path, "api")
#' unlink(path, recursive = TRUE)
#' @export
add_component <- function(path,
                          component = c("database", "api", "report", "ci"),
                          overwrite = FALSE) {
  component <- match.arg(component)
  path <- normalize_project_path(path)
  manifest <- read_project_manifest(path)
  if (component %in% manifest$components) {
    cli::cli_inform("Component {.val {component}} is already present.")
    return(invisible(path))
  }

  component_manifest <- fs::path(template_root(), "components", component, "manifest.yml")
  entries <- read_manifest_files(component_manifest)
  destinations <- fs::path(path, entries$destination)
  conflicts <- destinations[fs::file_exists(destinations)]
  if (length(conflicts) && !isTRUE(overwrite)) {
    abort_conflict(path, as.character(fs::path_rel(conflicts, start = path)))
  }

  data <- template_data(path, manifest$profile)
  new_files <- copy_manifest_files(path, component_manifest, data)
  append_to_manifest(path, new_files, component = component)
  cli::cli_inform("Added component {.val {component}}.")
  invisible(path)
}
