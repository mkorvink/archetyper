# Condition constructors ------------------------------------------------------
# Every error raised by archetyper has class `archetyper_error` plus a specific
# subclass so callers (and tests) can handle failures programmatically.

#' Raise a classed archetyper error
#' @param message Character vector passed to [rlang::abort()].
#' @param class Specific condition subclass.
#' @param ... Extra fields stored on the condition.
#' @param call Call shown in the error.
#' @noRd
new_archetyper_error <- function(message, class, ..., call = rlang::caller_env()) {
  rlang::abort(
    message = message,
    class = c(class, "archetyper_error"),
    ...,
    call = call
  )
}

#' @noRd
abort_invalid_path <- function(path, reason) {
  new_archetyper_error(
    c(
      "Invalid project path.",
      "x" = reason,
      "i" = paste0("Path: ", encodeString(as.character(path), quote = '"'))
    ),
    class = "archetyper_invalid_path",
    path = path
  )
}

#' @noRd
abort_conflict <- function(path, conflicts) {
  new_archetyper_error(
    c(
      "This operation would overwrite existing content.",
      "x" = paste(conflicts, collapse = ", "),
      "i" = "Choose an empty directory or set `overwrite = TRUE` explicitly."
    ),
    class = "archetyper_conflict",
    path = path,
    conflicts = conflicts
  )
}

#' @noRd
abort_missing_dependency <- function(package, feature) {
  listed <- paste0("\"", package, "\"", collapse = ", ")
  new_archetyper_error(
    c(
      paste0(
        "Package", if (length(package) > 1L) "s " else " ",
        paste0("`", package, "`", collapse = ", "),
        if (length(package) > 1L) " are" else " is",
        " required for ", feature, "."
      ),
      "i" = paste0("Install with install.packages(c(", listed, "))."),
      "i" = "Nothing was created."
    ),
    class = "archetyper_missing_dependency",
    package = package,
    feature = feature
  )
}

#' Test whether a package can be loaded (wrapper so tests can mock it)
#' @noRd
has_package <- function(package) {
  requireNamespace(package, quietly = TRUE)
}
