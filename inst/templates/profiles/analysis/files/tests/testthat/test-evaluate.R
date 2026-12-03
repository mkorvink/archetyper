test_that("metrics treat class 1 as the event", {
  scored <- score_one_model(c(0, 0, 1, 1), c(0.1, 0.2, 0.8, 0.9), "m", threshold = 0.5)
  auc <- scored$.estimate[scored$.metric == "roc_auc"]
  accuracy <- scored$.estimate[scored$.metric == "accuracy"]
  expect_equal(auc, 1)
  expect_equal(accuracy, 1)
  expect_true(all(scored$model == "m"))
})

test_that("calibration summary has one row per bin and consistent counts", {
  data <- data.frame(return_30d = rep(c(0, 1), 50))
  summary <- calibration_summary(data, seq(0.01, 0.99, length.out = 100), bins = 5L)
  expect_equal(nrow(summary), 5L)
  expect_equal(sum(summary$n), 100L)
  expect_true(all(summary$observed >= 0 & summary$observed <= 1))
})
