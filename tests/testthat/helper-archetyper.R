new_path <- function(prefix = "archetyper-") {
  path <- fs::file_temp(prefix)
  withr::defer(unlink(path, recursive = TRUE), envir = parent.frame())
  path
}

quiet_create <- function(path, ...) {
  suppressMessages(create_project(path, git = FALSE, open = FALSE, ...))
}
