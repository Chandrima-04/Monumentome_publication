# ADR 0002 – Commit rendered figures and the decontaminated table

**Status:** accepted (documents an existing decision)

## Context

`paper_output/`, the two rendered `.html` notebooks and
`input/metaphlan_merged_all_taxa_decontaminated.tsv` can all be regenerated, but
rendering needs about 20 R packages, two of them from Bioconductor.

## Decision

Keep these files in Git so reviewers and readers can see the exact figures and
tables used in the manuscript without running anything. Treat them as generated
files: never edit them by hand, and regenerate them with `make decontaminate` /
`make figures`. Mark them `linguist-generated` in `.gitattributes`.

## Consequences

* The repository is larger (about 265 MB with history); every re-render adds binary
  diffs. Commit regenerated figures only when results or layout really change.
* The decontamination rewrites its table only when values change, so rendering
  does not create spurious diffs in `input/`.
* CI checks that the committed decontaminated table matches a fresh regeneration.
