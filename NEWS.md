# archetyper 1.0.0

This release is a substantive redesign in response to peer review.

## Breaking changes

* `generate()` and `generate_demo()` are removed. Use `create_project()` and
  `create_demo()`.
* Numbered, `source()`-driven scripts, `mediator.R`, and `lint.R` are replaced by
  a `targets` pipeline (`_targets.R`) with analysis logic in `R/` functions.
  CRISP-DM is retained only as a vocabulary for analytical intent.
* Projects are created at the supplied `path` (no `tempdir()` default). The
  caller's working directory is never changed.
* Removed the `log4r` dependency (which led to the archived CRAN status) and all
  generated-project packages (`tidyverse`, `stringr`, `readr`, `feather`, `RCurl`,
  etc.) from `Imports`. Imports now cover only the generator.

## New features

* `list_profiles()`, `add_component()`, and `validate_project()`.
* Profiles (`"analysis"`, `"minimal"`) and optional components (`"database"`,
  `"api"`, `"report"`, `"ci"`).
* Project manifest (`.archetyper.json`) with template version and checksums.
* Overwrite protection: non-empty directories are never modified unless
  `overwrite = TRUE`, which first creates a backup. Errors are classed
  (`archetyper_conflict`, `archetyper_invalid_path`, ...).
* `renv`, Git, and RStudio opening are explicit arguments. No package is ever
  installed implicitly.
* `create_demo()` builds a deterministic, local synthetic-data example with
  tests (data contract, model interface, evaluation, pipeline smoke test,
  target invalidation) that passes its own linter configuration.
* Generated database code reads credentials from environment variables; no
  plaintext credential examples are generated.

## Documentation and infrastructure

* Every exported function has a description, details, examples, and `@seealso`;
  internal helpers are documented with `@noRd`.
* Added `inst/implementation-claim-checklist.md` linking each manuscript claim to
  implementation and tests.
* New GitHub Actions: R CMD check on Linux/macOS/Windows (devel, release,
  oldrel), a generated-demo job, and coverage.
* `.DS_Store` files are git-ignored and removed.

# archetyper 0.1.0

* Initial release.
