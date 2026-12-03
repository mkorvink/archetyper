model_formula <- function() {
  return_30d ~ age + prior_visits + length_of_stay + comorbidity + emergency
}

fit_baseline <- function(data) {
  stats::glm(model_formula(), data = data, family = stats::binomial())
}

fit_regularized <- function(data, config) {
  x <- stats::model.matrix(model_formula(), data = data)[, -1L, drop = FALSE]
  y <- data$return_30d
  folds <- min(as.integer(config$regularization_folds), max(3L, sum(y == 1L)))
  glmnet::cv.glmnet(
    x = x,
    y = y,
    family = "binomial",
    alpha = 1,
    nfolds = folds,
    type.measure = "deviance"
  )
}

predict_risk <- function(model, new_data) {
  if (inherits(model, "cv.glmnet")) {
    x <- stats::model.matrix(model_formula(), data = new_data)[, -1L, drop = FALSE]
    prediction <- as.numeric(stats::predict(model, newx = x, s = "lambda.1se", type = "response"))
  } else {
    prediction <- as.numeric(stats::predict(model, newdata = new_data, type = "response"))
  }
  if (length(prediction) != nrow(new_data)) stop("Prediction length does not match input rows.")
  pmin(pmax(prediction, 0), 1)
}
