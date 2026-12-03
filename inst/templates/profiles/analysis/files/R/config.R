read_config <- function(path) {
  if (!file.exists(path)) stop("Configuration file does not exist: ", path)
  config <- yaml::read_yaml(path)
  required <- c("seed", "test_fraction", "decision_threshold", "regularization_folds")
  missing <- setdiff(required, names(config))
  if (length(missing)) stop("Missing configuration fields: ", paste(missing, collapse = ", "))
  if (!is.numeric(config$test_fraction) || config$test_fraction <= 0 || config$test_fraction >= 1) {
    stop("`test_fraction` must be between zero and one.")
  }
  config
}
