# ADR 0001 – Self-contained notebooks with duplicated helpers

**Status:** accepted (documents an existing decision)

## Context

Main and supplementary figures are produced by two R Markdown notebooks. They
share a large set of helpers (theme, savers, statistics, parsers) and the
positive-control decontamination.

## Decision

Each notebook stays self-contained: it can be opened and knitted on its own, with
no `source()` of shared files. Shared code is duplicated verbatim. A test
(`tests/testthat/test-notebook-sync.R`) fails if the copies differ.

## Alternatives considered

* **Shared `R/` directory sourced by both notebooks** – removes duplication, but a
  notebook no longer runs on its own and readers have to jump between files to
  follow a figure.
* **An R package** – heavier still; it adds a build step for a project whose
  output is a fixed set of figures.

## Consequences

* A change to a shared function must be repeated in every copy (the tests catch
  omissions).
* Readers and reviewers can follow each notebook from top to bottom.
* If the notebooks keep growing, moving helpers to `R/` with a single `source()`
  in each notebook is the natural next step; the drift tests show what to move.
