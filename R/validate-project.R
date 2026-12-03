#' Validate a generated project against its manifest
#'
#' Checks a project against the manifest written when it was created. Reports
#' each generated file as `"ok"`, `"modified"` (checksum differs), or
#' `"missing"`, and verifies that core structure (`README.md`, `R/`,
#' `_targets.R`, `tests/testthat/`, `.gitignore`) exists. The result also
#' records the template version used to generate the project and whether it is
#' older than the installed archetyper.
#'
#' `validate_project()` only reads files. It never rewrites user-authored code,
#' and archetyper provides no automatic migration between template versions;
#' upgrading a project to a newer template is a manual step.
#'
#' Checksums are compared byte for byte, so tools that change line endings
#' (for example Git `autocrlf`) can make files appear `"modified"`. Use
#' `strict = FALSE` if you expect edits to generated files.
#'
#' @param path Existing archetyper project.
#' @param strict If `TRUE`, modified generated files make validation fail.
#'   Missing files always fail.
#' @return An object of class `archetyper_validation`: a list with elements
#'   `valid`, `path`, `strict`, `template_version`, `current_version`,
#'   `template_stale`, and `status` (a data frame with columns `path` and
#'   `status`).
#' @seealso [create_project()]
#' @examples
#' path <- file.path(tempdir(), "validate-example")
#' create_project(path, profile = "minimal", git = FALSE, open = FALSE)
#' validate_project(path)
#' unlink(path, recursive = TRUE)
#' @export
validate_project <- function(path, strict = TRUE) {
  path <- normalize_project_path(path)
  manifest <- read_project_manifest(path)
  status <- current_file_status(path, manifest)
  required <- c("README.md", "R", "_targets.R", "tests/testthat", ".gitignore")
  present <- fs::file_exists(fs::path(path, required)) | fs::dir_exists(fs::path(path, required))
  structural <- data.frame(
    path = required,
    status = ifelse(present, "ok", "missing"),
    stringsAsFactors = FALSE
  )
  all_status <- rbind(status, structural)
  all_status <- all_status[!duplicated(all_status[c("path", "status")]), , drop = FALSE]
  bad <- all_status$status == "missing" |
    (isTRUE(strict) & all_status$status == "modified")
  current <- as.character(utils::packageVersion("archetyper"))
  result <- structure(
    list(
      valid = !any(bad),
      path = path,
      strict = strict,
      template_version = manifest$template_version,
      current_version = current,
      template_stale = utils::compareVersion(manifest$template_version, current) < 0L,
      status = all_status
    ),
    class = "archetyper_validation"
  )
  if (result$valid) {
    cli::cli_inform(c("v" = "Project contract is satisfied."))
  } else {
    cli::cli_warn(c(
      "Project contract is not satisfied.",
      "x" = paste(all_status$path[bad], all_status$status[bad], sep = ": ", collapse = "; ")
    ))
  }
  if (result$template_stale) {
    cli::cli_inform(c(
      "i" = "Project template {result$template_version} is older than archetyper {current}.",
      "i" = "No files are changed automatically; migrate manually if needed."
    ))
  }
  result
}

#' @export
print.archetyper_validation <- function(x, ...) {
  cat(if (x$valid) "Valid" else "Invalid", "archetyper project\n")
  cat("Path:", x$path, "\n")
  cat("Template version:", x$template_version, "(installed:", x$current_version, ")\n")
  print(x$status, row.names = FALSE)
  invisible(x)
}
