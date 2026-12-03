#' Expand, absolutize, and sanity-check a user-supplied path
#' @noRd
normalize_project_path <- function(path) {
  if (!is.character(path) || length(path) != 1L || is.na(path) || !nzchar(path)) {
    abort_invalid_path(path, "`path` must be one non-empty character string.")
  }
  expanded <- fs::path_expand(path)
  parent <- fs::path_dir(expanded)
  if (fs::file_exists(parent) && !fs::dir_exists(parent)) {
    abort_invalid_path(path, "The parent path is a file, not a directory.")
  }
  fs::path_abs(expanded)
}

#' Reject project names that are not portable across operating systems
#' @noRd
validate_project_name <- function(path) {
  name <- fs::path_file(path)
  if (!nzchar(name) || name %in% c(".", "..")) {
    abort_invalid_path(path, "The project directory must have a valid name.")
  }
  if (grepl("[<>:\"/\\\\|?*]", name) || grepl("[ .]$", name)) {
    abort_invalid_path(path, "The project name contains a non-portable character.")
  }
  reserved <- c("CON", "PRN", "AUX", "NUL", paste0("COM", 1:9), paste0("LPT", 1:9))
  stem <- toupper(sub("\\..*$", "", name))
  if (stem %in% reserved) {
    abort_invalid_path(path, "The project name is reserved on Windows.")
  }
  invisible(path)
}

#' Check that the nearest existing ancestor directory is writable
#' @noRd
assert_writable_parent <- function(path) {
  parent <- fs::path_dir(path)
  existing <- parent
  while (!fs::dir_exists(existing) && existing != fs::path_dir(existing)) {
    existing <- fs::path_dir(existing)
  }
  if (!fs::dir_exists(existing) || file.access(existing, mode = 2L) != 0L) {
    abort_invalid_path(path, "No writable ancestor directory was found.")
  }
  invisible(path)
}

#' List entries already present in a destination directory
#' @noRd
path_conflicts <- function(path) {
  if (!fs::dir_exists(path)) return(character())
  sort(fs::dir_ls(path, all = TRUE, recurse = FALSE, fail = FALSE))
}

#' Validate a destination, back it up if replacing, and create it
#' @noRd
prepare_destination <- function(path, overwrite) {
  validate_project_name(path)
  if (fs::file_exists(path) && !fs::dir_exists(path)) {
    abort_invalid_path(path, "The destination exists and is a file, not a directory.")
  }
  assert_writable_parent(path)
  conflicts <- path_conflicts(path)
  if (length(conflicts) && !isTRUE(overwrite)) {
    abort_conflict(path, as.character(fs::path_file(conflicts)))
  }
  if (length(conflicts) && isTRUE(overwrite)) {
    backup <- paste0(path, ".backup-", format(Sys.time(), "%Y%m%d%H%M%S"))
    fs::dir_copy(path, backup)
    fs::dir_delete(path)
    cli::cli_inform(c("i" = "Existing project backed up to {.path {backup}}."))
  }
  fs::dir_create(path, recurse = TRUE)
  invisible(path)
}
