transform_data <- function(data) {
  stopifnot(is.data.frame(data), "x" %in% names(data))
  transform(data, x_squared = x^2)
}
