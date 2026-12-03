library(targets)
library(tarchetypes)

source("R/config.R")
source("R/data.R")
source("R/model.R")
source("R/evaluate.R")

tar_option_set(
  packages = c("dplyr", "tibble", "rsample", "yardstick", "glmnet", "ggplot2"),
  seed = 20260927L
)

list(
  tar_target(config, read_config("config/default.yml")),
  tar_target(raw_data, acquire_data(config)),
  tar_target(data_contract, validate_data(raw_data)),
  tar_target(split, split_data(data_contract, config)),
  tar_target(training_data, rsample::analysis(split)),
  tar_target(testing_data, rsample::assessment(split)),
  tar_target(baseline_model, fit_baseline(training_data)),
  tar_target(regularized_model, fit_regularized(training_data, config)),
  tar_target(baseline_predictions, predict_risk(baseline_model, testing_data)),
  tar_target(regularized_predictions, predict_risk(regularized_model, testing_data)),
  tar_target(
    metrics,
    compare_models(
      testing_data,
      baseline_predictions,
      regularized_predictions,
      threshold = config$decision_threshold
    )
  ),
  tar_target(calibration, calibration_summary(testing_data, regularized_predictions)),
  tar_quarto(
    report,
    path = "reports/analysis.qmd",
    extra_files = c("config/default.yml")
  )
)
