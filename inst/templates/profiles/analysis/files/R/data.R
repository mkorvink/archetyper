acquire_data <- function(config) {
  generate_encounters(n = 1000L, seed = config$seed)
}

generate_encounters <- function(n = 1000L, seed = 20260927L) {
  stopifnot(length(n) == 1L, n > 1L, length(seed) == 1L)
  withr::with_seed(seed, {
    age <- pmin(pmax(round(stats::rnorm(n, 66, 16)), 18), 95)
    prior_visits <- stats::rpois(n, lambda = 1.3)
    length_of_stay <- pmax(1L, stats::rpois(n, lambda = 4.5))
    comorbidity <- pmin(stats::rpois(n, lambda = 2.2), 8L)
    emergency <- stats::rbinom(n, 1L, 0.46)
    linear_predictor <- -3.4 +
      0.018 * (age - 65) +
      0.29 * prior_visits +
      0.12 * comorbidity +
      0.08 * length_of_stay +
      0.38 * emergency
    return_30d <- stats::rbinom(n, 1L, stats::plogis(linear_predictor))
    tibble::tibble(
      encounter_id = sprintf("E%06d", seq_len(n)),
      age = age,
      prior_visits = prior_visits,
      length_of_stay = length_of_stay,
      comorbidity = comorbidity,
      emergency = emergency,
      return_30d = return_30d
    )
  })
}

validate_data <- function(data) {
  required <- c(
    "encounter_id", "age", "prior_visits", "length_of_stay",
    "comorbidity", "emergency", "return_30d"
  )
  missing <- setdiff(required, names(data))
  if (length(missing)) stop("Missing required columns: ", paste(missing, collapse = ", "))
  if (anyNA(data$encounter_id) || anyDuplicated(data$encounter_id)) {
    stop("`encounter_id` must be complete and unique.")
  }
  if (any(data$age < 18 | data$age > 95)) stop("`age` is outside the contract.")
  if (!all(data$emergency %in% 0:1) || !all(data$return_30d %in% 0:1)) {
    stop("Binary fields must contain only zero and one.")
  }
  data
}

split_data <- function(data, config) {
  rsample::initial_split(
    data,
    prop = 1 - config$test_fraction,
    strata = "return_30d"
  )
}
