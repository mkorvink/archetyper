library(targets)
source("R/functions.R")
list(
  tar_target(input, data.frame(x = 1:5)),
  tar_target(result, transform_data(input))
)
