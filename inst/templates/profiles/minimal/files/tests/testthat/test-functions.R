source(file.path(testthat::test_path(), "..", "..", "R", "functions.R"))

test_that("transform_data adds a squared value", {
  expect_equal(transform_data(data.frame(x = 2))$x_squared, 4)
})

test_that("transform_data validates its input", {
  expect_error(transform_data(data.frame(y = 1)))
})
