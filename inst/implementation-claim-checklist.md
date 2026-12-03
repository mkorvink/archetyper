# Implementation-to-claim checklist

Each behavioral claim in the manuscript is linked to the code that implements it
and the automated test(s) that verify it. "Generated test" files are templates
that ship with every generated project; they run when a project is tested (and
are exercised by `tests/testthat/test-demo.R` and the demo CI job).

| # | Claim | Implementation | Test |
|---|-------|----------------|------|
| 1 | Creation refuses to overwrite non-empty directories by default and reports conflicts in a structured error | `R/paths.R::prepare_destination()` | `test-paths.R`, `test-generation.R` |
| 2 | With `overwrite = TRUE`, existing content is backed up first | `R/paths.R::prepare_destination()` | `test-paths.R`, `test-generation.R` |
| 3 | Missing parent directories are created recursively | `R/paths.R` | `test-generation.R` ("recursively") |
| 4 | The caller's working directory is unchanged; the path is returned invisibly | `R/create-project.R` | `test-generation.R` |
| 5 | Relative, tilde-expanded, nested, Unicode, read-only, reserved, and Windows-style paths are handled | `R/paths.R` | `test-paths.R`, `test-generation.R` |
| 6 | Profiles are explicit and inspectable | `R/profiles.R` | `test-profiles.R` |
| 7 | Every profile and component manifest references existing template files | `R/templates.R` | `test-profiles.R` |
| 8 | Generated files are recorded with checksums and a template version; `validate_project()` reports ok/modified/missing and never rewrites files | `R/manifest.R`, `R/validate-project.R` | `test-validate.R` |
| 9 | Stale template versions are reported; no automatic migration is provided | `R/validate-project.R` | `test-validate.R` |
| 10 | Optional components are additive, idempotent, and conflict-safe | `R/add-component.R` | `test-components.R` |
| 11 | Package installation is never implicit; `renv = TRUE` is explicit and fails early if `renv` is absent; failed initialization keeps the project | `R/create-project.R` | `test-generation.R` |
| 12 | `DESCRIPTION` lists only generator dependencies (no `log4r`, `targets`, `RCurl`, etc. in Imports) | `DESCRIPTION` | `test-profiles.R` |
| 13 | No credentials are generated; secret-like files and target stores are git-ignored | database component, generated `.gitignore` | `test-components.R`, `test-generation.R`, generated `test-database.R` |
| 14 | Generated projects have no `archetyper` run-time dependency | all templates | `test-generation.R` |
| 15 | Execution is a `targets` pipeline; the reduced pipeline completes and is current | generated `_targets.R` | generated `test-pipeline-smoke.R` |
| 16 | Changing the data-generating function invalidates all dependent targets but not `config` | generated `R/data.R` | generated `test-invalidation.R` |
| 17 | Changing the model formula invalidates both model branches and downstream targets but not data targets | generated `R/model.R` | generated `test-invalidation.R` |
| 18 | Editing report prose invalidates neither data nor model targets | generated `reports/analysis.qmd` | generated `test-invalidation.R` |
| 19 | Demo data are deterministic (seed, row count, schema, unique non-missing identifiers) and local | generated `R/data.R` | generated `test-data-contract.R` |
| 20 | Model interfaces return one bounded probability per row | generated `R/model.R` | generated `test-model-interface.R` |
| 21 | Metrics treat class 1 as the event; calibration summary is consistent | generated `R/evaluate.R` | generated `test-evaluate.R` |
| 22 | The demo passes its own tests and the configured linter without edits | demo templates | `test-demo.R` (skipped on CRAN/when packages are missing), demo CI job |
| 23 | Generated code avoids `T`/`F` | all templates | `test-generation.R` |

## Not currently asserted by a test

- Adding a third model branch leaves existing targets current (described in the manuscript as a design property of `targets`, not as a tested behavior).
- Quarto rendering of the report (requires the Quarto CLI).
- Resampling-based uncertainty for metrics (not implemented).
