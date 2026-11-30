# Changelog

All notable changes to this repository are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions follow the
scheme in `docs/releasing.md`.

## [Unreleased]

No published number or figure changed in this release. Re-rendering reproduces
the committed tables byte-for-byte and the figures up to font and anti-aliasing
differences.

### Fixed
- `decontaminate_metaphlan()` no longer rewrites
  `input/metaphlan_merged_all_taxa_decontaminated.tsv` on every knit just to update
  the date stamp; it writes atomically and only when values change.
- SLURM scripts stop at the first failing command (`set -euo pipefail`), quote
  all paths, and refuse to run on an empty sample name (previously `metaphlan4.sh`
  would run `rm -rf`/`mkdir` with an empty argument).
- Supplementary Figure S3 text said ellipses are drawn for groups of at least 3;
  `stat_ellipse()` needs 4, which is what was actually drawn. Text and filter now say 4.

### Added
- Test suite (`make test`): ground-truth tests for the decontamination, exact
  golden-file regression on the study data, unit tests for notebook helpers, and
  drift guards for the duplicated code.
- CI: tests, coverage, lint and ShellCheck on every push; a full render check on
  relevant pull requests, monthly and on demand; Dependabot for actions.
- `DESCRIPTION` and `environment.yml` declaring all dependencies; `Makefile`.
- `mislabeled_ids` argument to `decontaminate_metaphlan()` (default unchanged).
- Environment-variable overrides for every path in the SLURM scripts (defaults unchanged).
- Documentation: architecture, decontamination method, reproducibility,
  developer guide, troubleshooting, releasing, ADRs, known issues; `AGENTS.md`,
  `CITATION.cff`, `CONTRIBUTING.md`, `SECURITY.md`, issue/PR templates; project logo.

### Changed
- README rewritten with a workflow diagram, quick start and figure index.
- `decontaminate_metaphlan.R` line endings normalised to LF (`.gitattributes`).
