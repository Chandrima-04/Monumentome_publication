# Reproducibility

## What can be reproduced from this repository alone

Everything from the merged MetaPhlAn table onwards: the decontaminated table, the
noise list, every figure and every statistic in the two notebooks. All inputs are
committed under `input/`.

```bash
conda env create -f environment.yml && conda activate monumentome-figures
make test       # includes an exact regeneration of the decontaminated table
make figures    # re-renders both notebooks into paper_output/
```

### Validation record

On 2026-11-30 both notebooks were rendered from a clean export of the `develop`
branch on macOS 26.7 (arm64), R 4.3.2 and ggplot2 3.5.2, dplyr 1.1.4, readr 2.1.5,
vegan 2.7-1, uwot 0.1.16, ape 5.8-1, ggtree 3.10.1, ggtreeExtra 1.12.0,
patchwork 1.3.0, cowplot 1.1.3, magick 2.8.7, rmarkdown 2.29, knitr 1.49.

* `input/` and the three tables in `paper_output/` (`FigureS5_mean_positive_abundance.tsv`,
  `FigureS6_microbe_directory_annotations.tsv`, `FigureS6_tree_species.tsv`) were
  **byte-identical** to the committed files.
* Every PNG had the same pixel dimensions as the committed one. Most panels
  differed in under 1% of pixels (anti-aliasing and font hinting). The largest
  differences (Figure S6 tree, Figures 4A and 6A, 4–15% of pixels) were label
  placement and spacing; the data drawn were the same on visual inspection.
* PDFs differ byte-wise because they embed creation dates.

The local R library had an `irlba` binary that is ABI-incompatible with its
`Matrix`; for that run `irlba::irlba` was replaced by an exact dense SVD. A clean
environment (conda, or CI on Linux) does not need this.

The `Render figures` GitHub Actions workflow repeats this check on Linux and
uploads the rendered figures as an artifact.

### Committed figures

Since 2026-11-30 most files in `paper_output/` come from the `Render figures` GitHub
Actions workflow (run 46448697642, commit `8035ecf`, Ubuntu 26.04, R 4.6.2, packages
from Posit Public Package Manager on that date), not from the authors' original
machine. The exceptions keep the original UMAP layout (see below).

* The three tables in `paper_output/` and all of `input/` are byte-identical to the
  earlier renders.
* Bar charts, box plots, heatmaps, Venn diagrams and trees show the same data; they
  differ from the original renders only in font rendering and spacing.
* **UMAP layouts are kept from the original render.** The same seed and settings give
  different UMAP coordinates under newer `uwot`/`irlba` versions (the CI render
  produced a rotated, rearranged embedding of the same samples). So these files keep
  the original layout and were *not* taken from CI:
  * `paper_output/Figure2/Figure2A_umap.png`, `paper_output/FigureS3/*.png`,
    `paper_output/FigureS3_umap_confounders.{png,pdf}` – the authors' original renders;
  * `paper_output/Figure2_focal_groups.{png,pdf}` and both HTML notebooks – rendered
    locally with `uwot` 0.1.16, which reproduces the original layout, and including
    every revision listed in `CHANGELOG.md`.

  `uwot` is pinned to 0.1.16 in `environment.yml` and `DESCRIPTION`. That is
  necessary but **not sufficient**: the render workflow with `uwot` 0.1.16 on Linux
  (x86-64, OpenBLAS, run 46464288581) still produced a different layout, while a
  macOS arm64 render with 0.1.16 reproduced the original. UMAP coordinates also depend
  on the platform, BLAS/LAPACK, and the `irlba` and `RcppAnnoy` versions. Treat the
  committed Figure 2A and S3 files as the reference: before committing re-rendered
  figures, compare them with the committed ones and restore them
  (`git checkout <commit> -- <files>`) if the layout must be kept.

## Determinism

* `RANDOM_SEED = 123` is set before every stochastic call: UMAP (`n_threads = 1`),
  species accumulation (`specaccum`, 100 permutations), PERMANOVA (`adonis2`,
  999 permutations), NMDS (`metaMDS`, up to 200 random starts) and the
  Polychrome palettes.
* Results can still change with major versions of `uwot`, `vegan` or `ggplot2`.
  Record `sessionInfo()` (the render workflow saves `sessionInfo.txt`) when
  producing figures for a submission.

## Upstream processing (not reproducible from this repository alone)

| Step | Tool | Reference / database | Recorded version |
| --- | --- | --- | --- |
| Adapter trimming | Trim Galore (`--paired`, defaults) | – | not recorded |
| Host removal | Bowtie2 + samtools | GRCh38 no-alt analysis set (`GRCh38_noalt_as`) | not recorded |
| Profiling | MetaPhlAn 4 | `mpa_vJan25_CHOCOPhlAnSGB_202503` | database recorded in the table header |

The raw reads are not in this repository. To repeat these steps you need the reads
(see the manuscript's data-availability statement), the three tool environments,
the Bowtie2 GRCh38 index and the MetaPhlAn `mpa_vJan25` database. Each script takes
its paths from environment variables (see the header of each script).

**Gap to close before archiving:** the exact versions of Trim Galore, Cutadapt,
Bowtie2, samtools and MetaPhlAn, and the command that merged the per-sample
profiles. They can be recovered with `conda env export` from the cluster
environments (`trim_gallore`, `bowtie`, `metaphlan4`) and should be added here.

## Data provenance

| File | Origin |
| --- | --- |
| `Monumentome_metadata.csv` | Field sampling sheets, curated by the authors |
| `metaphlan_merged_all_taxa.tsv` | `bash_script/metaphlan4.sh` outputs, merged |
| `ISelements_LengthComplFamClusterInfo_UPDATED.xlsx` | IS calls in the assemblies (pipeline not in this repository) |
| `PAIS_NN_results_min200IS_UPDATE.xlsx` | PAIS-NN predictions for IS ≥ 200 per sample (pipeline not in this repository) |
| `Literature_Microorganism.csv` | Literature review (Supplementary Table S7) |
| `TMD_data.csv` | The Microbe Directory |

## Archiving

See [releasing.md](releasing.md) for tagging a release and archiving it on Zenodo
to obtain a DOI.
