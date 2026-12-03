#' Registry of built-in profiles
#' @noRd
profile_registry <- function() {
  list(
    analysis = list(
      id = "analysis",
      description = "Dependency-aware analysis with tests and a Quarto report.",
      components = c("core", "report"),
      required_packages = c(
        "targets", "tarchetypes", "testthat", "withr", "yaml",
        "dplyr", "tibble", "rsample", "yardstick",
        "glmnet", "ggplot2", "quarto"
      )
    ),
    minimal = list(
      id = "minimal",
      description = "Functions, targets pipeline, tests, and documentation.",
      components = "core",
      required_packages = c("targets", "testthat", "withr", "yaml")
    )
  )
}

#' List available project profiles
#'
#' Reports the project profiles that [create_project()] can generate, with a
#' short description and the components each profile includes. Profiles are
#' defined by template manifests installed with the package, so this function
#' lets you inspect what a profile contains before creating a project.
#'
#' @return A data frame with one row per profile and columns `profile`,
#'   `description`, and `components`.
#' @seealso [create_project()]
#' @examples
#' list_profiles()
#' @export
list_profiles <- function() {
  profiles <- profile_registry()
  data.frame(
    profile = vapply(profiles, `[[`, character(1), "id"),
    description = vapply(profiles, `[[`, character(1), "description"),
    components = vapply(
      profiles,
      function(x) paste(x$components, collapse = ", "),
      character(1)
    ),
    stringsAsFactors = FALSE,
    row.names = NULL
  )
}

#' Look up one profile or fail with a classed error
#' @noRd
get_profile <- function(profile) {
  profiles <- profile_registry()
  if (!is.character(profile) || length(profile) != 1L || is.na(profile)) {
    rlang::abort("`profile` must be one non-missing character string.")
  }
  if (!profile %in% names(profiles)) {
    rlang::abort(c(
      "Unknown project profile.",
      "x" = profile,
      "i" = paste("Available profiles:", paste(names(profiles), collapse = ", "))
    ))
  }
  profiles[[profile]]
}
