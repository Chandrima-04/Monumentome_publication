<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg">
    <img src="assets/logo.svg" alt="Monumentome" width="460">
  </picture>
</p>

<p align="center">
  Analysis code and figures for the <b>Monumentome</b> study: shotgun metagenomes of microbes swabbed from monuments, profiled with MetaPhlAn 4.
</p>

<p align="center">
  <a href="https://github.com/Chandrima-04/Monumentome_publication/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/Chandrima-04/Monumentome_publication/actions/workflows/ci.yml/badge.svg"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-blue.svg"></a>
  <img alt="R 4.3 or later" src="https://img.shields.io/badge/R-%E2%89%A5%204.3-276DC3.svg">
</p>

---

## Overview

This repository holds everything between the raw reads and the published figures:

1. **Sequence processing** (`bash_script/`, run on a SLURM cluster): adapter trimming with Trim Galore, human-read removal with Bowtie2 against GRCh38, and taxonomic profiling with MetaPhlAn 4.
2. **Positive-control noise subtraction** (`decontaminate_metaphlan.R`): species found in the ZymoBIOMICS D6300 positive controls that are not part of the standard are subtracted from every sample.
3. **Figures** (`paper_figures.Rmd`, `supplementary_figures.Rmd`): every main and supplementary figure, with the reasoning for each panel written next to its code.

The committed figures in [`paper_output/`](paper_output/) and the rendered notebooks [`paper_figures.html`](paper_figures.html) and [`supplementary_figures.html`](supplementary_figures.html) are the versions used in the manuscript.

```mermaid
flowchart LR
    A[Raw paired-end reads] -->|trim_gallore.sh| B[Trimmed reads]
    B -->|bowtie_humanremoval.sh<br/>Bowtie2 vs GRCh38| C[Host-removed reads]
    C -->|metaphlan4.sh<br/>mpa_vJan25| D[input/metaphlan_merged_all_taxa.tsv]
    D -->|decontaminate_metaphlan.R| E[input/metaphlan_merged_all_taxa_decontaminated.tsv]
    M[input/Monumentome_metadata.csv] --> E
    E --> F[paper_figures.Rmd<br/>Figures 1-7]
    E --> G[supplementary_figures.Rmd<br/>Figures S1-S7]
    D -->|controls as sequenced| G
    X[IS elements, PAIS-NN,<br/>literature table,<br/>Microbe Directory] --> F & G
    F & G --> O[paper_output/]
```

## Quick start

Reproduce the figures from the committed MetaPhlAn tables (the cluster steps are not needed):

```bash
git clone https://github.com/Chandrima-04/Monumentome_publication.git
cd Monumentome_publication
```

```bash
conda env create -f environment.yml
```

```bash
conda activate monumentome-figures
```

```bash
make test
```

```bash
make figures
```

Without conda, install R (4.3 or newer) and pandoc, then run `make install` to install the R packages declared in [`DESCRIPTION`](DESCRIPTION). Opening the `.Rmd` files in RStudio and clicking **Knit** works too.

Rendering rewrites `paper_output/` and the two `.html` files in place. Use `git diff --stat` to see what changed and `make clean-render` to go back to the committed versions.

## What is in the repository

| Path | Contents |
| --- | --- |
| `bash_script/` | SLURM array jobs: `trim_gallore.sh` → `bowtie_humanremoval.sh` → `metaphlan4.sh` |
| `decontaminate_metaphlan.R` | Positive-control noise subtraction (also embedded in both notebooks) |
| `paper_figures.Rmd` | Main Figures 1–7 |
| `supplementary_figures.Rmd` | Supplementary Figures S1–S7 |
| `input/` | Study inputs: metadata, MetaPhlAn tables, IS elements, PAIS-NN, literature table, Microbe Directory |
| `paper_assets/` | Hand-made figure assets (the Figure 1A map) |
| `paper_output/` | Rendered figures: one folder of single panels per figure, plus A4 PDF/PNG pages |
| `tests/` | Automated tests (`make test`) |
| `docs/` | Architecture, methods, reproducibility and maintenance notes |

## Figures

| Figure | Content | Notebook |
| --- | --- | --- |
| 1 | Sampling map, original sampling structure, the five focal monument–material groups | main |
| 2 | Species UMAP, accumulation, richness, Shannon, Jaccard NMDS, median Jaccard | main |
| 3 | Species/genus/phylum overlap and composition | main |
| 4 | PAIS-NN ecosystems of insertion sequences | main |
| 5 | Human-derived reads; Charging Bull vs Fearless Girl; core species | main |
| 6 | Literature-associated (biodeterioration) genera | main |
| 7 | Genus heatmaps of biofilm samples per monument | main |
| S1 | Species composition of positive and negative controls | supplementary |
| S2 | Sequenced bases, species detected, and bases kept after host removal | supplementary |
| S3 | Species UMAP coloured by country, city, monument, season, material, climate | supplementary |
| S4 | Genus and phylum versions of Figure 2 | supplementary |
| S5 | Shared detections and group cores | supplementary |
| S6 | Microbe Directory taxonomy tree with group prevalence and traits | supplementary |
| S7 | Insertion-sequence elements in the focal groups | supplementary |

Each notebook runs in two modes. In **check** mode every panel is saved on its own as a PNG under `paper_output/FigureN/`. In **print** mode the panels are assembled into A4 portrait pages (at most 180 mm wide) saved as PDF and 600-dpi PNG.

## Inputs

| File | Source |
| --- | --- |
| `input/Monumentome_metadata.csv` | Sample metadata: location, monument, material, season, sequencing depth |
| `input/metaphlan_merged_all_taxa.tsv` | MetaPhlAn 4 merged profiles, database `mpa_vJan25_CHOCOPhlAnSGB_202503` |
| `input/metaphlan_merged_all_taxa_decontaminated.tsv` | Output of `decontaminate_metaphlan.R`; used by every analysis figure |
| `input/positive_control_noise_species.tsv` | The noise species and their ceilings |
| `input/ISelements_LengthComplFamClusterInfo_UPDATED.xlsx` | Insertion-sequence elements called in the assemblies |
| `input/PAIS_NN_results_min200IS_UPDATE.xlsx` | PAIS-NN ecosystem predictions for the IS elements |
| `input/Literature_Microorganism.csv` | Supplementary Table S7: microorganisms reported on monuments |
| `input/TMD_data.csv` | Annotations from [The Microbe Directory](https://docs.superhuman.com/@themicrobedirectory/home/the-microbe-directory-1) |

Raw reads are not in this repository. See [docs/reproducibility.md](docs/reproducibility.md) for how the upstream steps were run and what is needed to repeat them.

## Positive-control noise subtraction

The two positive controls whose profiles matched the ZymoBIOMICS Microbial Community Standard (D6300) define the noise. Any species reported in either control that is not one of the ten organisms in the mix is noise. Its ceiling is its highest abundance in the two controls. That ceiling is subtracted from the species in every sample, floored at zero. The removal is carried up the lineage and down into the strain bins, and each sample is renormalised to 100%. With the current data, 12 noise species are subtracted and at most 0.04% of any one sample is removed. Details: [docs/methods-decontamination.md](docs/methods-decontamination.md).

```bash
make decontaminate     # regenerate input/metaphlan_merged_all_taxa_decontaminated.tsv
```

The table is rewritten only when its values change, and the test suite checks that regenerating it from the raw table reproduces the committed file exactly.

## Development

```bash
make help
```

| Command | What it does |
| --- | --- |
| `make test` | Unit, regression and drift tests (about 10 s) |
| `make coverage` | Line coverage of `decontaminate_metaphlan.R` |
| `make lint` | lintr on the R script and tests |
| `make shellcheck` | ShellCheck on the SLURM scripts |
| `make check` | Everything CI runs on every push |
| `make figures` | Render both notebooks |

Both notebooks are deliberately self-contained, so each carries its own copy of the shared helpers and of `decontaminate_metaphlan()`. The tests fail if the copies drift apart, so a change to a shared function must be made in all copies. See [docs/developer-guide.md](docs/developer-guide.md) and [AGENTS.md](AGENTS.md).

## Troubleshooting

- **`<U+2014>` in labels, or "unable to translate" warnings.** R is running in the C locale. Set `LANG=en_US.UTF-8` (the Makefile does this).
- **`function 'as_cholmod_sparse' not provided by package 'Matrix'` during the UMAP.** The installed `irlba` binary was built against a different `Matrix`. Reinstall `irlba` from source, or use the conda environment.
- **Microbe Directory file missing.** Supplementary Figure S6 needs `input/TMD_data.csv`. If you cannot obtain it, skip the `figure-sup6` chunks.

More in [docs/troubleshooting.md](docs/troubleshooting.md).

## Citation

If you use this code or data, please cite the Monumentome publication. Citation metadata for this repository is in [CITATION.cff](CITATION.cff). Use GitHub's "Cite this repository" button for BibTeX or APA.

## Contributing

Issues and pull requests are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) first.

## License

[MIT](LICENSE) © 2026 Chandrima Bhattacharya.

## Acknowledgments

Material and group colours follow the Okabe–Ito and IBM colour-blind-safe palettes. The positive controls are the ZymoBIOMICS Microbial Community Standard (D6300). Trait annotations come from The Microbe Directory.
