# CRAN release checklist for archetyper 1.0.0

Status: code and docs prepared; nothing below has been run yet (the preparation
environment had no R installation). Tick each item only after running it.

## Before building

- [ ] Confirm `Maintainer` e-mail (`DESCRIPTION`) is monitored; CRAN verifies it.
- [ ] Confirm copyright holder(s). Add `role = "cph"` (or a `cph` entry such as
      "Premier, Inc.") if an employer holds copyright.
- [ ] `devtools::document()`; review diffs to `man/` and `NAMESPACE` (both were
      written by hand) and update `RoxygenNote`.
- [ ] `devtools::test()` locally with `targets`, `tarchetypes`, `lintr`, `dplyr`,
      `tibble`, `rsample`, `yardstick`, `glmnet`, `ggplot2`, `callr` installed so
      `tests/testthat/test-demo.R` and the generated invalidation tests run.
- [ ] Confirm the generated demo passes: tests, `lintr::lint_dir(c("R", "tests"))`,
      and `targets::tar_make(names = c("metrics", "calibration"))`.
      Fix any lintr findings in `inst/templates/`.
- [ ] Confirm `rsample::initial_split(strata = "return_30d")` (numeric 0/1 outcome)
      emits no warning; if it does, convert the outcome to a factor for stratifying.
- [ ] Confirm `tarchetypes::tar_quarto()` can be declared without the Quarto CLI
      (the invalidation tests rely on this); otherwise add `skip_if_not(nzchar(Sys.which("quarto")))`.
- [ ] `knitr::knit("README.Rmd", output = "readme.md")` or `devtools::build_readme()`.
- [ ] `pkgdown::build_site()` (the `docs/` site is stale).
- [ ] `spelling::spell_check_package()`; add `inst/WORDLIST` if needed.
- [ ] `urlchecker::url_check()`.

## Checks

- [ ] `devtools::check(args = "--as-cran")` on Linux, macOS, Windows.
- [ ] `devtools::check_win_devel()` and `rhub::rhub_check()`.
- [ ] Expect no reverse dependencies (confirm with `revdepcheck` or CRAN page).
- [ ] Examples and tests write only to `tempdir()`; confirm no stray files remain
      (`.backup-*` directories, `~/archetyper-tilde-test`).

## Submit

- [ ] Fill in "Test environments" and "R CMD check results" in `cran-comments.md`
      with real results.
- [ ] Tag release `v1.0.0`; deposit archive (e.g., Zenodo) for the manuscript.
- [ ] `devtools::submit_cran()`; in the submission, explain the archival cause
      (`log4r`) and that `generate()`/`generate_demo()` were removed.
- [ ] After acceptance, update README availability text, the manuscript's
      availability statement, and the CITATION/DOI badge.
