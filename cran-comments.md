## Resubmission

archetyper was archived on CRAN on 2026-07-14 because it required the archived
package `log4r`. This release is a substantive redesign. It removes `log4r`,
narrows `Imports` to generator requirements (`cli`, `fs`, `jsonlite`, `rlang`,
`tools`, `utils`, `whisker`, `yaml`), adds cross-platform path handling and
overwrite protection, and generates dependency-aware projects with executable
tests. `generate()` and `generate_demo()` are removed; see NEWS.md.

## Test environments

* local macOS (aarch64), R 4.5.2: `devtools::check(cran = TRUE, remote = TRUE)`
* Still to run before submitting: win-builder (devel and release), R-hub, and
  GitHub Actions on Linux, macOS and Windows.

## R CMD check results

0 errors | 0 warnings | 2 notes

* New submission / package was archived on CRAN on 2026-07-14 (it required the
  archived package `log4r`, now removed).
* "unable to verify current time" is a local environment artefact.

## Reverse dependencies

None. `archetyper` is not currently on CRAN and no CRAN package depends on it.
