# Architecture

This is an analysis repository, not a software package. It has three layers, each
consuming the files written by the one before it.

```
raw reads ──► bash_script/ (SLURM, HPC) ──► input/metaphlan_merged_all_taxa.tsv
                                               │
input/Monumentome_metadata.csv ───────────────►│ decontaminate_metaphlan.R
                                               ▼
                         input/metaphlan_merged_all_taxa_decontaminated.tsv
                         input/positive_control_noise_species.tsv
                                               │
        other inputs (IS, PAIS-NN, literature, Microbe Directory)
                                               ▼
              paper_figures.Rmd  /  supplementary_figures.Rmd
                                               ▼
              paper_output/  +  paper_figures.html  /  supplementary_figures.html
```

## Layer 1 – sequence processing (`bash_script/`)

Three SLURM array jobs, one task per sample, run in order. Each reads a plain-text
sample list (`JOB_FILE`, one sample prefix per line) and writes to a fixed
directory on the cluster. Paths can be overridden with environment variables;
the defaults are the paths used for the published run. The scripts are not run
by CI (they need the cluster, the human reference and the MetaPhlAn database) and
are checked only with ShellCheck.

| Script | Tool | Output |
| --- | --- | --- |
| `trim_gallore.sh` | Trim Galore `--paired` | `*_val_1.fq.gz`, `*_val_2.fq.gz` |
| `bowtie_humanremoval.sh` | Bowtie2 → samtools (`-f 12 -F 256`) | `*_host_removed_R{1,2}.fastq.gz` |
| `metaphlan4.sh` | MetaPhlAn 4 on concatenated mates | one profile per sample |

The per-sample profiles were merged into `input/metaphlan_merged_all_taxa.tsv`
(MetaPhlAn's `merge_metaphlan_tables.py`; the exact merge command is not recorded
in the repository).

## Layer 2 – positive-control noise subtraction (`decontaminate_metaphlan.R`)

One function, `decontaminate_metaphlan()`, documented in
[methods-decontamination.md](methods-decontamination.md). It is deterministic,
and it rewrites its output only when the values change. The notebooks call it
at the start of every render, so the table on disk always matches the raw table
and the metadata.

## Layer 3 – figures (the two notebooks)

Both notebooks follow the same layout:

1. **`libraries`** – packages, file paths, analysis constants (`MIN_DETECTED_SPECIES`,
   `RANDOM_SEED`, `N_PERMUTATIONS`, `CORE_THRESHOLD`, …) and the colour palette.
2. **`helpers`** – figure theme, text-size modes, statistics helpers
   (`jaccard_beta`, `pairwise_mannwhitney`, …), savers and parsers.
3. **`load-data` / `load-size-data`** – read the metadata, run the decontamination,
   read the transformed table, count species per sample, and build
   `focal_sample_key` (the 112 samples in five monument–material groups).
4. **One chunk per figure** (`figure1`, …, `figure-sup7`). Each chunk computes
   its statistics, draws the panels and, in check mode, saves every panel.
5. **`print-mode`** – switches `set_figure_mode("print")` and re-runs every figure
   chunk with `ref.label`, saving the A4 pages.

### Check and print modes

`set_figure_mode()` sets global text sizes and a geometry scale. Lengths written
in inches for the large check panels are scaled with `fs()`/`gs()` in print mode,
so one chunk produces both outputs. `save_panel()` writes only in check mode and
`save_page()` only in print mode. `save_page()` refuses pages wider than 180 mm or
taller than A4 allows.

### Sample sets

| Set | Definition | n |
| --- | --- | --- |
| Metadata | `input/Monumentome_metadata.csv` | 229 |
| Monument samples (Figure 1B) | metadata minus the 2 positive and 11 negative sequencing controls | 216 |
| Profiled | columns of the decontaminated table (mislabeled controls removed) | 224 |
| Analysis | not a positive/negative control, at least 2 detected species | varies by figure |
| Focal | analysis samples in one of the five monument–material groups | 112 (14/15/15/29/39) |

The three Tel Megiddo samples typed `control` are touched-rock swabs and are
analysis samples, not sequencing controls.

### Determinism

Every stochastic step (UMAP, `specaccum`, `adonis2`, `metaMDS`, Polychrome
palettes) is preceded by `set.seed(RANDOM_SEED)`. UMAP uses `n_threads = 1`.

## Why the code is duplicated

See [ADR 0001](adr/0001-self-contained-notebooks.md). Drift between the copies is
caught by `tests/testthat/test-notebook-sync.R`.
