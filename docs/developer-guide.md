# Developer guide

## Set-up

```bash
conda env create -f environment.yml
conda activate monumentome-figures
make check        # tests + shellcheck + lint
```

Or, with an existing R ≥ 4.3 and pandoc: `make install`.

Always run R in a UTF-8 locale (`LANG=en_US.UTF-8`). The notebooks contain em
dashes in group names, and under the C locale they turn into `<U+2014>`.

## Layout of the code

See [architecture.md](architecture.md). In short:

* `decontaminate_metaphlan.R` – one function, also embedded in both notebooks.
* `paper_figures.Rmd`, `supplementary_figures.Rmd` – `libraries` → `helpers` →
  data loading → one chunk per figure → `print-mode` re-runs.
* `tests/testthat/` – the test suite. `helper-repo.R` can extract and evaluate
  any named chunk of a notebook (`load_rmd_chunks()`), so helpers are tested
  without copying them into a package.

## Rules for changes

1. **Shared code lives in several copies.** `decontaminate_metaphlan()` is in
   three files, and many helpers are in both notebooks. Change every copy in the
   same commit. `make test` fails if they differ.
2. **Do not change scientific results silently.** A change that alters a number,
   a sample set or a figure must say so in the commit message and in
   `CHANGELOG.md`, and needs the corresponding author's approval.
3. **Never hand-edit generated files**: `input/metaphlan_merged_all_taxa_decontaminated.tsv`,
   `input/positive_control_noise_species.tsv`, `paper_output/`, `*.html`.
   Regenerate them with `make decontaminate` or `make figures`.
4. **Keep figures colour-blind safe.** Reuse `MATERIAL_COLORS`,
   `FOCAL_GROUP_COLORS` and `MONUMENT_PAIR_COLORS`.
5. **Plot text must be ASCII.** `save_figure()` stops on any character the PDF
   device cannot draw. Pass labels through `plot_label()`.

## Adding a figure panel

1. Compute the data and statistics inside the figure's chunk; set
   `set.seed(RANDOM_SEED)` before anything stochastic.
2. Build the panel with `paper_theme()` and sizes from `FIG_*`, `fs()` and `gs()`, so it
   works in both modes.
3. Save it with `save_panel(plot, FIGn_DIR, "FigureNX_name", width, height)`.
4. Add it to the print-page layout and `save_page()` call at the end of the chunk.
5. Describe what the panel shows in the text just above the chunk.
6. If you add a helper used by both notebooks, add its name to the `shared` list in
   `tests/testthat/test-notebook-sync.R`.

## Tests

| File | What it covers |
| --- | --- |
| `test-decontaminate.R` | Ground-truth synthetic table: noise list, subtraction, propagation, renormalisation, errors, idempotent writes |
| `test-golden-data.R` | Exact regeneration of the committed decontaminated table and noise list; headline numbers; metadata invariants |
| `test-helpers.R` | Helpers from `paper_figures.Rmd`: ID cleaning, material mapping, p-value text, Mann–Whitney/BH, brackets, labels, literature parser, Jaccard/NMDS |
| `test-notebook-sync.R` | The copies of shared code are identical; shared constants agree |

`make coverage` reports line coverage of `decontaminate_metaphlan.R` (90.6%). The
notebooks themselves are covered end to end by the render workflow.

## Continuous integration

* `.github/workflows/ci.yml` – tests, coverage, lint, shellcheck on every push/PR.
* `.github/workflows/render.yml` – full render on PRs that touch notebooks or
  inputs, monthly and on demand. It fails if the regenerated inputs differ from
  the committed ones and uploads the figures for review.
* Dependabot updates the pinned action SHAs monthly.
