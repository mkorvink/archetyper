# Tests run with the working directory set to tests/testthat, so locate the
# project root explicitly instead of relying on relative paths.
project_root <- normalizePath(file.path(testthat::test_path(), "..", ".."))
project_file <- function(...) file.path(project_root, ...)

source(project_file("R", "config.R"))
source(project_file("R", "data.R"))
source(project_file("R", "model.R"))
source(project_file("R", "evaluate.R"))
