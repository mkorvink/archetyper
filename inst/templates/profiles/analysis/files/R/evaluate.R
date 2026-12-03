metric_set_binary <- yardstick::metric_set(
  yardstick::roc_auc,
  yardstick::mn_log_loss,
  yardstick::brier_class
)

score_one_model <- function(truth, estimate, model, threshold) {
  scored <- tibble::tibble(
    truth = factor(truth, levels = c(0, 1)),
    .pred_0 = 1 - estimate,
    .pred_1 = estimate,
    estimate = estimate
  )
  probability_metrics <- metric_set_binary(
    scored,
    truth = truth,
    .pred_1,
    event_level = "second"
  )
  classification <- tibble::tibble(
    truth = scored$truth,
    estimate = factor(as.integer(estimate >= threshold), levels = c(0, 1))
  )
  accuracy <- yardstick::accuracy(classification, truth = truth, estimate = estimate)
  dplyr::bind_rows(probability_metrics, accuracy) |>
    dplyr::mutate(model = model, .before = 1L)
}

compare_models <- function(test_data, baseline, regularized, threshold = 0.20) {
  dplyr::bind_rows(
    score_one_model(test_data$return_30d, baseline, "baseline", threshold),
    score_one_model(test_data$return_30d, regularized, "regularized", threshold)
  )
}

calibration_summary <- function(test_data, estimate, bins = 10L) {
  tibble::tibble(truth = test_data$return_30d, estimate = estimate) |>
    dplyr::mutate(bin = dplyr::ntile(estimate, bins)) |>
    dplyr::group_by(bin) |>
    dplyr::summarise(
      n = dplyr::n(),
      mean_predicted = mean(estimate),
      observed = mean(truth),
      .groups = "drop"
    )
}
