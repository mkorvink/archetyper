#' Installed template directory
#' @noRd
template_root <- function() {
  fs::path_package("archetyper", "templates")
}

#' Manifest files needed for a profile and its optional components
#' @noRd
template_manifest <- function(profile, components) {
  root <- template_root()
  base <- fs::path(root, "profiles", profile, "manifest.yml")
  if (!fs::file_exists(base)) {
    rlang::abort(paste0("Missing installed profile manifest: ", base))
  }
  manifests <- c(base)
  optional <- setdiff(components, c("core", "report"))
  for (component in optional) {
    candidate <- fs::path(root, "components", component, "manifest.yml")
    if (!fs::file_exists(candidate)) {
      rlang::abort(paste0("Missing component manifest: ", component))
    }
    manifests <- c(manifests, candidate)
  }
  manifests
}

#' Read a template manifest into a data frame of source/destination/render
#' @noRd
read_manifest_files <- function(manifest_path) {
  doc <- yaml::read_yaml(manifest_path)
  if (is.null(doc$files) || !length(doc$files)) {
    rlang::abort(paste0("Manifest has no files: ", manifest_path))
  }
  data.frame(
    source = vapply(doc$files, `[[`, character(1), "source"),
    destination = vapply(doc$files, `[[`, character(1), "destination"),
    render = vapply(doc$files, function(x) isTRUE(x$render), logical(1)),
    stringsAsFactors = FALSE
  )
}

#' Render a mustache template string
#' @noRd
render_text <- function(text, data) {
  whisker::whisker.render(text, data = data)
}

#' Copy (and render) the files listed in template manifests
#'
#' Existing destinations are replaced; callers must check for conflicts first.
#' @return Data frame with `path` (relative) and `md5` of each written file.
#' @noRd
copy_manifest_files <- function(path, manifest_paths, data) {
  records <- list()
  for (manifest_path in manifest_paths) {
    manifest_dir <- fs::path_dir(manifest_path)
    entries <- read_manifest_files(manifest_path)
    for (i in seq_len(nrow(entries))) {
      source <- fs::path(manifest_dir, entries$source[[i]])
      destination <- fs::path(path, entries$destination[[i]])
      if (!fs::file_exists(source)) {
        rlang::abort(paste0("Template file not found: ", source))
      }
      fs::dir_create(fs::path_dir(destination), recurse = TRUE)
      if (entries$render[[i]]) {
        text <- paste(readLines(source, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
        writeLines(render_text(text, data), destination, useBytes = TRUE)
      } else {
        fs::file_copy(source, destination, overwrite = TRUE)
      }
      records[[length(records) + 1L]] <- data.frame(
        path = as.character(fs::path_rel(destination, start = path)),
        md5 = unname(tools::md5sum(destination)),
        stringsAsFactors = FALSE
      )
    }
  }
  do.call(rbind, records)
}
