# Project manifest ------------------------------------------------------------
# `.archetyper.json` records the template version, profile, components, and an
# MD5 checksum of every generated file. It is the contract that
# `validate_project()` checks.

manifest_name <- ".archetyper.json"

#' Write the project manifest
#' @param path Project directory.
#' @param profile Profile identifier.
#' @param components Character vector of components.
#' @param files Data frame with columns `path` and `md5`.
#' @noRd
write_project_manifest <- function(path, profile, components, files) {
  manifest <- list(
    schema_version = 1L,
    template_version = as.character(utils::packageVersion("archetyper")),
    profile = profile,
    components = as.list(unname(components)),
    generated_at_utc = format(Sys.time(), tz = "UTC", usetz = TRUE),
    files = lapply(seq_len(nrow(files)), function(i) {
      list(path = files$path[[i]], md5 = files$md5[[i]])
    })
  )
  jsonlite::write_json(
    manifest,
    fs::path(path, manifest_name),
    auto_unbox = TRUE,
    pretty = TRUE
  )
  invisible(manifest)
}

#' Read the project manifest
#' @return A list with `files` as a data frame (`path`, `md5`).
#' @noRd
read_project_manifest <- function(path) {
  file <- fs::path(path, manifest_name)
  if (!fs::file_exists(file)) {
    new_archetyper_error(
      c(
        "This directory does not contain an archetyper manifest.",
        "x" = as.character(file)
      ),
      class = "archetyper_no_manifest",
      path = path
    )
  }
  manifest <- jsonlite::read_json(file, simplifyVector = TRUE)
  manifest$files <- manifest_files(manifest)
  manifest$components <- as.character(unlist(manifest$components))
  manifest
}

#' Coerce the files entry of a manifest to a data frame
#' @noRd
manifest_files <- function(manifest) {
  files <- manifest$files
  if (is.null(files) || !length(files)) {
    return(data.frame(path = character(), md5 = character(), stringsAsFactors = FALSE))
  }
  if (!is.data.frame(files)) {
    files <- do.call(rbind, lapply(files, as.data.frame, stringsAsFactors = FALSE))
  }
  files[, c("path", "md5"), drop = FALSE]
}

#' Append newly generated files (and optionally a component) to the manifest
#' @noRd
append_to_manifest <- function(path, new_files, component = NULL) {
  manifest <- read_project_manifest(path)
  files <- rbind(manifest$files, new_files)
  files <- files[!duplicated(files$path, fromLast = TRUE), , drop = FALSE]
  write_project_manifest(
    path,
    profile = manifest$profile,
    components = unique(c(manifest$components, component)),
    files = files
  )
}

#' Compare files on disk with the manifest
#' @return Data frame with `path` and `status` (`ok`, `missing`, `modified`).
#' @noRd
current_file_status <- function(path, manifest) {
  expected <- manifest$files
  full <- as.character(fs::path(path, expected$path))
  exists <- fs::file_exists(full)
  current <- rep(NA_character_, length(full))
  current[exists] <- unname(tools::md5sum(full[exists]))
  data.frame(
    path = expected$path,
    status = ifelse(!exists, "missing", ifelse(current == expected$md5, "ok", "modified")),
    stringsAsFactors = FALSE
  )
}
