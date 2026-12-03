
<a href='https://github.com/mkorvink/archetyper/'><img src='man/figures/archetyper_hex.png' align="right" height="139" /></a>

# archetyper

<!-- badges: start -->

[![R-CMD-check](https://github.com/mkorvink/archetyper/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/mkorvink/archetyper/actions)
[![Codecov test
coverage](https://codecov.io/gh/mkorvink/archetyper/branch/main/graph/badge.svg)](https://app.codecov.io/gh/mkorvink/archetyper?branch=main)
[![License: GPL
v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
<!-- badges: end -->

Documentation: <https://mkorvink.github.io/archetyper/>

## Overview

`archetyper` creates, extends, and validates dependency-aware R analysis
projects. It composes established tools rather than replacing them: a
[targets](https://docs.ropensci.org/targets/) pipeline, `testthat`
tests, `lintr` configuration, optional
[renv](https://rstudio.github.io/renv/), Git, GitHub Actions, Quarto
report, database, and API components.

Generated projects are ordinary R code. They do not require `archetyper`
at run time and are versioned snapshots: updating the package never
changes an existing project.

## Availability

The package was archived from CRAN on 2026-07-14 because it required the
archived package `log4r`. Version 1.0.0 removes that dependency. Until
the package is restored to CRAN, install from GitHub:

``` r
# install.packages("pak")
pak::pak("mkorvink/archetyper")
```

## Usage

``` r
library(archetyper)

list_profiles()

path <- create_project("~/projects/my-analysis", profile = "analysis")
validate_project(path)

# Add an optional module to an existing project
add_component(path, "ci")

# A complete, deterministic, executable example (no downloads)
demo <- create_demo("archetyper-demo")

# Build the demo pipeline in a clean R process (requires the packages and
# Quarto CLI listed in the demo's README)
create_demo("archetyper-demo-run", run = TRUE)
```

Nothing is installed implicitly. `renv = TRUE` is an explicit opt-in,
and existing non-empty directories are never modified unless
`overwrite = TRUE` (which first makes a backup).

## Migrating from 0.1.0

`generate()` and `generate_demo()` were replaced by `create_project()`
and `create_demo()`; numbered scripts and `mediator.R` were replaced by
a `targets` pipeline. See `NEWS.md`.

## Tutorial

[![Watch the
video](https://img.youtube.com/vi/ihKOJx2xwWE/maxresdefault.jpg)](https://youtu.be/ihKOJx2xwWE)

The video describes version 0.1.0 and is out of date for 1.0.0.

## Acknowledgments

This readme was modeled after the dplyr readme. The `archetyper` hex
image was designed by Matthew Nethery. Thanks to Gregor Seyer for
helpful comments in reviewing the 0.1.0 package, and to the peer
reviewers of the accompanying manuscript.

## Code of conduct

Please note that this project is released with a [Contributor Code of
Conduct](https://pkgdown.r-lib.org/CODE_OF_CONDUCT.html). By
participating in this project you agree to abide by its terms.
