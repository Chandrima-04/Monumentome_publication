# Changelog

All notable changes to this repository are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions follow the
scheme in `docs/releasing.md`.

## [Unreleased]

### Changed (results)
- **Figure 1B** no longer counts the 13 sequencing controls (2 positive
  standards, 11 negative controls) as monument samples, matching the rule used
  everywhere else in the paper. The metadata also excludes `BC-0302366932`, an
  experiment record with no read counts or MetaPhlAn profile. Bars now total
  215 instead of 228. Changes:
  Thessaloniki Monument 14 → 8 (6th → 8th), Seoul Tower 10 → 9 (8th → 7th),
  Ulaanbaatar Monument 7th → 6th, Soldiers Nat Monument 30 → 28, Fort McHenry
  23 → 21, Minas Gerais 8 → 7, Horse Rider Statue 4 → 3. Figure 1C and every
  statistic are unchanged. `paper_output/Figure1/Figure1B_original_sampling.png`
  and `paper_output/Figure1_overview.{png,pdf}` are regenerated;


- **Figure 2E, S4E/F, S7E**: the subtitle adds the PERMDISP test for homogeneous
  group dispersions (`vegan::betadisper`, 999 permutations) next to PERMANOVA. Figure
  2E: dispersion p = 0.002, so the PERMANOVA R² (0.205) reflects spread as well as
  location; the text says so. PERMANOVA values are unchanged.
- **Figure 2F** text states the 111 samples it uses; Jaccard variables renamed from
  `bray_*` (no numeric change).
- **Figure 4**: pairwise Mann-Whitney p-values are BH-adjusted as one family across
  all six panels (60 tests) instead of within each panel, and brackets are drawn only
  where the panel's Kruskal-Wallis p < 0.05. Brackets 14 → 11: Human-associated 4 → 2,
  Built environment 4 → 3; others unchanged.
- **Figure 5B** label adds Spearman rho = 0.10, P = 0.28 next to the linear fit
  (unchanged: slope 0.56, R² = 0.003, P = 0.551).
- **Figure S2A** no longer plots 4 samples without a MetaPhlAn profile as 0 species:
  n 215 → 211, Spearman rho 0.812 → 0.833 (p 9.8e-56), Dropped 76 → 72.
- **Figure S2B**: the paired Wilcoxon test of clean vs original bases (true by
  construction) and its asterisks are removed; each monument is labelled with the
  median percentage of bases kept, with a table of the range.
- **Text**: the 4 sequenced samples without a profile are now listed in
  `paper_figures.Rmd`; the S7 text states that 8 focal samples have no IS rows;
  S4 states that genome bins and unclassified clades count as taxa; S6 states the
  exact-name matching and how conflicting directory rows are combined; Figure 2
  states that swabs, not monuments, are the unit of every test.
- `paper_figures.html`, `supplementary_figures.html` and the outputs of Figures 2,
  4, 5, S2, S4 and S7 are regenerated.

- **Figures re-rendered on CI.** Files in `paper_output/` are replaced by the output
  of the `Render figures` workflow on Linux with R 4.6.2; they differ from the earlier
  renders only in font rendering. Data tables are unchanged.
- **UMAP layouts kept.** The CI render produced a different UMAP layout (newer
  `uwot`/`irlba`), so Figure 2A, Supplementary Figure 3, the Figure 2 page and both
  HTML notebooks keep the original layout (see `docs/reproducibility.md`).
- **`uwot` is not pinned.** A pin to 0.1.16 was tried and removed: it reproduced the
  original UMAP layout on macOS arm64 but not on Linux CI, so the committed UMAP
  figures remain the reference instead.

### Removed
- `who_swabbed` column (names of people) from `input/Monumentome_metadata.csv`; it
  was not used by any code. The names remain in Git history.
- Personal e-mail address from `bash_script/trim_gallore.sh` (`--mail-user`).

### Fixed (scripts)
- `bash_script/bowtie_humanremoval.sh` declared `--array=0` (first sample only); it now
  declares `--array=0-231`, like the other two steps.

Apart from the figures listed above, no published number or figure changed. Re-rendering
reproduces the committed tables byte-for-byte and the other figures up to font
and anti-aliasing differences.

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
