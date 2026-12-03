#' archetyper: reproducible analysis project scaffolding
#'
#' `archetyper` creates, extends, and validates analysis projects built from
#' ordinary R code and established tools. Generated projects are versioned
#' snapshots: they do not require `archetyper` at run time.
#'
#' @section Main functions:
#' * [create_project()] creates a project from a named profile.
#' * [create_demo()] creates a complete, deterministic, executable example.
#' * [list_profiles()] lists available profiles.
#' * [add_component()] adds an optional component to an existing project.
#' * [validate_project()] checks a project against its manifest.
#'
#' @keywords internal
#' @importFrom cli cli_inform cli_warn
#' @importFrom rlang %||%
"_PACKAGE"
