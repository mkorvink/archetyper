test_that("synthetic encounters are deterministic and satisfy the contract", {
  x <- generate_encounters(1000L, 20260927L)
  y <- generate_encounters(1000L, 20260927L)
  expect_identical(x, y)
  expect_equal(nrow(x), 1000L)
  expect_named(
    x,
    c(
      "encounter_id", "age", "prior_visits", "length_of_stay",
      "comorbidity", "emergency", "return_30d"
    )
  )
  expect_false(anyNA(x$encounter_id))
  expect_equal(anyDuplicated(x$encounter_id), 0L)
  expect_identical(validate_data(x), x)
})

test_that("a different seed gives different data", {
  expect_false(identical(generate_encounters(50L, 1L), generate_encounters(50L, 2L)))
})

test_that("invalid schemas fail clearly", {
  x <- generate_encounters(20L, 1L)
  expect_error(validate_data(x[, setdiff(names(x), "age")]), "Missing required columns")
  x$encounter_id[2] <- x$encounter_id[1]
  expect_error(validate_data(x), "complete and unique")
})

test_that("configuration is validated", {
  config <- read_config(project_file("config", "default.yml"))
  expect_equal(config$seed, 20260927)
  expect_error(read_config(project_file("config", "missing.yml")), "does not exist")
})
